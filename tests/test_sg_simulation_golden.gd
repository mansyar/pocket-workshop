extends GdToolsTest

## Golden-trace and determinism tests across tile rules (FR-4, NFR-1, AC-3, AC-4).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")

const N: int = Sg.Direction.NORTH
const E: int = Sg.Direction.EAST
const S: int = Sg.Direction.SOUTH
const W: int = Sg.Direction.WEST


func test_golden_all_eight_tiles_blooms_and_is_deterministic() -> void:
	var config: Dictionary = {
		"width": 7,
		"height": 7,
		"sources":
		[
			_source("s_ctrl", Vector2i(5, 6), Sg.CHANNEL_LIGHT, [N]),
			_source("s_mix", Vector2i(0, 2), Sg.CHANNEL_LIGHT, [E]),
			_source("s_water", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
		],
		"flowers":
		[
			_flower("f_gate", Vector2i(6, 0), Sg.CHANNEL_WATER),
			_flower("f_split_a", Vector2i(3, 3), Sg.CHANNEL_LIGHT),
			_flower("f_split_b", Vector2i(1, 3), Sg.CHANNEL_WATER),
		],
		"tiles":
		[
			_setup(Vector2i(1, 0), Sg.TileType.STRAIGHT, 1),
			_setup(Vector2i(2, 0), Sg.TileType.BRIDGE, 0),
			_setup(Vector2i(3, 0), Sg.TileType.DELAY, 1),
			_setup(Vector2i(4, 0), Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER),
			_setup(Vector2i(5, 0), Sg.TileType.GATE, 1),
			_setup(Vector2i(5, 1), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(5, 2), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(5, 3), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(5, 4), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(5, 5), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(1, 2), Sg.TileType.VALVE, 1),
			_setup(Vector2i(2, 2), Sg.TileType.ELBOW, 2),
			_setup(Vector2i(2, 3), Sg.TileType.SPLITTER, 0),
		],
	}
	var board: Variant = _create_ok(config)
	var snapshot: Dictionary = _snapshot(board)
	var first: Variant = Sim.run(board)
	var second: Variant = Sim.run(board)
	var reordered_board: Variant = _create_ok(_reordered_config(config))
	var reordered: Variant = Sim.run(reordered_board)
	assert_eq(_snapshot(board), snapshot)
	assert_eq(_snapshot(reordered_board), snapshot)
	assert_eq(_canonical(first), _canonical(second))
	assert_eq(_canonical(first), _canonical(reordered))
	assert_eq(first.ticks_run, 8)
	assert_eq(first.stop_reason, Sim.STOP_QUIESCENT)
	var expected_counts: Array[int] = [3, 3, 3, 3, 5, 2, 1, 2]
	for tick_index: int in range(expected_counts.size()):
		assert_eq(first.ticks[tick_index].events.size(), expected_counts[tick_index])
	assert_eq(_events_of_type(first.all_events(), Sim.EVENT_BLOCK).size(), 0)
	var tick_four: Array = _emissions_at(
		_events_of_type(first.ticks[3].events, Sim.EVENT_EMISSION), Vector2i(2, 3)
	)
	assert_eq(tick_four.size(), 2)
	assert_eq(tick_four[0].cell, Vector2i(2, 3))
	assert_eq(tick_four[0].direction, E)
	assert_eq(tick_four[0].channel, Sg.CHANNEL_LIGHT)
	assert_eq(tick_four[0].target_cell, Vector2i(3, 3))
	assert_eq(tick_four[1].cell, Vector2i(2, 3))
	assert_eq(tick_four[1].direction, W)
	assert_eq(tick_four[1].channel, Sg.CHANNEL_LIGHT)
	assert_eq(tick_four[1].target_cell, Vector2i(1, 3))
	assert_true(_has_emission(first.ticks[4].events, Vector2i(3, 0), E, Sg.CHANNEL_WATER))
	assert_true(_has_emission(first.ticks[5].events, Vector2i(4, 0), E, Sg.CHANNEL_WATER))
	assert_true(_has_emission(first.ticks[5].events, Vector2i(5, 1), N, Sg.CHANNEL_LIGHT))
	var gate_emissions: Array = _events_of_type(first.ticks[6].events, Sim.EVENT_EMISSION)
	assert_eq(gate_emissions.size(), 1)
	assert_eq(gate_emissions[0].cell, Vector2i(5, 0))
	assert_eq(gate_emissions[0].direction, E)
	assert_eq(gate_emissions[0].channel, Sg.CHANNEL_WATER)
	assert_eq(gate_emissions[0].target_cell, Vector2i(6, 0))
	var gate_flower: Variant = first.get_flower_state("f_gate")
	assert_true(gate_flower.bloomed)
	assert_eq(gate_flower.bloom_tick, 8)
	assert_eq(gate_flower.accumulated_channels, Sg.CHANNEL_WATER)
	var split_a: Variant = first.get_flower_state("f_split_a")
	assert_true(split_a.bloomed)
	assert_eq(split_a.bloom_tick, 5)
	assert_eq(split_a.accumulated_channels, Sg.CHANNEL_LIGHT)
	var split_b: Variant = first.get_flower_state("f_split_b")
	assert_false(split_b.bloomed)
	assert_eq(split_b.bloom_tick, -1)
	assert_eq(split_b.accumulated_channels, Sg.CHANNEL_LIGHT)
	assert_eq(split_b.required_channels, Sg.CHANNEL_WATER)


func test_golden_reports_all_block_reasons_deterministically() -> void:
	var config: Dictionary = {
		"width": 3,
		"height": 6,
		"blocked": [Vector2i(1, 0)],
		"sources":
		[
			_source("src_0", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
			_source("src_1", Vector2i(0, 1), Sg.CHANNEL_WATER, [E]),
			_source("src_2", Vector2i(0, 2), Sg.CHANNEL_WATER, [E]),
			_source("src_3", Vector2i(0, 3), Sg.CHANNEL_WATER, [E]),
			_source("src_4", Vector2i(0, 4), Sg.CHANNEL_LIGHT, [E]),
			_source("src_5", Vector2i(0, 5), Sg.CHANNEL_WATER, [E]),
		],
		"flowers": [_flower("flw", Vector2i(2, 2), Sg.CHANNEL_WATER)],
		"tiles":
		[
			_setup(Vector2i(1, 1), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(1, 2), Sg.TileType.VALVE, 1, false, false),
			_setup(Vector2i(1, 4), Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER),
			_setup(Vector2i(1, 5), Sg.TileType.GATE, 1),
		],
	}
	var board: Variant = _create_ok(config)
	var snapshot: Dictionary = _snapshot(board)
	var first: Variant = Sim.run(board)
	var second: Variant = Sim.run(board)
	var reordered: Variant = Sim.run(_create_ok(_reordered_config(config)))
	assert_eq(_snapshot(board), snapshot)
	assert_eq(_canonical(first), _canonical(second))
	assert_eq(_canonical(first), _canonical(reordered))
	assert_eq(first.ticks_run, 2)
	assert_eq(first.stop_reason, Sim.STOP_QUIESCENT)
	assert_eq(first.ticks.size(), 2)
	assert_eq(first.ticks[0].events.size(), 6)
	var tick_two_emissions: Array = _events_of_type(first.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(tick_two_emissions.size(), 0)
	var blocks: Array = _events_of_type(first.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 6)
	var expected_reasons: Array[String] = [
		Sim.BLOCK_BLOCKED_CELL,
		Sim.BLOCK_NO_PORT,
		Sim.BLOCK_CLOSED_VALVE,
		Sim.BLOCK_EMPTY,
		Sim.BLOCK_FILTERED,
		Sim.BLOCK_GATE_CLOSED,
	]
	for y: int in range(6):
		var block: Variant = blocks[y]
		assert_eq(block.reason, expected_reasons[y])
		assert_eq(block.cell, Vector2i(1, y))
		assert_eq(block.from_cell, Vector2i(0, y))
		assert_eq(block.target_cell, Vector2i(1, y))
		assert_eq(block.direction, E)
		var expected_channel: int = Sg.CHANNEL_LIGHT if y == 4 else Sg.CHANNEL_WATER
		assert_eq(block.channel, expected_channel)
	assert_false(first.get_flower_state("flw").bloomed)


func test_golden_loop_stops_at_max_ticks_and_is_deterministic() -> void:
	var config: Dictionary = {
		"width": 3,
		"height": 4,
		"sources": [_source("s_loop", Vector2i(2, 0), Sg.CHANNEL_WATER, [S])],
		"flowers": [_flower("flw", Vector2i(0, 0), Sg.CHANNEL_LIGHT)],
		"tiles":
		[
			_setup(Vector2i(2, 1), Sg.TileType.SPLITTER, 3),
			_setup(Vector2i(1, 1), Sg.TileType.BRIDGE, 0),
			_setup(Vector2i(0, 1), Sg.TileType.ELBOW, 1),
			_setup(Vector2i(0, 2), Sg.TileType.DELAY, 0),
			_setup(Vector2i(0, 3), Sg.TileType.ELBOW, 0),
			_setup(Vector2i(1, 3), Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER),
			_setup(Vector2i(2, 3), Sg.TileType.ELBOW, 3),
			_setup(Vector2i(2, 2), Sg.TileType.STRAIGHT, 0),
		],
	}
	var board: Variant = _create_ok(config)
	var snapshot: Dictionary = _snapshot(board)
	var capped: Variant = Sim.run(board, 12)
	var capped_again: Variant = Sim.run(board, 12)
	var reordered: Variant = Sim.run(_create_ok(_reordered_config(config)), 12)
	var full_run: Variant = Sim.run(board)
	assert_eq(_snapshot(board), snapshot)
	assert_eq(_canonical(capped), _canonical(capped_again))
	assert_eq(_canonical(capped), _canonical(reordered))
	assert_eq(capped.ticks_run, 12)
	assert_eq(capped.stop_reason, Sim.STOP_MAX_TICKS)
	assert_eq(full_run.ticks_run, 64)
	assert_eq(full_run.stop_reason, Sim.STOP_MAX_TICKS)
	var tick_two: Array = _events_of_type(capped.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(tick_two.size(), 2)
	assert_eq(tick_two[0].cell, Vector2i(2, 1))
	assert_eq(tick_two[0].direction, S)
	assert_eq(tick_two[0].channel, Sg.CHANNEL_WATER)
	assert_eq(tick_two[1].cell, Vector2i(2, 1))
	assert_eq(tick_two[1].direction, W)
	assert_eq(tick_two[1].channel, Sg.CHANNEL_WATER)
	var all_emissions: Array = _events_of_type(capped.all_events(), Sim.EVENT_EMISSION)
	var bridge_emissions: Array = _emissions_at(all_emissions, Vector2i(1, 1))
	assert_true(bridge_emissions.size() >= 2)
	var bridge_east: bool = false
	var bridge_west: bool = false
	for event: Variant in bridge_emissions:
		assert_eq(event.channel, Sg.CHANNEL_WATER)
		if event.direction == E:
			assert_eq(event.target_cell, Vector2i(2, 1))
			bridge_east = true
		elif event.direction == W:
			assert_eq(event.target_cell, Vector2i(0, 1))
			bridge_west = true
		else:
			assert_true(false, "unexpected bridge direction")
	assert_true(bridge_east)
	assert_true(bridge_west)
	var delay_emissions: Array = _emissions_at(all_emissions, Vector2i(0, 2))
	assert_true(delay_emissions.size() >= 2)
	var delay_north: bool = false
	var delay_south: bool = false
	for event: Variant in delay_emissions:
		assert_eq(event.channel, Sg.CHANNEL_WATER)
		if event.direction == N:
			assert_eq(event.target_cell, Vector2i(0, 1))
			delay_north = true
		elif event.direction == S:
			assert_eq(event.target_cell, Vector2i(0, 3))
			delay_south = true
		else:
			assert_true(false, "unexpected delay direction")
	assert_true(delay_north)
	assert_true(delay_south)
	var filter_emissions: Array = _emissions_at(all_emissions, Vector2i(1, 3))
	assert_true(filter_emissions.size() >= 2)
	var filter_east: bool = false
	var filter_west: bool = false
	for event: Variant in filter_emissions:
		assert_eq(event.channel, Sg.CHANNEL_WATER)
		if event.direction == E:
			assert_eq(event.target_cell, Vector2i(2, 3))
			filter_east = true
		elif event.direction == W:
			assert_eq(event.target_cell, Vector2i(0, 3))
			filter_west = true
		else:
			assert_true(false, "unexpected filter direction")
	assert_true(filter_east)
	assert_true(filter_west)
	var blocks: Array = _events_of_type(capped.all_events(), Sim.EVENT_BLOCK)
	var filtered_blocks: int = 0
	var no_port_source_blocks: int = 0
	for block: Variant in blocks:
		if block.reason == Sim.BLOCK_FILTERED:
			filtered_blocks += 1
		if (
			block.reason == Sim.BLOCK_NO_PORT
			and block.cell == Vector2i(2, 0)
			and block.from_cell == Vector2i(2, 1)
			and block.direction == N
			and block.channel == Sg.CHANNEL_WATER
		):
			no_port_source_blocks += 1
	assert_eq(filtered_blocks, 0)
	assert_true(no_port_source_blocks >= 1)
	assert_false(capped.get_flower_state("flw").bloomed)


func _canonical(result: Variant) -> String:
	return JSON.stringify(result.to_dictionary())


func _reordered_config(config: Dictionary) -> Dictionary:
	var reordered: Dictionary = config.duplicate()
	for key: String in ["blocked", "sources", "flowers", "tiles"]:
		if reordered.has(key):
			reordered[key] = _reversed_array(reordered[key])
	return reordered


func _reversed_array(source: Array) -> Array:
	var result: Array = []
	for index: int in range(source.size() - 1, -1, -1):
		result.append(source[index])
	return result


func _has_emission(events: Array, cell: Vector2i, direction: int, channel: int) -> bool:
	for event: Variant in _events_of_type(events, Sim.EVENT_EMISSION):
		if event.cell == cell and event.direction == direction and event.channel == channel:
			return true
	return false


func _emissions_at(events: Array, cell: Vector2i) -> Array:
	var matching: Array = []
	for event: Variant in events:
		if event.cell == cell:
			matching.append(event)
	return matching


func _events_of_type(events: Array, event_type: String) -> Array:
	var matching: Array = []
	for event: Variant in events:
		if event.type == event_type:
			matching.append(event)
	return matching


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


func _create_ok(config: Dictionary = {}) -> Variant:
	var result: Variant = BoardCore.create(config)
	assert_not_null(result.error)
	assert_true(result.error.is_ok(), "unexpected setup error: %s" % result.error.message)
	assert_not_null(result.board)
	return result.board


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
	var blocked: Array = []
	for cell: Vector2i in board.get_blocked_cells():
		blocked.append(cell)
	var sources: Array = []
	for source: Variant in board.get_sources():
		var sides: Array[int] = []
		for side: int in source.sides:
			sides.append(side)
		sources.append([source.id, source.cell, source.channel, sides])
	var flowers: Array = []
	for flower: Variant in board.get_flowers():
		flowers.append([flower.id, flower.cell, flower.required_channels])
	return {
		"width": board.width,
		"height": board.height,
		"tiles": tiles,
		"blocked": blocked,
		"sources": sources,
		"flowers": flowers,
	}
