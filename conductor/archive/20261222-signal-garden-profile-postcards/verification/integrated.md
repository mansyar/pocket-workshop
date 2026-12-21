# Integrated Verification - `20261222-signal-garden-profile-postcards`

- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-profile-postcards`
- **Final phase checkpoint:** `7fbfc0b` (Phase 4)
- **Tree verified:** `71f5bde3793ea0c35386e8eeef480161b05904bc` (state commit; only `conductor/` files changed since `7fbfc0b`)
- **Result:** PASS

## Freshness reuse

`git diff --name-only 7fbfc0b..HEAD -- . ':!conductor'` returned no files, so the final phase's primary verification in `conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-4.md` ran on the exact same code tree. Static, typecheck, unit, contract, coverage, and smoke layers are reused from that run.

## Commands

| Layer | Command | Exit | Result | Source |
| --- | --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | 0 | Format passed, lint passed (0 issues) | Reused from Phase 4 primary verification at `7fbfc0b` (`verification/phase-4.md`) |
| typecheck / parse | `godot --headless --path . --import` | 0 | Clean headless import | Reused from Phase 4 primary verification at `7fbfc0b` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 335/335 tests passed; 96.1% lines (min 80%), 89.0% branches (min 70%) | Reused from Phase 4 primary verification at `7fbfc0b` |
| smoke | `godot --headless --path . --quit-after 2` | 0 | Clean boot, no errors or warnings | Reused from Phase 4 primary verification at `7fbfc0b` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | Export completed; `build/windows/PocketWorkshop.exe` rebuilt (105,007,992 bytes) | Run in integrated verification on `71f5bde` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | Export completed; `build/android/PocketWorkshop-debug.apk` rebuilt (78,343,346 bytes) | Run in integrated verification on `71f5bde` |
| visual / manual | UI visual capture | pending | Headless UI contract tests cover Garden Shed, Postcards, focus restore, StatusRow wrapping, and layout bounds. Windows visual screenshots are captured before PR media upload; Android device visual check is covered by the documented physical-device manual exception when an emulator/device is unavailable. | Workflow Verification Strategy |

## Summary

All configured headless verification layers pass on the integrated track tree. The final phase gate and smoke run were reused via freshness reuse because no non-`conductor/` file changed after checkpoint `7fbfc0b`; the remaining pre-PR build layers (Windows release export and Android debug APK export) were executed independently on the current tree and both exited 0. Acceptance criteria AC-1 through AC-10 are covered by `spec.md`, `verification/phase-1.md` through `verification/phase-4.md`; AC-11 is covered by the passing gate and both platform builds. Result: PASS.

## Post-review verification

- **Date:** 2026-12-22
- **Review fixes:** Phase R1 `c7a3a0e` (`F1`-`F6`), tree verified at state commit `fd0b479` (only `conductor/` changed after `c7a3a0e`).
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Exit code:** 0
- **Result:** PASS — format/lint clean; 339/339 tests passed; 96.1% lines / 89.0% branches; headless import and smoke boot clean.
- **Windows release export:** exit 0 on fixed tree; `build/windows/PocketWorkshop.exe` rebuilt (105,008,872 bytes).
- **Android debug export:** exit 0 on fixed tree; `build/android/PocketWorkshop-debug.apk` rebuilt (78,344,162 bytes).
- **Visual / manual:** Windows screenshots pending PR media capture; Android physical-device check covered by documented manual exception when unavailable.

### Round 2 trivial fix (F8)

- **Fix commit:** `8186d06` (`F8` Sandbox resume guard), tree verified at review-record commit `1fb633d` (only `conductor/` changed after `8186d06`).
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` — exit 0; format/lint clean; 339/339 tests passed; 96.1% lines / 89.0% branches; headless import and smoke boot clean.
- **Platform builds:** Windows release export exit 0 (`build/windows/PocketWorkshop.exe`, 105,009,032 bytes); Android debug export exit 0 (`build/android/PocketWorkshop-debug.apk`, 78,344,362 bytes) on `8186d06`.
- **Result:** PASS; final review verdict `PASS WITH FINDINGS` (F1-F6 and F8 fixed; F7 deferred to RM-7). Windows screenshots were captured at 640x360 on the fixed code tree `8186d06` (commit `25e9229`) into `.conductor/media/20261222-signal-garden-profile-postcards/` for PR media; Android physical-device check remains covered by the documented manual exception when unavailable.
