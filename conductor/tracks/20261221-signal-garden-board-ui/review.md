# Review: Build the playable Signal Garden board and custom Storybook Garden UI/HUD

- **Track:** `20261221-signal-garden-board-ui`
- **Type:** `feature`
- **Branch:** `feat/20261221-signal-garden-board-ui`
- **Range:** `36deeb0949a1b1b45004f25662605742a5fbede0..8c420fcec31c6a68259dc729bb7d0070ccdbf327`
- **Date:** `2026-12-21T21:28:24+11:00`
- **Verdict:** `PASS WITH FINDINGS`

## Summary

The track delivers a cohesive, well-structured, and thoroughly verified first playable Signal Garden preview at 640×360 with a pure typed `SgPlayController`, custom `storybook_theme.tres`, initial `px` art and layered flower cues, four solvable schema-v1 dev cards, externalized English strings, boot-card retirement, clean exports, and honest documentation. The RM-2 simulation core (`games/signal_garden/core/`) is untouched, coverage exclusions apply only to `play_scene.gd` and `board_view.gd`, and commits after `45474a7` (`6dbcaac`, `8c420fc`) modify only `conductor/` docs. No **Critical** or **High** defects were found; `review.strict` is `false`, so the track passes with **3 Medium** and **4 Low** findings covering modal error keyboard-shortcut guarding, same-tick/cross-tick Gate active-state visuals, global focus-neighbor scoping across hidden/overlay controls, `ActionRow` localization expansion slack, flourish frame 0 timing, and minor hygiene/spec-wording polish. The physical Android device and scripted emulator touch check are honestly recorded under the workflow manual exception.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| test | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (recorded) | 252/252 tests passed in 2.70s (`integrated.md` at `45474a7`; non-`conductor/` tree unchanged since `3598662`) |
| coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (recorded) | 96.4% lines / 91.2% branches (gate 80%/70%); only `play_scene.gd` and `board_view.gd` newly excluded; `play_controller.gd` and core measured |
| lint | `gd-tools check --skip-test` | pass (recorded) | Format and lint clean (`phase-6.md`, `integrated.md`) |
| typecheck | `godot --headless --path . --import` | pass (recorded) | Godot `4.8.stable` clean import, exit 0 |
| smoke | `godot --headless --path . --quit-after 2` | pass (recorded) | Exit 0, empty stderr, prior `play_scene.gd:104` anchor warning resolved |
| build | Windows release & Android debug exports | pass (recorded) | `PocketWorkshop.exe` (104,893,104 B, smoke exit 0) and `PocketWorkshop-debug.apk` (78,244,459 B, `com.mansyar.pocketworkshop`, minSdk 29, targetSdk 36, `arm64-v8a`); dev paths excluded, runtime assets packaged |
| visual | 17 Windows 640×360 runtime PNGs + AVD emulator launch | pass with exception | All 17 PNGs under `verification/screenshots/phase-5/` directly inspected in review; AVD launch/render observed; physical Android device & scripted emulator touch recorded under manual exception |

*Note on independent review scope:* strict read-only mode was honored; no files were edited, created, deleted, or committed, and no write commands were run. Diff, file, purity, copy, preset, and screenshot inspections were executed directly against HEAD `8c420fc`.

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1, P4.T1 | `project.godot:14`, `test_brand_presentation.gd`, `test_sg_dev_cards.gd`, smoke | covered |
| FR-2 | P3.T1, P5.T1 | `board_view.gd`, `test_sg_board_view.gd`, 17 screenshots | covered (see F2) |
| FR-3 | P1.T2, P3.T2, P5.T2 | `play_controller.gd`, `play_scene.gd`, `test_sg_play_controller.gd`, `test_sg_play_scene.gd` | covered |
| FR-4 | P1.T3, P3.T1, P3.T2 | `play_controller.gd:853`, `board_view.gd:494`, playback/completion screenshots | covered (see F2, F5, F6) |
| FR-5 | P1.T2, P1.T3, P3.T2 | `play_controller.gd:682`, `play_controller.gd:1049`, `seed_note_overlay.png` | covered |
| FR-6 | P2.T1, P2.T2, flower rework `9b96172` | `storybook_theme.tres`, `test_sg_theme_contract.gd`, `test_sg_art_contract.gd` | covered (see F6) |
| FR-7 | P1.T3, P3.T2, P5.T1 | `play_scene.gd:391`, `sg_strings.csv`, `sandbox_future_page.png` | covered (see F1, F3) |
| NFR-1 | P1.T1–P1.T4 | Purity scan on `play_controller.gd` (zero `FileAccess`/`HTTPRequest`/`OS.`/`Random`/`Input.`/`get_tree`); core diff empty | covered |
| NFR-2 | P2.T2, P5.T1 | Theme contract tests, visual screenshot audit, `WarmGardenPalette`-only `Color()` calls | covered (see F6, F7) |
| NFR-3 | P2.T2, P3.T2, P5.T2 | ≥44×44 targets, focus rings (`keyboard_focus_grow.png`), non-colour cues, Reduced Motion & 16px Signal Labels | covered (see F3) |
| NFR-4 | P1.T3, P3.T2, P4.T2 | `_exit_tree()` timer stop, bounded `UNDO_HISTORY_LIMIT = 12`, clean smoke | covered (see F1) |
| NFR-5 | P1.T3, P3.T3, P6.T1 | Zero banned words (`wrong`/`error`/`fail`/jargon) in `sg_strings.csv` | partial (see F4 — ~1.6% `ActionRow` slack vs ~30% expansion target) |
| NFR-6 | P4.T1, P6.T2 | `export_presets.cfg`, `test_export_presets.gd`, savepack/APK inspection | covered |
| NFR-7 | P6.T1, P6.T2 | `README.md`, `CHANGELOG.md`, `tech-stack.md`, `gd-tools.toml` | covered |
| AC-1 | P1, P4 | Main scene, 4 deterministic schema-v1 dev cards, retired boot files, error overlays | covered (see F1) |
| AC-2 | P3, P5 | Board geometry, layered flower art, tile/state/rotation mapping, 17 screenshots | covered (see F2) |
| AC-3 | P1, P3, P5 | Tray filtering, editing, invalid nudges, playback edit lock, 44px audit | covered (see F3) |
| AC-4 | P1, P3, P5 | Validator-backed playback, pause/resume/replay, loop/max-tick, completion, gentle copy | covered (see F2, F5) |
| AC-5 | P1, P3, P5 | Bounded undo, Reset, card-switch cleanup, Seed Note fallback/pause | covered |
| AC-6 | P2, P5 | 65/65 px recipes, 0 off-palette pixels in histograms, all-`StyleBoxTexture` theme | covered |
| AC-7 | P1, P3, P5 | 640×360 shell, tabs non-colour active marker, localized copy, shortcuts | covered (see F1, F3, F4) |
| AC-8 | P1–P6 | 252/252 tests, 96.4%/91.2% coverage, smoke exit 0, Windows & Android exports | covered |
| AC-9 | P5, P6 | Windows runtime checklist + screenshots, AVD emulator launch/render, README/CHANGELOG sync; physical Android device & scripted touch honestly recorded as manual exception | covered (with recorded manual exception) |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 — Keyboard shortcuts bypass modal `ErrorOverlay`**
  - **File:** `games/signal_garden/ui/play_scene.gd:1007-1027` (and `_dispatch_keyboard_shortcut_for_test` at `1050-1064`)
  - **What:** Phase 5 made `ErrorOverlay` and `ErrorDim` `MOUSE_FILTER_STOP` to prevent click-through when card loading fails. However, `_unhandled_key_input` only guards against `controller.is_sandbox_tab()` and `controller.hint_open()` — it does not guard against `_error_overlay.visible`.
  - **Why:** When a load error overlay is visible with a fallback valid card, pressing `Space` calls `controller.grow()` behind the modal overlay (setting `playback_status` to `PLAYING` while `_refresh_timer()` keeps `PlaybackTimer` stopped, creating a stuck playing-with-no-timer state), `Ctrl+Z` calls `controller.undo()`, and `H` toggles `SeedNoteOverlay` invisibly behind `ErrorOverlay` (which sits higher in the tree).
  - **Fix:** Return early in both `_unhandled_key_input` and `_dispatch_keyboard_shortcut_for_test` when `_error_overlay != null and _error_overlay.visible`. Also add `or (_error_overlay != null and _error_overlay.visible)` to the early stop guard in `_on_playback_timer_timeout`.
  - **Requirement:** FR-1, FR-7, NFR-4, AC-1, AC-7
  - **Test gap:** Add a test in `tests/test_sg_play_scene.gd` verifying `Space`, `Ctrl+Z`, and `H` are no-ops (no playback/board/hint mutation) while `ErrorOverlay` is visible.

- **F2 — `SgBoardView._update_gate_from_emission` overwrites active gate state within the same tick and never clears it across ticks**
  - **File:** `games/signal_garden/ui/board_view.gd:659-679` (and `apply_tick_events` at `494-513`)
  - **What:** For every `EVENT_EMISSION` targeting a `GATE` tile, `_update_gate_from_emission` assigns `_active_gates[event.target_cell] = arrival_side == control_side`. Because `simulation.gd:275-291` opens a gate if any pulse arrives on its control port that tick, a signal-side emission appearing after a control-side emission in `trace.events` overwrites `_active_gates[target]` back to `false`. Additionally, `_active_gates` is never cleared at the start of `apply_tick_events`, so once a Gate activates it stays visually active on subsequent ticks even without a control pulse.
  - **Why:** Gates oriented with their control source ordered before their signal source can render as closed/passive on the exact tick they open and pass signals, and Gates stay visually open on later quiescent ticks. Core simulation/validation is unaffected.
  - **Fix:** Clear `_active_gates` at the start of `apply_tick_events`, and in `_update_gate_from_emission` only set `_active_gates[event.target_cell] = true` when `arrival_side == control_side` (do not overwrite `true` with `false` within the same tick).
  - **Requirement:** FR-2, FR-4, AC-2, AC-4
  - **Test gap:** Expand `test_gate_activation_from_control_side_emission` in `tests/test_sg_board_view.gd:489` to cover (a) control-side emission followed by signal-side emission in the same tick keeping `gate_active == true`, and (b) a subsequent tick without control emission resetting `gate_active == false`.

- **F3 — Static global focus chain includes hidden/overlay controls and breaks modal/arrow scoping**
  - **File:** `games/signal_garden/ui/play_scene.gd:966-1005`
  - **What:** `_focus_chain()` always includes every button in the scene — including `_context_button`, `_next_card_button`, `_seed_close_button`, `_error_continue_button`, and `_return_to_cards_button` — regardless of visibility, and `_wire_focus_neighbors()` sets explicit `focus_next`, `focus_previous`, and `focus_neighbor_{left,right,top,bottom}` links across that single ring.
  - **Why:** While `SeedNoteOverlay`, `ErrorOverlay`, or `SandboxPanel` is open, keyboard focus is not scoped to the active visible surface, and explicit `focus_neighbor_*` references to hidden controls can break arrow-key traversal between visible buttons (e.g., `_undo_button` → hidden `_context_button`, or `_next_button` → hidden `_rotate_button` in Sandbox).
  - **Fix:** Build `_focus_chain()` dynamically from visible, non-disabled controls scoped to the topmost active layer (`ErrorOverlay` → `SeedNoteOverlay` → `SandboxPanel` + tabs → `CardsContent` + nav/tray). `refresh_view()` already calls `_wire_focus_neighbors()` whenever visibility changes.
  - **Requirement:** FR-7, NFR-3, AC-3, AC-7
  - **Test gap:** Add a test in `tests/test_sg_play_scene.gd` asserting no focus neighbor points to a hidden control in Cards, Sandbox, Seed Note, and Error states.

### Low

- **F4 — `ActionRow` leaves only ~6px horizontal slack (~1.6%) and `GrowButton` labels crowd the right border**
  - **File:** `games/signal_garden/ui/play_scene.gd:315-330`, `common/ui/storybook_theme.tres` (`GrowButton` `content_margin_right = 8.0`), `verification/screenshots/phase-5/playback_paused.png`, `completion_banner.png`
  - **What:** Worst-case `ActionRow` (`"Grow again"` + `"Undo"` + `"Switch filter"`) occupies `370px` of `376px` (~6px slack). In the screenshots, `"Resume"` and `"Grow again"` sit ~1–2px from the dark bark right outline.
  - **Why:** Readable and unclipped in English, but falls short of NFR-5's "~30% text expansion" headroom for future localization.
  - **Fix:** Relocate contextual Valve/Filter controls off `ActionRow` (for example into the board action area when selected) so `GrowButton` can keep comfortable right padding (14–16px) and accommodate longer strings.
  - **Requirement:** NFR-5, NFR-2, AC-7
  - **Test gap:** Optional future test inflating key labels by ~30% when multi-locale support is added.

- **F5 — Bloom flourish starts on sprout frame 0 right when `"In full bloom"` appears**
  - **File:** `games/signal_garden/ui/board_view.gd:607-624`, `games/signal_garden/ui/play_scene.gd:1286-1291`, `assets/art/sg/sg_flower_bloom_flourish.sheet.json`, `verification/screenshots/phase-5/completion_banner.png`
  - **What:** Frame 0 of `sg_flower_bloom_flourish` is a small `12×6` sprout. On the completion tick, `_apply_bloom_event` starts the flourish at `elapsed = 0.0`, so immediately at completion (and in `completion_banner.png`) the flower briefly renders as a tiny glowing sprout beside `"In full bloom"` until `_process` advances the 0.8s flourish to `TX_FLOWER_BLOOMED`.
  - **Why:** Purely cosmetic during live play, slightly jarring in still captures or immediate pause.
  - **Fix:** Preserve the ground-up flourish during active playback, but settle bloomed flowers to the persistent bloomed sprite in the terminal completed presentation (and recapture the completion screenshot), or otherwise ensure the completion frame is not shown beside a sprout.
  - **Requirement:** FR-4, AC-4
  - **Test gap:** none

- **F6 — Minor hygiene and spec-wording divergences**
  - **File:** `games/signal_garden/ui/play_scene.gd:214-220`, `games/signal_garden/ui/play_scene.gd:245`, `games/signal_garden/ui/play_scene.gd:324`, `games/signal_garden/ui/play_controller.gd:853-860`
  - **What:** (1) `BoardBackdrop` (`208×208` at `(16, 16)`) is completely occluded by `BoardView`'s opaque frame drawn over the exact same rect. (2) `UndoButton` and `ResetButton` use `"IconButton"` without icons, leaving `ui_icon_undo.png` and `ui_icon_reset.png` unused at runtime. (3) `spec.md` FR-4 literally says the Grow control shows `"Grow / Growing… / Paused"`, whereas the UI shows `"Grow / Pause / Resume / Grow again"` on the button and `"Growing..." / "Paused for a moment."` on `StatusLabel`. (4) Five `sg_strings.csv` keys (`SG_LABEL_TRAY`, `SG_LABEL_SEED_NOTE`, `SG_ACCESS_TITLE`, `SG_ACCESS_REDUCED_MOTION`, `SG_ACCESS_SIGNAL_LABELS`) are defined ahead of RM-5 settings UI.
  - **Why:** Low-impact clutter and minor doc/spec wording mismatch; the implemented Grow action-button wording is clearer UX.
  - **Fix:** Remove redundant `BoardBackdrop` (and update `REQUIRED_NODES` in `test_sg_play_scene.gd`); note the improved Grow button/status split in the spec wording during doc sync. Leave unused future art/keys documented as intentional preparations.
  - **Requirement:** FR-4, FR-6, NFR-2
  - **Test gap:** Remove `"BoardBackdrop"` from `REQUIRED_NODES` if deleted.

- **F7 — Large UI scripts carry `gdlint` suppressions; multi-card load errors dismiss together**
  - **File:** `games/signal_garden/ui/play_controller.gd:1`, `play_controller.gd:442-444`, `games/signal_garden/ui/board_view.gd:1`, `games/signal_garden/ui/play_scene.gd:1`
  - **What:** All three UI scripts suppress `max-public-methods,max-returns,max-file-lines` (1108, 1419, and 1311 lines). In `_load_cards`, only `_load_errors[0]` is displayed and a single `dismiss_load_error()` clears it without stepping through additional failed card paths.
  - **Why:** Maintainability debt as RM-5/RM-6 expand the UI; minor UX edge case when more than one card fails to load.
  - **Fix:** Leave as-is for RM-3; plan modular extraction (playback presenter, cue layout, overlay builders) when RM-5 extends the UI, and optionally queue remaining load errors.
  - **Requirement:** NFR-2
  - **Test gap:** none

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
- **Integrated** (`6dbcaac`, `integrated.md`) and **pre-review tech-stack sync** (`8c420fc`).

No task is marked complete without recorded verification evidence.

## Out of scope

Properly deferred to subsequent roadmap tracks (honestly noted in `README.md`, `CHANGELOG.md`, and `integrated.md`):

- Real 20 challenge cards, final hint copy, difficulty curve, postcard metadata, and completion progression (**RM-4**).
- Profile save/resume, settings UI, display-preference persistence, Reduced Motion / Signal Labels settings controls, Pause/Settings page, and Postcards scrapbook (**RM-5**).
- Sandbox gameplay, seeded presets, and sandbox persistence (**RM-6**).
- Final full `px` art kit, audio/SFX/ambient kit, audio buses, and polish (**RM-7**).
- Workshop shell, bench registry, release tag workflow, store assets, and full cross-platform playtest QA for v0.1.0 (**RM-8**).

## Debt

- **F7** — Large UI scripts carry `gdlint` suppressions and multi-card load errors dismiss together. Deferred to RM-5/RM-7 UI modularization; `issues.auto_create` is `false`, so no issue was auto-created.

## Doc sync

`pending` — pre-review sync updated `tech-stack.md` (`8c420fc`); post-review sync will update the FR-4 Grow label/status wording and final test counts/evidence after review fixes.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 3 | 4 | 6 (F1-F6 fixed in R1; F7 deferred) |
