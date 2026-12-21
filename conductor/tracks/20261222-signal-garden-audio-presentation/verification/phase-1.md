# Phase 1 Verification — Original audio kit and provenance

- **Track:** `20261222-signal-garden-audio-presentation` — Apply the final garden presentation and synthesized audio kit
- **Phase:** 1 — Original audio kit and provenance
- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-audio-presentation`
- **Base commit:** `fc5021ae3c2e3d9a4e8b75bc747baf055729a415`
- **Task commits:** `875b276` (P1.T1), `7b0525f` (P1.T2), `c44330a` (P1.T3), `414150f` (initial evidence); rework commit follows
- **Head commit at rework:** `c44330a04a3e6b2c1912d305c4cbcf8708b32c0d` plus the rework commit `fix(audio): defer tech-stack update to primary doc sync`
- **Result:** verified (with `conductor/tech-stack.md` update deferred to the primary's doc-sync step per the Conductor state-ownership guard)

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| static / format+lint | `gd-tools check --skip-test` | 0 | No lint issues; format passed |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 390/390 tests passed; 95.8% line coverage, 88.9% branch coverage (gates: 80 / 70) |
| typecheck / parse | `godot --headless --path . --import` | 0 | Clean headless import, including the 8 WAVs and looping OGG |
| full phase verification | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Exact configured command passed end to end |
| full phase verification (rework) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Re-run after restoring `conductor/tech-stack.md` and updating this report; passed end to end |
| targeted tests | `gd-tools test tests/test_audio_kit.gd tests/test_export_presets.gd` | 0 | 14/14 targeted tests passed |
| reproducibility | `python tools/audio/synth_audio.py` (run 1 and run 2) | 0 | All nine output hashes identical across runs (`ALL_BYTE_IDENTICAL`) |

## Audio measurements

All files were measured from the generated outputs (`python tools/audio/synth_audio.py`):

| Asset | Format | Rate | Channels | Duration | Peak | Clipped samples |
| --- | --- | --- | --- | --- | --- | --- |
| `assets/audio/sfx/place.wav` | 16-bit PCM WAV | 48000 Hz | 1 (mono) | 0.160 s | -3.00 dBFS | 0 |
| `assets/audio/sfx/rotate.wav` | 16-bit PCM WAV | 48000 Hz | 1 (mono) | 0.180 s | -4.00 dBFS | 0 |
| `assets/audio/sfx/invalid.wav` | 16-bit PCM WAV | 48000 Hz | 1 (mono) | 0.300 s | -4.00 dBFS | 0 |
| `assets/audio/sfx/valve_toggle.wav` | 16-bit PCM WAV | 48000 Hz | 1 (mono) | 0.200 s | -4.00 dBFS | 0 |
| `assets/audio/sfx/pulse_hum.wav` | 16-bit PCM WAV (seamless loop) | 48000 Hz | 1 (mono) | 1.000 s | -8.00 dBFS | 0 |
| `assets/audio/sfx/bloom.wav` | 16-bit PCM WAV | 48000 Hz | 1 (mono) | 0.600 s | -3.00 dBFS | 0 |
| `assets/audio/sfx/card_complete.wav` | 16-bit PCM WAV | 48000 Hz | 1 (mono) | 1.600 s | -2.00 dBFS | 0 |
| `assets/audio/sfx/ui_click.wav` | 16-bit PCM WAV | 48000 Hz | 1 (mono) | 0.075 s | -6.00 dBFS | 0 |
| `assets/audio/ambient/garden_ambience.ogg` | OGG Vorbis (seamless loop) | 48000 Hz | 1 (mono) | 16.000 s | master -10.00 dBFS | 0 (master) |

`ffprobe` confirmed `pcm_s16le` / 16-bit / mono / 48000 Hz for the WAVs and
`vorbis` / mono / 48000 Hz / 16.000 s for the ambient OGG (120,373 bytes).
The OGG import resource (`assets/audio/ambient/garden_ambience.ogg.import`) has
`loop=true`; `assets/audio/sfx/pulse_hum.wav.import` sets `edit/loop_mode=2`
(forward loop). `tests/test_audio_kit.gd` verifies the OGG loads as
`AudioStreamOggVorbis` with `loop == true` and length in 12–30 s, and checks
the `pulse_hum` seam step does not exceed a normal sample step.

## Reproducibility

- Script: `tools/audio/synth_audio.py` (usage: `python tools/audio/synth_audio.py`; note in `tools/audio/README.md`).
- Deterministic synthesis: fixed seeds (`101`, `202`, `303`, `404`, `505`) and fixed frequencies/parameters; no network access; stdlib `wave` writes WAVs with no timestamp metadata.
- Run 1 and run 2 SHA-256 hashes matched for all eight WAVs and the OGG (`ALL_BYTE_IDENTICAL`), hashes saved at `.conductor/evidence/phase1-hashes-run1.txt` and `.conductor/evidence/phase1-hashes-run2.txt`.
- OGG byte-level nuance: Vorbis is lossy and encoder-dependent. The script passes `-map_metadata -1 -fflags +bitexact` to `ffmpeg -c:a libvorbis -q:a 4`, which is byte-reproducible on this ffmpeg 8.1.1 build; byte identity across different ffmpeg/libvorbis builds is not guaranteed, though decoded audio matches the synthesized loop. This is documented in the script docstring and `tools/audio/README.md`.

## Acceptance criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | All eight SFX files exist, load as 16-bit mono WAV at a supported sample rate, are within duration limits with no clipped samples, and the synthesis script regenerates them offline. | `tests/test_audio_kit.gd` (existence, RIFF/fmt/data header parse, 16-bit/mono/48 kHz, duration <= 2.0 s, peak <= -1 dBFS, zero clipped samples, pulse_hum seam); measurement table above; two-run identical hashes in `.conductor/evidence/phase1-hashes-run1.txt` and `-run2.txt`; `python tools/audio/synth_audio.py` exit 0 | pass |
| AC-2 | Ambient OGG exists, loads as looping `AudioStreamOggVorbis`, is within 12-30 s, and regenerates from the script. | `tests/test_audio_kit.gd` (`test_ambient_ogg_loads_as_looping_vorbis_within_duration_range`; OggS magic, `AudioStreamOggVorbis`, `loop == true`, length 16.0 s); `assets/audio/ambient/garden_ambience.ogg.import` `loop=true`; ffprobe duration 16.000 s; script run reproduces OGG byte-identically on this host | pass |
| AC-3 | `CREDITS.md` records all nine audio assets/source/license and tech-stack reflects the Python + ffmpeg audio pipeline. | `CREDITS.md` Audio table (9 assets, source `tools/audio/synth_audio.py`, Pocket Workshop, CC BY 4.0, modifications) and Tools entries (numpy/scipy, ffmpeg) — complete in this phase (`c44330a`). The `conductor/tech-stack.md` update is deferred to the primary's doc-sync step per the Conductor state-ownership guard; `conductor/tech-stack.md` was restored to exact phase-base content `fc5021a` with no diff from this phase. | partial — CREDITS complete; tech-stack deferred to primary doc sync |

## Evidence paths

- `conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-1.md` (this report)
- `.conductor/evidence/phase1-hashes-run1.txt`
- `.conductor/evidence/phase1-hashes-run2.txt`
- Repository artifacts: `tools/audio/synth_audio.py`, `tools/audio/README.md`, `assets/audio/sfx/*.wav` (+ committed `.import` files), `assets/audio/ambient/garden_ambience.ogg` (+ `.import`), `tests/test_audio_kit.gd`, `tests/test_export_presets.gd`, `export_presets.cfg`, `CREDITS.md`, `conductor/tech-stack.md`

## Deviations

- `tests/test_audio_kit.gd.uid` — Godot 4.8 auto-generated script UID sibling, committed to match every existing test script's checked-in `.uid`; only touches the new test's companion metadata.
- `conductor/tech-stack.md` — the planned Phase 1 audio-pipeline/tech-stack update is **not** applied by this phase. The earlier edit was reverted to exact phase-base content `fc5021ae3c2e3d9a4e8b75bc747baf055729a415` per the Conductor state-ownership guard (phase subagents may only write `conductor/tracks/<track>/verification/phase-1.md` under `conductor/**`); the update is deferred to the primary's doc-sync step.

## Notes

- `export_presets.cfg` now excludes `tools/*` in both Windows Desktop and Android presets while keeping `art/recipes/*`, `tests/*`, `addons/gd-tools-*`, `conductor/*`; `tests/test_export_presets.gd` asserts `tools/*` exclusion and that all nine `assets/audio/*` runtime assets are not excluded.
- New validation tests use pure byte/header parsing for WAVs and the imported `AudioStreamOggVorbis` stream for the OGG; no audio hardware is required and tests run headless.
- Programmatic direction checks embedded in synthesis: `invalid` is two low-passed low rounded bumps at -4 dBFS (no buzzer); `pulse_hum` is a 1.000 s whole-cycle periodic hum at -8 dBFS; `card_complete` is a warm G4–C5–E5–G5 bell phrase at -2 dBFS; ambient master sits at -10 dBFS below SFX ceilings. Human listening sign-off remains the documented workflow manual exception (to be recorded before MVP sign-off).
- Conductor state-ownership: this phase intentionally makes no diff to any file under `conductor/**` other than this evidence report; `conductor/tech-stack.md` is restored to phase base and its audio-pipeline update (Python 3.13 + numpy/scipy + ffmpeg, nine assets present, runtime playback in Phase 2) is handed to the primary for doc sync.
- No edits were made to other Conductor state files or product docs; non-Conductor changes stay within Phase 1's Touches plus the allowed evidence/hash artifacts.

## Primary verification

- **Primary agent independent verification — 2026-12-22**
- Guard: `ok: true`; working tree clean; no state or secret violations; `tests/test_audio_kit.gd.uid` accepted as the reported companion UID.
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit code: 0
- Result: format/lint passed; 390/390 tests passed; 95.8% line coverage / 88.9% branch coverage; headless import clean.
- Acceptance: AC-1 and AC-2 verified. AC-3's `CREDITS.md` portion (`c44330a`) is verified; the `conductor/tech-stack.md` portion is deferred to the primary doc sync before review (state-ownership guard) and tracked with FR-19 in Phase 4.
