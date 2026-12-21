extends GdToolsTest

## Tests for the built-in Sandbox presets module (FR-1, NFR-1, AC-1).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Presets := preload("res://games/signal_garden/core/sg_sandbox_presets.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const PRESET_SCRIPT_PATH: String = "res://games/signal_garden/core/sg_sandbox_presets.gd"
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

const N: int = Sg.Direction.NORTH
const E: int = Sg.Direction.EAST
const S: int = Sg.Direction.SOUTH
const W: int = Sg.Direction.WEST


func test_preset_order_default_and_lookup_helpers() -> void:
	var expected_order: Array[String] = ["blank", "two_brooks", "quiet_corner", "crossroads"]
	assert_eq(Presets.ids(), expected_order)
	assert_eq(Presets.PRESET_IDS, expected_order)
	assert_eq(Presets.DEFAULT_SEED, "blank")
	assert_eq(Presets.default_seed(), "blank")
	assert_eq(Presets.BOARD_WIDTH, 7)
	assert_eq(Presets.BOARD_HEIGHT, 7)
	var listed: Array[String] = Presets.ids()
	listed.append("extra")
	assert_eq(Presets.ids(), expected_order, "ids() should return a copy")
	for seed: String in expected_order:
		assert_true(Presets.has_preset(seed))
	for unknown: String in ["", "Blank", "unknown", "two_brook", " blank "]:
		assert_false(Presets.has_preset(unknown), unknown)
	assert_eq(Presets.get_preset("unknown")["id"], "blank")
	assert_eq(Presets.get_preset("")["id"], "blank")
	assert_eq(Presets.next_seed("blank"), "two_brooks", "next seed should follow fixed order")
	assert_eq(Presets.next_seed("two_brooks"), "quiet_corner")
	assert_eq(Presets.next_seed("quiet_corner"), "crossroads")
	assert_eq(Presets.next_seed("crossroads"), "blank", "next seed should wrap around")
	assert_eq(Presets.previous_seed("blank"), "crossroads", "previous seed should wrap around")
	assert_eq(Presets.previous_seed("two_brooks"), "blank")
	assert_eq(Presets.previous_seed("quiet_corner"), "two_brooks")
	assert_eq(Presets.previous_seed("crossroads"), "quiet_corner")
	assert_eq(Presets.next_seed("unknown"), "two_brooks")
	assert_eq(Presets.previous_seed("unknown"), "crossroads")


func test_preset_copy_keys_are_exact() -> void:
	var expected_keys: Dictionary = {
		"blank": ["SG_SANDBOX_BLANK_TITLE", "SG_SANDBOX_BLANK_NOTE"],
		"two_brooks": ["SG_SANDBOX_TWO_BROOKS_TITLE", "SG_SANDBOX_TWO_BROOKS_NOTE"],
		"quiet_corner": ["SG_SANDBOX_QUIET_CORNER_TITLE", "SG_SANDBOX_QUIET_CORNER_NOTE"],
		"crossroads": ["SG_SANDBOX_CROSSROADS_TITLE", "SG_SANDBOX_CROSSROADS_NOTE"],
	}
	for seed: String in Presets.ids():
		var preset: Dictionary = Presets.get_preset(seed)
		assert_eq(preset["id"], seed)
		assert_eq(preset["title_key"], expected_keys[seed][0])
		assert_eq(preset["note_key"], expected_keys[seed][1])
		assert_eq(preset["width"], 7)
		assert_eq(preset["height"], 7)
		assert_eq(preset["allowed_tiles"], Sg.all_tile_types())


func test_get_preset_returns_fresh_deep_copy() -> void:
	var first: Dictionary = Presets.get_preset("two_brooks")
	first["id"] = "mutated"
	first["blocked"].append(Vector2i(0, 0))
	first["allowed_tiles"].append(99)
	first["sources"][0].sides.append(S)
	first["sources"].clear()
	first["flowers"].clear()
	first["tiles"].clear()
	var second: Dictionary = Presets.get_preset("two_brooks")
	assert_eq(second["id"], "two_brooks")
	assert_eq(second["blocked"].size(), 4)
	assert_eq(second["allowed_tiles"].size(), 8)
	assert_eq(second["sources"].size(), 2)
	assert_eq(second["sources"][0].sides, [E, S] as Array[int])
	assert_eq(second["flowers"].size(), 3)
	assert_eq(second["tiles"].size(), 6)


func test_every_preset_builds_valid_7x7_board_and_allows_all_tiles() -> void:
	for seed: String in Presets.ids():
		var preset: Dictionary = Presets.get_preset(seed)
		var result: Variant = BoardCore.create(preset)
		assert_not_null(result.error, seed)
		assert_true(result.error.is_ok(), "%s: %s" % [seed, result.error.message])
		assert_not_null(result.board, seed)
		var board: Variant = result.board
		assert_eq(board.width, 7, seed)
		assert_eq(board.height, 7, seed)
		assert_eq(board.get_allowed_tile_types(), Sg.all_tile_types(), seed)
		assert_eq(board.get_allowed_tile_types().size(), 8, seed)
		for tile_type: int in Sg.all_tile_types():
			assert_true(board.is_tile_type_allowed(tile_type), seed)
		assert_eq(board.get_blocked_cells().size(), preset["blocked"].size(), seed)
		assert_eq(board.get_sources().size(), preset["sources"].size(), seed)
		assert_eq(board.get_flowers().size(), preset["flowers"].size(), seed)
		assert_eq(board.get_tile_cells().size(), preset["tiles"].size(), seed)
		assert_eq(board.unlocked_tile_count(), preset["tiles"].size(), seed)
		for cell: Vector2i in board.get_tile_cells():
			assert_false(board.get_tile(cell).locked, "%s: starter tile must be unlocked" % seed)
		var placed_types: Array[int] = []
		for tile_type: int in Sg.all_tile_types():
			var free_cell: Vector2i = _first_free_cell(board)
			assert_ne(free_cell, Vector2i(-1, -1), "%s: needs a free cell" % seed)
			var place_error: Variant = board.place_tile(free_cell, tile_type)
			assert_true(place_error.is_ok(), "%s: %s" % [seed, place_error.message])
			placed_types.append(board.get_tile(free_cell).tile_type)
		assert_eq(placed_types, Sg.all_tile_types(), seed)


func test_blank_preset_has_open_plot_sources_flowers_and_no_starters() -> void:
	var preset: Dictionary = Presets.get_preset("blank")
	var snapshot: Dictionary = _snapshot_preset(preset)
	assert_eq(snapshot["blocked"], [])
	assert_eq(snapshot["tiles"], [])
	assert_eq(
		snapshot["sources"],
		[
			["src_light", Vector2i(3, 0), Sg.CHANNEL_LIGHT, [S]],
			["src_water", Vector2i(0, 3), Sg.CHANNEL_WATER, [E]],
		]
	)
	assert_eq(
		snapshot["flowers"],
		[
			["flower_garden", Vector2i(6, 6), Sg.CHANNEL_ALL],
			["flower_light", Vector2i(3, 6), Sg.CHANNEL_LIGHT],
			["flower_water", Vector2i(6, 3), Sg.CHANNEL_WATER],
		]
	)
	var result: Variant = BoardCore.create(preset)
	assert_true(result.error.is_ok())
	assert_eq(result.board.get_tile_cells(), [] as Array[Vector2i])
	assert_eq(result.board.unlocked_tile_count(), 0)


func test_each_preset_has_fixed_fixtures_and_starter_tiles() -> void:
	var expected: Dictionary = {
		"blank":
		{
			"blocked": [],
			"sources":
			[
				["src_light", Vector2i(3, 0), Sg.CHANNEL_LIGHT, [S]],
				["src_water", Vector2i(0, 3), Sg.CHANNEL_WATER, [E]],
			],
			"flowers":
			[
				["flower_garden", Vector2i(6, 6), Sg.CHANNEL_ALL],
				["flower_light", Vector2i(3, 6), Sg.CHANNEL_LIGHT],
				["flower_water", Vector2i(6, 3), Sg.CHANNEL_WATER],
			],
			"tiles": [],
		},
		"two_brooks":
		{
			"blocked": [Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 4), Vector2i(3, 5)],
			"sources":
			[
				["src_light", Vector2i(4, 0), Sg.CHANNEL_LIGHT, [S, W]],
				["src_water", Vector2i(0, 2), Sg.CHANNEL_WATER, [E, S]],
			],
			"flowers":
			[
				["flower_bridge", Vector2i(5, 5), Sg.CHANNEL_ALL],
				["flower_light", Vector2i(1, 5), Sg.CHANNEL_LIGHT],
				["flower_water", Vector2i(6, 2), Sg.CHANNEL_WATER],
			],
			"tiles":
			[
				[4, 1, Sg.TileType.STRAIGHT, 0, true, Sg.CHANNEL_WATER],
				[5, 1, Sg.TileType.BRIDGE, 0, true, Sg.CHANNEL_WATER],
				[1, 2, Sg.TileType.STRAIGHT, 1, true, Sg.CHANNEL_WATER],
				[2, 2, Sg.TileType.ELBOW, 1, true, Sg.CHANNEL_WATER],
				[2, 4, Sg.TileType.DELAY, 0, true, Sg.CHANNEL_WATER],
				[5, 4, Sg.TileType.FILTER, 0, true, Sg.CHANNEL_LIGHT],
			],
		},
		"quiet_corner":
		{
			"blocked": [Vector2i(2, 3), Vector2i(5, 5), Vector2i(6, 5), Vector2i(5, 6)],
			"sources":
			[
				["src_light", Vector2i(2, 0), Sg.CHANNEL_LIGHT, [S, E]],
				["src_water", Vector2i(0, 4), Sg.CHANNEL_WATER, [E, N]],
			],
			"flowers":
			[
				["flower_both", Vector2i(0, 0), Sg.CHANNEL_ALL],
				["flower_light", Vector2i(4, 6), Sg.CHANNEL_LIGHT],
				["flower_water", Vector2i(6, 2), Sg.CHANNEL_WATER],
			],
			"tiles":
			[
				[1, 1, Sg.TileType.VALVE, 1, false, Sg.CHANNEL_WATER],
				[2, 1, Sg.TileType.SPLITTER, 2, true, Sg.CHANNEL_WATER],
				[3, 2, Sg.TileType.ELBOW, 1, true, Sg.CHANNEL_WATER],
				[1, 4, Sg.TileType.STRAIGHT, 1, true, Sg.CHANNEL_WATER],
				[4, 4, Sg.TileType.GATE, 0, true, Sg.CHANNEL_WATER],
				[4, 5, Sg.TileType.DELAY, 3, true, Sg.CHANNEL_WATER],
			],
		},
		"crossroads":
		{
			"blocked": [Vector2i(0, 0), Vector2i(6, 0), Vector2i(0, 6), Vector2i(6, 6)],
			"sources":
			[
				["src_light", Vector2i(3, 0), Sg.CHANNEL_LIGHT, [S, W, E]],
				["src_water", Vector2i(0, 3), Sg.CHANNEL_WATER, [E, N, S]],
			],
			"flowers":
			[
				["flower_corner_a", Vector2i(1, 1), Sg.CHANNEL_WATER],
				["flower_corner_b", Vector2i(5, 5), Sg.CHANNEL_LIGHT],
				["flower_light", Vector2i(3, 6), Sg.CHANNEL_LIGHT],
				["flower_water", Vector2i(6, 3), Sg.CHANNEL_WATER],
			],
			"tiles":
			[
				[2, 2, Sg.TileType.FILTER, 0, true, Sg.CHANNEL_LIGHT],
				[3, 2, Sg.TileType.STRAIGHT, 0, true, Sg.CHANNEL_WATER],
				[5, 2, Sg.TileType.GATE, 1, true, Sg.CHANNEL_WATER],
				[2, 3, Sg.TileType.STRAIGHT, 1, true, Sg.CHANNEL_WATER],
				[3, 3, Sg.TileType.BRIDGE, 0, true, Sg.CHANNEL_WATER],
				[4, 3, Sg.TileType.STRAIGHT, 1, true, Sg.CHANNEL_WATER],
				[3, 4, Sg.TileType.STRAIGHT, 0, true, Sg.CHANNEL_WATER],
				[4, 4, Sg.TileType.VALVE, 2, false, Sg.CHANNEL_WATER],
			],
		},
	}
	for seed: String in Presets.ids():
		var snapshot: Dictionary = _snapshot_preset(Presets.get_preset(seed))
		assert_eq(snapshot, expected[seed], "fixed layout mismatch for %s" % seed)


func test_named_presets_differ_meaningfully_from_each_other_and_blank() -> void:
	var snapshots: Dictionary = {}
	for seed: String in Presets.ids():
		snapshots[seed] = _snapshot_preset(Presets.get_preset(seed))
	for named: String in ["two_brooks", "quiet_corner", "crossroads"]:
		var snapshot: Dictionary = snapshots[named]
		assert_false(snapshot["blocked"].is_empty(), "%s needs blocked cells" % named)
		assert_false(snapshot["tiles"].is_empty(), "%s needs starter tiles" % named)
		assert_ne(snapshot["blocked"], snapshots["blank"]["blocked"], named)
		assert_ne(snapshot["sources"], snapshots["blank"]["sources"], named)
		assert_ne(snapshot["flowers"], snapshots["blank"]["flowers"], named)
		assert_ne(snapshot["tiles"], snapshots["blank"]["tiles"], named)
	var ids: Array[String] = Presets.ids()
	for i: int in range(ids.size()):
		for j: int in range(i + 1, ids.size()):
			var left: String = ids[i]
			var right: String = ids[j]
			assert_ne(snapshots[left]["blocked"], snapshots[right]["blocked"])
			assert_ne(snapshots[left]["sources"], snapshots[right]["sources"])
			assert_ne(snapshots[left]["flowers"], snapshots[right]["flowers"])
			assert_ne(snapshots[left]["tiles"], snapshots[right]["tiles"])


func test_preset_script_is_pure_and_refcounted() -> void:
	var source_text: String = FileAccess.get_file_as_string(PRESET_SCRIPT_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_TOKENS:
		assert_false(source_text.contains(token), "sg_sandbox_presets.gd references %s" % token)
	var script_instance: Variant = Presets.new()
	assert_eq(script_instance.get_class(), "RefCounted")
	assert_false(script_instance is Node)


func _first_free_cell(board: Variant) -> Vector2i:
	for y: int in range(board.height):
		for x: int in range(board.width):
			var cell: Vector2i = Vector2i(x, y)
			if (
				not board.is_blocked(cell)
				and not board.is_fixture(cell)
				and not board.has_tile(cell)
			):
				return cell
	return Vector2i(-1, -1)


func _snapshot_preset(preset: Dictionary) -> Dictionary:
	var result: Variant = BoardCore.create(preset)
	assert_true(result.error.is_ok(), "preset should create a board: %s" % result.error.message)
	var board: Variant = result.board
	var blocked: Array = _cells(board.get_blocked_cells())
	var sources: Array = []
	for source: Variant in board.get_sources():
		sources.append([source.id, source.cell, source.channel, _ints(source.sides)])
	var flowers: Array = []
	for flower: Variant in board.get_flowers():
		flowers.append([flower.id, flower.cell, flower.required_channels])
	var tiles: Array = []
	for cell: Vector2i in board.get_tile_cells():
		var tile: Variant = board.get_tile(cell)
		assert_false(tile.locked)
		(
			tiles
			. append(
				[
					cell.x,
					cell.y,
					tile.tile_type,
					tile.rotation,
					tile.valve_open,
					tile.filter_channel,
				]
			)
		)
	return {"blocked": blocked, "sources": sources, "flowers": flowers, "tiles": tiles}


func _cells(cells: Array) -> Array:
	var result: Array = []
	for cell: Vector2i in cells:
		result.append(cell)
	return result


func _ints(values: Array) -> Array:
	var result: Array = []
	for value: int in values:
		result.append(int(value))
	return result
