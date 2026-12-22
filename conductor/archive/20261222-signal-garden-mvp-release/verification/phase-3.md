# Phase 3 Verification — Signal Garden MVP Release

- **Track:** `20261222-signal-garden-mvp-release`
- **Phase:** 3 — F7 UI modularization and lint-debt retirement
- **Date:** 2026-12-22
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Base commit:** `44cc0f29486b1043f0826d28d89e0ef99a507c17`
- **Head commit:** this final Phase 3 commit (P3.T3 + phase evidence; parent `010ae45`)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| P3.T1 targeted | `gd-tools test tests/test_sg_play_scene.gd --no-cache` | 0 | 56/56 passed; scene behavior, overlays, focus and layout preserved after helper extraction |
| P3.T2 targeted | `gd-tools test tests/test_sg_board_view.gd tests/test_garden_shed_page.gd tests/test_sg_postcards_page.gd --no-cache` | 0 | 32/32 passed; board drawing/snapshot, Garden Shed controls/reset dialog and Postcards page/queue preserved |
| P3.T2 controller + policy targeted | `gd-tools test tests/test_sg_play_controller.gd tests/test_sg_play_scene.gd tests/test_sg_board_view.gd tests/test_garden_shed_page.gd tests/test_sg_postcards_page.gd tests/test_ui_lint_policy.gd --no-cache` | 0 | 148/148 passed; facade/helper behavior and lint-policy contract pass (2 new contract tests) |
| Verification (exact) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Format/lint clean; 427/427 tests passed; 92.4% line / 83.1% branch coverage; headless import clean |
| Headless import (logged replay) | `godot --headless --path . --import` | 0 | Godot 4.8 import completed cleanly; generated/verified `.gd.uid` siblings |
| Windows visual capture | `godot --path . --rendering-driver opengl3 --resolution 640x360 --script C:\Users\Ansyar\AppData\Local\Temp\opencode\sg_phase3_capture.gd` | 0 | Eight 640×360 PNGs and state/focus log captured for Cards, Sandbox, Garden Shed, reset confirm, Postcards, Seed Note, and load-error queue |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| FR-5 / AC-5 | Cohesive helper modules extracted from large production UI scripts; no production UI script retains file-level `max-file-lines` or `max-returns`; remaining `max-public-methods` limited to documented public facades; format, lint, full tests and visual capture pass | Extracted modules listed below; `tests/test_ui_lint_policy.gd`; `gd-tools check --skip-test`; `.conductor/evidence/phase-3/f7/gate-final.log`; `.conductor/evidence/phase-3/f7/windows-capture.log`; screenshots `f7/01`–`f7/08` | verified |
| NFR-4 | Extracted UI modules are typed, cohesive and behavior-preserving; gameplay-core logic is not hidden by suppressions; coverage exclusions are not expanded | Helpers take typed `SgPlayScene`/`SgPlayController`/`SgBoardView` facade parameters and typed locals/returns; `gd-tools.toml` unchanged; extracted helper modules are measured by coverage and overall coverage remains 92.4% lines / 83.1% branches | verified |
| AC-15 | Exact full verification command passes with coverage ≥80% lines / ≥70% branches; headless import clean | `.conductor/evidence/phase-3/f7/gate-final.log` (exit 0, 427/427 tests, 92.4% lines, 83.1% branches); `.conductor/evidence/phase-3/f7/import-final.log` | verified |
| AC-16 | Accessibility/visual contracts confirm palette-only art, 44×44 targets, safe-area layout, nearest-neighbour presentation and keyboard/Esc/Back flows after UI changes | Existing `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd`, scene/page/focus tests pass in full 427-test run; Windows captures `f7/01_cards_main.png` … `f7/08_error_queue_second.png`; focus log shows overlay/page entry and restoration | verified (automated); manual device/accessibility checks remain pending |

## Evidence Paths

- `.conductor/evidence/phase-3/f7/gate-final.log` — exact verification command output (format/lint, 427 tests, coverage, exit 0); uncommitted.
- `.conductor/evidence/phase-3/f7/targeted-tests.log` — combined targeted UI and lint-policy test run (148/148); uncommitted.
- `.conductor/evidence/phase-3/f7/import-final.log` — headless Godot import output; uncommitted.
- `.conductor/evidence/phase-3/f7/windows-capture.log` — Windows 640×360 capture state and focus-owner log; uncommitted.
- `.conductor/evidence/phase-3/f7/01_cards_main.png` — main Cards scene with 8-tile tray; uncommitted.
- `.conductor/evidence/phase-3/f7/02_sandbox.png` — Sandbox tab (`two_brooks` seed); uncommitted.
- `.conductor/evidence/phase-3/f7/03_garden_shed.png` — Garden Shed page with focus on `MasterSlider`; uncommitted.
- `.conductor/evidence/phase-3/f7/04_garden_shed_reset_confirm.png` — reset confirmation overlay with focus on `ResetCancelButton`; uncommitted.
- `.conductor/evidence/phase-3/f7/05_postcards.png` — Postcards scrapbook with unlocked/locked rows and focus on `PostcardsBackButton`; uncommitted.
- `.conductor/evidence/phase-3/f7/06_seed_overlay_focus.png` — Seed Note overlay with focus on `SeedCloseButton`; uncommitted.
- `.conductor/evidence/phase-3/f7/07_error_queue_first.png` — load-error overlay first entry (`Load issue 1 of 2`) with focus on `ErrorPanel`; uncommitted.
- `.conductor/evidence/phase-3/f7/08_error_queue_second.png` — load-error overlay second entry (`2 of 2`) with focus on `ErrorNextButton`; uncommitted.
- `.conductor/evidence/phase-3/f7/bad_cards/` — two malformed card JSON fixtures used only for the error-queue capture; uncommitted.
- Scratch capture harness `C:\Users\Ansyar\AppData\Local\Temp\opencode\sg_phase3_capture.gd` — outside the repository and not scanned by lint/coverage; not committed.

## Deviations

- None. All changes are within the Phase 3 Touch set (`games/signal_garden/ui/**`, `tests/**`) plus the allowed phase evidence file and gitignored `.conductor/evidence/phase-3/` artifacts. New `.gd.uid` siblings are inside the Touch set.

## Notes

- Task commits: P3.T1 `ad85206`, P3.T2 `010ae45`; P3.T3 and this evidence file are in the final Phase 3 commit (parent `010ae45`).
- Extracted scene modules: `play_scene_audio.gd` (audio cues/pulse hum delegate), `play_scene_builder.gd` (interface/overlay construction and static asset mapping), `play_scene_focus.gd` (focus chains, neighbor wiring, keyboard shortcuts), `play_scene_handlers.gd` (control/overlay/navigation handlers), `play_scene_refresh.gd` (view/tab/header/tray/board/status/overlay refresh), `play_scene_state.gd` (controller/profile lifecycle wiring). `play_scene.gd` reduced from 2221 to 675 lines and all suppressions removed.
- Extracted controller modules: `play_controller_load.gd` (card discovery/loading/error catalog), `play_controller_navigation.gd` (tab/seed/card navigation), `play_controller_selection.gd` (selection queries/editing), `play_controller_board_actions.gd` (board mutations/undo/reset), `play_controller_playback.gd` (Grow/playback/completion), `play_controller_status.gd` (status/validation/hint/accessibility). `play_controller.gd` reduced from 1561 to 986 lines and retains only a documented `max-public-methods` facade suppression.
- Extracted board modules: `board_view_art.gd` (pure geometry/art mapping), `board_view_painter.gd` (drawing/cue layout with dictionary texture lookup retiring 27-return branch), `board_view_snapshot.gd` (render snapshot builder). `board_view.gd` reduced from 1421 to 660 lines and retains only a documented `max-public-methods` facade suppression.
- Extracted page modules: `garden_shed_slider.gd` and `garden_shed_toggle.gd` (custom controls with keyboard/mouse behavior); `postcards_page_widgets.gd` (`PostcardLoadError`, `EntryRow`, `LockedStamp`). `garden_shed_page.gd` reduced from 1003 to 772 lines and `postcards_page.gd` from 843 to 778 lines; `garden_shed_page.gd` has no suppression, `postcards_page.gd` retains only a documented `max-public-methods` facade suppression.
- Retained `max-public-methods` suppressions (allowlisted in `tests/test_ui_lint_policy.gd`, each with adjacent justification comment):
  - `games/signal_garden/ui/play_controller.gd` — intentional public controller API facade consumed by scene, tests, and future screens; implementation delegated to `play_controller_*` helpers.
  - `games/signal_garden/ui/board_view.gd` — intentional public view facade exposing mapping constants/static helpers, state setters, input handling, and snapshot/cue accessors consumed by scene/tests; implementation delegated to `board_view_*` helpers.
  - `games/signal_garden/ui/postcards_page.gd` — intentional public page facade exposing lifecycle, entry accessors, and load-error queue API consumed by scene/tests; widgets delegated to `postcards_page_widgets.gd`.
- No production UI script contains a file-level suppression mentioning `max-file-lines` or `max-returns`. No coverage exclusions were added to `gd-tools.toml`; coverage moved from 93.7% lines / 87.3% branches to 92.4% lines / 83.1% branches because extracted helper modules are now measured by coverage while still comfortably above the 80%/70% gates.
- Windows capture log confirms focus handoff parity: Garden Shed opens on `MasterSlider`, reset confirm on `ResetCancelButton`, cancel restores `ResetProgressButton`, page close restores `GardenShedButton`; Postcards opens on `PostcardsBackButton`, back restores `PostcardsButton`; Seed Note opens on `SeedCloseButton`, close restores `HintButton`; error overlay opens on `ErrorPanel`, next moves focus to `ErrorNextButton` and queue position advances from 1 of 2 to 2 of 2.
- Audio wiring and layout parity remain covered by the targeted scene/page tests and full suite; screenshots visually inspected for Cards, Sandbox, Garden Shed, reset confirm, Postcards, Seed Note, and both error-queue entries at 640×360. Human audio listening, external playtest, physical Android device QA, and release signing remain pending as documented by the track.

## Primary verification

- Date: 2026-12-22
- Reported commits: `ad85206`, `010ae45`, `435171c`
- Guard: `phase_guard.py --track 20261222-signal-garden-mvp-release --phase 3 --reported-commits ad85206,010ae45,435171c` returned `ok: true` with no state, secret, or outside-touch violations, clean working tree, and `can_squash: true`.
- Exact verification: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` exited 0. Format/lint passed clean; 427/427 tests passed; coverage 92.4% lines / 83.1% branches; headless import clean.
- Independent inspection: `rg` confirmed no production UI script retains `max-file-lines` or `max-returns`; only documented facade allowlist files (`board_view.gd`, `play_controller.gd`, `postcards_page.gd`) retain `max-public-methods`, matching `tests/test_ui_lint_policy.gd`. `gd-tools.toml`, `project.godot`, `export_presets.cfg`, `common/`, and Conductor state were unchanged. Extracted modules are cohesive and typed; largest facade is `play_controller.gd` at 986 lines.
- Visual spot-check: primary viewed `.conductor/evidence/phase-3/f7/01_cards_main.png` and `05_postcards.png`; 640x360 Storybook layout, eight-tile tray, focus treatment, and postcard rows render without regression.
- Accepted: FR-5, NFR-4, AC-5 verified; AC-15 automated gate verified; AC-16 automated visual/contract checks verified with manual device/accessibility checks still pending. Human audio listening, external playtest, physical Android device QA, and release signing remain pending manual checks.
