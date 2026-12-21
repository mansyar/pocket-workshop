# Phase 1 Verification — Versioned profile schema, Signal Garden state, and runtime ProfileStore

- **Track:** 20261222-signal-garden-profile-postcards — Add versioned profile save, resume, settings, and Postcards collection
- **Phase:** 1 — Versioned profile schema, Signal Garden state, and runtime ProfileStore
- **Date:** 2026-12-22
- **Branch:** feat/20261222-signal-garden-profile-postcards
- **Base commit:** 2f3864ace7ca83f097d5c3812f49639ef32a9c9e
- **Head commit (code):** d1fecfa (P1.T2); P1.T1 is 804cc47. This evidence file is committed in the following commit.
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format | `gd-tools format` | 0 | All 38 files already formatted. |
| Verification (format/lint) | `gd-tools check --skip-test` (first link of the command below) | 0 | No lint issues; format passed; lint passed; tests skipped. |
| Verification (tests/coverage) | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (second link) | 0 | 301/301 tests passed in 4.75s; coverage 96.8% lines / 91.9% branches (thresholds 80% / 70%); 35 new Phase 1 tests. |
| Verification (import) | `godot --headless --path . --import` (third link) | 0 | Headless Godot 4.8 import completed and generated `.uid` sidecars for the new scripts/tests. |
| Verification (exact command) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Full chain passed synchronously in the foreground. |

Coverage detail: `games/signal_garden/core/sg_profile_state.gd` had no uncovered lines/branches reported. `common/core/profile_schema.gd` had only defensive fallback lines 118-119 and 175 plus branches 253/254/118 uncovered; thresholds passed. `autoload/profile_store.gd` is excluded from the coverage metric by `gd-tools.toml` (`autoload` exclusion) but is directly covered by 15 headless `ProfileStore` tests.

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | Saving a profile with completed cards, unlocked postcards, last mode/card, and non-default settings then reloading restores every field exactly; JSON has `schema_version: 1`, required top-level shape, reserved `sandbox` object; serialization deterministic. | `tests/test_profile_schema.gd` (`test_serialize_is_deterministic_and_round_trip_is_byte_stable`, fixture tests); `tests/test_profile_store.gd` (`test_round_trip_settings_progress_and_atomic_save`, `test_valid_fixture_loads_and_saves_canonically`); `tests/fixtures/profile/fixture_valid_full.json`, `fixture_default.json`. | verified |
| AC-2 | Missing, malformed, non-object, future-version, and out-of-range/invalid-type cases load defaults without crashing; malformed/future originals backed up to `user://profile.json.bak`; migration and normalization helpers pass unit tests. | `tests/test_profile_schema.gd` (error classes, invalid values, migration, normalize); `tests/test_sg_profile_state.gd`; `tests/test_profile_store.gd` (`test_corrupt_and_future_profiles_recover_with_backup`, `test_backup_failure_does_not_crash_or_overwrite_original`, `test_clean_read_does_not_rewrite_file`, `test_load_directory_path_is_safe`); fixtures under `tests/fixtures/profile/`. | verified |
| AC-3 | `ProfileStore` loads/saves through injectable temporary path, autosaves each mutation, emits change signals, records completion idempotently, and `reset_progress()` clears progress/postcards/sandbox/last position while preserving all settings. | `tests/test_profile_store.gd` (`test_round_trip_settings_progress_and_atomic_save`, `test_signals_and_autosave_on_every_mutation`, `test_record_card_complete_idempotent_order_and_persistence`, `test_set_last_active_validates_mode_and_persists`, `test_reset_progress_clears_progress_and_preserves_settings`, `test_save_failure_keeps_memory_usable_and_cleans_temp`). | verified |
| FR-1 | Versioned deterministic profile JSON at `user://profile.json` with settings and `games.signal_garden` shape. | `common/core/profile_schema.gd`, `games/signal_garden/core/sg_profile_state.gd`, `tests/test_profile_schema.gd`. | verified |
| FR-2 | Atomic saves, defaults on missing/malformed/non-object/future/invalid profiles, `.bak` preservation, normalization, unknown-key dropping, migration helper. | `autoload/profile_store.gd`, `common/core/profile_schema.gd`, `tests/test_profile_schema.gd`, `tests/test_profile_store.gd`. | verified |
| FR-3 | `ProfileStore` autoload loads on startup headless-safe, typed getters/setters, completion/last-active/reset, signals, autosave, injectable temporary path. | `autoload/profile_store.gd`, `project.godot` autoload registration ahead of `DisplayAdapter`, `tests/test_profile_store.gd`. | verified |
| NFR-1 | Schema/state parsing and serialization are pure typed GDScript with no scene/UI/file dependencies, deterministic and headless-testable. | Purity token tests in `tests/test_profile_schema.gd` and `tests/test_sg_profile_state.gd`; no file IO or UI/scene references in either pure script. | verified |
| NFR-2 | Reliable persistence: atomic temp-file write with cleanup, corrupt/future backup, validated field normalization, deterministic round-trip. | `tests/test_profile_store.gd` round-trip, backup, save-failure and temp-cleanup tests; `tests/test_profile_schema.gd` serialization tests. | verified |
| NFR-6 | Profile is local only; reset progress keeps all settings. | `autoload/profile_store.gd` uses only local `user://` file IO; `test_reset_progress_clears_progress_and_preserves_settings` asserts every settings value survives reset. | verified |

## Evidence paths

- `common/core/profile_schema.gd`
- `games/signal_garden/core/sg_profile_state.gd`
- `autoload/profile_store.gd`
- `project.godot`
- `tests/test_profile_schema.gd`
- `tests/test_sg_profile_state.gd`
- `tests/test_profile_store.gd`
- `tests/fixtures/profile/fixture_default.json`
- `tests/fixtures/profile/fixture_valid_full.json`
- `tests/fixtures/profile/fixture_invalid_values.json`
- `tests/fixtures/profile/fixture_malformed.json`
- `tests/fixtures/profile/fixture_non_object.json`
- `tests/fixtures/profile/fixture_future_version.json`
- `tests/fixtures/profile/fixture_invalid_structure.json`
- `tests/fixtures/profile/fixture_missing_version.json`
- Run artifact: `.gd-tools/artifacts/73c01ca82201446f859f7527965d9638/artifacts.json` (gitignored)

## Deviations

| File | Reason |
| --- | --- |
| `common/core/profile_schema.gd.uid` | Godot 4.8 generates `.uid` sidecars for new scripts during `godot --headless --path . --import`; committed alongside the script. |
| `games/signal_garden/core/sg_profile_state.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `autoload/profile_store.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `tests/test_profile_schema.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `tests/test_sg_profile_state.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `tests/test_profile_store.gd.uid` | Same Godot-generated `.uid` sidecar. |

No other files outside the phase Touches were changed. No product or design decisions were needed.

## Notes — public API and signals

### `ProfileSchema` (`common/core/profile_schema.gd`, `class_name ProfileSchema extends RefCounted`)

- Constants: `SCHEMA_VERSION = 1`, `CURRENT_SCHEMA_VERSION = SCHEMA_VERSION`, `DISPLAY_MODE_BORDERLESS = "borderless"`, `DISPLAY_MODE_WINDOWED = "windowed"`, `VALID_DISPLAY_MODES = ["borderless", "windowed"]`, `DEFAULT_DISPLAY_MODE = "borderless"`, `DEFAULT_VOLUME = 1.0`.
- `enum ErrorCode { NONE, MALFORMED_JSON, NON_OBJECT_ROOT, MISSING_SCHEMA_VERSION, INVALID_SCHEMA_VERSION, FUTURE_SCHEMA_VERSION, INVALID_STRUCTURE }`.
- Nested `ProfileError`: `code: int`, `path: String`, `message: String`, `_init(p_code, p_path, p_message)`, `is_error() -> bool`.
- Nested `ParseResult`: `profile: Variant`, `errors: Array[ProfileError]`, `is_ok() -> bool`, `has_error_code(code: int) -> bool`.
- Static pure functions:
  - `defaults() -> Dictionary`
  - `normalize(data: Dictionary) -> Dictionary`
  - `is_valid_display_mode(mode: String) -> bool`
  - `normalize_display_mode(value: Variant) -> String`
  - `parse_json(text: String) -> ParseResult`
  - `parse_dictionary(data: Dictionary) -> ParseResult`
  - `migrate(data: Dictionary) -> Dictionary`
  - `serialize(profile: Dictionary) -> String` — calls `normalize`, then `JSON.stringify(normalized, "\t", true) + "\n"` (sorted keys, tab indent, trailing newline; byte-stable round-trip).
- Structural validation reports paths such as `schema_version`, `settings`, `settings.audio`, `settings.accessibility`, `settings.display`, `games`, `games.signal_garden`. Missing sections normalize to defaults; unknown keys are dropped; invalid leaf values normalize silently. `schema_version` 1 only; future versions report `FUTURE_SCHEMA_VERSION`; other/missing versions normalize/fall back to defaults through `migrate`.

### `SgProfileState` (`games/signal_garden/core/sg_profile_state.gd`, `class_name SgProfileState extends RefCounted`)

- Constants: `VALID_LAST_MODES = ["cards", "sandbox"]`, `DEFAULT_LAST_MODE = "cards"`.
- Static pure functions:
  - `defaults() -> Dictionary`
  - `normalize(data: Variant) -> Dictionary`
  - `is_valid_last_mode(mode: String) -> bool`
  - `normalize_last_mode(value: Variant) -> String`
  - `normalize_last_card_id(value: Variant) -> String`
  - `normalize_string_list(value: Variant) -> Array`
  - `normalize_sandbox(value: Variant) -> Dictionary`
- `normalize_string_list` keeps only non-empty trimmed strings, drops non-strings, and deduplicates while preserving first-seen order. `normalize_sandbox` deep-copies a Dictionary and returns `{}` for wrong types.

### `ProfileStore` (`autoload/profile_store.gd`, autoload `ProfileStore="*res://autoload/profile_store.gd"` before `DisplayAdapter`)

- Signals: `profile_changed`, `settings_changed`, `progress_changed`.
- Constants: `DEFAULT_PROFILE_PATH = "user://profile.json"`, `BACKUP_SUFFIX = ".bak"`, `TEMP_SUFFIX = ".tmp"`.
- Path/profile API:
  - `set_profile_path(path: String) -> void` (empty resets to default; caller then calls `load_profile()` when needed)
  - `get_profile_path() -> String`
  - `get_profile() -> Dictionary` (deep copy)
  - `load_profile() -> bool`
  - `save_profile() -> bool`
- Settings accessors:
  - `get_master_volume() -> float`, `set_master_volume(volume: float) -> void`
  - `get_sfx_volume() -> float`, `set_sfx_volume(volume: float) -> void`
  - `get_ambient_volume() -> float`, `set_ambient_volume(volume: float) -> void`
  - `is_muted() -> bool`, `set_muted(muted: bool) -> void`
  - `is_reduced_motion() -> bool`, `set_reduced_motion(enabled: bool) -> void`
  - `is_signal_labels_enabled() -> bool`, `set_signal_labels_enabled(enabled: bool) -> void`
  - `get_display_mode() -> String`, `set_display_mode(mode: String) -> void`
- Progress accessors:
  - `get_completed_cards() -> Array[String]`
  - `get_unlocked_postcards() -> Array[String]`
  - `get_last_mode() -> String`
  - `get_last_card_id() -> String`
  - `get_sandbox() -> Dictionary` (deep copy), `set_sandbox(sandbox: Dictionary) -> void`
  - `record_card_complete(card_id: String, postcard_id: String) -> void`
  - `set_last_active(mode: String, card_id: String) -> void`
  - `reset_progress() -> void`
- Behavior notes:
  - `_init()` seeds defaults; `_ready()` calls `load_profile()`. Missing file returns `false` and leaves defaults without creating a file.
  - Clean valid read assigns normalized profile and never rewrites the file. Malformed JSON, non-object root, future/invalid schema version, integer-valued JSON numbers, invalid structures, or unreadable profile emit `push_warning`, copy original bytes to `<profile_path>.bak` via `FileAccess`, then write defaults back. If backup fails, warning only, original left in place, in-memory defaults remain usable.
  - `save_profile()` / autosave serialize normalized profile to `<profile_path>.tmp` (write + error check + close), then `DirAccess.rename_absolute` onto profile path; failures remove the temp file where applicable, log warning, return `false`, and keep in-memory state intact.
  - Mutations commit via normalized-candidate comparison. `settings_changed` emits when a settings mutation changes normalized content; `progress_changed` emits when a progress mutation changes normalized content; `profile_changed` emits when either changed. Every mutation calls save immediately; unchanged/idempotent mutations still save but do not emit duplicate signals.
  - `record_card_complete` trims inputs, ignores empty card ids (no save/signal), appends non-duplicate ids in order, and ignores empty postcard ids. `set_last_active` trims card id and normalizes invalid mode to `"cards"`. `reset_progress` resets `games.signal_garden` to `SgProfileState.defaults()` and preserves all settings.
  - `set_profile_path` uses `ProjectSettings.globalize_path` where needed; tests use `user://profile_store_test.json` and clean `<path>`, `<path>.bak`, `<path>.tmp` after each test.

### Verification notes

- An earlier verification run exposed lint ordering/line-length issues and three test expectation/engine-error issues (JSON `"{}"` is an object with missing version, key-order list ordering, wrong fixture comparison, and `DirAccess.copy_absolute` logging an engine error when backup destination is a directory). Backup implementation switched to byte-accurate `FileAccess` copy; tests corrected. Final exact verification chain passed with exit 0.

## Primary verification

- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-profile-postcards`
- **Base:** `2f3864ace7ca83f097d5c3812f49639ef32a9c9e`
- **Head:** `c488618574f77a5db41ac125f30ac9e4b366b04a`
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Exit code:** 0
- **Result:** PASS — format and lint clean; 301/301 tests passed in 4.50s; coverage 96.8% lines (min 80%) and 91.9% branches (min 70%); headless Godot 4.8 import clean. Guard checks confirm clean working tree, no state/secret violations, all changed files within Touches except documented Godot-generated `.uid` sidecars, evidence present, and squash guard eligible. Accepted deviations: six Godot-generated `.uid` sidecars for new scripts and tests.
