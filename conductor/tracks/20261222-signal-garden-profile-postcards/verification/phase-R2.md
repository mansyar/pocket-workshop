# Phase R2 Verification - Review fixes F8

- **Track:** 20261222-signal-garden-profile-postcards - Add versioned profile save, resume, settings, and Postcards collection
- **Phase:** R2 - Review Fixes (trivial-fix fast path)
- **Date:** 2026-12-22
- **Branch:** feat/20261222-signal-garden-profile-postcards
- **Base commit (phase):** dea33bcc170423a196846dcb25b9bfa7c9b28a0c
- **Result:** verified

## Findings Resolved

| Finding | Fix | Regression test |
| --- | --- | --- |
| F8 (Low) - Sandbox resume transiently persisted `last_mode = "cards"` and wrote the profile twice before restoring Sandbox | `_restore_profile_position_once()` now wraps card/tab selection in `_profile_restoring = true`; `_persist_last_active()` returns early while restoring, then the restore persists once at the end. | `tests/test_sg_play_scene.gd::test_resume_restores_last_valid_mode_and_card_with_fallback_and_fresh_boards` now watches `ProfileStore.progress_changed` during Sandbox resume and asserts zero transient progress writes while preserving `fixture_02_channels` and `sandbox` mode. |

## Commands

- `gd-tools format` - exit 0 (formatted 1 file)
- `gd-tools check --skip-test` - exit 0 (format/lint clean)
- `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` - exit 0 (339/339 passed, 96.1% lines / 89.0% branches)
- `godot --headless --path . --import` - exit 0
- `godot --headless --path . --quit-after 2` - exit 0
- `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` - exit 0 (105,009,032 bytes)
- `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` - exit 0 (78,344,362 bytes; benign `EditorSettings` shutdown_adb_on_exit message)

## Result

F8 is resolved at root cause with a targeted regression assertion. All gates pass on the fixed tree.
