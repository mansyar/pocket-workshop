# Phase 2 Verification — AudioDirector Fade & Overrides, UI Double-Fire Fix & Tile-Remove Cue

- **Track:** `20261226-audio-kit-runtime-upgrade` — Upgrade the synthesized audio kit and runtime cue behavior for balanced, mobile-audible, seamless sound
- **Phase:** 2 — AudioDirector Fade & Overrides, UI Double-Fire Fix & Tile-Remove Cue
- **Date:** 2026-12-26
- **Branch:** `fix/20261226-audio-kit-runtime-upgrade`
- **Base commit:** `f95fce883edc9d9cf748310966369b69e6cfc279`
- **Head commit:** `4d923b786c92194f84d740425ca32c23a43d15f6`
- **Result:** `verified`

## Commands Run

| Layer | Command | Exit | Summary |
| --- | --- | ---: | --- |
| static / format + lint | `gd-tools check --skip-test` | 0 | Format passed; lint passed (`No lint issues found`) |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | `465/465` tests passed (12.50 s); `92.6%` line coverage (>= 80%), `83.3%` branch coverage (>= 70%) |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | 0 | Clean headless filesystem scan and script/resource import |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-6 | `AudioDirector.start_pulse_hum()` fades in over ~30 ms and `stop_pulse_hum()` fades out over ~30 ms before halting playback; rapid start/stop/start cancels prior tweens cleanly, `_exit_tree()` stops immediately, and `is_pulse_hum_active()` matches logical active state. | Commit `2cc8891`; `autoload/audio_director.gd` implements `PULSE_HUM_FADE_SECONDS = 0.03`, `_kill_pulse_hum_tween()`, `_finish_pulse_hum_stop()`, avoids re-assigning unchanged `stream` (which stopped playback in Godot during rapid restart), and calls `stop_pulse_hum(true)` in `_exit_tree()`. Verified by `test_pulse_hum_fade_in_out_lifecycle`, `test_pulse_hum_rapid_toggle_and_exit_tree_cleanup`, and `test_pulse_hum_single_instance_respects_sfx_bus_and_stops_on_exit` in `tests/test_audio_director.gd`. | pass |
| AC-7 | `AudioDirector.play_cue(cue, volume_db, pitch_scale)` works with 1 or 3 arguments, keeps `CUE_NAMES.size() == 8`, and resets voice `volume_db`/`pitch_scale` cleanly when reusing voices from the pool. | Commit `2cc8891`; `play_cue(cue, volume_db = 0.0, pitch_scale = 1.0)` sanitizes non-finite/out-of-range inputs (`volume_db` clamped `[-80.0, 6.0]`, non-finite -> `0.0`; `pitch_scale` clamped `[0.25, 4.0]`, non-finite or `<= 0.0` -> `1.0`) and assigns both fields on every reuse. Verified by `test_cue_catalog_and_voice_pool_route_all_cues_to_sfx_bus` and `test_play_cue_overrides_gain_and_pitch_and_resets_reused_voices` in `tests/test_audio_director.gd`. `play_scene_audio.gd` keeps 1-arg calls when defaults are used. | pass |
| AC-8 | Pressing `RotateButton` emits `["rotate"]`, pressing `ContextButton` on Valve/Filter emits `["valve_toggle"]`, invalid clicks on action buttons emit `["invalid"]` without `ui_click`, and navigation/tab/hint/tray-select valid presses emit `["ui_click"]`. | Commit `4d923b7`; `connect_ui_click: bool = true` added to `_make_button()` in `play_scene.gd` / `play_scene_builder.gd`, auto `ui_click` omitted on dedicated/action buttons and `TraySlot_*` (`play_scene_refresh.gd`), and `play_scene_handlers.gd` emits `ui_click` only on `result.ok` (never paired with `invalid`). Verified by `test_audio_cues_map_place_rotate_invalid_valve_filter_and_ui_clicks` in `tests/test_sg_play_scene.gd`. | pass |
| AC-9 | Removing a placed tile via `RemoveButton` succeeds with a softer lower-pitched `ui_click` (and emits `["invalid"]` without `ui_click` when nothing removable is selected). | Commit `4d923b7`; `_apply_board_action("remove")` emits `play_audio_cue("ui_click", -3.0, 0.82)` on success and `play_audio_cue("invalid")` only on failure. Verified in `tests/test_sg_play_scene.gd` (`volume_db == -3.0`, `pitch_scale == 0.82` on success, `["invalid"]` on failure). | pass |

## Task Commits

- `2cc8891` — **P2.T1:** `feat(audio): add 30ms pulse_hum fade and optional play_cue overrides`
- `4d923b7` — **P2.T2:** `fix(audio): suppress double-fired ui_click and add tile-remove lift cue`

## Evidence Paths

- `autoload/audio_director.gd`
- `games/signal_garden/ui/play_scene.gd`
- `games/signal_garden/ui/play_scene_audio.gd`
- `games/signal_garden/ui/play_scene_builder.gd`
- `games/signal_garden/ui/play_scene_handlers.gd`
- `games/signal_garden/ui/play_scene_refresh.gd`
- `tests/test_audio_director.gd`
- `tests/test_sg_play_scene.gd`
- `D:\Projects\pocket-workshop\.gd-tools\artifacts\302ccf66daea460282776d3e212a978b\artifacts.json`

## Deviations

- **Minor naming alignment on completion next button:** The phase brief listed `NextCardButton` as keeping `connect_ui_click = true` and `PrevButton`/`NextButton` as omitting it. In `play_scene_builder.gd`, `_prev_button` is named `"PreviousCardButton"`, `_next_button` is named `"NextCardButton"`, and `_next_card_button` is named `"CompletionNextCardButton"`. Because **both** `_next_button` (`"NextCardButton"`) and `_next_card_button` (`"CompletionNextCardButton"`) connect to `_on_next_card_pressed` → `_after_card_nav(result)`, passing `connect_ui_click = false` on `"CompletionNextCardButton"` as well prevents a double `["ui_click", "ui_click"]` or `["ui_click", "invalid"]` fire from the completion panel. No files outside Phase 2 `Touches` were modified.

## Notes

- During P2.T1 verification, the new rapid-toggle test (`start → stop → start`) caught a subtle Godot engine behavior: reassigning `_pulse_hum_player.stream = stream` while already playing stops the `AudioStreamPlayer`. Guarding with `if _pulse_hum_player.stream != stream:` fixed rapid toggling so playback stays uninterrupted and ramps smoothly back to `0.0 dB`.
- During initial full-suite run, `SgPlayScene._make_button()` wrapper in `play_scene.gd` was missing the new optional `connect_ui_click: bool = true` parameter, causing `play_scene_builder.gd` reload failure under coverage instrumentation; adding the matching parameter fixed it completely.
- Initial new test assertions in `tests/test_sg_play_scene.gd` assumed `ResetButton` cleared undo history and selection; in Signal Garden reset is undoable and preserves selection, so the invalid `UndoButton`/`RotateButton` checks were moved to a fresh scene.
- `AudioSpy` in `tests/test_sg_play_scene.gd` accepts optional `volume_db` and `pitch_scale` defaults and records call dictionaries in `cue_calls` alongside `cues: Array[String]`.
- Coverage instrumentation reports `res://.conductor/evidence/art-polish/capture.gd` as uncovered (pre-existing outside Phase 2 `Touches`); total measured coverage remains well above thresholds (`92.6%` line / `83.3%` branch).
- Human audio listening on desktop speakers, closed-back headphones, and Android phone speakers remains **pending** per `conductor/workflow.md` (`manual_exceptions`).

## Primary verification

- **Checkpoint:** `218b43c` (`fix(audio): add pulse_hum 30ms fade, play_cue overrides, and suppress double ui_click`)
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && C:\Godot\godot_console.exe --headless --path . --import`
- **Exit code:** `0`
- **Result:** `verified` — format/lint clean, `465/465` tests passed (`92.6%` line / `83.3%` branch), headless import exit `0`.
- **Guards:** zero state violations, zero secret violations, zero files outside Phase 2 `Touches`.
- **Accepted note:** `CompletionNextCardButton` (`_next_card_button`) also sets `connect_ui_click = false` because it shares `_on_next_card_pressed -> _after_card_nav(result)` with `NextCardButton`.
