# Phase 1 Verification — Signal Garden Play Controller and Dev Cards

- **Track:** `20261221-signal-garden-board-ui` — Build the playable Signal Garden board and custom Storybook Garden UI/HUD
- **Phase:** 1 — Pure play controller, data model, and dev cards
- **Date:** 2026-12-21
- **Branch:** `feat/20261221-signal-garden-board-ui`
- **Base commit:** `31612d88b1397c756f282eebe0f7b05aae80db71`
- **Implementation head:** `c09eda85f421107239288ecb11d8c2b5d05271fb` (evidence recorded in the following docs commit)
- **Result:** PASS — lint/format clean, 196/196 tests passing, 96.2% line coverage, 90.5% branch coverage, Godot import clean.

## Public Controller API (for Phase 3)

`class_name SgPlayController`, `extends RefCounted`, preloads core scripts only. No Node, scene tree,
timers, input singletons, autoloads, RNG, file writes, network, or Engine side effects. File reads use
`SgCardDefinition.load_file`; discovery uses `DirAccess` with sorted `.json` filenames.

### Construction and loading

- `_init(card_paths: Array = [], validator: Callable = Callable())` — empty list discovers the four dev
  cards in `res://games/signal_garden/data/cards`; explicit list (including missing or malformed paths)
  preserves the given order. `validator` is an optional test seam returning `ValidationResult`.
- `static discover_dev_card_paths(dir_path := DEV_CARDS_DIR) -> Array[String]`
- `card_count()`, `has_valid_cards()`, `card_at(index)`, `card_path_at(index)`,
  `current_card()`, `current_card_index()`, `current_card_path()`, `board()`
- `load_errors() -> Array[CardLoadError]`, `active_load_error()`, `has_load_errors()`,
  `empty_state_key()`, `dismiss_load_error()`
- `CardLoadError`: `path`, `stage` (`LoadStage.PARSE` or `LoadStage.BOARD`), `error_key`
  (`KEY_LOAD_ERROR_CARD` / `KEY_LOAD_ERROR_BOARD`), `errors: Array[Dictionary]` with `code`, `field`,
  `message`.
- `select_card(index)`, `next_card()`, `previous_card()`, `select_first_valid_card()`,
  `select_next_valid_card()` — all wrap or pick valid entries; switching clears playback, undo,
  selection and hint, and restores the card's initial layout.

### Tabs and editing

- `select_tab(tab)` (`Tab.CARDS = 0`, `Tab.SANDBOX = 1`), `current_tab()`, `is_sandbox_tab()` —
  entering Sandbox stops playback; returning to Cards keeps board, history, selection and idle state.
- `tray_tiles() -> Array[int]` — current card `allowed_tiles` in stable JSON order.
- Selection: `selection_kind()` (`SelectionKind.NONE / TRAY / BOARD`), `has_selection()`,
  `selected_tray_tile()`, `selected_cell()`, `is_tray_tile_selected(tile_type)`,
  `is_cell_selected(cell)`, `clear_selection()`
- Editing gates and actions: `is_playback_blocking_edits()`, `can_edit()`,
  `can_rotate_selected()`, `can_remove_selected()`, `can_toggle_valve_selected()`,
  `can_switch_filter_selected()`, `valve_action_label_key()`, `filter_channel_label_key()`,
  `select_tray_tile(tile_type)`, `tap_cell(cell)`, `rotate_selected_tile()`,
  `remove_selected_tile()`, `toggle_selected_valve()`, `switch_selected_filter()`
- Undo/reset: `UNDO_HISTORY_LIMIT = 12`, `undo_depth()`, `can_undo()`, `undo()`, `reset_board()`
- Every action returns `ActionResult { ok, code, message_key, detail }`; `last_result()` holds the
  most recent result. `ResultCode`: `OK, PLAYBACK_ACTIVE, INVALID_TAB, NO_CARDS, CARD_NOT_FOUND,
  TRAY_TILE_NOT_ALLOWED, INVALID_TILE, OUT_OF_BOUNDS, BLOCKED_CELL, FIXTURE_CELL, LOCKED_TILE,
  NO_TRAY_SELECTION, NO_CELL_SELECTION, STALE_SELECTION, EMPTY_CELL, NOT_A_VALVE, NOT_A_FILTER,
  UNDO_EMPTY, UNKNOWN_SHORTCUT, BOARD_REJECTED, RESET_UNCHANGED, NOT_PLAYING`.
- Static copy helpers: `result_message_key(code)`, `tile_label_key(tile_type)`,
  `channel_label_key(channel)`, `failure_message_key(code)`.

### Grow, playback, completion, and hints

- `grow()` — primary action: `idle` validates and starts a fresh run, `playing` pauses, `paused`
  resumes, `completed` re-validates the unchanged board and replays from tick 0. `grow_action_label_key()`
  picks `KEY_ACTION_GROW`, `KEY_ACTION_PAUSE`, `KEY_ACTION_RESUME`, or `KEY_ACTION_GROW_AGAIN`.
- `advance_playback_tick()` — consumes exactly one stored `RunResult.ticks` entry (never re-simulates);
  exposes that tick's events in canonical order. Zero-tick runs complete immediately.
- `playback_status()` (`PlaybackStatus.IDLE / PLAYING / PAUSED / COMPLETED`), `is_playing()`,
  `is_paused()`, `is_completed()`, `stop_playback()` (void; returns to idle and clears run state)
- `current_tick()`, `total_ticks()`, `current_tick_events() -> Array[SgSimulation.TraceEvent]`
- `validation() -> CardValidator.ValidationResult`, `run_result() -> SgSimulation.RunResult`,
  `validation_passed()`, `validation_failures()`, `failure_keys()`, `status_key()`,
  `validation_key()`, `completion_visible()`, `completion_title_key()`, `completion_note_key()`
- Hint: `hint_available()`, `hint_open()`, `hint_text_key()`, `hint_icon()`, `hint_title_key()`,
  `hint_icon_label_key()`, `toggle_hint()` — free, no board mutation; opening pauses active playback
  and closing does not auto-resume.
- Accessibility: `reduced_motion()`, `should_reduce_motion()`, `set_reduced_motion(enabled)`,
  `toggle_reduced_motion()`, `signal_labels()`, `should_show_signal_labels()`,
  `set_signal_labels(enabled)`, `toggle_signal_labels()` — in-memory only, both default `false`.
- Shortcuts (pure dispatch, no scene input): `ShortcutAction { NONE, GROW, UNDO, HINT }`,
  `map_shortcut(keycode, ctrl, shift, alt)`, `dispatch_shortcut_action(action)`,
  `dispatch_shortcut(keycode, ctrl, shift, alt)` — `Space` = Grow, `Ctrl+Z` = Undo, `H` = Hint.

### Hint icon tokens

- `FALLBACK_HINT_ICON = "hint"` — any unknown card hint icon resolves to this token.
- `KNOWN_HINT_ICONS`: `"hint"`, `"hint.elbow"`, `"hint.straight"`, `"hint.splitter"`,
  `"hint.filter"`, `"hint.valve"`, `"hint.delay"`, `"hint.gate"`, `"hint.bridge"`.

### Translation and fallback constants

All keys live in `common/i18n/sg_strings.csv`, compiled to
`res://common/i18n/sg_strings.en.translation` and registered in `project.godot` alongside
`boot_strings.en.translation`. Controller constants:

- Tabs/labels: `KEY_TAB_CARDS`, `KEY_TAB_SANDBOX`, `KEY_LABEL_CARD_PROGRESS`, `KEY_LABEL_TICK`,
  `KEY_LABEL_TRAY`, `KEY_LABEL_SANDBOX_TITLE`, `KEY_LABEL_SANDBOX_BODY`, `KEY_LABEL_SEED_NOTE`
- Actions: `KEY_ACTION_GROW`, `KEY_ACTION_GROW_AGAIN`, `KEY_ACTION_PAUSE`, `KEY_ACTION_RESUME`,
  `KEY_ACTION_UNDO`, `KEY_ACTION_RESET`, `KEY_ACTION_HINT`, `KEY_ACTION_CLOSE`,
  `KEY_ACTION_CONTINUE`, `KEY_ACTION_NEXT_CARD`, `KEY_ACTION_PREVIOUS_CARD`,
  `KEY_ACTION_ROTATE`, `KEY_ACTION_REMOVE`, `KEY_ACTION_OPEN_VALVE`, `KEY_ACTION_CLOSE_VALVE`,
  `KEY_ACTION_SWITCH_FILTER`
- Channels/tiles: `KEY_CHANNEL_WATER`, `KEY_CHANNEL_LIGHT`; `KEY_TILE_STRAIGHT`, `KEY_TILE_ELBOW`,
  `KEY_TILE_SPLITTER`, `KEY_TILE_BRIDGE`, `KEY_TILE_VALVE`, `KEY_TILE_DELAY`, `KEY_TILE_FILTER`,
  `KEY_TILE_GATE`
- Status/completion/hint/access: `KEY_STATUS_READY`, `KEY_STATUS_PLAYING`, `KEY_STATUS_PAUSED`,
  `KEY_STATUS_COMPLETED`, `KEY_STATUS_NEEDS_BLOOM`, `KEY_STATUS_KEEP_CLOSED`,
  `KEY_STATUS_TOO_MANY_TILES`, `KEY_STATUS_LAYOUT_CHANGED`, `KEY_STATUS_NOT_READY`,
  `KEY_COMPLETION_TITLE`, `KEY_COMPLETION_NOTE`, `KEY_HINT_TITLE`, `KEY_HINT_ICON_LABEL`,
  `KEY_ACCESS_TITLE`, `KEY_ACCESS_REDUCED_MOTION`, `KEY_ACCESS_SIGNAL_LABELS`
- Load errors: `KEY_LOAD_ERROR_CARD`, `KEY_LOAD_ERROR_BOARD`, `KEY_LOAD_ERROR_NO_CARDS`
- Result copy (`RESULT_MESSAGE_KEYS`): `KEY_RESULT_PLAYBACK_ACTIVE`, `KEY_RESULT_INVALID_TAB`,
  `KEY_RESULT_NO_CARDS`, `KEY_RESULT_CARD_NOT_FOUND`, `KEY_RESULT_TRAY_TILE_NOT_ALLOWED`,
  `KEY_RESULT_INVALID_TILE`, `KEY_RESULT_OUT_OF_BOUNDS`, `KEY_RESULT_BLOCKED_CELL`,
  `KEY_RESULT_FIXTURE_CELL`, `KEY_RESULT_LOCKED_TILE`, `KEY_RESULT_NO_TRAY_SELECTION`,
  `KEY_RESULT_NO_CELL_SELECTION`, `KEY_RESULT_STALE_SELECTION`, `KEY_RESULT_EMPTY_CELL`,
  `KEY_RESULT_NOT_A_VALVE`, `KEY_RESULT_NOT_A_FILTER`, `KEY_RESULT_UNDO_EMPTY`,
  `KEY_RESULT_UNKNOWN_SHORTCUT`, `KEY_RESULT_NOT_PLAYING`, `KEY_RESULT_BOARD_REJECTED`,
  `KEY_RESULT_RESET_UNCHANGED`
- Failure copy (`FAILURE_MESSAGE_KEYS`): `MAX_TILES_EXCEEDED -> KEY_STATUS_TOO_MANY_TILES`;
  `BLOOM_TARGET_NOT_BLOOMED -> KEY_STATUS_NEEDS_BLOOM`; `KEEP_CLOSED_BLOOMED ->
  KEY_STATUS_KEEP_CLOSED`; all layout/mismatch codes -> `KEY_STATUS_LAYOUT_CHANGED`; unknown codes
  fall back to `KEY_STATUS_NOT_READY`. No "Wrong", "Error", or "Fail" wording.

## Dev Card Inventory and Verified Solutions

All four cards are schema v1, dev-prefixed IDs and postcard IDs, boards ≤ 7×7, and verified
solvable through `CardValidator.validate` (see `tests/test_sg_dev_cards.gd`).

| File | ID | Size | Focus | Verified solution |
|---|---|---|---|---|
| `dev_01_first_sprout.json` | `dev_01_first_sprout` | 4×3 | Water, opening a closed valve | Toggle valve at (2,1) open, then Grow |
| `dev_02_rainbow_mix.json` | `dev_02_rainbow_mix` | 5×3 | Water + Light, filter switch, delay, rotation | Switch filter (2,0) to Light, rotate elbow (4,0) twice, toggle valve (3,1) open, then Grow |
| `dev_03_quiet_companion.json` | `dev_03_quiet_companion` | 5×4 | `keep_closed`, splitter/gate, `max_tiles = 3` | Rotate elbow (4,1) twice, place straight at (3,2) (unlocked total 3), then Grow |
| `dev_04_endless_loop.json` | `dev_04_endless_loop` | 5×4 | Loop / `max_ticks = 12`, splitter + delay + bridge | Rotate (1,1) 1 step, (2,1) 1 step, (3,1) 2 steps, (3,2) 3 steps, then Grow; passes at `STOP_MAX_TICKS` with 12 ticks |

Coverage across the four cards: all 8 tile types appear in `allowed_tiles`/initial layouts
(`straight`, `elbow`, `splitter`, `bridge`, `valve`, `delay`, `filter`, `gate`), both Water and Light
channels are used, `dev_03` exercises `keep_closed` and `max_tiles`, and `dev_04` exercises loop
termination at `max_ticks`.

## Commands Executed

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format/lint | `gd-tools format tests/test_sg_play_controller.gd` | 0 | File already formatted |
| Lint gate | `gd-tools check --skip-test` | 0 | Format and lint passed; no issues |
| Targeted tests | `gd-tools test tests/test_sg_play_controller.gd tests/test_sg_dev_cards.gd --compact` | 0 | 44/44 passed |
| Final gate (lint) | `gd-tools check --skip-test` (within gate chain) | 0 | Format and lint passed; test step skipped |
| Final gate (tests + coverage) | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (within gate chain) | 0 | 196/196 passed; 96.2% lines (≥80), 90.5% branches (≥70) |
| Final gate (import) | `godot --headless --path . --import` (within gate chain) | 0 | Clean import; no sidecar drift after commit |
| **Exact combined gate** | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All layers green (`GATE_EXIT=0`) |
| Import during development | `godot --headless --path . --import` | 0 | Generated `sg_strings.csv.import`, `sg_strings.en.translation`, `.uid` sidecars |

Coverage exclusions leave `games/signal_garden/ui/play_controller.gd` measured; the full suite,
including all 152 pre-existing tests, stayed green (196 total).

## Acceptance Criteria

| Criterion | Status | Evidence |
|---|---|---|
| Pure `SgPlayController` (RefCounted, no Node/scene/timers/input/autoload/RNG/writes/network/Engine side effects; file reads via `SgCardDefinition.load_file`; sorted `DirAccess` discovery) | Met | Source purity scan test in `tests/test_sg_play_controller.gd` |
| Explicit path injection handles missing/malformed files with typed error state, recovery, and normal navigation | Met | Load error/recovery tests in `tests/test_sg_play_controller.gd` |
| Exactly four schema-v1 dev cards, dev-prefixed IDs, ≤ 7×7, all 8 tile types, both channels, `keep_closed` + `max_tiles`, solvable | Met | `tests/test_sg_dev_cards.gd` (5 tests) |
| Tray exposes `allowed_tiles` in stable order; tap-to-place, select, rotate, remove, valve toggle, filter switch via `BoardState`; invalid taps gentle, no mutation | Met | Editing/selection tests in `tests/test_sg_play_controller.gd` |
| Playback `playing`/`paused` blocks edits, selection, tray; Undo/Reset/Hint/card/tab still dispatchable (Hint pauses; others stop playback first) | Met | Pause/resume, hint, shortcut, and tab tests |
| Bounded undo history (`UNDO_HISTORY_LIMIT = 12`) with snapshot order, Reset behavior, selection clearing, no undo entries for grow/validation/playback/selection | Met | Undo/reset tests in `tests/test_sg_play_controller.gd` |
| Card switch clears playback/history/selection/hint; tab switch to Sandbox stops playback; returning keeps state with no auto playback | Met | Card switch and tab round-trip tests |
| Grow validates without mutation, stores one `ValidationResult`/`RunResult`, plays stored ticks sequentially, pause/resume/replay/stop, zero-tick completion, completion visibility only when passed | Met | Grow/playback/completion tests |
| Failure status keys gently describe unmet bloom targets, `keep_closed`, `max_tiles`; structured failures plus key mapping exposed | Met | Failure copy key tests (`fixture_keep_closed`, dev_03 max tiles, dev_01 unmet bloom) |
| Hint always available, pauses playback, closing does not resume, unknown icon falls back to `"hint"`, no cost/mutation | Met | Hint tests including temporary card with unknown icon |
| Accessibility flags default `false`, pure setters/toggles/query helpers, no persistence | Met | Flags tests |
| Shortcuts: Space = Grow, Ctrl+Z = Undo, H = Hint toggle via controller dispatch | Met | Shortcut dispatch tests |
| Translation CSV (`keys,en`) compiled to `sg_strings.en.translation`, registered in `project.godot` alongside boot strings; all dev card keys resolve; no banned copy words | Met | `tests/test_sg_dev_cards.gd` and `tests/test_sg_play_controller.gd`; `project.godot` diff |
| Existing 152 tests and boot/foundation files untouched; no Conductor state/README/CHANGELOG edits | Met | Full suite 196/196; `git diff --name-status 31612d8..HEAD` limited to Touches + Godot sidecars |

## Evidence Paths

- Controller: `games/signal_garden/ui/play_controller.gd` (`play_controller.gd.uid` sidecar)
- Dev cards: `games/signal_garden/data/cards/dev_01_first_sprout.json`,
  `dev_02_rainbow_mix.json`, `dev_03_quiet_companion.json`, `dev_04_endless_loop.json`
- Strings: `common/i18n/sg_strings.csv`, `sg_strings.csv.import`, `sg_strings.en.translation`
- Project registration: `project.godot` `[internationalization] locale/translations`
- Tests: `tests/test_sg_play_controller.gd`, `tests/test_sg_dev_cards.gd` (with `.uid` sidecars)
- Gate output saved by harness: `.gd-tools/artifacts/e087ecafe43649ccba3ae702f59ec859/artifacts.json`
- Commits: `c062b3e` (P1.T1 + P1.T2), `c09eda8` (P1.T3), plus the docs commit recording this file (P1.T4)

## Deviations

- **Combined P1.T1/P1.T2 commit:** The initial dev cards, translation registration, controller
  loading/editing/undo/reset code, and their tests were committed together in `c062b3e`
  (`feat(sg): add dev cards and play controller editing`) rather than as separate task commits.
  No functional scope was omitted; both task IDs map to that commit.
- **GDScript lint directives:** Both `play_controller.gd` and `tests/test_sg_play_controller.gd`
  carry top-of-file `# gdlint: disable=...` directives for `max-public-methods` / `max-returns` /
  `max-file-lines` because the Phase 1 surface and test count exceed default gdlint limits.
- No other deviations from the Phase 1 brief; all changes stayed within Touches plus Godot-generated
  sidecars (`.uid`, `.import`, `.en.translation`).

## Notes

- `RunResult.ticks` always contains at least one tick for a valid board (tick 1 emits sources even on
  an empty board); zero-tick completion is handled defensively and tested with an injected validator.
- Editing after completion returns playback to idle and clears stored validation/run state.
- `advance_playback_tick()` returns `ResultCode.NOT_PLAYING` (`KEY_RESULT_NOT_PLAYING`) when called
  while idle, paused, or completed.
- This verification file is committed in P1.T4 (`docs(conductor): record phase 1 verification`);
  working tree is clean at hand-off.

## Primary verification

- **Verified head:** `7ffd0fd5e9e612899a501178d1865f2aa34ea682` (phase base `31612d88b1397c756f282eebe0f7b05aae80db71`).
- **Guard review:** clean working tree; changed files within Phase 1 Touches plus Godot-generated `.uid` sidecars; no Conductor state or secret violations; evidence present; reported commits `c062b3e`, `c09eda8`, `7ffd0fd` squashable.
- **Independent gate rerun:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` exited 0 — format/lint clean, 196/196 tests passed in 1.62s, 96.2% lines / 90.5% branches, Godot 4.8 headless import exited 0.
- **Accepted deviations:** `play_controller.gd.uid`, `test_sg_play_controller.gd.uid`, and `test_sg_dev_cards.gd.uid` are Godot-generated script sidecars; the combined P1.T1/P1.T2 commit and documented top-of-file gdlint limit directives are accepted as reported. `project.godot` only adds `sg_strings.en.translation` alongside the retained boot translation; boot scene/test/export files are untouched.
- **Acceptance check:** controller API is pure (`RefCounted`, no Node/scene tree/timers/input/RNG/writes/network), dev cards and strings match the Phase 1 contract, and 44 new + 152 existing tests pass. Phase 1 verification accepted.
