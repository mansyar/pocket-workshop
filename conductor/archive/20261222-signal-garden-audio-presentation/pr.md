## Summary

Adds the original synthesized audio kit (eight SFX cues and a looping garden ambient), `AudioDirector` cue playback with ambient and pulse-hum lifecycle, the final `px` wordmark, app icon and boot splash with a full recipe audit, and final garden presentation fixes including the four RM-6 UI/UX debts. Documents the new audio pipeline and provenance, refreshes presentation/verification docs, and verifies Windows/Android export packaging. Both review rounds' findings are resolved.

## Track

- **ID:** `20261222-signal-garden-audio-presentation`
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261222-signal-garden-audio-presentation/spec.md`](conductor/archive/20261222-signal-garden-audio-presentation/spec.md)
- **Plan:** [`conductor/archive/20261222-signal-garden-audio-presentation/plan.md`](conductor/archive/20261222-signal-garden-audio-presentation/plan.md)
- **Review:** [`conductor/archive/20261222-signal-garden-audio-presentation/review.md`](conductor/archive/20261222-signal-garden-audio-presentation/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Original audio kit and provenance | Commit eight synthesized WAV SFX, looping ambient OGG, deterministic generator, and CREDITS | verified | `0039d70` | Python/numpy/scipy + ffmpeg pipeline; two runs byte-identical; tech-stack update deferred to primary doc sync |
| 2: AudioDirector cue playback, ambient and pulse hum | Cue catalog/pool, looping ambient on Ambient bus, single pulse-hum lifecycle, scene/UI wiring and tests | verified | `9cf9263` | Ambient -6.0 dB; `valve_toggle` covers valve open/close and filter switch |
| 3: Final px wordmark, icon, splash and recipe audit | Bespoke wordmark, final icon and boot splash, audit all 71 recipes | verified | `0fb5ea6` | 68 unchanged, 2 replaced, 1 added; palette-only binary-alpha renders |
| 4: Final garden presentation and RM-6 UI/UX debt fixes | Garden Shed wordmark, 8-tile tray fit, central hint clear, legacy key removal, clear-specific copy, docs/evidence/exports | verified | `bba685b` | All 44x44 targets preserved; human audio listening recorded as manual exception |
| R1: Review Fixes | Resolve Round 1 findings F1-F4 | verified | `aa21515` | StorybookPanel 9-slice margins 14 -> 17 + visuals; CHANGELOG/README wording; end-to-end same-tick multi-bloom test |
| R2: Review Fixes (trivial-fix fast path) | Resolve Round 2 finding R2-F1 | verified | `21065c1` | Aligned two unused `TabContainer`/`TooltipPanel` 9-slice margins and extended theme contract test |

## Requirements

- [x] `FR-1` — Eight original 48 kHz 16-bit mono WAV SFX (`assets/audio/sfx/`), no clipping (test: `tests/test_audio_kit.gd`)
- [x] `FR-2` — 16 s looping ambient OGG Vorbis (`assets/audio/ambient/garden_ambience.ogg`) (test: `tests/test_audio_kit.gd`)
- [x] `FR-3` — Deterministic offline synthesis script (`tools/audio/synth_audio.py`) regenerates all nine files
- [x] `FR-4` — All audio assets/source/license recorded in `CREDITS.md`; "no audio assets yet" removed
- [x] `FR-5` — `AudioDirector.play_cue` catalog/voice pool on SFX bus; unknown/missing cues warn safely (test: `tests/test_audio_director.gd`)
- [x] `FR-6` — Looping ambient on Ambient bus at reduced gain, follows volumes/mute, headless-safe (test: `tests/test_audio_director.gd`)
- [x] `FR-7` — Single looping `pulse_hum` through active playback lifecycle (test: `tests/test_sg_play_scene.gd`)
- [x] `FR-8` — Event-driven cue mapping for place/rotate/invalid/valve/filter/bloom/card_complete/ui_click (tests: `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`)
- [x] `FR-9` — Audio supplementary only; visual counterparts preserved; Reduced Motion unaffected; no gameplay outcome changes
- [x] `FR-10` — Automated cue/ambient/pulse-hum/headless tests added; existing bus volume/mute tests green
- [x] `FR-11` — Bespoke wordmark recipe/render `art/recipes/ui/ui_wordmark_pocket_workshop.px.json` -> 208x32 PNG
- [x] `FR-12` — Final 64x64 app icon and 256x144 boot splash derived from wordmark/motif; CREDITS descriptions updated
- [x] `FR-13` — All 71 px recipes audited; changed recipes re-validated/rendered; theme 9-slice defect fixed and guarded
- [x] `FR-14` — Wordmark shown in Garden Shed header with readable title; first launch still opens Card 1 (test: `tests/test_garden_shed_page.gd`)
- [x] `FR-15` — 8-tile tray fits 640x360 safe margins with 44x44 slots at zero separation (test: `tests/test_sg_play_scene.gd`)
- [x] `FR-16` — Cards -> Sandbox clears hint state centrally; stale overlay eliminated (tests: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-17` — Legacy `SG_LABEL_SANDBOX_TITLE`/`SG_LABEL_SANDBOX_BODY` keys, translations and constants removed
- [x] `FR-18` — Clear-specific empty-Clear copy for blank and seeded Sandbox; Cards reset copy unchanged
- [x] `FR-19` — README, CHANGELOG, CREDITS, tech-stack and track evidence updated; product docs audited unchanged
- [x] `NFR-1` — Reproducible local audio generation; no runtime dependencies, no network
- [x] `NFR-2` — Audio format/level safety: 16-bit mono WAV, peak <= -1 dBFS, zero clipped; ambient quieter than SFX
- [x] `NFR-3` — Capped reusable voice pool and single ambient/pulse-hum players; headless boot/tests clean
- [x] `NFR-4` — 44x44 targets, no color-only or audio-only feedback, custom Storybook chrome, Reduced Motion preserved
- [x] `NFR-5` — px recipe-first art, Warm Garden Morning 20-color palette, binary alpha, nearest-neighbor
- [x] `NFR-6` — `tools/` and `art/recipes/` excluded from exports; all audio/brand art packaged; both exports pass
- [x] `NFR-7` — Fully offline; all art/audio original under CC BY 4.0 with CREDITS provenance
- [x] `AC-1` — SFX exists/loads/durations/no clipping/offline regeneration verified
- [x] `AC-2` — Ambient OGG loads as looping stream, 16 s within 12-30 s, regenerates deterministically
- [x] `AC-3` — CREDITS and tech-stack audio pipeline verified
- [x] `AC-4` — Cue playback/unknown/missing/headless covered by tests
- [x] `AC-5` — Ambient start/volume/mute/loop/stop covered by tests
- [x] `AC-6` — Pulse hum lifecycle and single-instance behavior covered by tests
- [x] `AC-7` — Cue mapping, visual counterparts, deduped same-tick bloom, newly-completed-only card_complete, no slider spam covered
- [x] `AC-8` — Full gate passes: 409/409 tests, 95.8% lines / 88.7% branches, clean lint/import/smoke
- [x] `AC-9` — Brand/wordmark recipes valid, palette/histogram/binary-alpha checks pass, 71-recipe audit complete
- [x] `AC-10` — Garden Shed wordmark + readable title; final icon/splash wired; first launch Card 1 preserved
- [x] `AC-11` — 8-tile tray bounds/hit-target tests and R1 visuals confirm no overflow
- [x] `AC-12` — Hint state cleared across tabs in controller and scene tests
- [x] `AC-13` — Legacy keys/constants/translations removed; clean import
- [x] `AC-14` — Distinct empty-Clear copy for blank/seeded Sandbox; Cards copy unchanged; CSV/translation tests pass
- [x] `AC-15` — Visual evidence captured; Windows/Android exports pass; docs updated; human listening exception recorded

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| unit + coverage + lint + import + smoke | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | pass (409/409 tests, 95.8% lines / 88.7% branches, 52 files, import/smoke exit 0) | `conductor/archive/20261222-signal-garden-audio-presentation/verification/integrated.md` |
| build (Windows release) | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0; 105,257,776 bytes) | `.conductor/evidence/phase-R2/windows_release.log` |
| build (Android debug) | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0; 78,625,227 bytes) | `.conductor/evidence/phase-R2/android_debug.log` |
| packaging | Windows savepack log + Android APK archive inspection | pass (9 audio payloads + imports, wordmark/icon/splash packaged, 0 forbidden entries) | `.conductor/evidence/phase-4/exports/packaging-check.txt` |
| visual evidence | Non-headless Windows OpenGL 640x360 captures + px recipe inspection | pass (tray fit, wordmark/panel dots, postcards, icon/splash) | `.conductor/media/20261222-signal-garden-audio-presentation/phase-R1/` |
| audio verification | Synthesis regeneration, format/duration/peak/RMS/clipping, loop/import/cue wiring tests | pass (automated); human listening/feel remains manual exception | `verification/phase-1.md`, `verification/phase-4.md`, `.conductor/evidence/phase-4/audio-measurements.json` |

## Media

Captured at Phase R1 checkpoint `aa21515` (after the StorybookPanel 9-slice fix; final code `21065c1` only aligned unused stylebox margins and test coverage, so rendered screens are unchanged).

- Cards with the 8-tile tray fitting within 640x360:

  ![Cards with 8-tile tray](https://github.com/user-attachments/assets/ff4b16be-ba7f-4598-959c-7a3b941eef83)

- Sandbox garden (Two Brooks preset) with 8-tile tray:

  ![Sandbox with 8-tile tray](https://github.com/user-attachments/assets/e789ca24-8f13-46f3-b3b8-a9b3e96bd968)

- Garden Shed page with final 208x32 wordmark and crisp StorybookPanel corners:

  ![Garden Shed wordmark](https://github.com/user-attachments/assets/2b30816c-5022-4603-8963-e56b3cc60d46)

- Postcards scrapbook presentation:

  ![Postcards scrapbook](https://github.com/user-attachments/assets/0776981b-0a35-4d7f-8c09-08eb4bbdbe96)

- Final 64x64 app icon (5x preview):

  ![Final app icon](https://github.com/user-attachments/assets/0d94691c-f870-4373-a901-771f8ccd6535)

- Final 256x144 boot splash (2x preview):

  ![Final boot splash](https://github.com/user-attachments/assets/7b16388b-bc3a-412a-a05d-cb7657cab3c2)

## Review

- **Verdict:** `PASS WITH FINDINGS`
- **Rounds:** 2
- **Fixed:** 5 findings (4 Round 1 + 1 Round 2 trivial-fix fast path)
- **Accepted/deferred:** 0 findings (see `review.md` for deferred out-of-scope debt)

## Deviations and risks

- Audio was authored with committed Python 3.13 + numpy/scipy synthesis and ffmpeg OGG encoding instead of Bfxr/Audacity (not installed locally); outputs are deterministic and committed as canonical. No runtime dependency on Python/ffmpeg.
- `tests/test_audio_kit.gd.uid` was added as Godot 4.8's auto-generated companion UID, matching all other checked-in test scripts.
- Human audio listening/feel review (mix balance, loop seam, cue pleasantness in context) could not be performed by the agent; automated format/level/loop/cue tests pass, and this remains a documented manual follow-up before MVP sign-off.
- Physical Android device visual QA remains the documented prior-track manual exception.
- `ProfileStore._commit_candidate` still writes when serialized profile data is unchanged; explicitly excluded from this track as deferred debt.

## Follow-ups

- none (remaining MVP QA/playtest/v0.1.0 release scope is RM-8; deferred profile-write optimization remains noted in docs)

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No save-schema or runtime migration is required. Reverting restores the prior placeholder brand art, silent audio buses, and pre-fix tray/hint/copy behavior; profile data format is unchanged.
