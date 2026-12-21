extends GdToolsTest

## Tests for the Signal Garden postcard metadata schema v1 loader (FR-5, NFR-4, AC-6).

const PostcardCore := preload("res://games/signal_garden/core/postcard_definition.gd")

const FIXTURE_BASIC_PATH: String = "res://tests/fixtures/postcards/fixture_basic.json"
const FIXTURE_DIR_PATH: String = "res://tests/fixtures/postcards"
const POSTCARD_SCRIPT_PATH: String = "res://games/signal_garden/core/postcard_definition.gd"
const FORBIDDEN_TOKENS: Array[String] = [
	"SceneTree",
	"Node",
	"get_tree",
	"autoload",
	"RandomNumberGenerator",
	"randf",
	"randi",
	"HTTPRequest",
	"HTTPClient",
	"TCPServer",
	"StreamPeer",
	"FileAccess.WRITE",
	"store_string",
	"DirAccess",
	"make_dir",
]


func test_load_valid_fixture_postcard_from_disk() -> void:
	var result: Variant = PostcardCore.load_file(FIXTURE_BASIC_PATH)
	assert_true(result.is_ok(), "fixture should load: %s" % _error_summary(result))
	assert_eq(result.errors.size(), 0)
	var postcard: Variant = result.postcard
	assert_not_null(postcard)
	assert_true(postcard is PostcardCore.PostcardDefinition)
	assert_eq(postcard.schema_version, 1)
	assert_eq(typeof(postcard.schema_version), TYPE_INT)
	assert_eq(postcard.id, "fixture_basic")
	assert_eq(postcard.title_key, "POSTCARD_FIXTURE_BASIC_TITLE")
	assert_eq(postcard.big_idea_key, "POSTCARD_FIXTURE_BASIC_BIG_IDEA")
	assert_eq(postcard.art_key, "fixture_motif_01")
	assert_eq(typeof(postcard.id), TYPE_STRING)
	assert_eq(typeof(postcard.title_key), TYPE_STRING)
	assert_eq(typeof(postcard.big_idea_key), TYPE_STRING)
	assert_eq(typeof(postcard.art_key), TYPE_STRING)


func test_json_loader_parsing_and_error_handling() -> void:
	var data: Dictionary = _base_postcard()
	var from_dict: Variant = PostcardCore.parse_dictionary(data)
	assert_true(from_dict.is_ok(), _error_summary(from_dict))
	var from_json: Variant = PostcardCore.parse_json(JSON.stringify(data))
	assert_true(from_json.is_ok(), _error_summary(from_json))
	assert_eq(from_json.postcard.schema_version, from_dict.postcard.schema_version)
	assert_eq(from_json.postcard.id, from_dict.postcard.id)
	assert_eq(from_json.postcard.title_key, from_dict.postcard.title_key)
	assert_eq(from_json.postcard.big_idea_key, from_dict.postcard.big_idea_key)
	assert_eq(from_json.postcard.art_key, from_dict.postcard.art_key)
	for text: String in ["{not json", "", '{"id": }', "[1, 2,"]:
		var malformed: Variant = PostcardCore.parse_json(text)
		assert_false(malformed.is_ok())
		assert_null(malformed.postcard)
		_assert_has_code(malformed, PostcardCore.ErrorCode.MALFORMED_JSON)
		assert_eq(malformed.errors[0].path, "$")
		assert_false(malformed.errors[0].message.is_empty())
	for text: String in ["[]", "[{}]", '"text"', "42", "true", "null", "3.5"]:
		var non_object: Variant = PostcardCore.parse_json(text)
		assert_false(non_object.is_ok())
		assert_null(non_object.postcard)
		_assert_has_code(non_object, PostcardCore.ErrorCode.NON_OBJECT_ROOT)
		assert_eq(non_object.errors[0].path, "$")
		assert_false(non_object.errors[0].message.is_empty())
	var missing: Variant = PostcardCore.load_file(
		"res://tests/fixtures/postcards/does_not_exist.json"
	)
	assert_false(missing.is_ok())
	assert_null(missing.postcard)
	_assert_has_code(missing, PostcardCore.ErrorCode.FILE_ERROR)
	assert_eq(missing.errors[0].path, "$")
	assert_false(missing.errors[0].message.is_empty())
	var array_extra: Dictionary = _base_postcard()
	array_extra["extra_list"] = [1, 2.5]
	array_extra["extra_empty"] = []
	var array_extra_result: Variant = PostcardCore.parse_json(JSON.stringify(array_extra))
	assert_false(array_extra_result.is_ok())
	assert_null(array_extra_result.postcard)
	assert_eq(array_extra_result.errors.size(), 2)
	var unknown_paths: Array[String] = []
	for error: Variant in array_extra_result.errors:
		assert_eq(error.code, PostcardCore.ErrorCode.UNKNOWN_KEY)
		unknown_paths.append(error.path)
	assert_true(unknown_paths.has("extra_list"))
	assert_true(unknown_paths.has("extra_empty"))


func test_fixture_files_cover_each_error_class() -> void:
	var cases: Array = [
		["fixture_malformed.json", PostcardCore.ErrorCode.MALFORMED_JSON, "$"],
		["fixture_non_object.json", PostcardCore.ErrorCode.NON_OBJECT_ROOT, "$"],
		[
			"fixture_wrong_schema_version.json",
			PostcardCore.ErrorCode.WRONG_SCHEMA_VERSION,
			"schema_version",
		],
		["fixture_missing_key.json", PostcardCore.ErrorCode.MISSING_KEY, "big_idea_key"],
		["fixture_unknown_key.json", PostcardCore.ErrorCode.UNKNOWN_KEY, "extra_key"],
		["fixture_wrong_type.json", PostcardCore.ErrorCode.WRONG_TYPE, "title_key"],
		["fixture_invalid_value.json", PostcardCore.ErrorCode.INVALID_VALUE, "id"],
		["fixture_invalid_art_key.json", PostcardCore.ErrorCode.INVALID_VALUE, "art_key"],
	]
	for entry: Array in cases:
		var path: String = "%s/%s" % [FIXTURE_DIR_PATH, entry[0]]
		var result: Variant = PostcardCore.load_file(path)
		assert_false(result.is_ok(), "%s should fail" % entry[0])
		assert_null(result.postcard, "%s should not yield a postcard" % entry[0])
		assert_eq(result.errors.size(), 1, "%s error count" % entry[0])
		_assert_has_code(result, entry[1])
		assert_eq(result.errors[0].code, entry[1], "%s error code" % entry[0])
		assert_eq(result.errors[0].path, entry[2], "%s error path" % entry[0])
		assert_false(result.errors[0].message.is_empty(), "%s error message" % entry[0])


func test_load_file_unreadable_path_returns_file_error() -> void:
	var result: Variant = PostcardCore.load_file(FIXTURE_DIR_PATH)
	var open_error: int = FileAccess.get_open_error()
	assert_false(result.is_ok())
	assert_null(result.postcard)
	assert_false(result.errors.is_empty())
	_assert_has_code(result, PostcardCore.ErrorCode.FILE_ERROR)
	assert_eq(result.errors[0].path, "$")
	assert_true(result.errors[0].message.contains(FIXTURE_DIR_PATH))
	assert_true(result.errors[0].message.contains(str(open_error)))
	assert_ne(open_error, OK)


func test_parse_json_rejects_fractional_floats_and_accepts_integer_valued_floats() -> void:
	var fractional_version: Dictionary = _base_postcard()
	fractional_version["schema_version"] = 1.5
	var version_result: Variant = PostcardCore.parse_json(JSON.stringify(fractional_version))
	assert_false(version_result.is_ok())
	assert_null(version_result.postcard)
	assert_false(version_result.errors.is_empty())
	_assert_has_code(version_result, PostcardCore.ErrorCode.WRONG_SCHEMA_VERSION)
	assert_eq(
		_find_error(version_result.errors, PostcardCore.ErrorCode.WRONG_SCHEMA_VERSION).path,
		"schema_version"
	)
	var integer_valued_text: String = JSON.stringify(_base_postcard()).replace(
		'"schema_version":1', '"schema_version":1.0'
	)
	assert_true(integer_valued_text.contains('"schema_version":1.0'))
	var integer_result: Variant = PostcardCore.parse_json(integer_valued_text)
	assert_true(integer_result.is_ok(), _error_summary(integer_result))
	assert_eq(integer_result.postcard.schema_version, 1)
	var raw_float_version: Dictionary = _base_postcard()
	raw_float_version["schema_version"] = 1.0
	var raw_float_result: Variant = PostcardCore.parse_dictionary(raw_float_version)
	assert_false(raw_float_result.is_ok())
	assert_null(raw_float_result.postcard)
	_assert_has_code(raw_float_result, PostcardCore.ErrorCode.WRONG_SCHEMA_VERSION)


func test_schema_version_root_keys_and_string_fields() -> void:
	var missing_version: Dictionary = _valid()
	missing_version.erase("schema_version")
	var missing_version_result: Variant = _expect_error(
		missing_version, PostcardCore.ErrorCode.MISSING_KEY
	)
	assert_eq(
		_find_error(missing_version_result, PostcardCore.ErrorCode.MISSING_KEY).path,
		"schema_version"
	)
	for bad_value: Variant in [2, 0, -1, "1", 1.0, true, null, []]:
		var version_postcard: Dictionary = _valid()
		version_postcard["schema_version"] = bad_value
		var result: Variant = _expect_error(
			version_postcard, PostcardCore.ErrorCode.WRONG_SCHEMA_VERSION
		)
		assert_eq(
			_find_error(result, PostcardCore.ErrorCode.WRONG_SCHEMA_VERSION).path, "schema_version"
		)
	for key: String in ["schema_version", "id", "title_key", "big_idea_key", "art_key"]:
		var missing_key: Dictionary = _valid()
		missing_key.erase(key)
		var result: Variant = _expect_error(missing_key, PostcardCore.ErrorCode.MISSING_KEY)
		assert_eq(_find_error(result, PostcardCore.ErrorCode.MISSING_KEY).path, key)
	var unknown: Dictionary = _valid()
	unknown["unexpected"] = 1
	var unknown_result: Variant = _expect_error(unknown, PostcardCore.ErrorCode.UNKNOWN_KEY)
	assert_eq(_find_error(unknown_result, PostcardCore.ErrorCode.UNKNOWN_KEY).path, "unexpected")
	var non_string_key: Dictionary = _valid()
	non_string_key[7] = "x"
	var key_result: Variant = _expect_error(non_string_key, PostcardCore.ErrorCode.UNKNOWN_KEY)
	assert_eq(_find_error(key_result, PostcardCore.ErrorCode.UNKNOWN_KEY).path, "7")
	for key: String in ["id", "title_key", "big_idea_key"]:
		for bad_value: Variant in ["", "   "]:
			var empty_postcard: Dictionary = _valid()
			empty_postcard[key] = bad_value
			var empty_result: Variant = _expect_error(
				empty_postcard, PostcardCore.ErrorCode.INVALID_VALUE
			)
			assert_eq(_find_error(empty_result, PostcardCore.ErrorCode.INVALID_VALUE).path, key)
		for bad_type: Variant in [7, 1.5, null, [], {}, true]:
			var wrong_type: Dictionary = _valid()
			wrong_type[key] = bad_type
			var type_result: Variant = _expect_error(wrong_type, PostcardCore.ErrorCode.WRONG_TYPE)
			assert_eq(_find_error(type_result, PostcardCore.ErrorCode.WRONG_TYPE).path, key)
	var padded: Dictionary = _valid()
	padded["id"] = "  padded_id  "
	var padded_result: Variant = PostcardCore.parse_dictionary(padded)
	assert_true(padded_result.is_ok(), _error_summary(padded_result))
	assert_eq(padded_result.postcard.id, "  padded_id  ")


func test_art_key_validation() -> void:
	for bad_value: String in ["", "   "]:
		var empty_postcard: Dictionary = _valid()
		empty_postcard["art_key"] = bad_value
		var empty_result: Variant = _expect_error(
			empty_postcard, PostcardCore.ErrorCode.INVALID_VALUE
		)
		assert_eq(_find_error(empty_result, PostcardCore.ErrorCode.INVALID_VALUE).path, "art_key")
	for bad_slug: String in [
		"Art",
		"art-key",
		"art key",
		"art.key",
		"art!",
		"art/key",
		"art:key",
		"Art_key",
		"art_key ",
		"café",
	]:
		var invalid_postcard: Dictionary = _valid()
		invalid_postcard["art_key"] = bad_slug
		var invalid_result: Variant = _expect_error(
			invalid_postcard, PostcardCore.ErrorCode.INVALID_VALUE
		)
		var invalid_error: Variant = _find_error(
			invalid_result, PostcardCore.ErrorCode.INVALID_VALUE
		)
		assert_eq(invalid_error.path, "art_key")
		assert_true(invalid_error.message.contains("lowercase slug"))
	for bad_type: Variant in [1, 1.5, true, null, [], {}]:
		var wrong_type: Dictionary = _valid()
		wrong_type["art_key"] = bad_type
		var type_result: Variant = _expect_error(wrong_type, PostcardCore.ErrorCode.WRONG_TYPE)
		assert_eq(_find_error(type_result, PostcardCore.ErrorCode.WRONG_TYPE).path, "art_key")
	for good_slug: String in ["a", "z9", "art_key_01", "0123", "_", "a_b_c"]:
		var valid_postcard: Dictionary = _valid()
		valid_postcard["art_key"] = good_slug
		var valid_result: Variant = PostcardCore.parse_dictionary(valid_postcard)
		assert_true(valid_result.is_ok(), "%s: %s" % [good_slug, _error_summary(valid_result)])
		assert_eq(valid_result.postcard.art_key, good_slug)


func test_multiple_errors_and_result_types() -> void:
	var broken: Dictionary = _valid()
	broken.erase("title_key")
	broken["unknown_root"] = true
	broken["id"] = ""
	broken["big_idea_key"] = 12
	broken["art_key"] = "Bad-Key"
	var result: Variant = PostcardCore.parse_dictionary(broken)
	assert_false(result.is_ok())
	assert_null(result.postcard)
	assert_eq(result.errors.size(), 5)
	for code: int in [
		PostcardCore.ErrorCode.MISSING_KEY,
		PostcardCore.ErrorCode.UNKNOWN_KEY,
		PostcardCore.ErrorCode.WRONG_TYPE,
		PostcardCore.ErrorCode.INVALID_VALUE,
	]:
		_assert_has_code(result, code)
	var paths: Array[String] = []
	for error: Variant in result.errors:
		assert_true(error is PostcardCore.PostcardError)
		assert_false(error.message.is_empty())
		assert_eq(typeof(error.path), TYPE_STRING)
		assert_eq(typeof(error.code), TYPE_INT)
		assert_true(error.is_error())
		paths.append(error.path)
	assert_true(paths.has("title_key"))
	assert_true(paths.has("unknown_root"))
	assert_true(paths.has("id"))
	assert_true(paths.has("big_idea_key"))
	assert_true(paths.has("art_key"))
	var empty_result: Variant = PostcardCore.parse_dictionary({})
	assert_false(empty_result.is_ok())
	assert_null(empty_result.postcard)
	assert_eq(empty_result.errors.size(), 5)
	for error: Variant in empty_result.errors:
		assert_eq(error.code, PostcardCore.ErrorCode.MISSING_KEY)
	var ok_result: Variant = PostcardCore.parse_dictionary(_base_postcard())
	assert_true(ok_result.is_ok())
	assert_eq(ok_result.errors.size(), 0)
	assert_false(ok_result.has_error_code(PostcardCore.ErrorCode.NONE))
	var bad_result: Variant = PostcardCore.parse_json("{")
	assert_false(bad_result.is_ok())
	assert_true(bad_result.has_error_code(PostcardCore.ErrorCode.MALFORMED_JSON))
	var malformed_error: Variant = bad_result.errors[0]
	assert_true(malformed_error is PostcardCore.PostcardError)
	assert_eq(malformed_error.code, PostcardCore.ErrorCode.MALFORMED_JSON)
	assert_eq(malformed_error.path, "$")
	var synthetic: Variant = PostcardCore.PostcardError.new(
		PostcardCore.ErrorCode.INVALID_VALUE, "art_key", "bad slug"
	)
	assert_eq(synthetic.code, PostcardCore.ErrorCode.INVALID_VALUE)
	assert_eq(synthetic.path, "art_key")
	assert_eq(synthetic.message, "bad slug")
	assert_true(synthetic.is_error())
	assert_false(PostcardCore.PostcardError.new().is_error())
	assert_eq(PostcardCore.ParseResult.new().errors.size(), 0)
	assert_false(PostcardCore.ParseResult.new().is_ok())


func test_postcard_definition_script_has_no_scene_tree_network_or_writes() -> void:
	var source_text: String = FileAccess.get_file_as_string(POSTCARD_SCRIPT_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_TOKENS:
		assert_false(source_text.contains(token), "postcard_definition.gd references %s" % token)
	var postcard_script: Variant = PostcardCore.new()
	assert_eq(postcard_script.get_class(), "RefCounted")
	assert_false(postcard_script is Node)
	assert_eq(PostcardCore.SCHEMA_VERSION, 1)


func _base_postcard() -> Dictionary:
	return {
		"schema_version": 1,
		"id": "postcard_fixture_basic",
		"title_key": "POSTCARD_FIXTURE_BASIC_TITLE",
		"big_idea_key": "POSTCARD_FIXTURE_BASIC_BIG_IDEA",
		"art_key": "fixture_motif_01",
	}


func _valid() -> Dictionary:
	return _base_postcard()


func _expect_error(data: Dictionary, expected_code: int) -> Array:
	var result: Variant = PostcardCore.parse_dictionary(data)
	assert_false(result.is_ok())
	assert_null(result.postcard)
	assert_true(result.errors.size() > 0)
	_assert_has_code(result, expected_code)
	return result.errors


func _assert_has_code(result: Variant, expected_code: int) -> void:
	if result.has_error_code(expected_code):
		return
	var codes: Array = []
	for error: Variant in result.errors:
		codes.append(error.code)
	assert_true(false, "expected error code %d, got %s" % [expected_code, str(codes)])


func _find_error(result: Array, expected_code: int) -> Variant:
	for error: Variant in result:
		if error.code == expected_code:
			return error
	assert_true(false, "missing error code %d" % expected_code)
	return null


func _error_summary(result: Variant) -> String:
	var parts: Array[String] = []
	for error: Variant in result.errors:
		parts.append("%d@%s:%s" % [error.code, error.path, error.message])
	return ", ".join(parts)
