class_name SgSimulation
extends RefCounted

## Deterministic synchronous Signal Garden simulation and structured run trace (FR-3, FR-4).
## Pure static helpers: no scene tree, RNG, network, I/O, or global state.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Rules := preload("res://games/signal_garden/core/tile_rules.gd")

const DEFAULT_MAX_TICKS: int = 64
const MIN_MAX_TICKS: int = 1
const MAX_MAX_TICKS: int = 256

const STOP_QUIESCENT: String = "quiescent"
const STOP_MAX_TICKS: String = "max_ticks"

const BLOCK_EMPTY: String = "empty"
const BLOCK_BLOCKED_CELL: String = "blocked cell"
const BLOCK_NO_PORT: String = "no port"
const BLOCK_CLOSED_VALVE: String = "closed valve"
const BLOCK_FILTERED: String = "filtered"
const BLOCK_GATE_CLOSED: String = "gate closed"

const EVENT_EMISSION: String = "emission"
const EVENT_BLOCK: String = "block"
const EVENT_FLOWER_RECEPTION: String = "flower_reception"
const EVENT_FLOWER_BLOOM: String = "flower_bloom"

const EVENT_TYPE_ORDER: Dictionary = {
	EVENT_EMISSION: 0,
	EVENT_BLOCK: 1,
	EVENT_FLOWER_RECEPTION: 2,
	EVENT_FLOWER_BLOOM: 3,
}

const ACCEPTED_TYPES: Array[int] = [
	Sg.TileType.STRAIGHT,
	Sg.TileType.ELBOW,
	Sg.TileType.SPLITTER,
	Sg.TileType.BRIDGE,
	Sg.TileType.VALVE,
	Sg.TileType.DELAY,
	Sg.TileType.FILTER,
	Sg.TileType.GATE,
]


class TraceEvent:
	extends RefCounted
	var type: String = ""
	var tick: int = 0
	var cell: Vector2i = Vector2i.ZERO
	var direction: int = Sg.NO_DIRECTION
	var channel: int = Sg.CHANNEL_NONE
	var reason: String = ""
	var fixture_id: String = ""
	var from_cell: Vector2i = Vector2i.ZERO
	var target_cell: Vector2i = Vector2i.ZERO
	var accumulated_channels: int = Sg.CHANNEL_NONE
	var required_channels: int = Sg.CHANNEL_NONE

	func to_dictionary() -> Dictionary:
		return {
			"type": type,
			"tick": tick,
			"cell": cell,
			"direction": direction,
			"channel": channel,
			"reason": reason,
			"fixture_id": fixture_id,
			"from_cell": from_cell,
			"target_cell": target_cell,
			"accumulated_channels": accumulated_channels,
			"required_channels": required_channels,
		}


class TickTrace:
	extends RefCounted
	var tick: int = 0
	var events: Array[TraceEvent] = []

	func to_dictionary() -> Dictionary:
		var event_dicts: Array = []
		for event: TraceEvent in events:
			event_dicts.append(event.to_dictionary())
		return {"tick": tick, "events": event_dicts}


class FlowerRunState:
	extends RefCounted
	var id: String = ""
	var cell: Vector2i = Vector2i.ZERO
	var required_channels: int = Sg.CHANNEL_NONE
	var accumulated_channels: int = Sg.CHANNEL_NONE
	var bloomed: bool = false
	var bloom_tick: int = -1

	func to_dictionary() -> Dictionary:
		return {
			"id": id,
			"cell": cell,
			"required_channels": required_channels,
			"accumulated_channels": accumulated_channels,
			"bloomed": bloomed,
			"bloom_tick": bloom_tick,
		}


class RunResult:
	extends RefCounted
	var ticks_run: int = 0
	var stop_reason: String = ""
	var flowers: Array[FlowerRunState] = []
	var ticks: Array[TickTrace] = []

	func get_flower_state(flower_id: String) -> FlowerRunState:
		for state: FlowerRunState in flowers:
			if state.id == flower_id:
				return state
		return null

	func all_events() -> Array[TraceEvent]:
		var events: Array[TraceEvent] = []
		for tick_trace: TickTrace in ticks:
			events.append_array(tick_trace.events)
		return events

	func to_dictionary() -> Dictionary:
		var flower_dicts: Array = []
		for state: FlowerRunState in flowers:
			flower_dicts.append(state.to_dictionary())
		var tick_dicts: Array = []
		for tick_trace: TickTrace in ticks:
			tick_dicts.append(tick_trace.to_dictionary())
		return {
			"ticks_run": ticks_run,
			"stop_reason": stop_reason,
			"flowers": flower_dicts,
			"ticks": tick_dicts,
		}


class Pulse:
	extends RefCounted
	var target_cell: Vector2i = Vector2i.ZERO
	var direction: int = Sg.NO_DIRECTION
	var channel: int = Sg.CHANNEL_NONE
	var origin_cell: Vector2i = Vector2i.ZERO


class DelayedEmission:
	extends RefCounted
	var due_tick: int = 0
	var cell: Vector2i = Vector2i.ZERO
	var direction: int = Sg.NO_DIRECTION
	var channel: int = Sg.CHANNEL_NONE


class RunContext:
	extends RefCounted
	var width: int = 0
	var height: int = 0
	var tiles: Dictionary = {}
	var blocked: Dictionary = {}
	var source_cells: Dictionary = {}
	var flower_by_cell: Dictionary = {}
	var result: RunResult = null
	var pending_delays: Array[DelayedEmission] = []


static func run(board: Variant, max_ticks: int = DEFAULT_MAX_TICKS) -> RunResult:
	var result: RunResult = RunResult.new()
	if board == null:
		result.stop_reason = STOP_QUIESCENT
		return result
	var limit: int = clampi(max_ticks, MIN_MAX_TICKS, MAX_MAX_TICKS)
	var ctx: RunContext = RunContext.new()
	ctx.width = board.width
	ctx.height = board.height
	ctx.result = result
	for cell: Vector2i in board.get_tile_cells():
		ctx.tiles[cell] = board.get_tile(cell)
	for cell: Vector2i in board.get_blocked_cells():
		ctx.blocked[cell] = true
	var sources: Array = board.get_sources()
	for flower: Variant in board.get_flowers():
		ctx.flower_by_cell[flower.cell] = flower
		var state: FlowerRunState = FlowerRunState.new()
		state.id = flower.id
		state.cell = flower.cell
		state.required_channels = flower.required_channels
		result.flowers.append(state)
	for source: Variant in sources:
		ctx.source_cells[source.cell] = true
	result.stop_reason = STOP_MAX_TICKS
	var in_flight: Array[Pulse] = []
	for tick: int in range(1, limit + 1):
		result.ticks_run = tick
		var events: Array[TraceEvent] = []
		var next_pulses: Array[Pulse] = []
		if tick == 1:
			_emit_sources(sources, events, next_pulses)
		_emit_due_delays(ctx, tick, events, next_pulses)
		var arrivals: Dictionary = {}
		var open_gates: Dictionary = _find_open_gates(ctx, in_flight)
		_deliver_pulses(ctx, in_flight, tick, events, arrivals, open_gates)
		_process_arrivals(ctx, tick, arrivals, events, next_pulses)
		sort_events(events)
		var trace: TickTrace = TickTrace.new()
		trace.tick = tick
		trace.events = events
		result.ticks.append(trace)
		in_flight = _sorted_pulses(next_pulses)
		if in_flight.is_empty() and ctx.pending_delays.is_empty():
			result.stop_reason = STOP_QUIESCENT
			break
	return result


static func _emit_due_delays(
	ctx: RunContext, tick: int, events: Array[TraceEvent], next_pulses: Array[Pulse]
) -> void:
	var remaining: Array[DelayedEmission] = []
	for delayed: DelayedEmission in ctx.pending_delays:
		if delayed.due_tick != tick:
			remaining.append(delayed)
			continue
		var target: Vector2i = delayed.cell + Sg.direction_offset(delayed.direction)
		var event: TraceEvent = TraceEvent.new()
		event.type = EVENT_EMISSION
		event.tick = tick
		event.cell = delayed.cell
		event.direction = delayed.direction
		event.channel = delayed.channel
		event.from_cell = delayed.cell
		event.target_cell = target
		events.append(event)
		var pulse: Pulse = Pulse.new()
		pulse.target_cell = target
		pulse.direction = delayed.direction
		pulse.channel = delayed.channel
		pulse.origin_cell = delayed.cell
		next_pulses.append(pulse)
	ctx.pending_delays = remaining


static func _emit_sources(
	sources: Array, events: Array[TraceEvent], next_pulses: Array[Pulse]
) -> void:
	for source: Variant in sources:
		var sides: Array[int] = []
		sides.assign(source.sides)
		sides.sort()
		for side: int in sides:
			var target: Vector2i = source.cell + Sg.direction_offset(side)
			var event: TraceEvent = TraceEvent.new()
			event.type = EVENT_EMISSION
			event.tick = 1
			event.cell = source.cell
			event.direction = side
			event.channel = source.channel
			event.fixture_id = source.id
			event.from_cell = source.cell
			event.target_cell = target
			events.append(event)
			var pulse: Pulse = Pulse.new()
			pulse.target_cell = target
			pulse.direction = side
			pulse.channel = source.channel
			pulse.origin_cell = source.cell
			next_pulses.append(pulse)


static func _find_open_gates(ctx: RunContext, pulses: Array[Pulse]) -> Dictionary:
	var open_gates: Dictionary = {}
	for pulse: Pulse in pulses:
		var target: Vector2i = pulse.target_cell
		if not _is_in_bounds(target, ctx.width, ctx.height):
			continue
		if ctx.blocked.has(target) or ctx.flower_by_cell.has(target):
			continue
		if ctx.source_cells.has(target) or not ctx.tiles.has(target):
			continue
		var tile: Sg.TileState = ctx.tiles[target]
		if tile.tile_type != Sg.TileType.GATE:
			continue
		var arrival_side: int = Sg.opposite(pulse.direction)
		if arrival_side == Rules.control_port(tile.tile_type, tile.rotation):
			open_gates[target] = true
	return open_gates


static func _deliver_pulses(
	ctx: RunContext,
	pulses: Array[Pulse],
	tick: int,
	events: Array[TraceEvent],
	arrivals: Dictionary,
	open_gates: Dictionary
) -> void:
	for pulse: Pulse in pulses:
		var target: Vector2i = pulse.target_cell
		if not _is_in_bounds(target, ctx.width, ctx.height):
			events.append(_block_event(pulse, tick, BLOCK_EMPTY))
			continue
		if ctx.blocked.has(target):
			events.append(_block_event(pulse, tick, BLOCK_BLOCKED_CELL))
			continue
		if ctx.flower_by_cell.has(target):
			_apply_flower_arrival(ctx.flower_by_cell[target], ctx.result, pulse, tick, events)
			continue
		if ctx.source_cells.has(target):
			events.append(_block_event(pulse, tick, BLOCK_NO_PORT))
			continue
		if not ctx.tiles.has(target):
			events.append(_block_event(pulse, tick, BLOCK_EMPTY))
			continue
		var tile: Sg.TileState = ctx.tiles[target]
		if tile.tile_type == Sg.TileType.GATE:
			var gate_side: int = Sg.opposite(pulse.direction)
			if gate_side == Rules.control_port(tile.tile_type, tile.rotation):
				continue
			if not Rules.is_signal_port(tile.tile_type, tile.rotation, gate_side):
				events.append(_block_event(pulse, tick, BLOCK_NO_PORT))
				continue
			if not open_gates.has(target):
				events.append(_block_event(pulse, tick, BLOCK_GATE_CLOSED))
				continue
			_add_arrival(arrivals, target, gate_side, pulse.channel)
			continue
		if not _accepts_signal(tile, Sg.opposite(pulse.direction)):
			events.append(_block_event(pulse, tick, BLOCK_NO_PORT))
			continue
		if tile.tile_type == Sg.TileType.VALVE and not tile.valve_open:
			events.append(_block_event(pulse, tick, BLOCK_CLOSED_VALVE))
			continue
		if tile.tile_type == Sg.TileType.FILTER:
			var selected: int = tile.filter_channel
			var passed: int = pulse.channel & selected
			var blocked_channel: int = pulse.channel & (Sg.CHANNEL_ALL & ~selected)
			if blocked_channel != 0:
				var filtered_event: TraceEvent = _block_event(pulse, tick, BLOCK_FILTERED)
				filtered_event.channel = blocked_channel
				events.append(filtered_event)
			if passed == 0:
				continue
			_add_arrival(arrivals, target, Sg.opposite(pulse.direction), passed)
			continue
		_add_arrival(arrivals, target, Sg.opposite(pulse.direction), pulse.channel)


static func _add_arrival(
	arrivals: Dictionary, target: Vector2i, arrival_side: int, channel: int
) -> void:
	if not arrivals.has(target):
		arrivals[target] = {}
	var cell_arrivals: Dictionary = arrivals[target]
	var existing: int = cell_arrivals.get(arrival_side, Sg.CHANNEL_NONE)
	cell_arrivals[arrival_side] = existing | channel


static func _apply_flower_arrival(
	flower: Variant, result: RunResult, pulse: Pulse, tick: int, events: Array[TraceEvent]
) -> void:
	var state: FlowerRunState = result.get_flower_state(flower.id)
	var received: int = pulse.channel
	state.accumulated_channels |= received
	var reception: TraceEvent = TraceEvent.new()
	reception.type = EVENT_FLOWER_RECEPTION
	reception.tick = tick
	reception.cell = flower.cell
	reception.channel = received
	reception.fixture_id = flower.id
	reception.from_cell = pulse.origin_cell
	reception.target_cell = flower.cell
	reception.accumulated_channels = state.accumulated_channels
	reception.required_channels = flower.required_channels
	events.append(reception)
	if (
		not state.bloomed
		and (state.accumulated_channels & flower.required_channels) == flower.required_channels
	):
		state.bloomed = true
		state.bloom_tick = tick
		var bloom: TraceEvent = TraceEvent.new()
		bloom.type = EVENT_FLOWER_BLOOM
		bloom.tick = tick
		bloom.cell = flower.cell
		bloom.channel = state.accumulated_channels
		bloom.fixture_id = flower.id
		bloom.from_cell = flower.cell
		bloom.target_cell = flower.cell
		bloom.accumulated_channels = state.accumulated_channels
		bloom.required_channels = flower.required_channels
		events.append(bloom)


static func _process_arrivals(
	ctx: RunContext,
	tick: int,
	arrivals: Dictionary,
	events: Array[TraceEvent],
	next_pulses: Array[Pulse]
) -> void:
	var cells: Array[Vector2i] = []
	for cell: Vector2i in arrivals.keys():
		cells.append(cell)
	cells.sort_custom(_cell_less_than)
	for cell: Vector2i in cells:
		var tile: Sg.TileState = ctx.tiles[cell]
		var cell_arrivals: Dictionary = arrivals[cell]
		var sides: Array[int] = []
		for side: int in cell_arrivals.keys():
			sides.append(side)
		sides.sort()
		if tile.tile_type == Sg.TileType.DELAY:
			for side: int in sides:
				var delayed: DelayedEmission = DelayedEmission.new()
				delayed.due_tick = tick + 1
				delayed.cell = cell
				delayed.direction = Sg.opposite(side)
				delayed.channel = cell_arrivals[side]
				ctx.pending_delays.append(delayed)
			continue
		var outputs: Dictionary = {}
		for side: int in sides:
			var channel: int = cell_arrivals[side]
			var out_sides: Array[int] = _route_sides(tile, side)
			for out_side: int in out_sides:
				outputs[out_side] = outputs.get(out_side, Sg.CHANNEL_NONE) | channel
		var out_directions: Array[int] = []
		for direction: int in outputs.keys():
			out_directions.append(direction)
		out_directions.sort()
		for direction: int in out_directions:
			var channel: int = outputs[direction]
			var target: Vector2i = cell + Sg.direction_offset(direction)
			var event: TraceEvent = TraceEvent.new()
			event.type = EVENT_EMISSION
			event.tick = tick
			event.cell = cell
			event.direction = direction
			event.channel = channel
			event.from_cell = cell
			event.target_cell = target
			events.append(event)
			var pulse: Pulse = Pulse.new()
			pulse.target_cell = target
			pulse.direction = direction
			pulse.channel = channel
			pulse.origin_cell = cell
			next_pulses.append(pulse)


static func _route_sides(tile: Sg.TileState, arrival_side: int) -> Array[int]:
	var result: Array[int] = []
	if (
		tile.tile_type == Sg.TileType.BRIDGE
		or tile.tile_type == Sg.TileType.FILTER
		or tile.tile_type == Sg.TileType.GATE
	):
		result.append(Sg.opposite(arrival_side))
		return result
	for port: int in Rules.signal_ports(tile.tile_type, tile.rotation):
		if port != arrival_side:
			result.append(port)
	return result


static func _accepts_signal(tile: Sg.TileState, arrival_side: int) -> bool:
	if not ACCEPTED_TYPES.has(tile.tile_type):
		return false
	return Rules.is_signal_port(tile.tile_type, tile.rotation, arrival_side)


static func _block_event(pulse: Pulse, tick: int, reason: String) -> TraceEvent:
	var event: TraceEvent = TraceEvent.new()
	event.type = EVENT_BLOCK
	event.tick = tick
	event.cell = pulse.target_cell
	event.direction = pulse.direction
	event.channel = pulse.channel
	event.reason = reason
	event.from_cell = pulse.origin_cell
	event.target_cell = pulse.target_cell
	return event


static func sort_events(events: Array) -> void:
	events.sort_custom(event_less_than)


static func event_less_than(a: TraceEvent, b: TraceEvent) -> bool:
	var a_type: int = int(EVENT_TYPE_ORDER.get(a.type, 99))
	var b_type: int = int(EVENT_TYPE_ORDER.get(b.type, 99))
	var comparison: int = _compare_field(a_type, b_type)
	if comparison == 0:
		comparison = _compare_field(a.cell.y, b.cell.y)
	if comparison == 0:
		comparison = _compare_field(a.cell.x, b.cell.x)
	if comparison == 0:
		comparison = _compare_field(a.direction, b.direction)
	if comparison == 0:
		comparison = _compare_field(a.fixture_id, b.fixture_id)
	if comparison == 0:
		comparison = _compare_field(a.channel, b.channel)
	if comparison == 0:
		comparison = _compare_field(a.reason, b.reason)
	if comparison == 0:
		comparison = _compare_field(a.from_cell.y, b.from_cell.y)
	if comparison == 0:
		comparison = _compare_field(a.from_cell.x, b.from_cell.x)
	if comparison == 0:
		comparison = _compare_field(a.target_cell.y, b.target_cell.y)
	if comparison == 0:
		comparison = _compare_field(a.target_cell.x, b.target_cell.x)
	if comparison == 0:
		comparison = _compare_field(a.tick, b.tick)
	return comparison < 0


static func _compare_field(a: Variant, b: Variant) -> int:
	return -1 if a < b else 1 if a > b else 0


static func _sorted_pulses(pulses: Array[Pulse]) -> Array[Pulse]:
	var sorted: Array[Pulse] = []
	sorted.assign(pulses)
	sorted.sort_custom(_pulse_less_than)
	return sorted


static func _pulse_less_than(a: Pulse, b: Pulse) -> bool:
	if a.target_cell.y != b.target_cell.y:
		return a.target_cell.y < b.target_cell.y
	if a.target_cell.x != b.target_cell.x:
		return a.target_cell.x < b.target_cell.x
	if a.direction != b.direction:
		return a.direction < b.direction
	if a.channel != b.channel:
		return a.channel < b.channel
	if a.origin_cell.y != b.origin_cell.y:
		return a.origin_cell.y < b.origin_cell.y
	return a.origin_cell.x < b.origin_cell.x


static func _cell_less_than(a: Vector2i, b: Vector2i) -> bool:
	if a.y != b.y:
		return a.y < b.y
	return a.x < b.x


static func _is_in_bounds(cell: Vector2i, width: int, height: int) -> bool:
	return cell.x >= 0 and cell.x < width and cell.y >= 0 and cell.y < height
