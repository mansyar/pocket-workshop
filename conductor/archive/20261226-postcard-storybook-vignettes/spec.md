# Replace Random Postcard Sticker Scatter with Deterministic Storybook Vignette Compositions — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Replace the pseudo-random hash-scattered sticker heaps in `games/signal_garden/ui/postcard_illustration.gd` with four deterministic storybook vignette templates (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`) rendered on a crisp `96×64` canvas using exact 1:1 (`32×32`) existing Signal Garden sprites. Every flower overlay (`sg_flower_required`, `sg_flower_accumulated`, `sg_bloom_glow`) is properly layered with its base sprite, and locked/unlocked Postcards rows align cleanly at `96×64` without clipping 16-word Big Idea copy or `+30%` expanded strings.

## Problem / Motivation

After RM-9 through RM-12, the Postcards scrapbook is the last screen showing an artifact from the original evaluation (`docs/ART_SOUND_EVALUATION.md` §§5.1D, 6.3):

- `composition_for()` scatters sprites using `_stable_hash(...)` at fractional coordinates (`0.24..0.76`, `0.26..0.74`), non-integer scales (`0.72..1.11×`), and pseudo-random `flip_h`, creating jumbled overlapping piles and blurry/uneven outlines.
- Five motifs (`little_turn`, `sun_and_rain`, `pick_a_channel`, `gate_and_key`, `sorted_stream`) render overlay sheets (`sg_flower_required` / `sg_flower_accumulated`) with no `sg_flower_base` beneath them.
- `EntryIllustration` is `64×64`, leaving no room to place three `32×32` sprites cleanly at `1:1` scale without overlap or downscaling.

## Goals & Success Metrics

- **Goal:** Every unlocked postcard displays a clear, cohesive, pixel-crisp storybook vignette that communicates the card's core idea at a glance.
- **Metric:** All 20 `art_key`s map deterministically to one of 4 named templates (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`) with `20/20` unique compositions, `100%` integer pixel coordinates, `scale == 1.0` (`32×32` 1:1), `0` orphaned flower overlays, and verified `640×360` visual captures.

## Scope

### In Scope

- Refactor `SgPostcardIllustration` to a `96×64` (`CANVAS_SIZE`) framed storybook vignette using 4 deterministic templates:
  - `single_flow` — 3-slot horizontal strip: left source `(0, 16)`, center tile/pulse `(32, 16)`, right flower `(64, 16)`. Maps: `first_sprout`, `little_turn`, `open_valve`, `sunbeam_path`, `pick_a_channel`, `short_rest`, `overpass`, `gate_and_key`, `tidy_trail` (9 cards).
  - `split_garden` — 1-to-2 branching garden: left source/hub `(0, 16)`, center splitter/tile `(32, 16)`, right upper `(64, 0)` and lower `(64, 32)`. Maps: `share_the_water`, `just_in_time`, `quiet_companion`, `sorted_stream`, `round_and_round`, `double_duty` (6 cards).
  - `crossroads` — dual-source crossing: left upper `(0, 0)` and lower `(0, 32)`, center crossing tile/pulses `(32, 16)` (plus optional upper/lower pulse slots on integer coordinates), right flower `(64, 16)`. Maps: `sun_and_rain`, `color_guard`, `crossed_wires` (3 cards).
  - `grand_bloom` — hero centerpiece triptych: supporting elements at `(0, 16)` / `(64, 16)` (and optional corner rows `(0, 0)` / `(0, 32)` / `(64, 0)` / `(64, 32)`), hero bloom + glow/flourish centered at `(32, 16)`. Maps: `clockwork_garden`, `grand_bloom` (2 cards).
- Always layer `sg_flower_base` immediately beneath any `sg_flower_required` or `sg_flower_accumulated` layer at identical coordinates, and place `sg_bloom_glow` behind its paired flower/bloom sprite (never floating alone).
- Remove `_stable_hash(...)` scatter and arbitrary pseudo-random `flip_h` / fractional scaling; add a clean `"template"` field to `composition_for()` output.
- Set `TEXTURE_FILTER_NEAREST` and subtle storybook card backdrop (`WarmGardenPalette.CREAM` paper mat, subtle `WarmGardenPalette.CREAM_SHADOW` inner ground band/line, `1 px` `WarmGardenPalette.BARK` border) on `SgPostcardIllustration`, centered with integer-snapped offsets if control size differs from `96×64`.
- Update `EntryIllustration` and `LockedStamp` in `games/signal_garden/ui/postcards_page.gd` and `games/signal_garden/ui/postcards_page_widgets.gd` to `Vector2(96, 64)` (keeping the `48×48` locked stamp texture centered at `(24, 8)` so locked and unlocked rows align identically).
- Update contract tests in `tests/test_sg_postcard_illustration.gd` and `tests/test_sg_postcards_page.gd` (including 16-word Big Idea + `+30%` text expansion check at the `96 px` vignette width).
- Generate and visually inspect a 20-card contact sheet and fresh `640×360` live OpenGL3 Postcards captures (unlocked, locked/mixed, scrolled, `+30%` pseudo-l10n), staging curated PNGs under `.conductor/media/20261226-postcard-storybook-vignettes/` for PR attachment.

### Out of Scope

- Editing any `art/recipes/**` or `assets/art/**` PNG spritesheets (all existing `32×32` sprites are reused verbatim).
- Changing postcard JSON metadata (`games/signal_garden/data/postcards/*.json`) or adding/renaming `art_key`s.
- Folding in `RM-12` `F1` (`ui_icon_rotate` gap polish), `RM-10` `L3` (`16×16` locked marker), or dense `7×7` Signal Label badge overlap.
- Adding animated playback inside postcard thumbnails (postcards remain static and reduced-motion safe).
- Touching audio, simulation core, profile save schema, or release tags.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Define 4 named deterministic vignette templates (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`) on a `96×64` canvas (`CANVAS_SIZE`) in `SgPostcardIllustration`, removing `_stable_hash(...)` random scatter, fractional scales, and pseudo-random flips. | must |
| FR-2 | Map all 20 shipped `art_key`s to their designated template while preserving 20 unique, deterministic vignette compositions (plus a safe `FALLBACK_KEY` composition for empty/unknown keys using existing sprites). | must |
| FR-3 | Guarantee integer-aligned `1:1` (`32×32`, `scale == 1.0`) sprite placement within `[0..64, 0..32]` bounds (never clipped off-canvas) and explicit painter's order (background glow/tiles → pulses → base flowers → flower overlays). | must |
| FR-4 | Guarantee zero orphaned overlay sprites: every `sg_flower_required` or `sg_flower_accumulated` layer is preceded at the same position by `sg_flower_base`; every `sg_bloom_glow` is paired at the same position with a flower sprite drawn on top. | must |
| FR-5 | Render `SgPostcardIllustration` with `TEXTURE_FILTER_NEAREST`, a cohesive storybook paper mat (`CREAM`, subtle `CREAM_SHADOW` ground band/inner line, `1 px` `BARK` border), and integer-snapped centering if `size != CANVAS_SIZE`. | must |
| FR-6 | Widen `EntryIllustration` and `LockedStamp` to `96×64` (centering `ui_stamp_locked.png` at `(24, 8)` inside `96×64`) so unlocked and locked rows share identical vertical text alignment inside `PostcardsPanel` (`608×328`). | must |
| FR-7 | Keep `EntryTitle` (1 line) and `EntryBigIdea` (up to 2 lines word-wrap, ellipsis + tooltip) readable without unexpected clipping for all 20 real postcards and a 16-word `+30%` pseudo-localized sample at the `96 px` vignette width. | must |
| FR-8 | Update `tests/test_sg_postcard_illustration.gd` and `tests/test_sg_postcards_page.gd` to enforce all template, integer-coordinate, `1.0` scale, painter's-order, base-layering, uniqueness, fallback, and `96×64` alignment contracts. | must |
| FR-9 | Capture and visually inspect a 20-card postcard vignette contact sheet plus live `640×360` Postcards screenshots (unlocked, locked/mixed, scrolled, `+30%` pseudo-l10n), staging curated media under `.conductor/media/20261226-postcard-storybook-vignettes/` for the PR. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | **Pixel crispness:** Nearest-neighbor `1:1` sprite blitting (`scale == 1.0`, integer coordinates) — zero sub-pixel blur or fractional downscaling. |
| NFR-2 | **Determinism & Reduced Motion:** Pure `composition_for()` produces identical dictionaries on repeat calls; static rendering with no animation or flashing. |
| NFR-3 | **Backwards compatibility:** Preserve `known_art_keys()`, `composition_for()`, `set_art_key()`, `current_art_key()`, `composition()`, `set_reduced_motion()`, `is_reduced_motion()`, and `FALLBACK_KEY` public APIs (plus `tests/test_mvp_qa_sweep.gd` compatibility). |
| NFR-4 | **Quality & CI gates:** `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `godot --headless --path . --import`, headless smoke, Windows release export, and Android debug export all exit `0`. |
| NFR-5 | **Documentation & PR media:** Add a dated `2026-12-26 (RM-13)` note to `conductor/tech-stack.md` and a bullet under `## [0.1.0] - 2026-12-22` in `CHANGELOG.md` (no `## [Unreleased]`); attach curated screenshots to the PR body via `gh pr create --attach`. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | `SgPostcardIllustration` exposes `CANVAS_SIZE == Vector2(96, 64)`, contains no `_stable_hash` scatter helper, and every `composition_for()` result returns one of the 4 template names (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`). | FR-1 |
| AC-2 | All 20 `games/signal_garden/data/postcards/*.json` `art_key`s map to non-fallback templates with `20/20` distinct layer signatures (sprite + integer position sequence), deterministic on repeat calls, and empty/unknown/whitespace-padded keys behave safely (`fallback == true` for empty/unknown, trimmed match for known). | FR-2 |
| AC-3 | Every layer in all 20 + fallback compositions has `scale == 1.0`, `flip_h == false` (or explicit non-random value), integer `x ∈ [0, 64]` & `y ∈ [0, 32]`, valid `res://assets/art/sg/*.png` texture (`32×32`), and painter's order (no overlay before its base). | FR-3 |
| AC-4 | Zero orphaned flower overlays across all 20 + fallback compositions: every `sg_flower_required` and `sg_flower_accumulated` has `sg_flower_base` immediately beneath it at the same `position`; every `sg_bloom_glow` has a flower/bloom sprite drawn over it at the same `position`. | FR-4 |
| AC-5 | Visual inspection of the 20-card contact sheet confirms crisp `1:1` storybook framing (`CREAM` mat, subtle `CREAM_SHADOW` band, `1 px` `BARK` border), readable silhouettes, no clipped edges, and clear visual progression across the 4 templates. | FR-5, FR-9 |
| AC-6 | Both `EntryIllustration` and `LockedStamp` have `custom_minimum_size == Vector2(96, 64)`, `ui_stamp_locked.png` renders centered at `(24, 8)`, and live `640×360` captures show aligned text columns between locked and unlocked rows. | FR-6, FR-9 |
| AC-7 | `test_sg_postcards_page.gd` verifies all 20 unlocked titles/Big Ideas and a 16-word Big Idea wrap cleanly within `<= 2` lines and row height `76 px` with `96 px` vignette width; pseudo-l10n capture shows clean ellipsis + tooltip with no overflow. | FR-7 |
| AC-8 | Updated `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_postcards_page.gd`, and existing `tests/test_mvp_qa_sweep.gd` pass inside the full suite with coverage `>= 80%` line / `>= 70%` branch; lint/format/import/smoke/exports exit `0`. | FR-8, NFR-4 |
| AC-9 | Curated contact sheet + live `640×360` captures staged under `.conductor/media/20261226-postcard-storybook-vignettes/` and attached to the PR; `CHANGELOG.md` and `conductor/tech-stack.md` synced. | FR-9, NFR-5 |

## Edge Cases

- Empty (`""`), whitespace-only (`"   "`), and unknown (`"mystery_garden_key"`) `art_key` values return the deterministic `single_flow` fallback composition with `fallback == true`.
- Trimmed known keys (`"  grand_bloom  "`) match the canonical composition exactly.
- `SgPostcardIllustration` drawn at sizes larger than `96×64` centers the `96×64` stage at integer coordinates (`floor((size - CANVAS_SIZE) * 0.5)`) rather than stretching sprites fractionally.
- Missing texture path in `_texture_for()` safely returns `null` and is skipped in `_draw()`.
- Locked postcards stay completely hidden (`illustration.visible = false`, empty `art_key`, `LockedStamp` centered in `96×64`).

## Dependencies

- **Tracks:** `20261225-hero-board-play-ui-redesign` (`RM-10`, merged & archived at `4a7f2c9`).
- **External:** None (Godot 4.8.stable and existing `assets/art/sg/*.png` assets already in repo).

## Open Questions & Assumptions

- **Assumption:** Existing `32×32` single-frame PNGs under `assets/art/sg/` (`sg_flower_required.png`, `sg_flower_accumulated.png`, `sg_bloom_glow.png`, `sg_flower_bloom_flourish.png`, `sg_pulse_water.png`, `sg_pulse_light.png`) are the crisp frame-0 stills already used by `SgPostcardIllustration`. No sprite sheet slicing changes are required unless visual inspection flags frame-0 readability (which would be recorded as a deviation or follow-up).
- **Assumption:** `PostcardEntry_01..20` row height stays `76 px` (3 full cards visible in the `PostcardsPanel` scroll viewport).

## References

- `docs/ART_SOUND_EVALUATION.md` (§§5.1D, 6.3)
- `games/signal_garden/ui/postcard_illustration.gd`
- `games/signal_garden/ui/postcards_page.gd`
- `games/signal_garden/ui/postcards_page_widgets.gd`
- `tests/test_sg_postcard_illustration.gd`
- `tests/test_sg_postcards_page.gd`
