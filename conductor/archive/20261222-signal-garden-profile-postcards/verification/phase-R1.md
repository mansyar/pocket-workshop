# Phase R1 Verification — Review fixes F1–F6

- **Track:** 20261222-signal-garden-profile-postcards — Add versioned profile save, resume, settings, and Postcards collection
- **Phase:** R1 — Review Fixes
- **Date:** 2026-12-22
- **Branch:** feat/20261222-signal-garden-profile-postcards
- **Base commit (phase):** 0ed078087d16326c5a4a45e73a283218024024f9
- **Head commit (code):** 741c799566565c2bc0d98af85cc1fd51a4c287bd
- **Result:** verified

## Findings Resolved

| Finding | Fix | Regression test |
| --- | --- | --- |
| F1 (High) — ProfileStore accessibility settings never reach `SgPlayController`/`SgBoardView` | `play_scene.gd` now connects to `ProfileStore.settings_changed` in `_ready()` with a guard flag and disconnects in `_exit_tree()`, without duplicate connections across `initialize_for_paths()` rebuilds or reloads. `_sync_accessibility_settings()` copies `is_reduced_motion()` / `is_signal_labels_enabled()` to `controller.set_reduced_motion(...)` / `controller.set_signal_labels(...)`, pushes them to `_board_view`, and runs at startup, after `initialize_for_paths()`, and live via `_on_store_settings_changed()` which also calls `refresh_view()` so the render snapshot updates immediately. | `tests/test_sg_play_scene.gd::test_accessibility_settings_sync_live_from_shed_and_store_and_on_reload` (toggles Garden Shed Reduced Motion and Signal Labels controls, ProfileStore setters with Shed closed, single connection across rebuild, disconnect on tree exit, and persisted flags on a freshly loaded scene). |
| F2 (Medium) — Sandbox resume skipped saved `last_card_id` and `select_tab(SANDBOX)` persisted Card 1 over it | `_restore_profile_position_once()` now always resolves and selects the saved `last_card_id` first (falling back to index 0 for missing/unknown ids) and only then switches to `SANDBOX` when `last_mode == "sandbox"`, so the restored card id stays persisted. | `tests/test_sg_play_scene.gd::test_resume_restores_last_valid_mode_and_card_with_fallback_and_fresh_boards` strengthened to assert sandbox resume keeps `fixture_02_channels` in both the controller and `store.get_last_card_id()`, plus unknown-id sandbox fallback to `fixture_01_valve`. |
| F3 (Medium) — Esc/Android Back did nothing on the error overlay when Continue was disabled | `handle_back_request()` now returns from the error-overlay branch only when Continue is enabled and handled; when Continue is disabled it falls through to `_open_garden_shed()` so Garden Shed remains reachable. | `tests/test_sg_play_scene.gd::test_error_overlay_disabled_continue_opens_garden_shed_on_esc_and_back` (runtime Esc and `NOTIFICATION_WM_GO_BACK_REQUEST` with Continue disabled, plus helper Esc precedence). |
| F4 (Medium) — `_dispatch_keyboard_shortcut_for_test()` checked error overlay before `KEY_ESCAPE` | Reordered the test helper so `KEY_ESCAPE` calls `handle_back_request()` before the `_error_overlay.visible` guard, matching `_unhandled_key_input()` precedence. | `tests/test_sg_play_scene.gd::test_escape_with_visible_error_overlay_continues_when_enabled_and_skips_shortcuts` (helper and runtime Esc continue from visible error overlay; Space remains blocked) and the disabled-continue Esc helper assertion above. |
| F5 (Low) — Reset confirmed from Sandbox could leave focus on a hidden Sandbox control | `_on_reset_confirmed()` now calls `_ensure_visible_focus_after_reset()` after `refresh_view()`; if the focus owner is null or not visible in tree it focuses the visible Cards tab. | `tests/test_sg_play_scene.gd::test_reset_confirmed_from_sandbox_restores_focus_to_visible_cards_control` (resets from Sandbox with ReturnToCardsButton focused, asserts Card 1, Cards mode, and a visible Cards-mode focus owner). |
| F6 (Low) — Unused `_loaded_card_paths` field and assignment loop | Removed the unused `_loaded_card_paths` field and its clear/append loop from `initialize_for_paths()`. | Covered by the full play-scene suite (`gd-tools test tests/test_sg_play_scene.gd`, 32/32 passing) and full gate. |

**F7 (Low, deferred):** Icon-only Garden Shed/Postcards button icon reuse remains deferred to RM-7 art. No icons or art assets were changed in this phase.

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Verification (format/lint) | `gd-tools check --skip-test` (first link of the exact chain) | 0 | No lint issues; format passed; lint passed; tests skipped. |
| Verification (tests/coverage) | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (second link) | 0 | 339/339 tests passed in 7.16s; coverage 96.1% lines / 89.0% branches (thresholds 80% / 70%); 4 new R1 regression tests (335 → 339 total). |
| Verification (import) | `godot --headless --path . --import` (third link) | 0 | Headless Godot 4.8 import completed cleanly. |
| Verification (smoke boot) | `godot --headless --path . --quit-after 2` (fourth link) | 0 | Main scene booted headlessly for two frames and quit cleanly with no script errors. |
| Verification (exact chain) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | Full chain passed synchronously in the foreground on the final committed tree (run artifact `.gd-tools/artifacts/e239e238fc894badbc16560bbe27afa8/artifacts.json`, gitignored). |
| Targeted regression (final tree) | `gd-tools test tests/test_sg_play_scene.gd` | 0 | 32/32 tests passed in 2.67s. |
| Targeted regression (T1 intermediate) | `gd-tools test tests/test_sg_play_scene.gd` | 0 | 30/30 tests passed in 2.60s on the T1-only tree before the second commit. |

Coverage detail: 96.1% line coverage (threshold 80%) and 89.0% branch coverage (threshold 70%), unchanged from Phase 3 baseline; all 339 tests pass. No new code in `play_scene.gd` is reported uncovered beyond existing uncovered UI paths.

## Changed Files

- `games/signal_garden/ui/play_scene.gd`
- `tests/test_sg_play_scene.gd`
- `conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-R1.md` (this evidence file, left uncommitted for the primary state commit)

## Deviations

| File | Reason |
| --- | --- |
| `games/signal_garden/ui/play_scene.gd` | F6 (`_loaded_card_paths` removal) is grouped in the first commit `8292d9c` together with the T1 edits because both commits touch the same files; final behavior is identical to the brief specification. |
| `tests/test_sg_play_scene.gd` | The helper Esc assertion for the disabled error overlay is part of the F4/T2 test commit `741c799`, while the F3 runtime Esc/Back regression is in `8292d9c`. |

No files outside the phase Touches were changed. No opportunistic refactors were made; F7 icons/art were intentionally untouched.

## Notes

- Commits:
  - `8292d9c` — `fix(signal-garden): wire profile accessibility and resume/back review fixes` (R1.T1: F1, F2, F3, plus F6 field cleanup).
  - `741c799` — `fix(signal-garden): align Esc test precedence and reset focus` (R1.T2: F4, F5, and helper Esc assertion).
- ProfileStore isolation in tests (`TEST_PROFILE_PATH`) and headless safety via `_store_node()` / `is_inside_tree()` are preserved; scene settings connections are made in `_ready()` and cleaned up in `_exit_tree()`.
- `gd-tools test tests/test_sg_play_scene.gd` confirmed 32/32 passing on the final tree and 30/30 on the T1-only intermediate tree.

## Primary verification

- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-profile-postcards`
- **Base:** `0ed078087d16326c5a4a45e73a283218024024f9`
- **Head:** `741c799566565c2bc0d98af85cc1fd51a4c287bd`
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Exit code:** 0
- **Result:** PASS — format/lint clean; 339/339 tests passed in 7.21s; coverage 96.1% lines / 89.0% branches; headless import and smoke clean. Guard confirmed clean tree, no state/secret violations, changes only in `games/signal_garden/ui/play_scene.gd` and `tests/test_sg_play_scene.gd`, evidence present, squash eligible for `8292d9c`, `741c799`.
