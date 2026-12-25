# Review: Redesign the 640×360 Play UI Around a Hero Garden Board and Compact Storybook Workbench

- **Track:** `20261225-hero-board-play-ui-redesign`
- **Type:** `feature`
- **Branch:** `feat/20261225-hero-board-play-ui-redesign`
- **Range:** `afe055a3ed7d4ad4887994543077be22f86bb397..f1c840fe8daf2c2f9c6af6eb200df558b7edc5d4`
- **Date:** `2026-12-26T08:05:38+11:00`
- **Verdict:** `PASS`

## Summary

Independent read-only review by `antigravity:gemini-helium` found **0 Critical, 4 High, 3 Medium, and 5 Low** findings. The `px` UI chrome assets, Warm Garden Morning theme foundation, integer board scaling, RM-16 flourish timing, Garden Shed ergonomics, and Postcards scrapbook are all high quality and cleanly within scope. Four High-severity layout regressions introduced in Phase 3 (`play_scene_builder.gd`) leave real English UI text blank, missing, or clipped across live 640×360 captures, blocking `AC-1` (visual check of `"flat"`), `AC-6`, `AC-10`, and `NFR-3`. All fixable findings (`H1`–`H4`, `M1`–`M3`, `L1`, `L2`, `L4`, `L5`) are assigned to `Phase R1: Review Fixes`.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| Format & Lint | `gd-tools check --skip-test` | pass | `verification/integrated.md` (reused @ `da5b158`) |
| Unit + Contract + Coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass — `461/461`, `92.4%` lines / `83.0%` branches | `verification/integrated.md` |
| Import / Typecheck | `C:\Godot\godot_console.exe --headless --path . --import` | pass | `verification/integrated.md` |
| Smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | pass | `verification/integrated.md` |
| Build / Windows | `C:\Godot\godot_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (`105,348,400` bytes) | `verification/integrated.md` |
| Build / Android | `C:\Godot\godot_console.exe --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (`78,718,905` bytes) | `verification/integrated.md` |
| Visual | 18 UI chrome assets + 12 live 640×360 OpenGL3 screenshots | defects found (`H1`–`H4`, `M1`–`M3`) | `.conductor/evidence/phase-1/ui_chrome_sheet.png`, `.conductor/evidence/phase-4/` |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 / AC-1 | P1.T2, P1.T3, R1.T1 | `test_sg_theme_contract.gd`; `02_cards_starter_2x.png`, `05_sandbox.png`, `09_seed_note.png` (`"flat"`, `"flower"`, `"filter"` clean) | covered |
| FR-2 / AC-2 | P3.T1, P3.T3, R1.T1 | `test_sg_play_scene.gd`; `01_cards_7x7.png`, `05_sandbox.png` (`StatusRow` aligned, constraints visible) | covered |
| FR-3 / AC-3 | P2.T1, P2.T2 | `test_sg_board_view.gd`; `01_cards_7x7.png`, `02_cards_starter_2x.png`, `09_seed_note.png` | covered |
| FR-4 / AC-4 | P1.T1, P1.T3 | `test_sg_ui_9slice_contract.gd`; `ui_chrome_sheet.png` | covered |
| FR-5 / AC-5 | P2.T2, P3.T1, P4.T1, P4.T2 | `test_sg_play_scene.gd`, `test_garden_shed_page.gd`, `test_sg_postcards_page.gd` | covered |
| FR-6 / AC-6 | P3.T1, P3.T3, R1.T1, R1.T2 | `test_sg_play_scene.gd`; `"Cards"`/`"Sandbox"` unclipped, all 20 goals + 4 notes fit | covered |
| FR-7 / AC-7 | P4.T1, P4.T3 | `test_garden_shed_page.gd`; `06_garden_shed.png`, `07_garden_shed_reset_confirm.png`, `12_pseudo_l10n.png` | covered |
| FR-8 / AC-8 | P4.T2, P4.T3 | `test_sg_postcards_page.gd`; `08_postcards.png` | covered |
| FR-9 / AC-9 | P3.T2, P3.T3 | `play_scene_focus.gd`; `test_sg_play_scene.gd` | covered |
| FR-10 / AC-10 | P3.T2, P3.T3, R1.T1 | `09_seed_note.png` (all 20 hints fit), `10_error_queue.png` (`2/2` lines) | covered |
| FR-11 / AC-11 | P2.T1, P2.T3, R1.T3 | `test_sg_board_view.gd`, `test_sg_art_contract.gd`, `03_playback_flourish.png` | covered |
| FR-12 / AC-12 | P1.T2, P1.T3 | `test_sg_ui_9slice_contract.gd`; live `GrowButton` captures clean | covered |
| NFR-1..NFR-5 / AC-13 | P1–P4 | `verification/integrated.md`; zero out-of-scope edits | covered |

## Findings

### Critical

- none

### High

- **H1 — `ErrorDetailLabel` collapses to a completely blank row in the load-error overlay**
  - **File:** `games/signal_garden/ui/play_scene_builder.gd:591-603`
  - **What:** In `10_error_queue.png`, the area between `"Load issue 1 of 2"` and the buttons row is blank cream space despite `friendly_detail` being assigned.
  - **Why:** `ErrorDetailLabel` sets `AUTOWRAP_WORD_SMART`, `OVERRUN_TRIM_ELLIPSIS`, `clip_text = true`, and `max_lines_visible = 2` with no `custom_minimum_size.y`, while `ErrorMessageLabel` has `SIZE_EXPAND_FILL` and crushes it to `0 px`.
  - **Fix:** Give `scene._error_detail_label` `custom_minimum_size = Vector2(340, 40)` with `line_spacing = 0` (removing `clip_text = true` or sizing cleanly inside `ErrorPanel` `400×200`).
  - **Requirement:** FR-10, AC-10
  - **Test gap:** `test_sg_play_scene.gd` does not assert `size.y >= 20` and `get_visible_line_count() >= 1`.

- **H2 — `SeedNotePanel` truncates Card 1's 61-character hint to a single line**
  - **File:** `games/signal_garden/ui/play_scene_builder.gd:544-550`
  - **What:** In `09_seed_note.png`, `CARD_01_HINT` (`"Place a straight tile in the gap. Turn it until it lies flat."`) renders as `"Place a straight tile in the..."`, hiding `"flat"`.
  - **Why:** `HintTextLabel` uses `custom_minimum_size = Vector2(180, 40)`, `clip_text = true`, default `line_spacing = 2`, and no `SIZE_EXPAND_FILL`; 2 lines need `~42 px`, triggering ellipsis on line 1.
  - **Fix:** Add `line_spacing = 0` and `size_flags_vertical = Control.SIZE_EXPAND_FILL`, remove `clip_text = true`, and ensure all 20 `CARD_*_HINT` strings fit untruncated (increase `SeedNotePanel` slightly only if needed for longest hints).
  - **Requirement:** FR-10, AC-10, AC-1
  - **Test gap:** No assertion checking `HintTextLabel.get_visible_line_count() == get_line_count()`.

- **H3 — `ConstraintKeepLabel` and `ConstraintMaxLabel` collapse to `0 px` width**
  - **File:** `games/signal_garden/ui/play_scene_builder.gd:245-261`
  - **What:** In `01_cards_7x7.png` and `11_reduced_motion_labels.png`, Card 20 shows a bare lock icon with no `"Sleepy stays closed"` label beside it (same mechanism affects `ConstraintMaxLabel`).
  - **Why:** `clip_text = true` + `OVERRUN_TRIM_ELLIPSIS` gives both labels minimum width `0.0`, so `ConstraintSpacer` (`SIZE_EXPAND_FILL`) squashes them to `0 px`.
  - **Fix:** Remove `clip_text = true` and `OVERRUN_TRIM_ELLIPSIS` from `ConstraintKeepLabel` and `ConstraintMaxLabel` (keeping short labels visible and tooltips intact).
  - **Requirement:** FR-2, NFR-3
  - **Test gap:** No test asserting `ConstraintKeepLabel.size.x > 0` on Card 20 or `ConstraintMaxLabel.size.x > 0` on Card 14.

- **H4 — `SandboxTab` clips `"Sandbox"` to `"Sandbo"` on every playfield screen in English**
  - **File:** `games/signal_garden/ui/play_scene_builder.gd:454-476`
  - **What:** Every playfield capture renders `"Sandbo"` with the trailing `"x"` clipped off.
  - **Why:** `NavRow` splits `188 px` evenly (`94 px` each) between `CardsTab` and `SandboxTab`; margins/icon/gap leave only `58 px` for `"Sandbox"` (`~65 px` in Pixelify Sans 16 px).
  - **Fix:** Balance `CardsTab` vs `SandboxTab` (`size_flags_stretch_ratio` + `custom_minimum_size`) and tighten horizontal `TabButton` padding (`left=6, right=6, h_separation=3`) so both tabs fit cleanly with margin to spare.
  - **Requirement:** FR-6, AC-6
  - **Test gap:** No test checking tab width fits icon + full `"Cards"` / `"Sandbox"` text.

### Medium

- **M1 — `GoalLabel` truncates shipped English copy on Card 20 and Crossroads**
  - **File:** `games/signal_garden/ui/play_scene_builder.gd:214-234`
  - **What:** Card 20 shows `"Use all eight tile types to bloom..."` and Crossroads shows `"Paths meet at the middle bridge with a filter and a valve ready..."`.
  - **Why:** `HeaderPanel` (`288×68`) leaves only `38 px` for `GoalLabel` when `ConstraintRow` is visible, and `max_lines_visible = 2` caps the 3-line Crossroads note.
  - **Fix:** Add `line_spacing = 0` on `GoalLabel` and slightly rebalance vertical heights inside `Workbench` (e.g. `HeaderPanel` `288×76`, `TrayPanel` `288×100`), allowing 3 lines when `ConstraintRow` is hidden (Sandbox) and 2 unclipped lines with `ConstraintRow` visible.
  - **Requirement:** FR-2, FR-6, AC-6
  - **Test gap:** No sweep checking all 20 `CARD_*_GOAL` and 4 `SG_SANDBOX_*_NOTE` strings fit without truncation.

- **M2 — `StatusRow` text touches the left desk bevel border**
  - **File:** `games/signal_garden/ui/play_scene_builder.gd:330-331`, `games/signal_garden/ui/play_scene_refresh.gd:287-288`
  - **What:** Status text renders flush against the dark left edge of the inner safe area in all 8 playfield captures.
  - **Why:** `BoardView` is inset `8 px` inside `HeroGarden` (`x=8, w=296`), while `StatusRow` spans `x=0, w=312`.
  - **Fix:** Match `BoardView`'s horizontal inset: `position = Vector2(8.0, 308.0)`, `size = Vector2(296.0, 20.0)` in both files.
  - **Requirement:** FR-2, AC-2
  - **Test gap:** No geometry test verifying `StatusRow` aligns horizontally with `BoardView`.

- **M3 — Incomplete visual confirmation for `"flat"`, mid-flourish frame, settled Card 1 bloom, and active Signal Labels**
  - **File:** `.conductor/evidence/phase-4/` (`03_playback_flourish.png`, `04_completion_banner.png`, `09_seed_note.png`, `11_reduced_motion_labels.png`)
  - **What:** `03_playback_flourish.png` had `pulses=0 flourishes=0`; `04_completion_banner.png` captured Card 1 still on its bud sprite; `09_seed_note.png` clipped before `"flat"`; `11_reduced_motion_labels.png` was captured idle at tick 0.
  - **Why:** Re-capturing after fixing `H1`–`H4` closes every visual evidence gap cleanly.
  - **Fix:** Re-capture fresh screenshots advancing properly through timer ticks/completion to show mid-flourish frame, settled bloomed Card 1, untruncated Card 1 seed note showing `"flat"`, Card 20 showing `"Sleepy stays closed"`, Card 20 / Crossroads full goals, `"Sandbox"` unclipped, populated `ErrorDetailLabel`, and mid-tick Reduced Motion + Signal Labels ON.
  - **Requirement:** AC-1, AC-11, NFR-4
  - **Test gap:** Visual evidence only.

### Low

- **L1 — Stale `runtime_unwired` variable in `tests/test_sg_ui_9slice_contract.gd:174-179`:** `ui_board_frame`, `ui_postcard_row`, `ui_slider_track`, and `ui_slider_fill` are all wired at runtime now; rename/comment accurately as `standalone_9slice`.
- **L2 — Right-edge clip on `DisplayHint` under +30% pseudo-l10n (`games/signal_garden/ui/garden_shed_page.gd:359-364`):** `"F11 or Alt+Enter switches too xoxo"` clips the trailing `"o"` in `12_pseudo_l10n.png`; add `OVERRUN_TRIM_ELLIPSIS` and `tooltip_text`.
- **L3 — `locked_marker_rect()` uses `1:2` (`16×16`) scaling on `1×` boards (`games/signal_garden/ui/board_view_painter.gd:116-134`):** Accepted Phase 2 deviation and visually clean; optional native `16×16` lock badge asset can be captured as a future art follow-up rather than changed in R1.
- **L4 — Inconsistent overlay dimmer opacity across pages (`games/signal_garden/ui/postcards_page.gd:144`, `play_scene_builder.gd`):** Align `PostcardsPage` (`0.55`) and `SeedDim`/`ErrorDim` (`0.45`) to `0.65`–`0.7` to match Garden Shed (`0.7`).
- **L5 — Strengthen live-layout label assertions in `tests/test_sg_play_scene.gd`:** Assert `SandboxTab` text fit, `ConstraintKeepLabel.size.x > 0`, `GoalLabel` fit across shipped cards/seeds, `HintTextLabel` full line visibility, `ErrorDetailLabel` height/line visibility, and `StatusRow` horizontal alignment.

## Round 2 Delta Re-Review

Independent delta re-review by a fresh `antigravity:gemini-helium` reviewer audited `f671d18..f1c840f` (code commit `1ad5da7`, 6 Phase R1 `Touches` files). Verdict: **PASS** — 0 Critical, 0 High, 0 Medium, 0 Low, no new findings.

| ID | Status | Round 2 Evidence |
| --- | --- | --- |
| H1 | fixed | `ErrorDetailLabel` (`custom_minimum_size = Vector2(340, 40)`, `line_spacing = 0`, no `clip_text`); `10_error_queue.png` shows 2/2 lines |
| H2 | fixed | `SeedCloseButton` moved into `SeedHeaderRow`, `HintTextLabel` expanded; `09_seed_note.png` shows full hint including `"flat"`; all 20 hints tested |
| H3 | fixed | `clip_text`/`OVERRUN_TRIM_ELLIPSIS` removed from constraint labels; Card 20 shows `"Sleepy stays closed"`, Card 14 shows `"Up to 4 tiles"` |
| H4 | fixed | `CardsTab`/`SandboxTab` `82/102` min width (stretch `0.85/1.15`); `"Cards"` and `"Sandbox"` unclipped across all captures |
| M1 | fixed | `HeaderPanel` `288×76` (`12 px` side margins), `GoalLabel` `line_spacing = 0`, `TrayPanel` `288×104`; all 20 goals + 4 notes fit |
| M2 | fixed | `StatusRow` aligned to `Vector2(8, 308)`, `Vector2(296, 20)` matching `BoardView` inset |
| M3 | fixed | All 9 fresh `640×360` PNGs under `.conductor/evidence/phase-R1/` visually verified (`03_playback_flourish.png` frame-2 petals vs `04_completion_banner.png` settled bloom; `11_reduced_motion_labels.png` live badges) |
| L1 | fixed | `runtime_unwired` renamed `standalone_9slice` in `test_sg_ui_9slice_contract.gd` |
| L2 | fixed | `OVERRUN_TRIM_ELLIPSIS` + tooltip added on `DisplayHint`; verified in `12_pseudo_l10n.png` |
| L3 | accepted | Accepted Phase 2 deviation (`1:2` `16×16` lock marker on `1×` boards) left untouched |
| L4 | fixed | `PostcardsPage`, `SeedDim`, and `ErrorDim` aligned to `0.7` opacity matching Garden Shed |
| L5 | fixed | `test_r1_live_layout_labels_tabs_constraints_and_overlays` added in `test_sg_play_scene.gd` |

## Overrides

- none

## Plan compliance

All 4 phases (`46/46` tasks) are marked verified with checkpoints (`cd7ea78`, `3e4c939`, `fb1a60d`, `da5b158`) and committed evidence. Zero edits occurred outside phase `Touches` (except accepted deviations). Protected out-of-scope paths (`assets/audio/`, `tools/audio/`, `autoload/audio_director.gd`, existing `ui_icon_*`, `ui_wordmark_*`, `assets/art/brand/`, `assets/art/boot/`, `postcard_illustration.gd`, `games/signal_garden/core/`) are untouched.

## Out of scope

- `L3` (optional native `16×16` lock-badge sprite) is an accepted Phase 2 deviation and stays out of scope for R1.

## Debt

- none deferred; `H1`–`H4`, `M1`–`M3`, `L1`, `L2`, `L4`, and `L5` are all assigned to `Phase R1: Review Fixes`.

## Doc sync

`none` — `tech-stack.md` was already synchronized at `f671d18`; Phase R1 only resolved layout regressions inside existing documented contracts.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLOCK | 0 | 4 | 3 | 5 | 0 |
| 2 | PASS | 0 | 0 | 0 | 0 | 11 |
