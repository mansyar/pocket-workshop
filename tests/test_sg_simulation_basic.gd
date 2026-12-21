extends GdToolsTest

## Unit tests for the deterministic Signal Garden simulation core (FR-3, NFR-1, AC-3).
## Phase 2 covers sources, Straight, Elbow, Splitter, Valve, flowers, loss, and blocking.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")

const N: int = Sg.Direction.NORTH
const E: int = Sg.Direction.EAST
const S: int = Sg.Direction.SOUTH
const W: int = Sg.Direction.WEST


func test_empty_board_stops_quiescent_after_tick_one() -> void:
	var board: Variant = _create_ok()
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 1)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_eq(result.flowers.size(), 0)
	assert_eq(result.ticks.size(), 1)
	assert_eq(result.ticks[0].tick, 1)
	assert_eq(result.ticks[0].events.size(), 0)
	assert_eq(result.all_events().size(), 0)
	assert_null(result.get_flower_state("missing"))


func test_source_emits_one_pulse_per_configured_side_on_tick_one() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 3,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E, S])],
			"flowers":
			[
				_flower("east", Vector2i(1, 0), Sg.CHANNEL_WATER),
				_flower("south", Vector2i(0, 1), Sg.CHANNEL_WATER),
			],
		}
	)
	var snapshot: Dictionary = _snapshot(board)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 2)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_eq(_snapshot(board), snapshot)
	assert_eq(result.ticks.size(), 2)
	var tick_one: Array = result.ticks[0].events
	assert_eq(tick_one.size(), 2)
	var emissions: Array = _events_of_type(tick_one, Sim.EVENT_EMISSION)
	assert_eq(emissions.size(), 2)
	assert_eq(emissions[0].fixture_id, "src")
	assert_eq(emissions[0].cell, Vector2i(0, 0))
	assert_eq(emissions[0].direction, E)
	assert_eq(emissions[0].channel, Sg.CHANNEL_WATER)
	assert_eq(emissions[0].target_cell, Vector2i(1, 0))
	assert_eq(emissions[1].direction, S)
	assert_eq(emissions[1].target_cell, Vector2i(0, 1))
	var tick_two: Array = result.ticks[1].events
	assert_eq(_events_of_type(tick_two, Sim.EVENT_EMISSION).size(), 0)
	var receptions: Array = _events_of_type(tick_two, Sim.EVENT_FLOWER_RECEPTION)
	assert_eq(receptions.size(), 2)
	var blooms: Array = _events_of_type(tick_two, Sim.EVENT_FLOWER_BLOOM)
	assert_eq(blooms.size(), 2)
	var east: Variant = result.get_flower_state("east")
	assert_true(east.bloomed)
	assert_eq(east.bloom_tick, 2)
	assert_eq(east.accumulated_channels, Sg.CHANNEL_WATER)
	var south: Variant = result.get_flower_state("south")
	assert_true(south.bloomed)
	assert_eq(south.bloom_tick, 2)


func test_max_ticks_stops_run_and_is_clamped() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 2,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E, S])],
		}
	)
	assert_eq(Sim.DEFAULT_MAX_TICKS, 64)
	var capped: Variant = Sim.run(board, 1)
	assert_eq(capped.ticks_run, 1)
	assert_eq(capped.stop_reason, Sim.STOP_MAX_TICKS)
	assert_eq(capped.ticks.size(), 1)
	var clamped_low: Variant = Sim.run(board, 0)
	assert_eq(clamped_low.ticks_run, 1)
	assert_eq(clamped_low.stop_reason, Sim.STOP_MAX_TICKS)
	var clamped_high: Variant = Sim.run(board, 999)
	assert_eq(clamped_high.ticks_run, 2)
	assert_eq(clamped_high.stop_reason, Sim.STOP_QUIESCENT)


func test_run_does_not_mutate_board_and_result_is_stable() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 3,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_LIGHT, [E])],
			"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_LIGHT)],
		}
	)
	var before: Dictionary = _snapshot(board)
	var first: Variant = Sim.run(board)
	var second: Variant = Sim.run(board)
	assert_eq(_snapshot(board), before)
	assert_eq(first.to_dictionary(), second.to_dictionary())
	assert_eq(JSON.stringify(first.to_dictionary()), JSON.stringify(second.to_dictionary()))


func test_null_board_returns_empty_quiescent_result() -> void:
	var result: Variant = Sim.run(null)
	assert_eq(result.ticks_run, 0)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_eq(result.flowers.size(), 0)
	assert_eq(result.ticks.size(), 0)


func test_straight_routes_to_other_port_for_all_rotations_and_channels() -> void:
	for rotation: int in range(4):
		var passes: bool = rotation == 1 or rotation == 3
		var board: Variant = _create_ok(
			{
				"width": 3,
				"height": 1,
				"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_ALL, [E])],
				"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_ALL)],
				"tiles": [_setup(Vector2i(1, 0), Sg.TileType.STRAIGHT, rotation)],
			}
		)
		var result: Variant = Sim.run(board)
		var state: Variant = result.get_flower_state("flw")
		if passes:
			assert_eq(result.ticks_run, 3)
			assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
			assert_true(state.bloomed)
			assert_eq(state.bloom_tick, 3)
			assert_eq(state.accumulated_channels, Sg.CHANNEL_ALL)
			var tile_emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
			assert_eq(tile_emissions.size(), 1)
			assert_eq(tile_emissions[0].cell, Vector2i(1, 0))
			assert_eq(tile_emissions[0].direction, E)
			assert_eq(tile_emissions[0].channel, Sg.CHANNEL_ALL)
			assert_eq(tile_emissions[0].target_cell, Vector2i(2, 0))
			assert_eq(tile_emissions[0].fixture_id, "")
		else:
			assert_eq(result.ticks_run, 2)
			assert_false(state.bloomed)
			assert_eq(state.bloom_tick, -1)
			var blocks: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK)
			assert_eq(blocks.size(), 1)
			assert_eq(blocks[0].reason, Sim.BLOCK_NO_PORT)
			assert_eq(blocks[0].cell, Vector2i(1, 0))


func test_straight_routes_vertically_from_north_to_south() -> void:
	var board: Variant = _create_ok(
		{
			"width": 1,
			"height": 3,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [S])],
			"flowers": [_flower("flw", Vector2i(0, 2), Sg.CHANNEL_WATER)],
			"tiles": [_setup(Vector2i(0, 1), Sg.TileType.STRAIGHT, 0)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	assert_true(result.get_flower_state("flw").bloomed)
	assert_eq(result.get_flower_state("flw").bloom_tick, 3)
	var tile_emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(tile_emissions.size(), 1)
	assert_eq(tile_emissions[0].direction, S)
	assert_eq(tile_emissions[0].channel, Sg.CHANNEL_WATER)


func test_elbow_routes_to_other_port_for_all_rotations() -> void:
	var expected_directions: Array = [E, Sg.NO_DIRECTION, Sg.NO_DIRECTION, W]
	var expected_blooms: Array = ["east", "", "", "west"]
	for rotation: int in range(4):
		var board: Variant = _create_ok(
			{
				"width": 3,
				"height": 2,
				"sources": [_source("src", Vector2i(1, 0), Sg.CHANNEL_LIGHT, [S])],
				"flowers":
				[
					_flower("east", Vector2i(2, 1), Sg.CHANNEL_LIGHT),
					_flower("west", Vector2i(0, 1), Sg.CHANNEL_LIGHT),
				],
				"tiles": [_setup(Vector2i(1, 1), Sg.TileType.ELBOW, rotation)],
			}
		)
		var result: Variant = Sim.run(board)
		var expected_dir: int = expected_directions[rotation]
		var expected_bloom_id: String = expected_blooms[rotation]
		if expected_dir == Sg.NO_DIRECTION:
			assert_eq(result.ticks_run, 2)
			var blocks: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK)
			assert_eq(blocks.size(), 1)
			assert_eq(blocks[0].reason, Sim.BLOCK_NO_PORT)
			assert_false(result.get_flower_state("east").bloomed)
			assert_false(result.get_flower_state("west").bloomed)
		else:
			assert_eq(result.ticks_run, 3)
			var tile_emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
			assert_eq(tile_emissions.size(), 1)
			assert_eq(tile_emissions[0].direction, expected_dir)
			for flower_id: String in ["east", "west"]:
				var state: Variant = result.get_flower_state(flower_id)
				if flower_id == expected_bloom_id:
					assert_true(state.bloomed)
					assert_eq(state.bloom_tick, 3)
				else:
					assert_false(state.bloomed)


func test_splitter_duplicates_pulse_to_every_other_open_port_per_rotation() -> void:
	var expected: Array = [
		[E, W],
		[E, S],
		[],
		[S, W],
	]
	for rotation: int in range(4):
		var board: Variant = _create_ok(
			{
				"width": 3,
				"height": 3,
				"sources": [_source("src", Vector2i(1, 0), Sg.CHANNEL_WATER, [S])],
				"tiles": [_setup(Vector2i(1, 1), Sg.TileType.SPLITTER, rotation)],
			}
		)
		var result: Variant = Sim.run(board)
		var expected_dirs: Array = expected[rotation]
		if expected_dirs.is_empty():
			assert_eq(result.ticks_run, 2)
			var blocks: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK)
			assert_eq(blocks.size(), 1)
			assert_eq(blocks[0].reason, Sim.BLOCK_NO_PORT)
		else:
			assert_eq(result.ticks_run, 3)
			var tile_emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
			assert_eq(tile_emissions.size(), expected_dirs.size())
			var actual_dirs: Array = []
			for emission: Variant in tile_emissions:
				assert_eq(emission.cell, Vector2i(1, 1))
				assert_eq(emission.channel, Sg.CHANNEL_WATER)
				actual_dirs.append(emission.direction)
			var sorted_expected: Array = expected_dirs.duplicate()
			sorted_expected.sort()
			assert_eq(actual_dirs, sorted_expected)


func test_splitter_simultaneous_arrivals_merge_and_bloom_flower_both_channels() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 3,
			"sources":
			[
				_source("north", Vector2i(1, 0), Sg.CHANNEL_WATER, [S]),
				_source("east", Vector2i(2, 1), Sg.CHANNEL_LIGHT, [W]),
			],
			"flowers": [_flower("flw", Vector2i(1, 2), Sg.CHANNEL_ALL)],
			"tiles": [_setup(Vector2i(1, 1), Sg.TileType.SPLITTER, 1)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	var tick_two: Array = result.ticks[1].events
	var tile_emissions: Array = _events_of_type(tick_two, Sim.EVENT_EMISSION)
	assert_eq(tile_emissions.size(), 3)
	var channels_by_direction: Dictionary = {}
	for emission: Variant in tile_emissions:
		assert_eq(emission.cell, Vector2i(1, 1))
		channels_by_direction[emission.direction] = emission.channel
	assert_eq(channels_by_direction[N], Sg.CHANNEL_LIGHT)
	assert_eq(channels_by_direction[E], Sg.CHANNEL_WATER)
	assert_eq(channels_by_direction[S], Sg.CHANNEL_ALL)
	var tick_three: Array = result.ticks[2].events
	var blocks: Array = _events_of_type(tick_three, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 2)
	for block: Variant in blocks:
		assert_eq(block.reason, Sim.BLOCK_NO_PORT)
	var receptions: Array = _events_of_type(tick_three, Sim.EVENT_FLOWER_RECEPTION)
	assert_eq(receptions.size(), 1)
	assert_eq(receptions[0].channel, Sg.CHANNEL_ALL)
	var state: Variant = result.get_flower_state("flw")
	assert_true(state.bloomed)
	assert_eq(state.bloom_tick, 3)
	assert_eq(state.accumulated_channels, Sg.CHANNEL_ALL)


func test_valve_passes_when_open_and_blocks_when_closed() -> void:
	var open_board: Variant = _create_ok(_valve_config(true, 1))
	var open_result: Variant = Sim.run(open_board)
	assert_eq(open_result.ticks_run, 3)
	assert_true(open_result.get_flower_state("flw").bloomed)
	assert_eq(open_result.get_flower_state("flw").bloom_tick, 3)
	var closed_board: Variant = _create_ok(_valve_config(false, 1))
	var closed_result: Variant = Sim.run(closed_board)
	assert_eq(closed_result.ticks_run, 2)
	assert_false(closed_result.get_flower_state("flw").bloomed)
	assert_eq(closed_result.get_flower_state("flw").bloom_tick, -1)
	var blocks: Array = _events_of_type(closed_result.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 1)
	assert_eq(blocks[0].reason, Sim.BLOCK_CLOSED_VALVE)
	assert_eq(blocks[0].cell, Vector2i(1, 0))
	assert_eq(blocks[0].from_cell, Vector2i(0, 0))
	assert_eq(_events_of_type(closed_result.ticks[1].events, Sim.EVENT_EMISSION).size(), 0)
	var wrong_side_board: Variant = _create_ok(_valve_config(false, 0))
	var wrong_side_result: Variant = Sim.run(wrong_side_board)
	var wrong_blocks: Array = _events_of_type(wrong_side_result.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(wrong_blocks.size(), 1)
	assert_eq(wrong_blocks[0].reason, Sim.BLOCK_NO_PORT)


func test_valve_toggled_between_runs_changes_outcome_without_board_mutation() -> void:
	var board: Variant = _create_ok(_valve_config(true, 1))
	var first: Variant = Sim.run(board)
	assert_true(first.get_flower_state("flw").bloomed)
	var toggle_error: Variant = board.toggle_valve(Vector2i(1, 0))
	assert_true(toggle_error.is_ok())
	var snapshot: Dictionary = _snapshot(board)
	var second: Variant = Sim.run(board)
	var third: Variant = Sim.run(board)
	assert_eq(_snapshot(board), snapshot)
	assert_false(second.get_flower_state("flw").bloomed)
	var blocks: Array = _events_of_type(second.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 1)
	assert_eq(blocks[0].reason, Sim.BLOCK_CLOSED_VALVE)
	assert_eq(second.to_dictionary(), third.to_dictionary())


func test_flower_accumulates_channels_across_ticks_and_blooms_when_met() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 2,
			"sources":
			[
				_source("water_src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
				_source("light_src", Vector2i(2, 1), Sg.CHANNEL_LIGHT, [N]),
			],
			"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_ALL)],
			"tiles": [_setup(Vector2i(1, 0), Sg.TileType.STRAIGHT, 1)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	var state: Variant = result.get_flower_state("flw")
	assert_true(state.bloomed)
	assert_eq(state.bloom_tick, 3)
	assert_eq(state.accumulated_channels, Sg.CHANNEL_ALL)
	var tick_two_receptions: Array = _events_of_type(
		result.ticks[1].events, Sim.EVENT_FLOWER_RECEPTION
	)
	assert_eq(tick_two_receptions.size(), 1)
	assert_eq(tick_two_receptions[0].channel, Sg.CHANNEL_LIGHT)
	assert_eq(tick_two_receptions[0].accumulated_channels, Sg.CHANNEL_LIGHT)
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_FLOWER_BLOOM).size(), 0)
	var tick_three_receptions: Array = _events_of_type(
		result.ticks[2].events, Sim.EVENT_FLOWER_RECEPTION
	)
	assert_eq(tick_three_receptions.size(), 1)
	assert_eq(tick_three_receptions[0].channel, Sg.CHANNEL_WATER)
	assert_eq(tick_three_receptions[0].accumulated_channels, Sg.CHANNEL_ALL)
	var blooms: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_FLOWER_BLOOM)
	assert_eq(blooms.size(), 1)
	assert_eq(blooms[0].channel, Sg.CHANNEL_ALL)
	assert_eq(blooms[0].accumulated_channels, Sg.CHANNEL_ALL)
	assert_eq(blooms[0].required_channels, Sg.CHANNEL_ALL)


func test_flower_ignores_unrequired_channels_and_blooms_once() -> void:
	var missed: Variant = _create_ok(
		{
			"width": 2,
			"height": 1,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
			"flowers": [_flower("flw", Vector2i(1, 0), Sg.CHANNEL_LIGHT)],
		}
	)
	var missed_result: Variant = Sim.run(missed)
	assert_eq(missed_result.ticks_run, 2)
	var missed_state: Variant = missed_result.get_flower_state("flw")
	assert_false(missed_state.bloomed)
	assert_eq(missed_state.bloom_tick, -1)
	assert_eq(missed_state.accumulated_channels, Sg.CHANNEL_WATER)
	assert_eq(_events_of_type(missed_result.all_events(), Sim.EVENT_FLOWER_BLOOM).size(), 0)
	var twice: Variant = _create_ok(
		{
			"width": 3,
			"height": 1,
			"sources":
			[
				_source("a", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
				_source("b", Vector2i(2, 0), Sg.CHANNEL_LIGHT, [W]),
			],
			"flowers": [_flower("flw", Vector2i(1, 0), Sg.CHANNEL_WATER)],
		}
	)
	var twice_result: Variant = Sim.run(twice)
	assert_eq(twice_result.ticks_run, 2)
	var state: Variant = twice_result.get_flower_state("flw")
	assert_true(state.bloomed)
	assert_eq(state.bloom_tick, 2)
	assert_eq(state.accumulated_channels, Sg.CHANNEL_ALL)
	assert_eq(_events_of_type(twice_result.ticks[1].events, Sim.EVENT_FLOWER_RECEPTION).size(), 2)
	assert_eq(_events_of_type(twice_result.ticks[1].events, Sim.EVENT_FLOWER_BLOOM).size(), 1)


func test_pulses_are_lost_with_empty_blocked_and_no_port_reasons() -> void:
	var empty: Variant = _create_ok(
		{
			"width": 2,
			"height": 1,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
		}
	)
	var empty_result: Variant = Sim.run(empty)
	var empty_blocks: Array = _events_of_type(empty_result.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(empty_blocks.size(), 1)
	assert_eq(empty_blocks[0].reason, Sim.BLOCK_EMPTY)
	assert_eq(empty_blocks[0].cell, Vector2i(1, 0))
	assert_eq(empty_blocks[0].from_cell, Vector2i(0, 0))
	assert_eq(empty_blocks[0].direction, E)
	assert_eq(empty_blocks[0].channel, Sg.CHANNEL_WATER)
	var blocked_config: Dictionary = {
		"width": 2,
		"height": 1,
		"blocked": [Vector2i(1, 0)] as Array[Vector2i],
		"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_LIGHT, [E])],
	}
	var blocked: Variant = _create_ok(blocked_config)
	var blocked_result: Variant = Sim.run(blocked)
	var blocked_blocks: Array = _events_of_type(blocked_result.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(blocked_blocks.size(), 1)
	assert_eq(blocked_blocks[0].reason, Sim.BLOCK_BLOCKED_CELL)
	assert_eq(blocked_blocks[0].cell, Vector2i(1, 0))
	var source_hit: Variant = _create_ok(
		{
			"width": 3,
			"height": 1,
			"sources":
			[
				_source("a", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
				_source("b", Vector2i(1, 0), Sg.CHANNEL_WATER, [E]),
			],
		}
	)
	var source_result: Variant = Sim.run(source_hit)
	var source_blocks: Array = _events_of_type(source_result.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(source_blocks.size(), 2)
	var reasons_by_cell: Dictionary = {}
	for block: Variant in source_blocks:
		reasons_by_cell[block.cell] = block.reason
	assert_eq(reasons_by_cell[Vector2i(1, 0)], Sim.BLOCK_NO_PORT)
	assert_eq(reasons_by_cell[Vector2i(2, 0)], Sim.BLOCK_EMPTY)


func test_border_tile_emitting_outside_board_is_lost_as_empty() -> void:
	var board: Variant = _create_ok(
		{
			"width": 2,
			"height": 1,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
			"tiles": [_setup(Vector2i(1, 0), Sg.TileType.STRAIGHT, 1)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	var tick_three: Array = result.ticks[2].events
	var blocks: Array = _events_of_type(tick_three, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 1)
	assert_eq(blocks[0].reason, Sim.BLOCK_EMPTY)
	assert_eq(blocks[0].cell, Vector2i(2, 0))
	assert_eq(blocks[0].from_cell, Vector2i(1, 0))
	assert_eq(blocks[0].direction, E)


func test_filter_tile_passes_selected_channel_without_board_mutation() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 1,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
			"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_WATER)],
			"tiles": [_setup(Vector2i(1, 0), Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER)],
		}
	)
	var snapshot: Dictionary = _snapshot(board)
	var result: Variant = Sim.run(board)
	assert_eq(_snapshot(board), snapshot)
	assert_eq(result.ticks_run, 3)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(emissions.size(), 1)
	assert_eq(emissions[0].cell, Vector2i(1, 0))
	assert_eq(emissions[0].direction, E)
	assert_eq(emissions[0].channel, Sg.CHANNEL_WATER)
	assert_eq(emissions[0].target_cell, Vector2i(2, 0))
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK).size(), 0)
	var state: Variant = result.get_flower_state("flw")
	assert_true(state.bloomed)
	assert_eq(state.bloom_tick, 3)
	assert_eq(state.accumulated_channels, Sg.CHANNEL_WATER)


func _valve_config(valve_open: bool, rotation: int) -> Dictionary:
	var tiles: Array = [
		_setup(Vector2i(1, 0), Sg.TileType.VALVE, rotation, false, valve_open),
	]
	return {
		"width": 3,
		"height": 1,
		"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
		"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_WATER)],
		"tiles": tiles,
	}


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
