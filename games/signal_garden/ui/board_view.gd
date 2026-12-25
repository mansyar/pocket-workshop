# gdlint: disable=max-public-methods
# Public view facade: art/geometry API, state setters, and snapshot accessors feed scene/tests.
class_name SgBoardView
extends Control

## Custom-drawn Signal Garden board and trace playback presentation (Phase 3).
## Reads board state and trace events; never simulates or mutates the board.
## Geometry/art mapping lives in board_view_art.gd, drawing in board_view_painter.gd,
## and render snapshot assembly in board_view_snapshot.gd.

signal cell_clicked(cell: Vector2i)

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Rules := preload("res://games/signal_garden/core/tile_rules.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")
const BoardArt := preload("res://games/signal_garden/ui/board_view_art.gd")
const BoardPainter := preload("res://games/signal_garden/ui/board_view_painter.gd")
const BoardSnapshot := preload("res://games/signal_garden/ui/board_view_snapshot.gd")

const VIEW_SIZE: Vector2 = BoardArt.VIEW_SIZE
const FRAME_MARGIN: float = BoardArt.FRAME_MARGIN
const FRAME_SLICE_MARGIN: float = BoardArt.FRAME_SLICE_MARGIN
const PREFERRED_CELL: int = BoardArt.PREFERRED_CELL
const MAX_INTEGER_SCALE: int = BoardArt.MAX_INTEGER_SCALE
const HIT_SNAP_PADDING: float = BoardArt.HIT_SNAP_PADDING
const MIN_DIMENSION: int = BoardArt.MIN_DIMENSION
const MAX_DIMENSION: int = BoardArt.MAX_DIMENSION

const ART_SG: String = BoardArt.ART_SG
const ART_UI: String = BoardArt.ART_UI
const BOARD_FRAME_PATH: String = BoardArt.BOARD_FRAME_PATH
const SANDBOX_FRAME_PATH: String = BoardArt.SANDBOX_FRAME_PATH
const FLOWER_BASE_PATH: String = BoardArt.FLOWER_BASE_PATH
const FLOWER_REQUIRED_PATH: String = BoardArt.FLOWER_REQUIRED_PATH
const FLOWER_ACCUMULATED_PATH: String = BoardArt.FLOWER_ACCUMULATED_PATH
const FLOWER_BLOOMED_PATH: String = BoardArt.FLOWER_BLOOMED_PATH
const FLOWER_FLOURISH_PATH: String = BoardArt.FLOWER_FLOURISH_PATH
const PULSE_WATER_PATH: String = BoardArt.PULSE_WATER_PATH
const PULSE_LIGHT_PATH: String = BoardArt.PULSE_LIGHT_PATH
const BLOCKED_PUFF_PATH: String = BoardArt.BLOCKED_PUFF_PATH
const BLOOM_GLOW_PATH: String = BoardArt.BLOOM_GLOW_PATH
const LOCKED_MARKER_PATH: String = BoardArt.LOCKED_MARKER_PATH
const BLOCKED_CELL_PATH: String = BoardArt.BLOCKED_CELL_PATH
const SOURCE_WATER_PATH: String = BoardArt.SOURCE_WATER_PATH
const SOURCE_LIGHT_PATH: String = BoardArt.SOURCE_LIGHT_PATH

const FRAME_SIZE: int = BoardArt.FRAME_SIZE
const CUE_FONT_SIZE: int = BoardArt.CUE_FONT_SIZE
const CUE_ICON_SIZE: float = BoardArt.CUE_ICON_SIZE
const CUE_PADDING: float = BoardArt.CUE_PADDING
const CUE_BADGE_HEIGHT: float = BoardArt.CUE_BADGE_HEIGHT
const CUE_INSET: float = BoardArt.CUE_INSET
const CUE_GAP: float = BoardArt.CUE_GAP

const KEY_BLOCK_EMPTY: String = BoardArt.KEY_BLOCK_EMPTY
const KEY_BLOCK_BLOCKED_CELL: String = BoardArt.KEY_BLOCK_BLOCKED_CELL
const KEY_BLOCK_NO_PORT: String = BoardArt.KEY_BLOCK_NO_PORT
const KEY_BLOCK_CLOSED_VALVE: String = BoardArt.KEY_BLOCK_CLOSED_VALVE
const KEY_BLOCK_FILTERED: String = BoardArt.KEY_BLOCK_FILTERED
const KEY_BLOCK_GATE_CLOSED: String = BoardArt.KEY_BLOCK_GATE_CLOSED

const PULSE_DURATION: float = BoardArt.PULSE_DURATION
const BLOCK_DURATION: float = BoardArt.BLOCK_DURATION
const NUDGE_DURATION: float = BoardArt.NUDGE_DURATION
const FLOURISH_FRAME_DURATIONS_MS: Array[int] = BoardArt.FLOURISH_FRAME_DURATIONS_MS
const FLOURISH_FRAMES: int = BoardArt.FLOURISH_FRAMES
const GLOW_FRAME_DURATION: float = BoardArt.GLOW_FRAME_DURATION
const GLOW_FRAMES: int = BoardArt.GLOW_FRAMES


class PulseVisual:
	extends RefCounted
	var from_cell: Vector2i = Vector2i.ZERO
	var target_cell: Vector2i = Vector2i.ZERO
	var channel: int = Sg.CHANNEL_WATER
	var direction: int = Sg.NO_DIRECTION
	var progress: float = 0.0
	var static_marker: bool = false


class BlockVisual:
	extends RefCounted
	var cell: Vector2i = Vector2i.ZERO
	var from_cell: Vector2i = Vector2i.ZERO
	var reason: String = ""
	var channel: int = Sg.CHANNEL_WATER
	var elapsed: float = 0.0
	var duration: float = BLOCK_DURATION
	var static_marker: bool = false


class FlourishVisual:
	extends RefCounted
	var cell: Vector2i = Vector2i.ZERO
	var elapsed: float = 0.0
	var frame_durations_ms: Array[int] = FLOURISH_FRAME_DURATIONS_MS
	var frame_count: int = FLOURISH_FRAMES
	var done: bool = false


class SignalCue:
	extends RefCounted
	var cell: Vector2i = Vector2i.ZERO
	var kind: String = "target"
	var text_key: String = ""
	var channel: int = Sg.CHANNEL_NONE
	var icon_path: String = ""
	var frame: int = 0


class NudgeVisual:
	extends RefCounted
	var active: bool = false
	var cell: Vector2i = Vector2i(-1, -1)
	var elapsed: float = 0.0
	var duration: float = NUDGE_DURATION
	var static_marker: bool = false


var is_sandbox: bool = false:
	set(value):
		is_sandbox = value
		queue_redraw()

var _board: BoardState = null
var _grid_size: Vector2i = Vector2i(7, 7)
var _selected_cell: Vector2i = Vector2i(-1, -1)
var _has_selection: bool = false
var _tray_tile: int = Sg.NO_TILE_TYPE
var _editing_enabled: bool = true
var _reduced_motion: bool = false
var _signal_labels: bool = false
var _animation_paused: bool = false

var _accumulated_by_cell: Dictionary = {}
var _bloomed_by_cell: Dictionary = {}
var _active_gates: Dictionary = {}
var _static_bloom_highlights: Dictionary = {}
var _pulses: Array[PulseVisual] = []
var _blocks: Array[BlockVisual] = []
var _flourishes: Dictionary = {}
var _cues: Array[SignalCue] = []
var _nudge: NudgeVisual = NudgeVisual.new()


func _init() -> void:
	custom_minimum_size = Vector2.ZERO
	size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true


# ---------------------------------------------------------------------------
# ---------------------------------------------------------------------------


static func compute_layout(
	grid_size: Vector2i,
	view_size: Vector2 = VIEW_SIZE,
	frame_margin: float = FRAME_MARGIN,
	preferred_cell: int = PREFERRED_CELL,
	max_integer_scale: int = MAX_INTEGER_SCALE
) -> Dictionary:
	return BoardArt.compute_layout(
		grid_size, view_size, frame_margin, preferred_cell, max_integer_scale
	)


static func board_frame_path(sandbox: bool) -> String:
	return BoardPainter.board_frame_path(sandbox)


static func pulse_draw_rect(center: Vector2, layout: Dictionary) -> Rect2:
	return BoardPainter.pulse_draw_rect(center, layout)


static func locked_marker_rect(cell_rect_val: Rect2) -> Rect2:
	return BoardPainter.locked_marker_rect(cell_rect_val)


static func flourish_total_duration(
	durations_ms: Array[int] = FLOURISH_FRAME_DURATIONS_MS
) -> float:
	return BoardArt.flourish_total_duration(durations_ms)


static func flourish_frame_for_elapsed(
	elapsed: float, durations_ms: Array[int] = FLOURISH_FRAME_DURATIONS_MS
) -> int:
	return BoardArt.flourish_frame_for_elapsed(elapsed, durations_ms)


static func cell_rect(cell: Vector2i, layout: Dictionary) -> Rect2:
	return BoardArt.cell_rect(cell, layout)


static func cell_center(cell: Vector2i, layout: Dictionary) -> Vector2:
	return BoardArt.cell_center(cell, layout)


static func hit_cell(
	local_pos: Vector2,
	grid_size: Vector2i,
	view_size: Vector2 = VIEW_SIZE,
	snap_padding: float = HIT_SNAP_PADDING
) -> Vector2i:
	return BoardArt.hit_cell(local_pos, grid_size, view_size, snap_padding)


static func clockwise_rotation(rotation: int) -> int:
	return BoardArt.clockwise_rotation(rotation)


static func rotation_radians(rotation: int) -> float:
	return BoardArt.rotation_radians(rotation)


static func tile_texture_path(tile_type: int) -> String:
	return BoardArt.tile_texture_path(tile_type)


static func tile_uses_sheet(tile_type: int) -> bool:
	return BoardArt._tile_uses_sheet(tile_type)


static func tile_frame_index(tile_type: int, state: Sg.TileState, gate_active: bool = false) -> int:
	return BoardArt.tile_frame_index(tile_type, state, gate_active)


static func tile_art_info(
	tile_type: int, state: Sg.TileState = null, gate_active: bool = false
) -> Dictionary:
	return BoardArt.tile_art_info(tile_type, state, gate_active)


static func flower_mask_frame(channel_mask: int) -> int:
	return BoardArt.flower_mask_frame(channel_mask)


static func flower_required_frame(required_channels: int) -> int:
	return BoardArt._flower_required_frame(required_channels)


static func flower_accumulated_frame(accumulated_channels: int) -> int:
	return BoardArt._flower_accumulated_frame(accumulated_channels)


static func flower_art_info(
	required_channels: int, accumulated_channels: int, bloomed: bool, flourish_frame: int = -1
) -> Dictionary:
	return BoardArt.flower_art_info(
		required_channels, accumulated_channels, bloomed, flourish_frame
	)


static func pulse_sheet_path(channel: int) -> String:
	return BoardArt.pulse_sheet_path(channel)


static func block_reason_label_key(reason: String) -> String:
	return BoardArt.block_reason_label_key(reason)


static func block_reason_icon_path(reason: String) -> String:
	return BoardArt.block_reason_icon_path(reason)


static func block_reason_icon_frame(reason: String, channel: int = Sg.CHANNEL_WATER) -> int:
	return BoardArt.block_reason_icon_frame(reason, channel)


static func signal_icon_for_channel(channel: int) -> String:
	return BoardArt.signal_icon_for_channel(channel)


static func source_texture_path(channel: int) -> String:
	return BoardArt.source_texture_path(channel)


static func side_marker_color(channel: int) -> Color:
	return BoardArt.side_marker_color(channel)


# ---------------------------------------------------------------------------
# State setters
# ---------------------------------------------------------------------------


func set_board(board: BoardState) -> void:
	_board = board
	if board != null:
		_grid_size = Vector2i(board.width, board.height)
	queue_redraw()


func set_selection(cell: Vector2i, selected: bool) -> void:
	_has_selection = selected
	_selected_cell = cell if selected else Vector2i(-1, -1)
	queue_redraw()


func set_tray_tile(tile_type: int) -> void:
	_tray_tile = tile_type
	queue_redraw()


func set_editing_enabled(enabled: bool) -> void:
	_editing_enabled = enabled
	queue_redraw()


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	queue_redraw()


func set_signal_labels(enabled: bool) -> void:
	_signal_labels = enabled
	queue_redraw()


func set_animation_paused(paused: bool) -> void:
	_animation_paused = paused


func set_sandbox(enabled: bool) -> void:
	is_sandbox = enabled


func clear_transient() -> void:
	_pulses.clear()
	_blocks.clear()
	_flourishes.clear()
	_cues.clear()
	_accumulated_by_cell.clear()
	_bloomed_by_cell.clear()
	_active_gates.clear()
	_static_bloom_highlights.clear()
	_nudge = NudgeVisual.new()
	queue_redraw()


func play_invalid_nudge(cell: Vector2i) -> void:
	var target: Vector2i = cell
	if target.x < 0 or target.y < 0:
		# A gentle board-frame nudge when no cell was involved.
		target = Vector2i(-1, -1)
	_nudge = NudgeVisual.new()
	_nudge.active = true
	_nudge.cell = target
	_nudge.elapsed = 0.0
	_nudge.static_marker = _reduced_motion
	queue_redraw()


func clear_nudge() -> void:
	_nudge = NudgeVisual.new()
	queue_redraw()


func apply_tick_events(events: Array) -> void:
	_active_gates.clear()
	if events.is_empty():
		queue_redraw()
		return
	if _reduced_motion:
		# Reduced Motion shows one discrete tick at a time without moving layers.
		_pulses.clear()
		_blocks.clear()
		_flourishes.clear()
	for raw: Variant in events:
		if not (raw is Sim.TraceEvent):
			continue
		var event: Sim.TraceEvent = raw as Sim.TraceEvent
		match event.type:
			Sim.EVENT_EMISSION:
				_apply_emission_event(event)
			Sim.EVENT_BLOCK:
				_apply_block_event(event)
			Sim.EVENT_FLOWER_RECEPTION:
				_apply_reception_event(event)
			Sim.EVENT_FLOWER_BLOOM:
				_apply_bloom_event(event)
	queue_redraw()


func apply_run_result(result: Sim.RunResult) -> void:
	if result == null:
		queue_redraw()
		return
	_accumulated_by_cell.clear()
	_bloomed_by_cell.clear()
	_static_bloom_highlights.clear()
	_flourishes.clear()
	for flower: Sim.FlowerRunState in result.flowers:
		_accumulated_by_cell[flower.cell] = flower.accumulated_channels
		_bloomed_by_cell[flower.cell] = flower.bloomed
		if flower.bloomed:
			_static_bloom_highlights[flower.cell] = true
	queue_redraw()


func settle_run_result(result: Sim.RunResult) -> void:
	_pulses.clear()
	_blocks.clear()
	_flourishes.clear()
	_cues.clear()
	_nudge = NudgeVisual.new()
	if result == null:
		queue_redraw()
		return
	_accumulated_by_cell.clear()
	_bloomed_by_cell.clear()
	_static_bloom_highlights.clear()
	for flower: Sim.FlowerRunState in result.flowers:
		_accumulated_by_cell[flower.cell] = flower.accumulated_channels
		_bloomed_by_cell[flower.cell] = flower.bloomed
		if flower.bloomed:
			_static_bloom_highlights[flower.cell] = true
	queue_redraw()


func advance_visual_time(delta: float) -> void:
	var changed: bool = false
	if _nudge.active and not _nudge.static_marker:
		_nudge.elapsed += delta
		if _nudge.elapsed >= _nudge.duration:
			_nudge = NudgeVisual.new()
		changed = true
	if _reduced_motion:
		if changed:
			queue_redraw()
		return
	var remaining_pulses: Array[PulseVisual] = []
	for pulse: PulseVisual in _pulses:
		pulse.progress += delta / PULSE_DURATION
		if pulse.progress < 1.0:
			remaining_pulses.append(pulse)
		changed = true
	_pulses = remaining_pulses
	var remaining_blocks: Array[BlockVisual] = []
	for block: BlockVisual in _blocks:
		block.elapsed += delta
		if block.elapsed < block.duration:
			remaining_blocks.append(block)
		changed = true
	_blocks = remaining_blocks
	for cell: Vector2i in _flourishes.keys():
		var flourish: FlourishVisual = _flourishes[cell]
		flourish.elapsed += delta
		var total_duration: float = BoardArt.flourish_total_duration(flourish.frame_durations_ms)
		if flourish.elapsed + BoardArt.FLOURISH_TIME_EPSILON_MS * 0.001 >= total_duration:
			flourish.done = true
			_flourishes.erase(cell)
			_bloomed_by_cell[cell] = true
		changed = true
	if changed:
		queue_redraw()


func _process(delta: float) -> void:
	if _animation_paused:
		return
	advance_visual_time(delta)


func _apply_emission_event(event: Sim.TraceEvent) -> void:
	var pulse: PulseVisual = PulseVisual.new()
	pulse.from_cell = event.from_cell
	pulse.target_cell = event.target_cell
	pulse.channel = event.channel
	pulse.direction = event.direction
	pulse.static_marker = _reduced_motion
	pulse.progress = 1.0 if _reduced_motion else 0.0
	_pulses.append(pulse)
	_update_gate_from_emission(event)
	if _signal_labels:
		_add_emission_cue(event)


func _apply_block_event(event: Sim.TraceEvent) -> void:
	var block: BlockVisual = BlockVisual.new()
	block.cell = event.target_cell
	block.from_cell = event.from_cell
	block.reason = event.reason
	block.channel = event.channel
	block.static_marker = _reduced_motion
	block.elapsed = 0.0
	_blocks.append(block)
	if _signal_labels:
		var cue: SignalCue = SignalCue.new()
		cue.cell = event.target_cell
		cue.kind = "block"
		cue.text_key = block_reason_label_key(event.reason)
		cue.channel = event.channel
		cue.icon_path = block_reason_icon_path(event.reason)
		cue.frame = block_reason_icon_frame(event.reason, event.channel)
		_cues.append(cue)


func _apply_reception_event(event: Sim.TraceEvent) -> void:
	_accumulated_by_cell[event.cell] = event.accumulated_channels
	if _signal_labels:
		var cue: SignalCue = SignalCue.new()
		cue.cell = event.cell
		cue.kind = "target"
		cue.text_key = SgPlayController.channel_label_key(event.channel)
		cue.channel = event.channel
		cue.icon_path = signal_icon_for_channel(event.channel)
		_cues.append(cue)


func _apply_bloom_event(event: Sim.TraceEvent) -> void:
	_accumulated_by_cell[event.cell] = event.accumulated_channels
	_bloomed_by_cell[event.cell] = true
	if _reduced_motion:
		_static_bloom_highlights[event.cell] = true
		if _signal_labels:
			var reduced_cue: SignalCue = SignalCue.new()
			reduced_cue.cell = event.cell
			reduced_cue.kind = "target"
			reduced_cue.text_key = SgPlayController.channel_label_key(event.channel)
			reduced_cue.channel = event.channel
			reduced_cue.icon_path = signal_icon_for_channel(event.channel)
			_cues.append(reduced_cue)
		return
	var flourish: FlourishVisual = FlourishVisual.new()
	flourish.cell = event.cell
	_flourishes[event.cell] = flourish


func _update_gate_from_emission(event: Sim.TraceEvent) -> void:
	if _board == null or not _board.has_tile(event.target_cell):
		return
	var tile: Sg.TileState = _board.get_tile(event.target_cell)
	if tile == null or tile.tile_type != Sg.TileType.GATE:
		return
	var control_side: int = Rules.control_port(tile.tile_type, tile.rotation)
	var arrival_side: int = Sg.opposite(event.direction)
	if arrival_side == control_side:
		_active_gates[event.target_cell] = true


func _add_emission_cue(event: Sim.TraceEvent) -> void:
	if _board == null:
		return
	if _board.is_fixture(event.from_cell):
		var source_cue: SignalCue = SignalCue.new()
		source_cue.cell = event.from_cell
		source_cue.kind = "source"
		source_cue.text_key = SgPlayController.channel_label_key(event.channel)
		source_cue.channel = event.channel
		source_cue.icon_path = signal_icon_for_channel(event.channel)
		_cues.append(source_cue)
	if _board.is_in_bounds(event.target_cell):
		var target_cue: SignalCue = SignalCue.new()
		target_cue.cell = event.target_cell
		target_cue.kind = "target"
		target_cue.text_key = SgPlayController.channel_label_key(event.channel)
		target_cue.channel = event.channel
		target_cue.icon_path = signal_icon_for_channel(event.channel)
		_cues.append(target_cue)


# ---------------------------------------------------------------------------
# Input (left mouse / single touch only)
# ---------------------------------------------------------------------------


func _gui_input(event: InputEvent) -> void:
	var local: Vector2 = Vector2(-1.0, -1.0)
	var accepted: bool = false
	if event is InputEventMouseButton:
		var mouse: InputEventMouseButton = event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			local = mouse.position
			accepted = true
	elif event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed and touch.index == 0:
			local = touch.position
			accepted = true
	if not accepted:
		return
	var cell: Vector2i = hit_cell(local, _grid_size, size)
	if cell.x < 0 or cell.y < 0:
		return
	accept_event()
	cell_clicked.emit(cell)


# ---------------------------------------------------------------------------
# Presentation delegation and state helpers
# ---------------------------------------------------------------------------


func _draw() -> void:
	BoardPainter.draw(self)


func _glow_frame_for(elapsed: float) -> int:
	if _reduced_motion:
		return -1
	return clampi(int(floor(elapsed / GLOW_FRAME_DURATION)), 0, GLOW_FRAMES - 1)


func _allowed_cells() -> Array[Vector2i]:
	var allowed: Array[Vector2i] = []
	if _board == null or _tray_tile == Sg.NO_TILE_TYPE or not _editing_enabled:
		return allowed
	if not _board.is_tile_type_allowed(_tray_tile):
		return allowed
	for y: int in range(_board.height):
		for x: int in range(_board.width):
			var cell: Vector2i = Vector2i(x, y)
			if _board.is_blocked(cell) or _board.is_fixture(cell) or _board.has_tile(cell):
				continue
			allowed.append(cell)
	return allowed


func _disabled_cells() -> Array[Vector2i]:
	var disabled: Array[Vector2i] = []
	if _board == null:
		return disabled
	for y: int in range(_board.height):
		for x: int in range(_board.width):
			var cell: Vector2i = Vector2i(x, y)
			if _board.is_blocked(cell) or _board.is_fixture(cell):
				disabled.append(cell)
				continue
			var tile: Sg.TileState = _board.get_tile(cell)
			if tile != null and tile.locked:
				disabled.append(cell)
	return disabled


func _nudge_offset() -> Vector2:
	if not _nudge.active or _nudge.static_marker:
		return Vector2.ZERO
	var t: float = _nudge.elapsed / maxf(_nudge.duration, 0.001)
	var amplitude: float = 3.0
	return Vector2(sin(t * TAU * 2.0) * amplitude, 0.0)


# ---------------------------------------------------------------------------
# Testable state snapshot
# ---------------------------------------------------------------------------


func get_render_snapshot() -> Dictionary:
	return BoardSnapshot.build(self)


func get_signal_cue_badges() -> Array[Dictionary]:
	if _board == null:
		return []
	return BoardPainter.cue_badge_layout(self, compute_layout(_grid_size, size))


func has_transient() -> bool:
	return (
		not _pulses.is_empty()
		or not _blocks.is_empty()
		or not _flourishes.is_empty()
		or not _cues.is_empty()
		or _nudge.active
		or not _accumulated_by_cell.is_empty()
		or not _bloomed_by_cell.is_empty()
		or not _active_gates.is_empty()
		or not _static_bloom_highlights.is_empty()
	)


func get_pulses() -> Array[PulseVisual]:
	return _pulses.duplicate()


func get_blocks() -> Array[BlockVisual]:
	return _blocks.duplicate()


func get_signal_cues() -> Array[SignalCue]:
	return _cues.duplicate()


func get_nudge_cell() -> Vector2i:
	return _nudge.cell if _nudge.active else Vector2i(-1, -1)


func get_flourish_frame(cell: Vector2i) -> int:
	if not _flourishes.has(cell):
		return -1
	var flourish: FlourishVisual = _flourishes[cell]
	return BoardArt.flourish_frame_for_elapsed(flourish.elapsed, flourish.frame_durations_ms)


func has_flourish(cell: Vector2i) -> bool:
	return _flourishes.has(cell)
