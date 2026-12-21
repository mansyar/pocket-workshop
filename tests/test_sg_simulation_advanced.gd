extends GdToolsTest

## Advanced tile-rule tests for Bridge, Delay, Filter, and Gate (FR-3, AC-3).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")

const N: int = Sg.Direction.NORTH
const E: int = Sg.Direction.EAST
const S: int = Sg.Direction.SOUTH
const W: int = Sg.Direction.WEST


func test_bridge_routes_opposite_side_for_all_rotations() -> void:
	for rotation: int in range(4):
		var board: Variant = _create_ok(
			{
				"width": 3,
				"height": 1,
				"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_ALL, [E])],
				"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_ALL)],
				"tiles": [_setup(Vector2i(1, 0), Sg.TileType.BRIDGE, rotation)],
			}
		)
		var result: Variant = Sim.run(board)
		assert_eq(result.ticks_run, 3)
		assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
		var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
		assert_eq(emissions.size(), 1)
		assert_eq(emissions[0].cell, Vector2i(1, 0))
		assert_eq(emissions[0].direction, E)
		assert_eq(emissions[0].channel, Sg.CHANNEL_ALL)
		assert_eq(emissions[0].target_cell, Vector2i(2, 0))
		var state: Variant = result.get_flower_state("flw")
		assert_true(state.bloomed)
		assert_eq(state.bloom_tick, 3)
		assert_eq(state.accumulated_channels, Sg.CHANNEL_ALL)


func test_bridge_routes_vertically_and_preserves_channel() -> void:
	var board: Variant = _create_ok(
		{
			"width": 1,
			"height": 3,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_LIGHT, [S])],
			"flowers": [_flower("flw", Vector2i(0, 2), Sg.CHANNEL_LIGHT)],
			"tiles": [_setup(Vector2i(0, 1), Sg.TileType.BRIDGE, 0)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(emissions.size(), 1)
	assert_eq(emissions[0].cell, Vector2i(0, 1))
	assert_eq(emissions[0].direction, S)
	assert_eq(emissions[0].channel, Sg.CHANNEL_LIGHT)
	assert_eq(emissions[0].target_cell, Vector2i(0, 2))
	assert_true(result.get_flower_state("flw").bloomed)
	assert_eq(result.get_flower_state("flw").bloom_tick, 3)


func test_bridge_simultaneous_opposite_arrivals_do_not_mix_channels() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 1,
			"sources":
			[
				_source("s_a", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
				_source("s_b", Vector2i(2, 0), Sg.CHANNEL_LIGHT, [W]),
			],
			"tiles": [_setup(Vector2i(1, 0), Sg.TileType.BRIDGE, 0)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(emissions.size(), 2)
	var channels_by_direction: Dictionary = {}
	for emission: Variant in emissions:
		assert_eq(emission.cell, Vector2i(1, 0))
		channels_by_direction[emission.direction] = emission.channel
	assert_eq(channels_by_direction.size(), 2)
	assert_eq(channels_by_direction[E], Sg.CHANNEL_WATER)
	assert_eq(channels_by_direction[W], Sg.CHANNEL_LIGHT)
	var blocks: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 2)
	for block: Variant in blocks:
		assert_eq(block.reason, Sim.BLOCK_NO_PORT)


func test_bridge_simultaneous_cross_arrivals_route_independently() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 3,
			"sources":
			[
				_source("west", Vector2i(0, 1), Sg.CHANNEL_WATER, [E]),
				_source("north", Vector2i(1, 0), Sg.CHANNEL_LIGHT, [S]),
			],
			"flowers":
			[
				_flower("east", Vector2i(2, 1), Sg.CHANNEL_WATER),
				_flower("south", Vector2i(1, 2), Sg.CHANNEL_LIGHT),
			],
			"tiles": [_setup(Vector2i(1, 1), Sg.TileType.BRIDGE, 0)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(emissions.size(), 2)
	var channels_by_direction: Dictionary = {}
	var targets_by_direction: Dictionary = {}
	for emission: Variant in emissions:
		assert_eq(emission.cell, Vector2i(1, 1))
		channels_by_direction[emission.direction] = emission.channel
		targets_by_direction[emission.direction] = emission.target_cell
	assert_eq(channels_by_direction[E], Sg.CHANNEL_WATER)
	assert_eq(channels_by_direction[S], Sg.CHANNEL_LIGHT)
	assert_eq(targets_by_direction[E], Vector2i(2, 1))
	assert_eq(targets_by_direction[S], Vector2i(1, 2))
	var east: Variant = result.get_flower_state("east")
	var south: Variant = result.get_flower_state("south")
	assert_true(east.bloomed)
	assert_eq(east.bloom_tick, 3)
	assert_eq(east.accumulated_channels, Sg.CHANNEL_WATER)
	assert_true(south.bloomed)
	assert_eq(south.bloom_tick, 3)
	assert_eq(south.accumulated_channels, Sg.CHANNEL_LIGHT)


func test_delay_adds_one_tick_latency_for_all_rotations() -> void:
	for rotation: int in range(4):
		var horizontal: bool = rotation == 1 or rotation == 3
		var config: Dictionary = {}
		if horizontal:
			config = {
				"width": 3,
				"height": 1,
				"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
				"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_WATER)],
				"tiles": [_setup(Vector2i(1, 0), Sg.TileType.DELAY, rotation)],
			}
		else:
			config = {
				"width": 1,
				"height": 3,
				"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [S])],
				"flowers": [_flower("flw", Vector2i(0, 2), Sg.CHANNEL_WATER)],
				"tiles": [_setup(Vector2i(0, 1), Sg.TileType.DELAY, rotation)],
			}
		var result: Variant = Sim.run(_create_ok(config))
		assert_eq(result.ticks_run, 4)
		assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
		assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION).size(), 0)
		var emissions: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_EMISSION)
		assert_eq(emissions.size(), 1)
		var delay_cell: Vector2i = Vector2i(1, 0) if horizontal else Vector2i(0, 1)
		var exit_direction: int = E if horizontal else S
		var exit_cell: Vector2i = Vector2i(2, 0) if horizontal else Vector2i(0, 2)
		assert_eq(emissions[0].cell, delay_cell)
		assert_eq(emissions[0].direction, exit_direction)
		assert_eq(emissions[0].channel, Sg.CHANNEL_WATER)
		assert_eq(emissions[0].target_cell, exit_cell)
		var state: Variant = result.get_flower_state("flw")
		assert_true(state.bloomed)
		assert_eq(state.bloom_tick, 4)
		assert_eq(state.accumulated_channels, Sg.CHANNEL_WATER)


func test_delay_handles_both_ports_independently_without_mixing_channels() -> void:
	var board: Variant = _create_ok(
		{
			"width": 1,
			"height": 3,
			"sources":
			[
				_source("north", Vector2i(0, 0), Sg.CHANNEL_WATER, [S]),
				_source("south", Vector2i(0, 2), Sg.CHANNEL_LIGHT, [N]),
			],
			"tiles": [_setup(Vector2i(0, 1), Sg.TileType.DELAY, 0)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 4)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	var emissions: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_EMISSION)
	assert_eq(emissions.size(), 2)
	var channels_by_direction: Dictionary = {}
	var targets_by_direction: Dictionary = {}
	for emission: Variant in emissions:
		assert_eq(emission.cell, Vector2i(0, 1))
		channels_by_direction[emission.direction] = emission.channel
		targets_by_direction[emission.direction] = emission.target_cell
	assert_eq(channels_by_direction[S], Sg.CHANNEL_WATER)
	assert_eq(channels_by_direction[N], Sg.CHANNEL_LIGHT)
	assert_eq(targets_by_direction[S], Vector2i(0, 2))
	assert_eq(targets_by_direction[N], Vector2i(0, 0))
	var blocks: Array = _events_of_type(result.ticks[3].events, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 2)
	for block: Variant in blocks:
		assert_eq(block.reason, Sim.BLOCK_NO_PORT)


func test_delay_chain_accumulates_one_tick_per_tile() -> void:
	var board: Variant = _create_ok(
		{
			"width": 4,
			"height": 1,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
			"flowers": [_flower("flw", Vector2i(3, 0), Sg.CHANNEL_WATER)],
			"tiles":
			[
				_setup(Vector2i(1, 0), Sg.TileType.DELAY, 1),
				_setup(Vector2i(2, 0), Sg.TileType.DELAY, 1),
			],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 6)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION).size(), 0)
	assert_eq(_events_of_type(result.ticks[2].events, Sim.EVENT_EMISSION).size(), 1)
	assert_eq(_events_of_type(result.ticks[3].events, Sim.EVENT_EMISSION).size(), 0)
	assert_eq(_events_of_type(result.ticks[4].events, Sim.EVENT_EMISSION).size(), 1)
	var state: Variant = result.get_flower_state("flw")
	assert_true(state.bloomed)
	assert_eq(state.bloom_tick, 6)


func test_filter_passes_selected_channel_and_blocks_other_as_filtered() -> void:
	for filter_channel: int in [Sg.CHANNEL_WATER, Sg.CHANNEL_LIGHT]:
		var pass_channel: int = filter_channel
		var block_channel: int = (
			Sg.CHANNEL_LIGHT if filter_channel == Sg.CHANNEL_WATER else Sg.CHANNEL_WATER
		)
		var pass_board: Variant = _create_ok(
			{
				"width": 3,
				"height": 1,
				"sources": [_source("src", Vector2i(0, 0), pass_channel, [E])],
				"flowers": [_flower("flw", Vector2i(2, 0), pass_channel)],
				"tiles":
				[_setup(Vector2i(1, 0), Sg.TileType.FILTER, 1, false, true, filter_channel)],
			}
		)
		var pass_result: Variant = Sim.run(pass_board)
		assert_eq(pass_result.ticks_run, 3)
		assert_eq(pass_result.stop_reason, Sim.STOP_QUIESCENT)
		assert_true(pass_result.get_flower_state("flw").bloomed)
		assert_eq(pass_result.get_flower_state("flw").bloom_tick, 3)
		var pass_emissions: Array = _events_of_type(pass_result.ticks[1].events, Sim.EVENT_EMISSION)
		assert_eq(pass_emissions.size(), 1)
		assert_eq(pass_emissions[0].cell, Vector2i(1, 0))
		assert_eq(pass_emissions[0].direction, E)
		assert_eq(pass_emissions[0].channel, pass_channel)
		assert_eq(_events_of_type(pass_result.ticks[1].events, Sim.EVENT_BLOCK).size(), 0)
		var block_board: Variant = _create_ok(
			{
				"width": 3,
				"height": 1,
				"sources": [_source("src", Vector2i(0, 0), block_channel, [E])],
				"flowers": [_flower("flw", Vector2i(2, 0), block_channel)],
				"tiles":
				[_setup(Vector2i(1, 0), Sg.TileType.FILTER, 1, false, true, filter_channel)],
			}
		)
		var block_result: Variant = Sim.run(block_board)
		assert_eq(block_result.ticks_run, 2)
		assert_eq(block_result.stop_reason, Sim.STOP_QUIESCENT)
		assert_false(block_result.get_flower_state("flw").bloomed)
		assert_eq(_events_of_type(block_result.ticks[1].events, Sim.EVENT_EMISSION).size(), 0)
		var blocks: Array = _events_of_type(block_result.ticks[1].events, Sim.EVENT_BLOCK)
		assert_eq(blocks.size(), 1)
		assert_eq(blocks[0].reason, Sim.BLOCK_FILTERED)
		assert_eq(blocks[0].cell, Vector2i(1, 0))
		assert_eq(blocks[0].from_cell, Vector2i(0, 0))
		assert_eq(blocks[0].target_cell, Vector2i(1, 0))
		assert_eq(blocks[0].direction, E)
		assert_eq(blocks[0].channel, block_channel)


func test_filter_passes_selected_channel_for_all_rotations_and_rejects_wrong_side() -> void:
	for rotation: int in range(4):
		var horizontal: bool = rotation == 1 or rotation == 3
		var config: Dictionary = {}
		if horizontal:
			config = {
				"width": 3,
				"height": 1,
				"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_LIGHT, [E])],
				"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_LIGHT)],
				"tiles": [_setup(Vector2i(1, 0), Sg.TileType.FILTER, rotation, false, true, 2)],
			}
		else:
			config = {
				"width": 1,
				"height": 3,
				"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_LIGHT, [S])],
				"flowers": [_flower("flw", Vector2i(0, 2), Sg.CHANNEL_LIGHT)],
				"tiles": [_setup(Vector2i(0, 1), Sg.TileType.FILTER, rotation, false, true, 2)],
			}
		var result: Variant = Sim.run(_create_ok(config))
		assert_eq(result.ticks_run, 3)
		assert_true(result.get_flower_state("flw").bloomed)
		assert_eq(result.get_flower_state("flw").bloom_tick, 3)
		var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
		assert_eq(emissions.size(), 1)
		assert_eq(emissions[0].channel, Sg.CHANNEL_LIGHT)
	var wrong_side: Variant = _create_ok(
		{
			"width": 3,
			"height": 1,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])],
			"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_WATER)],
			"tiles": [_setup(Vector2i(1, 0), Sg.TileType.FILTER, 0)],
		}
	)
	var wrong_result: Variant = Sim.run(wrong_side)
	assert_eq(wrong_result.ticks_run, 2)
	var wrong_blocks: Array = _events_of_type(wrong_result.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(wrong_blocks.size(), 1)
	assert_eq(wrong_blocks[0].reason, Sim.BLOCK_NO_PORT)


func test_filter_receives_both_channels_together_and_only_selected_continues() -> void:
	var board: Variant = _create_ok(
		{
			"width": 4,
			"height": 3,
			"sources":
			[
				_source("water_src", Vector2i(2, 0), Sg.CHANNEL_WATER, [S]),
				_source("light_src", Vector2i(3, 1), Sg.CHANNEL_LIGHT, [W]),
			],
			"flowers": [_flower("flw", Vector2i(0, 1), Sg.CHANNEL_ALL)],
			"tiles":
			[
				_setup(Vector2i(2, 1), Sg.TileType.SPLITTER, 0),
				_setup(Vector2i(1, 1), Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER),
			],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 4)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	var splitter_emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(splitter_emissions.size(), 3)
	var splitter_channels: Dictionary = {}
	for emission: Variant in splitter_emissions:
		assert_eq(emission.cell, Vector2i(2, 1))
		splitter_channels[emission.direction] = emission.channel
	assert_eq(splitter_channels[W], Sg.CHANNEL_ALL)
	var tick_three_emissions: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_EMISSION)
	assert_eq(tick_three_emissions.size(), 1)
	assert_eq(tick_three_emissions[0].cell, Vector2i(1, 1))
	assert_eq(tick_three_emissions[0].direction, W)
	assert_eq(tick_three_emissions[0].channel, Sg.CHANNEL_WATER)
	var tick_three_blocks: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_BLOCK)
	assert_eq(tick_three_blocks.size(), 3)
	var filtered_blocks: Array = []
	for block: Variant in tick_three_blocks:
		if block.reason == Sim.BLOCK_FILTERED:
			filtered_blocks.append(block)
	assert_eq(filtered_blocks.size(), 1)
	assert_eq(filtered_blocks[0].cell, Vector2i(1, 1))
	assert_eq(filtered_blocks[0].from_cell, Vector2i(2, 1))
	assert_eq(filtered_blocks[0].direction, W)
	assert_eq(filtered_blocks[0].channel, Sg.CHANNEL_LIGHT)
	var receptions: Array = _events_of_type(result.ticks[3].events, Sim.EVENT_FLOWER_RECEPTION)
	assert_eq(receptions.size(), 1)
	assert_eq(receptions[0].channel, Sg.CHANNEL_WATER)
	assert_eq(receptions[0].accumulated_channels, Sg.CHANNEL_WATER)
	var state: Variant = result.get_flower_state("flw")
	assert_false(state.bloomed)
	assert_eq(state.bloom_tick, -1)
	assert_eq(state.accumulated_channels, Sg.CHANNEL_WATER)


func test_filter_channel_change_between_runs_applies_without_board_mutation() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 1,
			"sources": [_source("src", Vector2i(0, 0), Sg.CHANNEL_LIGHT, [E])],
			"flowers": [_flower("flw", Vector2i(2, 0), Sg.CHANNEL_LIGHT)],
			"tiles": [_setup(Vector2i(1, 0), Sg.TileType.FILTER, 1)],
		}
	)
	var first: Variant = Sim.run(board)
	assert_false(first.get_flower_state("flw").bloomed)
	var first_blocks: Array = _events_of_type(first.ticks[1].events, Sim.EVENT_BLOCK)
	assert_eq(first_blocks.size(), 1)
	assert_eq(first_blocks[0].reason, Sim.BLOCK_FILTERED)
	var set_error: Variant = board.set_filter_channel(Vector2i(1, 0), Sg.CHANNEL_LIGHT)
	assert_true(set_error.is_ok())
	var snapshot: Dictionary = _snapshot(board)
	var second: Variant = Sim.run(board)
	var third: Variant = Sim.run(board)
	assert_eq(_snapshot(board), snapshot)
	assert_true(second.get_flower_state("flw").bloomed)
	assert_eq(second.get_flower_state("flw").bloom_tick, 3)
	assert_eq(second.to_dictionary(), third.to_dictionary())


func test_gate_passes_signal_with_same_tick_control_in_both_directions() -> void:
	for eastbound: bool in [true, false]:
		var signal_cell: Vector2i = Vector2i(0, 1) if eastbound else Vector2i(2, 1)
		var signal_dir: int = E if eastbound else W
		var flower_cell: Vector2i = Vector2i(2, 1) if eastbound else Vector2i(0, 1)
		var emit_dir: int = E if eastbound else W
		var board: Variant = _create_ok(
			{
				"width": 3,
				"height": 3,
				"sources":
				[
					_source("sig", signal_cell, Sg.CHANNEL_WATER, [signal_dir]),
					_source("ctrl", Vector2i(1, 2), Sg.CHANNEL_LIGHT, [N]),
				],
				"flowers": [_flower("flw", flower_cell, Sg.CHANNEL_WATER)],
				"tiles": [_setup(Vector2i(1, 1), Sg.TileType.GATE, 1)],
			}
		)
		var result: Variant = Sim.run(board)
		assert_eq(result.ticks_run, 3)
		assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
		var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
		assert_eq(emissions.size(), 1)
		assert_eq(emissions[0].cell, Vector2i(1, 1))
		assert_eq(emissions[0].direction, emit_dir)
		assert_eq(emissions[0].channel, Sg.CHANNEL_WATER)
		assert_eq(emissions[0].target_cell, flower_cell)
		assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK).size(), 0)
		var state: Variant = result.get_flower_state("flw")
		assert_true(state.bloomed)
		assert_eq(state.bloom_tick, 3)
		assert_eq(state.accumulated_channels, Sg.CHANNEL_WATER)


func test_gate_control_port_rotates_with_tile() -> void:
	var signal_cells: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 1)
	]
	var signal_dirs: Array[int] = [S, W, N, W]
	var flower_cells: Array[Vector2i] = [
		Vector2i(1, 2), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, 1)
	]
	var control_cells: Array[Vector2i] = [
		Vector2i(2, 1), Vector2i(1, 2), Vector2i(0, 1), Vector2i(1, 0)
	]
	var control_dirs: Array[int] = [W, N, E, S]
	var emit_dirs: Array[int] = [S, W, N, W]
	for rotation: int in range(4):
		var board: Variant = _create_ok(
			{
				"width": 3,
				"height": 3,
				"sources":
				[
					_source(
						"sig", signal_cells[rotation], Sg.CHANNEL_WATER, [signal_dirs[rotation]]
					),
					_source(
						"ctrl", control_cells[rotation], Sg.CHANNEL_ALL, [control_dirs[rotation]]
					),
				],
				"flowers": [_flower("flw", flower_cells[rotation], Sg.CHANNEL_WATER)],
				"tiles": [_setup(Vector2i(1, 1), Sg.TileType.GATE, rotation)],
			}
		)
		var result: Variant = Sim.run(board)
		assert_eq(result.ticks_run, 3, "rotation %d" % rotation)
		assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
		var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
		assert_eq(emissions.size(), 1, "rotation %d" % rotation)
		assert_eq(emissions[0].cell, Vector2i(1, 1))
		assert_eq(emissions[0].direction, emit_dirs[rotation])
		assert_eq(emissions[0].channel, Sg.CHANNEL_WATER)
		assert_eq(emissions[0].target_cell, flower_cells[rotation])
		assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK).size(), 0)
		var state: Variant = result.get_flower_state("flw")
		assert_true(state.bloomed, "rotation %d" % rotation)
		assert_eq(state.bloom_tick, 3)
		assert_eq(state.accumulated_channels, Sg.CHANNEL_WATER)


func test_gate_blocks_signal_without_same_tick_control_as_gate_closed() -> void:
	for channel: int in [Sg.CHANNEL_WATER, Sg.CHANNEL_LIGHT]:
		var board: Variant = _create_ok(
			{
				"width": 3,
				"height": 1,
				"sources": [_source("sig", Vector2i(0, 0), channel, [E])],
				"flowers": [_flower("flw", Vector2i(2, 0), channel)],
				"tiles": [_setup(Vector2i(1, 0), Sg.TileType.GATE, 1)],
			}
		)
		var result: Variant = Sim.run(board)
		assert_eq(result.ticks_run, 2)
		assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
		assert_false(result.get_flower_state("flw").bloomed)
		assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION).size(), 0)
		var blocks: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK)
		assert_eq(blocks.size(), 1)
		assert_eq(blocks[0].reason, Sim.BLOCK_GATE_CLOSED)
		assert_eq(blocks[0].cell, Vector2i(1, 0))
		assert_eq(blocks[0].from_cell, Vector2i(0, 0))
		assert_eq(blocks[0].target_cell, Vector2i(1, 0))
		assert_eq(blocks[0].direction, E)
		assert_eq(blocks[0].channel, channel)


func test_gate_control_arriving_early_is_consumed_and_signal_stays_closed() -> void:
	var board: Variant = _create_ok(
		{
			"width": 4,
			"height": 3,
			"sources":
			[
				_source("sig", Vector2i(0, 1), Sg.CHANNEL_WATER, [E]),
				_source("ctrl", Vector2i(2, 2), Sg.CHANNEL_LIGHT, [N]),
			],
			"flowers": [_flower("flw", Vector2i(3, 1), Sg.CHANNEL_WATER)],
			"tiles":
			[
				_setup(Vector2i(1, 1), Sg.TileType.STRAIGHT, 1),
				_setup(Vector2i(2, 1), Sg.TileType.GATE, 1),
			],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 3)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_false(result.get_flower_state("flw").bloomed)
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION).size(), 1)
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)[0].cell, Vector2i(1, 1))
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK).size(), 0)
	assert_eq(_events_of_type(result.ticks[2].events, Sim.EVENT_EMISSION).size(), 0)
	var blocks: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 1)
	assert_eq(blocks[0].reason, Sim.BLOCK_GATE_CLOSED)
	assert_eq(blocks[0].cell, Vector2i(2, 1))
	assert_eq(blocks[0].from_cell, Vector2i(1, 1))
	assert_eq(blocks[0].direction, E)
	assert_eq(blocks[0].channel, Sg.CHANNEL_WATER)


func test_gate_control_arriving_late_is_consumed_and_signal_stays_closed() -> void:
	var board: Variant = _create_ok(
		{
			"width": 4,
			"height": 4,
			"sources":
			[
				_source("sig", Vector2i(0, 1), Sg.CHANNEL_WATER, [E]),
				_source("ctrl", Vector2i(2, 3), Sg.CHANNEL_LIGHT, [N]),
			],
			"flowers": [_flower("flw", Vector2i(3, 1), Sg.CHANNEL_WATER)],
			"tiles":
			[
				_setup(Vector2i(1, 1), Sg.TileType.STRAIGHT, 1),
				_setup(Vector2i(2, 1), Sg.TileType.GATE, 1),
				_setup(Vector2i(2, 2), Sg.TileType.DELAY, 0),
			],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 4)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_false(result.get_flower_state("flw").bloomed)
	var tick_three_emissions: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_EMISSION)
	assert_eq(tick_three_emissions.size(), 1)
	assert_eq(tick_three_emissions[0].cell, Vector2i(2, 2))
	assert_eq(tick_three_emissions[0].direction, N)
	assert_eq(tick_three_emissions[0].channel, Sg.CHANNEL_LIGHT)
	var blocks: Array = _events_of_type(result.ticks[2].events, Sim.EVENT_BLOCK)
	assert_eq(blocks.size(), 1)
	assert_eq(blocks[0].reason, Sim.BLOCK_GATE_CLOSED)
	assert_eq(blocks[0].cell, Vector2i(2, 1))
	assert_eq(blocks[0].from_cell, Vector2i(1, 1))
	assert_eq(blocks[0].direction, E)
	assert_eq(blocks[0].channel, Sg.CHANNEL_WATER)
	assert_eq(_events_of_type(result.ticks[3].events, Sim.EVENT_EMISSION).size(), 0)
	assert_eq(_events_of_type(result.ticks[3].events, Sim.EVENT_BLOCK).size(), 0)


func test_gate_opens_when_delay_aligned_control_arrives_with_signal() -> void:
	var board: Variant = _create_ok(
		{
			"width": 5,
			"height": 4,
			"sources":
			[
				_source("sig", Vector2i(0, 1), Sg.CHANNEL_WATER, [E]),
				_source("ctrl", Vector2i(3, 3), Sg.CHANNEL_LIGHT, [N]),
			],
			"flowers": [_flower("flw", Vector2i(4, 1), Sg.CHANNEL_WATER)],
			"tiles":
			[
				_setup(Vector2i(1, 1), Sg.TileType.STRAIGHT, 1),
				_setup(Vector2i(2, 1), Sg.TileType.STRAIGHT, 1),
				_setup(Vector2i(3, 1), Sg.TileType.GATE, 1),
				_setup(Vector2i(3, 2), Sg.TileType.DELAY, 0),
			],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 5)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	var state: Variant = result.get_flower_state("flw")
	assert_true(state.bloomed)
	assert_eq(state.bloom_tick, 5)
	assert_eq(state.accumulated_channels, Sg.CHANNEL_WATER)
	assert_eq(_events_of_type(result.all_events(), Sim.EVENT_BLOCK).size(), 0)
	var tick_four_emissions: Array = _events_of_type(result.ticks[3].events, Sim.EVENT_EMISSION)
	assert_eq(tick_four_emissions.size(), 1)
	assert_eq(tick_four_emissions[0].cell, Vector2i(3, 1))
	assert_eq(tick_four_emissions[0].direction, E)
	assert_eq(tick_four_emissions[0].channel, Sg.CHANNEL_WATER)
	assert_eq(tick_four_emissions[0].target_cell, Vector2i(4, 1))


func test_gate_consumes_control_only_pulse_with_no_output() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 3,
			"sources": [_source("ctrl", Vector2i(2, 1), Sg.CHANNEL_LIGHT, [W])],
			"flowers": [_flower("flw", Vector2i(1, 0), Sg.CHANNEL_LIGHT)],
			"tiles": [_setup(Vector2i(1, 1), Sg.TileType.GATE, 0)],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 2)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_false(result.get_flower_state("flw").bloomed)
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION).size(), 0)
	assert_eq(_events_of_type(result.ticks[1].events, Sim.EVENT_BLOCK).size(), 0)


func test_gate_passes_simultaneous_signal_pulses_from_both_sides() -> void:
	var board: Variant = _create_ok(
		{
			"width": 3,
			"height": 3,
			"sources":
			[
				_source("west", Vector2i(0, 1), Sg.CHANNEL_WATER, [E]),
				_source("east", Vector2i(2, 1), Sg.CHANNEL_LIGHT, [W]),
				_source("ctrl", Vector2i(1, 2), Sg.CHANNEL_ALL, [N]),
			],
			"tiles": [_setup(Vector2i(1, 1), Sg.TileType.GATE, 1)],
		}
	)
	var result: Variant = Sim.run(board)
	var emissions: Array = _events_of_type(result.ticks[1].events, Sim.EVENT_EMISSION)
	assert_eq(emissions.size(), 2)
	var by_direction: Dictionary = {}
	for event: Variant in emissions:
		by_direction[event.direction] = event
	assert_true(by_direction.has(E))
	assert_true(by_direction.has(W))
	assert_eq(by_direction[E].channel, Sg.CHANNEL_WATER)
	assert_eq(by_direction[E].target_cell, Vector2i(2, 1))
	assert_eq(by_direction[W].channel, Sg.CHANNEL_LIGHT)
	assert_eq(by_direction[W].target_cell, Vector2i(0, 1))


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
