# Phase R1 Verification — Review fixes for seeded Sandbox play

- **Track:** `20261222-signal-garden-seeded-sandbox` — Add seeded free-play Sandbox gardens with profile persistence
- **Phase:** R1 — Review fixes
- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-seeded-sandbox`
- **Phase base:** `8db8f304460a6b2f55699ab561c96e239fbabc19`
- **Head commit:** `3dbc9ef465d847a7edfda3bad02375e5c8469ce9`
- **Result:** **verified**

## Tasks and commits

| Task | Commit | Summary |
|------|--------|---------|
| R1 | `3dbc9ef` | `fix(sg): address R1 review findings in sandbox play` — fixes F1–F5 with focused regression tests in `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/play_controller.gd`, `tests/test_sg_play_controller.gd`, and `tests/test_sg_play_scene.gd`. |

This evidence file is left uncommitted for the primary state commit. No CSV, compiled translation, or other Conductor files were changed.

## Findings resolved

| Finding | Root-cause fix | Regression coverage |
|---------|----------------|---------------------|
| F1 (Medium) | Stored the header `ConstraintRow` as `_constraint_row` and set `_constraint_row.visible = show_keep or show_max` in `_refresh_header()`, so the HBoxContainer no longer reserves its 20px minimum height in Sandbox. | `test_sandbox_header_clears_tray_for_all_seeds` asserts `ConstraintRow` is hidden, `HeaderPanel` height is ≤ 104px, and `HeaderPanel` bottom is ≤ `TrayPanel` top for all four seeds. |
| F2 (Medium) | `clear_sandbox()` now stops active or paused Sandbox playback before returning a gentle no-op result when no tiles are placed, and records `RESET_UNCHANGED` instead of a bare `OK`; no undo snapshot or `sandbox_changed` emission is produced. | `test_sandbox_empty_clear_stops_active_and_paused_playback_gently` covers PLAYING and PAUSED empty Clear (gentle `RESET_UNCHANGED`, idle playback, no undo/emission, gentle message key). Existing empty-Clear expectations updated to `RESET_UNCHANGED`. |
| F3 (Low) | `SgPlayController` tracks `_sandbox_last_result` separately from `_last_result`; `_record()` routes per active tab and `last_result()` returns the active tab's result, isolating Cards and Sandbox feedback. Removed the `not controller.is_sandbox_tab()` suppression in `play_scene.gd` `_refresh_status()` and `status_text_full()`. Reused existing `RESET_UNCHANGED` and gentle result keys, so no CSV/translation edit was needed. | `test_last_result_routes_per_tab_without_stale_cross_tab_leakage` verifies Sandbox no-op/rejection feedback and no stale cross-tab leakage; `test_sandbox_feedback_shows_gentle_noops_without_cross_tab_stale_status` verifies scene status text and full status text. Existing Sandbox status expectation after empty Clear updated to `SG_RESULT_RESET_UNCHANGED`. |
| F4 (Low) | `_persist_last_active()` preserves `store.get_last_card_id()` when leaving Sandbox with no current card (zero-card library) instead of writing an empty `last_card_id`. | `test_zero_card_sandbox_resume_preserves_last_card_id` boots with zero cards and saved `last_mode="sandbox"` plus `last_card_id="fixture_02_channels"`, asserting the saved id is preserved. |
| F5 (Low) | `hint_available()` returns false in Sandbox; `toggle_hint()` returns the gentle existing `INVALID_TAB` result with no state change in Sandbox. Cards hint behavior is unchanged. | `test_hint_api_is_unavailable_and_gentle_in_sandbox` asserts Sandbox hint unavailable/gentle/inactive with last result recorded, and Cards hint still opens after returning. |

## Verification commands

| Layer | Command | Exit | Summary |
|-------|---------|------|---------|
| Format + lint | `gd-tools check --skip-test` | 0 | Format passed (1 file already formatted on final edit run); lint passed; no lint issues; test skipped |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 385 total, 385 passed, 0 failed, 0 skipped in 8.63s; 95.8% line coverage (min 80%), 88.9% branch coverage (min 70%) |
| Import | `godot --headless --path . --import` | 0 | Clean headless import |
| Smoke | `godot --headless --path . --quit-after 2` | 0 | Clean 2-frame headless boot and exit |
| Full gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | All layers passed synchronously in the foreground on the final tree |

Run artifact: `.gd-tools/artifacts/c921a622c9df41ab970a3e6694cdce8f/artifacts.json`.

## Copy audit

- No CSV or translation changes were made in Phase R1. All feedback uses existing keys (`SG_RESULT_RESET_UNCHANGED`, `SG_RESULT_FIXTURE_CELL`, `SG_RESULT_NO_TRAY_SELECTION`, `SG_RESULT_INVALID_TAB`) that already pass the existing copy audit and translation resolution tests.

## Deviations

| File | Reason |
|------|--------|
| — | None. Only the four source/test Touches files and this uncommitted evidence file were changed. Review text suggested a header height of ≤ 98px; the brief's acceptance threshold is ≤ 104px, which is what the regression test asserts alongside clearing TrayPanel. No CSV/translation edits were required. |

## Notes

- The full gate ran synchronously in the foreground after the final test correction and before committing; the committed tree matches the verified tree.
- `godot --headless --path . --import` and `godot --headless --path . --quit-after 2` each exited 0 with no script/import/layout errors.
- Retry note: the first verification run exposed two test-expectation issues (Cards rejection used a non-fixture cell; existing empty-Clear status assertion still expected Ready), both corrected before the final passing full gate.

## Primary verification

- **Date:** 2026-12-22
- **Phase base:** `8db8f304460a6b2f55699ab561c96e239fbabc19`
- **Head verified:** `3dbc9ef465d847a7edfda3bad02375e5c8469ce9`
- **Guard:** `phase_guard.py --track 20261222-signal-garden-seeded-sandbox --phase R1 --reported-commits 3dbc9ef` → `ok: true`; working tree clean (only evidence file untracked), only the four Touches source/test files changed, no state or secret violations, no outside-touches files, evidence exists, `can_squash: true`.
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Exit codes:** check `0`, test `0`, import `0`, smoke `0`.
- **Result:** PASS — format/lint clean, 385/385 tests passed in 8.24s, 95.8% line coverage (min 80%), 88.9% branch coverage (min 70%), clean headless import and smoke boot. No blockers.

