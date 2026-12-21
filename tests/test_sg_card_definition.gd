extends GdToolsTest

## Tests for the Signal Garden card schema v1, JSON loader, and board factory (FR-5, AC-5).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const CardCore := preload("res://games/signal_garden/core/card_definition.gd")

const FIXTURE_BASIC_PATH: String = "res://tests/fixtures/cards/fixture_basic.json"
const FIXTURE_DEFAULTS_PATH: String = "res://tests/fixtures/cards/fixture_defaults.json"
const CARD_SCRIPT_PATH: String = "res://games/signal_garden/core/card_definition.gd"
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


func test_load_valid_fixture_cards_from_disk() -> void:
	var result: Variant = CardCore.load_file(FIXTURE_BASIC_PATH)
	assert_true(result.is_ok(), "fixture should load: %s" % _error_summary(result))
	assert_eq(result.errors.size(), 0)
	var card: Variant = result.card
	assert_not_null(card)
	assert_eq(card.schema_version, 1)
	assert_eq(card.id, "fixture_basic")
	assert_eq(card.title_key, "CARD_FIXTURE_BASIC_TITLE")
	assert_eq(card.goal_key, "CARD_FIXTURE_BASIC_GOAL")
	assert_not_null(card.hint)
	assert_eq(card.hint.text_key, "CARD_FIXTURE_BASIC_HINT")
	assert_eq(card.hint.icon, "hint.elbow")
	assert_eq(card.postcard_id, "postcard_fixture_basic")
	assert_eq(card.width, 5)
	assert_eq(card.height, 5)
	assert_eq(card.blocked, [Vector2i(2, 2)] as Array[Vector2i])
	assert_eq(card.sources.size(), 1)
	var source: Variant = card.sources[0]
	assert_eq(source.id, "src_water")
	assert_eq(source.cell, Vector2i(0, 0))
	assert_eq(source.channel, Sg.CHANNEL_WATER)
	assert_eq(source.sides, [Sg.Direction.EAST] as Array[int])
	assert_eq(card.flowers.size(), 2)
	assert_eq(card.flowers[0].id, "flower_target")
	assert_eq(card.flowers[0].cell, Vector2i(4, 0))
	assert_eq(card.flowers[0].required_channels, Sg.CHANNEL_WATER)
	assert_eq(card.flowers[1].id, "flower_closed")
	assert_eq(card.flowers[1].cell, Vector2i(0, 4))
	assert_eq(card.flowers[1].required_channels, Sg.CHANNEL_LIGHT)
	assert_eq(card.initial_tiles.size(), 3)
	var straight: Variant = card.initial_tiles[0]
	assert_eq(straight.cell, Vector2i(1, 0))
	assert_eq(straight.tile_type, Sg.TileType.STRAIGHT)
	assert_eq(straight.rotation, 1)
	assert_eq(straight.locked, true)
	assert_eq(straight.valve_open, true)
	assert_eq(straight.filter_channel, Sg.CHANNEL_WATER)
	var filter_tile: Variant = card.initial_tiles[1]
	assert_eq(filter_tile.cell, Vector2i(2, 0))
	assert_eq(filter_tile.tile_type, Sg.TileType.FILTER)
	assert_eq(filter_tile.rotation, 1)
	assert_eq(filter_tile.locked, false)
	assert_eq(filter_tile.filter_channel, Sg.CHANNEL_WATER)
	var valve: Variant = card.initial_tiles[2]
	assert_eq(valve.cell, Vector2i(3, 0))
	assert_eq(valve.tile_type, Sg.TileType.VALVE)
	assert_eq(valve.rotation, 1)
	assert_eq(valve.locked, false)
	assert_eq(valve.valve_open, false)
	var expected_allowed: Array[int] = [
		Sg.TileType.STRAIGHT,
		Sg.TileType.ELBOW,
		Sg.TileType.SPLITTER,
		Sg.TileType.FILTER,
		Sg.TileType.VALVE,
	]
	assert_eq(card.allowed_tiles, expected_allowed)
	assert_eq(card.bloom_targets, ["flower_target"] as Array[String])
	assert_eq(card.keep_closed, ["flower_closed"] as Array[String])
	assert_true(card.has_max_tiles)
	assert_eq(card.max_tiles, 3)
	assert_eq(card.max_ticks, 64)
	_assert_fixture_basic_board(card.create_board())
	var defaults: Variant = CardCore.load_file(FIXTURE_DEFAULTS_PATH)
	assert_true(defaults.is_ok(), "defaults fixture should load: %s" % _error_summary(defaults))
	var default_card: Variant = defaults.card
	assert_eq(default_card.keep_closed, [] as Array[String])
	assert_false(default_card.has_max_tiles)
	assert_eq(default_card.max_ticks, 64)
	assert_eq(default_card.allowed_tiles, [Sg.TileType.VALVE, Sg.TileType.FILTER] as Array[int])
	assert_eq(default_card.sources.size(), 1)
	assert_eq(default_card.sources[0].channel, Sg.CHANNEL_LIGHT)
	assert_eq(default_card.sources[0].sides, [Sg.Direction.EAST, Sg.Direction.SOUTH] as Array[int])
	assert_eq(default_card.flowers.size(), 1)
	assert_eq(default_card.flowers[0].required_channels, Sg.CHANNEL_ALL)
	assert_eq(default_card.initial_tiles.size(), 2)
	var default_valve: Variant = default_card.initial_tiles[0]
	assert_eq(default_valve.tile_type, Sg.TileType.VALVE)
	assert_eq(default_valve.rotation, 0)
	assert_eq(default_valve.locked, false)
	assert_eq(default_valve.valve_open, true)
	assert_eq(default_valve.filter_channel, Sg.CHANNEL_WATER)
	var default_filter: Variant = default_card.initial_tiles[1]
	assert_eq(default_filter.tile_type, Sg.TileType.FILTER)
	assert_eq(default_filter.rotation, 0)
	assert_eq(default_filter.locked, false)
	assert_eq(default_filter.valve_open, true)
	assert_eq(default_filter.filter_channel, Sg.CHANNEL_WATER)
	var default_creation: Variant = default_card.create_board()
	assert_true(default_creation.error.is_ok())
	assert_eq(default_creation.board.get_tile(Vector2i(1, 1)).valve_open, true)
	assert_eq(default_creation.board.get_tile(Vector2i(2, 1)).filter_channel, Sg.CHANNEL_WATER)
	assert_eq(default_creation.board.unlocked_tile_count(), 2)


func test_json_loader_parsing_and_error_handling() -> void:
	var data: Dictionary = _base_card()
	var from_dict: Variant = CardCore.parse_dictionary(data)
	assert_true(from_dict.is_ok(), _error_summary(from_dict))
	var from_json: Variant = CardCore.parse_json(JSON.stringify(data))
	assert_true(from_json.is_ok(), _error_summary(from_json))
	assert_eq(from_json.card.id, from_dict.card.id)
	assert_eq(from_json.card.width, from_dict.card.width)
	assert_eq(from_json.card.allowed_tiles, from_dict.card.allowed_tiles)
	assert_eq(from_json.card.initial_tiles.size(), from_dict.card.initial_tiles.size())
	assert_eq(from_json.card.hint.icon, from_dict.card.hint.icon)
	assert_eq(from_json.card.max_ticks, from_dict.card.max_ticks)
	for text: String in ["{not json", "", '{"id": }', "[1, 2,"]:
		var malformed: Variant = CardCore.parse_json(text)
		assert_false(malformed.is_ok())
		assert_null(malformed.card)
		_assert_has_code(malformed, CardCore.ErrorCode.MALFORMED_JSON)
		assert_eq(malformed.errors[0].path, "$")
	for text: String in ["[]", "[{}]", '"text"', "42", "true", "null", "3.5"]:
		var non_object: Variant = CardCore.parse_json(text)
		assert_false(non_object.is_ok())
		assert_null(non_object.card)
		_assert_has_code(non_object, CardCore.ErrorCode.NON_OBJECT_ROOT)
	var missing: Variant = CardCore.load_file("res://tests/fixtures/cards/does_not_exist.json")
	assert_false(missing.is_ok())
	assert_null(missing.card)
	_assert_has_code(missing, CardCore.ErrorCode.FILE_ERROR)
	assert_eq(missing.errors[0].path, "$")
	assert_false(missing.errors[0].message.is_empty())


func test_load_file_unreadable_path_returns_file_error() -> void:
	var directory_path: String = "res://tests/fixtures/cards"
	var result: Variant = CardCore.load_file(directory_path)
	var open_error: int = FileAccess.get_open_error()
	assert_false(result.is_ok())
	assert_null(result.card)
	assert_false(result.errors.is_empty())
	_assert_has_code(result, CardCore.ErrorCode.FILE_ERROR)
	assert_eq(result.errors[0].path, "$")
	assert_true(result.errors[0].message.contains(directory_path))
	assert_true(result.errors[0].message.contains(str(open_error)))
	assert_ne(open_error, OK)


func test_parse_json_rejects_fractional_floats_and_accepts_integer_valued_floats() -> void:
	var fractional_version: Dictionary = _base_card()
	fractional_version["schema_version"] = 1.5
	var version_result: Variant = CardCore.parse_json(JSON.stringify(fractional_version))
	assert_false(version_result.is_ok())
	assert_null(version_result.card)
	assert_false(version_result.errors.is_empty())
	_assert_has_code(version_result, CardCore.ErrorCode.WRONG_SCHEMA_VERSION)
	var fractional_width: Dictionary = _base_card()
	fractional_width["board"]["width"] = 3.5
	var width_result: Variant = CardCore.parse_json(JSON.stringify(fractional_width))
	assert_false(width_result.is_ok())
	assert_null(width_result.card)
	assert_false(width_result.errors.is_empty())
	_assert_has_code(width_result, CardCore.ErrorCode.WRONG_TYPE)
	assert_eq(_find_error(width_result.errors, CardCore.ErrorCode.WRONG_TYPE).path, "board.width")
	var integer_valued_text: String = JSON.stringify(_base_card()).replace(
		'"schema_version":1', '"schema_version":1.0'
	)
	assert_true(integer_valued_text.contains('"schema_version":1.0'))
	var integer_result: Variant = CardCore.parse_json(integer_valued_text)
	assert_true(integer_result.is_ok(), _error_summary(integer_result))
	assert_eq(integer_result.card.schema_version, 1)


func test_schema_version_root_keys_and_string_fields() -> void:
	var missing_version: Dictionary = _valid()
	missing_version.erase("schema_version")
	_expect_error(missing_version, CardCore.ErrorCode.MISSING_KEY)
	for bad_value: Variant in [2, 0, -1, "1", 1.0, true, null, []]:
		var version_card: Dictionary = _valid()
		version_card["schema_version"] = bad_value
		_expect_error(version_card, CardCore.ErrorCode.WRONG_SCHEMA_VERSION)
	for key: String in [
		"schema_version",
		"id",
		"title_key",
		"goal_key",
		"hint",
		"postcard_id",
		"board",
		"allowed_tiles",
		"bloom_targets",
	]:
		var missing_key: Dictionary = _valid()
		missing_key.erase(key)
		var result: Variant = _expect_error(missing_key, CardCore.ErrorCode.MISSING_KEY)
		assert_eq(_find_error(result, CardCore.ErrorCode.MISSING_KEY).path, key)
	var unknown: Dictionary = _valid()
	unknown["unexpected"] = 1
	_expect_error(unknown, CardCore.ErrorCode.UNKNOWN_KEY)
	for key: String in ["keep_closed", "max_tiles", "max_ticks"]:
		var optional: Dictionary = _valid()
		optional.erase(key)
		assert_true(CardCore.parse_dictionary(optional).is_ok())
	for key: String in ["id", "title_key", "goal_key", "postcard_id"]:
		for bad_value: Variant in ["", "   "]:
			var empty_card: Dictionary = _valid()
			empty_card[key] = bad_value
			_expect_error(empty_card, CardCore.ErrorCode.INVALID_VALUE)
		for bad_type: Variant in [7, null, [], {}]:
			var wrong_type: Dictionary = _valid()
			wrong_type[key] = bad_type
			_expect_error(wrong_type, CardCore.ErrorCode.WRONG_TYPE)


func test_hint_validation() -> void:
	var null_hint: Dictionary = _valid()
	null_hint["hint"] = null
	_expect_error(null_hint, CardCore.ErrorCode.WRONG_TYPE)
	var array_hint: Dictionary = _valid()
	array_hint["hint"] = []
	_expect_error(array_hint, CardCore.ErrorCode.WRONG_TYPE)
	for key: String in ["text_key", "icon"]:
		var missing: Dictionary = _valid()
		missing["hint"].erase(key)
		var result: Variant = _expect_error(missing, CardCore.ErrorCode.MISSING_KEY)
		assert_eq(_find_error(result, CardCore.ErrorCode.MISSING_KEY).path, "hint.%s" % key)
		for bad_value: Variant in ["", "  ", 4, null]:
			var bad_card: Dictionary = _valid()
			bad_card["hint"][key] = bad_value
			if typeof(bad_value) == TYPE_STRING:
				_expect_error(bad_card, CardCore.ErrorCode.INVALID_VALUE)
			else:
				_expect_error(bad_card, CardCore.ErrorCode.WRONG_TYPE)
	var unknown: Dictionary = _valid()
	unknown["hint"]["extra"] = "x"
	var unknown_result: Variant = _expect_error(unknown, CardCore.ErrorCode.UNKNOWN_KEY)
	assert_eq(_find_error(unknown_result, CardCore.ErrorCode.UNKNOWN_KEY).path, "hint.extra")


func test_board_keys_dimensions_and_types() -> void:
	var not_object: Dictionary = _valid()
	not_object["board"] = []
	_expect_error(not_object, CardCore.ErrorCode.WRONG_TYPE)
	for key: String in ["width", "height", "blocked", "sources", "flowers", "initial_tiles"]:
		var missing: Dictionary = _valid()
		missing["board"].erase(key)
		var result: Variant = _expect_error(missing, CardCore.ErrorCode.MISSING_KEY)
		assert_eq(_find_error(result, CardCore.ErrorCode.MISSING_KEY).path, "board.%s" % key)
	var unknown: Dictionary = _valid()
	unknown["board"]["extra"] = true
	_expect_error(unknown, CardCore.ErrorCode.UNKNOWN_KEY)
	for key: String in ["blocked", "sources", "flowers", "initial_tiles"]:
		for bad_value: Variant in ["not-an-array", {}]:
			var bad_type: Dictionary = _valid()
			bad_type["board"][key] = bad_value
			_expect_error(bad_type, CardCore.ErrorCode.WRONG_TYPE)
	for key: String in ["width", "height"]:
		for bad_value: Variant in [0, 13, -1, 100]:
			var range_card: Dictionary = _valid()
			range_card["board"][key] = bad_value
			_expect_error(range_card, CardCore.ErrorCode.INVALID_RANGE)
		for bad_type: Variant in ["5", 5.0, true, null, []]:
			var typed: Dictionary = _valid()
			typed["board"][key] = bad_type
			_expect_error(typed, CardCore.ErrorCode.WRONG_TYPE)
	var min_result: Variant = CardCore.parse_dictionary(_minimal_card(1, 1))
	assert_true(min_result.is_ok(), _error_summary(min_result))
	assert_eq(min_result.card.width, 1)
	assert_eq(min_result.card.height, 1)
	var max_result: Variant = CardCore.parse_dictionary(_minimal_card(12, 12))
	assert_true(max_result.is_ok(), _error_summary(max_result))
	assert_eq(max_result.card.width, 12)
	assert_eq(max_result.card.height, 12)


func test_blocked_entries_validation() -> void:
	var not_object: Dictionary = _valid()
	not_object["board"]["blocked"][0] = "2,2"
	_expect_error(not_object, CardCore.ErrorCode.WRONG_TYPE)
	var missing: Dictionary = _valid()
	missing["board"]["blocked"][0].erase("x")
	var missing_result: Variant = _expect_error(missing, CardCore.ErrorCode.MISSING_KEY)
	assert_eq(
		_find_error(missing_result, CardCore.ErrorCode.MISSING_KEY).path, "board.blocked[0].x"
	)
	var unknown: Dictionary = _valid()
	unknown["board"]["blocked"][0]["z"] = 0
	var unknown_result: Variant = _expect_error(unknown, CardCore.ErrorCode.UNKNOWN_KEY)
	assert_eq(
		_find_error(unknown_result, CardCore.ErrorCode.UNKNOWN_KEY).path, "board.blocked[0].z"
	)
	for bad_value: Variant in ["2", 2.0, true, null]:
		var wrong_type: Dictionary = _valid()
		wrong_type["board"]["blocked"][0]["y"] = bad_value
		_expect_error(wrong_type, CardCore.ErrorCode.WRONG_TYPE)
	for cell: Array in [[-1, 0], [0, -1], [5, 0], [0, 5]]:
		var out_of_bounds: Dictionary = _valid()
		out_of_bounds["board"]["blocked"] = [{"x": cell[0], "y": cell[1]}]
		_expect_error(out_of_bounds, CardCore.ErrorCode.OUT_OF_BOUNDS)
	var duplicate: Dictionary = _valid()
	duplicate["board"]["blocked"] = [{"x": 2, "y": 2}, {"x": 2, "y": 2}]
	_expect_error(duplicate, CardCore.ErrorCode.OVERLAPPING_CELL)


func test_source_entries_sides_and_unique_ids() -> void:
	var not_object: Dictionary = _valid()
	not_object["board"]["sources"][0] = "src"
	_expect_error(not_object, CardCore.ErrorCode.WRONG_TYPE)
	for key: String in ["id", "x", "y", "channel", "sides"]:
		var missing: Dictionary = _valid()
		missing["board"]["sources"][0].erase(key)
		var result: Variant = _expect_error(missing, CardCore.ErrorCode.MISSING_KEY)
		assert_eq(
			_find_error(result, CardCore.ErrorCode.MISSING_KEY).path, "board.sources[0].%s" % key
		)
	var unknown: Dictionary = _valid()
	unknown["board"]["sources"][0]["extra"] = 1
	_expect_error(unknown, CardCore.ErrorCode.UNKNOWN_KEY)
	for bad_id: Variant in ["", "   ", 5, null]:
		var bad_source: Dictionary = _valid()
		bad_source["board"]["sources"][0]["id"] = bad_id
		if typeof(bad_id) == TYPE_STRING:
			_expect_error(bad_source, CardCore.ErrorCode.INVALID_VALUE)
		else:
			_expect_error(bad_source, CardCore.ErrorCode.WRONG_TYPE)
	for bad_value: Variant in ["0", 0.0, true, null]:
		var wrong_xy: Dictionary = _valid()
		wrong_xy["board"]["sources"][0]["y"] = bad_value
		_expect_error(wrong_xy, CardCore.ErrorCode.WRONG_TYPE)
	for cell: Array in [[-1, 0], [5, 0], [0, -1], [0, 5]]:
		var out_of_bounds: Dictionary = _valid()
		out_of_bounds["board"]["sources"][0]["x"] = cell[0]
		out_of_bounds["board"]["sources"][0]["y"] = cell[1]
		var result: Variant = _expect_error(out_of_bounds, CardCore.ErrorCode.OUT_OF_BOUNDS)
		assert_eq(_find_error(result, CardCore.ErrorCode.OUT_OF_BOUNDS).path, "board.sources[0]")
	for bad_channel: String in ["fire", "", "WATER"]:
		var channel_card: Dictionary = _valid()
		channel_card["board"]["sources"][0]["channel"] = bad_channel
		_expect_error(channel_card, CardCore.ErrorCode.INVALID_VALUE)
	for bad_type: Variant in [1, true, null]:
		var channel_type: Dictionary = _valid()
		channel_type["board"]["sources"][0]["channel"] = bad_type
		_expect_error(channel_type, CardCore.ErrorCode.WRONG_TYPE)
	for bad_sides: Variant in ["east", [1]]:
		var sides_card: Dictionary = _valid()
		sides_card["board"]["sources"][0]["sides"] = bad_sides
		_expect_error(sides_card, CardCore.ErrorCode.WRONG_TYPE)
	var empty_sides: Dictionary = _valid()
	empty_sides["board"]["sources"][0]["sides"] = []
	_expect_error(empty_sides, CardCore.ErrorCode.INVALID_VALUE)
	for bad_side: String in ["up", "", "EAST"]:
		var invalid_side: Dictionary = _valid()
		invalid_side["board"]["sources"][0]["sides"] = [bad_side]
		_expect_error(invalid_side, CardCore.ErrorCode.INVALID_VALUE)
	var duplicate_side: Dictionary = _valid()
	duplicate_side["board"]["sources"][0]["sides"] = ["east", "east"]
	_expect_error(duplicate_side, CardCore.ErrorCode.INVALID_VALUE)
	for entry: Array in [[0, 0, "north"], [0, 0, "west"], [4, 1, "east"], [1, 4, "south"]]:
		var leaving: Dictionary = _valid()
		leaving["board"]["sources"][0]["x"] = entry[0]
		leaving["board"]["sources"][0]["y"] = entry[1]
		leaving["board"]["sources"][0]["sides"] = [entry[2]]
		var result: Variant = _expect_error(leaving, CardCore.ErrorCode.SOURCE_SIDE_LEAVES_BOARD)
		assert_eq(
			_find_error(result, CardCore.ErrorCode.SOURCE_SIDE_LEAVES_BOARD).path,
			"board.sources[0].sides[0]"
		)
	var corner: Dictionary = _valid()
	corner["board"]["sources"][0]["x"] = 4
	corner["board"]["sources"][0]["y"] = 4
	corner["board"]["sources"][0]["sides"] = ["north", "west"]
	assert_true(CardCore.parse_dictionary(corner).is_ok())
	var all_sides: Dictionary = _valid()
	all_sides["board"]["sources"][0]["x"] = 2
	all_sides["board"]["sources"][0]["y"] = 1
	all_sides["board"]["sources"][0]["sides"] = ["north", "east", "south", "west"]
	assert_true(CardCore.parse_dictionary(all_sides).is_ok())
	var duplicate_sources: Dictionary = _valid()
	var dup_source: Dictionary = _valid()["board"]["sources"][0]
	dup_source["x"] = 1
	dup_source["y"] = 1
	duplicate_sources["board"]["sources"].append(dup_source)
	var source_dup_result: Variant = _expect_error(
		duplicate_sources, CardCore.ErrorCode.DUPLICATE_ID
	)
	assert_eq(
		_find_error(source_dup_result, CardCore.ErrorCode.DUPLICATE_ID).path, "board.sources[1].id"
	)
	var duplicate_flowers: Dictionary = _valid()
	var dup_flower: Dictionary = _valid()["board"]["flowers"][0]
	dup_flower["x"] = 1
	dup_flower["y"] = 1
	duplicate_flowers["board"]["flowers"].append(dup_flower)
	_expect_error(duplicate_flowers, CardCore.ErrorCode.DUPLICATE_ID)
	var shared: Dictionary = _valid()
	var shared_flower: Dictionary = _valid()["board"]["flowers"][0]
	shared_flower["id"] = "src_water"
	shared_flower["x"] = 1
	shared_flower["y"] = 1
	shared["board"]["flowers"].append(shared_flower)
	var shared_result: Variant = _expect_error(shared, CardCore.ErrorCode.DUPLICATE_ID)
	assert_eq(
		_find_error(shared_result, CardCore.ErrorCode.DUPLICATE_ID).path, "board.flowers[2].id"
	)


func test_flower_entries_overlaps_and_channels() -> void:
	var not_object: Dictionary = _valid()
	not_object["board"]["flowers"][0] = 3
	_expect_error(not_object, CardCore.ErrorCode.WRONG_TYPE)
	for key: String in ["id", "x", "y", "required_channels"]:
		var missing: Dictionary = _valid()
		missing["board"]["flowers"][0].erase(key)
		var result: Variant = _expect_error(missing, CardCore.ErrorCode.MISSING_KEY)
		assert_eq(
			_find_error(result, CardCore.ErrorCode.MISSING_KEY).path, "board.flowers[0].%s" % key
		)
	var unknown: Dictionary = _valid()
	unknown["board"]["flowers"][0]["extra"] = 1
	_expect_error(unknown, CardCore.ErrorCode.UNKNOWN_KEY)
	for bad_id: Variant in ["", "  ", 9, null]:
		var bad_flower: Dictionary = _valid()
		bad_flower["board"]["flowers"][0]["id"] = bad_id
		if typeof(bad_id) == TYPE_STRING:
			_expect_error(bad_flower, CardCore.ErrorCode.INVALID_VALUE)
		else:
			_expect_error(bad_flower, CardCore.ErrorCode.WRONG_TYPE)
	for cell: Array in [[-1, 0], [5, 0], [0, -1], [0, 5]]:
		var out_of_bounds: Dictionary = _valid()
		out_of_bounds["board"]["flowers"][0]["x"] = cell[0]
		out_of_bounds["board"]["flowers"][0]["y"] = cell[1]
		var result: Variant = _expect_error(out_of_bounds, CardCore.ErrorCode.OUT_OF_BOUNDS)
		assert_eq(_find_error(result, CardCore.ErrorCode.OUT_OF_BOUNDS).path, "board.flowers[0]")
	var not_array: Dictionary = _valid()
	not_array["board"]["flowers"][0]["required_channels"] = "water"
	_expect_error(not_array, CardCore.ErrorCode.WRONG_TYPE)
	var wrong_entry: Dictionary = _valid()
	wrong_entry["board"]["flowers"][0]["required_channels"] = [1]
	_expect_error(wrong_entry, CardCore.ErrorCode.WRONG_TYPE)
	for bad_list: Array in [[], ["fire"], [""], ["water", "water"]]:
		var invalid: Dictionary = _valid()
		invalid["board"]["flowers"][0]["required_channels"] = bad_list
		_expect_error(invalid, CardCore.ErrorCode.INVALID_VALUE)
	var both: Dictionary = _valid()
	both["board"]["flowers"][0]["required_channels"] = ["water", "light"]
	var both_result: Variant = CardCore.parse_dictionary(both)
	assert_true(both_result.is_ok(), _error_summary(both_result))
	assert_eq(both_result.card.flowers[0].required_channels, Sg.CHANNEL_ALL)
	var overlaps: Array = [
		["sources", 0, 2, 2, "east"],
		["flowers", 0, 2, 2, null],
		["sources", 0, 4, 0, "west"],
		["flowers", 1, 4, 0, null],
		["initial_tiles", 0, 0, 0, null],
		["initial_tiles", 0, 4, 0, null],
		["initial_tiles", 0, 2, 2, null],
		["initial_tiles", 1, 1, 0, null],
	]
	for entry: Array in overlaps:
		var card: Dictionary = _valid()
		card["board"][entry[0]][entry[1]]["x"] = entry[2]
		card["board"][entry[0]][entry[1]]["y"] = entry[3]
		if entry[4] != null:
			card["board"][entry[0]][entry[1]]["sides"] = [entry[4]]
		_expect_error(card, CardCore.ErrorCode.OVERLAPPING_CELL)


func test_initial_tiles_state_and_allowed_coverage() -> void:
	var not_object: Dictionary = _valid()
	not_object["board"]["initial_tiles"][0] = []
	_expect_error(not_object, CardCore.ErrorCode.WRONG_TYPE)
	for key: String in ["x", "y", "type"]:
		var missing: Dictionary = _valid()
		missing["board"]["initial_tiles"][0].erase(key)
		var result: Variant = _expect_error(missing, CardCore.ErrorCode.MISSING_KEY)
		assert_eq(
			_find_error(result, CardCore.ErrorCode.MISSING_KEY).path,
			"board.initial_tiles[0].%s" % key
		)
	var unknown: Dictionary = _valid()
	unknown["board"]["initial_tiles"][0]["extra"] = 1
	var unknown_result: Variant = _expect_error(unknown, CardCore.ErrorCode.UNKNOWN_KEY)
	assert_eq(
		_find_error(unknown_result, CardCore.ErrorCode.UNKNOWN_KEY).path,
		"board.initial_tiles[0].extra"
	)
	for cell: Array in [[-1, 0], [5, 0], [0, -1], [0, 5]]:
		var out_of_bounds: Dictionary = _valid()
		out_of_bounds["board"]["initial_tiles"][0]["x"] = cell[0]
		out_of_bounds["board"]["initial_tiles"][0]["y"] = cell[1]
		var result: Variant = _expect_error(out_of_bounds, CardCore.ErrorCode.OUT_OF_BOUNDS)
		assert_eq(
			_find_error(result, CardCore.ErrorCode.OUT_OF_BOUNDS).path, "board.initial_tiles[0]"
		)
	for bad_type: Variant in [5, true, null]:
		var wrong_type: Dictionary = _valid()
		wrong_type["board"]["initial_tiles"][0]["type"] = bad_type
		_expect_error(wrong_type, CardCore.ErrorCode.WRONG_TYPE)
	for bad_name: String in ["wire", "", "Straight"]:
		var invalid_type: Dictionary = _valid()
		invalid_type["board"]["initial_tiles"][0]["type"] = bad_name
		_expect_error(invalid_type, CardCore.ErrorCode.INVALID_VALUE)
	for bad_rotation: Variant in [-1, 4, 99]:
		var rotation_range: Dictionary = _valid()
		rotation_range["board"]["initial_tiles"][0]["rotation"] = bad_rotation
		_expect_error(rotation_range, CardCore.ErrorCode.INVALID_RANGE)
	for bad_rotation_type: Variant in ["1", 1.0, true, null]:
		var rotation_type: Dictionary = _valid()
		rotation_type["board"]["initial_tiles"][0]["rotation"] = bad_rotation_type
		_expect_error(rotation_type, CardCore.ErrorCode.WRONG_TYPE)
	for bad_locked: Variant in ["true", 1, 0, null]:
		var locked_type: Dictionary = _valid()
		locked_type["board"]["initial_tiles"][0]["locked"] = bad_locked
		_expect_error(locked_type, CardCore.ErrorCode.WRONG_TYPE)
	for bad_state: Variant in [[], "open", 1, true]:
		var state_type: Dictionary = _valid()
		state_type["board"]["initial_tiles"][0]["state"] = bad_state
		_expect_error(state_type, CardCore.ErrorCode.WRONG_TYPE)
	var incompatible: Array = [
		["straight", {"valve_open": true}],
		["elbow", {"filter_channel": "water"}],
		["gate", {"filter_channel": "light"}],
		["valve", {"filter_channel": "water"}],
		["filter", {"valve_open": true}],
	]
	for entry: Array in incompatible:
		var card: Dictionary = _valid()
		card["board"]["initial_tiles"][0]["type"] = entry[0]
		card["board"]["initial_tiles"][0]["state"] = entry[1]
		if not card["allowed_tiles"].has(entry[0]):
			card["allowed_tiles"].append(entry[0])
		_expect_error(card, CardCore.ErrorCode.INCOMPATIBLE_TILE_STATE)
	for tile_type: String in ["straight", "valve", "filter"]:
		var card: Dictionary = _valid()
		card["board"]["initial_tiles"][0]["type"] = tile_type
		card["board"]["initial_tiles"][0]["state"] = {"bogus": 1}
		var result: Variant = _expect_error(card, CardCore.ErrorCode.UNKNOWN_KEY)
		assert_eq(
			_find_error(result, CardCore.ErrorCode.UNKNOWN_KEY).path,
			"board.initial_tiles[0].state.bogus"
		)
	for bad_open: Variant in ["true", 1, 0, null]:
		var valve: Dictionary = _valid()
		valve["board"]["initial_tiles"][2]["state"]["valve_open"] = bad_open
		_expect_error(valve, CardCore.ErrorCode.WRONG_TYPE)
	for bad_channel: Variant in [1, true, null]:
		var filter_type: Dictionary = _valid()
		filter_type["board"]["initial_tiles"][1]["state"]["filter_channel"] = bad_channel
		_expect_error(filter_type, CardCore.ErrorCode.WRONG_TYPE)
	for bad_channel: String in ["fire", "", "WATER"]:
		var filter_value: Dictionary = _valid()
		filter_value["board"]["initial_tiles"][1]["state"]["filter_channel"] = bad_channel
		_expect_error(filter_value, CardCore.ErrorCode.INVALID_VALUE)
	var light_filter: Dictionary = _valid()
	light_filter["board"]["initial_tiles"][1]["state"]["filter_channel"] = "light"
	var light_result: Variant = CardCore.parse_dictionary(light_filter)
	assert_true(light_result.is_ok(), _error_summary(light_result))
	assert_eq(light_result.card.initial_tiles[1].filter_channel, Sg.CHANNEL_LIGHT)
	var open_valve: Dictionary = _valid()
	open_valve["board"]["initial_tiles"][2]["state"] = {"valve_open": true}
	var open_result: Variant = CardCore.parse_dictionary(open_valve)
	assert_true(open_result.is_ok(), _error_summary(open_result))
	assert_eq(open_result.card.initial_tiles[2].valve_open, true)
	for tile_type: String in ["straight", "elbow", "splitter", "bridge", "delay", "gate"]:
		var empty_state: Dictionary = _minimal_card(3, 3)
		empty_state["allowed_tiles"] = [tile_type]
		empty_state["board"]["initial_tiles"] = [{"x": 1, "y": 1, "type": tile_type, "state": {}}]
		var result: Variant = CardCore.parse_dictionary(empty_state)
		assert_true(result.is_ok(), "%s state: %s" % [tile_type, _error_summary(result)])
		assert_eq(result.card.initial_tiles[0].valve_open, true)
		assert_eq(result.card.initial_tiles[0].filter_channel, Sg.CHANNEL_WATER)
	var missing_filter: Dictionary = _valid()
	missing_filter["allowed_tiles"] = ["straight", "elbow"]
	missing_filter["board"]["initial_tiles"].resize(2)
	var filter_result: Variant = _expect_error(
		missing_filter, CardCore.ErrorCode.DISALLOWED_INITIAL_TILE_TYPE
	)
	var filter_error: Variant = _find_error(
		filter_result, CardCore.ErrorCode.DISALLOWED_INITIAL_TILE_TYPE
	)
	assert_eq(filter_error.path, "board.initial_tiles[1].type")
	assert_true(filter_error.message.contains("filter"))
	var missing_straight: Dictionary = _valid()
	missing_straight["allowed_tiles"] = ["elbow", "splitter", "filter", "valve"]
	var straight_result: Variant = _expect_error(
		missing_straight, CardCore.ErrorCode.DISALLOWED_INITIAL_TILE_TYPE
	)
	var straight_error: Variant = _find_error(
		straight_result, CardCore.ErrorCode.DISALLOWED_INITIAL_TILE_TYPE
	)
	assert_eq(straight_error.path, "board.initial_tiles[0].type")
	assert_true(straight_error.message.contains("straight"))
	var all_allowed: Dictionary = _minimal_card(4, 4)
	all_allowed["allowed_tiles"] = [
		"straight", "elbow", "splitter", "bridge", "valve", "delay", "filter", "gate"
	]
	all_allowed["board"]["initial_tiles"] = []
	var all_result: Variant = CardCore.parse_dictionary(all_allowed)
	assert_true(all_result.is_ok(), _error_summary(all_result))
	assert_eq(all_result.card.allowed_tiles.size(), 8)


func test_allowed_tiles_bloom_targets_keep_closed_and_limits() -> void:
	for bad_allowed: Variant in [[], "straight", ["straight", "wire"], ["straight", "straight"]]:
		var allowed_card: Dictionary = _valid()
		allowed_card["allowed_tiles"] = bad_allowed
		_expect_error(allowed_card, CardCore.ErrorCode.INVALID_ALLOWED_TILES)
	for bad_entry: Variant in ["", "  ", 1, null, true]:
		var entry_card: Dictionary = _valid()
		entry_card["allowed_tiles"] = ["straight", bad_entry]
		_expect_error(entry_card, CardCore.ErrorCode.INVALID_ALLOWED_TILES)
	var missing_bloom: Dictionary = _valid()
	missing_bloom.erase("bloom_targets")
	_expect_error(missing_bloom, CardCore.ErrorCode.MISSING_KEY)
	for bad_bloom: Variant in [
		[], "flower_target", [1], [null], [""], ["  "], ["flower_target", "flower_target"]
	]:
		var bloom_card: Dictionary = _valid()
		bloom_card["bloom_targets"] = bad_bloom
		_expect_error(bloom_card, CardCore.ErrorCode.INVALID_BLOOM_TARGETS)
	var unknown_bloom: Dictionary = _valid()
	unknown_bloom["bloom_targets"] = ["flower_missing"]
	var bloom_result: Variant = _expect_error(
		unknown_bloom, CardCore.ErrorCode.UNKNOWN_CONSTRAINT_ID
	)
	assert_eq(
		_find_error(bloom_result, CardCore.ErrorCode.UNKNOWN_CONSTRAINT_ID).path, "bloom_targets[0]"
	)
	var not_array_closed: Dictionary = _valid()
	not_array_closed["keep_closed"] = "flower_closed"
	_expect_error(not_array_closed, CardCore.ErrorCode.WRONG_TYPE)
	for bad_entry: Variant in [1, null, true, [], {}]:
		var closed_type: Dictionary = _valid()
		closed_type["keep_closed"] = [bad_entry]
		_expect_error(closed_type, CardCore.ErrorCode.WRONG_TYPE)
	for bad_id: String in ["", "   "]:
		var closed_empty: Dictionary = _valid()
		closed_empty["keep_closed"] = [bad_id]
		_expect_error(closed_empty, CardCore.ErrorCode.INVALID_VALUE)
	var duplicate_closed: Dictionary = _valid()
	duplicate_closed["keep_closed"] = ["flower_closed", "flower_closed"]
	_expect_error(duplicate_closed, CardCore.ErrorCode.DUPLICATE_ID)
	var unknown_closed: Dictionary = _valid()
	unknown_closed["keep_closed"] = ["flower_missing"]
	var closed_result: Variant = _expect_error(
		unknown_closed, CardCore.ErrorCode.UNKNOWN_CONSTRAINT_ID
	)
	assert_eq(
		_find_error(closed_result, CardCore.ErrorCode.UNKNOWN_CONSTRAINT_ID).path, "keep_closed[0]"
	)
	var overlapping: Dictionary = _valid()
	overlapping["keep_closed"] = ["flower_target"]
	var overlap_result: Variant = _expect_error(
		overlapping, CardCore.ErrorCode.OVERLAPPING_CONSTRAINT_ID
	)
	assert_eq(
		_find_error(overlap_result, CardCore.ErrorCode.OVERLAPPING_CONSTRAINT_ID).path,
		"keep_closed[0]"
	)
	var empty_closed: Dictionary = _valid()
	empty_closed["keep_closed"] = []
	assert_true(CardCore.parse_dictionary(empty_closed).is_ok())
	var target_and_closed: Dictionary = _valid()
	target_and_closed["board"]["flowers"].append(
		{"id": "flower_extra", "x": 4, "y": 4, "required_channels": ["light"]}
	)
	target_and_closed["bloom_targets"] = ["flower_target", "flower_extra"]
	target_and_closed["keep_closed"] = ["flower_closed"]
	assert_true(CardCore.parse_dictionary(target_and_closed).is_ok())
	assert_true(CardCore.parse_dictionary(target_and_closed).card.bloom_targets.has("flower_extra"))
	var zero_tiles: Dictionary = _valid()
	zero_tiles["max_tiles"] = 0
	var zero_result: Variant = CardCore.parse_dictionary(zero_tiles)
	assert_true(zero_result.is_ok(), _error_summary(zero_result))
	assert_true(zero_result.card.has_max_tiles)
	assert_eq(zero_result.card.max_tiles, 0)
	var big_tiles: Dictionary = _valid()
	big_tiles["max_tiles"] = 50
	assert_true(CardCore.parse_dictionary(big_tiles).is_ok())
	var negative_tiles: Dictionary = _valid()
	negative_tiles["max_tiles"] = -1
	_expect_error(negative_tiles, CardCore.ErrorCode.INVALID_RANGE)
	for bad_type: Variant in ["3", 3.0, true, null, []]:
		var typed_tiles: Dictionary = _valid()
		typed_tiles["max_tiles"] = bad_type
		_expect_error(typed_tiles, CardCore.ErrorCode.WRONG_TYPE)
	for valid_ticks: int in [1, 64, 256]:
		var ticks_card: Dictionary = _valid()
		ticks_card["max_ticks"] = valid_ticks
		var result: Variant = CardCore.parse_dictionary(ticks_card)
		assert_true(result.is_ok(), _error_summary(result))
		assert_eq(result.card.max_ticks, valid_ticks)
	for invalid_ticks: int in [0, -1, 257, 1000]:
		var range_card: Dictionary = _valid()
		range_card["max_ticks"] = invalid_ticks
		_expect_error(range_card, CardCore.ErrorCode.INVALID_RANGE)
	for bad_type: Variant in ["64", 64.0, true, null]:
		var typed_ticks: Dictionary = _valid()
		typed_ticks["max_ticks"] = bad_type
		_expect_error(typed_ticks, CardCore.ErrorCode.WRONG_TYPE)


func test_multiple_errors_and_result_types() -> void:
	var broken: Dictionary = _minimal_card(3, 3)
	broken.erase("title_key")
	broken["unknown_root"] = true
	broken["allowed_tiles"] = []
	broken["board"]["sources"] = [{"id": "", "x": "bad", "y": 0, "channel": "fire", "sides": []}]
	broken["board"]["blocked"] = [{"x": 99, "y": 0}]
	broken["board"]["initial_tiles"] = [{"x": 0, "y": 1, "type": "straight", "state": []}]
	broken["bloom_targets"] = ["missing"]
	broken["keep_closed"] = ["missing"]
	broken["max_ticks"] = 0
	var result: Variant = CardCore.parse_dictionary(broken)
	assert_false(result.is_ok())
	assert_null(result.card)
	assert_true(result.errors.size() >= 8)
	for code: int in [
		CardCore.ErrorCode.MISSING_KEY,
		CardCore.ErrorCode.UNKNOWN_KEY,
		CardCore.ErrorCode.INVALID_ALLOWED_TILES,
		CardCore.ErrorCode.WRONG_TYPE,
		CardCore.ErrorCode.INVALID_VALUE,
		CardCore.ErrorCode.OUT_OF_BOUNDS,
		CardCore.ErrorCode.UNKNOWN_CONSTRAINT_ID,
		CardCore.ErrorCode.INVALID_RANGE,
	]:
		_assert_has_code(result, code)
	for error: Variant in result.errors:
		assert_true(error is CardCore.CardError)
		assert_false(error.message.is_empty())
		assert_eq(typeof(error.path), TYPE_STRING)
		assert_eq(typeof(error.code), TYPE_INT)
		assert_true(error.is_error())
	var empty_result: Variant = CardCore.parse_dictionary({})
	assert_false(empty_result.is_ok())
	assert_eq(empty_result.errors.size(), 9)
	var weird: Dictionary = _valid()
	weird["board"]["sources"] = [null, 1, []]
	weird["board"]["flowers"] = [null]
	weird["board"]["initial_tiles"] = [null]
	var weird_result: Variant = CardCore.parse_dictionary(weird)
	assert_false(weird_result.is_ok())
	assert_null(weird_result.card)
	var ok_result: Variant = CardCore.parse_dictionary(_base_card())
	assert_true(ok_result.is_ok())
	assert_eq(ok_result.errors.size(), 0)
	assert_false(ok_result.has_error_code(CardCore.ErrorCode.NONE))
	var bad_result: Variant = CardCore.parse_json("{")
	assert_false(bad_result.is_ok())
	assert_true(bad_result.has_error_code(CardCore.ErrorCode.MALFORMED_JSON))
	var error: Variant = bad_result.errors[0]
	assert_true(error is CardCore.CardError)
	assert_eq(error.code, CardCore.ErrorCode.MALFORMED_JSON)
	assert_eq(error.path, "$")
	var synthetic: Variant = CardCore.CardError.new(
		CardCore.ErrorCode.INVALID_VALUE, "id", "bad id"
	)
	assert_eq(synthetic.code, CardCore.ErrorCode.INVALID_VALUE)
	assert_eq(synthetic.path, "id")
	assert_eq(synthetic.message, "bad id")
	assert_true(CardCore.ParseResult.new().errors.is_empty())


func test_create_board_maps_config_and_returns_independent_boards() -> void:
	var result: Variant = CardCore.parse_dictionary(_base_card())
	assert_true(result.is_ok(), _error_summary(result))
	var card: Variant = result.card
	var config_one: Dictionary = card.to_board_config()
	var config_two: Dictionary = card.to_board_config()
	assert_ne(config_one["sources"][0], config_two["sources"][0])
	assert_ne(config_one["tiles"][0], config_two["tiles"][0])
	var creation_one: Variant = card.create_board()
	var creation_two: Variant = card.create_board()
	assert_true(creation_one.error.is_ok())
	assert_true(creation_two.error.is_ok())
	assert_ne(creation_one.board, creation_two.board)
	var board_one: Variant = creation_one.board
	var board_two: Variant = creation_two.board
	assert_eq(board_one.get_tile(Vector2i(3, 0)).valve_open, false)
	assert_true(board_one.rotate_tile(Vector2i(2, 0)).is_ok())
	assert_true(board_one.toggle_valve(Vector2i(3, 0)).is_ok())
	assert_true(board_one.set_filter_channel(Vector2i(2, 0), Sg.CHANNEL_LIGHT).is_ok())
	assert_eq(board_one.get_tile(Vector2i(3, 0)).valve_open, true)
	assert_eq(board_one.get_tile(Vector2i(2, 0)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(board_two.get_tile(Vector2i(3, 0)).valve_open, false)
	assert_eq(board_two.get_tile(Vector2i(2, 0)).filter_channel, Sg.CHANNEL_WATER)
	assert_eq(board_two.get_tile(Vector2i(2, 0)).rotation, 1)
	assert_eq(board_one.remove_tile(Vector2i(1, 0)).code, Sg.ErrorCode.LOCKED_TILE)
	assert_eq(board_two.get_tile_cells().size(), 3)
	board_two.reset()
	assert_eq(board_two.get_tile(Vector2i(3, 0)).valve_open, false)


func test_card_definition_script_has_no_scene_tree_network_or_writes() -> void:
	var source_text: String = FileAccess.get_file_as_string(CARD_SCRIPT_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_TOKENS:
		assert_false(source_text.contains(token), "card_definition.gd references %s" % token)
	var card_script: Variant = CardCore.new()
	assert_eq(card_script.get_class(), "RefCounted")
	assert_false(card_script is Node)


func _assert_fixture_basic_board(creation: Variant) -> void:
	assert_not_null(creation.error)
	assert_true(creation.error.is_ok(), "board creation failed: %s" % creation.error.message)
	var board: Variant = creation.board
	assert_not_null(board)
	assert_eq(board.width, 5)
	assert_eq(board.height, 5)
	assert_eq(board.get_blocked_cells(), [Vector2i(2, 2)] as Array[Vector2i])
	assert_true(board.is_fixture(Vector2i(0, 0)))
	assert_true(board.is_fixture(Vector2i(4, 0)))
	assert_true(board.is_fixture(Vector2i(0, 4)))
	var board_sources: Array = board.get_sources()
	assert_eq(board_sources.size(), 1)
	assert_eq(board_sources[0].id, "src_water")
	assert_eq(board_sources[0].cell, Vector2i(0, 0))
	assert_eq(board_sources[0].channel, Sg.CHANNEL_WATER)
	assert_eq(board_sources[0].sides, [Sg.Direction.EAST] as Array[int])
	var board_flowers: Array = board.get_flowers()
	assert_eq(board_flowers.size(), 2)
	assert_eq(board_flowers[0].id, "flower_closed")
	assert_eq(board_flowers[0].cell, Vector2i(0, 4))
	assert_eq(board_flowers[0].required_channels, Sg.CHANNEL_LIGHT)
	assert_eq(board_flowers[1].id, "flower_target")
	assert_eq(board_flowers[1].cell, Vector2i(4, 0))
	assert_eq(board_flowers[1].required_channels, Sg.CHANNEL_WATER)
	var expected_cells: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
	assert_eq(board.get_tile_cells(), expected_cells)
	var board_straight: Variant = board.get_tile(Vector2i(1, 0))
	assert_eq(board_straight.tile_type, Sg.TileType.STRAIGHT)
	assert_eq(board_straight.rotation, 1)
	assert_eq(board_straight.locked, true)
	var board_filter: Variant = board.get_tile(Vector2i(2, 0))
	assert_eq(board_filter.tile_type, Sg.TileType.FILTER)
	assert_eq(board_filter.rotation, 1)
	assert_eq(board_filter.locked, false)
	assert_eq(board_filter.filter_channel, Sg.CHANNEL_WATER)
	var board_valve: Variant = board.get_tile(Vector2i(3, 0))
	assert_eq(board_valve.tile_type, Sg.TileType.VALVE)
	assert_eq(board_valve.rotation, 1)
	assert_eq(board_valve.locked, false)
	assert_eq(board_valve.valve_open, false)
	assert_eq(board.unlocked_tile_count(), 2)
	var sorted_allowed: Array[int] = [
		Sg.TileType.STRAIGHT,
		Sg.TileType.ELBOW,
		Sg.TileType.SPLITTER,
		Sg.TileType.VALVE,
		Sg.TileType.FILTER,
	]
	assert_eq(board.get_allowed_tile_types(), sorted_allowed)


func _base_card() -> Dictionary:
	return {
		"schema_version": 1,
		"id": "fixture_basic",
		"title_key": "CARD_FIXTURE_BASIC_TITLE",
		"goal_key": "CARD_FIXTURE_BASIC_GOAL",
		"hint": {"text_key": "CARD_FIXTURE_BASIC_HINT", "icon": "hint.elbow"},
		"postcard_id": "postcard_fixture_basic",
		"board":
		{
			"width": 5,
			"height": 5,
			"blocked": [{"x": 2, "y": 2}],
			"sources": [{"id": "src_water", "x": 0, "y": 0, "channel": "water", "sides": ["east"]}],
			"flowers":
			[
				{"id": "flower_target", "x": 4, "y": 0, "required_channels": ["water"]},
				{"id": "flower_closed", "x": 0, "y": 4, "required_channels": ["light"]},
			],
			"initial_tiles":
			[
				{
					"x": 1,
					"y": 0,
					"type": "straight",
					"rotation": 1,
					"locked": true,
					"state": {},
				},
				{
					"x": 2,
					"y": 0,
					"type": "filter",
					"rotation": 1,
					"locked": false,
					"state": {"filter_channel": "water"},
				},
				{
					"x": 3,
					"y": 0,
					"type": "valve",
					"rotation": 1,
					"locked": false,
					"state": {"valve_open": false},
				},
			],
		},
		"allowed_tiles": ["straight", "elbow", "splitter", "filter", "valve"],
		"bloom_targets": ["flower_target"],
		"keep_closed": ["flower_closed"],
		"max_tiles": 3,
		"max_ticks": 64,
	}


func _minimal_card(width: int, height: int) -> Dictionary:
	return {
		"schema_version": 1,
		"id": "minimal",
		"title_key": "TITLE",
		"goal_key": "GOAL",
		"hint": {"text_key": "HINT", "icon": "hint.icon"},
		"postcard_id": "postcard_minimal",
		"board":
		{
			"width": width,
			"height": height,
			"blocked": [],
			"sources": [],
			"flowers":
			[
				{
					"id": "flower_a",
					"x": width - 1,
					"y": height - 1,
					"required_channels": ["water"],
				}
			],
			"initial_tiles": [],
		},
		"allowed_tiles": ["straight"],
		"bloom_targets": ["flower_a"],
	}


func _valid() -> Dictionary:
	return _base_card()


func _expect_error(card: Dictionary, expected_code: int) -> Array:
	var result: Variant = CardCore.parse_dictionary(card)
	assert_false(result.is_ok())
	assert_null(result.card)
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


func _find_error(result: Variant, expected_code: int) -> Variant:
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
