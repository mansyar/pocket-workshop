extends GdToolsTest

## Unit tests for the editable Signal Garden board state (FR-2, NFR-1, AC-2).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const RulesCore := preload("res://games/signal_garden/core/tile_rules.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")

const N: int = Sg.Direction.NORTH
const E: int = Sg.Direction.EAST
const S: int = Sg.Direction.SOUTH
const W: int = Sg.Direction.WEST
const CORE_PATHS: Array[String] = [
	"res://games/signal_garden/core/sg_types.gd",
	"res://games/signal_garden/core/tile_rules.gd",
	"res://games/signal_garden/core/board_state.gd",
]
const FORBIDDEN_CORE_TOKENS: Array[String] = [
	"SceneTree",
	"Node",
	"get_tree",
	"autoload",
	"RandomNumberGenerator",
	"randf",
	"randi",
	"FileAccess",
	"HTTPRequest",
	"HTTPClient",
	"TCPServer",
	"StreamPeer",
]


func test_default_board_is_7x7_with_all_eight_tiles_allowed() -> void:
	var result := BoardCore.create()
	assert_not_null(result.error)
	assert_true(result.error.is_ok())
	assert_eq(result.error.code, Sg.ErrorCode.NONE)
	assert_not_null(result.board)
	var board = result.board
	assert_eq(board.width, 7)
	assert_eq(board.height, 7)
	assert_eq(Sg.DEFAULT_WIDTH, 7)
	assert_eq(Sg.DEFAULT_HEIGHT, 7)
	assert_eq(Sg.MIN_DIMENSION, 1)
	assert_eq(Sg.MAX_DIMENSION, 12)
	assert_eq(board.get_allowed_tile_types(), Sg.all_tile_types())
	for tile_type: int in range(8):
		assert_true(board.is_tile_type_allowed(tile_type))
	assert_false(board.is_tile_type_allowed(-1))
	assert_false(board.is_tile_type_allowed(8))
	assert_eq(board.get_tile_cells(), [] as Array[Vector2i])
	assert_eq(board.get_blocked_cells(), [] as Array[Vector2i])
	assert_eq(board.get_sources().size(), 0)
	assert_eq(board.get_flowers().size(), 0)
	assert_eq(board.unlocked_tile_count(), 0)
	assert_true(board.is_in_bounds(Vector2i(0, 0)))
	assert_true(board.is_in_bounds(Vector2i(6, 6)))
	assert_false(board.is_in_bounds(Vector2i(-1, 0)))
	assert_false(board.is_in_bounds(Vector2i(0, -1)))
	assert_false(board.is_in_bounds(Vector2i(7, 0)))
	assert_false(board.is_in_bounds(Vector2i(0, 7)))
	assert_false(board.has_tile(Vector2i(0, 0)))
	assert_null(board.get_tile(Vector2i(0, 0)))


func test_create_dimensions_accept_range_and_reject_invalid() -> void:
	var tiny: Variant = _create_ok({"width": 1, "height": 1})
	assert_eq(tiny.width, 1)
	assert_eq(tiny.height, 1)
	assert_true(tiny.is_in_bounds(Vector2i(0, 0)))
	assert_false(tiny.is_in_bounds(Vector2i(1, 0)))
	var largest: Variant = _create_ok({"width": 12, "height": 12})
	assert_eq(largest.width, 12)
	assert_eq(largest.height, 12)
	assert_true(largest.is_in_bounds(Vector2i(11, 11)))
	var rectangular: Variant = _create_ok({"width": 3, "height": 5})
	assert_eq(rectangular.width, 3)
	assert_eq(rectangular.height, 5)
	_create_error({"width": 0}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"width": 13}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"width": -1}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"height": 0}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"height": 13}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"height": -2}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"width": "7"}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"height": 4.0}, Sg.ErrorCode.INVALID_DIMENSIONS)
	_create_error({"width": true}, Sg.ErrorCode.INVALID_DIMENSIONS)


func test_create_builds_fixtures_and_initial_tiles() -> void:
	var blocked: Array[Vector2i] = [Vector2i(2, 0), Vector2i(0, 0)]
	var source_sides: Array[int] = [N, E]
	var sources: Array = [
		_source("z_src", Vector2i(1, 1), Sg.CHANNEL_WATER, source_sides),
		_source("a_src", Vector2i(0, 1), Sg.CHANNEL_LIGHT, [E]),
	]
	var flowers: Array = [
		_flower("f_b", Vector2i(3, 1), Sg.CHANNEL_ALL),
		_flower("f_a", Vector2i(3, 2), Sg.CHANNEL_LIGHT),
	]
	var board: Variant = _create_ok(
		{
			"width": 4,
			"height": 3,
			"blocked": blocked,
			"sources": sources,
			"flowers": flowers,
		}
	)
	var expected_blocked: Array[Vector2i] = [Vector2i(0, 0), Vector2i(2, 0)]
	assert_eq(board.get_blocked_cells(), expected_blocked)
	assert_true(board.is_blocked(Vector2i(0, 0)))
	assert_true(board.is_blocked(Vector2i(2, 0)))
	assert_false(board.is_blocked(Vector2i(1, 0)))
	assert_false(board.is_blocked(Vector2i(-1, 0)))
	assert_false(board.is_blocked(Vector2i(4, 0)))
	assert_true(board.is_fixture(Vector2i(1, 1)))
	assert_true(board.is_fixture(Vector2i(3, 2)))
	assert_false(board.is_fixture(Vector2i(1, 0)))
	assert_false(board.is_fixture(Vector2i(-1, 0)))
	var stored_sources: Array = board.get_sources()
	assert_eq(stored_sources.size(), 2)
	assert_eq(stored_sources[0].id, "a_src")
	assert_eq(stored_sources[0].cell, Vector2i(0, 1))
	assert_eq(stored_sources[0].channel, Sg.CHANNEL_LIGHT)
	assert_eq(stored_sources[0].sides, [E] as Array[int])
	assert_eq(stored_sources[1].id, "z_src")
	assert_eq(stored_sources[1].cell, Vector2i(1, 1))
	assert_eq(stored_sources[1].channel, Sg.CHANNEL_WATER)
	assert_eq(stored_sources[1].sides, [N, E] as Array[int])
	var stored_flowers: Array = board.get_flowers()
	assert_eq(stored_flowers.size(), 2)
	assert_eq(stored_flowers[0].id, "f_a")
	assert_eq(stored_flowers[0].cell, Vector2i(3, 2))
	assert_eq(stored_flowers[0].required_channels, Sg.CHANNEL_LIGHT)
	assert_eq(stored_flowers[1].id, "f_b")
	assert_eq(stored_flowers[1].cell, Vector2i(3, 1))
	assert_eq(stored_flowers[1].required_channels, Sg.CHANNEL_ALL)
	var source_at: Variant = _source_at(board, Vector2i(0, 1))
	assert_not_null(source_at)
	assert_eq(source_at.id, "a_src")
	assert_null(_source_at(board, Vector2i(1, 0)))
	var flower_at: Variant = _flower_at(board, Vector2i(3, 1))
	assert_not_null(flower_at)
	assert_eq(flower_at.id, "f_b")
	assert_null(_flower_at(board, Vector2i(0, 1)))
	assert_null(_flower_at(board, Vector2i(3, 0)))
	source_sides.append(S)
	assert_eq(stored_sources[1].sides.size(), 2)
	stored_sources[1].sides.append(S)
	stored_flowers[0].required_channels = Sg.CHANNEL_WATER
	assert_eq(_source_at(board, Vector2i(1, 1)).sides.size(), 2)
	assert_eq(_flower_at(board, Vector2i(3, 2)).required_channels, Sg.CHANNEL_LIGHT)
	var tiles: Array = [
		_setup(Vector2i(2, 1), Sg.TileType.VALVE, 2, true, false, Sg.CHANNEL_WATER),
		_setup(Vector2i(0, 2), Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_LIGHT),
		_setup(Vector2i(1, 0), Sg.TileType.GATE, 3, true, true, Sg.CHANNEL_WATER),
	]
	var tiles_board: Variant = _create_ok({"width": 4, "height": 4, "tiles": tiles})
	var expected_cells: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 1), Vector2i(0, 2)]
	assert_eq(tiles_board.get_tile_cells(), expected_cells)
	assert_true(tiles_board.has_tile(Vector2i(1, 0)))
	assert_true(tiles_board.has_tile(Vector2i(2, 1)))
	assert_true(tiles_board.has_tile(Vector2i(0, 2)))
	var gate: Variant = tiles_board.get_tile(Vector2i(1, 0))
	assert_eq(gate.tile_type, Sg.TileType.GATE)
	assert_eq(gate.rotation, 3)
	assert_eq(gate.locked, true)
	assert_eq(gate.valve_open, true)
	assert_eq(gate.filter_channel, Sg.CHANNEL_WATER)
	var valve: Variant = tiles_board.get_tile(Vector2i(2, 1))
	assert_eq(valve.tile_type, Sg.TileType.VALVE)
	assert_eq(valve.rotation, 2)
	assert_eq(valve.locked, true)
	assert_eq(valve.valve_open, false)
	assert_eq(valve.filter_channel, Sg.CHANNEL_WATER)
	var filter_tile: Variant = tiles_board.get_tile(Vector2i(0, 2))
	assert_eq(filter_tile.tile_type, Sg.TileType.FILTER)
	assert_eq(filter_tile.rotation, 1)
	assert_eq(filter_tile.locked, false)
	assert_eq(filter_tile.valve_open, true)
	assert_eq(filter_tile.filter_channel, Sg.CHANNEL_LIGHT)
	assert_null(tiles_board.get_tile(Vector2i(3, 3)))
	assert_eq(tiles_board.unlocked_tile_count(), 1)
	gate.rotation = 0
	assert_eq(tiles_board.get_tile(Vector2i(1, 0)).rotation, 3)
	tiles[0].state.rotation = 0
	tiles[0].state.valve_open = true
	assert_eq(tiles_board.get_tile(Vector2i(2, 1)).rotation, 2)
	assert_eq(tiles_board.get_tile(Vector2i(2, 1)).valve_open, false)


func test_create_allowed_tile_types_sorted_and_validated() -> void:
	var allowed: Array[int] = [Sg.TileType.SPLITTER, Sg.TileType.ELBOW, Sg.TileType.STRAIGHT]
	var board: Variant = _create_ok({"allowed_tiles": allowed})
	var expected: Array[int] = [Sg.TileType.STRAIGHT, Sg.TileType.ELBOW, Sg.TileType.SPLITTER]
	assert_eq(board.get_allowed_tile_types(), expected)
	assert_true(board.is_tile_type_allowed(Sg.TileType.STRAIGHT))
	assert_true(board.is_tile_type_allowed(Sg.TileType.ELBOW))
	assert_true(board.is_tile_type_allowed(Sg.TileType.SPLITTER))
	assert_false(board.is_tile_type_allowed(Sg.TileType.VALVE))
	assert_false(board.is_tile_type_allowed(Sg.TileType.GATE))
	var returned: Array[int] = board.get_allowed_tile_types()
	returned.append(Sg.TileType.GATE)
	assert_false(board.is_tile_type_allowed(Sg.TileType.GATE))
	var tiles: Array = [_setup(Vector2i(1, 1), Sg.TileType.ELBOW)]
	var with_initial: Variant = _create_ok({"allowed_tiles": allowed, "tiles": tiles})
	assert_eq(with_initial.unlocked_tile_count(), 1)
	_create_error({"allowed_tiles": []}, Sg.ErrorCode.INVALID_ALLOWED_TILES)
	_create_error({"allowed_tiles": "all"}, Sg.ErrorCode.INVALID_ALLOWED_TILES)
	_create_error({"allowed_tiles": [Sg.TileType.STRAIGHT, 8]}, Sg.ErrorCode.INVALID_ALLOWED_TILES)
	_create_error({"allowed_tiles": [-1]}, Sg.ErrorCode.INVALID_ALLOWED_TILES)
	_create_error({"allowed_tiles": ["straight"]}, Sg.ErrorCode.INVALID_ALLOWED_TILES)
	_create_error(
		{"allowed_tiles": [Sg.TileType.ELBOW, Sg.TileType.ELBOW]},
		Sg.ErrorCode.INVALID_ALLOWED_TILES,
	)
	var invalid_allowed: Array[int] = [Sg.TileType.ELBOW]
	var invalid_tiles: Array = [_setup(Vector2i(1, 1), Sg.TileType.STRAIGHT)]
	_create_error(
		{"allowed_tiles": invalid_allowed, "tiles": invalid_tiles},
		Sg.ErrorCode.DISALLOWED_TILE_TYPE,
	)


func test_create_rejects_invalid_blocked_setup() -> void:
	_create_error({"blocked": "blocked"}, Sg.ErrorCode.INVALID_CONFIG)
	_create_error({"blocked": [Vector2i(0, 0), Vector2i(-1, 0)]}, Sg.ErrorCode.OUT_OF_BOUNDS)
	_create_error({"blocked": [Vector2i(7, 0)]}, Sg.ErrorCode.OUT_OF_BOUNDS)
	_create_error({"blocked": ["0,0"]}, Sg.ErrorCode.INVALID_CONFIG)
	_create_error({"blocked": [Vector2i(1, 1), Vector2i(1, 1)]}, Sg.ErrorCode.OVERLAPPING_CELL)


func test_create_rejects_invalid_sources() -> void:
	_create_error({"sources": "sources"}, Sg.ErrorCode.INVALID_CONFIG)
	_create_error({"sources": ["not a source"]}, Sg.ErrorCode.INVALID_FIXTURE)
	_create_error(
		{"sources": [_source("", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])]},
		Sg.ErrorCode.INVALID_FIXTURE
	)
	_create_error(
		{
			"sources":
			[
				_source("dup", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
				_source("dup", Vector2i(1, 0), Sg.CHANNEL_WATER, [E]),
			]
		},
		Sg.ErrorCode.DUPLICATE_ID,
	)
	_create_error(
		{
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
			"flowers": [_flower("src", Vector2i(1, 0))],
		},
		Sg.ErrorCode.DUPLICATE_ID,
	)
	_create_error(
		{"sources": [_source("src", Vector2i(-1, 0), Sg.CHANNEL_WATER, [E])]},
		Sg.ErrorCode.OUT_OF_BOUNDS,
	)
	_create_error(
		{
			"blocked": [Vector2i(0, 0)],
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
		},
		Sg.ErrorCode.OVERLAPPING_CELL,
	)
	_create_error(
		{
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
			"flowers": [_flower("flw", Vector2i(0, 0))],
		},
		Sg.ErrorCode.OVERLAPPING_CELL,
	)
	_create_error(
		{"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_NONE, [E])]},
		Sg.ErrorCode.INVALID_CHANNEL,
	)
	_create_error(
		{"sources": [_source("src", Vector2i(0, 0), 4, [E])]},
		Sg.ErrorCode.INVALID_CHANNEL,
	)
	_create_error(
		{"sources": [Sg.SourceFixture.new("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [])]},
		Sg.ErrorCode.INVALID_SOURCE_SIDES,
	)
	_create_error(
		{"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [4])]},
		Sg.ErrorCode.INVALID_SOURCE_SIDES,
	)
	_create_error(
		{"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E, E])]},
		Sg.ErrorCode.INVALID_SOURCE_SIDES,
	)
	_create_error(
		{"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [W])]},
		Sg.ErrorCode.INVALID_SOURCE_SIDES,
	)
	_create_error(
		{"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [N])]},
		Sg.ErrorCode.INVALID_SOURCE_SIDES,
	)
	_create_error(
		{
			"width": 2,
			"height": 2,
			"sources": [_source("src", Vector2i(1, 0), Sg.CHANNEL_WATER, [E])],
		},
		Sg.ErrorCode.INVALID_SOURCE_SIDES,
	)


func test_create_rejects_invalid_flowers() -> void:
	_create_error({"flowers": "flowers"}, Sg.ErrorCode.INVALID_CONFIG)
	_create_error({"flowers": ["not a flower"]}, Sg.ErrorCode.INVALID_FIXTURE)
	_create_error({"flowers": [_flower("", Vector2i(0, 0))]}, Sg.ErrorCode.INVALID_FIXTURE)
	_create_error(
		{
			"flowers":
			[
				_flower("dup", Vector2i(0, 0)),
				_flower("dup", Vector2i(1, 0)),
			]
		},
		Sg.ErrorCode.DUPLICATE_ID,
	)
	_create_error({"flowers": [_flower("flw", Vector2i(0, -1))]}, Sg.ErrorCode.OUT_OF_BOUNDS)
	_create_error(
		{"blocked": [Vector2i(0, 0)], "flowers": [_flower("flw", Vector2i(0, 0))]},
		Sg.ErrorCode.OVERLAPPING_CELL,
	)
	_create_error(
		{"flowers": [_flower("flw", Vector2i(0, 0), Sg.CHANNEL_NONE)]},
		Sg.ErrorCode.INVALID_CHANNEL,
	)
	_create_error({"flowers": [_flower("flw", Vector2i(0, 0), 8)]}, Sg.ErrorCode.INVALID_CHANNEL)


func test_create_rejects_invalid_initial_tiles() -> void:
	_create_error({"tiles": "tiles"}, Sg.ErrorCode.INVALID_CONFIG)
	_create_error({"tiles": ["not a tile"]}, Sg.ErrorCode.INVALID_CONFIG)
	var null_setup: Variant = Sg.TileSetup.new(Vector2i(0, 0))
	null_setup.state = null
	var null_tiles: Array = [null_setup]
	_create_error({"tiles": null_tiles}, Sg.ErrorCode.INVALID_CONFIG)
	_create_error(
		{"tiles": [_setup(Vector2i(-1, 0), Sg.TileType.STRAIGHT)]},
		Sg.ErrorCode.OUT_OF_BOUNDS,
	)
	_create_error(
		{
			"blocked": [Vector2i(0, 0)],
			"tiles": [_setup(Vector2i(0, 0), Sg.TileType.STRAIGHT)],
		},
		Sg.ErrorCode.BLOCKED_CELL,
	)
	_create_error(
		{
			"flowers": [_flower("flw", Vector2i(0, 0))],
			"tiles": [_setup(Vector2i(0, 0), Sg.TileType.STRAIGHT)],
		},
		Sg.ErrorCode.FIXTURE_CELL,
	)
	_create_error(
		{
			"tiles":
			[
				_setup(Vector2i(0, 0), Sg.TileType.STRAIGHT),
				_setup(Vector2i(0, 0), Sg.TileType.ELBOW),
			]
		},
		Sg.ErrorCode.OCCUPIED_CELL,
	)
	_create_error({"tiles": [_setup(Vector2i(0, 0), 99)]}, Sg.ErrorCode.INVALID_TILE_TYPE)
	_create_error(
		{"tiles": [_setup(Vector2i(0, 0), Sg.TileType.STRAIGHT, 4)]},
		Sg.ErrorCode.INVALID_ROTATION,
	)
	_create_error(
		{"tiles": [_setup(Vector2i(0, 0), Sg.TileType.STRAIGHT, -1)]},
		Sg.ErrorCode.INVALID_ROTATION,
	)
	_create_error(
		{"tiles": [_setup(Vector2i(0, 0), Sg.TileType.FILTER, 0, false, true, Sg.CHANNEL_ALL)]},
		Sg.ErrorCode.INVALID_FILTER_CHANNEL,
	)
	_create_error(
		{"tiles": [_setup(Vector2i(0, 0), Sg.TileType.FILTER, 0, false, true, 0)]},
		Sg.ErrorCode.INVALID_FILTER_CHANNEL,
	)


func test_place_tile_uses_default_state_and_counts_unlocked() -> void:
	var board: Variant = _create_ok()
	var error: Variant = board.place_tile(Vector2i(1, 1), Sg.TileType.STRAIGHT)
	_assert_ok(error)
	assert_true(board.has_tile(Vector2i(1, 1)))
	var tile: Variant = board.get_tile(Vector2i(1, 1))
	assert_eq(tile.tile_type, Sg.TileType.STRAIGHT)
	assert_eq(tile.rotation, 0)
	assert_eq(tile.locked, false)
	assert_eq(tile.valve_open, true)
	assert_eq(tile.filter_channel, Sg.CHANNEL_WATER)
	assert_eq(board.unlocked_tile_count(), 1)
	_assert_ok(board.place_tile(Vector2i(2, 2), Sg.TileType.VALVE, 2, true))
	var locked_tile: Variant = board.get_tile(Vector2i(2, 2))
	assert_eq(locked_tile.tile_type, Sg.TileType.VALVE)
	assert_eq(locked_tile.rotation, 2)
	assert_eq(locked_tile.locked, true)
	assert_eq(locked_tile.valve_open, true)
	assert_eq(locked_tile.filter_channel, Sg.CHANNEL_WATER)
	assert_eq(board.unlocked_tile_count(), 1)


func test_place_tile_rejects_invalid_edits_without_mutation() -> void:
	var board: Variant = _create_ok(_obstacle_config())
	var before: Dictionary = _snapshot(board)
	var cases: Array = [
		[Vector2i(-1, 0), Sg.TileType.STRAIGHT, 0, Sg.ErrorCode.OUT_OF_BOUNDS],
		[Vector2i(3, 0), Sg.TileType.STRAIGHT, 0, Sg.ErrorCode.OUT_OF_BOUNDS],
		[Vector2i(0, 0), Sg.TileType.STRAIGHT, 0, Sg.ErrorCode.BLOCKED_CELL],
		[Vector2i(1, 0), Sg.TileType.STRAIGHT, 0, Sg.ErrorCode.FIXTURE_CELL],
		[Vector2i(2, 0), Sg.TileType.STRAIGHT, 0, Sg.ErrorCode.FIXTURE_CELL],
		[Vector2i(1, 1), 99, 0, Sg.ErrorCode.INVALID_TILE_TYPE],
		[Vector2i(1, 1), -1, 0, Sg.ErrorCode.INVALID_TILE_TYPE],
		[Vector2i(1, 1), Sg.TileType.STRAIGHT, 4, Sg.ErrorCode.INVALID_ROTATION],
		[Vector2i(1, 1), Sg.TileType.STRAIGHT, -1, Sg.ErrorCode.INVALID_ROTATION],
	]
	for entry: Array in cases:
		var error: Variant = board.place_tile(entry[0], entry[1], entry[2])
		_assert_error(error, entry[3])
		assert_eq(_snapshot(board), before)
	_assert_ok(board.place_tile(Vector2i(1, 1), Sg.TileType.STRAIGHT))
	var occupied_before: Dictionary = _snapshot(board)
	var occupied_error: Variant = board.place_tile(Vector2i(1, 1), Sg.TileType.ELBOW)
	_assert_error(occupied_error, Sg.ErrorCode.OCCUPIED_CELL)
	assert_eq(_snapshot(board), occupied_before)

	var allowed: Array[int] = [Sg.TileType.ELBOW]
	var restricted_config: Dictionary = _obstacle_config()
	restricted_config["allowed_tiles"] = allowed
	var restricted: Variant = _create_ok(restricted_config)
	var restricted_before: Dictionary = _snapshot(restricted)
	var disallowed_error: Variant = restricted.place_tile(Vector2i(1, 1), Sg.TileType.STRAIGHT)
	_assert_error(disallowed_error, Sg.ErrorCode.DISALLOWED_TILE_TYPE)
	assert_eq(_snapshot(restricted), restricted_before)


func test_rotate_tile_rotates_clockwise_and_rejects_invalid_edits() -> void:
	var board: Variant = _create_ok(_obstacle_config())
	_assert_ok(board.place_tile(Vector2i(1, 1), Sg.TileType.ELBOW))
	for expected_rotation: int in [1, 2, 3, 0]:
		_assert_ok(board.rotate_tile(Vector2i(1, 1)))
		assert_eq(board.get_tile(Vector2i(1, 1)).rotation, expected_rotation)
	var before: Dictionary = _snapshot(board)
	_assert_error(board.rotate_tile(Vector2i(-1, 0)), Sg.ErrorCode.OUT_OF_BOUNDS)
	_assert_error(board.rotate_tile(Vector2i(0, 0)), Sg.ErrorCode.BLOCKED_CELL)
	_assert_error(board.rotate_tile(Vector2i(1, 0)), Sg.ErrorCode.FIXTURE_CELL)
	_assert_error(board.rotate_tile(Vector2i(2, 0)), Sg.ErrorCode.FIXTURE_CELL)
	_assert_error(board.rotate_tile(Vector2i(2, 2)), Sg.ErrorCode.EMPTY_CELL)
	assert_eq(_snapshot(board), before)

	var locked_board: Variant = _create_ok(_locked_config())
	var locked_before: Dictionary = _snapshot(locked_board)
	_assert_error(locked_board.rotate_tile(Vector2i(1, 1)), Sg.ErrorCode.LOCKED_TILE)
	_assert_error(locked_board.rotate_tile(Vector2i(1, 2)), Sg.ErrorCode.LOCKED_TILE)
	assert_eq(_snapshot(locked_board), locked_before)


func test_remove_tile_rejects_invalid_edits() -> void:
	var board: Variant = _create_ok(_obstacle_config())
	_assert_ok(board.place_tile(Vector2i(1, 1), Sg.TileType.STRAIGHT))
	assert_eq(board.unlocked_tile_count(), 1)
	_assert_ok(board.remove_tile(Vector2i(1, 1)))
	assert_false(board.has_tile(Vector2i(1, 1)))
	assert_eq(board.unlocked_tile_count(), 0)
	var before: Dictionary = _snapshot(board)
	_assert_error(board.remove_tile(Vector2i(-1, 0)), Sg.ErrorCode.OUT_OF_BOUNDS)
	_assert_error(board.remove_tile(Vector2i(0, 0)), Sg.ErrorCode.BLOCKED_CELL)
	_assert_error(board.remove_tile(Vector2i(1, 0)), Sg.ErrorCode.FIXTURE_CELL)
	_assert_error(board.remove_tile(Vector2i(2, 0)), Sg.ErrorCode.FIXTURE_CELL)
	_assert_error(board.remove_tile(Vector2i(1, 1)), Sg.ErrorCode.EMPTY_CELL)
	assert_eq(_snapshot(board), before)

	var locked_board: Variant = _create_ok(_locked_config())
	var locked_before: Dictionary = _snapshot(locked_board)
	_assert_error(locked_board.remove_tile(Vector2i(1, 1)), Sg.ErrorCode.LOCKED_TILE)
	assert_eq(_snapshot(locked_board), locked_before)


func test_toggle_valve_flips_state_and_rejects_invalid_edits() -> void:
	var board: Variant = _create_ok(_obstacle_config())
	_assert_ok(board.place_tile(Vector2i(1, 1), Sg.TileType.VALVE))
	assert_eq(board.get_tile(Vector2i(1, 1)).valve_open, true)
	_assert_ok(board.toggle_valve(Vector2i(1, 1)))
	assert_eq(board.get_tile(Vector2i(1, 1)).valve_open, false)
	_assert_ok(board.toggle_valve(Vector2i(1, 1)))
	assert_eq(board.get_tile(Vector2i(1, 1)).valve_open, true)
	var before: Dictionary = _snapshot(board)
	_assert_error(board.toggle_valve(Vector2i(-1, 0)), Sg.ErrorCode.OUT_OF_BOUNDS)
	_assert_error(board.toggle_valve(Vector2i(0, 0)), Sg.ErrorCode.BLOCKED_CELL)
	_assert_error(board.toggle_valve(Vector2i(1, 0)), Sg.ErrorCode.FIXTURE_CELL)
	_assert_error(board.toggle_valve(Vector2i(2, 0)), Sg.ErrorCode.FIXTURE_CELL)
	_assert_error(board.toggle_valve(Vector2i(2, 2)), Sg.ErrorCode.EMPTY_CELL)
	assert_eq(_snapshot(board), before)

	_assert_ok(board.place_tile(Vector2i(2, 2), Sg.TileType.STRAIGHT))
	var non_valve_before: Dictionary = _snapshot(board)
	_assert_error(board.toggle_valve(Vector2i(2, 2)), Sg.ErrorCode.NOT_A_VALVE)
	assert_eq(_snapshot(board), non_valve_before)

	var locked_board: Variant = _create_ok(_locked_config())
	var locked_before: Dictionary = _snapshot(locked_board)
	_assert_error(locked_board.toggle_valve(Vector2i(1, 1)), Sg.ErrorCode.LOCKED_TILE)
	_assert_error(locked_board.toggle_valve(Vector2i(1, 2)), Sg.ErrorCode.LOCKED_TILE)
	assert_eq(_snapshot(locked_board), locked_before)


func test_set_filter_channel_updates_state_and_rejects_invalid_edits() -> void:
	var board: Variant = _create_ok(_obstacle_config())
	_assert_ok(board.place_tile(Vector2i(1, 1), Sg.TileType.FILTER))
	assert_eq(board.get_tile(Vector2i(1, 1)).filter_channel, Sg.CHANNEL_WATER)
	_assert_ok(board.set_filter_channel(Vector2i(1, 1), Sg.CHANNEL_LIGHT))
	assert_eq(board.get_tile(Vector2i(1, 1)).filter_channel, Sg.CHANNEL_LIGHT)
	_assert_ok(board.set_filter_channel(Vector2i(1, 1), Sg.CHANNEL_WATER))
	assert_eq(board.get_tile(Vector2i(1, 1)).filter_channel, Sg.CHANNEL_WATER)
	var before: Dictionary = _snapshot(board)
	_assert_error(
		board.set_filter_channel(Vector2i(-1, 0), Sg.CHANNEL_LIGHT), Sg.ErrorCode.OUT_OF_BOUNDS
	)
	_assert_error(
		board.set_filter_channel(Vector2i(0, 0), Sg.CHANNEL_LIGHT), Sg.ErrorCode.BLOCKED_CELL
	)
	_assert_error(
		board.set_filter_channel(Vector2i(1, 0), Sg.CHANNEL_LIGHT), Sg.ErrorCode.FIXTURE_CELL
	)
	_assert_error(
		board.set_filter_channel(Vector2i(2, 0), Sg.CHANNEL_LIGHT), Sg.ErrorCode.FIXTURE_CELL
	)
	_assert_error(
		board.set_filter_channel(Vector2i(2, 2), Sg.CHANNEL_LIGHT), Sg.ErrorCode.EMPTY_CELL
	)
	for invalid_channel: int in [Sg.CHANNEL_NONE, Sg.CHANNEL_ALL, 4, -1]:
		_assert_error(
			board.set_filter_channel(Vector2i(1, 1), invalid_channel),
			Sg.ErrorCode.INVALID_FILTER_CHANNEL,
		)
	assert_eq(_snapshot(board), before)

	_assert_ok(board.place_tile(Vector2i(2, 2), Sg.TileType.STRAIGHT))
	var non_filter_before: Dictionary = _snapshot(board)
	_assert_error(
		board.set_filter_channel(Vector2i(2, 2), Sg.CHANNEL_LIGHT), Sg.ErrorCode.NOT_A_FILTER
	)
	assert_eq(_snapshot(board), non_filter_before)

	var locked_board: Variant = _create_ok(_locked_config())
	var locked_before: Dictionary = _snapshot(locked_board)
	_assert_error(
		locked_board.set_filter_channel(Vector2i(1, 2), Sg.CHANNEL_WATER),
		Sg.ErrorCode.LOCKED_TILE,
	)
	assert_eq(_snapshot(locked_board), locked_before)


func test_reset_restores_initial_tiles_and_state() -> void:
	var board: Variant = _create_ok(_reset_config())
	var initial_snapshot: Dictionary = _snapshot(board)
	assert_eq(board.unlocked_tile_count(), 2)
	assert_eq(board.get_tile(Vector2i(2, 1)).locked, true)
	_assert_ok(board.rotate_tile(Vector2i(1, 1)))
	_assert_ok(board.toggle_valve(Vector2i(1, 1)))
	_assert_ok(board.remove_tile(Vector2i(2, 2)))
	_assert_ok(board.place_tile(Vector2i(1, 2), Sg.TileType.STRAIGHT))
	_assert_ok(board.place_tile(Vector2i(3, 1), Sg.TileType.ELBOW, 2))
	_assert_ok(board.rotate_tile(Vector2i(1, 2)))
	assert_ne(_snapshot(board), initial_snapshot)
	assert_eq(board.unlocked_tile_count(), 3)
	board.reset()
	assert_eq(_snapshot(board), initial_snapshot)
	assert_false(board.has_tile(Vector2i(1, 2)))
	assert_false(board.has_tile(Vector2i(3, 1)))
	assert_true(board.has_tile(Vector2i(2, 2)))
	assert_eq(board.get_tile(Vector2i(1, 1)).rotation, 1)
	assert_eq(board.get_tile(Vector2i(1, 1)).valve_open, true)
	assert_eq(board.get_tile(Vector2i(2, 2)).tile_type, Sg.TileType.GATE)
	assert_eq(board.get_tile(Vector2i(2, 1)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(board.get_blocked_cells(), initial_snapshot["blocked"])
	assert_eq(board.get_sources().size(), 1)
	assert_eq(board.get_flowers().size(), 1)
	board.reset()
	assert_eq(_snapshot(board), initial_snapshot)
	var fresh_board: Variant = _create_ok()
	var before: Dictionary = _snapshot(fresh_board)
	fresh_board.reset()
	assert_eq(_snapshot(fresh_board), before)
	_assert_ok(fresh_board.place_tile(Vector2i(0, 0), Sg.TileType.ELBOW, 1))
	fresh_board.reset()
	assert_eq(fresh_board.get_tile_cells(), [] as Array[Vector2i])
	assert_eq(fresh_board.unlocked_tile_count(), 0)


func test_copy_creates_independent_deep_copy() -> void:
	var original: Variant = _create_ok(_reset_config())
	var original_snapshot: Dictionary = _snapshot(original)
	var duplicate: Variant = original.copy()
	assert_ne(duplicate, original)
	assert_eq(_snapshot(duplicate), original_snapshot)
	assert_eq(duplicate.width, original.width)
	assert_eq(duplicate.height, original.height)
	assert_eq(duplicate.get_sources().size(), 1)
	assert_eq(duplicate.get_flowers().size(), 1)
	_assert_ok(duplicate.rotate_tile(Vector2i(1, 1)))
	_assert_ok(duplicate.toggle_valve(Vector2i(1, 1)))
	_assert_ok(duplicate.place_tile(Vector2i(1, 2), Sg.TileType.STRAIGHT))
	_assert_ok(duplicate.remove_tile(Vector2i(2, 2)))
	assert_eq(_snapshot(original), original_snapshot)
	var duplicate_tile: Variant = duplicate.get_tile(Vector2i(1, 1))
	duplicate_tile.rotation = 0
	duplicate_tile.valve_open = true
	assert_eq(original.get_tile(Vector2i(1, 1)).rotation, 1)
	assert_eq(original.get_tile(Vector2i(1, 1)).valve_open, true)
	var duplicate_before_reset: Dictionary = _snapshot(duplicate)
	duplicate.reset()
	assert_eq(_snapshot(duplicate), original_snapshot)
	assert_eq(_snapshot(original), original_snapshot)
	assert_ne(_snapshot(duplicate), duplicate_before_reset)
	_assert_ok(original.place_tile(Vector2i(3, 2), Sg.TileType.VALVE))
	assert_false(duplicate.has_tile(Vector2i(3, 2)))
	var copied_fixtures: Array = duplicate.get_sources()
	copied_fixtures[0].sides.append(S)
	assert_eq(duplicate.get_sources()[0].sides.size(), 1)


func test_unlocked_tile_count_excludes_locked_tiles_through_edits() -> void:
	var tiles: Array = [
		_setup(Vector2i(1, 1), Sg.TileType.VALVE, 0, true),
		_setup(Vector2i(2, 1), Sg.TileType.ELBOW, 1, false),
	]
	var board: Variant = _create_ok({"width": 4, "height": 4, "tiles": tiles})
	assert_eq(board.unlocked_tile_count(), 1)
	_assert_ok(board.place_tile(Vector2i(1, 2), Sg.TileType.STRAIGHT))
	assert_eq(board.unlocked_tile_count(), 2)
	_assert_ok(board.place_tile(Vector2i(2, 2), Sg.TileType.STRAIGHT, 0, true))
	assert_eq(board.unlocked_tile_count(), 2)
	_assert_ok(board.remove_tile(Vector2i(1, 2)))
	assert_eq(board.unlocked_tile_count(), 1)
	_assert_ok(board.remove_tile(Vector2i(2, 1)))
	assert_eq(board.unlocked_tile_count(), 0)
	_assert_error(board.remove_tile(Vector2i(1, 1)), Sg.ErrorCode.LOCKED_TILE)
	board.reset()
	assert_eq(board.unlocked_tile_count(), 1)


func test_board_results_do_not_depend_on_input_order() -> void:
	var blocked_one: Array[Vector2i] = [Vector2i(0, 0), Vector2i(3, 0)]
	var blocked_two: Array[Vector2i] = [Vector2i(3, 0), Vector2i(0, 0)]
	var source_a: Variant = _source("a", Vector2i(1, 0), Sg.CHANNEL_WATER, [E])
	var source_b: Variant = _source("b", Vector2i(2, 0), Sg.CHANNEL_LIGHT, [S])
	var flower_f1: Variant = _flower("f1", Vector2i(1, 3), Sg.CHANNEL_WATER)
	var flower_f2: Variant = _flower("f2", Vector2i(2, 3), Sg.CHANNEL_ALL)
	var tile_elbow: Variant = _setup(Vector2i(1, 1), Sg.TileType.ELBOW, 1)
	var tile_valve: Variant = _setup(Vector2i(2, 2), Sg.TileType.VALVE, 2, false, false)
	var source_one: Array = [source_a, source_b]
	var source_two: Array = [source_b, source_a]
	var flower_one: Array = [flower_f1, flower_f2]
	var flower_two: Array = [flower_f2, flower_f1]
	var tile_one: Array = [tile_elbow, tile_valve]
	var tile_two: Array = [tile_valve, tile_elbow]
	var allowed: Array[int] = [Sg.TileType.STRAIGHT, Sg.TileType.ELBOW, Sg.TileType.VALVE]
	var config_one: Dictionary = {
		"width": 4,
		"height": 4,
		"blocked": blocked_one,
		"sources": source_one,
		"flowers": flower_one,
		"tiles": tile_one,
		"allowed_tiles": allowed,
	}
	var config_two: Dictionary = {
		"height": 4,
		"allowed_tiles": allowed,
		"tiles": tile_two,
		"flowers": flower_two,
		"sources": source_two,
		"blocked": blocked_two,
		"width": 4,
	}
	var board_one: Variant = _create_ok(config_one)
	var board_two: Variant = _create_ok(config_two)
	assert_eq(board_one.get_blocked_cells(), board_two.get_blocked_cells())
	assert_eq(board_one.get_tile_cells(), board_two.get_tile_cells())
	assert_eq(board_one.get_allowed_tile_types(), board_two.get_allowed_tile_types())
	assert_eq(_snapshot(board_one), _snapshot(board_two))
	assert_eq(board_one.get_sources()[0].id, board_two.get_sources()[0].id)
	assert_eq(board_one.get_flowers()[0].id, board_two.get_flowers()[0].id)
	_assert_ok(board_one.place_tile(Vector2i(0, 2), Sg.TileType.STRAIGHT))
	_assert_ok(board_two.place_tile(Vector2i(0, 2), Sg.TileType.STRAIGHT))
	_assert_ok(board_one.rotate_tile(Vector2i(1, 1)))
	_assert_ok(board_two.rotate_tile(Vector2i(1, 1)))
	_assert_ok(board_one.toggle_valve(Vector2i(2, 2)))
	_assert_ok(board_two.toggle_valve(Vector2i(2, 2)))
	assert_eq(_snapshot(board_one), _snapshot(board_two))


func test_board_error_is_typed_and_structured() -> void:
	var ok_error: Variant = BoardCore.BoardError.new()
	assert_true(ok_error.is_ok())
	assert_eq(ok_error.code, Sg.ErrorCode.NONE)
	assert_eq(ok_error.message, "")
	var error: Variant = BoardCore.BoardError.new(Sg.ErrorCode.LOCKED_TILE, "tile is locked")
	assert_false(error.is_ok())
	assert_eq(error.code, Sg.ErrorCode.LOCKED_TILE)
	assert_eq(error.message, "tile is locked")
	var board: Variant = _create_ok()
	var edit_error: Variant = board.rotate_tile(Vector2i(0, 0))
	assert_false(edit_error.is_ok())
	assert_eq(edit_error.code, Sg.ErrorCode.EMPTY_CELL)
	assert_false(edit_error.message.is_empty())


func test_core_scripts_have_no_scene_tree_or_persistence_dependency() -> void:
	var rules: Variant = RulesCore.new()
	var types: Variant = Sg.new()
	var board: Variant = _create_ok()
	assert_eq(types.get_class(), "RefCounted")
	assert_eq(rules.get_class(), "RefCounted")
	assert_eq(board.get_class(), "RefCounted")
	assert_false(board is Node)
	for path: String in CORE_PATHS:
		var source_text: String = FileAccess.get_file_as_string(path)
		assert_false(source_text.is_empty(), "core script should be readable: %s" % path)
		for token: String in FORBIDDEN_CORE_TOKENS:
			assert_false(
				source_text.contains(token), "core script %s must not reference %s" % [path, token]
			)


func _source_at(board: Variant, cell: Vector2i) -> Variant:
	for source: Variant in board.get_sources():
		if source.cell == cell:
			return source
	return null


func _flower_at(board: Variant, cell: Vector2i) -> Variant:
	for flower: Variant in board.get_flowers():
		if flower.cell == cell:
			return flower
	return null


func _source(id: String, cell: Vector2i, channel: int, sides: Array) -> Variant:
	var typed_sides: Array[int] = []
	for side: int in sides:
		typed_sides.append(side)
	return Sg.SourceFixture.new(id, cell, channel, typed_sides)


func _flower(id: String, cell: Vector2i, required_channels: int = Sg.CHANNEL_WATER) -> Variant:
	return Sg.FlowerFixture.new(id, cell, required_channels)


func _setup(
	cell: Vector2i,
	tile_type: int,
	rotation: int = 0,
	locked: bool = false,
	valve_open: bool = true,
	filter_channel: int = Sg.CHANNEL_WATER
) -> Variant:
	var state := Sg.TileState.new(tile_type, rotation, locked, valve_open, filter_channel)
	return Sg.TileSetup.new(cell, state)


func _obstacle_config() -> Dictionary:
	var blocked: Array[Vector2i] = [Vector2i(0, 0)]
	var sources: Array = [_source("src", Vector2i(1, 0), Sg.CHANNEL_WATER, [S])]
	var flowers: Array = [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_WATER)]
	return {"width": 3, "height": 3, "blocked": blocked, "sources": sources, "flowers": flowers}


func _locked_config() -> Dictionary:
	var tiles: Array = [
		_setup(Vector2i(1, 1), Sg.TileType.VALVE, 0, true, false, Sg.CHANNEL_WATER),
		_setup(Vector2i(1, 2), Sg.TileType.FILTER, 0, true, true, Sg.CHANNEL_LIGHT),
	]
	return {"width": 3, "height": 3, "tiles": tiles}


func _reset_config() -> Dictionary:
	var blocked: Array[Vector2i] = [Vector2i(0, 3)]
	var sources: Array = [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])]
	var flowers: Array = [_flower("flw", Vector2i(3, 3), Sg.CHANNEL_ALL)]
	var tiles: Array = [
		_setup(Vector2i(1, 1), Sg.TileType.VALVE, 1, false, true),
		_setup(Vector2i(2, 1), Sg.TileType.FILTER, 0, true, true, Sg.CHANNEL_LIGHT),
		_setup(Vector2i(2, 2), Sg.TileType.GATE, 3, false),
	]
	var allowed: Array[int] = [
		Sg.TileType.STRAIGHT,
		Sg.TileType.ELBOW,
		Sg.TileType.VALVE,
		Sg.TileType.FILTER,
		Sg.TileType.GATE,
	]
	return {
		"width": 4,
		"height": 4,
		"blocked": blocked,
		"sources": sources,
		"flowers": flowers,
		"tiles": tiles,
		"allowed_tiles": allowed,
	}


func _create_ok(config: Dictionary = {}) -> Variant:
	var result: Variant = BoardCore.create(config)
	assert_not_null(result.error)
	assert_true(result.error.is_ok(), "unexpected setup error: %s" % result.error.message)
	assert_not_null(result.board)
	return result.board


func _create_error(config: Dictionary, expected_code: int) -> void:
	var result: Variant = BoardCore.create(config)
	assert_null(result.board)
	assert_not_null(result.error)
	_assert_error(result.error, expected_code)


func _assert_ok(error: Variant) -> void:
	assert_not_null(error)
	assert_true(error.is_ok(), "unexpected edit error: %s" % error.message)
	assert_eq(error.code, Sg.ErrorCode.NONE)


func _assert_error(error: Variant, expected_code: int) -> void:
	assert_not_null(error)
	assert_false(error.is_ok())
	assert_eq(error.code, expected_code)
	assert_false(error.message.is_empty())


func _snapshot(board: Variant) -> Dictionary:
	var tiles: Array = []
	for cell: Vector2i in board.get_tile_cells():
		var tile: Variant = board.get_tile(cell)
		(
			tiles
			. append(
				[
					cell,
					tile.tile_type,
					tile.rotation,
					tile.locked,
					tile.valve_open,
					tile.filter_channel,
				]
			)
		)
	var source_ids: Array = []
	for source: Variant in board.get_sources():
		source_ids.append([source.id, source.cell, source.channel, source.sides])
	var flower_ids: Array = []
	for flower: Variant in board.get_flowers():
		flower_ids.append([flower.id, flower.cell, flower.required_channels])
	return {
		"width": board.width,
		"height": board.height,
		"tiles": tiles,
		"blocked": board.get_blocked_cells(),
		"sources": source_ids,
		"flowers": flower_ids,
		"allowed": board.get_allowed_tile_types(),
		"unlocked": board.unlocked_tile_count(),
	}
