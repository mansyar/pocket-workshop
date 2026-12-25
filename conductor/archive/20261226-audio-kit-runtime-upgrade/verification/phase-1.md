# Phase 1 Verification — DSP Primitives, Regenerated Audio Kit & Automated DSP Verifier

- **Track:** `20261226-audio-kit-runtime-upgrade` — Upgrade the synthesized audio kit and runtime cue behavior for balanced, mobile-audible, seamless sound
- **Phase:** 1 — DSP Primitives, Regenerated Audio Kit & Automated DSP Verifier
- **Date:** 2026-12-26
- **Branch:** `fix/20261226-audio-kit-runtime-upgrade`
- **Base commit:** `99dcd1a1ca633949577e76845226a290883ade38`
- **Head commit:** `582b6eaf925cf598b240fab9360b02f0679f0fd1`
- **Result:** `verified`

## Commands Run

| Layer | Command | Exit | Summary |
| --- | --- | ---: | --- |
| baseline DSP | `python tools/audio/synth_audio.py --verify` (pre-P1.T2) | 1 | Confirmed verifier catches all pre-fix defects (`valve_toggle` DC `+4.41e-03`, `invalid` loudest, `pulse_hum` `|x[0]|=0.06693` & 1.0 s, `place` 0.1% / `invalid` 0.0% / `valve_toggle` 4.6% mobile band, `garden_ambience.ogg` `7.82×` RMS step & `+4.79 dB` >4 kHz spike) |
| DSP verify | `python tools/audio/synth_audio.py --verify` | 0 | All WAV headers, DC offset `< 1e-4`, loudness hierarchy, mobile-band energy `>= 50%`, `pulse_hum` 2.0 s zero-phase start & seam, and decoded `garden_ambience.ogg` seam checks passed |
| static / format + lint | `gd-tools check --skip-test` | 0 | Format passed; lint passed (`No lint issues found`) |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | `462/462` tests passed (12.87 s); `92.4%` line coverage (>= 80%), `83.0%` branch coverage (>= 70%) |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | 0 | Clean reimport of all 9 audio assets; `pulse_hum.wav.import` (`edit/loop_mode=2`, `edit/loop_end=-1`, `compress/mode=2`) and `garden_ambience.ogg.import` (`loop=true`, `loop_offset=0`) unchanged |
| determinism | `python tools/audio/synth_audio.py` ×2 + SHA-256 compare | 0 | Byte-identical SHA-256 across all 8 WAV files (and `garden_ambience.ogg`) on consecutive runs |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | `tools/audio/synth_audio.py` implements `_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, and `_master_cue`, and passes `python tools/audio/synth_audio.py --verify` with exit `0`. | Commit `0a7c386`; `python tools/audio/synth_audio.py --verify` exited `0` (`PASS: all DSP verification checks succeeded.`) | pass |
| AC-2 | All 8 WAV cues exist at 48 kHz 16-bit mono PCM, `<= 2.0 s`, 0 clipped samples, peak `<= -1.0 dBFS`, DC offset `< 1e-4`, and match §8.2 loudness ordering. | Full `--verify` table below: all peaks `-16.76` to `-3.21 dBFS`, all DC offsets `<= 9.04e-06`, active RMS strictly ordered `card_complete (-14.50) > bloom (-16.50) > place (-18.00) > valve_toggle (-18.50) > rotate (-19.00) > invalid (-22.00) > ui_click (-23.51) > pulse_hum (-26.50)` | pass |
| AC-3 | `place`, `invalid`, `valve_toggle`, and `rotate` each contain `>= 50%` of spectral energy in `300–3500 Hz`. | `--verify` output: `place` `81.7%`, `rotate` `98.4%`, `invalid` `94.7%`, `valve_toggle` `98.7%` | pass |
| AC-4 | `pulse_hum.wav` is `2.000 s` long, starts near zero (`|x[0]| <= 0.002`), passes the seam step test in `test_audio_kit.gd`, and `garden_ambience.ogg` is `24.0 s` mono 48 kHz Vorbis with decoded seam step `<= 2.0×` RMS step and no `> 4 kHz` burst spike. | `pulse_hum.wav`: `2.000 s`, `|x[0]|=0.00000`, `vs_max=0.60x`; `garden_ambience.ogg`: `24.000 s`, `|x[0]-x[-1]|=0.00343`, `ratio=1.01x RMS step`, `>4kHz spike=-13.14 dB`; `tests/test_audio_kit.gd` passed in full suite | pass |
| AC-5 | Running `python tools/audio/synth_audio.py` twice in sequence produces identical SHA-256 hashes for all 8 WAV files. | SHA-256 table below: 8/8 WAVs (plus `garden_ambience.ogg`) identical across Run 1 and Run 2 | pass |

## SHA-256 Reproducibility (Two Consecutive Runs)

| File | Run 1 SHA-256 | Run 2 SHA-256 | Match |
| --- | --- | --- | --- |
| `assets/audio/sfx/bloom.wav` | `70911F13B344564DE7BFB4CB18175EF8B3FFDC60E10B292D887E9091EA20A96B` | `70911F13B344564DE7BFB4CB18175EF8B3FFDC60E10B292D887E9091EA20A96B` | YES |
| `assets/audio/sfx/card_complete.wav` | `DC563C663BD9D666FDBB769235329331BE7F20D270D039FF5063FFAAB40B3A9C` | `DC563C663BD9D666FDBB769235329331BE7F20D270D039FF5063FFAAB40B3A9C` | YES |
| `assets/audio/sfx/invalid.wav` | `F7F090A8025EF8EE90F0E2E5114DD96CE9F042FF9C113EB42D03D33ED360735A` | `F7F090A8025EF8EE90F0E2E5114DD96CE9F042FF9C113EB42D03D33ED360735A` | YES |
| `assets/audio/sfx/place.wav` | `306B751540ED0E68000CF33D64DCDE1EB0486EB7F431B6D767AEA04B86436395` | `306B751540ED0E68000CF33D64DCDE1EB0486EB7F431B6D767AEA04B86436395` | YES |
| `assets/audio/sfx/pulse_hum.wav` | `F9A124A50581F059203DD37FC54B44B05CD535C5C1E43A5AE604BD27E03C2A23` | `F9A124A50581F059203DD37FC54B44B05CD535C5C1E43A5AE604BD27E03C2A23` | YES |
| `assets/audio/sfx/rotate.wav` | `69698BFB8C3A5443A1DD76C5EE2B4517B72F52D36745C884A5515B4E7C33BE9E` | `69698BFB8C3A5443A1DD76C5EE2B4517B72F52D36745C884A5515B4E7C33BE9E` | YES |
| `assets/audio/sfx/ui_click.wav` | `3CFEE35AAE40CE213C3AF681974EEEB57C2410CA5AA452F0E61F84DDBB236EB5` | `3CFEE35AAE40CE213C3AF681974EEEB57C2410CA5AA452F0E61F84DDBB236EB5` | YES |
| `assets/audio/sfx/valve_toggle.wav` | `7F59665AE5C3B1841BF4442F0C2FAABA6210930F2498E6A1CF29FE2AFA08A0B5` | `7F59665AE5C3B1841BF4442F0C2FAABA6210930F2498E6A1CF29FE2AFA08A0B5` | YES |
| `assets/audio/ambient/garden_ambience.ogg` | `200288FB0ED92E7F4B76BE61A1B6BBEA3D2DDA855A559C6D3D2BCF2A7185F7F2` | `200288FB0ED92E7F4B76BE61A1B6BBEA3D2DDA855A559C6D3D2BCF2A7185F7F2` | YES |

## Full `--verify` DSP Metrics Table

| Asset | Dur (s) | Peak (dBFS) | RMS (dBFS) | Active RMS (dBFS) | K-LUFS (approx) | DC Offset | Centroid (Hz) | 300–3500 Hz |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `place.wav` | 0.150 | -5.65 | -20.98 | -18.00 | -21.32 | `+9.32e-08` | 566.2 | 81.7% |
| `rotate.wav` | 0.160 | -5.29 | -20.24 | -19.00 | -19.31 | `-4.21e-07` | 1268.6 | 98.4% |
| `invalid.wav` | 0.240 | -10.20 | -22.59 | -22.00 | -23.33 | `-1.83e-07` | 329.8 | 94.7% |
| `valve_toggle.wav` | 0.180 | -7.36 | -19.69 | -18.50 | -19.74 | `+1.02e-07` | 522.8 | 98.7% |
| `pulse_hum.wav` | 2.000 | -16.76 | -26.50 | -26.50 | -27.30 | `+4.23e-08` | 324.1 | 34.9% |
| `bloom.wav` | 0.720 | -5.94 | -16.71 | -16.50 | -16.92 | `+2.30e-08` | 852.2 | 100.0% |
| `card_complete.wav` | 1.850 | -3.21 | -14.67 | -14.50 | -15.01 | `-2.21e-07` | 748.5 | 95.1% |
| `ui_click.wav` | 0.055 | -8.17 | -25.85 | -23.51 | -23.56 | `+9.04e-06` | 2230.3 | 79.4% |
| `garden_ambience.ogg` | 24.000 | -10.49 | -23.48 | -23.48 | -24.30 | `-2.14e-09` | 344.2 | 69.1% |

- **`pulse_hum.wav` loop seam:** `|x[0]| = 0.00000` (`<= 0.002`), `|x[0]-x[-1]| = 0.00589`, `ratio = 2.54x RMS step`, `vs_max = 0.60x` (`<= 1.0x`).
- **`garden_ambience.ogg` decoded Vorbis seam:** `|x[0]-x[-1]| = 0.00343`, `rms_step = 0.00340`, `ratio = 1.01x RMS step` (`<= 2.0x`), `>4 kHz spike = -13.14 dB` (`<= +3.0 dB`).
- **Asset sizes:** `garden_ambience.ogg` is `209128` bytes (mono 48 kHz libvorbis `-q:a 5 -fflags +bitexact`).

## Task Commits

- `0a7c386` — **P1.T1:** `feat(audio): add shared DSP primitives and --verify harness to synth_audio.py`
- `bc14385` — **P1.T2:** `feat(audio): upgrade synthesis recipes and regenerate 9 audio assets`
- `582b6ea` — **P1.T3:** `test(audio): assert pulse_hum 2s zero-phase start and ambient 24s loop duration`

## Evidence Paths

- `tools/audio/synth_audio.py`
- `assets/audio/sfx/*.wav` (8 files)
- `assets/audio/ambient/garden_ambience.ogg`
- `tests/test_audio_kit.gd`
- `D:\Projects\pocket-workshop\.gd-tools\artifacts\927f727192e741048f449a9660971a15\artifacts.json`

## Deviations

None. All edits stayed strictly within Phase 1 `Touches`. Godot `.import` files did not require modification after headless reimport because `pulse_hum.wav.import` (`edit/loop_mode=2`, `edit/loop_end=-1`) and `garden_ambience.ogg.import` (`loop=true`, `loop_offset=0`) already cover the updated asset lengths cleanly.

## Notes

- **Human audio listening remains pending** per `conductor/workflow.md` (`manual_exceptions`). Automated DSP checks verify loudness ordering, DC offset, spectral mobile-band balance, peak headroom, zero clipping, determinism, and decoded loop seams, but cannot substitute for human listening on desktop speakers, closed-back headphones, and Android phone speakers.
- Minor spectral centroids on a couple of cues sit slightly below §8.3 guideline ranges while remaining well within all acceptance criteria and passing every `--verify` assertion (`invalid` 329.8 Hz vs 340–480 Hz with 94.7% mobile band; `valve_toggle` 522.8 Hz vs 650–1100 Hz with 98.7% mobile band; `bloom` 852.2 Hz vs 1000–1450 Hz with 100.0% mobile band; `card_complete` 748.5 Hz vs 850–1250 Hz with 95.1% mobile band; `pulse_hum` 324.1 Hz vs 380–650 Hz; `garden_ambience.ogg` 344.2 Hz vs 350–650 Hz).

## Primary verification

- **Checkpoint:** `e56e9d2` (`fix(audio): upgrade DSP primitives, regenerate 9 audio assets, and add verifier`)
- **Command:** `python tools/audio/synth_audio.py --verify && gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && C:\Godot\godot_console.exe --headless --path . --import`
- **Exit code:** `0`
- **Result:** `verified` — DSP `--verify` passed (all DC `< 1e-4`, active RMS ordering exact, mobile 300–3500 Hz `81.7–98.7%`, `pulse_hum` `2.000 s` `|x[0]|=0.00000`, `garden_ambience.ogg` `24.000 s` `1.01x` RMS step / `-13.14 dB` >4 kHz spike), format/lint clean, `462/462` tests passed (`92.4%` line / `83.0%` branch), headless reimport exit `0`.
- **Guards:** zero state violations, zero secret violations, zero files outside Phase 1 `Touches`.
- **Human-only exception:** subjective listening on desktop, headphones, and Android phone speakers remains pending.
