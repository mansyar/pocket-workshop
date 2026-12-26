# Phase 1 Verification — Deterministic `96×64` Vignettes, Row Alignment & Contract Tests

- **Track:** `20261226-postcard-storybook-vignettes` — Replace random postcard sticker scatter with deterministic storybook vignette compositions
- **Phase:** 1 — Deterministic `96×64` Vignettes, Row Alignment & Contract Tests
- **Date:** 2026-12-26
- **Branch:** `feat/20261226-postcard-storybook-vignettes`
- **Base commit:** `c871d616879a2452ffe0bba9c8d4bb4da4ac3bd5`
- **Head commit:** `497df2b` (commits: `880fd09`, `4627e37`, `497df2b`)
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | 0 | `format: passed`, `lint: passed`, no lint issues found |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | `473/473` tests passed in `11.86s`; `92.7%` line coverage (min `80%`), `83.5%` branch coverage (min `70%`) |
| typecheck / import | `godot --headless --path . --import` | 0 | Clean Godot `4.8.stable` headless import |

Note: the three commands above were executed chained as the exact phase verification command:
`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` (exit `0`, duration `2m59s`).

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | `SgPostcardIllustration` exposes `CANVAS_SIZE == Vector2(96, 64)`, contains no `_stable_hash` scatter helper, and returns one of the 4 template names (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`). | `games/signal_garden/ui/postcard_illustration.gd` (`CANVAS_SIZE`, `VIGNETTE_RECIPES`, no `_stable_hash`); `tests/test_sg_postcard_illustration.gd` (`test_canvas_size_and_no_random_scatter_helper`, `test_all_twenty_real_art_keys_have_deterministic_distinct_compositions`) | verified |
| AC-2 | All 20 `art_key`s map to non-fallback templates with `20/20` distinct layer signatures, deterministic repeat output, and safe empty/whitespace/unknown fallback (`fallback == true`) plus trimmed matching for known keys. | Template counts verified (`single_flow`: 9, `split_garden`: 6, `crossroads`: 3, `grand_bloom`: 2); `signatures.size() == 20`; `test_all_twenty_real_art_keys_have_deterministic_distinct_compositions` and `test_unknown_and_empty_keys_use_safe_existing_sprite_fallback` pass | verified |
| AC-3 | Every layer in all 20 + fallback compositions has `scale == 1.0`, `flip_h == false`, integer `x ∈ [0, 64]` & `y ∈ [0, 32]`, valid `32×32` `res://assets/art/sg/*.png` texture, and non-decreasing painter's order (glow → sources/tiles → pulses → flowers → overlays). | `_assert_composition_invariants` in `tests/test_sg_postcard_illustration.gd` passes across all 20 recipes + fallback | verified |
| AC-4 | Zero orphaned flower overlays across all 20 + fallback compositions: every `sg_flower_required` and `sg_flower_accumulated` has `sg_flower_base` immediately beneath it at the same `position`; every `sg_bloom_glow` has a flower/bloom sprite drawn over it at the same `position`. | `_assert_composition_invariants` in `tests/test_sg_postcard_illustration.gd` passes with strict adjacent-base and same-position glow pairing checks | verified |
| AC-6 | Both `EntryIllustration` and `LockedStamp` have `custom_minimum_size == Vector2(96, 64)`, `ui_stamp_locked.png` renders centered at `(24, 8)`, and unlocked/locked rows align text columns identically. | `games/signal_garden/ui/postcards_page.gd`, `games/signal_garden/ui/postcards_page_widgets.gd`, and `tests/test_sg_postcards_page.gd` (`position.x` and `size.x` equality assertions pass). Live `640×360` visual capture is deferred to Phase 2. | verified (unit/contract; visual in Phase 2) |
| AC-7 | `test_sg_postcards_page.gd` verifies all 20 unlocked titles/Big Ideas and a 16-word Big Idea wrap cleanly within `<= 2` lines and row height `76 px` with `96 px` vignette width. | `test_all_twenty_unlocked_titles_and_big_ideas_fit_at_ninety_six_px_width` and `test_unlocked_entries_reveal_art_title_and_big_idea_and_refresh_on_open` pass with `get_line_count() <= 2` and `row.size.y == 76.0` | verified (unit/contract; pseudo-l10n visual in Phase 2) |
| AC-8 | Updated `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_postcards_page.gd`, and existing `tests/test_mvp_qa_sweep.gd` pass inside the full suite with `>= 80%` line / `>= 70%` branch coverage; lint/format/import exit `0`. | Full `gd-tools test` run: `473/473` passed, `92.7%` line / `83.5%` branch; `gd-tools check --skip-test` and `godot --headless --path . --import` exit `0` | verified |

## Evidence Paths

- `conductor/tracks/20261226-postcard-storybook-vignettes/verification/phase-1.md`
- `.gd-tools/artifacts/8dc25d57dffe4ebba51976a8ffe1414a/artifacts.json`

## Task Commits

- `880fd09` — `test(postcards): enforce 96x64 vignette templates and row alignment contracts` (`P1.T1`)
- `4627e37` — `feat(postcards): replace hash scatter with 4 deterministic 96x64 vignette templates` (`P1.T2`)
- `497df2b` — `feat(postcards): widen EntryIllustration and LockedStamp to 96x64` (`P1.T3`)

## Deviations

None. All edits stayed strictly within `Touches`:
- `games/signal_garden/ui/postcard_illustration.gd`
- `games/signal_garden/ui/postcards_page.gd`
- `games/signal_garden/ui/postcards_page_widgets.gd`
- `tests/test_sg_postcard_illustration.gd`
- `tests/test_sg_postcards_page.gd`

## Notes

- All 21 single-frame PNGs under `assets/art/sg/*.png` were verified as `32×32` without modifying any art recipes or PNG assets.
- `postcard_illustration.gd` uses `TEXTURE_FILTER_NEAREST`, `CREAM` mat, `CREAM_SHADOW` ground band (`y = 44..63`) and inner hairline border, `1 px` `BARK` outer border, and `floor((size - CANVAS_SIZE) * 0.5)` integer stage centering.
- `share_the_water` and `grand_bloom` place their paired `sg_flower_base` + overlay last so both strict non-decreasing painter's-order buckets (`0..4`) and strict `layers[i-1] == sg_flower_base` adjacency hold simultaneously.
- Only lines `375-376` (`if texture == null: continue` defensive guard) remain uncovered in `postcard_illustration.gd`.
- Visual inspection of the 20-card contact sheet and live `640×360` OpenGL3 captures (`AC-5`, visual half of `AC-6`/`AC-7`, `AC-9`) are scheduled for Phase 2.

## Primary verification

- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Exit code:** `0`
- **Result:** `verified` — format and lint passed, `473/473` tests passed (`92.7%` line / `83.5%` branch coverage, above `80%/70%` gate), headless Godot `4.8.stable` import exited `0`.
- **Artifacts:** `.gd-tools/artifacts/b39dfd6a68f54d70aaeeb0885af50b58/artifacts.json`
- **Deterministic guard:** working tree clean, zero state/secret violations, zero files outside `Touches`, `can_squash: true`.
