# Upgrade the Synthesized Audio Kit and Runtime Cue Behavior — Implementation Plan

> **Branch:** `fix/20261226-audio-kit-runtime-upgrade`
> **Base:** `main` @ `4a7f2c917323c9665c76b0d702c4b9baede9bd08`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: DSP Primitives, Regenerated Audio Kit & Automated DSP Verifier

- **Goal:** Upgrade `tools/audio/synth_audio.py` with organic DSP primitives and `--verify` checks, regenerate all 9 audio assets deterministically (all 8 WAV cues + 24 s Vorbis-safe `garden_ambience.ogg`), verify byte-identical WAV reproducibility, and confirm Godot reimport and audio kit tests pass.
- **Depends on:** none
- **Covers:** FR-1, FR-2, FR-3, FR-4, NFR-1, NFR-2, AC-1, AC-2, AC-3, AC-4, AC-5
- **Touches:** `tools/audio/synth_audio.py`, `assets/audio/sfx/*.wav`, `assets/audio/sfx/*.wav.import`, `assets/audio/ambient/garden_ambience.ogg`, `assets/audio/ambient/garden_ambience.ogg.import`, `tests/test_audio_kit.gd`
- **Verification:** `python tools/audio/synth_audio.py --verify && gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P1.T1: Add shared DSP primitives and `--verify` harness to `tools/audio/synth_audio.py`** — covers: FR-1, FR-4
  - [x] **P1.T1.1: Implement `_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, and `_master_cue` (Active RMS targeting + soft-knee peak ceiling `<= -1.5 dBFS`)**
  - [x] **P1.T1.2: Implement `--verify` checking WAV headers, DC offset `< 1e-4`, loudness ordering, `>= 50%` energy in `300–3500 Hz` (`place`, `invalid`, `valve_toggle`, `rotate`), `pulse_hum` zero-phase start (`|x[0]| <= 0.002`) & seam, and decoded `garden_ambience.ogg` seam step `<= 2.0×` RMS step with no `> 4 kHz` spike**
- [x] **P1.T2: Upgrade synthesis recipes for all 8 WAV cues and 24 s `garden_ambience.ogg`** — covers: FR-2, FR-3, NFR-2
  - [x] **P1.T2.1: Rewrite `synth_place`, `synth_rotate`, `synth_invalid`, `synth_valve_toggle`, `synth_pulse_hum` (2.0 s zero-phase open fifth + brook pulse), `synth_bloom`, `synth_card_complete`, and `synth_ui_click` per `docs/ART_SOUND_EVALUATION.md` §8.2**
  - [x] **P1.T2.2: Rewrite `synth_ambient` (24.0 s zero-phase Cmaj9 + crossfaded breeze away from seam + sparse glints) and encode with `-q:a 5 -fflags +bitexact`**
  - [x] **P1.T2.3: Run `python tools/audio/synth_audio.py` twice and record byte-identical SHA-256 hashes across all 8 WAVs plus `--verify` metrics table**
- [x] **P1.T3: Update `tests/test_audio_kit.gd` and reimport audio assets** — covers: FR-2, FR-3, NFR-1
  - [x] **P1.T3.1: Add assertions for `pulse_hum.wav` ~2.0 s duration + zero-phase start (`|x[0]| <= 0.002`) and `garden_ambience.ogg` ~24.0 s duration (while keeping existing 12–30 s contract intact)**
  - [x] **P1.T3.2: Run `godot --headless --path . --import` and confirm `pulse_hum.wav.import` / `garden_ambience.ogg.import` remain clean forward/loop imports**

**Result:** verified
**Checkpoint:** e56e9d2
**Evidence:** conductor/tracks/20261226-audio-kit-runtime-upgrade/verification/phase-1.md

## Phase 2: AudioDirector Fade & Overrides, UI Double-Fire Fix & Tile-Remove Cue

- **Goal:** Add 30 ms fade-in/out and optional gain/pitch overrides in `AudioDirector`, suppress simultaneous `ui_click` over dedicated gameplay cues and `invalid` responses, add the subtle wood-lift cue on successful tile removal, and update regression tests.
- **Depends on:** Phase 1
- **Covers:** FR-5, FR-6, FR-7, FR-8, NFR-3, AC-6, AC-7, AC-8, AC-9
- **Touches:** `autoload/audio_director.gd`, `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/play_scene_audio.gd`, `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_handlers.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `tests/test_audio_director.gd`, `tests/test_sg_play_scene.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P2.T1: Enhance `AudioDirector` with 30 ms `pulse_hum` fade and optional `play_cue` gain/pitch overrides** — covers: FR-5, FR-6, NFR-3
  - [x] **P2.T1.1: Implement 30 ms fade-in/out tween on `start_pulse_hum()` / `stop_pulse_hum(immediate: bool = false)`, killing conflicting tweens on rapid toggle, immediate stop on `_exit_tree()`, and accurate `is_pulse_hum_active()`**
  - [x] **P2.T1.2: Extend `play_cue(cue, volume_db = 0.0, pitch_scale = 1.0)` with safe clamping/finite checks and reset `voice.volume_db` / `voice.pitch_scale` on every voice reuse**
  - [x] **P2.T1.3: Add unit tests in `tests/test_audio_director.gd` covering fade lifecycle, rapid toggle, `_exit_tree()` immediate stop, optional gain/pitch overrides, and voice-pool reset**
- [x] **P2.T2: Suppress double-fired `ui_click` and add wood-lift cue on tile removal** — covers: FR-7, FR-8
  - [x] **P2.T2.1: Forward optional `volume_db`/`pitch_scale` through `play_scene.gd` and `play_scene_audio.gd` (passing 1 arg when defaults are used for spy compatibility)**
  - [x] **P2.T2.2: Add `connect_ui_click: bool = true` to `_make_button()` in `play_scene_builder.gd` and omit auto `ui_click` on `RotateButton`, `RemoveButton`, `ContextButton`, and action buttons (`GrowButton`, `UndoButton`, `ResetButton`, `PrevButton`, `NextButton`, `PrevSeedButton`, `NextSeedButton`, `ErrorContinueButton`) plus `TraySlot_*` in `play_scene_refresh.gd`**
  - [x] **P2.T2.3: Update `play_scene_handlers.gd` so valid action/nav/tray presses emit `ui_click` (never paired with `invalid`), `Rotate`/`Context` emit only their dedicated cue, and successful `remove_selected_tile()` emits `play_audio_cue("ui_click", -3.0, 0.82)`**
  - [x] **P2.T2.4: Update `AudioSpy` and cue-sequence assertions in `tests/test_sg_play_scene.gd` (covering `["rotate"]`, `["valve_toggle"]`, no `ui_click` + `invalid` overlap, and soft lift cue on remove)**

**Result:** verified
**Checkpoint:** 218b43c
**Evidence:** conductor/tracks/20261226-audio-kit-runtime-upgrade/verification/phase-2.md

## Phase 3: Documentation, Attribution & Export Parity Check

- **Goal:** Sync audio documentation and release/credits metadata with the upgraded assets and runtime behavior, verify smoke boot and Windows/Android export packaging, and keep human listening explicitly recorded as pending.
- **Depends on:** Phase 2
- **Covers:** FR-9, NFR-1, NFR-4, NFR-5, AC-10
- **Touches:** `CREDITS.md`, `tools/audio/README.md`, `CHANGELOG.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified

- [x] **P3.T1: Update `CREDITS.md`, `tools/audio/README.md`, and `CHANGELOG.md`** — covers: FR-9, NFR-5
  - [x] **P3.T1.1: Update `CREDITS.md` audio table (updated durations, Active RMS mastering targets, `24.0 s` ambient `-q:a 5`, CC BY 4.0 unchanged)**
  - [x] **P3.T1.2: Update `tools/audio/README.md` to document `--verify` DSP checks and updated `pulse_hum` (2.0 s) / `garden_ambience` (24.0 s) specs**
  - [x] **P3.T1.3: Add concise RM-11 entry under `## [0.1.0]` in `CHANGELOG.md` (do not add `## [Unreleased]`, per `tests/test_release_workflow.gd`) noting pending human listening check**
- [x] **P3.T2: Verify headless smoke boot and platform export packaging** — covers: NFR-1, NFR-4
  - [x] **P3.T2.1: Run headless smoke boot (`--quit-after 2`), confirm `tools/*` remains excluded in `export_presets.cfg`, and record results in phase evidence**

**Result:** verified
**Checkpoint:** f5528d7
**Evidence:** conductor/tracks/20261226-audio-kit-runtime-upgrade/verification/phase-3.md
