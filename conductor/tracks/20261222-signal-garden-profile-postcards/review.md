# Review: Add versioned profile save, resume, settings, and Postcards collection

- **Track:** `20261222-signal-garden-profile-postcards`
- **Type:** `feature`
- **Branch:** `feat/20261222-signal-garden-profile-postcards`
- **Range:** `6ef9d5b9ea17c3b139930350b7e7f409d0332632..049a817`
- **Date:** `2026-12-22T03:32:00+11:00`
- **Verdict:** `BLOCK`

## Summary

Round 1 found one blocking High defect: `SgPlayScene` never loads or subscribes to `ProfileStore`'s Reduced Motion and Signal Labels settings, so toggling accessibility controls in the Garden Shed persists to `user://profile.json` but never applies to `SgPlayController` or `SgBoardView` at runtime or on restart. Three Medium findings cover Sandbox resume clobbering `last_card_id`, an Esc/Back dead-end on the unrecoverable error overlay, and a test helper ordering mismatch that masks that dead-end. Three Low findings cover a Sandbox reset focus edge case, an unused field, and icon-only nav button icon reuse (deferred to RM-7 art). All configured headless checks and both platform exports pass via integrated verification freshness reuse; visual/manual capture remains pending.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | pass | Reused via `verification/integrated.md` freshness rule (no non-conductor changes since `e433322`): exit 0, format/lint clean |
| typecheck / import | `godot --headless --path . --import` | pass | Reused via `verification/integrated.md`: exit 0 |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | Reused via `verification/integrated.md`: 335/335 tests, 96.1% lines / 89.0% branches |
| smoke | `godot --headless --path . --quit-after 2` | pass | Reused via `verification/integrated.md`: exit 0 |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass | `verification/integrated.md` on `71f5bde`: exit 0 |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass | `verification/integrated.md` on `71f5bde`: exit 0 |
| visual / manual | Windows screenshots / Android device | pending | Headless UI contract tests cover layouts/focus/StatusRow; Windows screenshots pending before PR media upload; Android physical-device check covered by documented manual exception when unavailable |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | `common/core/profile_schema.gd`, `games/signal_garden/core/sg_profile_state.gd` (P1) | `tests/test_profile_schema.gd`, `tests/test_sg_profile_state.gd`, fixtures | covered |
| FR-2 | `common/core/profile_schema.gd:90`, `autoload/profile_store.gd:50` (P1) | `tests/test_profile_schema.gd`, `tests/test_profile_store.gd` | covered |
| FR-3 | `autoload/profile_store.gd`, `project.godot` (P1) | `tests/test_profile_store.gd` | covered |
| FR-4 | `games/signal_garden/ui/garden_shed_page.gd`, `play_scene.gd` (P2/P3) | `tests/test_garden_shed_page.gd`, `tests/test_sg_play_scene.gd`; partially blocked by F1 and F3 | partial |
| FR-5 | `default_bus_layout.tres`, `autoload/audio_director.gd`, `autoload/display_adapter.gd` (P2) | `tests/test_audio_director.gd`, `tests/test_display_shortcuts.gd` | covered |
| FR-6 | `play_controller.gd:959`, `play_scene.gd:188` (P3) | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-7 | `play_scene.gd:202` (P3) | `tests/test_sg_play_scene.gd:1828`; partial due to F2 | partial |
| FR-8 | `postcards_page.gd`, `postcard_illustration.gd` (P3) | `tests/test_sg_postcards_page.gd`, `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-9 | `garden_shed_page.gd:399`, `play_scene.gd:1661` (P2/P3) | `tests/test_garden_shed_page.gd:492`, `tests/test_sg_play_scene.gd:1954`; minor focus edge F5 | covered |
| FR-10 | `play_scene.gd:1029`, `play_controller.gd:459`, dedicated Shed/Postcards scripts (P3) | `tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`; minor test parity note F4 | covered |
| FR-11 | `common/i18n/sg_strings.csv`, compiled translation, `README.md`, `CHANGELOG.md` (P2-P4) | `verification/phase-4.md` copy audit; product docs untouched | covered |
| NFR-1 | `profile_schema.gd`, `sg_profile_state.gd` (P1) | purity tests in Phase 1 suites | covered |
| NFR-2 | `profile_store.gd:235`, `profile_schema.gd:127` (P1) | round-trip/backup/save-failure tests | covered |
| NFR-3 | `audio_director.gd`, `display_adapter.gd`, `garden_shed_page.gd` (P2) | audio/display live tests; partial because F1 accessibility settings do not apply live | partial |
| NFR-4 | `garden_shed_page.gd`, `postcards_page.gd`, `play_scene.gd` (P2/P3) | custom theme/targets/focus tests; partial due to F3 and F7 | partial |
| NFR-5 | all phases | 335/335 tests; 96.1% lines / 89.0% branches | covered |
| NFR-6 | `profile_store.gd:17` (local `user://` only) | zero network/secrets; reset keeps settings | covered |
| NFR-7 | `display_adapter.gd`, `play_scene.gd` (P2/P3) | Windows/Android exports exit 0; all tests within timeout | covered |
| NFR-8 | `sg_strings.csv` + compiled translation (P2/P3) | Phase 4 copy audit; 29/29 RM-5 keys resolve | covered |
| AC-1 | P1 (`9a8c075`) | `tests/test_profile_schema.gd`, `tests/test_profile_store.gd` | covered |
| AC-2 | P1 | `tests/test_profile_schema.gd`, `tests/test_profile_store.gd`, fixtures | covered |
| AC-3 | P1 | `tests/test_profile_store.gd` | covered |
| AC-4 | P2/P3 (`d7a88c3`, `65ad942`) | `tests/test_garden_shed_page.gd`, `tests/test_sg_play_scene.gd`; blocked by F1 and F3 | partial |
| AC-5 | P2 | `tests/test_audio_director.gd`, `tests/test_display_shortcuts.gd` | covered |
| AC-6 | P3 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| AC-7 | P3 | `tests/test_sg_play_scene.gd:1828`; partial due to F2 | partial |
| AC-8 | P3 | `tests/test_sg_postcards_page.gd`, `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_play_scene.gd` | covered |
| AC-9 | P3 | `tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`; minor F4 | covered |
| AC-10 | P4 (`7fbfc0b`) | Phase 4 copy audit, README/CHANGELOG diff, product docs untouched | covered |
| AC-11 | integrated verification (`71f5bde`) | headless gates + Windows/Android exports exit 0; visual capture pending | covered |

## Findings

### Critical

- none

### High

- **F1 - Accessibility settings are never applied to gameplay**
  - **File:** `games/signal_garden/ui/play_scene.gd:939`
  - **What:** `SgPlayScene` never loads `ProfileStore.is_reduced_motion()` or `ProfileStore.is_signal_labels_enabled()` and never connects to `ProfileStore.settings_changed`, so settings saved from the Garden Shed are never applied to `SgPlayController` or `SgBoardView`.
  - **Why:** Violates FR-4 ("Changes apply immediately and persist"), NFR-3, AC-4, and the spec requirement that toggles apply live to controller/board view and persist. Toggling either option persists but has no effect during play or after relaunch.
  - **Fix:** Connect `SgPlayScene` to `ProfileStore.settings_changed` (and disconnect in `_exit_tree()`), add `_sync_accessibility_settings()` calling `controller.set_reduced_motion(...)` and `controller.set_signal_labels(...)`, invoke it during setup/initialize, and call sync + `refresh_view()` on `settings_changed`. Add a test toggling both settings through `ProfileStore`/Garden Shed and verifying BoardView updates live and survives scene reload.
  - **Requirement:** FR-4, NFR-3, AC-4
  - **Test gap:** `tests/test_sg_play_scene.gd:1683` mutates `scene.controller` directly instead of through `ProfileStore`/Garden Shed and never tests startup reload of persisted accessibility flags.

### Medium

- **F2 - Sandbox resume overwrites saved last card**
  - **File:** `games/signal_garden/ui/play_scene.gd:202`
  - **What:** `_restore_profile_position_once()` skips restoring `last_card_id` when `last_mode == "sandbox"`. Calling `select_tab(Tab.SANDBOX)` while still on index 0 emits `tab_changed` and triggers `_persist_last_active()`, overwriting saved `last_card_id` with Card 1.
  - **Why:** Players who quit from Sandbox after being on a later card relaunch and silently lose their last card position.
  - **Fix:** Always restore the saved `last_card_id` (falling back to index 0 when missing/unknown) before switching to `Tab.SANDBOX`.
  - **Requirement:** FR-7, AC-7
  - **Test gap:** `tests/test_sg_play_scene.gd:1852` only asserts the card is non-null instead of checking the saved card ID and persisted value.

- **F3 - Esc/Back dead-end on unrecoverable error overlay**
  - **File:** `games/signal_garden/ui/play_scene.gd:1682`
  - **What:** In `handle_back_request()`, when `_error_overlay` is visible and `_error_continue_button.disabled` is true (zero valid cards), Esc and Android Back return without opening the Garden Shed.
  - **Why:** Player cannot reach settings or Reset progress via Esc/Back on an all-cards-unreadable screen; conflicts with FR-4 and NFR-4.
  - **Fix:** When error overlay is visible and continue is disabled, allow `handle_back_request()` to open the Garden Shed.
  - **Requirement:** FR-4, NFR-4, AC-4
  - **Test gap:** No test exercises Esc or Android Back while the error overlay has its continue button disabled.

- **F4 - Test shortcut helper diverges from runtime Esc handling**
  - **File:** `games/signal_garden/ui/play_scene.gd:1350`
  - **What:** `_dispatch_keyboard_shortcut_for_test()` returns early on `_error_overlay.visible` before checking `KEY_ESCAPE`, whereas `_unhandled_key_input()` checks `KEY_ESCAPE` before the overlay guard.
  - **Why:** Test dispatch masks error-overlay Back/Esc behavior bugs such as F3.
  - **Fix:** Move `KEY_ESCAPE` handling above the error overlay early return in the test helper and add a test for Esc while the error overlay is visible.
  - **Requirement:** FR-4, FR-10, AC-9
  - **Test gap:** `tests/test_sg_play_scene.gd:2122` does not verify `KEY_ESCAPE` while `ErrorOverlay` is visible.

### Low

- **F5 - Sandbox reset restores focus to hidden control**
  - **File:** `games/signal_garden/ui/play_scene.gd:1661`
  - **What:** `_on_reset_confirmed()` closes the Garden Shed (restoring prior focus) before switching from Sandbox to Cards and selecting Card 1; focus can land on a hidden Sandbox control.
  - **Why:** Minor focus-loss edge case after reset initiated from Sandbox.
  - **Fix:** After selecting Cards/Card 1, focus a visible Cards-mode control when the current focus owner is null or hidden.
  - **Requirement:** FR-9, FR-10, NFR-4
  - **Test gap:** Reset flow tests only cover Cards mode.

- **F6 - Unused `_loaded_card_paths` field**
  - **File:** `games/signal_garden/ui/play_scene.gd:109`
  - **What:** `_loaded_card_paths` is populated in `initialize_for_paths()` and never read.
  - **Why:** Dead state introduced in Phase 3.
  - **Fix:** Remove the field and its assignment loop.
  - **Requirement:** none
  - **Test gap:** none

- **F7 - Icon-only Garden Shed and Postcards buttons reuse adjacent icons**
  - **File:** `games/signal_garden/ui/play_scene.gd:542`
  - **What:** `GardenShedButton` uses `ui_icon_grow.png` (Grow icon) and `PostcardsButton`/`CompletionPostcardsButton` use `ui_icon_cards.png` (adjacent Cards tab icon).
  - **Why:** Reduces visual distinctness for all-ages/touch players without tooltips.
  - **Fix:** Add distinct px icons for Garden Shed and Postcards or visible labels in RM-7 and wire them to these buttons.
  - **Requirement:** NFR-4, FR-4, FR-8
  - **Test gap:** none

## Overrides

- none

## Plan compliance

All four planned phases are marked verified with checkpoints and evidence (`verification/phase-1.md` through `phase-4.md`, `verification/integrated.md`). All tasks are implemented. Non-conductor changes stay within the union of declared Touches except documented deviations (Godot-generated `.uid` sidecars). `conductor/tech-stack.md` was synced in `049a817`; `conductor/product.md` and `conductor/product-guidelines.md` remain untouched. README/CHANGELOG accurately reflect RM-5 and defer RM-6/RM-7.

## Out of scope

- Sandbox gameplay and persistence behavior (RM-6; reserved empty `sandbox` object preserved)
- Audio assets, cue playback, ambient loop, and human audio listening check (RM-7)
- Final bespoke px postcard art, wordmark, and garden presentation polish (RM-7)
- Persisting mid-card tile layouts or simulation ticks
- Full modularization of `board_view.gd` / `play_scene.gd` / `play_controller.gd` and removing existing large-file suppressions

## Debt

- F7 distinct Garden Shed/Postcards px icons: deferred to RM-7 final art polish; no new issue needed while RM-7 roadmap item remains open.
- RM-6 seeded Sandbox gameplay/persistence; RM-7 audio cues/ambient/final art; pre-existing large-file lint suppressions remain tracked in the roadmap/reviews.

## Doc sync

`pending` - evaluate after review fixes.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLOCK | 0 | 1 | 3 | 3 | 6 |
