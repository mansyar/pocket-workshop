# Integrated Verification - `20261222-signal-garden-seeded-sandbox`

- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-seeded-sandbox`
- **Final phase checkpoint:** `3b53447` (Phase 4)
- **Tree verified:** `72c4ec8ea472e876efe8779b0fbfcae52fe4a55c` (state commit; only `conductor/` files changed since `3b53447`)
- **Result:** PASS

## Freshness reuse

`git diff --name-only 3b53447..HEAD -- . ':!conductor'` returned no files, so the final phase's primary verification in `conductor/tracks/20261222-signal-garden-seeded-sandbox/verification/phase-4.md` ran on the exact same code tree. Static, typecheck, unit, contract, coverage, and smoke layers are reused from that run.

## Commands

| Layer | Command | Exit | Result | Source |
| --- | --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | 0 | Format passed, lint passed (0 issues) | Reused from Phase 4 primary verification at `3b53447` (`verification/phase-4.md`) |
| typecheck / parse | `godot --headless --path . --import` | 0 | Clean headless import | Reused from Phase 4 primary verification at `3b53447` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 379/379 tests passed; 95.8% lines (min 80%), 88.8% branches (min 70%) | Reused from Phase 4 primary verification at `3b53447` |
| smoke | `godot --headless --path . --quit-after 2` | 0 | Clean boot, no errors or warnings | Reused from Phase 4 primary verification at `3b53447` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | Export completed; `build/windows/PocketWorkshop.exe` rebuilt (105,031,424 bytes) | Run in integrated verification on `72c4ec8` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | Export completed; `build/android/PocketWorkshop-debug.apk` rebuilt (78,366,300 bytes) | Run in integrated verification on `72c4ec8` |
| visual / manual | UI visual capture | pending | Headless UI contract tests cover the Sandbox header seed selector, shared board/tray/actions, Clear, focus chain, 44x44 targets, Esc/Back, autosave/resume, and reset. Windows visual screenshots are captured before PR media upload; Android device visual check is covered by the documented physical-device manual exception when an emulator/device is unavailable. | Workflow Verification Strategy |

## Summary

All configured headless verification layers pass on the integrated track tree. The final phase gate and smoke run were reused via freshness reuse because no non-`conductor/` file changed after checkpoint `3b53447`; the remaining pre-PR build layers (Windows release export and Android debug APK export) were executed independently on the current tree and both exited 0. Acceptance criteria AC-1 through AC-10 are covered by `spec.md`, `verification/phase-1.md` through `verification/phase-4.md`; AC-11 is covered by the passing gate and both platform builds. Result: PASS.

## Post-review verification (round 2 PASS)

- **Date:** 2026-12-22
- **Final code checkpoint:** `b147b02` (Phase R1 squash); state commit `d64c2ce`, review/doc state commits after it touch only `conductor/`.
- **Gate command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Gate result:** exit 0 — format/lint clean, 385/385 tests passed in 8.24s, 95.8% lines (min 80%), 88.9% branches (min 70%), clean headless import and smoke boot. Full evidence in `verification/phase-R1.md` (`## Primary verification`).
- **Windows release export:** `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` exit 0; `build/windows/PocketWorkshop.exe` rebuilt at 105,031,728 bytes on the fixed tree.
- **Android debug export:** `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` exit 0; `build/android/PocketWorkshop-debug.apk` rebuilt at 78,366,544 bytes (benign `EditorSettings ... shutdown_adb_on_exit` message).
- **Visual / media:** Windows visuals captured non-headless at 640x360 for Blank Sandbox, Two brooks, Crossroads, and Grow/playback states under `.conductor/media/20261222-signal-garden-seeded-sandbox/` (attached to PR, not committed). The Android physical-device visual check remains covered by the documented manual exception when no emulator/device is available.
- **Review outcome:** Round 1 `PASS WITH FINDINGS` (2 Medium, 3 Low) resolved in `b147b02`; round 2 delta re-review returned `PASS` with no new findings. Result: PASS.
