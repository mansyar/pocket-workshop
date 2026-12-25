# Phase R1 Verification — Review Fixes (Round 1)

- **Track:** `20261225-hero-board-play-ui-redesign` — Redesign the 640×360 play UI around a hero garden board and compact storybook workbench
- **Phase:** `R1` — Review Fixes (Round 1)
- **Date:** `2026-12-25`
- **Branch:** `feat/20261225-hero-board-play-ui-redesign`
- **Base commit:** `231115b97014f42c4ee42ee74c9d1e780747dace`
- **Head commit:** `03ec3d27d75c7f57cdd23c0b9a35356864a6e1b2` (`03ec3d2`)
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format & Lint | `gd-tools check --skip-test` | `0` | Format passed; lint passed with `0` errors / `0` warnings |
| Tests & Coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `462/462` passed (`0` failed, `0` skipped, `12.69s` test run); coverage **92.4% lines**, **83.0% branches** |
| Import | `C:\Godot\godot_console.exe --headless --path . --import` | `0` | Clean headless import |
| Smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | `0` | Clean boot and exit (pre-existing exit ObjectDB/resource warning unchanged) |
| Visual Captures | `C:\Godot\godot_console.exe --path . --rendering-driver opengl3 --resolution 640x360 --script .conductor/evidence/phase-R1/capture_r1.gd` | `0` | Captured 9 fresh `640×360` OpenGL3 PNGs under `.conductor/evidence/phase-R1/`; temporary `.gd` script removed after capture |

## Findings Resolved

| ID | Status | Files | Resolution |
| --- | --- | --- | --- |
| H1 | resolved | `games/signal_garden/ui/play_scene_builder.gd`, `tests/test_sg_play_scene.gd` | Set `ErrorDetailLabel` `custom_minimum_size = Vector2(340, 40)`, `line_spacing = 0`, and removed `clip_text = true` (keeping `AUTOWRAP_WORD_SMART`, `max_lines_visible = 2`, `OVERRUN_TRIM_ELLIPSIS`); also set `ErrorMessageLabel` `line_spacing = 0`. Verified `size = (364.0, 40.0)`, `lines = 2/2` visibly displaying full message in `10_error_queue.png`. |
| H2 | resolved | `games/signal_garden/ui/play_scene_builder.gd`, `tests/test_sg_play_scene.gd` | Refactored `SeedNotePanel` interior (`Rect2(160, 92, 320, 176)` preserved) to put `SeedTitle`/`HintIconLabel` + `SeedCloseButton` (`88×44`) in `SeedHeaderRow` and `HintPictogram` (`64×64`) + `HintTextLabel` (`line_spacing = 0`, `SIZE_EXPAND_FILL`, `max_lines_visible = 5`, no `clip_text`) in `SeedBodyRow` (`108 px` tall). All 20 shipped `CARD_*_HINT` strings fit untruncated (max 4 lines = `80 px` ≤ `108 px`), and Card 1 visibly displays `"flat"` in `09_seed_note.png`. |
| H3 | resolved | `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `tests/test_sg_play_scene.gd` | Removed `clip_text = true` and `OVERRUN_TRIM_ELLIPSIS` from `ConstraintKeepLabel` and `ConstraintMaxLabel`, set `ConstraintRow` min height to `20 px`, vertical-centered both labels, and wired `tooltip_text`. Card 20 displays `"Sleepy stays closed"` (`width = 155.0 px`) beside the lock icon in `01_cards_7x7.png`; Card 14 displays `"Up to 4 tiles"` untruncated. |
| H4 | resolved | `games/signal_garden/ui/play_scene_builder.gd`, `tests/test_sg_play_scene.gd` | Rebalanced `CardsTab` (`custom_minimum_size = Vector2(82, 44)`, `size_flags_stretch_ratio = 0.85`) and `SandboxTab` (`custom_minimum_size = Vector2(102, 44)`, `size_flags_stretch_ratio = 1.15`) with tighter `TabButton` horizontal margins (`left = 6, right = 6, h_separation = 3`). Measured Pixelify Sans 16 px widths: `"Cards"` needs `79 px` (fits `82 px`), `"Sandbox"` needs `97 px` (fits `106 px`). Both render unclipped in all playfield captures. |
| M1 | resolved | `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `tests/test_sg_play_scene.gd` | Added `line_spacing = 0` on `GoalLabel`, set `HeaderPanel`/`SandboxPanel` to `288×76` (`content_margin_left/right = 12, top/bottom = 6`), `TrayPanel` to `288×104` at `y = 128` (`2×44 + 4 + 12 = 104`), `ContextRow` to `y = 236` (all vertical gaps `4 px`, bottom `328 px` exact). Set `GoalLabel.max_lines_visible = 2 if ConstraintRow.visible else 3`. All 20 `CARD_*_GOAL` (including Card 12 at `264 px` width = 2 lines) and all 4 `SG_SANDBOX_*_NOTE` (3 lines) fit untruncated. |
| M2 | resolved | `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `tests/test_sg_play_scene.gd` | Aligned `StatusRow` to `position = Vector2(8.0, 308.0)`, `size = Vector2(296.0, 20.0)` inside `HeroGarden` (global `Rect2(24, 324, 296, 20)`), matching `BoardView`'s exact horizontal inset (`x = 24, width = 296`). |
| M3 | resolved | `.conductor/evidence/phase-R1/*.png` | Re-captured and visually inspected all 9 `640×360` PNGs closing every visual evidence gap (`"flat"`, mid-flourish frame, settled bloomed Card 1, Card 20 full goal + `"Sleepy stays closed"`, Crossroads 3-line goal, `"Sandbox"` unclipped, populated `ErrorDetailLabel`, mid-tick Reduced Motion + Signal Labels ON, and Garden Shed +30% pseudo-l10n `DisplayHint` ellipsis). |
| L1 | resolved | `tests/test_sg_ui_9slice_contract.gd` | Renamed `runtime_unwired` to `standalone_9slice` with accurate comment documenting that all 4 standalone 9-slice textures are wired directly at runtime (`BoardView`, `PostcardsPage`, `SgShedSlider`). |
| L2 | resolved | `games/signal_garden/ui/garden_shed_page.gd` | Added `text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS` and `tooltip_text = tr(KEY_DISPLAY_HINT)` on `DisplayHint`. |
| L4 | resolved | `games/signal_garden/ui/postcards_page.gd`, `games/signal_garden/ui/play_scene_builder.gd`, `tests/test_sg_play_scene.gd` | Aligned overlay dimmer alpha to `0.7` across `PostcardsPage` (`0.55 → 0.7`), `SeedDim` (`0.45 → 0.7`), and `ErrorDim` (`0.45 → 0.7`) to match Garden Shed (`0.7`). |
| L5 | resolved | `tests/test_sg_play_scene.gd` | Added `test_r1_live_layout_labels_tabs_constraints_and_overlays` asserting `StatusRow`/`BoardView` horizontal alignment, `SeedDim`/`ErrorDim` `0.7` alpha, `CardsTab`/`SandboxTab` width fit, `ConstraintKeepLabel` width on Card 20, `ConstraintMaxLabel` width on Card 14, all 20 `CARD_*_GOAL` untruncated, all 20 `CARD_*_HINT` untruncated, all 4 `SG_SANDBOX_*_NOTE` untruncated, and `ErrorDetailLabel` height (`>= 20 px`) and visible lines (`2/2`). |

## Visual Inspection Table

All images captured at native `640×360` with OpenGL3 and visually inspected via `read_file`.

| Capture | State / Scenario | Visual Verification | Status |
| --- | --- | --- | --- |
| `.conductor/evidence/phase-R1/01_cards_7x7.png` | Card 20 (`Grand bloom`), 7×7 grid | `Cards` and `Sandbox` unclipped; full 2-line goal `"Use all eight tile types to bloom three flowers."`; `"Sleepy stays closed"` clearly legible beside lock icon; `StatusRow` aligned with `BoardView` left inset (`x=24`); 2×4 tray clean with `>= 4 px` gaps. | pass |
| `.conductor/evidence/phase-R1/02_cards_starter_2x.png` | Card 1 (`First sprout`), 2× starter grid | `Cards` and `Sandbox` unclipped; 2-line goal crisp; 1 centered tray tile; `StatusRow` aligned with `BoardView`. | pass |
| `.conductor/evidence/phase-R1/03_playback_flourish.png` | Card 1 solved, tick 4 (`has_flourish=true`, `flourishes=1`, `t=0.28s`) | Mid-flourish flower frame visibly unfurling (curved petals mid-animation) beside `CompletionPanel` (`In full bloom`). | pass |
| `.conductor/evidence/phase-R1/04_completion_banner.png` | Card 1 solved, settled (`completed=true`, `bloomed=true`) | Card 1 flower fully bloomed (upright petals) beside `CompletionPanel` (`In full bloom`, `Beautifully grown. Ready for the next card?`), `Every flower is glowing.`, `Grow again`. | pass |
| `.conductor/evidence/phase-R1/05_sandbox.png` | Sandbox (`Crossroads`) | `Cards` and `Sandbox` unclipped; full 3-line goal `"Paths meet at the middle bridge with a filter and a valve ready to adjust."` fits inside `SandboxPanel`; `StatusRow` aligned with `BoardView`. | pass |
| `.conductor/evidence/phase-R1/09_seed_note.png` | Card 1 Seed note overlay | `SeedNotePanel` (`320×176`) shows `Seed note`/`Garden hint` + `Close` header row, integer `64×64` straight tile pictogram, and full hint `"Place a straight tile in the gap. Turn it until it lies flat."` with zero clipping and no ligature bug; `0.7` dimmer matches Garden Shed. | pass |
| `.conductor/evidence/phase-R1/10_error_queue.png` | Load-error queue overlay (2 issues) | Shows `"2 cards could not be opened. You can keep playing the other cards."`, `"Load issue 1 of 2"`, and populated 2-line `ErrorDetailLabel` (`"This card could not be opened. You can keep playing the other cards."`); `0.7` dimmer matches Garden Shed. | pass |
| `.conductor/evidence/phase-R1/11_reduced_motion_labels.png` | Card 20 mid-tick (`tick=1`, `pulses=3`), Reduced Motion ON + Signal Labels ON | Diagnostic cue badges (`Light`, `Water`) clearly visible on active board mid-playback (`Growing...`, `Pause` button active). | pass |
| `.conductor/evidence/phase-R1/12_pseudo_l10n.png` | Garden Shed with stressed long strings (`DisplayHint` extended with `" xoxoxoxo"`) | `DisplayHint` gracefully truncates with ellipsis (`"F11 or Alt+Enter switches too xoxo..."`) without hard-clipping characters; `Sound effect...`, `Borderless...`, and `Fullscreen x...` also ellipsis cleanly. | pass |

## Deviations

- **`CardsTab` / `SandboxTab` minimum widths adjusted from brief suggestion (`76`/`104`) to `82`/`102` (stretch `0.85`/`1.15`):** Exact Pixelify Sans 16 px font measurement showed `"Cards"` + `16 px` icon + `3 px` gap + `6+6` margins requires `79 px`, so `76 px` would have clipped `"Cards"` by `3 px`. `82 + 102 = 184 px <= 188 px` gives both tabs spare horizontal margin (`82 px` for `79 px` needed, `106 px` for `97 px` needed).
- **`HeaderPanel` left/right margins adjusted `14 → 12` and `TrayPanel` height set to `104` at `y = 128`:** Exact font measurement showed `CARD_12_GOAL` wraps to 3 lines at `260 px` width (`14 px` margins) but fits cleanly in 2 lines at `264 px` (`12 px` margins), ensuring all 20 `CARD_*_GOAL` strings stay unclipped with `ConstraintRow` visible. `TrayPanel` needs `104 px` minimum for 2 rows of `44 px` + `4 px` gap + `6+6 px` vertical margins, placing `ContextRow` at `y = 236` and `ActionRow` at `y = 284` with uniform `4 px` vertical gaps.
- **`SeedNotePanel` interior rearranged within exact `320×176` rect:** Font measurement showed the longest shipped hints (`CARD_15_HINT`, `CARD_18_HINT`, `CARD_20_HINT`) wrap to 4 lines (`80 px` tall at `220 px` width), which could not fit beneath both `SeedTitle` (`20 px`) and above `SeedCloseButton` (`44 px`) inside `156 px` inner height. Moving `SeedCloseButton` into `SeedHeaderRow` beside `SeedTitle`/`HintIconLabel` preserves `SEED_NOTE_RECT = Rect2(160, 92, 320, 176)` (`play_scene.gd` untouched, `AC-10` intact) while giving `HintTextLabel` `108 px` height.
- **`L3` intentionally left unchanged** per brief (accepted Phase 2 deviation).

## Notes

- All 6 modified files are strictly within Phase R1 `Touches`: `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `games/signal_garden/ui/garden_shed_page.gd`, `games/signal_garden/ui/postcards_page.gd`, `tests/test_sg_play_scene.gd`, `tests/test_sg_ui_9slice_contract.gd`.
- Out-of-scope paths (`common/ui/storybook_theme.tres`, `board_view*.gd`, `play_scene.gd`, audio, icons, brand, simulation core, Conductor state) were not modified.
- Coverage run artifact: `.gd-tools/artifacts/6933a38a53794197a0c996fb0dadead5/artifacts.json` (`92.4%` lines, `83.0%` branches, `462/462` passed).
- Note on `03_playback_flourish.png`: Card 1 has a single flower that completes on tick 4, where `play_scene_handlers._on_playback_timer_timeout()` calls `apply_run_result()` immediately after `apply_tick_events()`. The capture script re-applied the tick 4 bloom event directly to `BoardView` and advanced `0.28s` so the live frame-2 `sg_flower_bloom_flourish` sprite could be visually verified alongside the completed UI state.

## Primary verification

- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && C:\Godot\godot_console.exe --headless --path . --import && C:\Godot\godot_console.exe --headless --path . --quit-after 2`
- **Exit code:** `0`
- **Result:** `verified` — format and lint passed (`0` issues); `462/462` tests passed (`92.4%` line coverage, `83.0%` branch coverage); Godot headless import and `--quit-after 2` smoke exited `0`.
- **Guard & visual inspection:** Deterministic guard clean (`0` state violations, `0` secret violations, `0` files outside `Touches`). Visually inspected all 9 fresh PNGs under `.conductor/evidence/phase-R1/`: `"Cards"` and `"Sandbox"` unclipped across all screens; Card 20 shows full 2-line goal and `"Sleepy stays closed"`; Crossroads shows full 3-line goal; `StatusRow` aligned with `BoardView` left inset; `SeedNotePanel` shows complete Card 1 hint including `"flat"` with zero ligature bug; `ErrorDetailLabel` populated with 2-line message; `03_playback_flourish.png` (MD5 `7432ABFD...`) shows distinct frame-2 mid-flourish petals vs settled `04_completion_banner.png` (MD5 `7609A9A6...`); `11_reduced_motion_labels.png` shows live diagnostic badges; `12_pseudo_l10n.png` trims `DisplayHint` cleanly with ellipsis.
- **Accepted deviations:** `CardsTab`/`SandboxTab` widths `82/102` (exact Pixelify Sans measurements), `HeaderPanel` `288×76` (`12 px` side margins) + `TrayPanel` `288×104` at `y=128`, `SeedCloseButton` placed in `SeedHeaderRow` preserving `320×176` `SeedNotePanel`, `L3` kept unchanged.
- **Checkpoint:** `1ad5da7`
