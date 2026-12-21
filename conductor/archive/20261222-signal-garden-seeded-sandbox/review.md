# Review: Add seeded free-play Sandbox gardens with profile persistence

- **Track:** `20261222-signal-garden-seeded-sandbox`
- **Type:** `feature`
- **Branch:** `feat/20261222-signal-garden-seeded-sandbox`
- **Range:** `314e8ba959def2ae550e43c8ca8ff4097446787b..b147b02`
- **Date:** 2026-12-22
- **Verdict:** `PASS`

## Summary

Round 1 reviewed the large diff (24 files, 4,253 insertions, 285 deletions excluding `conductor/`) using per-phase checkpoint diffs plus a cross-phase integration check and the `conductor/tech-stack.md` sync. All four phases were verified with matching checkpoints and evidence, and non-conductor changes stayed within the plan Touches except the documented Phase 1 fixture/test updates and Godot `.uid` sidecars. Round 1 raised no Critical or High findings: two Medium findings (Sandbox header/tray overlap, empty Clear not stopping active playback) and three Low findings (Sandbox status feedback, zero-card resume preserving `last_card_id`, controller hint guards). Phase R1 resolved F1-F5 at root cause in commit `b147b02` with focused regression tests, and the round 2 delta re-review returned PASS with no new findings. Verification on the final tree passes cleanly: 385/385 tests, 95.8% line / 88.9% branch coverage, format/lint/import/smoke clean, and Windows and Android exports exit 0. Windows Sandbox screenshots were captured for PR media; the Android physical-device visual check remains covered by the documented manual exception.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | pass | Round 2 delta review and `verification/phase-R1.md` primary verification |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (385/385 tests; 95.8% lines / 88.9% branches) | `verification/phase-R1.md` primary verification on `b147b02` |
| typecheck / import | `godot --headless --path . --import` | pass | `verification/phase-R1.md` primary verification |
| smoke | `godot --headless --path . --quit-after 2` | pass | `verification/phase-R1.md` primary verification |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0; rebuilt 105,031,728 bytes) | Run in post-review verification on `b147b02` / state `d64c2ce` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0; rebuilt 78,366,544 bytes) | Run in post-review verification on `b147b02` / state `d64c2ce` |
| visual / manual | Windows Sandbox screenshots and Android device check | pass (Windows screenshots captured 640x360; Android manual exception) | `.conductor/media/20261222-signal-garden-seeded-sandbox/`; `verification/integrated.md` |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1 | `tests/test_sg_sandbox_presets.gd` | covered |
| FR-2 | P2.T1, P3.T1, R1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered (F1, F5 resolved in `b147b02`) |
| FR-3 | P2.T1, P2.T2, P3.T1, R1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered (F2, F3 resolved in `b147b02`) |
| FR-4 | P2.T1, P3.T1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-5 | P1.T2 | `tests/test_sg_sandbox_state.gd`, `tests/test_profile_schema.gd`, `tests/test_profile_store.gd` | covered |
| FR-6 | P1.T2, P3.T2 | `tests/test_profile_store.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-7 | P3.T2, R1 | `tests/test_sg_play_scene.gd` | covered (F4 resolved in `b147b02`) |
| FR-8 | P2.T2, P3.T1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-9 | P3.T1, P4.T1 | CSV/copy audit tests, `verification/phase-4.md` | covered |
| NFR-1 | P1.T1, P1.T2 | `tests/test_sg_sandbox_presets.gd`, `tests/test_sg_sandbox_state.gd` | covered |
| NFR-2 | P1.T2 | `tests/test_sg_sandbox_state.gd`, `tests/test_profile_store.gd` | covered |
| NFR-3 | P3.T1, R1 | `tests/test_sg_play_scene.gd` layout/focus/44x44 tests | covered (F1 resolved in `b147b02`) |
| NFR-4 | Full track | Full suite 385/385 | covered |
| NFR-5 | Verification gate | `verification/phase-4.md`, `verification/phase-R1.md`, `verification/integrated.md` | covered |
| NFR-6 | P1.T2, P4.T1 | `tests/test_profile_store.gd`, docs/review | covered |
| NFR-7 | P3.T1, P4.T1 | Copy/translation tests, CSV audit | covered |
| AC-1 | P1.T1 | `tests/test_sg_sandbox_presets.gd` | covered |
| AC-2 | P2.T1, P3.T1, R1 | `tests/test_sg_play_scene.gd` | covered (F1 resolved in `b147b02`) |
| AC-3 | P2.T1, P2.T2, R1 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered (F2, F3 resolved in `b147b02`) |
| AC-4 | P2.T1, P3.T1 | controller/scene isolation and seed-switch tests | covered |
| AC-5 | P1.T2 | sandbox state/schema/profile tests | covered |
| AC-6 | P1.T2, P3.T2 | profile store and scene reset/autosave tests | covered |
| AC-7 | P3.T2, R1 | scene resume tests | covered (F4 resolved in `b147b02`) |
| AC-8 | P2.T2, P3.T1 | controller/scene Sandbox playback tests | covered |
| AC-9 | P3.T1, R1 | scene layout/focus/accessibility tests | covered (F1 resolved in `b147b02`) |
| AC-10 | P3.T1, P4.T1 | copy audit, README/CHANGELOG, docs sync | covered |
| AC-11 | Integrated verification | `verification/integrated.md`, phase/R1 gates, Windows/Android builds, screenshots | covered |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 - Sandbox header overlaps the tray by 14px** — **Resolved in `b147b02`.**
  - **File:** `games/signal_garden/ui/play_scene.gd`
  - **What:** In Sandbox, `HeaderPanel` expanded vertically to 118px and overlapped `TrayPanel` by 14px because `ConstraintRow` kept its 20px minimum height while its child icons and labels were hidden.
  - **Why:** Showing the 44x44 Previous/Next seed buttons raised `HeaderTopRow` to 44px; combined with `GoalLabel` 40px minimum and `ConstraintRow` 20px minimum, the panel minimum height became 118px.
  - **Fix:** `ConstraintRow` is stored as `_constraint_row` and hidden when neither constraint is relevant (`_constraint_row.visible = show_keep or show_max`), reducing the Sandbox header minimum height below the 104px available above the tray.
  - **Requirement:** FR-2
  - **Test gap closed:** `tests/test_sg_play_scene.gd::test_sandbox_header_clears_tray_for_all_seeds` asserts hidden ConstraintRow/labels, header size <=104px and header bottom <= tray top across all four seeds.
- **F2 - Empty Clear does not stop active or paused Sandbox playback** — **Resolved in `b147b02`.**
  - **File:** `games/signal_garden/ui/play_controller.gd`
  - **What:** `clear_sandbox()` returned early on an empty tile set without stopping active or paused Sandbox playback.
  - **Why:** Even Blank with zero placed tiles can run 2 ticks; pressing Clear during that run or while paused left status PLAYING/PAUSED and the scene timer restarted.
  - **Fix:** `clear_sandbox()` stops active/paused Sandbox playback when the tile set is empty, then records and returns a gentle `RESET_UNCHANGED` no-op with no undo push or `sandbox_changed` emission.
  - **Requirement:** FR-3
  - **Test gap closed:** `tests/test_sg_play_controller.gd::test_sandbox_empty_clear_stops_active_and_paused_playback_gently` covers PLAYING and PAUSED empty Clear.

### Low

- **F3 - Sandbox action feedback status messages are suppressed** — **Resolved in `b147b02`.**
  - **File:** `games/signal_garden/ui/play_scene.gd`
  - **What:** `_refresh_status()` and `status_text_full()` suppressed all `last_result.message_key` feedback in Sandbox.
  - **Why:** The guard avoided Cards result leakage but also hid valid Sandbox feedback, leaving "Ready when you are." even when gentle feedback is expected.
  - **Fix:** `SgPlayController` tracks `_sandbox_last_result` separately, routes `_record()` and `last_result()` by active tab, resets the entered tab's result on tab switch, and the scene suppression was removed. Existing gentle keys (`RESET_UNCHANGED`, `INVALID_TAB`, etc.) are reused; no CSV change was needed.
  - **Requirement:** FR-3
  - **Test gap closed:** controller `test_last_result_routes_per_tab_without_stale_cross_tab_leakage` and scene `test_sandbox_feedback_shows_gentle_noops_without_cross_tab_stale_status`.
- **F4 - Zero-card Sandbox launch clobbers saved `last_card_id`** — **Resolved in `b147b02`.**
  - **File:** `games/signal_garden/ui/play_scene.gd`
  - **What:** Launching with `last_mode="sandbox"` and zero valid cards wrote `last_card_id=""`.
  - **Why:** `controller.current_card()` was null, so `_persist_last_active()` wiped a valid saved card id.
  - **Fix:** `_persist_last_active()` keeps `str(store.get_last_card_id())` when on Sandbox with no current card.
  - **Requirement:** FR-7
  - **Test gap closed:** `tests/test_sg_play_scene.gd::test_zero_card_sandbox_resume_preserves_last_card_id`.
- **F5 - Controller hint API is not guarded in Sandbox** — **Resolved in `b147b02`.**
  - **File:** `games/signal_garden/ui/play_controller.gd`
  - **What:** `toggle_hint()` and `hint_available()` did not guard against Sandbox mode.
  - **Why:** The scene hid the hint button and ignored shortcuts in Sandbox, but direct controller callers could still open `_hint_open` and report `hint_available() == true`.
  - **Fix:** `hint_available()` returns false in Sandbox and `toggle_hint()` returns the gentle `INVALID_TAB` result without changing state.
  - **Requirement:** FR-2
  - **Test gap closed:** `tests/test_sg_play_controller.gd::test_hint_api_is_unavailable_and_gentle_in_sandbox`.

## Overrides

- none

## Plan compliance

All four phases and Phase R1 are verified with Results, Checkpoints, and Evidence. Every task/subtask is checked and implemented. Non-conductor changes are within the union of plan Touches except the documented Phase 1 `tests/test_garden_shed_page.gd` / `tests/test_sg_play_scene.gd` fixture assertions and Godot `.uid` sidecars.

## Out of scope

- Pre-existing issues not introduced by this track are recorded in Debt.
- Optional copy polish and pre-existing minor tab-state nuance noted by the round 2 reviewer are recorded in Debt, not treated as blocking findings.

## Debt

- Pre-existing 8-tile `TrayPanel` horizontal overflow (376px panel, 8 slots + gaps exceed content width; reaches x=644, 4px past 640px viewport). Not introduced by this diff; track as UI polish follow-up.
- Unused legacy placeholder keys `SG_LABEL_SANDBOX_TITLE` / `SG_LABEL_SANDBOX_BODY` and constants remain after removing the placeholder panel; optional cleanup.
- Pre-existing `ProfileStore._commit_candidate` writes to disk even when serialized data is unchanged; redundant launch write exists with zero signal emissions.
- Optional copy polish: empty Clear in Sandbox reuses `SG_RESULT_RESET_UNCHANGED` ("The garden is already in its starting layout."), which is gentle and avoids CSV changes in R1, though slightly imprecise for seeded plots whose starting layout has starter tiles.
- Pre-existing minor state nuance: `select_tab(Tab.SANDBOX)` calls `_stop_cards_playback()`, which does not clear `_hint_open` if a Cards hint overlay was open when switching tabs.
- Android physical-device visual check remains covered by the documented manual exception when an emulator/device is unavailable.

## Doc sync

`none` - Phase R1 touched no README, CHANGELOG, CSV, or compiled translation files. Phase 4 docs (`README.md`, `CHANGELOG.md`) and the primary pre-review `conductor/tech-stack.md` sync (`a33645a`) remain valid; no post-review documentation changes were required.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 2 | 3 | 5 |
| 2 | PASS | 0 | 0 | 0 | 0 | 0 |
