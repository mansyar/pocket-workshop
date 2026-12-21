# Phase 3 Verification - Playable Scene, Board View, HUD Shell, and Playback Presentation

**Track:** `20261221-signal-garden-board-ui`
**Branch:** `feat/20261221-signal-garden-board-ui`
**Base:** `9b961725eaaeb0fcc6a6b833b2d4fbd204b85b17` (`feat(art): rework flower growth and channel cues`)
**Status:** verified (headless); visual pixel/touch QA remains for Phase 5

## Task-to-commit mapping

| Task | Scope | Commit |
| --- | --- | --- |
| P3.T1.1 / P3.T1.2 | Custom-drawn `SgBoardView` rendering, reworked flower art contract, tile states/rotations, trace playback visuals, reduced motion, signal labels, transient clearing, and board-view tests | `dda6042c2036b1e58af5cca763b631a4b4766e6b` |
| P3.T2.1 / P3.T2.2 | `SgPlayScene` scene/script shell, theme variations, HUD/tray/controls/completion/error/seed/sandbox wiring, timer lifecycle, keyboard/focus/accessibility wiring, controller zero-card testability, coverage exclusions | `9be9c54cf0477014337548a7cb58bfd34dcb0181` |
| P3.T3.1 | Play-scene contract/integration tests and Phase 3 gate verification | `1c54bc987e4325f1e4eb651a787aad71ad2af4a0` |

Phase 3 code/test commits are content-identical to the tree that passed the exact gate below. The evidence file itself is intentionally left uncommitted for the primary state commit.

## Files changed

Committed:
- `games/signal_garden/ui/board_view.gd` (+ `.uid`)
- `games/signal_garden/ui/play_scene.gd` (+ `.uid`)
- `games/signal_garden/ui/play_scene.tscn`
- `games/signal_garden/ui/play_controller.gd`
- `tests/test_sg_board_view.gd` (+ `.uid`)
- `tests/test_sg_play_scene.gd` (+ `.uid`)
- `common/i18n/sg_strings.csv`
- `common/i18n/sg_strings.en.translation`
- `gd-tools.toml`

Uncommitted (this evidence file):
- `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-3.md`

No changes were made to `project.godot`, boot files, `common/ui/storybook_theme.tres`, Phase 2 art/recipes, core scripts, README/CHANGELOG, or other Conductor state.

## Controller / scene binding contract

### `SgBoardView` (`games/signal_garden/ui/board_view.gd`, `class_name SgBoardView`)
- Custom-drawn `Control` (`VIEW_SIZE = 208x208`, `FRAME_MARGIN = 4`) using committed art and `WarmGardenPalette` colors only; no stock controls or ad-hoc hex.
- Pure helpers: `compute_layout`, `cell_rect`, `cell_center`, `hit_cell` (generous 8px snap padding; left-click and primary-touch only; empty/out-of-view clicks ignored). Integer cells are 32px for dev-sized boards and adapt down without clipping/overlap for larger boards up to 12x12 (7x7 covered).
- Tile mapping: static PNGs for Straight/Elbow/Splitter/Bridge/Delay; Valve sheet frame 0=open, 1=closed; Filter sheet 0=Water, 1=Light; Gate sheet 0=passive, 1=active. Artwork rotates clockwise 0..3 around the cell center.
- Reworked flowers: unbloomed = `sg_flower_base.png` + required bottom frame (`sg_flower_required.sheet.png`, Water=0/Light=1/Both=2) + accumulated top pips (`sg_flower_accumulated.sheet.png`, same mapping, omitted when accumulated == 0); bloomed = `sg_flower_bloomed.png` hiding both overlays. Final states settle from `RunResult`.
- Trace playback consumes `controller.current_tick_events()` only; never re-simulates or mutates the board. Emission pulses use Water/Light pulse sheets from `from_cell`/`cell` to `target_cell`; block events use `sg_blocked_puff.sheet.png` plus all six reason keys/icons; receptions add top pips; blooms run 5-frame `sg_flower_bloom_flourish.sheet.png` at 160ms/frame as full-cell override (frame 3 matches bloomed, frame 5 sparkles) and settle to bloomed/partial result. Gate active state updates from control-side emission.
- Reduced Motion: no tween/wobble/glow/flourish animation; discrete static markers/pulses and immediate bloomed + static highlight. Signal Labels: translated icon+text diagnostic cues via `tr(key)` near sources/targets/blocks.
- Explicit `clear_transient()` clears pulses, blocks, flourishes, cues, accumulated/bloomed overlay state, active gates, highlights, and nudge; `play_invalid_nudge`/`clear_nudge` handle gentle invalid feedback.
- Snapshot/test API: `get_render_snapshot`, `get_pulses`, `get_blocks`, `get_signal_cues`, `get_nudge_cell`, `get_flourish_frame`, `has_flourish`, `has_transient`, `apply_tick_events`, `apply_run_result`, `settle_run_result`, `clear_transient`.

### `SgPlayScene` (`games/signal_garden/ui/play_scene.tscn` + `play_scene.gd`, `class_name SgPlayScene`)
- Root full-rect 640x360 `Control` with `custom_minimum_size = (640, 360)` and `storybook_theme.tres` assigned for standalone use; controller is owned by the scene, not duplicated. `_ready()` initializes from default dev-card discovery; `initialize_for_paths(card_paths)` is the testable entry point (explicit empty array = zero cards).
- Controller retains all board, selection, undo, validation, playback, hint, error, tab, and accessibility state. Scene handlers only call controller actions and call `refresh_view()` to re-sync all controls/visibility/copy from controller state.
- Layout: 8px grid positions, 16px safe margin; theme variations used: `StorybookPanel`, `HeaderPanel`, `TrayPanel`, `SeedNotePanel`, `CompletionPanel`, `ErrorPanel`, `SandboxPanel`, `GrowButton`, `PrimaryButton`, `SecondaryButton`, `IconButton`, `TabButton`, `SlotButton`, `HeadingLabel`, `BodyLabel`, `SubtleLabel`.
- Header: title, one-line goal, card progress, previous/next buttons, optional `keep_closed`/`max_tiles` icon + translated constraint labels (`SG_CONSTRAINT_KEEP_CLOSED`, `SG_CONSTRAINT_MAX_TILES`).
- Tray: generated from `controller.tray_tiles()` as `SlotButton`s with 32x32 atlas icons, `custom_minimum_size >= 44x44`, selected/toggle state, translated tile name tooltip and selection label.
- Selection actions: Rotate/Remove; contextual valve Open/Close and Filter Water/Light switch only shown/enabled when applicable; all buttons `>= 44x44` and Grow `>= 64x44`. Invalid edits call `play_invalid_nudge(cell)` and never mutate the board.
- Grow uses `controller.grow_action_label_key()` plus grow icon; pause/resume/replay/refresh paths stop or start `PlaybackTimer` (wait 0.25, one-shot false) only while PLAYING and not hidden by hint/error/sandbox. Completion uses `CompletionPanel` title/note keys + Next-card via `controller.next_card()` (wrap), no modal/save. Failed validation copy comes from status/validation keys (`SG_STATUS_NEEDS_BLOOM`, `SG_STATUS_KEEP_CLOSED`, `SG_STATUS_TOO_MANY_TILES`, `SG_STATUS_NOT_READY`), never "Wrong/Error/Fail".
- Error overlay: shown while `has_load_errors()` has an active load error or no valid cards; Continue uses `select_next_valid_card()` / `select_first_valid_card()` and stays safe with zero valid cards (disabled Continue, no crash).
- Seed Note overlay: title/text/icon-label from controller keys, pictogram from `hint_icon_path()` (`hint.<tile>` -> `sg_tile_<tile>.png`, fallback `ui_icon_hint.png`), Close button. Opens via `controller.toggle_hint()` (pauses active playback), closing leaves board/completion unchanged.
- Cards | Sandbox tabs: active tab marked by `button_pressed`, distinct icon, translated text, and active-tab marker movement (not color alone). Sandbox stops playback, clears transient, hides card content, shows `SandboxPanel` title/body + large Return to Cards button preserving the in-memory board/undo state.
- Lifecycle/input: Undo/Reset/Hint/card nav/tab nav stop the timer, clear or settle board transient as appropriate, and refresh every time; `_exit_tree()` stops the timer. Buttons use real `pressed` signals and BoardView emits `cell_clicked`; `_unhandled_key_input` maps Space/Ctrl+Z/H through `controller.map_shortcut` / `controller.dispatch_shortcut`. Focus chain wires `focus_next`/`focus_previous` and neighbor paths across all buttons (including tray slots); all buttons use `FOCUS_ALL` with theme focus styling.

### External copy/art additions (justified deviations)
- Added minimal keys to `common/i18n/sg_strings.csv`: `SG_CONSTRAINT_KEEP_CLOSED`, `SG_CONSTRAINT_MAX_TILES`, `SG_BLOCK_EMPTY`, `SG_BLOCK_BLOCKED_CELL`, `SG_BLOCK_NO_PORT`, `SG_BLOCK_CLOSED_VALVE`, `SG_BLOCK_FILTERED`, `SG_BLOCK_GATE_CLOSED`. Regenerated `sg_strings.en.translation` through Godot import; scene tests assert every new key resolves and all visible text/tooltips match a CSV translation template.
- `play_controller.gd` constructor gained optional `discover_when_empty: bool = true` (default preserves prior empty-array discovery behavior); `SgPlayScene.initialize_for_paths()` passes `false` for an explicit empty array so zero-card behavior is testable without changing prior controller tests.
- `gd-tools.toml` adds coverage exclusions only for `games/signal_garden/ui/play_scene.gd` and `games/signal_garden/ui/board_view.gd`. File-level excludes are supported; `play_controller.gd` and `games/signal_garden/core/**` remain measured (confirmed in `--show-uncovered` output).
- Godot-generated `.uid` sidecars for new scripts/scenes/tests are included alongside their sources.

## Tests added

### `tests/test_sg_board_view.gd` (12 tests)
1. `test_geometry_layouts_cover_1x1_4x3_7x7_and_12x12_without_clipping`
2. `test_tile_art_mapping_all_types_states_and_clockwise_rotation`
3. `test_flower_art_contract_layers_required_accumulated_bloomed_and_flourish`
4. `test_block_reason_keys_and_icon_mapping_for_all_six_reasons`
5. `test_board_snapshot_renders_blocked_sources_flowers_tiles_locked_and_cues`
6. `test_snapshot_tile_states_for_filter_light_valve_closed_and_both_flower`
7. `test_trace_events_pulses_blocks_receptions_flourish_and_final_settle`
8. `test_gate_activation_from_control_side_emission`
9. `test_reduced_motion_uses_discrete_static_markers_without_flourish_or_glow`
10. `test_signal_labels_add_diagnostic_icon_text_cues`
11. `test_invalid_nudge_and_clear_transient_clear_pulses_nudges_and_flower_state`
12. `test_left_click_and_primary_touch_activate_cells_other_inputs_ignored`

### `tests/test_sg_play_scene.gd` (17 tests)
1. `test_scene_loads_headlessly_with_required_nodes_theme_variations_sizes_and_layout`
2. `test_external_icon_and_hint_mapping_and_all_new_strings_resolve`
3. `test_all_visible_labels_and_buttons_resolve_from_translation_keys`
4. `test_tray_selection_place_select_rotate_remove_and_undo_reset`
5. `test_valve_and_filter_context_controls_only_when_applicable`
6. `test_gentle_invalid_edit_feedback_and_fixtures_blocked_cells_never_mutate`
7. `test_grow_pause_resume_replay_hint_pause_and_timer_binding`
8. `test_completion_banner_next_card_replay_and_gentle_validation_copy`
9. `test_seed_note_overlay_content_icon_close_and_no_board_or_completion_mutation`
10. `test_sandbox_tab_stops_playback_shows_panel_and_return_preserves_board`
11. `test_card_navigation_header_progress_constraints_and_wrap`
12. `test_error_state_load_error_continue_and_zero_card_paths_no_crash`
13. `test_keyboard_shortcuts_focus_order_and_equivalent_visible_buttons`
14. `test_timer_timeout_applies_tick_events_and_stops_on_completion_and_guards`
15. `test_tab_press_while_playing_stops_playback_and_clears_transient`
16. `test_reduced_motion_and_signal_labels_binding_refresh_view`
17. `test_exit_tree_stops_timer`

Headless only; no display/window/external binaries required. No runtime screenshot was attempted because Phase 3 verification is headless; visual/px critique, Windows/Android touch spot-checks, and full main-scene visual QA remain in Phase 5 per brief.

## Verification

Exact command run synchronously in foreground from `D:\Projects\pocket-workshop`:

```text
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

- **Exit code:** `0`
- **Format/lint:** `[OK] format: passed`, `[OK] lint: passed`, `[OK] No lint issues found`, tests skipped for `check --skip-test`.
- **Tests:** `246 total, 246 passed, 0 failed, 0 skipped` in `2.08s`; `[OK] All 246 test(s) passed.` (includes 29 new Phase 3 board-view/scene tests).
- **Coverage:** `96.4%` lines (threshold 80%), `91.2%` branches (threshold 70%).
- **`--show-uncovered` measurement check:** lists `games/signal_garden/core/card_definition.gd`, `core/card_validator.gd`, `core/simulation.gd`, and `games/signal_garden/ui/play_controller.gd`; `board_view.gd` and `play_scene.gd` are absent from coverage as intended presentation-glue exclusions.
- **Godot import:** `Godot Engine v4.8.stable.official.6b1d9928d`, exit 0, no errors; translation resource regenerated.

## Acceptance criteria status

- **AC-2 - Verified (headless rendering contract):** board snapshots/geometry/art mapping tests cover blocked cells, source sides/channels, layered flower required/accumulated/bloomed cues, all tile/state/rotation textures and sheet frame indexes, locked markers, selection highlight, allowed/disabled cues, and state-change refresh through scene edits. Pixel-level visual critique is deferred to Phase 5.
- **AC-3 - Verified:** tray contains only allowed tiles; place/select/rotate/remove/valve/filter and undo/reset tested through real scene Button signals and BoardView hit input; blocked/fixture/locked/occupied invalid edits nudge without mutation; editing controls disabled during playback; all buttons/tray slots meet >=44x44 (Grow >=64x44); focus order via focus neighbors; tap/mouse paths tested.
- **AC-4 - Verified (headless):** Grow uses controller validation/playback; trace visual mapping tests cover emission pulses, all six block reasons, flower receptions, 5-frame bloom flourish and final settle; scene tests cover pause/resume/replay, completion banner + Next, failed-validation gentle copy, Reduced Motion and Signal Labels binding, and timer cleanup/stale-callback guards. Visual QA deferred to Phase 5.
- **AC-5 - Verified:** Undo/Reset tested for edits and reset; card navigation resets board/playback/undo via controller; Seed Note overlay content/icon/open/pause/close without board or completion mutation tested.
- **AC-7 - Verified:** 640x360 8px-grid/16px-safe-margin layout, header title/goal/constraints/progress/prev-next, board, tray, Grow/Undo/Reset/Hint, Cards|Sandbox tabs with non-color active marking, Sandbox future page + return preserving board, translation-key-only player copy (template-matched against CSV, all 8 new keys resolved), focus neighbors, and Space/Ctrl+Z/H accelerators tested. No "Wrong", "Error", or "Fail" in player copy.

## Deviations

1. `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation` - minimal new keys for graceful block-reason diagnostics and header constraint labels; regenerated by Godot import; tested resolution.
2. `games/signal_garden/ui/play_controller.gd` - optional constructor flag preserves default discovery while allowing explicit zero-card scene initialization for error-state testing.
3. `gd-tools.toml` - coverage excludes only scene/presentation glue (`play_scene.gd`, `board_view.gd`); core and `play_controller.gd` remain measured.
4. New `.uid` sidecars are Godot-generated metadata accompanying the new scripts/tests.

## Blockers

None.

## Primary verification

- **Verified by:** primary orchestrator on 2026-12-21.
- **Head inspected:** `1c54bc987e4325f1e4eb651a787aad71ad2af4a0` (`dda6042`, `9be9c54`, `1c54bc9`) on `feat/20261221-signal-garden-board-ui` at base `9b961725eaaeb0fcc6a6b833b2d4fbd204b85b17`; evidence untracked before acceptance, tree otherwise clean.
- **Guard result:** only within-Touches files plus accepted deviations changed; no conductor-state or secret violations; reported commits squashable.
- **Independent gate rerun:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
  - `gd-tools check --skip-test`: exit 0, format/lint passed.
  - `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`: exit 0, 246/246 tests passed in 2.56s, 96.4% line coverage / 91.2% branch coverage; uncovered report still lists `play_controller.gd` and core scripts, confirming presentation-only exclusions.
  - `godot --headless --path . --import`: exit 0, clean import.
- **Scope confirmation:** gameplay/controller logic remains in `SgPlayController`; scene/presentation glue (`play_scene.gd`, `board_view.gd`) only excluded from coverage; no core rules, theme, Phase 2 art (except pre-phase flower rework already verified at `9b96172`), boot scene, main scene, or docs changed.
- **Accepted deviations:** 8 minimal translation keys in `common/i18n/sg_strings.csv` with regenerated `.en.translation` for constraint/block-reason copy; optional `discover_when_empty` constructor flag in `play_controller.gd` defaulting to prior discovery behavior; file-level coverage exclusions for `play_scene.gd` and `board_view.gd`; Godot-generated `.uid` sidecars.
- **Result:** Phase 3 independently verified (headless). Visual pixel critique and Windows/Android runtime touch QA remain planned in Phase 5.
