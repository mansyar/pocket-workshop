extends GdToolsTest

## Tests for the pure Sandbox profile state schema helpers (FR-5, NFR-1, NFR-2, AC-5).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Presets := preload("res://games/signal_garden/core/sg_sandbox_presets.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const SandboxState := preload("res://games/signal_garden/core/sg_sandbox_state.gd")
const STATE_SCRIPT_PATH: String = "res://games/signal_garden/core/sg_sandbox_state.gd"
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


func test_state_script_is_pure_and_refcounted() -> void:
	var source_text: String = FileAccess.get_file_as_string(STATE_SCRIPT_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_TOKENS:
		assert_false(source_text.contains(token), "sg_sandbox_state.gd references %s" % token)
	var script_instance: Variant = SandboxState.new()
	assert_eq(script_instance.get_class(), "RefCounted")
	assert_false(script_instance is Node)


func test_defaults_are_blank_with_no_tiles_and_fresh_copies() -> void:
	var first: Dictionary = SandboxState.defaults()
	assert_eq(first, {"seed": "blank", "tiles": []})
	assert_eq(typeof(first["seed"]), TYPE_STRING)
	assert_eq(typeof(first["tiles"]), TYPE_ARRAY)
	first["seed"] = "crossroads"
	first["tiles"].append({"x": 1})
	assert_eq(SandboxState.defaults(), {"seed": "blank", "tiles": []})
	assert_eq(SandboxState.default_for_seed("blank"), SandboxState.defaults())
	assert_eq(SandboxState.default_for_seed("ghost"), SandboxState.defaults())


func test_normalize_seed_accepts_known_ids_and_falls_back_to_blank() -> void:
	for seed: String in Presets.ids():
		assert_eq(SandboxState.normalize_seed(seed), seed)
		assert_eq(SandboxState.normalize_seed("  %s  " % seed), seed)
	for bad_value: Variant in ["", "ghost", "Blank", 7, 2.5, true, null, [], {}]:
		assert_eq(SandboxState.normalize_seed(bad_value), "blank", str(bad_value))


func test_default_for_seed_serializes_each_preset_starter_layout() -> void:
	var expected_starters: Dictionary = {
		"blank": [],
		"two_brooks":
		[
			{
				"x": 4,
				"y": 1,
				"type": "straight",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 5,
				"y": 1,
				"type": "bridge",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 1,
				"y": 2,
				"type": "straight",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 2,
				"y": 2,
				"type": "elbow",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 2,
				"y": 4,
				"type": "delay",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 5,
				"y": 4,
				"type": "filter",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "light"
			},
		],
		"quiet_corner":
		[
			{
				"x": 1,
				"y": 1,
				"type": "valve",
				"rotation": 1,
				"valve_open": false,
				"filter_channel": "water"
			},
			{
				"x": 2,
				"y": 1,
				"type": "splitter",
				"rotation": 2,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 3,
				"y": 2,
				"type": "elbow",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 1,
				"y": 4,
				"type": "straight",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 4,
				"y": 4,
				"type": "gate",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 4,
				"y": 5,
				"type": "delay",
				"rotation": 3,
				"valve_open": true,
				"filter_channel": "water"
			},
		],
		"crossroads":
		[
			{
				"x": 2,
				"y": 2,
				"type": "filter",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "light"
			},
			{
				"x": 3,
				"y": 2,
				"type": "straight",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 5,
				"y": 2,
				"type": "gate",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 2,
				"y": 3,
				"type": "straight",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 3,
				"y": 3,
				"type": "bridge",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 4,
				"y": 3,
				"type": "straight",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 3,
				"y": 4,
				"type": "straight",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water"
			},
			{
				"x": 4,
				"y": 4,
				"type": "valve",
				"rotation": 2,
				"valve_open": false,
				"filter_channel": "water"
			},
		],
	}
	for seed: String in Presets.ids():
		var layout: Dictionary = SandboxState.default_for_seed(seed)
		assert_eq(
			layout,
			{"seed": seed, "tiles": expected_starters[seed]},
			"starter layout mismatch for %s" % seed
		)
		assert_eq(SandboxState.normalize({"seed": seed}), layout)
		assert_eq(SandboxState.normalize({"seed": seed, "tiles": "bad"}), layout)
		assert_eq(SandboxState.normalize({"seed": seed, "tiles": {}}), layout)
		assert_eq(SandboxState.normalize(layout), layout, "normalization must be idempotent")
		layout["tiles"].clear()
	assert_eq(SandboxState.default_for_seed("two_brooks")["tiles"].size(), 6)


func test_normalize_legacy_invalid_and_unknown_seeds_fall_back_to_blank() -> void:
	for bad_value: Variant in [null, 3, 2.5, "text", [], [1, 2], true]:
		assert_eq(SandboxState.normalize(bad_value), SandboxState.defaults(), str(bad_value))
	var tile: Dictionary = _tile(1, 1, "straight")
	for bad_data: Variant in [
		{},
		{"seed": null},
		{"seed": 7},
		{"seed": 3.5},
		{"seed": true},
		{"seed": []},
		{"seed": {}},
		{"seed": "ghost"},
		{"seed": "ghost", "tiles": [tile]},
		{"seed": 7, "tiles": [tile]},
		{"tiles": [tile]},
		{"notes": {"draft": true}, "levels": [1, 2, 3]},
	]:
		assert_eq(SandboxState.normalize(bad_data), SandboxState.defaults(), str(bad_data))
	assert_eq(
		SandboxState.normalize({"seed": "  two_brooks  "}),
		SandboxState.default_for_seed("two_brooks")
	)


func test_known_seed_explicit_tile_array_is_authoritative() -> void:
	assert_eq(
		SandboxState.normalize({"seed": "two_brooks", "tiles": []}),
		{"seed": "two_brooks", "tiles": []}
	)
	var layout: Dictionary = {
		"seed": "quiet_corner",
		"tiles":
		[
			{
				"x": 6,
				"y": 1,
				"type": "filter",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "light",
			},
			{
				"x": 2,
				"y": 2,
				"type": "valve",
				"rotation": 3,
				"valve_open": false,
				"filter_channel": "water",
			},
		],
	}
	var normalized: Dictionary = SandboxState.normalize(layout)
	assert_eq(normalized, layout)
	assert_eq(normalized["tiles"].size(), 2, "explicit tiles replace starter layout")


func test_tile_validation_defaults_dedupes_and_sorts_row_major() -> void:
	var raw: Dictionary = {
		"seed": "crossroads",
		"extra": "drop",
		"tiles":
		[
			"not a tile",
			5,
			null,
			{"y": 1, "type": "straight"},
			{"x": 1, "type": "straight"},
			{"x": "1", "y": 1, "type": "straight"},
			{"x": 1.5, "y": 1, "type": "straight"},
			{"x": -1, "y": 1, "type": "straight"},
			{"x": 7, "y": 1, "type": "straight"},
			{"x": 1, "y": 7, "type": "straight"},
			{"x": -1e20, "y": 1, "type": "straight"},
			{"x": 1e20, "y": 1, "type": "straight"},
			{"x": 0, "y": 0, "type": "straight"},
			{"x": 6, "y": 6, "type": "straight"},
			{"x": 0, "y": 3, "type": "straight"},
			{"x": 3, "y": 0, "type": "straight"},
			{"x": 6, "y": 3, "type": "straight"},
			{"x": 2, "y": 1, "type": 7},
			{"x": 2, "y": 1, "type": "pipe"},
			{"x": 2, "y": 1, "type": "Straight"},
			{"x": 2, "y": 1},
			{"x": 2, "y": 1, "type": "straight", "rotation": "1"},
			{"x": 2, "y": 1, "type": "straight", "rotation": 4},
			{"x": 2, "y": 1, "type": "straight", "rotation": -1},
			{"x": 2, "y": 1, "type": "straight", "rotation": 1.5},
			{"x": 2, "y": 1, "type": "straight", "rotation": null},
			{
				"x": 1,
				"y": 2,
				"type": "elbow",
				"rotation": 2,
				"valve_open": "yes",
				"filter_channel": "sun",
				"unknown_key": true,
			},
			{
				"x": 1,
				"y": 2,
				"type": "straight",
				"rotation": 3,
				"valve_open": false,
				"filter_channel": "light",
			},
			{
				"x": 5,
				"y": 4,
				"type": "valve",
				"rotation": 2.0,
				"valve_open": false,
				"filter_channel": "light",
			},
			{"x": 4.0, "y": 1.0, "type": "delay"},
			{"x": 2, "y": 5, "type": "gate"},
			{"x": 2, "y": 5, "type": "elbow"},
			{"x": 3, "y": 5, "type": "filter", "valve_open": 0, "filter_channel": 2},
		],
	}
	var before: Dictionary = raw.duplicate(true)
	var normalized: Dictionary = SandboxState.normalize(raw)
	assert_eq(raw, before, "normalize must not mutate caller input")
	assert_eq(normalized.size(), 2)
	assert_eq(normalized["seed"], "crossroads")
	var expected: Array = [
		{
			"x": 4,
			"y": 1,
			"type": "delay",
			"rotation": 0,
			"valve_open": true,
			"filter_channel": "water"
		},
		{
			"x": 1,
			"y": 2,
			"type": "elbow",
			"rotation": 2,
			"valve_open": true,
			"filter_channel": "water"
		},
		{
			"x": 5,
			"y": 4,
			"type": "valve",
			"rotation": 2,
			"valve_open": false,
			"filter_channel": "light"
		},
		{
			"x": 2,
			"y": 5,
			"type": "gate",
			"rotation": 0,
			"valve_open": true,
			"filter_channel": "water"
		},
		{
			"x": 3,
			"y": 5,
			"type": "filter",
			"rotation": 0,
			"valve_open": true,
			"filter_channel": "water"
		},
	]
	assert_eq(normalized["tiles"], expected)
	var cells: Array = []
	for entry: Dictionary in normalized["tiles"]:
		assert_eq(entry.size(), 6, "normalized tile must contain exactly six fields")
		assert_eq(typeof(entry["x"]), TYPE_INT)
		assert_eq(typeof(entry["y"]), TYPE_INT)
		assert_eq(typeof(entry["type"]), TYPE_STRING)
		assert_eq(typeof(entry["rotation"]), TYPE_INT)
		assert_eq(typeof(entry["valve_open"]), TYPE_BOOL)
		assert_eq(typeof(entry["filter_channel"]), TYPE_STRING)
		cells.append(Vector2i(entry["x"], entry["y"]))
	assert_eq(
		cells, [Vector2i(4, 1), Vector2i(1, 2), Vector2i(5, 4), Vector2i(2, 5), Vector2i(3, 5)]
	)
	assert_eq(SandboxState.normalize(normalized), normalized, "normalization must be idempotent")
	normalized["tiles"][0]["x"] = 99
	assert_eq(raw, before, "normalized output must not share state with caller input")


func test_invalid_duplicate_does_not_claim_cell_and_explicit_empty_stays_empty() -> void:
	var normalized: Dictionary = (
		SandboxState
		. normalize(
			{
				"seed": "blank",
				"tiles":
				[
					{"x": 2, "y": 2, "type": "straight", "rotation": 9},
					{"x": 2, "y": 2, "type": "elbow", "rotation": 1},
				],
			}
		)
	)
	assert_eq(
		normalized,
		{
			"seed": "blank",
			"tiles":
			[
				{
					"x": 2,
					"y": 2,
					"type": "elbow",
					"rotation": 1,
					"valve_open": true,
					"filter_channel": "water",
				}
			],
		}
	)
	assert_eq(
		SandboxState.normalize({"seed": "blank", "tiles": []}), {"seed": "blank", "tiles": []}
	)


func test_tile_to_dict_converts_state_and_handles_null() -> void:
	assert_eq(SandboxState.tile_to_dict(Vector2i(1, 2), null), {})
	var valve: Sg.TileState = Sg.TileState.new(Sg.TileType.VALVE, 3, false, false, Sg.CHANNEL_WATER)
	assert_eq(
		SandboxState.tile_to_dict(Vector2i(1, 2), valve),
		{
			"x": 1,
			"y": 2,
			"type": "valve",
			"rotation": 3,
			"valve_open": false,
			"filter_channel": "water",
		}
	)
	var filter: Sg.TileState = Sg.TileState.new(Sg.TileType.FILTER, 1, true, true, Sg.CHANNEL_LIGHT)
	assert_eq(
		SandboxState.tile_to_dict(Vector2i(4, 5), filter),
		{
			"x": 4,
			"y": 5,
			"type": "filter",
			"rotation": 1,
			"valve_open": true,
			"filter_channel": "light",
		}
	)
	var unknown: Sg.TileState = Sg.TileState.new(99, 0, false, true, 0)
	assert_eq(SandboxState.tile_to_dict(Vector2i(0, 0), unknown)["type"], "")
	assert_eq(SandboxState.tile_to_dict(Vector2i(0, 0), unknown)["filter_channel"], "water")


func test_encode_board_includes_starters_and_placed_tile_state() -> void:
	for seed: String in Presets.ids():
		var preset: Dictionary = Presets.get_preset(seed)
		var created: Variant = BoardCore.create(preset)
		assert_true(created.error.is_ok(), seed)
		var encoded: Dictionary = SandboxState.encode_board(seed, created.board)
		assert_eq(encoded, SandboxState.default_for_seed(seed), seed)
	var blank_result: Variant = BoardCore.create(Presets.get_preset("blank"))
	var board: Variant = blank_result.board
	assert_true(board.place_tile(Vector2i(1, 1), Sg.TileType.VALVE, 2).is_ok())
	assert_true(board.toggle_valve(Vector2i(1, 1)).is_ok())
	assert_true(board.place_tile(Vector2i(4, 4), Sg.TileType.FILTER, 1).is_ok())
	assert_true(board.set_filter_channel(Vector2i(4, 4), Sg.CHANNEL_LIGHT).is_ok())
	assert_true(board.place_tile(Vector2i(2, 4), Sg.TileType.STRAIGHT, 0).is_ok())
	assert_true(board.rotate_tile(Vector2i(2, 4)).is_ok())
	assert_eq(
		SandboxState.encode_board("blank", board),
		{
			"seed": "blank",
			"tiles":
			[
				{
					"x": 1,
					"y": 1,
					"type": "valve",
					"rotation": 2,
					"valve_open": false,
					"filter_channel": "water"
				},
				{
					"x": 2,
					"y": 4,
					"type": "straight",
					"rotation": 1,
					"valve_open": true,
					"filter_channel": "water"
				},
				{
					"x": 4,
					"y": 4,
					"type": "filter",
					"rotation": 1,
					"valve_open": true,
					"filter_channel": "light"
				},
			],
		}
	)
	assert_eq(SandboxState.encode_board("crossroads", board)["seed"], "crossroads")
	var crossroads: Dictionary = SandboxState.encode_board("crossroads", board)
	var encoded_cells: Array = []
	for entry: Dictionary in crossroads["tiles"]:
		encoded_cells.append(Vector2i(entry["x"], entry["y"]))
	assert_eq(encoded_cells, [Vector2i(2, 4), Vector2i(4, 4)])


func test_encode_board_handles_unknown_seed_and_invalid_board() -> void:
	assert_eq(
		SandboxState.encode_board("crossroads", null), SandboxState.default_for_seed("crossroads")
	)
	assert_eq(SandboxState.encode_board("unknown", "not a board"), SandboxState.defaults())
	var blank_result: Variant = BoardCore.create(Presets.get_preset("blank"))
	var board: Variant = blank_result.board
	assert_true(board.place_tile(Vector2i(0, 0), Sg.TileType.STRAIGHT).is_ok())
	var encoded: Dictionary = SandboxState.encode_board("crossroads", board)
	assert_eq(
		encoded,
		{"seed": "crossroads", "tiles": []},
		"tile on a blocked cell for the target seed should be dropped"
	)
	var encoded_unknown: Dictionary = SandboxState.encode_board("ghost", board)
	assert_eq(encoded_unknown["seed"], "blank")
	assert_eq(encoded_unknown["tiles"].size(), 1)


func test_to_board_config_and_create_board_preserve_layout_and_fixtures() -> void:
	var layout: Dictionary = {
		"seed": "two_brooks",
		"tiles":
		[
			{
				"x": 1,
				"y": 1,
				"type": "valve",
				"rotation": 3,
				"valve_open": false,
				"filter_channel": "water",
			},
			{
				"x": 6,
				"y": 6,
				"type": "filter",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "light",
			},
		],
	}
	var config: Dictionary = SandboxState.to_board_config(layout)
	var config_result: Variant = BoardCore.create(config)
	assert_true(config_result.error.is_ok(), config_result.error.message)
	var result: Variant = SandboxState.create_board(layout)
	assert_true(result.error.is_ok(), result.error.message)
	var board: Variant = result.board
	assert_eq(board.width, 7)
	assert_eq(board.height, 7)
	assert_eq(board.get_allowed_tile_types(), Sg.all_tile_types())
	var preset: Dictionary = Presets.get_preset("two_brooks")
	assert_eq(board.get_blocked_cells().size(), preset["blocked"].size())
	assert_eq(board.get_sources().size(), 2)
	assert_eq(board.get_flowers().size(), 3)
	assert_true(board.is_blocked(Vector2i(3, 1)))
	assert_true(board.is_fixture(Vector2i(0, 2)))
	assert_eq(board.unlocked_tile_count(), 2)
	var valve: Variant = board.get_tile(Vector2i(1, 1))
	assert_eq(valve.tile_type, Sg.TileType.VALVE)
	assert_eq(valve.rotation, 3)
	assert_eq(valve.locked, false)
	assert_eq(valve.valve_open, false)
	assert_eq(valve.filter_channel, Sg.CHANNEL_WATER)
	var filter: Variant = board.get_tile(Vector2i(6, 6))
	assert_eq(filter.tile_type, Sg.TileType.FILTER)
	assert_eq(filter.rotation, 1)
	assert_eq(filter.valve_open, true)
	assert_eq(filter.filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(SandboxState.encode_board("two_brooks", board), SandboxState.normalize(layout))
	assert_true(board.place_tile(Vector2i(2, 4), Sg.TileType.ELBOW).is_ok())
	board.reset()
	assert_eq(board.get_tile_cells().size(), 2)
	assert_eq(SandboxState.encode_board("two_brooks", board), SandboxState.normalize(layout))
	var empty_layout: Variant = SandboxState.create_board({"seed": "two_brooks", "tiles": []})
	assert_true(empty_layout.error.is_ok())
	assert_eq(empty_layout.board.get_tile_cells(), [] as Array[Vector2i])
	assert_true(empty_layout.board.is_blocked(Vector2i(3, 1)))
	assert_true(empty_layout.board.is_fixture(Vector2i(4, 0)))
	var legacy: Variant = SandboxState.create_board({})
	assert_true(legacy.error.is_ok())
	assert_eq(legacy.board.width, 7)
	assert_eq(legacy.board.get_tile_cells(), [] as Array[Vector2i])
	assert_eq(legacy.board.get_sources().size(), 2)
	assert_eq(legacy.board.get_flowers().size(), 3)
	var unknown: Variant = SandboxState.create_board(
		{"seed": "ghost", "tiles": [_tile(1, 1, "straight")]}
	)
	assert_true(unknown.error.is_ok())
	assert_eq(unknown.board.get_tile_cells(), [] as Array[Vector2i])
	assert_eq(unknown.board.get_sources().size(), 2)


func _tile(x: int, y: int, type_name: String) -> Dictionary:
	return {
		"x": x,
		"y": y,
		"type": type_name,
		"rotation": 0,
		"valve_open": true,
		"filter_channel": "water",
	}
