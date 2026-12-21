# Phase R1 Verification - Review Fixes

- **Track:** 20261221-bootstrap-godot-foundation
- **Phase:** R1 (Review Fixes)
- **Date:** 2026-12-21
- **Branch:** chore/20261221-bootstrap-godot-foundation
- **Phase base:** 4c58fc7276838508454800995fdb283cc986fdf0
- **Head commit:** b792eb71f8ffe045025b2f5b800270c002c3de57 (code head; this evidence report is committed immediately after)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| static (format + lint) | `gd-tools check --skip-test` | 0 | `[OK] No lint issues found.`, `[OK] format: passed`, `[OK] lint: passed`, `[OK] All checks passed.` |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 37/37 tests passed (0 failed, 0 skipped); 100.0% lines / 100.0% branches against 80 / 70 thresholds (was 36 tests before the new export-preset contract test) |
| typecheck / import | `godot --headless --path . --import` | 0 | Project imported cleanly with Godot `4.8.stable.official.6b1d9928d` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | Release x86_64 export with embedded PCK completed; `build/windows/PocketWorkshop.exe` (104,484,264 bytes) |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | Gradle debug build completed (`Checking build directory...` -> `Build Android project...` -> `Build complete.`, `[ DONE ] export`); `build/android/PocketWorkshop-debug.apk` (77,960,484 bytes). Post-export `EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"` is non-fatal (same as Phases 3 and 5) |
| phase gate (combined) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | All five layers passed synchronously in sequence at code head `b792eb7`; complete output in `.conductor/evidence/phase-R1/phase-R1-gate.log` (ignored). Run through `.conductor/evidence/phase-R1/run-gate.bat` so `cmd` waits for each GUI-subsystem Godot process; log ends with Android `[ DONE ] export` and both artifacts have fresh timestamps (exe 16:33:25, APK 16:33:37) |
| package-content inspection | `python .conductor/evidence/phase-R1/inspect_packages.py` (parses Windows embedded PCK v4 directory and Android `assets/assets.sparsepck` in the APK zip) | 0 | `INSPECTION RESULT: PASS` on the final gate artifacts. Windows: PCK at offset 104409600 (74,652 bytes), format v4, engine 4.8.0, 29 files, 29/29 checksums OK. Android: sparse PCK v4, engine 4.8.0, 29 files, 29/29 sparse entries present under APK `assets/` (1 extra APK asset `_cl_`, a Gradle build marker). For both packages: forbidden prefix hits `[]` for `addons/`, `addons/gd-tools-`, `tests/`, `art/recipes/`, `conductor/`; all 13 required runtime checks `[OK]` (boot scene, boot script, display adapter autoload, display preferences core, palette script, Pixelify Sans font, boot motif PNG, app icon PNG, boot splash PNG, palette PNG, English translation, theme, `project.binary`). Output in `.conductor/evidence/phase-R1/package-inspection.txt` and `.json` (ignored) |
| line endings (index + worktree) | `git ls-files --eol -- '*.gd' gdformatrc gdlintrc` | 0 | All 24 tracked `*.gd` files plus `gdformatrc` and `gdlintrc` report `i/lf w/lf attr/text eol=lf`; output in `.conductor/evidence/phase-R1/eol-after.txt` (ignored) |
| line endings (byte check) | Python byte count of CR/LF in the 7 normalized files and untouched files | 0 | CR=0 for all 7 normalized files (LF counts: `autoload/display_adapter.gd` 87, `common/ui/foundation_boot.gd` 372, `tests/test_boot_presentation.gd` 109, `tests/test_display_shortcuts.gd` 96, `tests/test_export_presets.gd` 208, `gdformatrc` 6, `gdlintrc` 5). Untouched `addons/gd-tools-coverage/_version.txt` (CR=1) and `assets/fonts/OFL.txt` (CR=93) remain CRLF as required |

## Findings Resolved

| Finding | Fix Summary | Test / Evidence |
| --- | --- | --- |
| F1 | Set `exclude_filter="addons/gd-tools-*,tests/*,art/recipes/*,conductor/*"` in both `[preset.0]` (Windows Desktop) and `[preset.1]` (Android) of `export_presets.cfg`. The `dir/*` form excludes nested files in Godot 4.8 as verified by re-export and package inspection, so no alternative syntax was needed. Added `DEVELOPMENT_EXCLUDE_FILTERS` and `test_export_presets_exclude_development_only_paths()` in `tests/test_export_presets.gd` asserting all four patterns appear in the comma-separated `exclude_filter` of both presets. | 37/37 tests pass (export-preset suite now 8 tests); both exports exit 0; embedded PCK and APK sparse PCK contain only the 29 runtime files with zero forbidden path prefixes and all runtime assets present (`.conductor/evidence/phase-R1/package-inspection.txt`/`.json`, `phase-R1-gate.log`). |
| F2 | In `README.md`, added the fresh-clone note after the command table (`mkdir -p build/windows build/android` for bash and `New-Item -ItemType Directory -Force build/windows, build/android` for PowerShell), changed the `build/` layout line from “created on export” to “local export outputs (ignored; create before export)”, and updated the paragraph to say the directories must be created before the first local export (CI creates them), linking back to Setup and commands. Test count updated 36 -> 37. | README reviewed against git diff of `b792eb7`; both explicit directory-creation commands present; matches `.github/workflows/ci.yml` export-job behavior. |
| F3 | `autoload/display_adapter.gd::_matches_toggle_chord` now branches on `event.alt_pressed`: when true, only `TOGGLE_ALT_KEYS` (`Enter`, keypad Enter) match (returning false otherwise); when false, only plain `TOGGLE_KEY` (F11) matches. `_is_shortcut_press` still rejects ctrl/meta/shift. Added `alt_f11` negative assertion (`DisplayAdapterScript.is_toggle_shortcut(alt_f11)` is false) to `tests/test_display_shortcuts.gd::test_extra_modifiers_block_shortcuts`; all other shortcut tests unchanged. | 37/37 tests pass, including 9 display-shortcut tests; 100.0% lines / 100.0% branches. |
| F4 | Added `.gitattributes` with `*.gd text eol=lf`, `gdformatrc text eol=lf`, and `gdlintrc text eol=lf`. Normalized committed CRLF files to LF byte-for-byte apart from line endings: `autoload/display_adapter.gd`, `common/ui/foundation_boot.gd`, `tests/test_boot_presentation.gd`, `tests/test_display_shortcuts.gd`, `tests/test_export_presets.gd`, `gdformatrc`, `gdlintrc`. Left `addons/*/_version.txt` and `assets/fonts/OFL.txt` untouched. | `git ls-files --eol -- '*.gd' gdformatrc gdlintrc` reports `i/lf w/lf attr/text eol=lf` for all 24 `.gd` files and both rc files (`.conductor/evidence/phase-R1/eol-after.txt`); CR count is 0 in all 7 normalized files. No files outside Touches changed (`git diff --name-status 4c58fc7..b792eb7`). |

## Evidence Paths

- `conductor/tracks/20261221-bootstrap-godot-foundation/verification/phase-R1.md` (this report)
- `.conductor/evidence/phase-R1/phase-R1-gate.log` (complete combined Phase R1 gate output, ignored)
- `.conductor/evidence/phase-R1/run-gate.bat` (cmd batch wrapper used to run the exact combined command synchronously, ignored)
- `.conductor/evidence/phase-R1/inspect_packages.py`, `package-inspection.txt`, `package-inspection.json` (PCK / APK sparse-PCK content inspection, ignored)
- `.conductor/evidence/phase-R1/eol-after.txt` (final `git ls-files --eol` output, ignored)
- `.conductor/evidence/phase-R1/import.log`, `windows-export.log`, `android-export.log` (earlier individual command logs, ignored; `phase-R1-gate.log` is authoritative for the final run)
- `.conductor/evidence/phase-R1/normalize_eol.py`, `eol-normalization.log` (line-ending normalization helper, ignored; CR/LF counts were re-verified directly, see Commands table)
- Tracked deliverables: `export_presets.cfg`, `tests/test_export_presets.gd` (commit `faf89b7adec3a5887d0d005ab25cc847f9d6f18f`); `.gitattributes`, `README.md`, `autoload/display_adapter.gd`, `common/ui/foundation_boot.gd`, `gdformatrc`, `gdlintrc`, `tests/test_boot_presentation.gd`, `tests/test_display_shortcuts.gd` (commit `b792eb71f8ffe045025b2f5b800270c002c3de57`)

## Deviations

- None. Only files in the brief's Touches list were changed (`git diff --name-status 4c58fc7..b792eb7`: `.gitattributes` added; `README.md`, `autoload/display_adapter.gd`, `common/ui/foundation_boot.gd`, `export_presets.cfg`, `gdformatrc`, `gdlintrc`, `tests/test_boot_presentation.gd`, `tests/test_display_shortcuts.gd`, `tests/test_export_presets.gd` modified). This verification report is the only additional committed file and is explicitly required by the brief. `addons/*/_version.txt` and `assets/fonts/OFL.txt` were intentionally left untouched. `build/windows` and `build/android` already existed locally; exports create/update ignored outputs under `build/`.

## Notes

- **Exact exclude filter value:** `exclude_filter="addons/gd-tools-*,tests/*,art/recipes/*,conductor/*"` on both `[preset.0]` and `[preset.1]`. This form works in Godot 4.8: `tests/*` and `conductor/*` exclude nested files without needing `**`.
- **Package content (final gate artifacts):** Windows exe 104,484,264 bytes / Android APK 77,960,484 bytes. Windows embedded PCK 74,652 bytes, 29 files, 29/29 md5 checksums verified. Android `assets/assets.sparsepck` 29 files, 29/29 sparse entries present under APK `assets/`, plus one non-development Gradle marker asset `assets/_cl_`. Both packages include the same 29 runtime files (exported boot scene and theme, global script class cache, imported font/textures, uid cache, `.import` remaps, `assets/art/brand/app_icon.png` and `boot_splash.png`, compiled `.gdc` + `.remap` for boot script, display adapter autoload, display preferences core and palette script, `boot_strings.en.translation`, `project.binary`); zero paths under `addons/gd-tools-*`, `tests/`, `art/recipes/`, or `conductor/`.
- **Test counts / coverage:** 37 tests total, 37 passed, 0 failed, 0 skipped; 100.0% line coverage and 100.0% branch coverage (thresholds 80% / 70%). Test suites: display preferences 12, display shortcuts 9, boot presentation 8, export presets 8.
- **Line endings:** `.gitattributes` content is three lines: `*.gd text eol=lf`, `gdformatrc text eol=lf`, `gdlintrc text eol=lf`. Every tracked `*.gd`, `gdformatrc`, and `gdlintrc` is now `i/lf w/lf attr/text eol=lf`.
- **Gate execution note:** the combined gate was executed synchronously via `cmd /d /c .conductor\evidence\phase-R1\run-gate.bat` with stdout/stderr redirected to `phase-R1-gate.log`; exit code 0. The Android export's `EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"` line is the known non-fatal post-export message also recorded in Phases 3 and 5.
- **Environment:** local Godot `4.8.stable.official.6b1d9928d`, `gd-tools 1.0.0`, Python 3.13.5; build outputs and `.conductor/evidence/phase-R1/` remain ignored and uncommitted; working tree clean at code head `b792eb7` before this report was added.

## Primary verification

- **Verified by:** primary orchestrator on 2026-12-21.
- **Guard:** `phase_guard.py --phase R1 --phase-base 4c58fc7276838508454800995fdb283cc986fdf0 --reported-commits faf89b7,b792eb7,52ecc46` returned `ok: true`; working tree clean; all changed files inside Touches plus this evidence report; no state or secret violations; `can_squash: true` (`faf89b7..52ecc46`).
- **Gate independently rerun** with the exact Phase R1 Verification command at the evidence head: exit 0 (log `.conductor/evidence/review-r1/gate.log`). Format and lint passed; 37/37 tests passed; coverage 100.0% lines / 100.0% branches; headless import passed; Windows release export produced `build/windows/PocketWorkshop.exe` (104,484,264 bytes); Android debug export produced `build/android/PocketWorkshop-debug.apk` (77,960,484 bytes) with only the known non-fatal post-export `EditorSettings not instantiated yet` line.
- **Findings checked against the diff:**
  - F1: both `[preset.0]` and `[preset.1]` carry `exclude_filter="addons/gd-tools-*,tests/*,art/recipes/*,conductor/*"`, and `tests/test_export_presets.gd` asserts all four patterns for both presets.
  - F2: `README.md` documents `mkdir -p build/windows build/android` and the PowerShell equivalent, and describes `build/` as requiring creation before export.
  - F3: `autoload/display_adapter.gd::_matches_toggle_chord` now only matches `TOGGLE_ALT_KEYS` when `alt_pressed` is true and plain F11 when it is false; `tests/test_display_shortcuts.gd` includes the negative `Alt+F11` assertion.
  - F4: `.gitattributes` sets `*.gd text eol=lf`, `gdformatrc text eol=lf`, and `gdlintrc text eol=lf`; all 24 tracked `*.gd` files plus both rc files report `i/lf w/lf attr/text eol=lf` with zero violations; all seven normalized files have CR=0; `addons/*/_version.txt` and `assets/fonts/OFL.txt` are untouched.
- **Independent package-content check:** Windows embedded PCK (74,652 bytes at offset 104,409,600) and Android `assets/assets.sparsepck` (2,608 bytes) both contain zero occurrences of `addons/gd-tools`, `tests/test_`, `art/recipes`, or `conductor/`. All required runtime markers (boot scene/scripts, autoload adapter, display preferences, palette, font, four PNGs, translation, theme, `project.binary`) are present in both; APK asset entries outside the sparse PCK are runtime files plus the Gradle `_cl_` marker.
- **Result:** PASS — Phase R1 fixes accepted; all four review findings resolved. Delta re-review follows.
