# gdlint: disable=max-public-methods,max-file-lines
extends GdToolsTest

## Tests for the pure profile schema v1 model (FR-1, FR-2, NFR-1, NFR-2, AC-1).

const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const SgState := preload("res://games/signal_garden/core/sg_profile_state.gd")

const FIXTURE_DIR_PATH: String = "res://tests/fixtures/profile"
const SCHEMA_SCRIPT_PATH: String = "res://common/core/profile_schema.gd"
const FORBIDDEN_TOKENS: Array[String] = [
	"SceneTree",
	"Node",
	"get_tree",
	"autoload",
	"FileAccess",
	"DirAccess",
	"HTTPRequest",
	"HTTPClient",
	"TCPServer",
	"StreamPeer",
	"RandomNumberGenerator",
	"randf",
	"randi",
	"store_string",
	"make_dir",
]


func test_defaults_shape_and_types() -> void:
	var profile: Dictionary = ProfileSchemaCore.defaults()
	assert_eq(profile.size(), 3)
	assert_eq(profile["schema_version"], 1)
	assert_eq(typeof(profile["schema_version"]), TYPE_INT)
	var settings: Dictionary = profile["settings"]
	assert_eq(settings.size(), 3)
	var audio: Dictionary = settings["audio"]
	assert_eq(audio, {"master": 1.0, "sfx": 1.0, "ambient": 1.0, "muted": false})
	assert_eq(typeof(audio["master"]), TYPE_FLOAT)
	assert_eq(typeof(audio["sfx"]), TYPE_FLOAT)
	assert_eq(typeof(audio["ambient"]), TYPE_FLOAT)
	assert_eq(typeof(audio["muted"]), TYPE_BOOL)
	var accessibility: Dictionary = settings["accessibility"]
	assert_eq(accessibility, {"reduced_motion": false, "signal_labels": false})
	assert_eq(typeof(accessibility["reduced_motion"]), TYPE_BOOL)
	assert_eq(typeof(accessibility["signal_labels"]), TYPE_BOOL)
	assert_eq(settings["display"], {"mode": "borderless"})
	assert_eq(ProfileSchemaCore.SCHEMA_VERSION, 1)
	assert_eq(ProfileSchemaCore.CURRENT_SCHEMA_VERSION, 1)
	assert_eq(ProfileSchemaCore.DEFAULT_VOLUME, 1.0)
	assert_eq(ProfileSchemaCore.DEFAULT_DISPLAY_MODE, "borderless")
	assert_eq(ProfileSchemaCore.DISPLAY_MODE_BORDERLESS, "borderless")
	assert_eq(ProfileSchemaCore.DISPLAY_MODE_WINDOWED, "windowed")
	assert_eq(ProfileSchemaCore.VALID_DISPLAY_MODES, ["borderless", "windowed"])
	var games: Dictionary = profile["games"]
	assert_eq(games.size(), 1)
	assert_eq(games["signal_garden"], SgState.defaults())
	assert_eq(profile, ProfileSchemaCore.normalize({}))


func test_parse_valid_full_fixture_normalizes_and_keeps_sandbox() -> void:
	var result: Variant = ProfileSchemaCore.parse_json(_fixture_text("fixture_valid_full.json"))
	assert_true(result.is_ok(), _error_summary(result))
	assert_true(result.errors.is_empty())
	var profile: Dictionary = result.profile
	assert_eq(profile["schema_version"], 1)
	assert_eq(
		profile["settings"]["audio"],
		{
			"master": 0.35,
			"sfx": 0.6,
			"ambient": 0.2,
			"muted": true,
		}
	)
	assert_eq(typeof(profile["settings"]["audio"]["master"]), TYPE_FLOAT)
	assert_eq(
		profile["settings"]["accessibility"],
		{
			"reduced_motion": true,
			"signal_labels": true,
		}
	)
	assert_eq(profile["settings"]["display"], {"mode": "windowed"})
	assert_false(profile["settings"].has("unknown_setting"))
	var signal_garden: Dictionary = profile["games"]["signal_garden"]
	assert_eq(signal_garden["completed_cards"], ["card_01", "card_02", "card_03"])
	assert_eq(signal_garden["unlocked_postcards"], ["postcard_01", "postcard_02"])
	assert_eq(signal_garden["last_mode"], "sandbox")
	assert_eq(signal_garden["last_card_id"], "card_03")
	assert_eq(
		signal_garden["sandbox"],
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
	assert_false(signal_garden.has("unknown_progress"))
	assert_eq(profile["games"].size(), 1)
	assert_false(profile.has("unknown_root"))


func test_invalid_value_fixture_normalizes_to_defaults() -> void:
	var result: Variant = ProfileSchemaCore.parse_json(_fixture_text("fixture_invalid_values.json"))
	assert_true(result.is_ok(), _error_summary(result))
	assert_eq(result.profile, ProfileSchemaCore.defaults())
	assert_eq(
		(
			ProfileSchemaCore
			. normalize(
				{
					"settings":
					{
						"audio": {"master": 2.0, "sfx": -0.01, "ambient": NAN, "muted": 1},
						"accessibility": {"reduced_motion": "true", "signal_labels": 0},
						"display": {"mode": "windowed "},
					},
					"games": {"signal_garden": {"last_mode": "sandbox", "last_card_id": " c1 "}},
				}
			)
		),
		{
			"schema_version": 1,
			"settings":
			{
				"audio": {"master": 1.0, "sfx": 1.0, "ambient": 1.0, "muted": false},
				"accessibility": {"reduced_motion": false, "signal_labels": false},
				"display": {"mode": "windowed"},
			},
			"games":
			{
				"signal_garden":
				{
					"completed_cards": [],
					"unlocked_postcards": [],
					"last_mode": "sandbox",
					"last_card_id": "c1",
					"sandbox": {"seed": "blank", "tiles": []},
				},
			},
		}
	)


func test_audio_volumes_accept_int_and_reject_non_finite_or_out_of_range() -> void:
	var normalized: Dictionary = (
		ProfileSchemaCore
		. normalize(
			{
				"settings": {"audio": {"master": 0, "sfx": 1, "ambient": 0.25, "muted": false}},
			}
		)
	)
	var audio: Dictionary = normalized["settings"]["audio"]
	assert_eq(audio["master"], 0.0)
	assert_eq(audio["sfx"], 1.0)
	assert_eq(audio["ambient"], 0.25)
	assert_eq(typeof(audio["master"]), TYPE_FLOAT)
	for bad_value: Variant in [INF, -INF, NAN, -0.0001, 1.0001, "0.5", null, [], true]:
		var bad_audio: Dictionary = (
			ProfileSchemaCore
			. normalize(
				{
					"settings": {"audio": {"master": bad_value}},
				}
			)["settings"]["audio"]
		)
		assert_eq(bad_audio["master"], 1.0, "value %s should default" % str(bad_value))


func test_display_mode_helpers_accept_only_canonical_modes() -> void:
	assert_true(ProfileSchemaCore.is_valid_display_mode("borderless"))
	assert_true(ProfileSchemaCore.is_valid_display_mode("windowed"))
	assert_false(ProfileSchemaCore.is_valid_display_mode("Windowed"))
	assert_false(ProfileSchemaCore.is_valid_display_mode("fullscreen"))
	assert_eq(ProfileSchemaCore.normalize_display_mode("borderless"), "borderless")
	assert_eq(ProfileSchemaCore.normalize_display_mode("windowed"), "windowed")
	assert_eq(ProfileSchemaCore.normalize_display_mode(" borderless "), "borderless")
	for bad_value: Variant in ["fullscreen", "Windowed", "", "  ", null, 1, true, []]:
		assert_eq(ProfileSchemaCore.normalize_display_mode(bad_value), "borderless")
		var display: Dictionary = (
			ProfileSchemaCore
			. normalize(
				{
					"settings": {"display": {"mode": bad_value}},
				}
			)["settings"]["display"]
		)
		assert_eq(display["mode"], "borderless")


func test_parse_json_and_fixture_error_classes() -> void:
	for text: String in ["{not json", "", '{"schema_version": }', "[1, 2,"]:
		var malformed: Variant = ProfileSchemaCore.parse_json(text)
		_assert_error(malformed, ProfileSchemaCore.ErrorCode.MALFORMED_JSON, "$")
	for text: String in ["[]", "[{}]", '"text"', "42", "true", "null", "3.5"]:
		var non_object: Variant = ProfileSchemaCore.parse_json(text)
		_assert_error(non_object, ProfileSchemaCore.ErrorCode.NON_OBJECT_ROOT, "$")
	var cases: Array = [
		["fixture_malformed.json", ProfileSchemaCore.ErrorCode.MALFORMED_JSON, "$"],
		["fixture_non_object.json", ProfileSchemaCore.ErrorCode.NON_OBJECT_ROOT, "$"],
		[
			"fixture_missing_version.json",
			ProfileSchemaCore.ErrorCode.MISSING_SCHEMA_VERSION,
			"schema_version",
		],
		[
			"fixture_future_version.json",
			ProfileSchemaCore.ErrorCode.FUTURE_SCHEMA_VERSION,
			"schema_version",
		],
	]
	for entry: Array in cases:
		var result: Variant = ProfileSchemaCore.parse_json(_fixture_text(entry[0] as String))
		_assert_error(result, entry[1], entry[2])
	var structure: Variant = ProfileSchemaCore.parse_json(
		_fixture_text("fixture_invalid_structure.json")
	)
	assert_false(structure.is_ok())
	assert_null(structure.profile)
	assert_eq(structure.errors.size(), 2)
	assert_true(structure.has_error_code(ProfileSchemaCore.ErrorCode.INVALID_STRUCTURE))
	var paths: Array[String] = []
	for error: Variant in structure.errors:
		assert_true(error is ProfileSchemaCore.ProfileError)
		assert_eq(error.code, ProfileSchemaCore.ErrorCode.INVALID_STRUCTURE)
		assert_false(error.message.is_empty())
		paths.append(error.path)
	assert_true(paths.has("settings"))
	assert_true(paths.has("games.signal_garden"))


func test_parse_dictionary_schema_version_and_structure_errors() -> void:
	var missing: Dictionary = ProfileSchemaCore.defaults()
	missing.erase("schema_version")
	var missing_result: Variant = ProfileSchemaCore.parse_dictionary(missing)
	_assert_error(
		missing_result, ProfileSchemaCore.ErrorCode.MISSING_SCHEMA_VERSION, "schema_version"
	)
	for bad_version: Variant in ["1", 1.0, true, null, [], {}]:
		var profile: Dictionary = ProfileSchemaCore.defaults()
		profile["schema_version"] = bad_version
		var result: Variant = ProfileSchemaCore.parse_dictionary(profile)
		_assert_error(result, ProfileSchemaCore.ErrorCode.INVALID_SCHEMA_VERSION, "schema_version")
	for old_version: int in [0, -1]:
		var profile: Dictionary = ProfileSchemaCore.defaults()
		profile["schema_version"] = old_version
		var result: Variant = ProfileSchemaCore.parse_dictionary(profile)
		_assert_error(result, ProfileSchemaCore.ErrorCode.INVALID_SCHEMA_VERSION, "schema_version")
	var future: Dictionary = ProfileSchemaCore.defaults()
	future["schema_version"] = 2
	_assert_error(
		ProfileSchemaCore.parse_dictionary(future),
		ProfileSchemaCore.ErrorCode.FUTURE_SCHEMA_VERSION,
		"schema_version"
	)
	for entry: Array in [
		["settings", "settings"],
		["audio", "settings.audio"],
		["accessibility", "settings.accessibility"],
		["display", "settings.display"],
	]:
		var profile: Dictionary = ProfileSchemaCore.defaults()
		if entry[0] == "settings":
			profile["settings"] = []
		else:
			profile["settings"][entry[0]] = "broken"
		var result: Variant = ProfileSchemaCore.parse_dictionary(profile)
		_assert_error(result, ProfileSchemaCore.ErrorCode.INVALID_STRUCTURE, entry[1])
	for entry: Array in [["games", "games"], ["signal_garden", "games.signal_garden"]]:
		var profile: Dictionary = ProfileSchemaCore.defaults()
		if entry[0] == "games":
			profile["games"] = []
		else:
			profile["games"]["signal_garden"] = 12
		var result: Variant = ProfileSchemaCore.parse_dictionary(profile)
		_assert_error(result, ProfileSchemaCore.ErrorCode.INVALID_STRUCTURE, entry[1])


func test_missing_sections_and_unknown_keys_normalize_without_errors() -> void:
	for data: Dictionary in [
		{"schema_version": 1},
		{"schema_version": 1, "settings": {}},
		{"schema_version": 1, "games": {}},
		{"schema_version": 1, "games": {"signal_garden": {}}},
	]:
		var result: Variant = ProfileSchemaCore.parse_dictionary(data)
		assert_true(result.is_ok(), _error_summary(result))
		assert_eq(result.profile, ProfileSchemaCore.defaults())
	var with_unknown: Dictionary = ProfileSchemaCore.defaults()
	with_unknown["extra"] = 1
	with_unknown["settings"]["extra"] = 2
	with_unknown["games"]["signal_garden"]["extra"] = 3
	var unknown_result: Variant = ProfileSchemaCore.parse_dictionary(with_unknown)
	assert_true(unknown_result.is_ok(), _error_summary(unknown_result))
	assert_eq(unknown_result.profile, ProfileSchemaCore.defaults())


func test_parse_json_accepts_integer_valued_floats_for_schema_version() -> void:
	var text: String = JSON.stringify(ProfileSchemaCore.defaults()).replace(
		'"schema_version":1', '"schema_version":1.0'
	)
	assert_true(text.contains('"schema_version":1.0'))
	var result: Variant = ProfileSchemaCore.parse_json(text)
	assert_true(result.is_ok(), _error_summary(result))
	assert_eq(result.profile["schema_version"], 1)
	assert_eq(typeof(result.profile["schema_version"]), TYPE_INT)
	var fractional: String = JSON.stringify(ProfileSchemaCore.defaults()).replace(
		'"schema_version":1', '"schema_version":1.5'
	)
	var fractional_result: Variant = ProfileSchemaCore.parse_json(fractional)
	_assert_error(
		fractional_result, ProfileSchemaCore.ErrorCode.INVALID_SCHEMA_VERSION, "schema_version"
	)
	var deep_fraction_result: Variant = ProfileSchemaCore.parse_json(
		'{"schema_version": 1, "settings": {"audio": {"master": 0.5}}, "extra": 2.5}'
	)
	assert_true(deep_fraction_result.is_ok(), _error_summary(deep_fraction_result))
	assert_eq(deep_fraction_result.profile["settings"]["audio"]["master"], 0.5)
	assert_eq(
		SgState.normalize(deep_fraction_result.profile["games"]["signal_garden"]),
		SgState.defaults()
	)


func test_migrate_handles_supported_and_future_versions() -> void:
	var valid: Dictionary = {
		"schema_version": 1.0,
		"settings": {"audio": {"master": 2.0}, "display": {"mode": "windowed"}},
		"games": {"signal_garden": {"completed_cards": ["card_01"], "sandbox": {"x": 1}}},
		"unknown": true,
	}
	var migrated: Dictionary = ProfileSchemaCore.migrate(valid)
	assert_eq(migrated["schema_version"], 1)
	assert_eq(migrated["settings"]["audio"]["master"], 1.0)
	assert_eq(migrated["settings"]["display"]["mode"], "windowed")
	assert_eq(migrated["games"]["signal_garden"]["completed_cards"], ["card_01"])
	assert_eq(migrated["games"]["signal_garden"]["sandbox"], {"seed": "blank", "tiles": []})
	assert_false(migrated.has("unknown"))
	for data: Dictionary in [
		{},
		{"schema_version": 0},
		{"schema_version": -1},
		{"schema_version": 2, "settings": {"audio": {"master": 0.5}}},
		{"schema_version": "1", "settings": {"audio": {"master": 0.5}}},
	]:
		assert_eq(ProfileSchemaCore.migrate(data), ProfileSchemaCore.defaults(), str(data))


func test_serialize_is_deterministic_and_round_trip_is_byte_stable() -> void:
	var defaults: Dictionary = ProfileSchemaCore.defaults()
	var serialized: String = ProfileSchemaCore.serialize(defaults)
	assert_eq(serialized, _fixture_text("fixture_default.json"))
	assert_true(serialized.ends_with("\n"))
	assert_false(serialized.contains("\r"))
	assert_eq(serialized, ProfileSchemaCore.serialize(defaults), "serialize must be deterministic")
	var key_order: Array[String] = [
		'"games":',
		'"schema_version":',
		'"settings":',
		'"accessibility":',
		'"audio":',
		'"ambient":',
		'"master":',
		'"muted":',
		'"sfx":',
		'"display":',
	]
	var cursor: int = -1
	for token: String in key_order:
		var position: int = serialized.find(token)
		assert_true(position > cursor, "%s should be sorted after previous key" % token)
		cursor = position
	var raw: Dictionary = {
		"schema_version": 1,
		"settings":
		{
			"audio": {"master": 0.35, "sfx": 0.6, "ambient": 0.2, "muted": true},
			"accessibility": {"reduced_motion": true, "signal_labels": true},
			"display": {"mode": "windowed"},
			"unknown_setting": 1,
		},
		"games":
		{
			"signal_garden":
			{
				"completed_cards": ["card_01", "card_02"],
				"unlocked_postcards": ["postcard_01"],
				"last_mode": "sandbox",
				"last_card_id": "card_02",
				"sandbox": {"seed": 7, "notes": {"draft": true}},
			},
		},
		"unknown_root": "drop",
	}
	var first: String = ProfileSchemaCore.serialize(raw)
	assert_true(first.ends_with("\n"))
	assert_false(first.contains("unknown"))
	var parsed: Variant = ProfileSchemaCore.parse_json(first)
	assert_true(parsed.is_ok(), _error_summary(parsed))
	var second: String = ProfileSchemaCore.serialize(parsed.profile)
	assert_eq(second, first, "round-trip must be byte-stable")
	var third: String = ProfileSchemaCore.serialize(ProfileSchemaCore.normalize(parsed.profile))
	assert_eq(third, first)


func test_result_and_error_types() -> void:
	var ok_result: Variant = ProfileSchemaCore.parse_json(_fixture_text("fixture_default.json"))
	assert_true(ok_result.is_ok())
	assert_false(ok_result.has_error_code(ProfileSchemaCore.ErrorCode.NONE))
	var bad_result: Variant = ProfileSchemaCore.parse_json("{")
	assert_false(bad_result.is_ok())
	assert_true(bad_result.has_error_code(ProfileSchemaCore.ErrorCode.MALFORMED_JSON))
	var error: Variant = bad_result.errors[0]
	assert_true(error is ProfileSchemaCore.ProfileError)
	assert_eq(error.code, ProfileSchemaCore.ErrorCode.MALFORMED_JSON)
	assert_eq(error.path, "$")
	assert_true(error.is_error())
	var synthetic: Variant = ProfileSchemaCore.ProfileError.new(
		ProfileSchemaCore.ErrorCode.INVALID_STRUCTURE, "settings", "bad"
	)
	assert_eq(synthetic.code, ProfileSchemaCore.ErrorCode.INVALID_STRUCTURE)
	assert_eq(synthetic.path, "settings")
	assert_eq(synthetic.message, "bad")
	assert_true(synthetic.is_error())
	assert_false(ProfileSchemaCore.ProfileError.new().is_error())
	assert_eq(ProfileSchemaCore.ParseResult.new().errors.size(), 0)
	assert_false(ProfileSchemaCore.ParseResult.new().is_ok())


func test_schema_script_is_pure_and_refcounted() -> void:
	var source_text: String = FileAccess.get_file_as_string(SCHEMA_SCRIPT_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_TOKENS:
		assert_false(source_text.contains(token), "profile_schema.gd references %s" % token)
	var schema_script: Variant = ProfileSchemaCore.new()
	assert_eq(schema_script.get_class(), "RefCounted")
	assert_false(schema_script is Node)


func _fixture_text(name: String) -> String:
	return FileAccess.get_file_as_string("%s/%s" % [FIXTURE_DIR_PATH, name])


func _assert_error(result: Variant, expected_code: int, expected_path: String) -> void:
	assert_false(result.is_ok())
	assert_null(result.profile)
	assert_true(result.errors.size() > 0)
	var found: Variant = null
	for error: Variant in result.errors:
		if error.code == expected_code and error.path == expected_path:
			found = error
			break
	if found != null:
		assert_false(found.message.is_empty())
		return
	var summary: String = _error_summary(result)
	assert_true(false, "expected %d@%s, got %s" % [expected_code, expected_path, summary])


func _error_summary(result: Variant) -> String:
	var parts: Array[String] = []
	for error: Variant in result.errors:
		parts.append("%d@%s:%s" % [error.code, error.path, error.message])
	return ", ".join(parts)
