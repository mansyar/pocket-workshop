# Integrated Verification

- Track: `20261222-signal-garden-pixel-art-rework`
- Date: 2026-12-23
- Branch: `fix/20261222-signal-garden-pixel-art-rework`
- Base: `main` @ `b694bfd08c704461bc61cd45c3f9dd47d0fa12ef`

## Freshness check

- Command: `git diff --name-only d3cd8445e6c6fe9c08da61312afd3c0bdc1b3892..HEAD -- . ':!conductor'`
- Result: empty (only Conductor state committed since the Phase 3 checkpoint).
- Reused layers: static, typecheck, unit, contract, smoke, visual from Phase 3 primary verification at checkpoint `d3cd844`, evidence `conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-3.md`.

## Reused Phase 3 verification

- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- Exit code: 0
- Summary: format/lint/check passed; 455/455 tests passed; 92.4% lines (min 80%) and 83.1% branches (min 70%); Godot import exited 0; headless smoke run exited 0.
- Visual evidence: px validation/render determinism, native/zoomed contact sheets, 32 stretched 9-slice examples, baseline-vs-reworked seam sheets, and scope audit under `.conductor/evidence/phase-1/`, `.conductor/evidence/phase-2/`, and `.conductor/evidence/phase-3/`.

## Remaining verification-strategy layers (build)

- Windows release export:
  - Command: `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe`
  - Exit code: 0
  - Output: `build/windows/PocketWorkshop.exe` (105,320,784 bytes, 2026-12-23T03:08:35+11:00)
- Android debug export:
  - Command: `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk`
  - Exit code: 0
  - Output: `build/android/PocketWorkshop-debug.apk` (78,691,689 bytes, 2026-12-23T03:09:13+11:00)
  - Note: Godot emitted a non-fatal `EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"` message during headless Android export; exit code remained 0 and the APK was produced.

## Summary

All configured verification layers are satisfied on the track branch: static, typecheck, unit/contract with coverage, smoke, visual, and both build exports. Working tree remained clean of tracked changes after builds.
