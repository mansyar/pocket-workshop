# Phase 1 Verification Report — Author Missing `px` UI Chrome Assets & Storybook Theme Foundation

- **Track:** `20261225-hero-board-play-ui-redesign`
- **Phase:** `1` — Author Missing `px` UI Chrome Assets & Storybook Theme Foundation
- **Date:** `2026-12-25`
- **Branch:** `feat/20261225-hero-board-play-ui-redesign`
- **Base commit:** `daebd9d1ebb75019b0681eaf2cc9a08cc20c45cf`
- **Head commit (pre-evidence):** `2700c9d` (`4baca18`, `55f4320`, `2700c9d`)
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | ---: | --- |
| `px` validate & render (x2 determinism) | `node D:/Projects/px/dist/cli.js validate --file art/recipes/ui/<name>.px.json` + double `render --out assets/art/ui/<name>.png` (18 recipes) | 0 | All 18 recipes valid (`0` warnings), binary alpha, 20-color palette, identical SHA-256 across repeat renders |
| Format & Lint | `gd-tools check --skip-test` | 0 | No lint or format issues |
| Tests & Coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 458 passed, 0 failed, 0 skipped; 92.4% line coverage, 83.1% branch coverage |
| Godot Import | `godot --headless --path . --import` | 0 | Imported 18 new PNG assets and generated matching `.png.import` sidecars |
| Runtime Theme Inspection | `godot --headless --path . -s <scratch>/verify_theme.gd` | 0 | Confirmed `FontVariation` (`base_font=res://assets/fonts/PixelifySans-Regular.ttf`, `liga=0`, `clig=0`), `VScrollBar`/`HScrollBar`/`DestructiveButton` textures, and `GrowButton` `texture_margin_top=32.0`, `texture_margin_bottom=8.0` |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | `storybook_theme.tres` uses a `FontVariation` wrapping `res://assets/fonts/PixelifySans-Regular.ttf` with `liga=0` and `clig=0` | `common/ui/storybook_theme.tres` (`FontVariation_pixelify`, `1818847073: 0`, `1668049249: 0`); `test_sg_theme_contract.gd` text & runtime tests; headless Godot printout (`liga=0`, `clig=0`). (Visual glyph capture deferred to Phase 4.) | pass (theme & runtime) |
| AC-4 | All new `px` recipes under `art/recipes/ui/` pass `px validate`, render deterministically to `assets/art/ui/*.png` with 0 off-palette / 0 non-binary-alpha pixels, and new 9-slices pass uniform stretch-zone contract tests | All 18 recipes validated with 0 warnings and identical repeat-render SHA-256 hashes; `test_sg_ui_9slice_contract.gd` checks 9-slice uniformity, flat center, soft corners, disabled palette, binary alpha, and 20-color palette compliance | pass |
| AC-12 | `test_sg_ui_9slice_contract.gd` passes across all existing and new UI 9-slice textures, and `GrowButton` avoids bevel warping at compact height | `GrowButton` `texture_margin_top` adjusted `38.0 -> 32.0` (`mt+mb=40 <= 44`); visually inspected at `120x44` and `120x48` in `.conductor/evidence/phase-1/ui_chrome_sheet.png` with zero bevel warping | pass (9-slice & mockup) |

## Assets Authored (18 Recipes + 18 PNGs + 18 `.import` Sidecars)

- Scrollbars (`24x24`, 9-slice `[4,4,4,4]`): `ui_scroll_track`, `ui_scroll_grabber`, `ui_scroll_grabber_hover`, `ui_scroll_grabber_pressed`
- Sliders: `ui_slider_track` (`24x12`, `[4,4,4,4]`), `ui_slider_fill` (`24x12`, `[4,4,4,4]`), `ui_slider_thumb` (`16x24`)
- Toggles (`48x24`, non-color `○` vs `✓` cues): `ui_toggle_off`, `ui_toggle_on`
- Destructive button (`48x48`, 9-slice `[14,14,14,14]`, WCAG AA verified): `ui_btn_destructive_{normal,hover,pressed,focus,disabled}` (`INK` on `TERRA` = `5.06:1`, `INK` on `TERRA_LIGHT` = `7.32:1`, `BARK` on `CREAM_SHADOW` = `6.54:1`)
- Framing & Postcards: `ui_board_frame` (`64x64`, `[18,18,18,18]`), `ui_backdrop_desk` (`160x90`, exact 4x integer scale for `640x360`), `ui_postcard_row` (`48x48`, `[12,12,12,12]`), `ui_stamp_locked` (`48x48`)

## Evidence Paths

- `.conductor/evidence/phase-1/ui_chrome_sheet.png` — Zoomed contact sheet showing all 18 new UI chrome PNGs, `ui_btn_grow_normal` 9-sliced at `120x44` and `120x48` (`m=35,32,13,8`), `ui_board_frame` at `220x180`, and `ui_postcard_row` at `280x56`

## Deviations

| File | Reason |
| --- | --- |
| `art/recipes/ui/ui_backdrop_desk.px.json` | Authored at `160x90` (exact 4x integer scale to `640x360`) instead of `320x180` or `640x360` because `px` CLI enforces `E_BAD_CANVAS` max canvas dimension of `256` px (`8-256`). |
| `assets/art/ui/*.png.import` | Generated automatically by `godot --headless --path . --import` and committed alongside the 18 new PNGs as instructed in the phase brief. |

## Notes

- First test run caught 1 false-positive in `test_sg_ui_9slice_contract.gd` where `ui_btn_destructive_focus` had been listed under corner-only `[GOLD_ACCENT]` ornaments despite drawing a uniform full-perimeter `GOLD_LIGHT` focus ring. Removed `ui_btn_destructive_focus` from `ORNAMENT_ACCENTS` (with inline comment) and re-ran the full verification command cleanly (458/458 passing).
- `ui_board_frame`, `ui_postcard_row`, `ui_slider_track`, and `ui_slider_fill` are validated in `test_sg_ui_9slice_contract.gd` as standalone 9-slice textures; they will be wired into `SgBoardView`, `SgShedSlider`, and `PostcardsPage` in Phases 2–4.
- No out-of-scope files were modified (audio, existing 24x24 icons, brand/boot art, and `games/signal_garden/**` untouched).

## Primary verification

- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Exit code:** `0`
- **Result:** `verified` — format and lint passed with no issues; `458/458` tests passed (`92.4%` line coverage, `83.1%` branch coverage); Godot headless import exited `0`.
- **Guard & visual inspection:** Deterministic guard clean (`0` state violations, `0` secret violations, `0` files outside `Touches`). Visually inspected `.conductor/evidence/phase-1/ui_chrome_sheet.png`: all 18 assets match Warm Garden Morning storybook styling, `ui_toggle_off`/`on` show clear non-color `○`/`✓` glyphs, `ui_btn_grow_normal` renders cleanly at `120×44` and `120×48` (`m=35,32,13,8`), and `ui_board_frame`/`ui_postcard_row` stretch seamlessly.
- **Accepted deviations:** `ui_backdrop_desk.px.json` at `160×90` (exact 4× integer scale for `640×360`, required by `px` CLI 256 px max canvas); Godot-generated `assets/art/ui/*.png.import` sidecars.
- **Checkpoint:** `cd7ea78`
