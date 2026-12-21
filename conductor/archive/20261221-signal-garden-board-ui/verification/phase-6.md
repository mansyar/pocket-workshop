# Phase 6 Verification - Documentation Sync and Final Local Verification

**Track:** `20261221-signal-garden-board-ui`
**Branch:** `feat/20261221-signal-garden-board-ui`
**Base:** `3ceb7a52494b65222e251794959b8360acc70343` (`conductor(plan): Mark phase 'Screen-level visual QA, accessibility polish, and runtime evidence' as complete`)
**Docs commit:** `23b67912e269d0a79182e16dfdf0758f58539f84` (`docs: describe playable Signal Garden dev preview`)
**Date:** 2026-12-21
**Status:** verified

## Task-to-commit mapping

| Task | Scope | Commit |
| --- | --- | --- |
| P6.T1 | README and CHANGELOG updated for the playable dev-card preview, controls/accessibility, dev cards, Theme/px art, localization, layout, verification counts, export exclusions, and honest remaining work | `23b67912e269d0a79182e16dfdf0758f58539f84` |
| P6.T2 | Exact full gate, headless smoke, Windows release export + exported-exe smoke, Android debug export + aapt2/APK inspection, export/runtime exclusion inspection, and this evidence file | uncommitted evidence (no code changes) |

Only `README.md` and `CHANGELOG.md` were committed. This evidence file is left uncommitted for the primary state commit. Build outputs under `build/` and logs under `.conductor/evidence/phase-6/` are gitignored and uncommitted. No code, assets, recipes, theme, presets, `project.godot`, tests, conductor state files, or Phase 1-5 evidence were modified.

## Environment

- OS: Windows, PowerShell (`pwsh`) command runner, working directory `D:\Projects\pocket-workshop`.
- Godot: `4.8.stable.official.6b1d9928d` (standard build).
- gd-tools: `1.0.0`.
- Android SDK: `C:\Users\Ansyar\AppData\Local\Android\Sdk`, build-tools `36.1.0` (`aapt2.exe`).
- Logs: `.conductor/evidence/phase-6/{full-gate,import,headless-smoke,windows-export,windows-exe-smoke,android-export}.*.log`.

## P6.T1 — Documentation updates

### `README.md`

- Replaced the stale "headless core preview" status and boot-card wording with the playable Signal Garden dev-card preview status: main scene `res://games/signal_garden/ui/play_scene.tscn`, four temporary dev cards, foundation boot card retired.
- Documented the playable screen (board/HUD shell, tray/board selection and editing, Turn/Remove/valve/Filter controls, Undo/Reset, Grow tick-by-tick playback with Pause/Resume/Replay, `CardValidator` completion with inline Next card, Seed Note hint overlay, Cards | Sandbox tabs with designed future-track Sandbox page, in-memory Reduced Motion/Signal Labels flags, keyboard accelerators and visible focus, 640x360 window, >=44x44 discrete targets/board snap, localized copy in `common/i18n/sg_strings.csv`/compiled resource, no save/settings yet).
- Added the four-card dev inventory table (`dev_01_first_sprout`, `dev_02_rainbow_mix`, `dev_03_quiet_companion`, `dev_04_endless_loop`) and clearly marked them temporary preview content for RM-3, to be replaced by the real 20 cards/hints/postcards in RM-4.
- Documented the custom Storybook Theme (`common/ui/storybook_theme.tres`), initial `px` recipes/renders/sheets under `art/recipes/{sg,ui}/` and `assets/art/{sg,ui}/`, layered flower cues, and temporary preview-art status for RM-7.
- Updated the headless-core section (removed stale "no playable board"/"no cards" claims), project layout (`games/signal_garden/{core,ui,data/cards}/`, `common/ui/`, `common/i18n/`, `art/recipes/{sg,ui}/`, `assets/art/{sg,ui}/`, `tests/`, `tests/fixtures/cards/`, `conductor/`), setup/smoke commands, verification section (exact gate, 252 tests, 96.4% lines / 91.2% branches, presentation glue exclusions, smoke, exports, CI jobs, manual spot-check status), platform notes, and the honest remaining-work list (RM-4 through RM-8, physical Android device QA manual exception with AVD emulator launch/render observed and no scripted touch/device claim).

### `CHANGELOG.md`

- Updated Unreleased `Added` for: pure `SgPlayController`, four temporary dev cards, externalized SG copy and translation registration, custom Storybook Theme, initial px gameplay/UI art and reworked layered flower cues (marked temporary RM-3 preview content for RM-4/RM-7), playable board/scene/HUD/playback/accessibility, updated tests/coverage (252 tests, 96.4% lines / 91.2% branches), and export presets including runtime cards/theme/art/translations.
- Removed/replaced stale boot-card and "headless only" wording; added `Changed` entries for the main-scene switch to `play_scene.tscn`, retirement of the foundation boot card/strings/test, and export runtime content.
- Added `Fixed` entries for Phase 5 polish: anchor-offset/layout-warning fix, untinted button icons, ActionRow/completion-note fit, modal error overlay and zero-valid-card copy, semantic tab icons/active marker, and non-overlapping Signal Labels badges.
- Preserved prior RM-2 core/loader/validator/fixed entries without duplicating them; no releases or tags invented.

## P6.T2 — Final local verification

### Exact full gate

Command run synchronously from the repository root on the updated tree (log: `.conductor/evidence/phase-6/full-gate.log`, import logs `import.out.log`/`import.err.log`):

```text
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

| Step | Exit code | Result |
| --- | --- | --- |
| `gd-tools check --skip-test` | 0 | `[OK] No lint issues found.`, format passed, lint passed, tests skipped |
| `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | `252 total, 252 passed, 0 failed, 0 skipped` in `2.78s`; `[OK] All 252 test(s) passed.` |
| `godot --headless --path . --import` | 0 | Godot `4.8.stable.official.6b1d9928d`; clean import; empty stderr |

- **Coverage:** `96.4%` lines (threshold 80%), `91.2%` branches (threshold 70%).
- **Coverage scope check:** `--show-uncovered` lists only measured files `games/signal_garden/core/{card_definition,card_validator,simulation}.gd` and `games/signal_garden/ui/play_controller.gd`; `play_scene.gd` and `board_view.gd` are absent as intended presentation-glue exclusions.
- **Run artifact:** `.gd-tools/artifacts/31b9ead417b54f6c8271ae10d1c65b83/artifacts.json`.

### Headless smoke

Command (log: `.conductor/evidence/phase-6/headless-smoke.*.log`):

```text
godot --headless --path . --quit-after 2
```

- **Exit code:** `0`.
- **Output:** only the engine banner (`Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org`); stderr empty. No script errors, import errors, layout/anchor warnings, or crash.

### Windows release export and exported-exe smoke

Commands (logs: `.conductor/evidence/phase-6/windows-export.*.log`, `windows-exe-smoke.*.log`):

```text
godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe
build/windows/PocketWorkshop.exe --headless --quit-after 2
```

- **Export exit code:** `0`; log ends `[ DONE ] savepack`; no stderr.
- **Artifact:** `build/windows/PocketWorkshop.exe`, `104,893,104` bytes, SHA-256 `A6A8D340770A1D69A8ABAA3F537C3A08FA0B51F8A0FAB2C5978F5C9ECFEC19C8`.
- **Exported exe smoke:** exit code `0`; only engine banner on stdout, empty stderr; no errors/crash. Build artifact remains under gitignored `build/windows/` and is not committed.
- **Pack content inspection (from `savepack` export log):** 4 dev cards stored under `res://games/signal_garden/data/cards/`; `sg_strings.en.translation` stored; `storybook_theme.tres.remap` stored; 61 SG art entries (rendered PNGs/sheets and related resources) and 45 UI art entries stored; 0 entries from `tests/`, `art/recipes/`, `conductor/`, or `addons/`.

### Android debug export and APK inspection

Command (logs: `.conductor/evidence/phase-6/android-export.*.log`):

```text
godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk
```

- **Export exit code:** `0`; log contains `[ DONE ] export` and `[ 99% ] export | Build complete.` (plus the non-fatal engine message `EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"`). No emulator/device test was started, per brief (Phase 5 covered probe/launch).
- **Artifact:** `build/android/PocketWorkshop-debug.apk`, `78,244,459` bytes, SHA-256 `1EC3209C850557E30BF7A0E501701E0FA401DFE534E714616CF72FAFAD2A6E35`. Build output is gitignored and uncommitted.
- **`aapt2 dump badging` (build-tools 36.1.0):** package `com.mansyar.pocketworkshop`, versionCode `1`, versionName `1.0.0`, label `Pocket Workshop`, minSdk `29`, targetSdk/compileSdk `36`, native-code `arm64-v8a`.
- **APK zip inspection (346 entries):** `lib/arm64-v8a/libgodot_android.so` and `libc++_shared.so` present; 4 dev card JSON files under `assets/games/signal_garden/data/cards/`; `sg_strings.en.translation` present; theme remap + exported `.res` present; 31 SG `.ctex` textures and 45 UI `.ctex` textures present; 0 entries matching `tests/`, `art/recipes/`, `conductor/`, `addons/`, or keystore/`.jks`.

### Export exclusion and runtime content inspection

- Both presets in `export_presets.cfg` use `export_filter="all_resources"` and the shared `exclude_filter="addons/gd-tools-*,tests/*,art/recipes/*,conductor/*"`; this matches `tests/test_export_presets.gd` expectations (`DEVELOPMENT_EXCLUDE_FILTERS`).
- The export preset contract test additionally verifies runtime play scripts, a dev card, SG translation registration, theme, SG/UI art, app icon, and boot splash exist and are not matched by either preset's exclude patterns.
- Beyond presets/tests, actual export/APK inspection above confirms runtime cards/translations/theme/art are packaged and development-only tests/recipes/conductor/addons are absent from both the Windows savepack log and Android APK entry list.
- No network calls or save/profile/settings writes are added by RM-3 code; README/CHANGELOG and existing contract tests document the offline, no-persistence preview state.

### Process cleanup

- Final process check showed no lingering `godot` or `java` processes after verification. The Gradle daemon spawned during the Android export was stopped after the APK completed.

## Acceptance criteria status

| AC | Status | Evidence |
| --- | --- | --- |
| AC-8 | Verified | Exact full gate exit 0 with 252/252 tests, 96.4% lines / 91.2% branches, measured core/controller exclusions unchanged; Godot import exit 0; headless smoke exit 0 with no warnings; Windows and Android exports exit 0; preset contract tests plus savepack/APK inspection confirm runtime cards/theme/art/translations included and tests/recipes/conductor/addons excluded; no save writes or network calls in RM-3 code. |
| AC-9 | Verified (with recorded Android manual exception) | README and CHANGELOG updated accurately for the playable dev-card preview, layout, controls/accessibility, tests/coverage, exclusions, and remaining work; Windows runtime states and Android AVD emulator launch/render were covered in Phase 5 evidence, with no physical Android device attached and emulator touch input not scripted; physical-device QA remains documented under the workflow manual exception. |

## Deviations

1. The Android debug export was launched synchronously via `Start-Process -Wait -PassThru`; PowerShell waited on the lingering Gradle daemon child process after Godot had already logged `[ DONE ] export` and written the APK, so the shell wrapper timed out to background while the daemon remained. No second export was started; the Gradle daemon Java process was stopped, after which the wrapper reported `ANDROID_EXPORT_EXIT=0` and the APK was inspected. No Lingering Godot/Java processes remained. This matches the Phase 5 observation that Start-Process waiting on Godot's Android Gradle child can outlast the export itself.
2. No code/asset/test/state files were changed in Phase 6; only `README.md` and `CHANGELOG.md` were committed, and this evidence file is intentionally uncommitted.

## Blockers

None.

## Notes

- `build/` retains local gitignored outputs (`build/windows/PocketWorkshop.exe`, `build/android/PocketWorkshop-debug.apk`, and Android Gradle workspace as generated by the preset).
- Logs under `.conductor/evidence/phase-6/` are gitignored local evidence.
- Working tree after the docs commit contains only the intended uncommitted `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-6.md` evidence.

## Primary verification

The primary orchestrator independently verified Phase 6 on 2026-12-21 at reported head `23b67912e269d0a79182e16dfdf0758f58539f84`:

- Guard checks: clean committed tree with only intended untracked evidence `verification/phase-6.md`; changed files limited to `README.md` and `CHANGELOG.md`; no state/secret violations.
- Documentation review: README now truthfully describes the playable four-dev-card preview, main scene `play_scene.tscn`, tile editing, Grow/playback/Seed Note/Undo/Reset, Cards | Sandbox shell, accessibility flags/shortcuts, custom Theme, initial px art (including layered flower cues), localization, core/schema/validator, 252 tests / 96.4% lines / 91.2% branches, export exclusions, and remaining RM-4..RM-8 work; stale headless/boot wording removed. CHANGELOG Unreleased Added/Changed/Fixed accurately covers RM-3 additions and fixes while preserving prior RM-2 entries.
- Independently reran the exact full gate from `D:\Projects\pocket-workshop`: `gd-tools check --skip-test` passed format/lint; `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` passed 252/252 tests in 2.54s with 96.4% lines / 91.2% branches; Godot 4.8 headless import exited 0.
- Independently ran headless smoke `godot --headless --path . --quit-after 2` via `Start-Process`: exit 0 with empty stderr and only banner output. Confirmed local export artifacts exist: `build/windows/PocketWorkshop.exe` 104,893,104 bytes and `build/android/PocketWorkshop-debug.apk` 78,244,459 bytes.
- Accepted deviations: Android export Gradle daemon kept the PowerShell wrapper waiting until the daemon was stopped after `[ DONE ] export`; no duplicate export; APK verified via aapt2/zip inspection. No code changes required.
- AC-8 passes; AC-9 passes with the recorded physical Android device / scripted-touch manual exception and README/CHANGELOG sync. Phase 6 evidence accepted.
