extends GdToolsTest

## Unit tests for Signal Garden core types and rotation-aware tile geometry (FR-1, AC-1).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Rules := preload("res://games/signal_garden/core/tile_rules.gd")

const N: int = Sg.Direction.NORTH
const E: int = Sg.Direction.EAST
const S: int = Sg.Direction.SOUTH
const W: int = Sg.Direction.WEST


func test_channel_masks_are_typed_bits() -> void:
	assert_eq(Sg.CHANNEL_NONE, 0)
	assert_eq(Sg.CHANNEL_WATER, 1)
	assert_eq(Sg.CHANNEL_LIGHT, 2)
	assert_eq(Sg.CHANNEL_ALL, 3)
	assert_eq(Sg.CHANNEL_WATER | Sg.CHANNEL_LIGHT, Sg.CHANNEL_ALL)


func test_channel_mask_validation_and_membership() -> void:
	assert_false(Sg.is_valid_channel_mask(Sg.CHANNEL_NONE))
	assert_true(Sg.is_valid_channel_mask(Sg.CHANNEL_WATER))
	assert_true(Sg.is_valid_channel_mask(Sg.CHANNEL_LIGHT))
	assert_true(Sg.is_valid_channel_mask(Sg.CHANNEL_ALL))
	assert_false(Sg.is_valid_channel_mask(4))
	assert_false(Sg.is_valid_channel_mask(-1))
	assert_true(Sg.has_channel(Sg.CHANNEL_WATER, Sg.CHANNEL_WATER))
	assert_false(Sg.has_channel(Sg.CHANNEL_WATER, Sg.CHANNEL_LIGHT))
	assert_true(Sg.has_channel(Sg.CHANNEL_ALL, Sg.CHANNEL_WATER))
	assert_true(Sg.has_channel(Sg.CHANNEL_ALL, Sg.CHANNEL_LIGHT))
	assert_true(Sg.has_channel(Sg.CHANNEL_LIGHT, Sg.CHANNEL_LIGHT))
	assert_false(Sg.has_channel(Sg.CHANNEL_NONE, Sg.CHANNEL_WATER))


func test_directions_are_ordered_clockwise_and_have_opposites() -> void:
	assert_eq(Sg.Direction.NORTH, 0)
	assert_eq(Sg.Direction.EAST, 1)
	assert_eq(Sg.Direction.SOUTH, 2)
	assert_eq(Sg.Direction.WEST, 3)
	assert_true(Sg.is_valid_direction(N))
	assert_true(Sg.is_valid_direction(E))
	assert_true(Sg.is_valid_direction(S))
	assert_true(Sg.is_valid_direction(W))
	assert_false(Sg.is_valid_direction(-1))
	assert_false(Sg.is_valid_direction(4))
	assert_eq(Sg.opposite(N), S)
	assert_eq(Sg.opposite(E), W)
	assert_eq(Sg.opposite(S), N)
	assert_eq(Sg.opposite(W), E)
	assert_eq(Sg.opposite(-1), Sg.NO_DIRECTION)
	assert_eq(Sg.opposite(4), Sg.NO_DIRECTION)


func test_clockwise_direction_rotation_helper() -> void:
	assert_eq(Sg.rotate_clockwise(N), E)
	assert_eq(Sg.rotate_clockwise(E), S)
	assert_eq(Sg.rotate_clockwise(S), W)
	assert_eq(Sg.rotate_clockwise(W), N)
	assert_eq(Sg.rotate_clockwise(N, 2), S)
	assert_eq(Sg.rotate_clockwise(N, 3), W)
	assert_eq(Sg.rotate_clockwise(N, 4), N)
	assert_eq(Sg.rotate_clockwise(N, -1), W)
	assert_eq(Sg.rotate_clockwise(E, 5), S)
	assert_eq(Sg.rotate_clockwise(-1), Sg.NO_DIRECTION)
	assert_eq(Sg.rotate_clockwise(4), Sg.NO_DIRECTION)


func test_tile_rotation_helper_wraps_and_validates() -> void:
	assert_eq(Sg.ROTATION_COUNT, 4)
	assert_eq(Sg.DEFAULT_ROTATION, 0)
	assert_true(Sg.is_valid_rotation(0))
	assert_true(Sg.is_valid_rotation(1))
	assert_true(Sg.is_valid_rotation(2))
	assert_true(Sg.is_valid_rotation(3))
	assert_false(Sg.is_valid_rotation(-1))
	assert_false(Sg.is_valid_rotation(4))
	assert_eq(Sg.rotate_rotation(0), 1)
	assert_eq(Sg.rotate_rotation(1), 2)
	assert_eq(Sg.rotate_rotation(2), 3)
	assert_eq(Sg.rotate_rotation(3), 0)
	assert_eq(Sg.rotate_rotation(0, -1), 3)
	assert_eq(Sg.rotate_rotation(1, 2), 3)
	assert_eq(Sg.rotate_rotation(2, 4), 2)


func test_direction_offsets_point_to_grid_neighbours() -> void:
	assert_eq(Sg.direction_offset(N), Vector2i(0, -1))
	assert_eq(Sg.direction_offset(E), Vector2i(1, 0))
	assert_eq(Sg.direction_offset(S), Vector2i(0, 1))
	assert_eq(Sg.direction_offset(W), Vector2i(-1, 0))
	assert_eq(Sg.direction_offset(Sg.NO_DIRECTION), Vector2i.ZERO)
	assert_eq(Sg.direction_offset(4), Vector2i.ZERO)


func test_tile_type_enum_and_helpers() -> void:
	assert_eq(Sg.TileType.STRAIGHT, 0)
	assert_eq(Sg.TileType.ELBOW, 1)
	assert_eq(Sg.TileType.SPLITTER, 2)
	assert_eq(Sg.TileType.BRIDGE, 3)
	assert_eq(Sg.TileType.VALVE, 4)
	assert_eq(Sg.TileType.DELAY, 5)
	assert_eq(Sg.TileType.FILTER, 6)
	assert_eq(Sg.TileType.GATE, 7)
	assert_eq(Sg.NO_TILE_TYPE, -1)
	var all_types: Array[int] = Sg.all_tile_types()
	assert_eq(all_types, [0, 1, 2, 3, 4, 5, 6, 7] as Array[int])
	for tile_type: int in all_types:
		assert_true(Sg.is_valid_tile_type(tile_type))
	assert_false(Sg.is_valid_tile_type(-1))
	assert_false(Sg.is_valid_tile_type(8))


func test_default_tile_state_matches_documented_defaults() -> void:
	assert_eq(Sg.DEFAULT_VALVE_OPEN, true)
	assert_eq(Sg.DEFAULT_FILTER_CHANNEL, Sg.CHANNEL_WATER)
	var state := Sg.TileState.new()
	assert_eq(state.tile_type, Sg.TileType.STRAIGHT)
	assert_eq(state.rotation, Sg.DEFAULT_ROTATION)
	assert_eq(state.locked, false)
	assert_eq(state.valve_open, true)
	assert_eq(state.filter_channel, Sg.CHANNEL_WATER)
	var valve_state := Sg.default_tile_state(Sg.TileType.VALVE)
	assert_eq(valve_state.tile_type, Sg.TileType.VALVE)
	assert_eq(valve_state.rotation, 0)
	assert_eq(valve_state.valve_open, true)
	assert_eq(valve_state.filter_channel, Sg.CHANNEL_WATER)


func test_tile_state_copy_and_equality_are_field_based() -> void:
	var state := Sg.TileState.new(Sg.TileType.ELBOW, 2, true, false, Sg.CHANNEL_LIGHT)
	assert_eq(state.tile_type, Sg.TileType.ELBOW)
	assert_eq(state.rotation, 2)
	assert_eq(state.locked, true)
	assert_eq(state.valve_open, false)
	assert_eq(state.filter_channel, Sg.CHANNEL_LIGHT)
	var copy := state.copy()
	assert_ne(copy, state)
	assert_true(copy.equals(state))
	assert_false(state.equals(null))
	var changed_type := state.copy()
	changed_type.tile_type = Sg.TileType.GATE
	assert_false(state.equals(changed_type))
	var changed_rotation := state.copy()
	changed_rotation.rotation = 3
	assert_false(state.equals(changed_rotation))
	var changed_locked := state.copy()
	changed_locked.locked = false
	assert_false(state.equals(changed_locked))
	var changed_valve := state.copy()
	changed_valve.valve_open = true
	assert_false(state.equals(changed_valve))
	var changed_filter := state.copy()
	changed_filter.filter_channel = Sg.CHANNEL_WATER
	assert_false(state.equals(changed_filter))
	copy.rotation = 0
	copy.filter_channel = Sg.CHANNEL_WATER
	assert_eq(state.rotation, 2)
	assert_eq(state.filter_channel, Sg.CHANNEL_LIGHT)


func test_fixture_and_tile_setup_copies_are_deep() -> void:
	var sides: Array[int] = [N, E]
	var source := Sg.SourceFixture.new("source_a", Vector2i(1, 2), Sg.CHANNEL_LIGHT, sides)
	assert_eq(source.id, "source_a")
	assert_eq(source.cell, Vector2i(1, 2))
	assert_eq(source.channel, Sg.CHANNEL_LIGHT)
	assert_eq(source.sides, sides)
	sides.clear()
	assert_eq(source.sides, [N, E] as Array[int])
	var source_copy := source.copy()
	assert_ne(source_copy, source)
	assert_eq(source_copy.id, "source_a")
	assert_eq(source_copy.cell, Vector2i(1, 2))
	assert_eq(source_copy.channel, Sg.CHANNEL_LIGHT)
	assert_eq(source_copy.sides, [N, E] as Array[int])
	source_copy.sides.append(S)
	assert_eq(source.sides.size(), 2)

	var flower := Sg.FlowerFixture.new("flower_a", Vector2i(2, 2), Sg.CHANNEL_ALL)
	assert_eq(flower.id, "flower_a")
	assert_eq(flower.cell, Vector2i(2, 2))
	assert_eq(flower.required_channels, Sg.CHANNEL_ALL)
	var flower_copy := flower.copy()
	assert_ne(flower_copy, flower)
	assert_eq(flower_copy.id, "flower_a")
	assert_eq(flower_copy.cell, Vector2i(2, 2))
	assert_eq(flower_copy.required_channels, Sg.CHANNEL_ALL)
	flower_copy.required_channels = Sg.CHANNEL_WATER
	assert_eq(flower.required_channels, Sg.CHANNEL_ALL)

	var default_setup := Sg.TileSetup.new()
	assert_eq(default_setup.cell, Vector2i.ZERO)
	assert_eq(default_setup.state.tile_type, Sg.TileType.STRAIGHT)
	assert_eq(default_setup.state.rotation, 0)
	var custom_state := Sg.TileState.new(Sg.TileType.GATE, 3, true, false, Sg.CHANNEL_LIGHT)
	var setup := Sg.TileSetup.new(Vector2i(3, 1), custom_state)
	custom_state.rotation = 0
	assert_eq(setup.cell, Vector2i(3, 1))
	assert_eq(setup.state.rotation, 3)
	assert_eq(setup.state.locked, true)
	var setup_copy := setup.copy()
	assert_ne(setup_copy, setup)
	assert_eq(setup_copy.cell, Vector2i(3, 1))
	assert_eq(setup_copy.state.rotation, 3)
	setup_copy.state.rotation = 1
	assert_eq(setup.state.rotation, 3)


func test_rotation_zero_ports_for_all_tile_types() -> void:
	_assert_ports(Rules.signal_ports(Sg.TileType.STRAIGHT, 0), [N, S])
	_assert_ports(Rules.signal_ports(Sg.TileType.ELBOW, 0), [N, E])
	_assert_ports(Rules.signal_ports(Sg.TileType.SPLITTER, 0), [N, E, W])
	_assert_ports(Rules.signal_ports(Sg.TileType.BRIDGE, 0), [N, E, S, W])
	_assert_ports(Rules.signal_ports(Sg.TileType.VALVE, 0), [N, S])
	_assert_ports(Rules.signal_ports(Sg.TileType.DELAY, 0), [N, S])
	_assert_ports(Rules.signal_ports(Sg.TileType.FILTER, 0), [N, S])
	_assert_ports(Rules.signal_ports(Sg.TileType.GATE, 0), [N, S])


func test_base_signal_ports_match_rotation_zero() -> void:
	_assert_ports(Rules.base_signal_ports(Sg.TileType.STRAIGHT), [N, S])
	_assert_ports(Rules.base_signal_ports(Sg.TileType.ELBOW), [N, E])
	_assert_ports(Rules.base_signal_ports(Sg.TileType.SPLITTER), [N, E, W])
	_assert_ports(Rules.base_signal_ports(Sg.TileType.BRIDGE), [N, E, S, W])
	_assert_ports(Rules.base_signal_ports(Sg.TileType.VALVE), [N, S])
	_assert_ports(Rules.base_signal_ports(Sg.TileType.DELAY), [N, S])
	_assert_ports(Rules.base_signal_ports(Sg.TileType.FILTER), [N, S])
	_assert_ports(Rules.base_signal_ports(Sg.TileType.GATE), [N, S])
	_assert_ports(Rules.base_signal_ports(Sg.NO_TILE_TYPE), [])
	_assert_ports(Rules.base_signal_ports(8), [])


func test_signal_ports_rotate_clockwise_for_all_tiles_and_rotations() -> void:
	var expected_rotations: Array = [
		[[N, S], [E, W], [N, S], [E, W]],
		[[N, E], [E, S], [S, W], [N, W]],
		[[N, E, W], [N, E, S], [E, S, W], [N, S, W]],
		[[N, E, S, W], [N, E, S, W], [N, E, S, W], [N, E, S, W]],
		[[N, S], [E, W], [N, S], [E, W]],
		[[N, S], [E, W], [N, S], [E, W]],
		[[N, S], [E, W], [N, S], [E, W]],
		[[N, S], [E, W], [N, S], [E, W]],
	]
	for tile_type: int in range(expected_rotations.size()):
		for rotation: int in range(4):
			_assert_ports(
				Rules.signal_ports(tile_type, rotation), expected_rotations[tile_type][rotation]
			)


func test_gate_control_port_rotates_with_the_tile() -> void:
	assert_eq(Rules.base_control_port(Sg.TileType.GATE), E)
	for tile_type: int in range(0, Sg.TileType.GATE):
		assert_eq(Rules.base_control_port(tile_type), Sg.NO_DIRECTION)
	assert_eq(Rules.control_port(Sg.TileType.GATE, 0), E)
	assert_eq(Rules.control_port(Sg.TileType.GATE, 1), S)
	assert_eq(Rules.control_port(Sg.TileType.GATE, 2), W)
	assert_eq(Rules.control_port(Sg.TileType.GATE, 3), N)
	assert_eq(Rules.control_port(Sg.TileType.GATE), E)
	for tile_type: int in range(0, Sg.TileType.GATE):
		for rotation: int in range(4):
			assert_eq(Rules.control_port(tile_type, rotation), Sg.NO_DIRECTION)


func test_is_signal_port_respects_rotation_and_excludes_gate_control() -> void:
	assert_true(Rules.is_signal_port(Sg.TileType.ELBOW, 0, N))
	assert_true(Rules.is_signal_port(Sg.TileType.ELBOW, 0, E))
	assert_false(Rules.is_signal_port(Sg.TileType.ELBOW, 0, S))
	assert_false(Rules.is_signal_port(Sg.TileType.ELBOW, 0, W))
	assert_true(Rules.is_signal_port(Sg.TileType.ELBOW, 2, S))
	assert_true(Rules.is_signal_port(Sg.TileType.ELBOW, 2, W))
	assert_true(Rules.is_signal_port(Sg.TileType.GATE, 0, N))
	assert_true(Rules.is_signal_port(Sg.TileType.GATE, 0, S))
	assert_false(Rules.is_signal_port(Sg.TileType.GATE, 0, E))
	assert_true(Rules.is_signal_port(Sg.TileType.SPLITTER, 1, E))
	assert_true(Rules.is_signal_port(Sg.TileType.SPLITTER, 1, S))
	assert_true(Rules.is_signal_port(Sg.TileType.SPLITTER, 1, N))
	assert_false(Rules.is_signal_port(Sg.TileType.SPLITTER, 1, W))


func test_invalid_geometry_queries_return_empty_or_no_direction() -> void:
	_assert_ports(Rules.signal_ports(Sg.NO_TILE_TYPE, 0), [])
	_assert_ports(Rules.signal_ports(8, 0), [])
	_assert_ports(Rules.signal_ports(Sg.TileType.ELBOW, -1), [])
	_assert_ports(Rules.signal_ports(Sg.TileType.ELBOW, 4), [])
	assert_eq(Rules.control_port(Sg.NO_TILE_TYPE, 0), Sg.NO_DIRECTION)
	assert_eq(Rules.control_port(8, 0), Sg.NO_DIRECTION)
	assert_eq(Rules.control_port(Sg.TileType.GATE, -1), Sg.NO_DIRECTION)
	assert_eq(Rules.control_port(Sg.TileType.GATE, 4), Sg.NO_DIRECTION)
	assert_false(Rules.is_signal_port(Sg.NO_TILE_TYPE, 0, N))
	assert_false(Rules.is_signal_port(Sg.TileType.STRAIGHT, 4, N))


func _assert_ports(actual: Array[int], expected: Array) -> void:
	assert_eq(actual.size(), expected.size(), "unexpected port count: %s" % str(actual))
	for index: int in range(expected.size()):
		assert_eq(
			actual[index], expected[index], "unexpected port at %d: %s" % [index, str(actual)]
		)
