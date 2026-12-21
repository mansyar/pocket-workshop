# Review: Add seeded free-play Sandbox gardens with profile persistence

- **Track:** `20261222-signal-garden-seeded-sandbox`
- **Type:** `feature`
- **Branch:** `feat/20261222-signal-garden-seeded-sandbox`
- **Range:** `314e8ba959def2ae550e43c8ca8ff4097446787b..a33645adb1dd763d32022f54ea5527adaef02229`
- **Date:** 2026-12-22
- **Verdict:** `PASS WITH FINDINGS`

## Summary

Round 1 reviewed the large diff (24 files, 4,253 insertions, 285 deletions excluding `conductor/`) using per-phase checkpoint diffs plus a cross-phase integration check and the `conductor/tech-stack.md` sync. All four phases are verified with matching checkpoints and evidence, and all non-conductor changes stay within the plan Touches except the documented Phase 1 fixture/test updates and Godot `.uid` sidecars. No Critical or High findings were raised. Two Medium findings affect Sandbox scene/controller edge behavior (header/tray overlap in Sandbox; empty Clear not stopping active playback), and three Low findings cover Sandbox status feedback, zero-card resume preserving `last_card_id`, and controller hint guards. Findings F1-F5 are fixable in a Review Fixes phase.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | pass | Reused from `verification/integrated.md` (`443dcc7`, Phase 4 primary at `3b53447`) |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (379/379 tests; 95.8% lines / 88.8% branches) | Reused from `verification/integrated.md` |
| typecheck / import | `godot --headless --path . --import` | pass | Reused from `verification/integrated.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass | Reused from `verification/integrated.md` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0; 105,031,424 bytes) | Run in integrated verification on `72c4ec8` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0; 78,366,300 bytes) | Run in integrated verification on `72c4ec8` |
| visual / manual | Windows Sandbox screenshots and Android device check | pending | PR media capture before PR; Android covered by documented manual exception when unavailable |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1 | `tests/test_sg_sandbox_presets.gd` | covered |
| FR-2 | P2.T1, P3.T1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | partial (F1, F5) |
| FR-3 | P2.T1, P2.T2, P3.T1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | partial (F2, F3) |
| FR-4 | P2.T1, P3.T1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-5 | P1.T2 | `tests/test_sg_sandbox_state.gd`, `tests/test_profile_schema.gd`, `tests/test_profile_store.gd` | covered |
| FR-6 | P1.T2, P3.T2 | `tests/test_profile_store.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-7 | P3.T2 | `tests/test_sg_play_scene.gd` | partial (F4) |
| FR-8 | P2.T2, P3.T1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-9 | P3.T1, P4.T1 | CSV/copy audit tests, `verification/phase-4.md` | covered |
| NFR-1 | P1.T1, P1.T2 | `tests/test_sg_sandbox_presets.gd`, `tests/test_sg_sandbox_state.gd` | covered |
| NFR-2 | P1.T2 | `tests/test_sg_sandbox_state.gd`, `tests/test_profile_store.gd` | covered |
| NFR-3 | P3.T1 | `tests/test_sg_play_scene.gd` layout/focus/44x44 tests | partial (F1) |
| NFR-4 | Full track | Full suite 379/379 | covered |
| NFR-5 | Verification gate | `verification/phase-4.md`, `verification/integrated.md` | covered |
| NFR-6 | P1.T2, P4.T1 | `tests/test_profile_store.gd`, docs/review | covered |
| NFR-7 | P3.T1, P4.T1 | Copy/translation tests, CSV audit | covered |
| AC-1 | P1.T1 | `tests/test_sg_sandbox_presets.gd` | covered |
| AC-2 | P2.T1, P3.T1 | `tests/test_sg_play_scene.gd` | partial (F1) |
| AC-3 | P2.T1, P2.T2 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | partial (F2, F3) |
| AC-4 | P2.T1, P3.T1 | controller/scene isolation and seed-switch tests | covered |
| AC-5 | P1.T2 | sandbox state/schema/profile tests | covered |
| AC-6 | P1.T2, P3.T2 | profile store and scene reset/autosave tests | covered |
| AC-7 | P3.T2 | scene resume tests | partial (F4) |
| AC-8 | P2.T2, P3.T1 | controller/scene Sandbox playback tests | covered |
| AC-9 | P3.T1 | scene layout/focus/accessibility tests | partial (F1) |
| AC-10 | P3.T1, P4.T1 | copy audit, README/CHANGELOG, docs sync | covered |
| AC-11 | Integrated verification | `verification/integrated.md`; PR media pending | covered (headless/build; media pending) |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 - Sandbox header overlaps the tray by 14px**
  - **File:** `games/signal_garden/ui/play_scene.gd:907`
  - **What:** In Sandbox, `HeaderPanel` expands vertically to 118px and overlaps `TrayPanel` by 14px because `ConstraintRow` keeps its 20px minimum height while its child icons and labels are hidden.
  - **Why:** `HeaderPanel` sits at y=72 with size `(376, 104)` (bottom y=176, matching `TrayPanel` top y=176) and vertical margins 6+8=14px. Showing the 44x44 Previous/Next seed buttons raises `HeaderTopRow` to 44px; combined with `GoalLabel` 40px minimum and `ConstraintRow` 20px minimum, the panel minimum height becomes 118px and overlaps the tray.
  - **Fix:** Store `ConstraintRow` as a field (e.g., `_constraint_row`) and hide it when neither constraint is relevant (`_constraint_row.visible = show_keep or show_max`), reducing the Sandbox header minimum height to 98px.
  - **Requirement:** FR-2
  - **Test gap:** Assert `HeaderPanel` bottom <= `TrayPanel` top in Sandbox across the four seeds.
- **F2 - Empty Clear does not stop active or paused Sandbox playback**
  - **File:** `games/signal_garden/ui/play_controller.gd:637`
  - **What:** `clear_sandbox()` returns early on an empty tile set without stopping active or paused Sandbox playback.
  - **Why:** Even Blank with zero placed tiles can run 2 ticks; pressing Clear during that run or while paused stops the scene timer and clears transients, but `clear_sandbox()` returns `_ok()` leaving status PLAYING/PAUSED, and `refresh_view()` restarts the timer.
  - **Fix:** Before returning `_ok()` in the `cells.is_empty()` branch, call `_stop_sandbox_playback()` when status is not IDLE (no undo push or `sandbox_changed` emission).
  - **Requirement:** FR-3
  - **Test gap:** Test empty Clear while Sandbox playback is PLAYING and PAUSED.

### Low

- **F3 - Sandbox action feedback status messages are suppressed**
  - **File:** `games/signal_garden/ui/play_scene.gd:1063`
  - **What:** `_refresh_status()` and `status_text_full()` suppress all `last_result.message_key` feedback in Sandbox.
  - **Why:** The guard avoids Cards result leakage but also hides valid Sandbox feedback (blocked/fixture taps, edits while playing, empty Undo/Clear), leaving "Ready when you are." even when gentle feedback is expected.
  - **Fix:** Track a separate `_sandbox_last_result`, expose the active tab's result from `last_result()`, and remove the Sandbox suppression in status refresh; optionally give empty Clear a gentle message key.
  - **Requirement:** FR-3
  - **Test gap:** Assert gentle Sandbox feedback on no-op/rejected actions.
- **F4 - Zero-card Sandbox launch clobbers saved `last_card_id`**
  - **File:** `games/signal_garden/ui/play_scene.gd:237`
  - **What:** Launching with `last_mode="sandbox"` and zero valid cards calls `_persist_last_active()`, writing `last_card_id=""`.
  - **Why:** `controller.current_card()` is null, so `_persist_last_active()` wipes a valid saved card id even though Sandbox itself loads cleanly without cards.
  - **Fix:** In `_persist_last_active()`, when on Sandbox with no current card, keep `str(store.get_last_card_id())` instead of writing empty.
  - **Requirement:** FR-7
  - **Test gap:** Boot with zero cards and saved `last_mode="sandbox"`, `last_card_id` set; assert card id is preserved.
- **F5 - Controller hint API is not guarded in Sandbox**
  - **File:** `games/signal_garden/ui/play_controller.gd:1410`
  - **What:** `toggle_hint()` and `hint_available()` do not guard against Sandbox mode.
  - **Why:** The scene hides the hint button and ignores shortcuts in Sandbox, but direct controller callers can still open `_hint_open` and report `hint_available() == true`.
  - **Fix:** Return false from `hint_available()` and fail/no-op `toggle_hint()` when `is_sandbox_tab()` is true.
  - **Requirement:** FR-2
  - **Test gap:** Assert `hint_available()` false and `toggle_hint()` inactive on Tab.SANDBOX.

## Overrides

- none

## Plan compliance

All four phases are verified with Results, Checkpoints, and Evidence. Every task/subtask is checked and implemented. Phase R1 has been appended to resolve F1-F5. Non-conductor changes are within the union of plan Touches except the documented Phase 1 `tests/test_garden_shed_page.gd` / `tests/test_sg_play_scene.gd` fixture assertions and Godot `.uid` sidecars.

## Out of scope

- Visual PR screenshots (Windows) and Android physical-device manual exception remain pending before PR upload.
- Pre-existing issues not introduced by this track are recorded in Debt.

## Debt

- Pre-existing 8-tile `TrayPanel` horizontal overflow (376px panel, 8 slots + gaps exceed content width; reaches x=644, 4px past 640px viewport). Not introduced by this diff; track as UI polish follow-up.
- Unused legacy placeholder keys `SG_LABEL_SANDBOX_TITLE` / `SG_LABEL_SANDBOX_BODY` and constants remain after removing the placeholder panel; optional cleanup.
- Pre-existing `ProfileStore._commit_candidate` writes to disk even when serialized data is unchanged; redundant launch write exists with zero signal emissions.
- Visual PR media capture pending; Android physical-device check covered by documented manual exception when unavailable.

## Doc sync

`pending` - post-review sync will confirm docs and set status.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 2 | 3 | 0 |
