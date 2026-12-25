## Summary

Upgrades Pocket Workshop / Signal Garden's offline-synthesized audio kit (`tools/audio/synth_audio.py`, all 8 WAV SFX cues, and `garden_ambience.ogg`) with organic acoustic-storybook DSP primitives, Active-RMS loudness mastering, mobile-audible `300–3500 Hz` presence, DC blocking, and seamless zero-phase looping. Also adds 30 ms `pulse_hum` fade-in/out tweens and optional `play_cue()` gain/pitch overrides in `AudioDirector`, suppresses double-fired `ui_click` over dedicated/invalid gameplay cues, and adds a subtle wood-lift cue on tile removal.

## Track

- **ID:** `20261226-audio-kit-runtime-upgrade` (linked from `RM-11`)
- **Type:** `bug`
- **Spec:** [`conductor/archive/20261226-audio-kit-runtime-upgrade/spec.md`](conductor/archive/20261226-audio-kit-runtime-upgrade/spec.md)
- **Plan:** [`conductor/archive/20261226-audio-kit-runtime-upgrade/plan.md`](conductor/archive/20261226-audio-kit-runtime-upgrade/plan.md)
- **Review:** [`conductor/archive/20261226-audio-kit-runtime-upgrade/review.md`](conductor/archive/20261226-audio-kit-runtime-upgrade/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: DSP Primitives, Regenerated Audio Kit & Verifier | Organic DSP primitives, `--verify` harness, 8 upgraded WAV cues + 24 s `garden_ambience.ogg`, reproducibility & `test_audio_kit.gd` | verified | `e56e9d2` | `garden_ambience.ogg` seam improved `7.82x` → `1.01x` RMS step (`-13.14 dB` >4 kHz spike); `pulse_hum.wav` extended `1.0 s` → `2.0 s` zero-phase start (`|x[0]| = 0.00000`); byte-identical SHA-256 across consecutive runs |
| 2: AudioDirector Fade & Overrides, UI Double-Fire Fix & Tile-Remove Cue | 30 ms `pulse_hum` fade, optional `play_cue()` overrides, suppress double-fired `ui_click`, soft wood-lift remove cue | verified | `218b43c` | `CompletionNextCardButton` also decoupled (shares `_on_next_card_pressed`); `stream !=` guard prevents rapid-restart playback interruption |
| 3: Documentation, Attribution & Export Parity Check | Sync `CREDITS.md`, `tools/audio/README.md`, `CHANGELOG.md` (under `[0.1.0]`), smoke boot & `export_presets.cfg` check | verified | `f5528d7` | Human listening remains explicitly pending; `tools/*` excluded from Windows & Android presets |
| R1: Review Fixes (Fast Path) | Resolve all 6 Round 1 findings (`F1`–`F6`) | verified | `d13eab3` | Added nav/grow/invalid cue assertions, removed dead `_normalize()` & `rms_map`, added decoded OGG peak/DC assertions, clarified comment & line citation |

## Requirements

- [x] `FR-1` — Shared DSP primitives (`_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, `_master_cue`) in `tools/audio/synth_audio.py`
- [x] `FR-2` — All 8 WAV SFX cues regenerated to §8.2 targets with byte-identical SHA-256 determinism
- [x] `FR-3` — `garden_ambience.ogg` regenerated as `24.0 s` zero-phase `-q:a 5 -fflags +bitexact` seamless loop (`1.01x` RMS step)
- [x] `FR-4` — `python tools/audio/synth_audio.py --verify` DSP verification harness (plus decoded OGG peak/DC bounds from R1)
- [x] `FR-5` — 30 ms fade-in/out tween on `AudioDirector.start_pulse_hum()` / `stop_pulse_hum(immediate: bool = false)` (`tests/test_audio_director.gd`)
- [x] `FR-6` — Backwards-compatible `play_cue(cue, volume_db = 0.0, pitch_scale = 1.0)` with safe clamping & voice-pool reset (`tests/test_audio_director.gd`)
- [x] `FR-7` — Suppressed double-fired `ui_click` over dedicated/invalid action cues (`tests/test_sg_play_scene.gd`)
- [x] `FR-8` — Subtle wood-lift cue (`ui_click`, `-3.0 dB`, `0.82×` pitch) on tile removal (`tests/test_sg_play_scene.gd`)
- [x] `FR-9` — `CREDITS.md`, `tools/audio/README.md`, `CHANGELOG.md` (under `[0.1.0]`), and `conductor/tech-stack.md` synced
- [x] `NFR-1..NFR-5` — Zero runtime deps (`tools/*` excluded), deterministic WAVs, 8-cue compatibility, all gates green, CC BY 4.0 & honest pending human listening
- [x] `AC-1..AC-10` — All covered in `verification/{phase-1,phase-2,phase-3,phase-R1,integrated}.md`

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| DSP verify | `python tools/audio/synth_audio.py --verify` | pass | `conductor/archive/20261226-audio-kit-runtime-upgrade/verification/phase-R1.md` |
| static / format + lint | `gd-tools check --skip-test` | pass | `conductor/archive/20261226-audio-kit-runtime-upgrade/verification/phase-R1.md` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | `465/465` passed (`92.6%` line / `83.3%` branch); `74/74` targeted re-run post-R1 |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | pass | `conductor/archive/20261226-audio-kit-runtime-upgrade/verification/phase-R1.md` |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | pass | `conductor/archive/20261226-audio-kit-runtime-upgrade/verification/integrated.md` |
| build | Windows release exe (`105,467,280` B) + Android debug APK (`78,834,861` B) | pass | `conductor/archive/20261226-audio-kit-runtime-upgrade/verification/integrated.md` |

## Review

- **Verdict:** `PASS` (Round 1 returned `PASS WITH FINDINGS`; `F1`–`F6` resolved cleanly in `d13eab3`)
- **Rounds:** 1
- **Fixed:** 6 findings (1 Medium, 5 Low)
- **Accepted/deferred:** 0

## Deviations and risks

- `CompletionNextCardButton` (`_next_card_button`) also sets `connect_ui_click = false` because it shares `_on_next_card_pressed` with `NextCardButton`.
- `CREDITS.md` records `220 Hz HPF + 120 Hz DC-block` for `ui_click.wav` matching the actual synthesis script.
- **Pending human-only check:** Subjective audio listening on desktop speakers, closed-back headphones, and Android phone speakers remains **pending** (`RM-14` / `docs/RELEASE.md`) and is not claimed as completed by automated checks.

## Follow-ups

- none (human listening pass tracked under `RM-14` / `docs/RELEASE.md`).

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>
```
