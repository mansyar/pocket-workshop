# Review: Build the playable Signal Garden board and custom Storybook Garden UI/HUD

- **Track:** `20261221-signal-garden-board-ui`
- **Type:** `feature`
- **Branch:** `feat/20261221-signal-garden-board-ui`
- **Range:** `36deeb0949a1b1b45004f25662605742a5fbede0..868a70f81932e8de7c324b2be7a147245ffd5ef8`
- **Date:** `2026-12-21T21:52:55+11:00`
- **Verdict:** `PASS WITH FINDINGS`

## Summary

The track delivers a cohesive, well-structured, and thoroughly verified first playable Signal Garden preview at 640×360 with a pure typed `SgPlayController`, custom `storybook_theme.tres`, initial `px` art and layered flower cues, four solvable schema-v1 dev cards, externalized English strings, boot-card retirement, clean exports, and honest documentation. The RM-2 simulation core (`games/signal_garden/core/`) is untouched, coverage exclusions apply only to `play_scene.gd` and `board_view.gd`, and commits after the verified code checkpoint `e5247ed` touch only `conductor/` state.

Round 1 found **3 Medium** (F1–F3) and **4 Low** (F4–F7) findings with 0 Critical/High. All six actionable findings F1–F6 were fixed in Phase R1 (checkpoint `e5247ed`, commit `421208d`) with regression tests and 19 refreshed runtime screenshots; F7 was honestly deferred to RM-5/RM-7. A fresh Round 2 delta re-review verified F1–F6 resolved and F7 deferred, with **0 Critical, 0 High, 0 Medium**, and two new optional **Low** observations (F8 modal focus hand-off, F9 `StatusRow` multi-locale spacing) that can roll into RM-5 alongside F7. No further code fixes are required before PR creation. The physical Android device and scripted emulator touch check are honestly recorded under the workflow manual exception.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| test | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (recorded) | 255/255 tests passed in 2.74s (`phase-R1.md` at `e5247ed`; non-`conductor/` tree unchanged since) |
| coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (recorded) | 96.4% lines / 91.2% branches (gate 80%/70%); only `play_scene.gd` and `board_view.gd` newly excluded; `play_controller.gd` and core measured |
| lint | `gd-tools check --skip-test` | pass (recorded) | Format and lint clean (`phase-R1.md`, `integrated.md`) |
| typecheck | `godot --headless --path . --import` | pass (recorded) | Godot `4.8.stable` clean import, exit 0 |
| smoke | `godot --headless --path . --quit-after 2` | pass (recorded) | Exit 0, empty stderr, prior `play_scene.gd:104` anchor warning resolved |
| build | Windows release & Android debug exports | pass (recorded) | `PocketWorkshop.exe` (104,893,104 B, smoke exit 0) and `PocketWorkshop-debug.apk` (78,244,459 B, `com.mansyar.pocketworkshop`, minSdk 29, targetSdk 36, `arm64-v8a`); dev paths excluded, runtime assets packaged |
| visual | 17 Windows 640×360 Phase 5 PNGs + 19 refreshed Phase R1 PNGs + AVD emulator launch | pass with exception | Phase 5 and Phase R1 screenshots inspected; completion settles to bloomed flowers, `ActionRow` has ~36% slack, focus rings/modal/StatusRow render without clipping; AVD launch/render observed; physical Android device & scripted emulator touch recorded under manual exception |

*Note on independent review scope:* strict read-only mode was honored; no files were edited, created, deleted, or committed, and no write commands were run. Diff, file, purity, copy, preset, and screenshot inspections were executed directly against HEAD `868a70f`; non-`conductor/` code and tests are identical to `e5247ed`.

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1, P4.T1 | `project.godot:14`, `test_brand_presentation.gd`, `test_sg_dev_cards.gd`, smoke | covered (F1 resolved in R1) |
| FR-2 | P3.T1, P5.T1 | `board_view.gd`, `test_sg_board_view.gd`, Phase 5 + R1 screenshots | covered (F2 resolved in R1) |
| FR-3 | P1.T2, P3.T2, P5.T2 | `play_controller.gd`, `play_scene.gd`, `test_sg_play_controller.gd`, `test_sg_play_scene.gd` | covered |
| FR-4 | P1.T3, P3.T1, P3.T2 | `play_controller.gd:853`, `board_view.gd:494`, playback/completion screenshots | covered (F2, F5, F6 resolved in R1; F8/F9 optional RM-5) |
| FR-5 | P1.T2, P1.T3, P3.T2 | `play_controller.gd:682`, `play_controller.gd:1049`, `seed_note_overlay.png` | covered |
| FR-6 | P2.T1, P2.T2, flower rework `9b96172` | `storybook_theme.tres`, `test_sg_theme_contract.gd`, `test_sg_art_contract.gd` | covered (F6 resolved in R1) |
| FR-7 | P1.T3, P3.T2, P5.T1 | `play_scene.gd:391`, `sg_strings.csv`, `sandbox_future_page.png` | covered (F1, F3 resolved in R1) |
| NFR-1 | P1.T1–P1.T4 | Purity scan on `play_controller.gd` (zero `FileAccess`/`HTTPRequest`/`OS.`/`Random`/`Input.`/`get_tree`); core diff empty | covered |
| NFR-2 | P2.T2, P5.T1 | Theme contract tests, visual screenshot audit, `WarmGardenPalette`-only `Color()` calls | covered (F7/F8/F9 optional RM-5) |
| NFR-3 | P2.T2, P3.T2, P5.T2 | ≥44×44 targets, focus rings, non-colour cues, Reduced Motion & 16px Signal Labels | covered (F3 resolved in R1; F8 optional RM-5) |
| NFR-4 | P1.T3, P3.T2, P4.T2 | `_exit_tree()` timer stop, bounded `UNDO_HISTORY_LIMIT = 12`, clean smoke | covered (F1 resolved in R1) |
| NFR-5 | P1.T3, P3.T3, P6.T1 | Zero banned words (`wrong`/`error`/`fail`/jargon) in `sg_strings.csv`; ~36% ActionRow slack | covered (F4 resolved in R1; F9 optional RM-5) |
| NFR-6 | P4.T1, P6.T2 | `export_presets.cfg`, `test_export_presets.gd`, savepack/APK inspection | covered |
| NFR-7 | P6.T1, P6.T2 | `README.md`, `CHANGELOG.md`, `tech-stack.md`, `gd-tools.toml` | covered |
| AC-1 | P1, P4 | Main scene, 4 deterministic schema-v1 dev cards, retired boot files, error overlays | covered (F1 resolved in R1) |
| AC-2 | P3, P5 | Board geometry, layered flower art, tile/state/rotation mapping, Phase 5 + R1 screenshots | covered (F2 resolved in R1) |
| AC-3 | P1, P3, P5 | Tray filtering, editing, invalid nudges, playback edit lock, 44px audit | covered (F3 resolved in R1) |
| AC-4 | P1, P3, P5 | Validator-backed playback, pause/resume/replay, loop/max-tick, completion, gentle copy | covered (F2, F5 resolved in R1) |
| AC-5 | P1, P3, P5 | Bounded undo, Reset, card-switch cleanup, Seed Note fallback/pause | covered |
| AC-6 | P2, P5 | 65/65 px recipes, 0 off-palette pixels in histograms, all-`StyleBoxTexture` theme | covered |
| AC-7 | P1, P3, P5 | 640×360 shell, tabs non-colour active marker, localized copy, shortcuts | covered (F1, F3, F4 resolved in R1; F8/F9 optional RM-5) |
| AC-8 | P1–P6, R1 | 255/255 tests, 96.4%/91.2% coverage, smoke exit 0, Windows & Android exports | covered |
| AC-9 | P5, P6 | Windows runtime checklist + Phase 5/R1 screenshots, AVD emulator launch/render, README/CHANGELOG sync; physical Android device & scripted touch honestly recorded as manual exception | covered (with recorded manual exception) |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 — Keyboard shortcuts bypass modal `ErrorOverlay`** — **Resolved in R1**
  - **File:** `games/signal_garden/ui/play_scene.gd:1043-1044`, `1092-1093`, `1332-1337`
  - **What:** `ErrorOverlay` was modal for mouse input but `_unhandled_key_input` and `_dispatch_keyboard_shortcut_for_test` did not guard against the visible overlay, so Space/Ctrl+Z/H could mutate hidden state, and stale timer callbacks were not stopped.
  - **Resolution:** Both shortcut paths return early when `_error_overlay.visible`; `_on_playback_timer_timeout` stops the timer and returns. Covered by `test_error_overlay_blocks_shortcuts_and_timer_advance` in `tests/test_sg_play_scene.gd:1030`.
  - **Requirement:** FR-1, FR-7, NFR-4, AC-1, AC-7

- **F2 — `SgBoardView._update_gate_from_emission` overwrites active gate state within the same tick and never clears it across ticks** — **Resolved in R1**
  - **File:** `games/signal_garden/ui/board_view.gd:495-499`, `666-674`
  - **What:** Signal-side emissions could overwrite a same-tick control activation to `false`, and `_active_gates` was never reset at tick start, leaving Gates visually active on later ticks.
  - **Resolution:** `apply_tick_events` clears `_active_gates` per tick; `_update_gate_from_emission` only sets `true` for control-side arrivals. Covered by `test_gate_activation_from_control_side_emission` in `tests/test_sg_board_view.gd:489-530`.
  - **Requirement:** FR-2, FR-4, AC-2, AC-4

- **F3 — Static global focus chain includes hidden/overlay controls and breaks modal/arrow scoping** — **Resolved in R1**
  - **File:** `games/signal_garden/ui/play_scene.gd:938-1037`
  - **What:** `_focus_chain()` included every button regardless of visibility, linking through hidden controls while overlays or Sandbox were open.
  - **Resolution:** Dynamic focus chain scoped to the topmost visible active layer (`ErrorOverlay` → `SeedNoteOverlay` → `Sandbox` + tabs → `Cards`); `_wire_focus_neighbors()` clears all links before wiring the active ring. Covered by `test_focus_neighbors_are_scoped_to_visible_active_layer` in `tests/test_sg_play_scene.gd:1074`.
  - **Requirement:** FR-7, NFR-3, AC-3, AC-7

### Low

- **F4 — `ActionRow` leaves only ~6px horizontal slack (~1.6%) and `GrowButton` labels crowd the right border** — **Resolved in R1 (with accepted deviation)**
  - **File:** `common/ui/storybook_theme.tres:125-186`, `719-724`, `games/signal_garden/ui/play_scene.gd:307-348`
  - **What:** Worst-case `ActionRow` occupied 370px of 376px and `GrowButton` labels sat ~1–2px from the outline.
  - **Resolution:** `GrowButton` right content margin raised to 16px across all states, `TrayPanel` margins compacted, and `ContextButton` relocated to `StatusRow` (accepted deviation because three labeled controls need ~327px > 224px column). `ActionRow` now has ~135px / 36% worst-case slack, asserted by `test_sg_theme_contract.gd:213-222` and `test_sg_play_scene.gd:1274-1315`.
  - **Requirement:** NFR-5, NFR-2, AC-7

- **F5 — Bloom flourish starts on sprout frame 0 right when `"In full bloom"` appears** — **Resolved in R1**
  - **File:** `games/signal_garden/ui/board_view.gd:522-534`, `645-663`
  - **What:** On the completion frame a tiny sprout frame rendered beside `"In full bloom"`.
  - **Resolution:** Terminal `apply_run_result` clears active flourishes so completed flowers settle to the persistent bloomed sprite; non-terminal playback keeps the ground-up flourish and Reduced Motion remains flourish-free. Covered by `test_terminal_completion_clears_bloom_flourish_to_settled_bloomed_sprite` and refreshed `completion_banner.png`.
  - **Requirement:** FR-4, AC-4

- **F6 — Minor hygiene and spec-wording divergences** — **Resolved in R1 / spec wording fixed in post-review doc sync**
  - **File:** `games/signal_garden/ui/play_scene.gd:211-237`, `tests/test_sg_play_scene.gd:24`, `conductor/tracks/20261221-signal-garden-board-ui/spec.md`
  - **What:** Occluded `BoardBackdrop`; unused future icons/keys; FR-4 Grow button/status wording mismatched UI; five strings prepared ahead of RM-5 settings UI.
  - **Resolution:** Removed `BoardBackdrop` and updated `REQUIRED_NODES` with an explicit absence assertion; FR-4 wording updated to the Grow/Pause/Resume/Grow again button plus growing/paused status split; unused future icons/keys remain documented as intentional RM-5/RM-7 preparations.
  - **Requirement:** FR-4, FR-6, NFR-2

- **F7 — Large UI scripts carry `gdlint` suppressions; multi-card load errors dismiss together** — **Deferred to RM-5/RM-7**
  - **File:** `games/signal_garden/ui/play_controller.gd:1`, `play_controller.gd:442-444`, `games/signal_garden/ui/board_view.gd:1`, `games/signal_garden/ui/play_scene.gd:1`
  - **What:** All three UI scripts suppress `max-public-methods,max-returns,max-file-lines` and multi-card load errors are shown/dismissed one at a time.
  - **Fix:** Plan modular extraction (playback presenter, cue layout, overlay builders) and optional error queue when RM-5 expands the UI.
  - **Requirement:** NFR-2

- **F8 — Modal overlays do not transfer or release existing keyboard focus when opened** — **New in Round 2; optional RM-5**
  - **File:** `games/signal_garden/ui/play_scene.gd:1010-1037`
  - **What:** While focus neighbors are correctly scoped by F3 and shortcuts are blocked by F1, opening `SeedNoteOverlay` or `ErrorOverlay` does not call `grab_focus()` on the modal's button or `release_focus()` on the previously focused control. A keyboard user keeps underlying focus until manually tabbing.
  - **Why non-blocking:** No unsafe mutation or hidden activation occurs; arrow/tab navigation is scoped to the visible layer. Polish for RM-5 alongside the settings/modal work.
  - **Fix:** Grab focus on the topmost modal's active button when opening (or release focus if no modal button is enabled).
  - **Requirement:** NFR-3, FR-7

- **F9 — `StatusRow` contextual layout has a tight `IconButton` right edge and multi-locale margin** — **New in Round 2; optional RM-5**
  - **File:** `games/signal_garden/ui/play_scene.gd:321-348`, `verification/screenshots/phase-R1/action_row_worst_case_switch_filter.png`
  - **What:** English labels fit completely unclipped in `StatusRow` and fit assertions pass, but contextual labels (`Switch filter`, `Open valve`, `Close valve`) sit within ~1–2px of the `IconButton` right border, and `StatusRow` shares 376px with the status label and side info.
  - **Why non-blocking:** All current English copy is fully readable and unclipped; relevant only when longer translations arrive.
  - **Fix:** Add a small `IconButton` right margin or dedicated contextual styling when multi-locale support is added.
  - **Requirement:** NFR-5, NFR-2

## Overrides

- none

## Plan compliance

Every planned phase and task in `plan.md` is accounted for with checkpoints and committed verification reports:

- **Phase 1** (`080ebce`, `phase-1.md`): Pure `SgPlayController`, 4 schema-v1 dev cards, `sg_strings.csv` + translation, 196/196 tests.
- **Phase 2** (`4738ff6`, `phase-2.md`): 65 `px` recipes (20 SG + 45 UI) & renders, `storybook_theme.tres`, contract tests, 213/213 tests.
- **Pre-Phase 3 flower art rework** (`9b96172`, plan amend `7edf064`): Layered flower base/required/accumulated/bloomed/flourish cues.
- **Phase 3** (`1aef103`, `phase-3.md`): `board_view.gd`, `play_scene.gd`/`.tscn`, presentation-only `gd-tools.toml` exclusions, 246/246 tests.
- **Phase 4** (`3a03ad7`, `phase-4.md`): Main scene switched to `play_scene.tscn`, retired `foundation_boot.*` & `boot_strings.*` & `test_boot_presentation.gd`, kept brand motif/icon/splash/OFL, updated `CREDITS.md` & `LICENSE-ASSETS`, 247/247 tests.
- **Phase 5** (`8b10e87`, `phase-5.md`): 17 Windows 640×360 runtime screenshots, fixed anchor offset/warning, icon tinting, ActionRow/completion-note fit, semantic tabs, modal error overlay + zero-card copy, 16px non-overlapping Signal Labels cues, Android debug export + AVD emulator launch/render, 252/252 tests.
- **Phase 6** (`3598662`, `phase-6.md`): `README.md` and `CHANGELOG.md` updated, full gate, smoke, Windows release export + exe smoke, Android debug export + `aapt2`/zip inspection.
- **R1 — Review Fixes** (`e5247ed`, `phase-R1.md`, state `868a70f`): F1–F6 fixed with regression tests and 19 refreshed screenshots, F7 deferred, 255/255 tests in independent primary gate.
- **Integrated** (`6dbcaac`, `integrated.md`, refreshed after review fixes).

No task is marked complete without recorded verification evidence.

## Out of scope

Properly deferred to subsequent roadmap tracks (honestly noted in `README.md`, `CHANGELOG.md`, and `integrated.md`):

- Real 20 challenge cards, final hint copy, difficulty curve, postcard metadata, and completion progression (**RM-4**).
- Profile save/resume, settings UI, display-preference persistence, Reduced Motion / Signal Labels settings controls, Pause/Settings page, modal focus hand-off (F8), multi-locale contextual spacing (F9), modular UI extraction (F7), and Postcards scrapbook (**RM-5**).
- Sandbox gameplay, seeded presets, and sandbox persistence (**RM-6**).
- Final full `px` art kit, audio/SFX/ambient kit, audio buses, and polish (**RM-7**).
- Workshop shell, bench registry, release tag workflow, store assets, and full cross-platform playtest QA for v0.1.0 (**RM-8**).

## Debt

- **F7** — Large UI scripts carry `gdlint` suppressions and multi-card load errors dismiss together. Deferred to RM-5/RM-7 UI modularization; `issues.auto_create` is `false`, so no issue was auto-created.
- **F8** — Modal overlays do not transfer/release keyboard focus when opened; optional RM-5 polish alongside settings/modal work.
- **F9** — `StatusRow` contextual button right-edge/multi-locale margin; optional RM-5 polish when longer translations are added.

## Doc sync

`updated` — pre-review sync updated `tech-stack.md` (`8c420fc`). Post-review sync updated `spec.md` FR-4 Grow button/status wording, updated README/CHANGELOG test counts to 255 and review-fix notes, refreshed `verification/integrated.md` for the R1 checkpoint and final gate, and recorded Round 2 verdict/findings in this review and `metadata.json`.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 3 | 4 | 6 (F1-F6 fixed in R1; F7 deferred) |
| 2 | PASS WITH FINDINGS | 0 | 0 | 0 | 2 | 0 new fixes (F1-F6 verified resolved; F7/F8/F9 deferred) |
