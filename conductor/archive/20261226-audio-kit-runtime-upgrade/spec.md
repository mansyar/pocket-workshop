# Upgrade the Synthesized Audio Kit and Runtime Cue Behavior — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Upgrades Pocket Workshop / Signal Garden's original offline-synthesized audio kit (`tools/audio/synth_audio.py`, all 8 WAV cues under `assets/audio/sfx/`, and `assets/audio/ambient/garden_ambience.ogg`) and fixes runtime cue playback issues in `autoload/audio_director.gd` and `games/signal_garden/ui/`. The goal is a balanced, warm, organic acoustic-storybook mix that stays clearly audible on Android phone speakers, eliminates the Vorbis loop-seam click and start/stop clicks, removes DC offset, stops `ui_click` from double-firing over dedicated gameplay cues, and adds a subtle wood-lift cue on tile removal — with zero new runtime dependencies or asset files.

## Problem / Motivation

The audio audit in `docs/ART_SOUND_EVALUATION.md` (§§7–8) graded the v0.1.0 sound kit **C- (60/100)** due to measurable defects:

- **Inverted loudness hierarchy:** Peak-only normalization leaves `invalid.wav` as the loudest cue in the game (−13.07 LUFS, louder than `card_complete.wav`) and `pulse_hum.wav` as a continuous −14.02 dBFS RMS drone on the SFX bus.
- **Mobile phone-speaker blind spot:** `place.wav` (99.9% < 300 Hz), `invalid.wav` (100% < 300 Hz), and `pulse_hum.wav` (97.8% < 300 Hz) nearly disappear on small Android speakers.
- **Audible loop seam & start/stop clicks:** `garden_ambience.ogg` encodes a non-zero boundary (`+0.192 → +0.209`) through lossy Vorbis, creating a `7.82×` RMS step jump, `11.7×` 2nd-derivative spike, and `+6.0 dB` > 4 kHz click at the 16 s wrap; `pulse_hum.wav` starts at `+0.0669` and stops instantaneously with no fade.
- **DC offset & sterile synth timbre:** `valve_toggle.wav` carries `+4.41e-03` DC offset; pitched cues rely on dry 1–3 harmonic sines with little distinction between `bloom` and `card_complete`, and `ui_click.wav` is a pure 920→600 Hz sine blip.
- **Double-triggered UI clicks & silent removal:** Gameplay buttons (`RotateButton`, `ContextButton`, `RemoveButton`, `GrowButton`, `UndoButton`, `ResetButton`, etc.) fire `ui_click` simultaneously with their dedicated SFX (or `invalid` on failure), and removing a tile emits no cue on success.

## Goals & Success Metrics

- **Goal:** Balanced, cozy, mobile-audible storybook audio kit with seamless loops and clean runtime cues.
- **Metrics:**
  - `invalid` and `pulse_hum` sit well below `bloom` and `card_complete` in active RMS / approximate K-LUFS.
  - `>= 50%` acoustic energy in `300–3500 Hz` for `place`, `invalid`, `valve_toggle`, and `rotate`.
  - DC offset `< 1e-4` across all 8 WAV cues.
  - Decoded `garden_ambience.ogg` loop-seam step `<= 2.0×` RMS step with no `> 4 kHz` burst spike, and `pulse_hum.wav` starts at zero (`|x[0]| <= 0.002`) with smooth 30 ms fade-in/out in `AudioDirector`.
  - Byte-identical SHA-256 across all 8 WAVs on repeated runs of `python tools/audio/synth_audio.py`.
  - Zero double-fired `ui_click` on buttons emitting dedicated cues (`Rotate`, `Context`/Valve/Filter, `Remove`, and failed action buttons).
  - All automated checks (`gd-tools check`, `gd-tools test --coverage`, headless import/smoke, Windows + Android exports) exit `0`.

## Scope

### In Scope

- Add shared DSP primitives to `tools/audio/synth_audio.py`: `_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, `_master_cue` (Active RMS targeting + soft-knee peak ceiling), and decoded-OGG Vorbis loop-seam measurement.
- Regenerate all 8 WAV SFX cues (`place`, `rotate`, `invalid`, `valve_toggle`, `pulse_hum`, `bloom`, `card_complete`, `ui_click`) following `docs/ART_SOUND_EVALUATION.md` §8.2 recipes (with `pulse_hum.wav` extended `1.0 s → 2.0 s` zero-phase seamless loop).
- Regenerate `assets/audio/ambient/garden_ambience.ogg` as a `24.0 s` zero-phase Vorbis-safe seamless loop (`-q:a 5`, mono 48 kHz, `-fflags +bitexact`).
- Add automated DSP verification mode (`python tools/audio/synth_audio.py --verify`) covering DC offset, loudness ordering, mobile-band energy ratio, decoded OGG seam ratio & > 4 kHz click check, and WAV reproducibility.
- Update `autoload/audio_director.gd`:
  - Add 30 ms fade-in/out tween on `start_pulse_hum()` / `stop_pulse_hum(immediate: bool = false)` while preserving idempotency, immediate `is_pulse_hum_active()` semantics, and `_exit_tree()` immediate cleanup.
  - Add optional `volume_db: float = 0.0, pitch_scale: float = 1.0` parameters on `play_cue()` (backwards-compatible defaults) so tile removal can play a softer lower-pitched `ui_click` without adding a 9th WAV cue.
- Update `games/signal_garden/ui/play_scene.gd`, `play_scene_audio.gd`, `play_scene_builder.gd`, `play_scene_handlers.gd`, and `play_scene_refresh.gd`:
  - Suppress simultaneous `ui_click` on `RotateButton`, `RemoveButton`, and `ContextButton` (which emit dedicated cues or `invalid`), and suppress `ui_click` on `invalid` results for action buttons (`GrowButton`, `UndoButton`, `ResetButton`, `PrevButton`/`NextButton`, `PrevSeedButton`/`NextSeedButton`, `ErrorContinueButton`, `TraySlot_*`).
  - Emit a subtle wood-lift cue (`ui_click` at `volume_db = -3.0, pitch_scale = 0.82`) when `remove_selected_tile()` succeeds.
- Update existing tests (`tests/test_sg_play_scene.gd`, `tests/test_audio_director.gd`, and `tests/test_audio_kit.gd`) to cover the new behavior and preserve coverage gates.
- Update `CREDITS.md`, `tools/audio/README.md`, `CHANGELOG.md` (under `[0.1.0]` per release workflow guard), and `conductor/tech-stack.md` (dated RM-11 note during doc sync).

### Out of Scope

- Adding new WAV cue files beyond the locked 8-cue catalog or changing `default_bus_layout.tres` bus names.
- Adding runtime dependencies (Python/scipy/ffmpeg remain dev-only and excluded from exports).
- Changing art recipes, UI layout, fonts, or postcard illustrations (RM-12 / RM-13).
- Completing human-only audio listening, playtest, Android physical QA, or release tagging (RM-14 / `docs/RELEASE.md`).
- Modifying `games/signal_garden/core/` simulation or card/save schemas.

## Bug Details

- **Reproduction steps:**
  1. Run DSP measurement on pre-fix `assets/audio/sfx/*.wav` and decoded `assets/audio/ambient/garden_ambience.ogg` (`ffmpeg`).
  2. Observe `invalid.wav` at −13.07 LUFS, `pulse_hum.wav` at −14.02 dBFS RMS (`x[0] = +0.0669`), `valve_toggle.wav` DC offset `+4.41e-03`, `< 300 Hz` dominance on `place`/`invalid`/`pulse_hum`, and `garden_ambience.ogg` wrap jump (`7.82×` RMS step, `+6.0 dB` > 4 kHz burst).
  3. Trigger `RotateButton` or `ContextButton` in `SgPlayScene` and observe `["ui_click", "rotate"]` / `["ui_click", "valve_toggle"]` emitted on the same frame.
- **Expected behavior:** Balanced Active-RMS loudness hierarchy (`card_complete > bloom > place/valve_toggle/rotate > invalid/ui_click > pulse_hum > garden_ambience`), mobile-audible `300–3500 Hz` presence, DC offset `< 1e-4`, seamless loop wraps, faded `pulse_hum` start/stop, single dedicated cue per button press, and subtle cue on tile removal.
- **Actual behavior:** Peak-only normalization inverts loudness (`invalid` loudest), sub-300 Hz cues vanish on phone speakers, `garden_ambience.ogg` clicks at 16 s, `valve_toggle.wav` has DC offset, `pulse_hum.wav` hard-cuts on non-zero amplitude, and `ui_click` double-fires with gameplay SFX.
- **Root-cause hypothesis:**
  1. `tools/audio/synth_audio.py` uses peak-only `_normalize()`, raw 1–3 harmonic sine patches, no DC blocker, non-zero initial phases in `synth_ambient()`/`synth_pulse_hum()`, and no decoded-OGG seam check.
  2. `autoload/audio_director.gd` starts/stops `_pulse_hum_player` at full `0.0 dB` with no fade envelope.
  3. `play_scene_builder.gd:_make_button()` and `play_scene_refresh.gd` unconditionally bind `_on_ui_button_pressed` to every button, including ones whose handlers emit dedicated cues or `invalid`.
- **Regression test:**
  1. Automated DSP verifier (`python tools/audio/synth_audio.py --verify`) asserts DC offset, loudness ordering, mobile-band energy, zero-phase start, and decoded OGG wrap step ratio — fails on pre-fix assets, passes on regenerated assets.
  2. `tests/test_sg_play_scene.gd` updated cue sequence assertions (`["rotate"]`, `["valve_toggle"]`, no `ui_click` paired with `invalid`, soft lift cue on remove) — fails before runtime fix, passes after.
  3. `tests/test_audio_director.gd` verifies fade-in/out tween behavior and optional `play_cue()` `volume_db`/`pitch_scale` parameters without breaking existing API contracts.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Add `_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, and `_master_cue` (Active RMS + soft-knee peak limiter `<= -1.5 dBFS`) primitives in `tools/audio/synth_audio.py`. | must |
| FR-2 | Regenerate all 8 SFX WAV cues (`place`, `rotate`, `invalid`, `valve_toggle`, `pulse_hum`, `bloom`, `card_complete`, `ui_click`) per `docs/ART_SOUND_EVALUATION.md` §8.2 targets, maintaining 48 kHz 16-bit mono PCM, `<= 2.0 s`, 0 clipped samples, peak `<= -1.0 dBFS`, and byte-identical SHA-256 on repeat runs. | must |
| FR-3 | Regenerate `assets/audio/ambient/garden_ambience.ogg` as a `24.0 s` seamless-loop mono 48 kHz OGG Vorbis (`-q:a 5`, `-fflags +bitexact`) with zero-phase integer-grid partials and cyclic crossfaded breeze (away from the `0/24 s` seam) so decoded wrap step is `<= 2.0×` RMS step with no `> 4 kHz` spike. | must |
| FR-4 | Provide an automated DSP verification command (`python tools/audio/synth_audio.py --verify`) checking WAV headers, DC offset `< 1e-4`, Active-RMS loudness hierarchy, `>= 50%` energy in `300–3500 Hz` for `place`/`invalid`/`valve_toggle`/`rotate`, `pulse_hum` zero-phase start (`|x[0]| <= 0.002`) and seam, and decoded `garden_ambience.ogg` seam discontinuity. | must |
| FR-5 | Add a 30 ms fade-in/out tween on `AudioDirector.start_pulse_hum()` and `stop_pulse_hum(immediate: bool = false)`, killing conflicting tweens on rapid toggle, cleaning up cleanly on `_exit_tree()` (immediate stop, no dangling tween), and keeping `is_pulse_hum_active()` accurate. | must |
| FR-6 | Extend `AudioDirector.play_cue(cue, volume_db = 0.0, pitch_scale = 1.0)` with backwards-compatible defaults and pass optional gain/pitch overrides to the chosen voice player (clamped safely; NaN/INF ignored). | should |
| FR-7 | Suppress simultaneous `ui_click` on `RotateButton`, `RemoveButton`, `ContextButton` (Valve/Filter), and on failed action presses (`GrowButton`, `UndoButton`, `ResetButton`, `PrevButton`/`NextButton`, `PrevSeedButton`/`NextSeedButton`, `ErrorContinueButton`, `TraySlot_*`) that emit `invalid`. | must |
| FR-8 | Emit a subtle wood-lift cue (`ui_click` with `volume_db = -3.0, pitch_scale = 0.82`) when `remove_selected_tile()` succeeds, keeping the 8-cue catalog unchanged. | should |
| FR-9 | Update `CREDITS.md`, `tools/audio/README.md`, `CHANGELOG.md` (under `[0.1.0]`), and `conductor/tech-stack.md` to reflect updated durations, mastering targets, verification command, and runtime behavior. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Zero runtime dependencies beyond Godot 4.8; Python/numpy/scipy/ffmpeg remain dev-only under `tools/*` and excluded from Windows/Android exports. |
| NFR-2 | Determinism: all RNG sources use fixed seeds; re-running `python tools/audio/synth_audio.py` twice produces byte-identical SHA-256 hashes for all 8 WAVs. |
| NFR-3 | Backwards compatibility: existing 8-cue catalog (`CUE_NAMES.size() == 8`), bus names (`Master`, `SFX`, `Ambient`), `AMBIENT_GAIN_DB`, and existing single-arg `play_cue(cue)` callers remain intact. |
| NFR-4 | Quality gates: `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, headless import/smoke, and Windows + Android exports all exit `0`. |
| NFR-5 | Licensing & honesty: original CC BY 4.0 attribution maintained in `CREDITS.md`; subjective human listening (desktop, headphones, Android phone speaker) is explicitly recorded as a pending human-only check per `conductor/workflow.md`. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | `tools/audio/synth_audio.py` implements `_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, and `_master_cue`, and passes `python tools/audio/synth_audio.py --verify` with exit `0`. | FR-1, FR-4 |
| AC-2 | All 8 WAV cues exist at 48 kHz 16-bit mono PCM, `<= 2.0 s`, 0 clipped samples, peak `<= -1.0 dBFS`, DC offset `< 1e-4`, and match §8.2 loudness ordering (`card_complete` > `bloom` > `place`/`valve_toggle`/`rotate` > `invalid`/`ui_click` > `pulse_hum`). | FR-2, FR-4 |
| AC-3 | `place`, `invalid`, `valve_toggle`, and `rotate` each contain `>= 50%` of spectral energy in `300–3500 Hz`. | FR-2, FR-4 |
| AC-4 | `pulse_hum.wav` is `2.000 s` long, starts near zero (`|x[0]| <= 0.002`), passes the seam step test in `test_audio_kit.gd`, and `garden_ambience.ogg` is `24.0 s` mono 48 kHz Vorbis with decoded seam step `<= 2.0×` RMS step and no `> 4 kHz` seam burst spike. | FR-2, FR-3, FR-4 |
| AC-5 | Running `python tools/audio/synth_audio.py` twice in sequence produces identical SHA-256 hashes for all 8 WAV files. | FR-2, NFR-2 |
| AC-6 | `AudioDirector.start_pulse_hum()` fades in over ~30 ms and `stop_pulse_hum()` fades out over ~30 ms before halting playback; rapid start/stop/start cancels prior tweens cleanly, `_exit_tree()` stops immediately, and `is_pulse_hum_active()` matches logical active state. | FR-5 |
| AC-7 | `AudioDirector.play_cue(cue, volume_db, pitch_scale)` works with 1 or 3 arguments, keeps `CUE_NAMES.size() == 8`, and resets voice `volume_db`/`pitch_scale` cleanly when reusing voices from the pool. | FR-6, NFR-3 |
| AC-8 | Pressing `RotateButton` emits `["rotate"]`, pressing `ContextButton` on Valve/Filter emits `["valve_toggle"]`, invalid clicks on action buttons emit `["invalid"]` without `ui_click`, and navigation/tab/hint/tray-select valid presses emit `["ui_click"]`. | FR-7 |
| AC-9 | Removing a placed tile via `RemoveButton` succeeds with a softer lower-pitched `ui_click` (and emits `["invalid"]` without `ui_click` when nothing removable is selected). | FR-8 |
| AC-10 | `CREDITS.md`, `tools/audio/README.md`, `CHANGELOG.md` (under `[0.1.0]`), and `conductor/tech-stack.md` match the regenerated assets/behavior, evidence notes keep human listening marked pending, and all configured checks/builds pass. | FR-9, NFR-1, NFR-4, NFR-5 |

## Edge Cases

- **Rapid `pulse_hum` toggling (`start → stop → start` inside < 30 ms):** Existing tween must be killed before creating the new tween so a dying fade-out tween cannot stop a freshly restarted `pulse_hum`.
- **Voice-pool pitch/gain bleed:** Reused `AudioStreamPlayer` voices in `_voices` must explicitly set `voice.volume_db` and `voice.pitch_scale` (defaulting to `0.0` and `1.0`) on every `play_cue()` call so a pitched remove cue never alters the next `bloom` or `place`.
- **Immediate stop in teardown / tests:** `stop_pulse_hum(immediate: bool = false)` uses a 30 ms fade by default and immediate stop when `immediate = true` or inside `_exit_tree()`, while `is_pulse_hum_active()` becomes `false` immediately when stop begins.
- **Godot `pulse_hum.wav.import` reimport:** `edit/loop_end=-1` covers the full `2.000 s` buffer automatically on reimport; verify `compress/mode=2` (QOA) preserves clean looping after `godot --headless --path . --import`.
- **Release guard on `CHANGELOG.md`:** `tests/test_release_workflow.gd` forbids `## [Unreleased]` until a version bump; record RM-11 changes under `## [0.1.0]`.
- **Missing `ffmpeg` or `numpy`/`scipy`:** `synth_audio.py` raises clear errors if `ffmpeg` is absent; `--verify` uses the same toolchain and only runs during dev/verification (never at runtime).

## Dependencies

- **Tracks:** none (`RM-11` has no dependencies).
- **External:** Python 3.13 + `numpy`/`scipy` + `ffmpeg` (already installed locally for dev-only audio synthesis).

## Open Questions & Assumptions

- **Assumption:** Using `AudioDirector.play_cue("ui_click", -3.0, 0.82)` for tile removal satisfies the subtle wood-lift cue cleanly without adding a 9th WAV file or altering `test_audio_director.gd`'s 8-cue catalog contract.
- **Assumption:** Human audio listening on desktop speakers, closed-back headphones, and Android phone speakers remains **pending** after RM-11 merges (covered by `RM-14` / `docs/RELEASE.md`) and will never be claimed as agent-verified.
- **Assumption:** `stop_pulse_hum(immediate: bool = false)` uses a 30 ms fade by default at runtime and immediate stop on `_exit_tree()` (or when explicitly passed `true`), with `is_pulse_hum_active()` turning `false` immediately when stop begins.

## References

- `docs/ART_SOUND_EVALUATION.md` (§§7, 8, 9.3)
- `tools/audio/synth_audio.py`
- `tools/audio/README.md`
- `autoload/audio_director.gd`
- `games/signal_garden/ui/play_scene.gd`
- `games/signal_garden/ui/play_scene_audio.gd`
- `games/signal_garden/ui/play_scene_builder.gd`
- `games/signal_garden/ui/play_scene_handlers.gd`
- `games/signal_garden/ui/play_scene_refresh.gd`
- `tests/test_audio_kit.gd`
- `tests/test_audio_director.gd`
- `tests/test_sg_play_scene.gd`
- `CREDITS.md`
