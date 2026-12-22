# Phase 4 Verification — Final Garden Presentation, Tray Fit, Hint State, Copy Cleanup, and Packaging

- **Track:** `20261222-signal-garden-audio-presentation`
- **Phase:** 4 — Final garden presentation and RM-6 UI/UX debt fixes
- **Date:** Tue Dec 22 2026
- **Branch:** `feat/20261222-signal-garden-audio-presentation`
- **Base commit:** `4e3eb624b698217f6eb84e44326a3077749389b1`
- **Task commits:** P4.T1 `dd1dec2ffcedae91d848871f484ebcbf14fb858b`, P4.T2 `e4c9d6a6195e7c951f47b64a77d3452a82aaa1bf`, P4.T3 `842ca1ccd14df6465a15944b7a613f2e94d58c67`, P4.T4 `1036328fd5352b110a18e9f844efb84a0ef6faee`, P4.T5 `a4eb8a146aa2923d26060f7e79d9ac1250fff4ac`, P4.T6 `b9e60cca5c5d48bb572cbd548f39149fb9f4c4c5`, P4.T7 final evidence update in this file's follow-up commit
- **Result:** verified

## Verification Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Full phase gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | Format/lint passed; 407/407 tests passed; 95.8% lines / 88.7% branches; import and headless boot clean |
| Format | `gd-tools check --skip-test` (format) in full gate | 0 | `format: passed` |
| Lint | `gd-tools check --skip-test` (lint) in full gate | 0 | `lint: passed`, no lint issues found (52 files checked) |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` in full gate | 0 | 407 total, 407 passed, 0 failed, 0 skipped (14.66 s); 95.8% line coverage (threshold 80%), 88.7% branch coverage (threshold 70%) |
| Headless import | `godot --headless --path . --import` | 0 | Godot 4.8 headless import clean; reimported `common/i18n/sg_strings.csv` after copy cleanup |
| Headless boot | `godot --headless --path . --quit-after 2` | 0 | Clean startup/shutdown |
| Export presets test | `gd-tools test tests/test_export_presets.gd` | 0 | 9/9 passed; audio runtime paths and excludes asserted |
| Brand presentation test | `gd-tools test tests/test_brand_presentation.gd` | 0 | 11/11 passed; final wordmark/icon/splash, CREDITS and brand wording asserted |
| Windows release export | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | `build/windows/PocketWorkshop.exe` 105,257,776 bytes |
| Android debug export | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | `build/android/PocketWorkshop-debug.apk` 78,625,215 bytes, 424 entries |

Run artifact (full gate): `D:\Projects\pocket-workshop\.gd-tools\artifacts\1359906347594f91ba23dbed391e32c9\artifacts.json`.
Full gate log: `.conductor/evidence/phase-4/phase-4-final-gate.log`.

## Acceptance Criteria Evidence

| AC / Requirement | Status | Evidence |
| --- | --- | --- |
| FR-14 / AC-10 | Pass | Garden Shed header includes 208x32 `ui_wordmark_pocket_workshop.png` as `WordmarkTexture` before readable `TitleLabel` (Garden Shed) and `SubtitleLabel` (Pause and settings), 1:1 nearest-neighbour without stretch, no overlap/clipping; existing focus order, buttons and layout preserved. No launch gate was added (first launch remains Card 1). Tests: `tests/test_garden_shed_page.gd::test_header_shows_wordmark_with_readable_title_and_subtitle` plus node/copy/focus tests. Visual: `03_garden_shed_wordmark.png`, `shed_header_crop_2x.png`. |
| FR-15 / AC-11 | Pass | `TrayPanel` keeps 376x56 at (248,176) with inner row separation 0; worst-case 8 tiles render as eight 44x44 targets at x=260..612, fully inside the panel and 640x360 safe area with no overlap on Cards (`card_20_grand_bloom`) and all four Sandbox seeds. Focus chain includes all eight slots. Tests: `tests/test_sg_play_scene.gd::test_eight_tile_tray_fits_safe_area_on_cards_and_sandbox` and focus traversal tests. Visual: `01_cards_8_tile_tray.png`, `02_sandbox_two_brooks.png`. |
| FR-16 / AC-12 | Pass | `SgPlayController.select_tab(Tab.SANDBOX)` clears `_hint_open` centrally; scene-only hint-toggle workaround removed from `_on_sandbox_tab_pressed()`. Controller/scene tests cover button and keyboard H paths, direct controller call, returning to Cards, hidden hint overlay, and focus chains excluding hint/active-layer controls. Tests: `test_hint_api_is_unavailable_and_gentle_in_sandbox` (extended), `test_sandbox_tab_clears_hint_state_centrally_from_button_and_keyboard_paths`. |
| FR-17 / AC-13 | Pass | Removed `SG_LABEL_SANDBOX_TITLE`/`SG_LABEL_SANDBOX_BODY` from `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation` (regenerated via headless import), and controller constants. `rg -n "SG_LABEL_SANDBOX_TITLE|SG_LABEL_SANDBOX_BODY" --glob '!conductor/**' --glob '!docs/**' .` after cleanup returned no code/test/CSV/translation matches (exit 1). Historical mentions remain only in Conductor plan/spec/archive docs. |
| FR-18 / AC-14 | Pass | New `ResultCode.CLEAR_UNCHANGED` / `SG_RESULT_CLEAR_UNCHANGED` copy: "There are no tiles to clear." (sentence case, one line, gentle, no `!`/banned terms), distinct from `SG_RESULT_RESET_UNCHANGED` ("The garden is already in its starting layout."). Blank and seeded Sandbox empty-Clear paths use the new code/key; Cards reset keeps `RESET_UNCHANGED`. Scene status override and copy audit updated; all CSV sandbox keys audited one line/kid-friendly. |
| FR-19 / AC-15 | Pass | README/CHANGELOG updated for final audio, final brand art, presentation fixes, test count/coverage, remaining post-RM-7 scope, and deferred profile-write debt; CREDITS audited accurate with no edit needed. Evidence: screenshots, audio measurements, human-listening exception, Windows/Android exports and packaging verification recorded below. |
| NFR-4 | Pass | 640x360 layout/fit tests for 8-tile tray, header wordmark layout/visibility test, and copy audits (sentence case, one line, no exclamation/banned jargon). |
| NFR-2 | Pass (automated; manual listening exception) | Nine audio files measured for format, duration, peak/RMS, clipping, loop/import settings, hashes; cue/ambient/pulse-hum wiring covered by full suite (`tests/test_audio_kit.gd` and scene tests). Human listening/feel remains a manual follow-up (below). |
| NFR-6 | Pass | Windows release and Android debug exports exit 0; audio and final brand/wordmark assets packaged; `tools/`, `art/recipes/`, `tests/`, `addons/`, `conductor/` excluded (see P4.T7 section and `exports/packaging-check.txt`). |

## Visual Evidence (P4.T6)

Captured non-headlessly on Windows with OpenGL driver at 640x360 using a throwaway SceneTree harness (source retained at `.conductor/evidence/phase-4/harness/capture.gd.txt`; `.gd` removed before gate so `gd-tools check` does not scan scratch GDScript). Capture log: `.conductor/evidence/phase-4/capture.log` (display `Windows`, RTX 3070 Ti, OpenGL compatibility; all captures `size=(640, 360) err=0`).

| # | Path | State verified |
| --- | --- | --- |
| 01 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/01_cards_8_tile_tray.png` | Cards, `card_20_grand_bloom`, 8-tile tray; all 8 slots visible inside frame with 44px targets |
| 02 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/02_sandbox_two_brooks.png` | Sandbox, `two_brooks`, 8-tile tray; seed navigation and Clear control visible |
| 03 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/03_garden_shed_wordmark.png` | Garden Shed overlay with wordmark + "Garden shed" title + "Pause and settings" subtitle, controls readable |
| 04 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/04_postcards_scrapbook.png` | Postcards scrapbook with one unlocked entry ("First sprout") and locked entries |
| 05 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/05_final_app_icon_5x.png` | Final 64x64 app icon at 5x nearest-neighbour |
| 06 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/06_final_boot_splash_2x.png` | Final 256x144 boot splash at 2x nearest-neighbour with wordmark |

Header detail crop: `.conductor/evidence/phase-4/shed_header_crop_2x.png` (wordmark ends before title; no overlap).

## Audio Measurements (P4.T6)

Measured from committed assets with `.conductor/evidence/phase-4/measure_audio.py` (Python 3.13 `wave`/numpy plus `ffprobe`/`ffmpeg` decode); full JSON with SHA-256 and import settings: `.conductor/evidence/phase-4/audio-measurements.json` and `audio-measurements.log`.

| Asset | Format | Rate / depth / channels | Duration | Peak dBFS | RMS dBFS | Clipped | Loop seam abs delta | Import settings |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `assets/audio/sfx/place.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 0.160 s | -3.00 | -14.12 | 0 | 0.000000 | `compress/mode=2`, `edit/loop_mode=0` |
| `assets/audio/sfx/rotate.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 0.180 s | -4.00 | -16.53 | 0 | 0.000000 | `compress/mode=2`, `edit/loop_mode=0` |
| `assets/audio/sfx/invalid.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 0.300 s | -4.00 | -12.00 | 0 | 0.000000 | `compress/mode=2`, `edit/loop_mode=0` |
| `assets/audio/sfx/valve_toggle.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 0.200 s | -4.00 | -19.46 | 0 | 0.000000 | `compress/mode=2`, `edit/loop_mode=0` |
| `assets/audio/sfx/pulse_hum.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 1.000 s | -8.00 | -14.02 | 0 | 0.008087 | `compress/mode=2`, `edit/loop_mode=2` |
| `assets/audio/sfx/bloom.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 0.600 s | -3.00 | -15.56 | 0 | 0.000000 | `compress/mode=2`, `edit/loop_mode=0` |
| `assets/audio/sfx/card_complete.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 1.600 s | -2.00 | -13.88 | 0 | 0.000000 | `compress/mode=2`, `edit/loop_mode=0` |
| `assets/audio/sfx/ui_click.wav` | PCM WAV | 48000 Hz / 16-bit / mono | 0.075 s | -6.00 | -20.73 | 0 | 0.000000 | `compress/mode=2`, `edit/loop_mode=0` |
| `assets/audio/ambient/garden_ambience.ogg` | OGG Vorbis (decoded mono) | 48000 Hz / Vorbis / mono | 16.000 s | -9.93 | -23.04 | 0 | 0.017061 | `loop=true`, `loop_offset=0` |

- **Clipping:** zero clipped samples on all nine assets; peaks match synthesis ceilings/CREDITS within 0.07 dB (OGG lossy peak -9.93 dBFS vs -10 dBFS target). All SFX fit within the <= 2.0 s and <= -1 dBFS no-clipping window; pulse hum is 1.00 s seamless-loop WAV and ambient is the 16 s seamless OGG loop.
- **Cue mapping summary:** `place` on successful placement; `rotate` on successful rotation; `invalid` on rejected placement/blocked cell/failed board action; `valve_toggle` on valve open/close or filter switch (gates are pulse-driven); `pulse_hum` single looping voice while playback is active; `bloom` at most once per tick when tick events contain bloom; `card_complete` once on newly completed card; `ui_click` on button/tab/toggle navigation in Play, Garden Shed, Postcards (sliders/timers do not spam); `garden_ambience.ogg` looped via `AudioDirector.start_ambient()` at -6.0 dB on Ambient bus across screens.
- **Human listening manual exception:** automated verification covers format, levels, clipping, loop/import settings, deterministic generator hashes, and cue wiring, but the agent cannot hear audio. Human listening/feel review (mix balance, loop-seam audibility, cue pleasantness/loudness in context) remains a manual follow-up before MVP sign-off; it has not been performed or claimed here.

## P4.T7 Export Verification

| Step | Exact command | Exit | Log / artifact |
| --- | --- | --- | --- |
| Headless import | `godot --headless --path . --import` | 0 | `.conductor/evidence/phase-4/exports/import.log`; reimports CSVs/assets cleanly |
| Windows release export | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | `build/windows/PocketWorkshop.exe` 105,257,776 bytes; `.conductor/evidence/phase-4/exports/windows_release.log` |
| Android debug export | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | `build/android/PocketWorkshop-debug.apk` 78,625,215 bytes, 424 entries; `.conductor/evidence/phase-4/exports/android_debug.log` |

Packaging verification (`.conductor/evidence/phase-4/exports/packaging-check.txt`, generated by `.conductor/evidence/phase-4/packaging_check.py`):

- **Windows release savepack log:** 18 audio entries — 9 imported payloads (8 `*.sample` SFX + `garden_ambience.ogg...oggvorbisstr`) and the 9 matching `.import` files under `assets/audio/**`; 8 brand/wordmark entries (wordmark `ui_wordmark_pocket_workshop.png...ctex` + `.import`; `app_icon.png` and `boot_splash.png` `.ctex`/`.import`/raw PNG); 113 stored entries under `assets/art/` overall; **0 forbidden entries** matching `tools/`, `art/recipes/`, `tests/`, `addons/`, or `conductor/`.
- **Android debug APK:** 424 ZIP entries — 9 imported audio payloads (8 `.sample` SFX + 1 `.oggvorbisstr` ambient) and 9 audio `.import` entries; brand/wordmark entries include 3 `.ctex` imports plus `app_icon.png`/`boot_splash.png` (raw + `.import`) and `ui_wordmark_pocket_workshop.png.import`; **0 forbidden entries** matching `tools/`, `art/recipes/`, `tests/`, `addons/gd-tools`, or `conductor/`.
- **Preset configuration tests:** `gd-tools test tests/test_export_presets.gd` 9/9 passed (asserts audio runtime paths and exclusion filters for `tools/*`, `art/recipes/*`, `tests/*`, `addons/gd-tools-*`, `conductor/*`); `gd-tools test tests/test_brand_presentation.gd` 11/11 passed (final brand art recipe/render/CREDITS assertions).
- **Result:** both exports succeeded with non-trivial artifacts and package all nine audio assets, the wordmark, final app icon, and final boot splash while excluding tools, recipes, tests, addons, and Conductor files.

## Evidence Paths

- `conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-4.md` (this file)
- `.conductor/evidence/phase-4/phase-4-final-gate.log`
- `.conductor/evidence/phase-4/phase-4-import.log`, `.conductor/evidence/phase-4/phase-4-quit-after.log`
- `.conductor/evidence/phase-4/capture.log`, `.conductor/evidence/phase-4/harness/capture.gd.txt`, `.conductor/evidence/phase-4/shed_header_crop_2x.png`
- `.conductor/evidence/phase-4/measure_audio.py`, `.conductor/evidence/phase-4/audio-measurements.json`, `.conductor/evidence/phase-4/audio-measurements.log`
- `.conductor/evidence/phase-4/exports/{import.log,windows_release.log,android_debug.log,packaging-check.txt}`
- `.conductor/evidence/phase-4/packaging_check.py`
- `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/*.png` (gitignored preview evidence)

## Deviations

- `conductor/tech-stack.md` was intentionally not modified per the Phase 4 brief instruction; the audio pipeline update (Python 3.13 + numpy/scipy deterministic synthesis, ffmpeg OGG encode) is documented in `README.md`, `CREDITS.md`, and `tools/audio/README.md`, and was applied in primary doc-sync commit `e5173ac`.
- The temporary capture harness lives under `.conductor/evidence/phase-4/harness/` as `capture.gd.txt` after execution so `gd-tools check --skip-test` does not lint scratch GDScript; no harness, log, or screenshot is committed.
- `tests/test_export_presets.gd` was not modified (not in the permitted touch list); it already asserts all nine audio runtime paths and the `tools/`, `art/recipes/`, `tests/`, `addons/gd-tools-*`, `conductor/` excludes. Wordmark/icon/splash packaging was additionally verified from Windows savepack logs and the Android APK archive.
- `CREDITS.md` was audited and left unchanged because it already accurately lists the final wordmark/icon/splash and all nine audio assets with versions/peaks.

## Notes

- Gate log `.conductor/evidence/phase-4/phase-4-final-gate.log` records format/lint and test/coverage output; the trailing headless import and `--quit-after 2` steps were re-run separately with exit 0 into `phase-4-import.log` and `phase-4-quit-after.log`.
- Android export log ends with a non-blocking Godot headless warning (`EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"`); export still completed with exit 0 and the APK was produced and inspected.
- Evidence files under `.conductor/evidence/phase-4/` and `.conductor/media/20261222-signal-garden-audio-presentation/phase-4/` are gitignored preview/log artifacts and are not committed; this verification file is committed as the P4.T6 evidence commit (`b9e60cca5c5d48bb572cbd548f39149fb9f4c4c5`) and the P4.T7 final evidence update commit.
- Environment note: PowerShell did not propagate `$LASTEXITCODE` through `*>` redirection for `godot.exe` in this shell; commands were rerun through `2>&1 | Tee-Object` to capture exit codes and logs, and the exact gate chain returned exit 0.

## Primary verification

- **Independent guard:** `python "C:\Users\Ansyar\.config\opencode\skills\conductor-implement\scripts\phase_guard.py" --track 20261222-signal-garden-audio-presentation --phase 4 --reported-commits dd1dec2ffcedae91d848871f484ebcbf14fb858b,e4c9d6a6195e7c951f47b64a77d3452a82aaa1bf,842ca1ccd14df6465a15944b7a613f2e94d58c67,1036328fd5352b110a18e9f844efb84a0ef6faee,a4eb8a146aa2923d26060f7e79d9ac1250fff4ac,b9e60cca5c5d48bb572cbd548f39149fb9f4c4c5,efef70962bd6d4d87782ddffd3c0f967c3d57d06` returned `ok: true`, zero state/secret violations, zero outside-touch files, clean working tree, `can_squash: true`, fallback range `dd1dec2..efef709`.
- **Independent gate:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` returned `VERIFY_EXIT=0`; lint/format clean, 407/407 tests passed, 95.8% lines / 88.7% branches, clean headless import and smoke boot.
- **Visual review:** Inspected the 640x360 captures for Cards 8-tile tray, Sandbox, Garden Shed wordmark, and Postcards, plus the header crop and final boot splash. All 8 tray slots fit inside the 376px panel with 44x44 targets and no clipping; the Garden Shed wordmark is crisp at 1:1 nearest-neighbour alongside readable title/subtitle with no overlap; Postcards layout is unchanged; final splash wordmark reads clearly.
- **Textual review:** Diffed all Phase 4 files. `select_tab(Tab.SANDBOX)` clears `_hint_open` centrally and the scene-only workaround is removed; legacy `SG_LABEL_SANDBOX_TITLE`/`SG_LABEL_SANDBOX_BODY` rows/constants are gone and only historical Conductor/CHANGELOG references remain; `CLEAR_UNCHANGED` copy is distinct and gentle; new tests cover controller, scene, layout/focus, wordmark, and copy. `README`/`CHANGELOG` reflect final audio, brand art, presentation fixes, updated test count/coverage, and remaining RM-8 scope.
- **Deferred acceptance note:** Per Conductor state-ownership, Phase 4 was forbidden from editing `conductor/tech-stack.md`; AC-15's tech-stack pipeline update was applied in the primary doc-sync commit `e5173ac` (saved patch `.conductor/evidence/phase1-tech-stack.patch`). CREDITS was audited and already accurate. Human audio listening/feel review remains the recorded workflow manual exception.
- **Decision:** Phase 4 accepted; squash from `4e3eb62` into the Phase 4 checkpoint and continue to integrated verification.
