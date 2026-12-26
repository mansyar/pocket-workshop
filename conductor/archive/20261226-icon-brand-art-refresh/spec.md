# Standardize the 24x24 Icon Family, Refresh Brand Art, and Retire Stale Boot Motif — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Brings all 15 `24×24` UI icons, the `208×32` `ui_wordmark_pocket_workshop` wordmark, the `64×64` `app_icon`, and the `256×144` `boot_splash` up to the cohesive Warm Garden Morning storybook pixel-art standard established in `RM-9` and `RM-10`, while retiring the unreferenced `seed_sprout_motif` relic (folded in from `RM-15`). All assets remain strictly on the locked 20-color palette (`main.0..19`) with binary alpha, exact native dimensions, offline `px` CLI validation/rendering, new icon & brand hygiene contract tests, and live `640×360` visual verification.

## Problem / Motivation

The pixel-art audit in `docs/ART_SOUND_EVALUATION.md` (§§2.1, 3.5, 4.4, 4.8 Snippet C) identified remaining craft inconsistencies across icons and brand art even after `RM-9` reworked tiles/9-slices and `RM-10` rebuilt the play UI:

- **Uneven 24×24 icons:** `ui_icon_remove` is an illegible tilted brick with crumbs; `ui_icon_grow` packs 14 colors and 35 isolated pixels into 24×24; `reset`, `undo`, `prev`, and `next` are flat 1-tone terracotta silhouettes; `rotate` touches `y=0` with a cramped `"1"` glyph; `light` has fragile disconnected 1 px diagonal rays; outline weights swing from 1 px to 2 px (`water`).
- **Dated brand lockup & flat sky slabs:** `ui_wordmark_pocket_workshop` uses thin 2 px `INK` stems with muddy `GOLD_DEEP` offset shadow and a yellow diamond that reads as `"Pocket.Workshop"`; `app_icon` and `boot_splash` are dominated by flat `WATER_LIGHT` baby-blue fills with harsh dark oval sprout shadows and a thin horizon bar.
- **Unreferenced relic:** `art/recipes/boot/seed_sprout_motif.px.json` and `assets/art/boot/seed_sprout_motif.png` (`.import`) are orphaned after `foundation_boot.tscn` was retired and are referenced only by `tests/test_brand_presentation.gd` and `CREDITS.md`.

## Goals & Success Metrics

- **Goal:** Cohesive, instantly readable storybook pixel icons, inviting sunlit brand art, and zero orphaned boot relics.
- **Metrics:**
  - All 15 `ui_icon_*` PNGs pass `24×24`, binary alpha, 20-color palette, consistent 1 px `INK`/`BARK` sel-out silhouette, 2-tone shading, and isolated-pixel count `< 10` (target `0–2`).
  - `ui_wordmark_pocket_workshop.png` (`208×32`) renders chunky legible cream/gold pixel lettering with `BARK`/`INK` outline and no center-dot `"Pocket.Workshop"` artifact, fitting 1:1 in the Garden Shed header.
  - `app_icon.png` (`64×64`, transparent rounded badge) and `boot_splash.png` (`256×144`, opaque) replace flat `WATER_LIGHT` sky dominance with warm sunlit storybook garden scenes (`WATER_LIGHT` `< 30%` on `app_icon`, `< 35%` on `boot_splash`).
  - `seed_sprout_motif` recipe, PNG, and `.import` are deleted; `CREDITS.md`, `tests/test_brand_presentation.gd`, and `RM-15` are updated cleanly.
  - All `px` recipes validate with zero errors via `node D:/Projects/px/dist/cli.js validate` and match committed PNGs.
  - Automated contract tests, `gd-tools check/test/coverage`, headless import/smoke, and Windows/Android exports all exit `0`, backed by inspected contact sheets and live `640×360` captures.

## Scope

### In Scope

- Rework all 15 `24×24` icon recipes under `art/recipes/ui/ui_icon_*.px.json` and re-render `assets/art/ui/ui_icon_*.png`:
  - `ui_icon_remove` (bold rounded terracotta `×` per §4.8 Snippet C), `ui_icon_grow` (clean simplified watering/sprout emblem, no 35 iso-px clutter), `ui_icon_reset`, `ui_icon_undo`, `ui_icon_prev`, `ui_icon_next` (2-tone shading + consistent 1 px `INK`/`BARK` sel-out), `ui_icon_rotate` (clean curved arrow inside 1–2 px margin, not touching `y=0`), `ui_icon_water`, `ui_icon_light` (bold `BARK`-anchored sun silhouette with clear rays), `ui_icon_hint`, `ui_icon_lock`, `ui_icon_cards`, `ui_icon_sandbox`, `ui_icon_postcards`, `ui_icon_garden_shed`.
- Rework `art/recipes/ui/ui_wordmark_pocket_workshop.px.json` → `assets/art/ui/ui_wordmark_pocket_workshop.png` (`208×32`, single-layer, `>= 2` `ascii_blit` ops, chunky carved cream/gold lettering with `BARK`/`INK` outline and crisp word spacing without the misleading center dot).
- Rework `art/recipes/brand/app_icon.px.json` → `assets/art/brand/app_icon.png` (`64×64`, transparent outside rounded storybook tile, sunlit garden vignette) and `art/recipes/brand/boot_splash.px.json` → `assets/art/brand/boot_splash.png` (`256×144`, opaque warm sunlit morning workshop/garden scene featuring the refreshed wordmark).
- Retire stale `art/recipes/boot/seed_sprout_motif.px.json`, `assets/art/boot/seed_sprout_motif.png`, and `assets/art/boot/seed_sprout_motif.png.import`; update `tests/test_brand_presentation.gd` and `CREDITS.md`.
- Add `tests/test_sg_icon_brand_hygiene.gd` verifying `24×24` binary alpha, 20-color palette, outline contrast, isolated pixels `< 10`, non-edge-clipped `ui_icon_rotate` margin, pairwise distinct icon hashes, brand `WATER_LIGHT` dominance/transparency constraints, and absence of retired `seed_sprout_motif`.
- Capture and visually inspect:
  - Icon contact sheet (`1×` and `4×` on `CREAM` and `CREAM_SHADOW` / button backgrounds, plus grayscale check).
  - Brand contact sheet (`app_icon` at `1×`/`2×`, `boot_splash` at `1×`/`2×`, `wordmark` at `1×`/`2×`).
  - Live `640×360` OpenGL3 screenshots of **Cards**, **Sandbox**, **Garden Shed**, and **Postcards** confirming crisp icon integration and wordmark readability.
- Update `CREDITS.md`, `CHANGELOG.md` (under `## [0.1.0]` per `tests/test_release_workflow.gd`), and `conductor/tech-stack.md` (dated RM-12 note during doc sync).
- Refine `RM-15` title in `conductor/roadmap.md` to `"Evaluate optional palette expansion and larger-tile art direction"` when linking `RM-12`.

### Out of Scope

- Expanding the locked 20-color Warm Garden Morning palette (`main.0..19`) or changing `32×32` tile size (stays in `RM-15`).
- Changing gameplay tiles, 9-slice UI panels/buttons/tabs, audio assets, or GDScript gameplay/UI logic.
- Postcard vignette compositions (`RM-13`).
- `RM-14` human playtest, Android physical QA, or `v0.1.0` tag.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Rework all 15 `24×24` `ui_icon_*.px.json` recipes and re-render PNGs on the locked 20-color palette with binary alpha, consistent 1 px `INK`/`BARK` sel-out outlines, top-left 2-tone shading, and zero unreadable/cramped glyphs (`remove` bold terracotta `×`, `grow` simplified, `rotate` with safe border margin, `light` `BARK`-anchored rays, `reset`/`undo`/`prev`/`next` shaded). | must |
| FR-2 | Rework `ui_wordmark_pocket_workshop.px.json` (`208×32`, single layer, `>= 2` `ascii_blit` ops) and re-render PNG with chunky carved cream/gold pixel lettering, `BARK`/`INK` outline, cohesive glyph heights, and clean separation between `Pocket` and `Workshop` (no misleading center dot). | must |
| FR-3 | Rework `app_icon.px.json` (`64×64`, rounded badge with binary transparency) and `boot_splash.px.json` (`256×144`, opaque) with warm sunlit storybook garden scenes that replace dominant flat `WATER_LIGHT` sky fills and embed the refreshed wordmark on `boot_splash`. | must |
| FR-4 | Retire `art/recipes/boot/seed_sprout_motif.px.json`, `assets/art/boot/seed_sprout_motif.png`, and `assets/art/boot/seed_sprout_motif.png.import`, and update `tests/test_brand_presentation.gd` and `CREDITS.md` (with `RM-15` refined in `conductor/roadmap.md`). | must |
| FR-5 | Add `tests/test_sg_icon_brand_hygiene.gd` enforcing pixel hygiene across all 15 icons and 3 brand assets (binary alpha, 20-color palette, isolated px `< 10`, pairwise distinct icon hashes, `ui_icon_rotate` clean edge margin, `boot_splash` non-dominant `WATER_LIGHT`, `app_icon` opaque badge & transparent corners, and non-existence of retired `seed_sprout_motif`). | must |
| FR-6 | Produce and visually inspect icon & brand contact sheets plus live `640×360` captures of Cards, Sandbox, Garden Shed, and Postcards showing the refreshed icons and wordmark in context, and attach curated screenshots to the PR. | must |
| FR-7 | Update `CREDITS.md`, `CHANGELOG.md` (under `## [0.1.0]`), and `conductor/tech-stack.md` to reflect the refreshed icon/brand art and retired boot motif. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Strict palette & alpha contract: every recipe/PNG uses only `main.0..19` (`WarmGardenPalette.COLORS`), `alpha_mode: "binary"`, zero off-palette or semi-transparent pixels. |
| NFR-2 | Exact native dimensions preserved: `24×24` (icons), `208×32` (wordmark, rendered 1:1 in Garden Shed), `64×64` (app icon), `256×144` (boot splash). |
| NFR-3 | Offline deterministic tooling: validate and render all changed recipes with `node D:/Projects/px/dist/cli.js` (no runtime dependency; `art/recipes/*` remains excluded from exports). |
| NFR-4 | Quality gates: `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, headless import/smoke, and Windows + Android exports all exit `0`. |
| NFR-5 | Visual media attached to PR via `gh pr create --attach` (since `pr.media: "always"` and this is a visual track). |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | All 15 `ui_icon_*.px.json` pass `px validate`, re-render cleanly to `assets/art/ui/ui_icon_*.png` (`24×24`), and are pairwise distinct with isolated px `< 10` and consistent 1 px `INK`/`BARK` sel-out + 2-tone shading. | FR-1, NFR-1, NFR-2, NFR-3 |
| AC-2 | `ui_icon_remove` reads clearly as a terracotta `×`, `ui_icon_grow` reads cleanly without micro-emblem clutter, `ui_icon_rotate` keeps clear margin from `y=0`, `ui_icon_light` has readable `BARK`-outlined rays, and `reset`/`undo`/`prev`/`next` share shaded 2-tone craft. | FR-1, FR-6 |
| AC-3 | `ui_wordmark_pocket_workshop.png` (`208×32`) passes `test_wordmark_is_crisp_pixel_lettering_that_fits_the_shed_header`, removes the `"Pocket.Workshop"` center-dot artifact, and reads clearly at 1:1 inside Garden Shed. | FR-2, FR-6, NFR-2 |
| AC-4 | `app_icon.png` (`64×64`, transparent corners) and `boot_splash.png` (`256×144`, opaque) pass `test_brand_presentation.gd` and `test_sg_icon_brand_hygiene.gd` with warm sunlit composition (`WATER_LIGHT` `< 35%` of `boot_splash` and `< 30%` of `app_icon`) and refreshed wordmark on `boot_splash`. | FR-3, NFR-1, NFR-2 |
| AC-5 | `seed_sprout_motif.px.json`, `.png`, and `.png.import` are deleted, no repo script/test/credit references remain as active assets, and `test_sg_icon_brand_hygiene.gd` asserts their absence. | FR-4, FR-5 |
| AC-6 | `tests/test_sg_icon_brand_hygiene.gd`, `tests/test_brand_presentation.gd`, `tests/test_sg_art_contract.gd`, and `tests/test_export_presets.gd` pass inside the full coverage-gated suite (`>= 80%` line / `>= 70%` branch). | FR-5, NFR-4 |
| AC-7 | Contact sheets (icons 1×/4× + grayscale, brand 1×/2×) and fresh `640×360` live captures (Cards, Sandbox, Garden Shed, Postcards) are visually inspected and recorded in verification evidence, with curated PNGs attached to the PR. | FR-6, NFR-5 |
| AC-8 | `CREDITS.md`, `CHANGELOG.md` (under `## [0.1.0]`, no `## [Unreleased]`), and `conductor/tech-stack.md` match the changes, and Windows/Android exports pass with exit `0`. | FR-7, NFR-4 |

## Edge Cases

- **`px` CLI canvas limit:** Max canvas dimension is `256 px`; `boot_splash` is exactly `256×144` (fits within limit).
- **Wordmark recipe contract (`test_brand_presentation.gd`):** Must remain 1 layer containing `>= 2` `ascii_blit` ops with uniform row widths and `main.0..19` legend keys.
- **Wordmark placement on `boot_splash`:** Reuse the exact refreshed `208×32` wordmark pixels centered horizontally on `boot_splash` (`x=24`) so the splash and Garden Shed lockup stay 100% consistent.
- **No `## [Unreleased]` in `CHANGELOG.md`:** `tests/test_release_workflow.gd` forbids it until a version bump; record RM-12 under `## [0.1.0]`.
- **Android launcher/splash icon parity:** `export_presets.cfg` points `launcher_icons/main_192x192` and `splash_screen/icon` directly at `assets/art/brand/app_icon.png` (keep `app_icon` bold enough to read at small launcher sizes too).
- **Empty `assets/art/boot/` / `art/recipes/boot/` directories:** Git does not track empty dirs; remove the deleted files cleanly so no stale `.import` remains.

## Dependencies

- **Tracks:** `20261222-signal-garden-pixel-art-rework` (`RM-9`, merged & archived).
- **External:** Local `px` CLI (`node D:/Projects/px/dist/cli.js`), Python/Pillow for contact sheets, Godot `4.8.stable` (`C:\Godot\godot_console.exe`), `gh` `2.99.0+` (for `--attach`).

## Open Questions & Assumptions

- **Assumption:** The `20`-color palette stays unchanged (`main.0..19`); 24-color palette expansion and larger-tile evaluation remain in `RM-15`.
- **Assumption:** Removing `seed_sprout_motif` leaves no runtime impact because `foundation_boot.tscn` was already retired in an earlier track.
- **Assumption:** `RM-14` remains the track that executes the pending human listening/playtest/physical-Android signoffs.

## References

- `docs/ART_SOUND_EVALUATION.md` (§§2.1, 3.5, 4.4, 4.8 Snippet C, 9.1)
- `tests/test_brand_presentation.gd`
- `tests/test_sg_art_contract.gd`
- `tests/test_sg_art_hygiene.gd`
- `tests/test_garden_shed_page.gd`
- `CREDITS.md`
