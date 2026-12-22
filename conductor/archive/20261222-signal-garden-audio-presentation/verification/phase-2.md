# Phase 2 Verification — Signal Garden Audio Director and Presentation Wiring

- **Track:** `20261222-signal-garden-audio-presentation`
- **Phase:** 2 — Audio director and presentation wiring
- **Date:** Tue Dec 22 2026
- **Branch:** `feat/20261222-signal-garden-audio-presentation`
- **Base commit:** `b075315f3195e1b41478c0619306eb7d6d4634cd`
- **Head commit (implementation):** `a9561b38d86bad662d82deb928fb6897eaa9a0f1`
- **Result:** verified

## Verification Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Full phase gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | All checks passed; 401/401 tests passed; 95.8% lines / 88.7% branches; import and smoke boot clean |
| Format | `gd-tools check --skip-test` (format) | 0 | `format: passed` |
| Lint | `gd-tools check --skip-test` (lint) | 0 | `lint: passed`, no lint issues found |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` in full gate | 0 | 401 total, 401 passed, 0 failed, 0 skipped; 95.8% line coverage (threshold 80%), 88.7% branch coverage (threshold 70%) |
| Headless import | `godot --headless --path . --import` in full gate | 0 | Godot 4.8 headless import clean |
| Headless smoke boot | `godot --headless --path . --quit-after 2` in full gate | 0 | Clean startup and exit with AudioDirector autoload ambient loop active |

Run artifact: `D:\Projects\pocket-workshop\.gd-tools\artifacts\6d9079cd0ed94672b199d655c1b9f05d\artifacts.json`.

## Acceptance Criteria Evidence

| AC | Status | Evidence |
| --- | --- | --- |
| AC-4 | Pass | `AudioDirector` exposes `CUE_CATALOG`/`CUE_NAMES` for all eight cues mapped to `res://assets/audio/sfx/<name>.wav`; `play_cue` routes one-shots through a capped reusable 8-voice pool on the SFX bus, handles overlapping cues, and warns + returns false for unknown cues or missing/unloadable streams without crashing. Covered by `tests/test_audio_director.gd` (`test_cue_catalog_and_voice_pool_route_all_cues_to_sfx_bus`, `test_play_cue_unknown_and_unloadable_streams_return_false`). Headless-safe. |
| AC-5 | Pass | One `AmbientPlayer` on the Ambient bus starts in `_ready` after profile audio application, loops `garden_ambience.ogg` at `-6.0 dB` playback gain (`AMBIENT_GAIN_DB`, modest trim below the `-10 dBFS` ambient master), follows Master/SFX/Ambient profiles through buses, is idempotent on repeat start, and stops cleanly in `_exit_tree`. Covered by `tests/test_audio_director.gd` (`test_ambient_starts_reduced_loops_and_respects_ambient_bus`, existing bus/profile tests). |
| AC-6 | Pass | Single `PulseHumPlayer` on the SFX bus with looping `pulse_hum.wav`; `start_pulse_hum`/`stop_pulse_hum`/`set_pulse_hum` are idempotent and never create a second instance. Play scene starts the loop only while simulation playback actively runs and stops on pause, stop/reset, completion, hint pause, tab switch, overlay page open, and scene exit. Covered by `tests/test_audio_director.gd` (`test_pulse_hum_single_instance_respects_sfx_bus_and_stops_on_exit`) and `tests/test_sg_play_scene.gd` (`test_audio_playback_plays_bloom_and_card_complete_once_with_pulse_lifecycle`, `test_audio_pulse_hum_stops_on_pause_stop_tab_page_and_exit`). |
| AC-7 | Pass | Gameplay/UI wiring covered by `test_audio_cues_map_place_rotate_invalid_valve_filter_and_ui_clicks`, `test_audio_playback_plays_bloom_and_card_complete_once_with_pulse_lifecycle`, `test_audio_reduced_motion_keeps_cues_and_pulse_active`, `test_audio_card_complete_not_fired_on_profile_restore_with_completed_cards` in `tests/test_sg_play_scene.gd`; Garden Shed click/toggle/slider coverage in `tests/test_garden_shed_page.gd` (`test_audio_ui_click_on_buttons_and_toggles_but_not_sliders_or_escape`); Postcards back-button click coverage in `tests/test_sg_postcards_page.gd` (`test_audio_ui_click_on_back_button_but_not_escape_or_programmatic_back`). Existing visual counterpart tests remain green. |
| AC-8 | Pass | Full gate command passed with exit 0: format/lint clean, all 401 tests pass, 95.8% line coverage (>= 80%) and 88.7% branch coverage (>= 70%), headless import and `--quit-after 2` smoke boot clean. |

## Cue and Event Mapping

| Cue | Asset / bus | Event trigger | Lifecycle / dedup | Tests |
| --- | --- | --- | --- | --- |
| `place` | `res://assets/audio/sfx/place.wav` / SFX | Successful tile placement on an empty board cell from tray selection in play scene | One-shot per actual placement; selecting/board clicks without placement do not fire | `test_audio_cues_map_place_rotate_invalid_valve_filter_and_ui_clicks` |
| `rotate` | `res://assets/audio/sfx/rotate.wav` / SFX | Successful board selection `rotate` action | One-shot on `result.ok` | same |
| `invalid` | `res://assets/audio/sfx/invalid.wav` / SFX | Rejected placement, blocked/locked/fixture cell, failed rotate/remove/valve/filter/undo/reset/card navigation/seed switch/grow/continue actions | One-shot on failed action result alongside gentle visual nudge | same (`locked` cell invalid); existing invalid feedback tests green |
| `valve_toggle` | `res://assets/audio/sfx/valve_toggle.wav` / SFX | Successful valve open/close (`toggle_selected_valve`) and filter channel switch (`switch_selected_filter`) | One-shot per successful context action; no gate toggle exists in controller/board/UI | same (valve + `FIXTURE_CHANNELS` filter) |
| `bloom` | `res://assets/audio/sfx/bloom.wav` / SFX | Playback tick trace contains `EVENT_FLOWER_BLOOM` | At most one cue per tick via `_tick_has_bloom`; multiple bloom events in one tick collapse to one cue | `test_audio_playback_plays_bloom_and_card_complete_once_with_pulse_lifecycle` |
| `card_complete` | `res://assets/audio/sfx/card_complete.wav` / SFX | Controller `card_completed` signal for a newly completed card | Fires once on first completion; never on profile load/restore of already-completed cards, and replaying a solved card does not re-fire | `test_audio_playback_plays_bloom_and_card_complete_once_with_pulse_lifecycle`, `test_audio_card_complete_not_fired_on_profile_restore_with_completed_cards` |
| `ui_click` | `res://assets/audio/sfx/ui_click.wav` / SFX | Buttons, tabs, toggles, navigation in play scene, Garden Shed, and Postcards | One cue per press/toggle; no slider drags/keys, timer ticks, Escape, programmatic sync, or duplicate page/scene clicks (page and scene each own one side of navigation) | `test_audio_cues_map_place_rotate_invalid_valve_filter_and_ui_clicks`, `test_audio_ui_click_on_buttons_and_toggles_but_not_sliders_or_escape`, `test_audio_ui_click_on_back_button_but_not_escape_or_programmatic_back` |
| `pulse_hum` | `res://assets/audio/sfx/pulse_hum.wav` / SFX (single looping player) | Active simulation playback in play scene (Cards and Sandbox) | Single-instance; starts when timer actively runs, stops on pause/stop/completion/hint/page open/tab switch/scene exit; SFX bus volume/mute applies; one-shot voice pool uses a non-looping duplicate if `play_cue("pulse_hum")` is called | `test_pulse_hum_single_instance_respects_sfx_bus_and_stops_on_exit`, `test_audio_pulse_hum_stops_on_pause_stop_tab_page_and_exit` |

## Evidence Paths

- `conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-2.md` (this file)
- `autoload/audio_director.gd`
- `games/signal_garden/ui/play_scene.gd`
- `games/signal_garden/ui/garden_shed_page.gd`
- `games/signal_garden/ui/postcards_page.gd`
- `tests/test_audio_director.gd`
- `tests/test_sg_play_scene.gd`
- `tests/test_garden_shed_page.gd`
- `tests/test_sg_postcards_page.gd`

## Deviations

- None. No files outside the phase-2 touch list, no `.uid` files generated, and no Conductor state files were modified.

## Notes

- Ambient gain chosen: `AMBIENT_GAIN_DB = -6.0` dB on the Ambient bus (`AMBIENT_PATH` asset remains mastered at `-10 dBFS`); Master/SFX/Ambient bus layout and autoload order are unchanged.
- No gate toggle exists in the play controller, board, or UI; `valve_toggle` is wired to valve open/close and filter switch only, as no gate-toggle action exists to wire.
- Audio remains supplementary: no gameplay outcomes, board state, completion persistence, or visual feedback behavior changed; existing tests were not weakened or removed.
- Reduced Motion still keeps audio cues and pulse-hum lifecycle active; test verifies visual reduced-motion markers remain simultaneous with audio.
- Headless-safe: all players use `AudioStreamPlayer` with bus routing and graceful warning/return for missing streams/cues; no hardware required.

## Primary verification

- **Verified by:** Conductor primary, 2026-12-22
- **Phase base:** `b075315f3195e1b41478c0619306eb7d6d4634cd`
- **Head reviewed:** `541fca8412f09ab2371f6c90a06a7950a21a9774` (implementation `a9561b38d86bad662d82deb928fb6897eaa9a0f1`)
- **Exact gate:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Exit code:** `0`
- **Result:** lint/format passed; 401/401 tests passed; 95.8% lines / 88.7% branches; headless import and smoke boot clean.
- **Guard:** `phase_guard.py --phase 2` returned `ok: true`; all 8 code/test files are within Touches, no state or secret violations, evidence file present, working tree clean.
- **Diff review:** `AudioDirector` keeps existing bus volume/mute behavior, adds cached cue catalog, 8-voice pool, single looping ambient player at `-6.0 dB` on Ambient, single pulse-hum player on SFX, and missing-stream/unknown-cue warnings. Play scene wires place/rotate/invalid/valve_toggle/bloom/card_complete/ui_click and pulse-hum lifecycle; Garden Shed and Postcards wire ui_click without slider drags. No gameplay outcomes changed.
- **AC confirmation:** AC-4, AC-5, AC-6, AC-7, AC-8 verified by primary exact gate and diff review. No gate-toggle action exists in the current controller, so valve_toggle covers valve open/close and filter switch as recorded.
