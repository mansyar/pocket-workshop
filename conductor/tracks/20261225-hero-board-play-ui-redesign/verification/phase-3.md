# Phase 3 Verification — Hero-Board 640×360 Play Scene, Sandbox Shortcuts & Overlays

- **Track:** `20261225-hero-board-play-ui-redesign` — Redesign the 640×360 play UI around a hero garden board and compact storybook workbench
- **Phase:** `3` — Hero-Board 640×360 Play Scene, Sandbox Shortcuts & Overlays
- **Date:** `2026-12-25`
- **Branch:** `feat/20261225-hero-board-play-ui-redesign`
- **Base commit:** `39c0030a9177738b5509f020a0bbc4a8d755f4fe`
- **Head commit:** `fb1a60dd0d9b6809da7af9d81909ef0869ecf14c` (`fb1a60d`)
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format & Lint | `gd-tools check --skip-test` | `0` | Format passed; lint passed with `0` errors / `0` warnings across 78 files |
| Tests & Coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `461/461` passed (`0` failed, `0` skipped, `13.66s`); coverage **92.4% lines**, **83.1% branches** |
| Import | `godot --headless --path . --import` | `0` | Clean headless import |
| Smoke | `godot --headless --path . --quit-after 2` | `0` | Clean boot and exit |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-2 | On 640×360, `HeroGarden` occupies `(16, 16, 312, 328)` and `Workbench` occupies `(336, 16, 288, 328)` within 16 px safe margins; unified header `Prev`/`Next` navigation for Cards and Sandbox; 2×4 tray (`<= 4` tiles centered on 1 row). | `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `tests/test_sg_play_scene.gd` (`test_scene_loads_headlessly_with_required_nodes_theme_variations_sizes_and_layout`, `test_eight_tile_tray_fits_safe_area_on_cards_and_sandbox`, `test_sandbox_tab_stops_playback_shows_live_board_and_return_preserves_state`) | verified |
| AC-5 | `ui_backdrop_desk.png` wired on `Background` (`TextureRect`), `SandboxPanel` applied in Sandbox mode, `BoardView.set_sandbox(sandbox)` wired, `ui_icon_undo.png` / `ui_icon_reset.png` wired, and duplicate `ActiveTabMarker` `ColorRect` removed. | `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `tests/test_sg_play_scene.gd`, `tests/test_ui_lint_policy.gd` | verified |
| AC-6 | Every visible interactive control in `SgPlayScene` has size `>= 44×44` and `>= 4 px` gap from siblings; icon buttons (`Undo`, `Reset`/`Clear`, `Hint`, `Turn`, `Remove`, `Prev`/`Next`, `Postcards`, `GardenShed`) use crisp icon + tooltip to prevent clipping. | `_assert_visible_buttons_hit_targets_and_gaps()` in `tests/test_sg_play_scene.gd` (run in Cards and Sandbox) | verified |
| AC-9 | `Space` triggers Grow/Pause/Resume and `Ctrl+Z` triggers Undo in Sandbox mode while `H` (Hint) stays disabled in Sandbox; focus chain follows Hero Garden → Workbench order. | `games/signal_garden/ui/play_scene_focus.gd`, `tests/test_sg_play_scene.gd` (`test_keyboard_shortcuts_focus_order_and_equivalent_visible_buttons`, `test_sandbox_garden_shed_pause_resume_escape_and_back_request`, `test_focus_neighbors_are_scoped_to_visible_active_layer`) | verified |
| AC-10 | `SeedNotePanel` fits snugly at `(160, 92, 320, 176)` with nearest-neighbor `64×64` (2×) tile pictogram; `ErrorDetailLabel` wraps across 2 lines (`AUTOWRAP_WORD_SMART`, `max_lines_visible = 2`) with friendly message first and filename deemphasized to tooltip. | `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `tests/test_sg_play_scene.gd` (`test_scene_loads_headlessly_with_required_nodes_theme_variations_sizes_and_layout`, `test_load_error_overlay_queue_controls_inspect_every_entry_in_order_across_reload`) | verified |

## Evidence Paths

- Verification report: `conductor/tracks/20261225-hero-board-play-ui-redesign/verification/phase-3.md`
- Test artifacts: `.gd-tools/artifacts/11b9d455ae9d45f5a751400c8492628f/artifacts.json`

## Deviations

- `CompletionPanel` occupies `(336, 64, 288, 128)` (covering `HeaderPanel` + `TrayPanel` while `completion_visible`, hiding `_tray_panel` cleanly during win state) instead of `(336, 64, 288, 68)`. Exact Pixelify Sans 16 px font measurements (`line_height = 20.0`, `"In full bloom"` `91 px` + `"Postcard saved"` `126 px`, `"Beautifully grown. Ready for the next card?"` wrapping to `2` lines only at `>= 200 px` width) showed `288×68` with side-by-side `44×44` buttons could only fit 1 line of `CompletionNote` and clipped `CompletionPostcardSavedLabel`.
- `GrowButton`, `TabButton`, `SlotButton`, `HeaderPanel`/`SandboxPanel`, `CompletionPanel`, and `SeedNotePanel` apply duplicated stylebox overrides in `play_scene_builder.gd` / `play_scene_refresh.gd` to fit compact Option A heights/widths without editing `common/ui/storybook_theme.tres` (outside Phase 3 Touches) or warping 9-slice `texture_margin`s.
- No changes were needed in `common/i18n/sg_strings.csv`, `games/signal_garden/ui/play_scene.tscn`, or `tests/test_mvp_qa_sweep.gd`.

## Notes

- All 6 modified files are strictly within Phase 3 Touches (`play_scene.gd`, `play_scene_audio.gd`, `play_scene_builder.gd`, `play_scene_focus.gd`, `play_scene_refresh.gd`, `tests/test_sg_play_scene.gd`).
- `ErrorDetailLabel` shows the friendly translated message directly and keeps the formatted `SG_LOAD_ERROR_QUEUE_ITEM` (`filename (message)`) in `tooltip_text`, preserving `SG_LOAD_ERROR_QUEUE_ITEM` format compatibility for `PostcardsPage` until Phase 4.
- `tests/test_ui_lint_policy.gd` and `tests/test_mvp_qa_sweep.gd` both passed as part of the full 461-test suite.
- Visual 640×360 screenshot captures across all live states (including +30% pseudo-localized stress pass) are scheduled in Phase 4 (`P4.T4`).

## Primary verification

- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Exit code:** `0`
- **Result:** `verified` — format and lint passed (`0` issues); `461/461` tests passed (`92.4%` line coverage, `83.1%` branch coverage); Godot headless import and `--quit-after 2` smoke exited `0`.
- **Guard check:** Deterministic guard clean (`0` state violations, `0` secret violations, `0` files outside `Touches`).
- **Accepted deviations:** (1) `CompletionPanel` sized `(336, 64, 288, 128)` (hiding `TrayPanel` during win state) to fit Pixelify Sans 16 px text cleanly above `44×44` action buttons; (2) duplicated stylebox `content_margin` overrides inside `play_scene_builder.gd`/`play_scene_refresh.gd` to avoid editing `storybook_theme.tres` outside Phase 3 `Touches`.
- **Checkpoint:** `fb1a60d`
