# Integrated Verification

- Track: `20261222-signal-garden-pixel-art-rework`
- Date: 2026-12-23
- Branch: `fix/20261222-signal-garden-pixel-art-rework`
- Base: `main` @ `b694bfd08c704461bc61cd45c3f9dd47d0fa12ef`

## Freshness check

- Command: `git diff --name-only b3571ae..HEAD -- . ':!conductor'`
- Result: empty (only Conductor state/evidence committed since the Review Fixes task commit `b3571ae`).
- Reused layers: static, typecheck, unit, contract, smoke, and visual evidence from the post-R1 primary verification in `verification/phase-R1.md` at checkpoint `b3571ae`.
- Code changed after the original integrated verification (`33158d7`): `CHANGELOG.md`, `art/recipes/ui/ui_btn_grow_disabled.px.json`, `assets/art/ui/ui_btn_grow_disabled.png`, `tests/test_sg_art_contract.gd`, and `tests/test_sg_ui_9slice_contract.gd` (5 files). The post-R1 full gate and build exports were refreshed accordingly.

## Post-R1 full gate (reused)

- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- Exit code: 0
- Summary: format/lint/check passed; 456/456 tests passed; 92.4% lines (min 80%) and 83.1% branches (min 70%); Godot import exited 0; headless smoke run exited 0.
- Visual evidence: px validation/render determinism, native/zoomed contact sheets, 32 stretched 9-slice examples, baseline-vs-reworked seam sheets, disabled Grow native/8x check, and scope audit under `.conductor/evidence/phase-1/`, `.conductor/evidence/phase-2/`, `.conductor/evidence/phase-3/`, and `verification/phase-R1.md`.

## Build layers (refreshed after R1)

- Windows release export:
  - Command: `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe`
  - Exit code: 0
  - Output: `build/windows/PocketWorkshop.exe` (105,320,768 bytes, 2026-12-23T12:19:59+11:00)
- Android debug export:
  - Command: `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk`
  - Exit code: 0
  - Output: `build/android/PocketWorkshop-debug.apk` (78,691,669 bytes, 2026-12-23T12:20:38+11:00)
  - Note: Godot emitted a non-fatal `EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"` message during headless Android export; exit code remained 0 and the APK was produced.

## Summary

All configured verification layers are satisfied on the track branch after review fixes: static, typecheck, unit/contract with coverage, smoke, visual, and both build exports. Working tree remained clean of tracked changes after builds.
