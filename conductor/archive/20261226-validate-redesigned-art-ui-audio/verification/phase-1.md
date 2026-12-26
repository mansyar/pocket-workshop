# Phase 1 Verification — Full Automated Matrix, Package Audit & `docs/RELEASE.md` Gate Packet

- **Track:** `20261226-validate-redesigned-art-ui-audio` — Validate the redesigned art, UI, and audio with automated gates, human listening, and playtest
- **Phase:** `1` — Full Automated Matrix, Package Audit & `docs/RELEASE.md` Gate Packet
- **Date:** `2026-12-26`
- **Branch:** `chore/20261226-validate-redesigned-art-ui-audio`
- **Base commit (phase base):** `86ee1e7e26d6716036b1bf144985bb928ff5e521` (track state on top of `main` @ `38ceb6df37d8004872e9688464e2a2fe38251112`)
- **Head commit:** `ea9adcac8f18cae46754d96ebd1b297827940c84` (`docs(release): record post-redesign automated gates and pending signoff packet`)
- **Result:** `verified`

## Commands & Results

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| static (format + lint) | `gd-tools check --skip-test` | `0` | `[OK] No lint issues found.`, `[OK] format: passed`, `[OK] lint: passed`, `[OK] All checks passed.` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `473/473` passed, `0` failed, `0` skipped (`13.25s`); **92.7% lines** (threshold `80%`), **83.5% branches** (threshold `70%`). Key suites verified via run artifacts (`6c8192adfbfa4c00acfca7452ebb727c`): `test_export_presets` `9/9`, `test_release_workflow` `7/7`, `test_profile_schema` `13/13`, `test_profile_store` `17/17`, `test_sg_profile_state` `7/7`. |
| audio DSP | `python tools/audio/synth_audio.py --verify` | `0` | `PASS: all DSP verification checks succeeded.` (all 8 SFX WAVs + `24.0 s` `garden_ambience.ogg`). |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | `0` | Clean filesystem scan and script-class registration. |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | `0` | No script/load errors. Pre-existing forced-exit cleanup notice only (`4 ObjectDB instances leaked`, `2 resources still in use at exit`). |
| build (Windows release) | `C:\Godot\godot_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | `0` | Exported `105,474,424` bytes (`[ DONE ] savepack`). |
| build (Android debug) | `C:\Godot\godot_console.exe --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | `0` | Exported `78,893,196` bytes (`[ DONE ] export`). Benign headless teardown line (`EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"`) after `[ DONE ] export`. |
| packaging audit | Inline Python PCK/APK parser + `aapt2.exe` + `apksigner.bat` | `0` | Both packages contain all required runtime assets and `0` forbidden dev/secret/`seed_sprout_motif` entries; APK metadata and debug signing confirmed. |

## Audio DSP Verification (`synth_audio.py --verify`)

| Asset | Dur (s) | Peak (dBFS) | RMS (dBFS) | Active RMS (dBFS) | kLUFS | DC Offset | Centroid (Hz) | Mobile % |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `place.wav` | `0.150` | `-5.65` | `-20.98` | `-18.00` | `-21.32` | `+9.32e-08` | `566.2` | `81.7%` |
| `rotate.wav` | `0.160` | `-5.29` | `-20.24` | `-19.00` | `-19.31` | `-4.21e-07` | `1268.6` | `98.4%` |
| `invalid.wav` | `0.240` | `-10.20` | `-22.59` | `-22.00` | `-23.33` | `-1.83e-07` | `329.8` | `94.7%` |
| `valve_toggle.wav` | `0.180` | `-7.36` | `-19.69` | `-18.50` | `-19.74` | `+1.02e-07` | `522.8` | `98.7%` |
| `pulse_hum.wav` | `2.000` | `-16.76` | `-26.50` | `-26.50` | `-27.30` | `+4.23e-08` | `324.1` | `34.9%` |
| `bloom.wav` | `0.720` | `-5.94` | `-16.71` | `-16.50` | `-16.92` | `+2.30e-08` | `852.2` | `100.0%` |
| `card_complete.wav` | `1.850` | `-3.21` | `-14.67` | `-14.50` | `-15.01` | `-2.21e-07` | `748.5` | `95.1%` |
| `ui_click.wav` | `0.055` | `-8.17` | `-25.85` | `-23.51` | `-23.56` | `+9.04e-06` | `2230.3` | `79.4%` |
| `garden_ambience.ogg` | `24.000` | `-10.49` | `-23.48` | `-23.48` | `-24.30` | `-2.14e-09` | `344.2` | `69.1%` |

Loop seam assertions:
- `pulse_hum.wav`: `|x[0]|=0.00000`, `|x[0]-x[-1]|=0.00589`, `ratio=2.54x RMS step`, `vs_max=0.60x`
- `garden_ambience.ogg`: `|x[0]-x[-1]|=0.00343`, `rms_step=0.00340`, `ratio=1.01x RMS step`, `>4kHz spike=-13.14 dB`

Result: `PASS: all DSP verification checks succeeded.` (exit `0`).

## Export Artifacts & Package Audit

### Artifacts

| Artifact | Size (bytes) | Timestamp (UTC) | SHA-256 |
| --- | ---: | --- | --- |
| `build/windows/PocketWorkshop.exe` | `105,474,424` | `2026-12-26T09:07:08Z` | `266C7EAFDEF819104DF5B10ADDF388D3DC5AEF0E96421CA47DBDA4038DB82C5E` |
| `build/android/PocketWorkshop-debug.apk` | `78,893,196` | `2026-12-26T09:07:29Z` | `B361BECC1C08D69F698C8A4FAF52FE5F36F77DA90327EB17F0D5B7A4C9480CBA` |

Tracked files under `build/`: `0` (`git ls-files build/`).

### Windows Embedded PCK (`build/windows/PocketWorkshop.exe`)

- Format: `GDPC` pack format `4`, Godot `4.8.0`, `flags=2`, `pck_size=1,061,740` bytes, `387` entries.
- Required inclusions confirmed:
  - `games/signal_garden/data/cards/*.json`: `20`
  - `games/signal_garden/data/postcards/*.json`: `20`
  - `common/i18n/sg_strings.en.translation`: present (`11,548` bytes)
  - Audio assets: `9` `.import` descriptors + `9` imported streams under `.godot/imported/` (8 `.sample` SFX + 1 `.oggvorbisstr` `garden_ambience.ogg`)
  - Brand/UI art: `assets/art/brand/app_icon.png` (`991` bytes), `assets/art/brand/boot_splash.png` (`4,160` bytes), `assets/art/ui/ui_wordmark_pocket_workshop.png.import` + `.ctex` (`936` bytes)
  - Theme & bus layout: `common/ui/storybook_theme.tres.remap` + `export-...-storybook_theme.res` (`32,148` bytes), `default_bus_layout.tres.remap` + `export-...-default_bus_layout.res` (`723` bytes)
- Forbidden exclusions confirmed (`0` hits each): `tests/`, `conductor/`, `tools/`, `art/recipes/`, `addons/gd-tools-`, `.keystore`, `.jks`, `seed_sprout_motif`, `release_password`, `android_release`.

### Android Debug APK (`build/android/PocketWorkshop-debug.apk`)

- Zip entries: `502` total (`389` under `assets/`).
- Native ABIs: `['arm64-v8a']` only (`lib/arm64-v8a/libc++_shared.so`, `lib/arm64-v8a/libgodot_android.so`).
- `aapt2` metadata:
  - `package`: `com.mansyar.pocketworkshop`
  - `versionCode`: `1`, `versionName`: `0.1.0`
  - `minSdkVersion`: `29`, `targetSdkVersion`: `36` (`compileSdkVersion='36'`)
  - `application-label`: `Pocket Workshop`
  - `application-isGame`: true
  - `application-debuggable`: true (`android:debuggable=true`)
  - `screenOrientation`: `0` (landscape; implied `android.hardware.screen.landscape`)
- `apksigner verify --print-certs`: `CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL` (debug keystore; SHA-256 cert digest `02be5b2f8904772640710d8dcb24ca584bddbe3ef5d753117e3289b7ac2c5d80`).
- Runtime inclusions under `assets/`: identical `20` cards, `20` postcards, `sg_strings.en.translation`, `9` imported audio streams, `app_icon.png`, `boot_splash.png`, `ui_wordmark_pocket_workshop`, `storybook_theme.res`, `default_bus_layout.res`.
- Forbidden exclusions across full APK zip (`0` hits each): `tests/`, `conductor/`, `tools/`, `art/recipes/`, `addons/gd-tools-`, `.keystore`, `.jks`, `seed_sprout_motif`, `release_password`, `android_release`.

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | Format/lint, full `gd-tools` test + coverage (`>=80%`/`>=70%`), `synth_audio.py --verify`, console import, and smoke boot all exit `0` with exact metrics recorded. | Raw logs under `.conductor/evidence/rm14-phase-1/`; `473/473` tests, `92.7%` line / `83.5%` branch, all 9 DSP assets verified, import/smoke exit `0`. | `pass` |
| AC-2 | Fresh Windows release EXE and Android debug APK exist with recorded sizes, SHA-256 hashes, and verified inclusion/exclusion logs (`0` forbidden dev/secret files, all required runtime assets present). | Both exported `2026-12-26T09:07Z`; `pck-audit.log`, `apk-audit.log`, `apk-aapt2-badging.log`, `apk-manifest.log`, `apk-signature.log`, `artifact-hashes.log`. | `pass` |
| AC-6 | `docs/RELEASE.md` records the fresh automated gate table, artifact hashes, and pending human-only signoff table; all 5 human-only rows remain `Not performed; pending` and all 5 `docs/PLAYTEST.md` tester rows remain `Not yet performed`. | Committed in `ea9adca` (`docs/RELEASE.md`). `git diff --stat docs/PLAYTEST.md` is empty; all 5 human-only rows verified `Not performed; pending` with blank Owner/Date/Device fields. | `pass` |

## Evidence Paths

- `.conductor/evidence/rm14-phase-1/gd-tools-check.log`
- `.conductor/evidence/rm14-phase-1/gd-tools-test-coverage.log`
- `.conductor/evidence/rm14-phase-1/audio-verify.log`
- `.conductor/evidence/rm14-phase-1/godot-import.log`
- `.conductor/evidence/rm14-phase-1/godot-smoke.log`
- `.conductor/evidence/rm14-phase-1/windows-export.log`
- `.conductor/evidence/rm14-phase-1/android-export.log`
- `.conductor/evidence/rm14-phase-1/artifact-hashes.log`
- `.conductor/evidence/rm14-phase-1/pck-audit.log`
- `.conductor/evidence/rm14-phase-1/apk-audit.log`
- `.conductor/evidence/rm14-phase-1/apk-aapt2-badging.log`
- `.conductor/evidence/rm14-phase-1/apk-manifest.log`
- `.conductor/evidence/rm14-phase-1/apk-signature.log`
- `.gd-tools/artifacts/6c8192adfbfa4c00acfca7452ebb727c/artifacts.json`

## Deviations

- None. Only `docs/RELEASE.md` was modified and committed; zero runtime, asset, test, preset, or other doc files were edited.

## Notes

- Pre-existing `.conductor/evidence/art-polish/capture.gd` still appears in `gd-tools test --coverage --show-uncovered` output (documented in `spec.md` edge cases; untouched).
- Pre-existing forced-exit cleanup notice during `--quit-after 2` (`4 ObjectDB instances` / `2 resources still in use at exit`) and post-export `EditorSettings` teardown notice on Android Gradle export occurred after clean `[ DONE ] export` with exit code `0`.
- `docs/RELEASE.md` leaves Windows clean-folder GUI launch, release zip inspection (CI-assembled), and full repo-wide secret scan unchecked so no unexecuted check is claimed complete. All 5 human-only signoffs remain strictly `Not performed; pending`.
- `conductor/tracks/20261226-validate-redesigned-art-ui-audio/verification/phase-1.md` is intentionally left uncommitted for the primary state commit.

## Primary verification

- **Independent checks run:**
  - `gd-tools check --skip-test` — exit `0` (`format: passed`, `lint: passed`)
  - `python tools/audio/synth_audio.py --verify` — exit `0` (`PASS: all DSP verification checks succeeded.`, exact match to table above)
  - `C:\Godot\godot_console.exe --headless --path . --import` — exit `0`
  - `C:\Godot\godot_console.exe --headless --path . --quit-after 2` — exit `0` (pre-existing `4 ObjectDB instances` / `2 resources` cleanup notice)
  - `Get-FileHash -Algorithm SHA256 build/windows/PocketWorkshop.exe, build/android/PocketWorkshop-debug.apk` — exact SHA-256 match for both artifacts (`266C7EAF...82C5E` and `B361BECC...480CBA`)
- **Test/coverage artifact confirmed:** `.gd-tools/artifacts/6c8192adfbfa4c00acfca7452ebb727c/artifacts.json` (`473/473`, `92.7%` line / `83.5%` branch; zero code/test files changed in `ea9adca`). Full `gd-tools test --coverage` re-runs in Phase 2 Primary verification.
- **Deterministic guard:** working tree clean, zero state/secret violations, zero files outside `Touches`, `can_squash: true` (single commit `ea9adca`).
- **Result:** `verified`
