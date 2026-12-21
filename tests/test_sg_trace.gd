extends GdToolsTest

## Trace, determinism, and termination tests for the Signal Garden simulation (FR-4, AC-4, NFR-1).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")

const N: int = Sg.Direction.NORTH
const E: int = Sg.Direction.EAST
const S: int = Sg.Direction.SOUTH
const W: int = Sg.Direction.WEST
const SIM_PATH: String = "res://games/signal_garden/core/simulation.gd"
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


func test_trace_constants_match_specification_strings() -> void:
	assert_eq(Sim.DEFAULT_MAX_TICKS, 64)
	assert_eq(Sim.MIN_MAX_TICKS, 1)
	assert_eq(Sim.MAX_MAX_TICKS, 256)
	assert_eq(Sim.STOP_QUIESCENT, "quiescent")
	assert_eq(Sim.STOP_MAX_TICKS, "max_ticks")
	assert_eq(Sim.BLOCK_EMPTY, "empty")
	assert_eq(Sim.BLOCK_BLOCKED_CELL, "blocked cell")
	assert_eq(Sim.BLOCK_NO_PORT, "no port")
	assert_eq(Sim.BLOCK_CLOSED_VALVE, "closed valve")
	assert_eq(Sim.EVENT_EMISSION, "emission")
	assert_eq(Sim.EVENT_BLOCK, "block")
	assert_eq(Sim.EVENT_FLOWER_RECEPTION, "flower_reception")
	assert_eq(Sim.EVENT_FLOWER_BLOOM, "flower_bloom")


func test_sort_events_produces_stable_order_independent_of_input_order() -> void:
	var first: Variant = _manual_event(Sim.EVENT_EMISSION, 2, Vector2i(1, 1), E, 1, "", "s2")
	var second: Variant = _manual_event(Sim.EVENT_EMISSION, 2, Vector2i(0, 0), S, 2, "", "s1")
	var third: Variant = _manual_event(Sim.EVENT_BLOCK, 2, Vector2i(1, 1), W, 2, "no port", "")
	var fourth: Variant = _manual_event(Sim.EVENT_BLOCK, 2, Vector2i(0, 0), E, 1, "empty", "")
	var fifth: Variant = _manual_event(
		Sim.EVENT_FLOWER_RECEPTION, 2, Vector2i(2, 2), -1, 1, "", "b"
	)
	var sixth: Variant = _manual_event(
		Sim.EVENT_FLOWER_RECEPTION, 2, Vector2i(2, 2), -1, 2, "", "a"
	)
	var seventh: Variant = _manual_event(Sim.EVENT_FLOWER_BLOOM, 2, Vector2i(2, 2), -1, 3, "", "a")
	var order_one: Array[Variant] = [first, third, fifth, seventh, second, fourth, sixth]
	var order_two: Array[Variant] = [seventh, sixth, fifth, fourth, third, second, first]
	var typed_one: Array = []
	typed_one.assign(order_one)
	var typed_two: Array = []
	typed_two.assign(order_two)
	Sim.sort_events(typed_one)
	Sim.sort_events(typed_two)
	var keys_one: Array = []
	for event: Variant in typed_one:
		keys_one.append([event.type, event.cell, event.direction, event.fixture_id])
	var keys_two: Array = []
	for event: Variant in typed_two:
		keys_two.append([event.type, event.cell, event.direction, event.fixture_id])
	assert_eq(keys_one, keys_two)
	assert_eq(
		keys_one,
		[
			[Sim.EVENT_EMISSION, Vector2i(0, 0), S, "s1"],
			[Sim.EVENT_EMISSION, Vector2i(1, 1), E, "s2"],
			[Sim.EVENT_BLOCK, Vector2i(0, 0), E, ""],
			[Sim.EVENT_BLOCK, Vector2i(1, 1), W, ""],
			[Sim.EVENT_FLOWER_RECEPTION, Vector2i(2, 2), -1, "a"],
			[Sim.EVENT_FLOWER_RECEPTION, Vector2i(2, 2), -1, "b"],
			[Sim.EVENT_FLOWER_BLOOM, Vector2i(2, 2), -1, "a"],
		]
	)
	assert_true(Sim.event_less_than(second, first))
	assert_false(Sim.event_less_than(first, second))
	assert_false(Sim.event_less_than(first, first))


func test_trace_records_all_block_reasons_in_deterministic_order() -> void:
	var board: Variant = _create_ok(
		{
			"width": 5,
			"height": 3,
			"blocked": [Vector2i(1, 0)] as Array[Vector2i],
			"sources":
			[
				_source("a", Vector2i(0, 0), Sg.CHANNEL_WATER, [E]),
				_source("b", Vector2i(0, 1), Sg.CHANNEL_LIGHT, [E]),
				_source("c", Vector2i(0, 2), Sg.CHANNEL_WATER, [E]),
				_source("d", Vector2i(2, 2), Sg.CHANNEL_WATER, [E]),
			],
			"tiles":
			[
				_setup(Vector2i(1, 1), Sg.TileType.STRAIGHT, 0),
				_setup(Vector2i(1, 2), Sg.TileType.VALVE, 1, false, false),
			],
		}
	)
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 2)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_eq(result.ticks.size(), 2)
	assert_eq(result.ticks[0].events.size(), 4)
	var blocks: Array = result.ticks[1].events
	assert_eq(blocks.size(), 4)
	var actual: Array = []
	for block: Variant in blocks:
		assert_eq(block.type, Sim.EVENT_BLOCK)
		assert_eq(block.tick, 2)
		actual.append([block.cell, block.reason])
	assert_eq(
		actual,
		[
			[Vector2i(1, 0), Sim.BLOCK_BLOCKED_CELL],
			[Vector2i(1, 1), Sim.BLOCK_NO_PORT],
			[Vector2i(1, 2), Sim.BLOCK_CLOSED_VALVE],
			[Vector2i(3, 2), Sim.BLOCK_EMPTY],
		]
	)


func test_trace_summary_and_event_dictionaries_contain_required_fields() -> void:
	var board: Variant = _create_ok(_golden_config(false))
	var result: Variant = Sim.run(board)
	assert_eq(result.ticks_run, 6)
	assert_eq(result.stop_reason, Sim.STOP_QUIESCENT)
	assert_true(result.ticks_run < Sim.DEFAULT_MAX_TICKS)
	var summary: Dictionary = result.to_dictionary()
	assert_true(summary.has("ticks_run"))
	assert_true(summary.has("stop_reason"))
	assert_true(summary.has("flowers"))
	assert_true(summary.has("ticks"))
	assert_eq(summary["ticks_run"], 6)
	assert_eq(summary["stop_reason"], Sim.STOP_QUIESCENT)
	var flower_dicts: Array = summary["flowers"]
	assert_eq(flower_dicts.size(), 2)
	var first_flower: Dictionary = flower_dicts[0]
	assert_eq(first_flower["id"], "flower_all")
	assert_eq(first_flower["cell"], Vector2i(4, 0))
	assert_eq(first_flower["required_channels"], Sg.CHANNEL_ALL)
	assert_eq(first_flower["accumulated_channels"], Sg.CHANNEL_WATER)
	assert_eq(first_flower["bloomed"], false)
	assert_eq(first_flower["bloom_tick"], -1)
	var second_flower: Dictionary = flower_dicts[1]
	assert_eq(second_flower["id"], "flower_light")
	assert_eq(second_flower["required_channels"], Sg.CHANNEL_LIGHT)
	assert_eq(second_flower["accumulated_channels"], Sg.CHANNEL_LIGHT)
	assert_eq(second_flower["bloomed"], true)
	assert_eq(second_flower["bloom_tick"], 4)
	var all_events: Array = result.all_events()
	var flat_count: int = 0
	for tick_index: int in range(result.ticks.size()):
		var tick_trace: Variant = result.ticks[tick_index]
		assert_eq(tick_trace.tick, tick_index + 1)
		flat_count += tick_trace.events.size()
		var previous_rank: int = -1
		for event: Variant in tick_trace.events:
			assert_eq(event.tick, tick_index + 1)
			var rank: int = Sim.EVENT_TYPE_ORDER[event.type]
			assert_true(rank >= previous_rank)
			previous_rank = rank
			var event_dict: Dictionary = event.to_dictionary()
			for key: String in [
				"type",
				"tick",
				"cell",
				"direction",
				"channel",
				"reason",
				"fixture_id",
				"from_cell",
				"target_cell",
				"accumulated_channels",
				"required_channels",
			]:
				assert_true(event_dict.has(key))
	assert_eq(all_events.size(), flat_count)
	var last_blocks: Array = []
	for event: Variant in result.ticks[5].events:
		if event.type == Sim.EVENT_BLOCK:
			last_blocks.append(event)
	assert_eq(last_blocks.size(), 1)
	assert_eq(last_blocks[0].reason, Sim.BLOCK_EMPTY)
	assert_eq(last_blocks[0].cell, Vector2i(4, 1))
	assert_eq(last_blocks[0].from_cell, Vector2i(3, 1))


func test_repeated_runs_produce_identical_traces() -> void:
	var board_a: Variant = _create_ok(_golden_config(false))
	var board_b: Variant = _create_ok(_golden_config(true))
	var snapshot: Dictionary = _snapshot(board_a)
	var first: Variant = Sim.run(board_a)
	var second: Variant = Sim.run(board_a)
	var third: Variant = Sim.run(board_a)
	var reordered: Variant = Sim.run(board_b)
	assert_eq(_snapshot(board_a), snapshot)
	assert_eq(JSON.stringify(first.to_dictionary()), JSON.stringify(second.to_dictionary()))
	assert_eq(JSON.stringify(second.to_dictionary()), JSON.stringify(third.to_dictionary()))
	assert_eq(JSON.stringify(first.to_dictionary()), JSON.stringify(reordered.to_dictionary()))
	assert_eq(first.to_dictionary()["ticks"], second.to_dictionary()["ticks"])
	assert_eq(first.flowers.size(), 2)
	var bloom_events: Array = []
	for event: Variant in first.all_events():
		if event.type == Sim.EVENT_FLOWER_BLOOM:
			bloom_events.append(event)
	assert_eq(bloom_events.size(), 1)
	assert_eq(bloom_events[0].fixture_id, "flower_light")
	assert_eq(bloom_events[0].tick, 4)
	assert_eq(bloom_events[0].channel, Sg.CHANNEL_LIGHT)


func test_splitter_loop_runs_until_default_max_ticks_and_custom_caps() -> void:
	var board: Variant = _create_ok(_loop_config())
	var snapshot: Dictionary = _snapshot(board)
	var default_run: Variant = Sim.run(board)
	assert_eq(default_run.ticks_run, 64)
	assert_eq(default_run.stop_reason, Sim.STOP_MAX_TICKS)
	assert_eq(default_run.ticks.size(), 64)
	assert_eq(default_run.ticks[63].tick, 64)
	assert_true(default_run.all_events().size() > 64)
	var capped: Variant = Sim.run(board, 5)
	assert_eq(capped.ticks_run, 5)
	assert_eq(capped.stop_reason, Sim.STOP_MAX_TICKS)
	assert_eq(capped.ticks.size(), 5)
	var capped_again: Variant = Sim.run(board, 5)
	assert_eq(JSON.stringify(capped.to_dictionary()), JSON.stringify(capped_again.to_dictionary()))
	var bounded: Variant = Sim.run(board, 999)
	assert_eq(bounded.ticks_run, Sim.MAX_MAX_TICKS)
	assert_eq(bounded.stop_reason, Sim.STOP_MAX_TICKS)
	assert_eq(_snapshot(board), snapshot)
	assert_eq(Sim.TickTrace.new().tick, 0)
	assert_eq(Sim.TraceEvent.new().type, "")
	assert_eq(Sim.FlowerRunState.new().bloom_tick, -1)


func test_simulation_script_has_no_scene_tree_network_or_persistence_dependency() -> void:
	var instance: Variant = Sim.new()
	assert_eq(instance.get_class(), "RefCounted")
	assert_false(instance is Node)
	var source_text: String = FileAccess.get_file_as_string(SIM_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_CORE_TOKENS:
		assert_false(source_text.contains(token), "simulation must not reference %s" % token)


func _manual_event(
	event_type: String,
	tick: int,
	cell: Vector2i,
	direction: int,
	channel: int,
	reason: String,
	fixture_id: String
) -> Variant:
	var event: Variant = Sim.TraceEvent.new()
	event.type = event_type
	event.tick = tick
	event.cell = cell
	event.direction = direction
	event.channel = channel
	event.reason = reason
	event.fixture_id = fixture_id
	event.from_cell = cell
	event.target_cell = cell
	return event


func _golden_config(reversed_order: bool) -> Dictionary:
	var blocked: Array[Vector2i] = [Vector2i(0, 1)]
	var source_a: Variant = _source("a", Vector2i(0, 0), Sg.CHANNEL_WATER, [E])
	var source_b: Variant = _source("b", Vector2i(0, 3), Sg.CHANNEL_LIGHT, [E])
	var flower_all: Variant = _flower("flower_all", Vector2i(4, 0), Sg.CHANNEL_ALL)
	var flower_light: Variant = _flower("flower_light", Vector2i(3, 3), Sg.CHANNEL_LIGHT)
	var tile_one: Variant = _setup(Vector2i(1, 0), Sg.TileType.STRAIGHT, 1)
	var tile_two: Variant = _setup(Vector2i(2, 0), Sg.TileType.SPLITTER, 2)
	var tile_three: Variant = _setup(Vector2i(3, 0), Sg.TileType.STRAIGHT, 1)
	var tile_four: Variant = _setup(Vector2i(2, 1), Sg.TileType.ELBOW, 0)
	var tile_five: Variant = _setup(Vector2i(3, 1), Sg.TileType.VALVE, 1)
	var tile_six: Variant = _setup(Vector2i(1, 3), Sg.TileType.STRAIGHT, 1)
	var tile_seven: Variant = _setup(Vector2i(2, 3), Sg.TileType.STRAIGHT, 1)
	var sources: Array = [source_a, source_b]
	var flowers: Array = [flower_all, flower_light]
	var tiles: Array = [tile_one, tile_two, tile_three, tile_four, tile_five, tile_six, tile_seven]
	if reversed_order:
		sources = [source_b, source_a]
		flowers = [flower_light, flower_all]
		tiles = [tile_seven, tile_six, tile_five, tile_four, tile_three, tile_two, tile_one]
		return {
			"tiles": tiles,
			"width": 5,
			"flowers": flowers,
			"height": 4,
			"sources": sources,
			"blocked": blocked,
		}
	return {
		"width": 5,
		"height": 4,
		"blocked": blocked,
		"sources": sources,
		"flowers": flowers,
		"tiles": tiles,
	}


func _loop_config() -> Dictionary:
	var tiles: Array = [
		_setup(Vector2i(1, 1), Sg.TileType.SPLITTER, 3),
		_setup(Vector2i(1, 2), Sg.TileType.ELBOW, 3),
		_setup(Vector2i(0, 2), Sg.TileType.ELBOW, 0),
		_setup(Vector2i(0, 1), Sg.TileType.ELBOW, 1),
	]
	return {
		"width": 2,
		"height": 3,
		"sources": [_source("src", Vector2i(1, 0), Sg.CHANNEL_WATER, [S])],
		"tiles": tiles,
	}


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
