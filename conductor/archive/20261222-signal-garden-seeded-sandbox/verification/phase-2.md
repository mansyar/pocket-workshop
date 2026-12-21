# Phase 2 Verification — Sandbox session logic and playback in SgPlayController

- Track: `20261222-signal-garden-seeded-sandbox` — Add seeded free-play Sandbox gardens with profile persistence
- Phase: 2 — Sandbox session logic and playback in `SgPlayController`
- Date: 2026-12-22
- Branch: `feat/20261222-signal-garden-seeded-sandbox`
- Phase base: `f2d59de2ea1aa53c978568e37392228fea943132`
- Head commit: `ee20cb14ccef1d9c9ccc17204facca95a65aa29f`
- Status: **verified**

## Tasks and commits

| Task | Commit | Summary |
|------|--------|---------|
| P2.T1 | `8206eda` | `feat(signal-garden): add headless sandbox session controller` — independent Sandbox board/undo/selection/playback state, active-tab routing, all-eight tray, editing, `clear_sandbox()`, seed switching/loading, canonical layouts, `sandbox_changed` (also carries P2.T2.1 Sandbox playback in the same controller file) |
| P2.T2 | `8206eda`, `ee20cb1` | `feat(signal-garden): add headless sandbox session controller` (P2.T2.1 playback/status/no-completion); `test(signal-garden): cover sandbox session, seeding, Clear, playback, and isolation` — rewritten placeholder tab expectations plus 10 new focused tests (P2.T2.2) |

Head commit above (`ee20cb1`) is the last code commit; this evidence file is left uncommitted for the primary state commit.

## Verification commands

| Layer | Command | Exit | Summary |
|-------|---------|------|---------|
| Format + lint | `gd-tools check --skip-test` | 0 | Format passed; lint passed; test skipped |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 370 tests total, 370 passed, 0 failed, 0 skipped; 95.8% line coverage (min 80%), 88.8% branch coverage (min 70%) |
| Import | `godot --headless --path . --import` | 0 | Clean headless import |
| Full gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All layers passed |

Verification was executed synchronously in the foreground on the final source/test tree (identical content to commits `8206eda` and `ee20cb1`; no source or test edits were made afterward). Existing `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, and all other tests passed untouched.

Coverage note: overall line coverage is 95.8% and branch coverage 88.8% (Phase 1 was 96.3%/89.5%); the decrease reflects the new Sandbox controller paths with defensive/error branches (null board, rejected board creation, impossible post-completion ticks, Sandbox `_maybe_emit_card_completed` guard), and both remain well above thresholds. `tests/test_sg_play_controller.gd` has 51 tests (41 existing + 10 new, 2 updated in place), all passing.

## Acceptance criteria coverage (controller scope)

| ID | Criterion | Controller evidence and tests | Status |
|----|-----------|-------------------------------|--------|
| AC-2 | Switching to Sandbox shows a playable board/tray/actions and seed header; card-only UI absent/hidden; all eight tile types selectable. | Controller scope: Sandbox starts as canonical Blank with independent board, `can_edit()` true even with no cards, `tray_tiles()` returns all 8 `Sg.all_tile_types()`, `select_tray_tile` accepts all valid types, `sandbox_title_key()`/`sandbox_note_key()` expose seed keys, `current_card()` remains the last selected Card, no card validation/completion semantics in Sandbox. Phase 3 UI rendering of header/actions is outside Phase 2 scope. Tests: `test_sandbox_initial_blank_state_and_tab_switch_isolation`, `test_sandbox_works_without_loaded_cards`, `test_sandbox_place_rotate_remove_undo_and_selection`, `test_sandbox_seed_switching_wraps_and_resets_session`, `test_sandbox_tab_switches_preserve_independent_state_and_stop_playback`. | verified (controller scope) |
| AC-3 | In Sandbox a player can place, select, rotate, remove, toggle valve/filter, undo, and Clear; Clear removes starter and player tiles while keeping fixtures/blocked cells, and is undone when tiles were removed. | Implemented in `SgPlayController` active-tab editing/undo and `clear_sandbox()`. Clear stops playback, pushes pre-clear board onto Sandbox undo, removes every placed tile including preset starters, retains `BoardState` sources/flowers/blocked cells, clears selection, emits `sandbox_changed`, is a gentle no-op when already empty, and Undo restores the pre-clear canonical layout. Tests: `test_sandbox_place_rotate_remove_undo_and_selection`, `test_sandbox_valve_and_filter_mutations_emit_and_undo`, `test_sandbox_failed_actions_are_pure_and_undo_history_is_capped`, `test_sandbox_clear_removes_all_tiles_keeps_fixtures_and_is_undoable`. | verified |
| AC-4 | Previous/Next seed switches preset in wrapped order with fresh layout, reset undo, and immediate save; card and Sandbox boards/undo/playback stay isolated across tab switches. | Controller scope: `set_sandbox_seed`/`next_sandbox_seed`/`previous_sandbox_seed` wrap `blank → two_brooks → quiet_corner → crossroads → blank`, unknown seeds resolve to Blank, fresh starter layouts load with empty Sandbox undo/selection/IDLE playback, `load_sandbox_layout` normalizes via `SgSandboxState` without switching tabs or touching Cards state, and every seed/layout mutation emits canonical `sandbox_changed(seed, layout)` for Phase 3 profile autosave. Tab switches stop only the active playback and preserve both boards/layouts/undo/selection. Tests: `test_sandbox_seed_switching_wraps_and_resets_session`, `test_sandbox_load_layout_normalizes_canonical_data_without_switching_tabs`, `test_sandbox_tab_switches_preserve_independent_state_and_stop_playback`, updated `test_tab_round_trip_keeps_board_history_and_selection`, updated `test_switching_to_sandbox_stops_playback_and_returning_keeps_state`; all existing Cards tests remain green. Immediate persistence write is Phase 3 wiring to `ProfileStore` (Phase 1 APIs). | verified (controller scope) |
| AC-8 | Sandbox Grow/Pause/Resume uses deterministic tick playback with reduced-motion/signal-label support and no goal/completion/postcard/card-completion behavior; settled status copy is gentle Sandbox wording. | Controller scope: `grow()` starts `SgSimulation.run(sandbox_board, SANDBOX_TICK_CAP)` with `SANDBOX_TICK_CAP = 64`, Pause (`KEY_STATUS_PAUSED`), Resume (`KEY_STATUS_PLAYING`), Grow again label, `advance_playback_tick()` consumes deterministic ticks/events and completes to `KEY_STATUS_SANDBOX_SETTLED = "SG_STATUS_SANDBOX_SETTLED"`; `validation()` stays null, `validation_passed()` false, `validation_failures()`/`failure_keys()` empty, `completion_visible()` always false, validator never called from Sandbox, `card_completed` never emitted, and mutations/tab switches/undo stop Sandbox playback. Shared reduced-motion/signal-label flags remain existing methods. Gentle status copy string itself is Phase 3 localization; controller key is stable. Tests: `test_sandbox_playback_runs_deterministic_ticks_and_settles`, `test_sandbox_tab_switches_preserve_independent_state_and_stop_playback`, `test_sandbox_valve_and_filter_mutations_emit_and_undo`, `test_sandbox_clear_removes_all_tiles_keeps_fixtures_and_is_undoable`, `test_sandbox_works_without_loaded_cards`. | verified (controller scope) |

## Public API summary for Phase 3

### Signals

- `signal sandbox_changed(seed: String, layout: Dictionary)` — emitted exactly once after any accepted operation that changes the Sandbox seed or placed-tile layout: `set_sandbox_seed`, `next_sandbox_seed`, `previous_sandbox_seed`, `load_sandbox_layout`, place, rotate, remove, valve toggle, filter switch, Sandbox `undo`, and effective `clear_sandbox`. Payload is `(seed, sandbox_layout())`: canonical `{"seed": String, "tiles": Array}` with six-field tiles (`x`, `y`, `type`, `rotation`, `valve_open`, `filter_channel`) in row-major order. Not emitted for tray/cell selection, playback start/pause/resume/ticks/stop, tab switches, failed actions, no-op Clear, `reset_board()`, or Cards mutations.

### Constants

- `const KEY_STATUS_SANDBOX_SETTLED: String = "SG_STATUS_SANDBOX_SETTLED"` — returned by `status_key()` and `validation_key()` in Sandbox when a run completes; otherwise Sandbox returns `KEY_STATUS_READY`, `KEY_STATUS_PLAYING`, or `KEY_STATUS_PAUSED`. Never returns card validation/failure keys in Sandbox.
- `const SANDBOX_TICK_CAP: int = 64` — fixed simulation tick cap for Sandbox runs.
- `const UNDO_HISTORY_LIMIT: int = 12` — shared undo stack cap; Sandbox stack drops oldest snapshots beyond 12.

### Sandbox session methods

- `sandbox_seed() -> String` — active Sandbox seed (starts `"blank"`).
- `sandbox_title_key() -> String`, `sandbox_note_key() -> String` — from `SgSandboxPresets.get_preset(_sandbox_seed)`.
- `sandbox_board() -> BoardState` — active Sandbox board; valid even before `select_tab(SANDBOX)` and when no cards loaded.
- `sandbox_layout() -> Dictionary` — canonical normalized layout via `SgSandboxState.encode_board(_sandbox_seed, _sandbox_board)` then `SgSandboxState.normalize`.
- `load_sandbox_layout(seed: String, tiles: Array) -> ActionResult` — normalizes `{"seed": seed, "tiles": tiles}` via `SgSandboxState.normalize` (explicit array including `[]` is authoritative; unknown seed resolves to canonical Blank with empty tiles; known seed with non-array tiles would load starters), builds board via `SgSandboxState.create_board`, resets Sandbox undo/selection/playback, sets seed, emits `sandbox_changed`. Does not switch tabs, touch Cards state, or access profile storage.
- `set_sandbox_seed(seed: String) -> ActionResult` — resolves unknown/padded seed through `SgSandboxState.normalize_seed`/presets, loads `default_for_seed` fresh starter layout via `load_sandbox_layout`, resets Sandbox undo/selection/playback, emits `sandbox_changed`.
- `next_sandbox_seed() -> ActionResult`, `previous_sandbox_seed() -> ActionResult` — wrap through `SgSandboxPresets.next_seed`/`previous_seed`, behave like `set_sandbox_seed`.
- `clear_sandbox() -> ActionResult` — no-op ok when Sandbox tile set is empty (no undo push, no signal). Otherwise stops Sandbox playback, snapshots pre-clear board onto Sandbox undo, removes every placed tile including preset starters, retains board sources/flowers/blocked cells, clears Sandbox selection, emits `sandbox_changed`. Undo restores pre-clear layout and emits `sandbox_changed`.

### Active-tab behavior relevant to Phase 3

- `board()`, `tap_cell`, `rotate_selected_tile`, `remove_selected_tile`, `toggle_selected_valve`, `switch_selected_filter`, `undo`, `undo_depth`, `can_undo`, `can_edit`, `can_rotate_selected`, `can_remove_selected`, `can_toggle_valve_selected`, `can_switch_filter_selected`, selection getters/`clear_selection`, playback getters (`playback_status`, `is_playing`, `is_paused`, `is_completed`, `is_playback_blocking_edits`, `grow_action_label_key`, `current_tick`, `total_ticks`, `current_tick_events`), `grow`, `advance_playback_tick`, `status_key`, `validation_key`, `run_result`, `stop_playback`, `tray_tiles`, `select_tray_tile` all operate on the active tab.
- `current_card()`, `current_card_index()`, `current_card_path()`, `card_count()` keep returning the selected Card while Sandbox is active; tab switches do not change card index. `select_tab(SANDBOX)` stops Cards playback and clears Cards validation/run/ticks; `select_tab(CARDS)` stops Sandbox playback. Both boards, undo stacks, layouts, and selections are preserved across switches.
- Sandbox tray `tray_tiles()` is all eight `Sg.all_tile_types()`; `select_tray_tile` accepts any valid tile type; `can_edit()` is true when Sandbox board exists and playback is not locked (even with zero cards).
- Sandbox playback: `grow()` PLAYING→PAUSED, PAUSED→PLAYING, otherwise fresh `SgSimulation.run(sandbox_board, SANDBOX_TICK_CAP)`. `run_result()` returns the Sandbox `SgSimulation.RunResult`; `validation()` is null; `validation_passed()` false; `validation_failures()`/`failure_keys()` empty; `completion_visible()` always false; validator is never called; `card_completed` never fires. `advance_playback_tick()` fails `NOT_PLAYING` unless PLAYING, exposes each tick's events, and sets COMPLETED + `KEY_STATUS_SANDBOX_SETTLED` on exhausting ticks. Mutations stop Sandbox playback first and clear completion/run result; tab switch stops playback to IDLE.
- `reset_board()` keeps its Cards-only semantics. Reduced-motion and signal-label flags remain shared controller flags.

## Test run artifact

- Path: `.gd-tools/artifacts/c090e065822b4db28d27292979602240/artifacts.json`
- Result: 370/370 passed, 0 failed, 0 skipped; 95.8% line / 88.8% branch coverage.

## Deviations

None. Only the two Touches files were modified and committed; no `.uid` sidecars were added and no files outside Touches were edited.

## Primary verification

- Date: 2026-12-22
- Phase base: `f2d59de2ea1aa53c978568e37392228fea943132`
- Head verified: `ee20cb14ccef1d9c9ccc17204facca95a65aa29f`
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit code: `0`
- Result: format/lint clean; `370/370` tests passed in `7.08s`; `95.8%` line coverage / `88.8%` branch coverage; headless import clean.
- Scope check: only `games/signal_garden/ui/play_controller.gd` and `tests/test_sg_play_controller.gd` changed; no state or secret violations; existing scene, Garden Shed, and profile tests passed untouched.
- Verdict: accepted as verified.
