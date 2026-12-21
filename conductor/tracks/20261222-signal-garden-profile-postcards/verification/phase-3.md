# Phase 3 Verification — Profile resume, Postcards scrapbook, and UI regression polish

- **Track:** 20261222-signal-garden-profile-postcards — Add versioned profile save, resume, settings, and Postcards collection
- **Phase:** 3 — Profile resume/completion/reset integration and Postcards scrapbook
- **Date:** 2026-12-22
- **Branch:** feat/20261222-signal-garden-profile-postcards
- **Base commit (phase):** d744f4d39765532b53936b0ce070f369ab68fe03
- **Head commit (code):** 019d01848a58df31aa9562bd2ad08781d69399a3. This evidence file is committed in the following commit.
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Verification (format/lint) | `gd-tools check --skip-test` (first link of the exact chain) | 0 | No lint issues; format passed; lint passed; tests skipped. |
| Verification (tests/coverage) | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (second link) | 0 | 335/335 tests passed in 6.57s; coverage 96.1% lines / 89.0% branches (thresholds 80% / 70%); 17 new Phase 3 tests (2 controller, 7 play scene, 5 Postcards page, 3 illustration). |
| Verification (import) | `godot --headless --path . --import` (third link) | 0 | Headless Godot 4.8 import completed cleanly; translation resource and `.uid` sidecars current. |
| Verification (smoke boot) | `godot --headless --path . --quit-after 2` (fourth link) | 0 | Main scene booted headlessly for two frames and quit cleanly with no script errors. |
| Verification (exact chain) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | Full chain passed synchronously in the foreground. |
| Targeted regression | `gd-tools test tests/test_sg_play_controller.gd tests/test_sg_postcards_page.gd tests/test_sg_postcard_illustration.gd tests/test_sg_play_scene.gd tests/test_garden_shed_page.gd` | 0 | 85/85 targeted tests passed in 3.39s before the final exact chain. |

Coverage detail: `games/signal_garden/ui/postcards_page.gd` and `games/signal_garden/ui/postcard_illustration.gd` are measured (not excluded); only defensive/unreached UI branches remain uncovered and overall coverage stays above both gates (96.1% lines / 89.0% branches). Existing simulation/controller/scene/garden-shed tests all remain green.

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-4 / FR-4 | Garden Shed is reachable from gameplay via a 44×44 main-nav button, `Esc`, and Android Back (`NOTIFICATION_WM_GO_BACK_REQUEST`); opening pauses active playback/timer, Resume closes and resumes only when it was playing, Back closes safely, and cancel/back never quits the app. | `games/signal_garden/ui/play_scene.gd` (`GardenShedButton`, `handle_back_request`, `_open_garden_shed`, `_on_shed_resume_requested`, `_on_shed_back_requested`), `games/signal_garden/ui/garden_shed_page.gd`, `tests/test_sg_play_scene.gd` (`test_garden_shed_nav_esc_back_pause_resume_cancel_and_reset_flow`, `test_main_nav_postcards_button_shortcuts_back_and_focus_restore`). | verified |
| AC-6 / FR-6 | Passing playback completion emits `card_completed(card_id, postcard_id)` once per transition; scene immediately calls `ProfileStore.record_card_complete(...)`, unlocking the postcard idempotently on replay; CompletionPanel shows `Postcard saved` (`SG_COMPLETION_POSTCARD_SAVED`) and a Postcards button while keeping Next Card. | `games/signal_garden/ui/play_controller.gd` (`card_completed`, `_maybe_emit_card_completed`, `card_index_by_id`), `games/signal_garden/ui/play_scene.gd` (`_on_controller_card_completed`, `_refresh_completion`), `tests/test_sg_play_controller.gd` (`test_card_index_by_id_and_completion_signal_once_per_transition`), `tests/test_sg_play_scene.gd` (`test_completion_unlocks_postcard_once_shows_saved_note_and_opens_postcards`). | verified |
| AC-7 / FR-7 | Scene resumes last valid mode (`cards`/`sandbox`) and last card id in cards mode, falls back to Card 1/first valid card for unknown or missing ids, starts Card 1 on first launch, persists `set_last_active(...)` on card/tab switches, and rebuilds boards from each card's `initial_board` layout on load/reset. | `games/signal_garden/ui/play_scene.gd` (`_restore_profile_position_once`, `_persist_last_active`, `_on_controller_card_changed`, `_on_controller_tab_changed`), `autoload/profile_store.gd`, `tests/test_sg_play_scene.gd` (`test_resume_restores_last_valid_mode_and_card_with_fallback_and_fresh_boards`). | verified |
| AC-8 / FR-8 | Postcards scrapbook lists all 20 real postcards in card order at 640×360 with Storybook styling, 44×44 controls, keyboard traversal, visible focus, and always-available Back. Unlocked entries show deterministic composed illustration, translated title, and one-line Big Idea; locked entries show a muted page silhouette/blank stamp with title and Big Idea hidden; no counts, percentages, grades, or scores. Reachable from main nav and completion panel. | `games/signal_garden/ui/postcards_page.gd`, `games/signal_garden/ui/postcard_illustration.gd`, `games/signal_garden/ui/play_scene.gd` (`PostcardsButton`, `CompletionPostcardsButton`), `tests/test_sg_postcards_page.gd` (5 tests), `tests/test_sg_postcard_illustration.gd` (3 tests), `tests/test_sg_play_scene.gd` (`test_main_nav_postcards_button_shortcuts_back_and_focus_restore`, `test_completion_unlocks_postcard_once_shows_saved_note_and_opens_postcards`). | verified |
| AC-9 / FR-9 | Confirmed reset in Garden Shed preserves settings, closes Shed/Postcards and hint/error overlays, clears playback and returns to Card 1 initial board/tab; cancel leaves progress and board state unchanged. | `games/signal_garden/ui/play_scene.gd` (`_on_reset_confirmed`, `handle_back_request`), `games/signal_garden/ui/garden_shed_page.gd` (`open_reset_confirm`, `cancel_reset`, `confirm_reset`), `tests/test_sg_play_scene.gd` (`test_garden_shed_nav_esc_back_pause_resume_cancel_and_reset_flow`), `tests/test_garden_shed_page.gd`. | verified |
| FR-10 / NFR-4 | Hint/seed and load-error overlays move focus to the first interactive control on open and restore previous focus on close; StatusRow wraps longer localized copy up to 3 lines, dynamically grows (48–64px) bottom-anchored within safe margins without clipping or sibling overlap; multiple load errors share `SG_LOAD_ERROR_MULTIPLE` and one Continue dismisses all of them together, landing on a valid card when one remains or staying disabled when none remain; new page/illustration logic lives in dedicated scripts without expanding `play_scene.gd` lint suppressions; all new player copy comes from CSV keys with no banned words. | `games/signal_garden/ui/play_scene.gd` (`_capture_focus_owner`, `_restore_focus_if_possible`, `_refresh_seed_overlay`, `_refresh_error_overlay`, `apply_status_text`, `_layout_status_row`, `load_error_message_key`), `games/signal_garden/ui/play_controller.gd` (`load_error_message_key`, `dismiss_load_error`), `tests/test_sg_play_scene.gd` (`test_hint_and_error_overlay_focus_enter_and_restore`, `test_status_row_wraps_long_localized_copy_without_clipping_or_overlap`, `test_multiple_load_errors_are_dismissed_together_and_land_on_valid_card`), `tests/test_sg_play_controller.gd` (`test_multiple_load_errors_share_combined_message_and_dismiss_together`). | verified |
| NFR-7 / NFR-8 | Windows and headless test runs green with per-test 5s timeout, all new strings resolved from CSV/translation, tests isolate ProfileStore under temporary `user://` paths and clean `.bak`/`.tmp` files, and no new binary art or network calls were introduced. | `tests/test_sg_play_scene.gd` (`TEST_PROFILE_PATH`, `before_each`/`after_each`), `tests/test_sg_postcards_page.gd` (temp profile isolation), `tests/test_sg_postcards_page.gd` (`test_copy_rows_for_new_postcards_strings_are_valid`), `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`. | verified |

## Evidence paths

- `common/i18n/sg_strings.csv`
- `common/i18n/sg_strings.en.translation`
- `games/signal_garden/ui/play_controller.gd`
- `games/signal_garden/ui/play_scene.gd`
- `games/signal_garden/ui/postcards_page.gd`
- `games/signal_garden/ui/postcards_page.gd.uid`
- `games/signal_garden/ui/postcard_illustration.gd`
- `games/signal_garden/ui/postcard_illustration.gd.uid`
- `tests/test_sg_play_controller.gd`
- `tests/test_sg_play_scene.gd`
- `tests/test_sg_postcards_page.gd`
- `tests/test_sg_postcards_page.gd.uid`
- `tests/test_sg_postcard_illustration.gd`
- `tests/test_sg_postcard_illustration.gd.uid`
- Run artifact: `.gd-tools/artifacts/5e95ec2b42fd41e99abe1199df6cb7b1/artifacts.json` (gitignored)

## Deviations

| File | Reason |
| --- | --- |
| `games/signal_garden/ui/postcards_page.gd.uid` | Godot 4.8 generates `.uid` sidecars for new scripts during import; committed alongside the script. |
| `games/signal_garden/ui/postcard_illustration.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `tests/test_sg_postcards_page.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `tests/test_sg_postcard_illustration.gd.uid` | Same Godot-generated `.uid` sidecar. |

No other files outside the phase Touches were changed. `garden_shed_page.gd`, `tests/test_sg_theme_contract.gd`, and `tests/test_sg_art_contract.gd` required no changes because Phase 2's page/theme/art contracts were reused directly. No new binary art was added; illustrations use only existing `res://assets/art/sg/*.png` sprites, and postcards/nav reuse existing `res://assets/art/ui/*.png` icons and `res://common/ui/storybook_theme.tres`.

## Notes — public API, signals, and behavior changes

### `SgPlayController` (`games/signal_garden/ui/play_controller.gd`)

- Added signals:
  - `card_completed(card_id: String, postcard_id: String)` — emitted once per completion transition when playback enters `COMPLETED` with passing validation (`completion_visible()`); guard resets on card activation, `stop_playback()`, fresh run/replay, so replaying a solved card does not re-emit or duplicate profile data.
  - `card_changed(card_id: String)` and `tab_changed(tab: int)` — emitted by `_activate_index` / `select_tab` for scene persistence.
- Added constants `KEY_COMPLETION_POSTCARD_SAVED = "SG_COMPLETION_POSTCARD_SAVED"`, `KEY_LOAD_ERROR_MULTIPLE = "SG_LOAD_ERROR_MULTIPLE"`.
- Added methods:
  - `card_index_by_id(card_id: String) -> int` — trims input and returns the matching card index, or `-1` for empty/unknown ids.
  - `load_error_message_key() -> String` — returns empty/no-cards key when no entries, `SG_LOAD_ERROR_MULTIPLE` when more than one load error accumulated, otherwise active/first error key.
  - `completion_postcard_saved_key() -> String` — returns `SG_COMPLETION_POSTCARD_SAVED`.
- Changed `dismiss_load_error()` to clear all accumulated `_load_errors` and `_active_load_error` together; `select_first_valid_card()`/`select_next_valid_card()` therefore recover from all load issues in one action.

### `SgPlayScene` (`games/signal_garden/ui/play_scene.gd`)

- Mounts `SgGardenShedPage` and `SgPostcardsPage` as top full-rect overlay children (hidden when closed).
- Main navigation adds always-visible 44×44 `GardenShedButton` and `PostcardsButton` with existing icons and translated tooltips (`SG_NAV_GARDEN_SHED`, `SG_NAV_POSTCARDS`); tabs keep text labels/icons and the active marker is positioned dynamically under the active tab.
- Added public `handle_back_request() -> void`, invoked from `_notification(NOTIFICATION_WM_GO_BACK_REQUEST)`: closes Postcards if open, cancels reset then backs out of Garden Shed if open, closes hint overlay, continues error overlay if enabled, else opens Garden Shed; never quits. `Esc` opens Garden Shed when no modal/page is open and is otherwise handled by the open page. Game shortcuts (`Space`, `Ctrl+Z`, `H`) are ignored while Shed/Postcards/reset-confirm or error/hint overlays are active.
- Resume/completion persistence: `initialize_for_paths()` stores loaded card paths for rebuilds, connects controller signals, restores ProfileStore last mode/card via `_restore_profile_position_once()` with Card 1/first valid fallback and persists via `_persist_last_active()`; `_on_controller_card_completed` calls `ProfileStore.record_card_complete(card_id, postcard_id)` immediately.
- Completion panel now shows `CompletionPostcardSavedLabel` (`Postcard saved`) plus `CompletionPostcardsButton` (opens Postcards) while keeping `CompletionNextCardButton`.
- Garden Shed flow: opening pauses active playback/timer; Resume (`_on_shed_resume_requested`) closes and resumes only if it was playing and returns to the same board; Back closes without resuming; reset confirmation (`_on_reset_confirmed`) closes Shed/Postcards/hint and returns to a fresh Card 1 initial board with playback/overlays cleared; cancel is a no-op.
- Focus and layout: hint/seed and error overlays capture prior focus, focus the first interactive control (`SeedCloseButton`/enabled `ErrorContinueButton`) on open, and restore prior focus on close. `StatusRow` wraps long localized copy (`max_lines_visible = 3`) with dynamic height 48–64 snapped to 8px and bottom-anchored at y=344; public test/helper methods `apply_status_text(new_text: String)` and `status_text_full() -> String` expose status copy behavior. Multiple load errors display `SG_LOAD_ERROR_MULTIPLE` formatted with the error count; Continue is disabled when no valid cards remain.
- Existing `play_scene.gd` lint pragma was not expanded; new page/illustration logic lives in dedicated scripts.

### `SgPostcardsPage` (`games/signal_garden/ui/postcards_page.gd`, `class_name SgPostcardsPage extends Control`)

- Signals: `back_requested`, `closed`.
- Public methods: `refresh_from_profile()`, `open_page()`, `close_page()`, `is_open()`, `request_back()`, `entry_count()`, `entry_id_at(index)`, `entry_index_by_id(postcard_id)`, `entry_node_at(index)`, `is_entry_unlocked(index)`, `entry_title_text(index)`, `entry_big_idea_text(index)`, `entry_art_key(index)`, `back_button()`, `scroll_container()`, `focus_controls()`.
- Loads all 20 postcard JSON definitions sorted in card order; each row is `PostcardEntry_NN`. Unlocked rows (id in `ProfileStore.get_unlocked_postcards()`) show `SgPostcardIllustration`, translated `POSTCARD_NN_TITLE`, and one-line `POSTCARD_NN_BIG_IDEA`; locked rows hide title/Big Idea text and tooltips, showing a muted custom-drawn page silhouette/blank stamp with `SG_POSTCARDS_LOCKED`. No counts/percentages/grading are displayed.
- `open_page()` captures external focus, refreshes from profile, wires cyclic focus neighbors, focuses Back; `close_page()` hides, clears focus paths, and restores opener focus; `Esc` calls `request_back()`. Always-visible 44×44 `PostcardsBackButton` uses `SG_SHED_BACK`.

### `SgPostcardIllustration` (`games/signal_garden/ui/postcard_illustration.gd`, `class_name SgPostcardIllustration extends Control`)

- Static API: `known_art_keys() -> Array[String]`, `composition_for(art_key: String) -> Dictionary` returning deterministic `{art_key, requested_key, fallback, layers: [{sprite, position, scale, flip_h}]}`. All 20 real postcards have distinct deterministic compositions; empty/unknown keys use safe deterministic fallback art (existing sprites only, no network/new assets).
- Instance API: `set_art_key(art_key)`, `current_art_key()`, `composition()`, `set_reduced_motion(enabled)`, `is_reduced_motion()`; reduced-motion aware custom `_draw` of paper base + layered sprites.

### New localization keys (`common/i18n/sg_strings.csv`; regenerated `sg_strings.en.translation`)

- `SG_NAV_POSTCARDS` = `Postcards`
- `SG_NAV_GARDEN_SHED` = `Garden shed`
- `SG_ACTION_POSTCARDS` = `Postcards`
- `SG_COMPLETION_POSTCARD_SAVED` = `Postcard saved`
- `SG_POSTCARDS_TITLE` = `Postcards`
- `SG_POSTCARDS_SUBTITLE` = `Garden scrapbook`
- `SG_POSTCARDS_LOCKED` = `Still growing`
- `SG_LOAD_ERROR_MULTIPLE` = `%d cards could not be opened. You can keep playing the other cards.`

Reused existing keys include `SG_TAB_CARDS`, `SG_TAB_SANDBOX`, `SG_SHED_BACK`, `SG_SHED_RESET_*`, `SG_ACTION_NEXT_CARD`, `SG_ACTION_CONTINUE`, `SG_COMPLETION_TITLE`, `SG_COMPLETION_NOTE`, `POSTCARD_NN_TITLE`, `POSTCARD_NN_BIG_IDEA`. Copy check: plain sentence case, no exclamation marks, no `wrong`/`error`/`fail` substrings, no banned jargon; all resolve through the generated translation resource.

### Test updates and verification notes

- Existing controller/scene tests were updated intentionally for the new contracts: all-errors dismissal (controller), tab text/marker/layout positions (CompletionPanel `(232,72)`, TrayPanel `(248,176)`, ActionRow `(248,232)`, dynamic StatusRow height up to 64 bottom-anchored), sandbox focus chain now 5 controls including `GardenShedButton`/`PostcardsButton`, StatusRow up to 3 wrapped lines with visible==total lines and no sibling overlap, and per-test ProfileStore temp-path isolation in `tests/test_sg_play_scene.gd` (`TEST_PROFILE_PATH = "user://sg_play_scene_test_profile.json"` with `.bak`/`.tmp` cleanup and saved-profile restore).
- First exact verification attempt failed only formatting/lint on five long lines in modified test files; ran `gdformat` on the modified test files and reran the exact chain, which passed all 335 tests, import, and smoke boot.
- During targeted testing, focus restoration for scene overlays was corrected in `_capture_focus_owner()` (only null/self excluded so focus on scene controls is captured and restored), `_new_scene()` initializes fixtures before adding to tree to avoid default-profile discovery, and the postcards layout test opens the page before measuring laid-out scroll size. No retries were needed after the final successful exact chain.

## Primary verification

- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-profile-postcards`
- **Base:** `d744f4d39765532b53936b0ce070f369ab68fe03`
- **Head:** `55f70884f23a276b692dab9d7fc5cf4143a337ec`
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Exit code:** 0
- **Result:** PASS — format and lint clean; 335/335 tests passed in 6.31s; coverage 96.1% lines (min 80%) and 89.0% branches (min 70%); headless Godot 4.8 import and smoke boot clean. Guard checks confirm clean working tree, no state/secret violations, all changed files within Touches except four documented Godot-generated `.uid` sidecars, evidence present, and squash guard eligible for commits `019d018`, `55f7088`.
