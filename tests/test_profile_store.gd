# gdlint: disable=max-public-methods,max-file-lines
extends GdToolsTest

## Tests for the runtime ProfileStore autoload (FR-3, NFR-1, NFR-2, NFR-6, AC-1..3).

const ProfileStoreScript := preload("res://autoload/profile_store.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const SgState := preload("res://games/signal_garden/core/sg_profile_state.gd")
const SgSandbox := preload("res://games/signal_garden/core/sg_sandbox_state.gd")

const TEST_PATH: String = "user://profile_store_test.json"
const FIXTURE_DIR_PATH: String = "res://tests/fixtures/profile"

var _profile_signals: int = 0
var _settings_signals: int = 0
var _progress_signals: int = 0


func before_each() -> void:
	_cleanup_path(TEST_PATH)


func after_each() -> void:
	_cleanup_path(TEST_PATH)


func test_autoload_registered_before_display_adapter() -> void:
	var project_text: String = FileAccess.get_file_as_string("res://project.godot")
	var store_entry: String = 'ProfileStore="*res://autoload/profile_store.gd"'
	var display_entry: String = 'DisplayAdapter="*res://autoload/display_adapter.gd"'
	var store_position: int = project_text.find(store_entry)
	var display_position: int = project_text.find(display_entry)
	assert_true(store_position >= 0, "ProfileStore autoload entry missing")
	assert_true(display_position >= 0, "DisplayAdapter autoload entry missing")
	assert_true(store_position < display_position, "ProfileStore must load before DisplayAdapter")
	assert_not_null(get_node_or_null("/root/ProfileStore"))
	assert_eq(ProfileStoreScript.DEFAULT_PROFILE_PATH, "user://profile.json")
	assert_eq(ProfileStoreScript.BACKUP_SUFFIX, ".bak")
	assert_eq(ProfileStoreScript.TEMP_SUFFIX, ".tmp")


func test_new_store_defaults_and_missing_file_load() -> void:
	var fresh: Variant = auto_free(ProfileStoreScript.new())
	assert_eq(fresh.get_profile_path(), "user://profile.json")
	assert_eq(fresh.get_profile(), ProfileSchemaCore.defaults())
	assert_eq(fresh.get_master_volume(), 1.0)
	assert_eq(fresh.get_display_mode(), "borderless")
	fresh.set_profile_path(TEST_PATH)
	assert_eq(fresh.get_profile_path(), TEST_PATH)
	assert_false(fresh.load_profile())
	assert_eq(fresh.get_profile(), ProfileSchemaCore.defaults())
	assert_eq(fresh.get_completed_cards(), [])
	assert_eq(fresh.get_unlocked_postcards(), [])
	assert_eq(fresh.get_last_mode(), "cards")
	assert_eq(fresh.get_last_card_id(), "")
	assert_eq(fresh.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_eq(fresh.get_sandbox_seed(), "blank")
	assert_eq(fresh.get_sandbox_tiles(), [] as Array[Dictionary])
	assert_eq(typeof(fresh.get_sandbox_tiles()), TYPE_ARRAY)
	assert_false(FileAccess.file_exists(TEST_PATH))
	assert_false(FileAccess.file_exists(TEST_PATH + ".bak"))
	assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"))
	fresh.set_profile_path("")
	assert_eq(fresh.get_profile_path(), "user://profile.json")


func test_ready_loads_profile_from_injected_path() -> void:
	var seed_profile: Dictionary = ProfileSchemaCore.defaults()
	seed_profile["settings"]["audio"]["master"] = 0.5
	seed_profile["settings"]["display"]["mode"] = "windowed"
	_write_text(TEST_PATH, ProfileSchemaCore.serialize(seed_profile))
	var store: Variant = ProfileStoreScript.new()
	store.set_profile_path(TEST_PATH)
	add_child_auto_free(store)
	assert_eq(store.get_master_volume(), 0.5)
	assert_eq(store.get_display_mode(), "windowed")
	assert_false(FileAccess.file_exists(TEST_PATH + ".bak"))


func test_round_trip_settings_progress_and_atomic_save() -> void:
	var store: Variant = _new_store()
	store.set_master_volume(0.35)
	store.set_sfx_volume(0.6)
	store.set_ambient_volume(0.2)
	store.set_muted(true)
	store.set_reduced_motion(true)
	store.set_signal_labels_enabled(true)
	store.set_display_mode("windowed")
	store.record_card_complete("card_01", "postcard_01")
	store.record_card_complete("card_02", "postcard_02")
	store.set_last_active("sandbox", "  card_02  ")
	var expected_sandbox: Dictionary = {
		"seed": "crossroads",
		"tiles":
		[
			{
				"x": 2,
				"y": 2,
				"type": "filter",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "light",
			},
			{
				"x": 4,
				"y": 4,
				"type": "valve",
				"rotation": 2,
				"valve_open": false,
				"filter_channel": "water",
			},
		],
	}
	(
		store
		. set_sandbox(
			{
				"seed": "crossroads",
				"unknown": "drop",
				"tiles":
				[
					{
						"x": 4,
						"y": 4,
						"type": "valve",
						"rotation": 2,
						"valve_open": false,
						"filter_channel": "water",
					},
					{"x": 2, "y": 2, "type": "filter", "rotation": 1, "filter_channel": "light"},
				],
			}
		)
	)
	assert_true(FileAccess.file_exists(TEST_PATH))
	assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"))
	assert_false(FileAccess.file_exists(TEST_PATH + ".bak"))
	var first_text: String = _read_text(TEST_PATH)
	var parsed: Variant = ProfileSchemaCore.parse_json(first_text)
	assert_true(parsed.is_ok(), "saved profile should be valid schema v1")
	assert_eq(parsed.profile["schema_version"], 1)
	assert_eq(
		parsed.profile["settings"]["audio"],
		{
			"master": 0.35,
			"sfx": 0.6,
			"ambient": 0.2,
			"muted": true,
		}
	)
	assert_eq(
		parsed.profile["settings"]["accessibility"],
		{
			"reduced_motion": true,
			"signal_labels": true,
		}
	)
	assert_eq(parsed.profile["settings"]["display"], {"mode": "windowed"})
	var saved_state: Dictionary = parsed.profile["games"]["signal_garden"]
	assert_eq(saved_state["completed_cards"], ["card_01", "card_02"])
	assert_eq(saved_state["unlocked_postcards"], ["postcard_01", "postcard_02"])
	assert_eq(saved_state["last_mode"], "sandbox")
	assert_eq(saved_state["last_card_id"], "card_02")
	assert_eq(saved_state["sandbox"], expected_sandbox)
	assert_eq(first_text, ProfileSchemaCore.serialize(parsed.profile))
	var second: Variant = _new_store()
	assert_true(second.load_profile())
	assert_eq(second.get_master_volume(), 0.35)
	assert_eq(second.get_sfx_volume(), 0.6)
	assert_eq(second.get_ambient_volume(), 0.2)
	assert_true(second.is_muted())
	assert_true(second.is_reduced_motion())
	assert_true(second.is_signal_labels_enabled())
	assert_eq(second.get_display_mode(), "windowed")
	assert_eq(second.get_completed_cards(), ["card_01", "card_02"])
	assert_eq(typeof(second.get_completed_cards()), TYPE_ARRAY)
	assert_eq(second.get_unlocked_postcards(), ["postcard_01", "postcard_02"])
	assert_eq(second.get_last_mode(), "sandbox")
	assert_eq(second.get_last_card_id(), "card_02")
	assert_eq(second.get_sandbox(), expected_sandbox)
	assert_eq(second.get_sandbox_seed(), "crossroads")
	assert_eq(second.get_sandbox_tiles(), expected_sandbox["tiles"])
	assert_true(second.save_profile())
	assert_eq(_read_text(TEST_PATH), first_text, "re-save must be byte-stable")
	var exposed: Dictionary = second.get_profile()
	exposed["settings"]["audio"]["master"] = 0.0
	exposed["games"]["signal_garden"]["completed_cards"].append("hacked")
	exposed["games"]["signal_garden"]["sandbox"]["tiles"][0]["x"] = 99
	assert_eq(second.get_master_volume(), 0.35, "get_profile must return a deep copy")
	assert_eq(second.get_completed_cards(), ["card_01", "card_02"])
	assert_eq(second.get_sandbox(), expected_sandbox)
	var exposed_tiles: Array[Dictionary] = second.get_sandbox_tiles()
	exposed_tiles[0]["x"] = 99
	assert_eq(second.get_sandbox_tiles(), expected_sandbox["tiles"])
	second.set_muted(false)
	var third: Variant = _new_store()
	assert_true(third.load_profile())
	assert_false(third.is_muted())
	assert_eq(third.get_master_volume(), 0.35)


func test_corrupt_and_future_profiles_recover_with_backup() -> void:
	var cases: Array[String] = [
		"fixture_malformed.json",
		"fixture_non_object.json",
		"fixture_missing_version.json",
		"fixture_future_version.json",
		"fixture_invalid_structure.json",
	]
	for fixture_name: String in cases:
		_cleanup_path(TEST_PATH)
		var original: String = _fixture_text(fixture_name)
		_write_text(TEST_PATH, original)
		var store: Variant = _new_store(TEST_PATH, false)
		assert_false(store.load_profile(), "%s should recover to defaults" % fixture_name)
		assert_eq(store.get_profile(), ProfileSchemaCore.defaults(), fixture_name)
		assert_true(FileAccess.file_exists(TEST_PATH + ".bak"), fixture_name)
		assert_eq(
			_read_text(TEST_PATH + ".bak"), original, "%s backup must be exact" % fixture_name
		)
		assert_true(FileAccess.file_exists(TEST_PATH), fixture_name)
		var rewritten: Variant = ProfileSchemaCore.parse_json(_read_text(TEST_PATH))
		assert_true(rewritten.is_ok(), "%s rewritten file should be valid" % fixture_name)
		assert_eq(rewritten.profile, ProfileSchemaCore.defaults(), fixture_name)
		assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"), fixture_name)
		store.set_master_volume(0.4)
		assert_eq(_disk_profile()["settings"]["audio"]["master"], 0.4, fixture_name)
		assert_eq(_read_text(TEST_PATH + ".bak"), original, fixture_name)


func test_backup_failure_does_not_crash_or_overwrite_original() -> void:
	var original: String = _fixture_text("fixture_future_version.json")
	_write_text(TEST_PATH, original)
	var backup_directory: String = _abs(TEST_PATH + ".bak")
	assert_eq(DirAccess.make_dir_absolute(backup_directory), OK)
	var store: Variant = _new_store(TEST_PATH, false)
	assert_false(store.load_profile())
	assert_eq(store.get_profile(), ProfileSchemaCore.defaults())
	assert_eq(_read_text(TEST_PATH), original, "unbacked original must remain untouched")
	assert_true(DirAccess.dir_exists_absolute(backup_directory))
	assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"))


func test_clean_read_does_not_rewrite_file() -> void:
	var non_canonical: String = '{"schema_version":1,"settings":{"audio":{"master":0.5}},"x":1}\n'
	_write_text(TEST_PATH, non_canonical)
	var store: Variant = _new_store(TEST_PATH, false)
	assert_true(store.load_profile())
	assert_eq(store.get_master_volume(), 0.5)
	assert_eq(_read_text(TEST_PATH), non_canonical, "clean read must not rewrite the file")
	assert_false(FileAccess.file_exists(TEST_PATH + ".bak"))
	assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"))
	assert_true(store.save_profile())
	var saved_text: String = _read_text(TEST_PATH)
	assert_false(saved_text.contains("unknown"))
	assert_eq(_disk_profile(), store.get_profile())
	var invalid_values: String = _fixture_text("fixture_invalid_values.json")
	_cleanup_path(TEST_PATH)
	_write_text(TEST_PATH, invalid_values)
	var normalized_store: Variant = _new_store(TEST_PATH, false)
	assert_true(normalized_store.load_profile())
	assert_eq(normalized_store.get_profile(), ProfileSchemaCore.defaults())
	assert_eq(_read_text(TEST_PATH), invalid_values)
	assert_false(FileAccess.file_exists(TEST_PATH + ".bak"))


func test_valid_fixture_loads_and_saves_canonically() -> void:
	_write_text(TEST_PATH, _fixture_text("fixture_valid_full.json"))
	var store: Variant = _new_store(TEST_PATH, false)
	assert_true(store.load_profile())
	assert_eq(store.get_master_volume(), 0.35)
	assert_eq(store.get_sfx_volume(), 0.6)
	assert_eq(store.get_ambient_volume(), 0.2)
	assert_true(store.is_muted())
	assert_true(store.is_reduced_motion())
	assert_true(store.is_signal_labels_enabled())
	assert_eq(store.get_display_mode(), "windowed")
	assert_eq(store.get_completed_cards(), ["card_01", "card_02", "card_03"])
	assert_eq(store.get_unlocked_postcards(), ["postcard_01", "postcard_02"])
	assert_eq(store.get_last_mode(), "sandbox")
	assert_eq(store.get_last_card_id(), "card_03")
	assert_eq(
		store.get_sandbox(),
		{
			"seed": "crossroads",
			"tiles":
			[
				{
					"x": 2,
					"y": 2,
					"type": "filter",
					"rotation": 1,
					"valve_open": true,
					"filter_channel": "light",
				},
				{
					"x": 4,
					"y": 4,
					"type": "valve",
					"rotation": 2,
					"valve_open": false,
					"filter_channel": "water",
				},
			],
		}
	)
	assert_eq(store.get_sandbox_seed(), "crossroads")
	assert_eq(store.get_sandbox_tiles().size(), 2)
	assert_true(store.save_profile())
	var saved_text: String = _read_text(TEST_PATH)
	assert_false(saved_text.contains("unknown"))
	assert_eq(saved_text, ProfileSchemaCore.serialize(store.get_profile()))
	var reloaded: Variant = _new_store(TEST_PATH, false)
	assert_true(reloaded.load_profile())
	assert_eq(reloaded.get_profile(), store.get_profile())


func test_signals_and_autosave_on_every_mutation() -> void:
	var store: Variant = _new_store()
	_connect_counts(store)
	assert_eq(_profile_signals, 0)
	assert_eq(_settings_signals, 0)
	assert_eq(_progress_signals, 0)
	assert_false(FileAccess.file_exists(TEST_PATH))
	store.set_master_volume(0.4)
	assert_eq(_settings_signals, 1)
	assert_eq(_profile_signals, 1)
	assert_eq(_progress_signals, 0)
	assert_eq(_disk_profile()["settings"]["audio"]["master"], 0.4)
	store.set_master_volume(0.4)
	assert_eq(_settings_signals, 1, "no change signal for equal value")
	assert_eq(_profile_signals, 1)
	assert_eq(_disk_profile()["settings"]["audio"]["master"], 0.4)
	store.set_sfx_volume(0.5)
	assert_eq(_settings_signals, 2)
	assert_eq(_profile_signals, 2)
	assert_eq(_disk_profile()["settings"]["audio"]["sfx"], 0.5)
	store.set_ambient_volume(0.3)
	assert_eq(_settings_signals, 3)
	assert_eq(_profile_signals, 3)
	assert_eq(_disk_profile()["settings"]["audio"]["ambient"], 0.3)
	store.set_muted(true)
	assert_eq(_settings_signals, 4)
	assert_eq(_profile_signals, 4)
	assert_true(_disk_profile()["settings"]["audio"]["muted"])
	store.set_reduced_motion(true)
	assert_eq(_settings_signals, 5)
	assert_eq(_profile_signals, 5)
	assert_true(_disk_profile()["settings"]["accessibility"]["reduced_motion"])
	store.set_signal_labels_enabled(true)
	assert_eq(_settings_signals, 6)
	assert_eq(_profile_signals, 6)
	assert_true(_disk_profile()["settings"]["accessibility"]["signal_labels"])
	store.set_display_mode("windowed")
	assert_eq(_settings_signals, 7)
	assert_eq(_profile_signals, 7)
	assert_eq(_disk_profile()["settings"]["display"]["mode"], "windowed")
	store.record_card_complete("card_01", "postcard_01")
	assert_eq(_progress_signals, 1)
	assert_eq(_profile_signals, 8)
	assert_eq(_disk_profile()["games"]["signal_garden"]["completed_cards"], ["card_01"])
	store.set_last_active("sandbox", "card_01")
	assert_eq(_progress_signals, 2)
	assert_eq(_profile_signals, 9)
	assert_eq(_disk_profile()["games"]["signal_garden"]["last_mode"], "sandbox")
	store.set_sandbox({"seed": "two_brooks"})
	assert_eq(_progress_signals, 3)
	assert_eq(_profile_signals, 10)
	assert_eq(
		_disk_profile()["games"]["signal_garden"]["sandbox"],
		SgSandbox.default_for_seed("two_brooks")
	)
	store.reset_progress()
	assert_eq(_progress_signals, 4)
	assert_eq(_profile_signals, 11)
	assert_eq(_settings_signals, 7)
	var saved: Dictionary = _disk_profile()
	assert_eq(saved["games"]["signal_garden"], SgState.defaults())
	assert_eq(saved["settings"]["audio"]["master"], 0.4)
	assert_true(saved["settings"]["audio"]["muted"])
	assert_eq(saved["settings"]["display"]["mode"], "windowed")


func test_noop_commits_skip_disk_writes_and_explicit_save_still_writes() -> void:
	var store: Variant = _new_store(TEST_PATH, false)
	_connect_counts(store)
	_profile_signals = 0
	_settings_signals = 0
	_progress_signals = 0
	assert_false(store.load_profile())
	# A no-op commit on a missing file must not create the profile or emit signals.
	store.set_master_volume(1.0)
	assert_false(FileAccess.file_exists(TEST_PATH))
	assert_eq(_profile_signals, 0)
	assert_eq(_settings_signals, 0)
	assert_eq(_progress_signals, 0)
	store.set_master_volume(0.4)
	store.record_card_complete("card_a", "postcard_a")
	store.set_last_active("cards", "card_a")
	store.set_sandbox({"seed": "two_brooks"})
	assert_eq(_profile_signals, 4)
	assert_eq(_settings_signals, 1)
	assert_eq(_progress_signals, 3)
	assert_true(store.save_profile())
	var canonical: String = _read_text(TEST_PATH)
	assert_eq(canonical, ProfileSchemaCore.serialize(store.get_profile()))
	var sentinel: String = '{"schema_version":1,"sentinel":"do-not-overwrite"}\n'
	_write_text(TEST_PATH, sentinel)
	# Byte-identical no-op commits across settings, progress, and sandbox skip the write.
	store.set_master_volume(0.4)
	store.record_card_complete("card_a", "postcard_a")
	store.set_last_active("cards", "card_a")
	store.set_sandbox(store.get_sandbox())
	assert_eq(_read_text(TEST_PATH), sentinel, "no-op commits must not rewrite disk")
	assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"))
	assert_false(FileAccess.file_exists(TEST_PATH + ".bak"))
	assert_eq(_profile_signals, 4)
	assert_eq(_settings_signals, 1)
	assert_eq(_progress_signals, 3)
	# Explicit save always writes, even when the in-memory profile is unchanged.
	assert_true(store.save_profile())
	assert_eq(_read_text(TEST_PATH), canonical, "explicit save must rewrite canonical profile")
	assert_eq(_profile_signals, 4)


func test_setter_normalization_and_invalid_inputs() -> void:
	var store: Variant = _new_store()
	store.set_master_volume(0.4)
	store.set_master_volume(1.5)
	assert_eq(store.get_master_volume(), 1.0)
	store.set_master_volume(-0.5)
	assert_eq(store.get_master_volume(), 1.0)
	store.set_sfx_volume(NAN)
	assert_eq(store.get_sfx_volume(), 1.0)
	store.set_ambient_volume(INF)
	assert_eq(store.get_ambient_volume(), 1.0)
	store.set_display_mode("fullscreen")
	assert_eq(store.get_display_mode(), "borderless")
	store.set_display_mode(" windowed ")
	assert_eq(store.get_display_mode(), "windowed")
	store.set_display_mode("bogus")
	assert_eq(store.get_display_mode(), "borderless")
	var reloaded: Variant = _new_store()
	assert_true(reloaded.load_profile())
	assert_eq(reloaded.get_profile(), store.get_profile())
	_cleanup_path(TEST_PATH)
	var progress_store: Variant = _new_store()
	_connect_counts(progress_store)
	progress_store.record_card_complete("   ", "postcard_x")
	assert_false(FileAccess.file_exists(TEST_PATH))
	assert_eq(progress_store.get_completed_cards(), [])
	assert_eq(progress_store.get_unlocked_postcards(), [])
	assert_eq(_profile_signals, 0)
	assert_eq(_progress_signals, 0)
	progress_store.record_card_complete("card_01", "   ")
	assert_eq(progress_store.get_completed_cards(), ["card_01"])
	assert_eq(progress_store.get_unlocked_postcards(), [])
	assert_true(FileAccess.file_exists(TEST_PATH))
	progress_store.set_last_active("cinema", "  card_09  ")
	assert_eq(progress_store.get_last_mode(), "cards")
	assert_eq(progress_store.get_last_card_id(), "card_09")
	progress_store.set_last_active("sandbox", "   ")
	assert_eq(progress_store.get_last_mode(), "sandbox")
	assert_eq(progress_store.get_last_card_id(), "")
	assert_eq(_disk_profile()["games"]["signal_garden"]["last_mode"], "sandbox")
	assert_eq(_disk_profile()["games"]["signal_garden"]["last_card_id"], "")


func test_sandbox_accessors_normalize_autosave_and_emit_signals() -> void:
	var store: Variant = _new_store()
	_connect_counts(store)
	store.set_sandbox({"seed": "two_brooks"})
	assert_eq(store.get_sandbox_seed(), "two_brooks")
	assert_eq(store.get_sandbox_tiles(), SgSandbox.default_for_seed("two_brooks")["tiles"])
	assert_eq(_progress_signals, 1)
	assert_eq(_profile_signals, 1)
	assert_eq(_disk_profile()["games"]["signal_garden"]["sandbox"], store.get_sandbox())
	(
		store
		. set_sandbox_layout(
			"quiet_corner",
			[
				{"x": 4, "y": 4, "type": "gate", "extra": "drop"},
				"bad entry",
				{"x": 2, "y": 2, "type": "valve", "rotation": 3, "valve_open": false},
				{"x": 2, "y": 2, "type": "elbow"},
				{"x": 2, "y": 3, "type": "straight"},
				{"x": -1, "y": 0, "type": "straight"},
			]
		)
	)
	var expected_quiet: Dictionary = {
		"seed": "quiet_corner",
		"tiles":
		[
			{
				"x": 2,
				"y": 2,
				"type": "valve",
				"rotation": 3,
				"valve_open": false,
				"filter_channel": "water",
			},
			{
				"x": 4,
				"y": 4,
				"type": "gate",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water",
			},
		],
	}
	assert_eq(store.get_sandbox(), expected_quiet)
	assert_eq(_progress_signals, 2)
	assert_eq(_profile_signals, 2)
	assert_eq(_disk_profile()["games"]["signal_garden"]["sandbox"], expected_quiet)
	var exposed_tiles: Array[Dictionary] = store.get_sandbox_tiles()
	exposed_tiles[0]["x"] = 99
	assert_eq(store.get_sandbox(), expected_quiet, "get_sandbox_tiles must be a deep copy")
	store.set_sandbox_layout("quiet_corner", expected_quiet["tiles"].duplicate(true))
	assert_eq(_progress_signals, 2, "equal layout must not emit signals")
	assert_eq(_profile_signals, 2)
	store.set_sandbox({"seed": "quiet_corner", "tiles": []})
	assert_eq(store.get_sandbox(), {"seed": "quiet_corner", "tiles": []})
	assert_eq(store.get_sandbox_tiles(), [] as Array[Dictionary])
	assert_eq(_progress_signals, 3)
	assert_eq(_profile_signals, 3)
	store.set_sandbox({"seed": 7, "notes": {"draft": true}})
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_eq(_progress_signals, 4)
	assert_eq(_profile_signals, 4)
	store.set_sandbox({"seed": 7})
	assert_eq(_progress_signals, 4, "normalized default must not emit signals")
	assert_eq(_profile_signals, 4)
	store.set_sandbox_layout("unknown_seed", [{"x": 1, "y": 1, "type": "straight"}])
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_eq(_progress_signals, 4)
	assert_eq(_profile_signals, 4)
	store.set_sandbox_layout("blank", [{"x": 0, "y": 0, "type": "elbow", "rotation": 2}])
	var expected_blank: Dictionary = {
		"seed": "blank",
		"tiles":
		[
			{
				"x": 0,
				"y": 0,
				"type": "elbow",
				"rotation": 2,
				"valve_open": true,
				"filter_channel": "water",
			}
		],
	}
	assert_eq(store.get_sandbox(), expected_blank)
	assert_eq(store.get_sandbox_seed(), "blank")
	assert_eq(store.get_sandbox_tiles(), expected_blank["tiles"])
	assert_eq(_progress_signals, 5)
	assert_eq(_profile_signals, 5)
	assert_eq(_settings_signals, 0)
	var reopened: Variant = _new_store()
	assert_true(reopened.load_profile())
	assert_eq(reopened.get_sandbox(), expected_blank)
	assert_eq(_disk_profile()["games"]["signal_garden"]["sandbox"], expected_blank)


func test_record_card_complete_idempotent_order_and_persistence() -> void:
	var store: Variant = _new_store()
	_connect_counts(store)
	store.record_card_complete("card_a", "postcard_a")
	store.record_card_complete("card_b", "postcard_b")
	store.record_card_complete("card_a", "postcard_a")
	store.record_card_complete(" card_c ", "  ")
	store.record_card_complete("card_b", "postcard_b")
	assert_eq(store.get_completed_cards(), ["card_a", "card_b", "card_c"])
	assert_eq(store.get_unlocked_postcards(), ["postcard_a", "postcard_b"])
	assert_eq(_progress_signals, 3)
	assert_eq(_profile_signals, 3)
	var saved: Dictionary = _disk_profile()
	assert_eq(saved["games"]["signal_garden"]["completed_cards"], ["card_a", "card_b", "card_c"])
	assert_eq(saved["games"]["signal_garden"]["unlocked_postcards"], ["postcard_a", "postcard_b"])
	var reopened: Variant = _new_store()
	assert_true(reopened.load_profile())
	assert_eq(reopened.get_completed_cards(), ["card_a", "card_b", "card_c"])
	assert_eq(reopened.get_unlocked_postcards(), ["postcard_a", "postcard_b"])
	reopened.record_card_complete("card_a", "postcard_c")
	assert_eq(reopened.get_completed_cards(), ["card_a", "card_b", "card_c"])
	assert_eq(reopened.get_unlocked_postcards(), ["postcard_a", "postcard_b", "postcard_c"])
	assert_eq(_profile_signals, 3)
	assert_eq(_progress_signals, 3)


func test_set_last_active_validates_mode_and_persists() -> void:
	var store: Variant = _new_store()
	_connect_counts(store)
	store.set_last_active("sandbox", "  card_07  ")
	assert_eq(store.get_last_mode(), "sandbox")
	assert_eq(store.get_last_card_id(), "card_07")
	assert_eq(_disk_profile()["games"]["signal_garden"]["last_mode"], "sandbox")
	assert_eq(_disk_profile()["games"]["signal_garden"]["last_card_id"], "card_07")
	store.set_last_active("bogus", "card_08")
	assert_eq(store.get_last_mode(), "cards")
	assert_eq(store.get_last_card_id(), "card_08")
	assert_eq(_progress_signals, 2)
	store.set_last_active(" cards ", "card_08")
	assert_eq(store.get_last_mode(), "cards")
	assert_eq(_progress_signals, 2)
	var reopened: Variant = _new_store()
	assert_true(reopened.load_profile())
	assert_eq(reopened.get_last_mode(), "cards")
	assert_eq(reopened.get_last_card_id(), "card_08")


func test_reset_progress_clears_progress_and_preserves_settings() -> void:
	var store: Variant = _new_store()
	store.set_master_volume(0.25)
	store.set_sfx_volume(0.5)
	store.set_ambient_volume(0.75)
	store.set_muted(true)
	store.set_reduced_motion(true)
	store.set_signal_labels_enabled(true)
	store.set_display_mode("windowed")
	store.record_card_complete("card_a", "postcard_a")
	store.record_card_complete("card_b", "postcard_b")
	store.set_last_active("sandbox", "card_b")
	store.set_sandbox({"seed": 42, "note": "keep out of settings"})
	(
		store
		. set_sandbox_layout(
			"crossroads",
			[
				{
					"x": 2,
					"y": 2,
					"type": "filter",
					"rotation": 1,
					"valve_open": true,
					"filter_channel": "light",
				}
			]
		)
	)
	_connect_counts(store)
	store.reset_progress()
	assert_eq(_progress_signals, 1)
	assert_eq(_profile_signals, 1)
	assert_eq(_settings_signals, 0)
	assert_eq(store.get_completed_cards(), [])
	assert_eq(store.get_unlocked_postcards(), [])
	assert_eq(store.get_last_mode(), "cards")
	assert_eq(store.get_last_card_id(), "")
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_eq(store.get_sandbox_seed(), "blank")
	assert_eq(store.get_sandbox_tiles().size(), 0)
	assert_eq(store.get_master_volume(), 0.25)
	assert_eq(store.get_sfx_volume(), 0.5)
	assert_eq(store.get_ambient_volume(), 0.75)
	assert_true(store.is_muted())
	assert_true(store.is_reduced_motion())
	assert_true(store.is_signal_labels_enabled())
	assert_eq(store.get_display_mode(), "windowed")
	var saved: Dictionary = _disk_profile()
	assert_eq(saved["games"]["signal_garden"], SgState.defaults())
	assert_eq(
		saved["settings"]["audio"],
		{
			"master": 0.25,
			"sfx": 0.5,
			"ambient": 0.75,
			"muted": true,
		}
	)
	assert_eq(
		saved["settings"]["accessibility"],
		{
			"reduced_motion": true,
			"signal_labels": true,
		}
	)
	assert_eq(saved["settings"]["display"], {"mode": "windowed"})
	var reopened: Variant = _new_store()
	assert_true(reopened.load_profile())
	assert_eq(reopened.get_profile(), store.get_profile())
	store.reset_progress()
	assert_eq(_progress_signals, 1)
	assert_eq(_profile_signals, 1)
	store.record_card_complete("card_a", "postcard_a")
	assert_eq(store.get_completed_cards(), ["card_a"])
	assert_eq(store.get_unlocked_postcards(), ["postcard_a"])
	assert_eq(_progress_signals, 2)


func test_save_failure_keeps_memory_usable_and_cleans_temp() -> void:
	var missing_parent_path: String = "user://profile_store_missing_dir/profile.json"
	var store: Variant = auto_free(ProfileStoreScript.new())
	store.set_profile_path(missing_parent_path)
	assert_false(store.load_profile())
	assert_false(store.save_profile())
	store.set_master_volume(0.25)
	assert_eq(store.get_master_volume(), 0.25)
	store.set_sfx_volume(0.3)
	assert_eq(store.get_sfx_volume(), 0.3)
	assert_eq(store.get_display_mode(), "borderless")
	assert_false(FileAccess.file_exists(missing_parent_path))
	assert_false(FileAccess.file_exists(missing_parent_path + ".tmp"))
	assert_false(DirAccess.dir_exists_absolute(_abs("user://profile_store_missing_dir")))
	_write_text(TEST_PATH, ProfileSchemaCore.serialize(ProfileSchemaCore.defaults()))
	assert_eq(DirAccess.make_dir_absolute(_abs(TEST_PATH + ".tmp")), OK)
	var blocked: Variant = _new_store(TEST_PATH, false)
	assert_true(blocked.load_profile())
	blocked.set_master_volume(0.5)
	assert_eq(blocked.get_master_volume(), 0.5)
	assert_eq(_disk_profile()["settings"]["audio"]["master"], 1.0)
	assert_eq(_read_text(TEST_PATH), ProfileSchemaCore.serialize(ProfileSchemaCore.defaults()))
	assert_true(DirAccess.dir_exists_absolute(_abs(TEST_PATH + ".tmp")))


func test_load_directory_path_is_safe() -> void:
	assert_eq(DirAccess.make_dir_absolute(_abs(TEST_PATH)), OK)
	var store: Variant = _new_store(TEST_PATH, false)
	assert_false(store.load_profile())
	assert_eq(store.get_profile(), ProfileSchemaCore.defaults())


func _new_store(path: String = TEST_PATH, load_now: bool = true) -> Variant:
	var store: Variant = auto_free(ProfileStoreScript.new())
	store.set_profile_path(path)
	if load_now:
		store.load_profile()
	return store


func _connect_counts(store: Variant) -> void:
	assert_eq(store.connect("profile_changed", _on_profile_changed), OK)
	assert_eq(store.connect("settings_changed", _on_settings_changed), OK)
	assert_eq(store.connect("progress_changed", _on_progress_changed), OK)


func _on_profile_changed() -> void:
	_profile_signals += 1


func _on_settings_changed() -> void:
	_settings_signals += 1


func _on_progress_changed() -> void:
	_progress_signals += 1


func _disk_profile() -> Dictionary:
	var result: Variant = ProfileSchemaCore.parse_json(_read_text(TEST_PATH))
	assert_true(result.is_ok(), "disk profile should parse")
	if result.profile is Dictionary:
		return result.profile
	return {}


func _fixture_text(name: String) -> String:
	return FileAccess.get_file_as_string("%s/%s" % [FIXTURE_DIR_PATH, name])


func _write_text(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	assert_not_null(file, "could not open test file %s" % path)
	file.store_string(text)
	file.close()


func _read_text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _abs(path: String) -> String:
	return ProjectSettings.globalize_path(path)


func _cleanup_path(path: String) -> void:
	for candidate: String in [path, path + ".bak", path + ".tmp"]:
		var absolute_path: String = _abs(candidate)
		if FileAccess.file_exists(candidate) or DirAccess.dir_exists_absolute(absolute_path):
			DirAccess.remove_absolute(absolute_path)
