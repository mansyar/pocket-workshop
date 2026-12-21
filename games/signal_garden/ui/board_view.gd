# gdlint: disable=max-public-methods,max-returns,max-file-lines
class_name SgBoardView
extends Control

## Custom-drawn Signal Garden board and trace playback presentation (Phase 3).
## Reads board state and trace events; never simulates or mutates the board.

signal cell_clicked(cell: Vector2i)

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Rules := preload("res://games/signal_garden/core/tile_rules.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")

const VIEW_SIZE: Vector2 = Vector2(208.0, 208.0)
const FRAME_MARGIN: float = 4.0
const PREFERRED_CELL: int = 32
const HIT_SNAP_PADDING: float = 8.0
const MIN_DIMENSION: int = 1
const MAX_DIMENSION: int = 12

const ART_SG: String = "res://assets/art/sg/"
const ART_UI: String = "res://assets/art/ui/"
const FLOWER_BASE_PATH: String = ART_SG + "sg_flower_base.png"
const FLOWER_REQUIRED_PATH: String = ART_SG + "sg_flower_required.sheet.png"
const FLOWER_ACCUMULATED_PATH: String = ART_SG + "sg_flower_accumulated.sheet.png"
const FLOWER_BLOOMED_PATH: String = ART_SG + "sg_flower_bloomed.png"
const FLOWER_FLOURISH_PATH: String = ART_SG + "sg_flower_bloom_flourish.sheet.png"
const PULSE_WATER_PATH: String = ART_SG + "sg_pulse_water.sheet.png"
const PULSE_LIGHT_PATH: String = ART_SG + "sg_pulse_light.sheet.png"
const BLOCKED_PUFF_PATH: String = ART_SG + "sg_blocked_puff.sheet.png"
const BLOOM_GLOW_PATH: String = ART_SG + "sg_bloom_glow.sheet.png"
const LOCKED_MARKER_PATH: String = ART_SG + "sg_locked_marker.png"
const BLOCKED_CELL_PATH: String = ART_SG + "sg_blocked_cell.png"
const SOURCE_WATER_PATH: String = ART_SG + "sg_source_water.png"
const SOURCE_LIGHT_PATH: String = ART_SG + "sg_source_light.png"

const TILE_STATIC_PATHS: Dictionary = {
	Sg.TileType.STRAIGHT: ART_SG + "sg_tile_straight.png",
	Sg.TileType.ELBOW: ART_SG + "sg_tile_elbow.png",
	Sg.TileType.SPLITTER: ART_SG + "sg_tile_splitter.png",
	Sg.TileType.BRIDGE: ART_SG + "sg_tile_bridge.png",
	Sg.TileType.DELAY: ART_SG + "sg_tile_delay.png",
}

const TILE_SHEET_PATHS: Dictionary = {
	Sg.TileType.VALVE: ART_SG + "sg_tile_valve.sheet.png",
	Sg.TileType.FILTER: ART_SG + "sg_tile_filter.sheet.png",
	Sg.TileType.GATE: ART_SG + "sg_tile_gate.sheet.png",
}

const TILE_FRAME_COUNTS: Dictionary = {
	Sg.TileType.VALVE: 2,
	Sg.TileType.FILTER: 2,
	Sg.TileType.GATE: 2,
}

const FRAME_SIZE: int = 32
const CUE_FONT_SIZE: int = 16
const CUE_ICON_SIZE: float = 16.0
const CUE_PADDING: float = 4.0
const CUE_BADGE_HEIGHT: float = 24.0
const CUE_INSET: float = 2.0
const CUE_GAP: float = 2.0

const KEY_BLOCK_EMPTY: String = "SG_BLOCK_EMPTY"
const KEY_BLOCK_BLOCKED_CELL: String = "SG_BLOCK_BLOCKED_CELL"
const KEY_BLOCK_NO_PORT: String = "SG_BLOCK_NO_PORT"
const KEY_BLOCK_CLOSED_VALVE: String = "SG_BLOCK_CLOSED_VALVE"
const KEY_BLOCK_FILTERED: String = "SG_BLOCK_FILTERED"
const KEY_BLOCK_GATE_CLOSED: String = "SG_BLOCK_GATE_CLOSED"

const BLOCK_REASON_KEYS: Dictionary = {
	Sim.BLOCK_EMPTY: KEY_BLOCK_EMPTY,
	Sim.BLOCK_BLOCKED_CELL: KEY_BLOCK_BLOCKED_CELL,
	Sim.BLOCK_NO_PORT: KEY_BLOCK_NO_PORT,
	Sim.BLOCK_CLOSED_VALVE: KEY_BLOCK_CLOSED_VALVE,
	Sim.BLOCK_FILTERED: KEY_BLOCK_FILTERED,
	Sim.BLOCK_GATE_CLOSED: KEY_BLOCK_GATE_CLOSED,
}

const BLOCK_REASON_ICON_PATHS: Dictionary = {
	Sim.BLOCK_EMPTY: ART_UI + "ui_icon_hint.png",
	Sim.BLOCK_BLOCKED_CELL: BLOCKED_CELL_PATH,
	Sim.BLOCK_NO_PORT: ART_UI + "ui_icon_remove.png",
	Sim.BLOCK_CLOSED_VALVE: ART_SG + "sg_tile_valve.sheet.png",
	Sim.BLOCK_FILTERED: ART_SG + "sg_tile_filter.sheet.png",
	Sim.BLOCK_GATE_CLOSED: ART_SG + "sg_tile_gate.sheet.png",
}

const PULSE_DURATION: float = 0.22
const BLOCK_DURATION: float = 0.34
const NUDGE_DURATION: float = 0.28
const FLOURISH_FRAME_DURATION: float = 0.16
const FLOURISH_FRAMES: int = 5
const GLOW_FRAME_DURATION: float = 0.16
const GLOW_FRAMES: int = 4

const TX_FLOWER_BASE: Texture2D = preload("res://assets/art/sg/sg_flower_base.png")
const TX_FLOWER_REQUIRED: Texture2D = preload("res://assets/art/sg/sg_flower_required.sheet.png")
const TX_FLOWER_ACCUMULATED: Texture2D = preload(
	"res://assets/art/sg/sg_flower_accumulated.sheet.png"
)
const TX_FLOWER_BLOOMED: Texture2D = preload("res://assets/art/sg/sg_flower_bloomed.png")
const TX_FLOWER_FLOURISH: Texture2D = preload(
	"res://assets/art/sg/sg_flower_bloom_flourish.sheet.png"
)
const TX_PULSE_WATER: Texture2D = preload("res://assets/art/sg/sg_pulse_water.sheet.png")
const TX_PULSE_LIGHT: Texture2D = preload("res://assets/art/sg/sg_pulse_light.sheet.png")
const TX_BLOCKED_PUFF: Texture2D = preload("res://assets/art/sg/sg_blocked_puff.sheet.png")
const TX_BLOOM_GLOW: Texture2D = preload("res://assets/art/sg/sg_bloom_glow.sheet.png")
const TX_LOCKED_MARKER: Texture2D = preload("res://assets/art/sg/sg_locked_marker.png")
const TX_BLOCKED_CELL: Texture2D = preload("res://assets/art/sg/sg_blocked_cell.png")
const TX_SOURCE_WATER: Texture2D = preload("res://assets/art/sg/sg_source_water.png")
const TX_SOURCE_LIGHT: Texture2D = preload("res://assets/art/sg/sg_source_light.png")
const TX_STRAIGHT: Texture2D = preload("res://assets/art/sg/sg_tile_straight.png")
const TX_ELBOW: Texture2D = preload("res://assets/art/sg/sg_tile_elbow.png")
const TX_SPLITTER: Texture2D = preload("res://assets/art/sg/sg_tile_splitter.png")
const TX_BRIDGE: Texture2D = preload("res://assets/art/sg/sg_tile_bridge.png")
const TX_DELAY: Texture2D = preload("res://assets/art/sg/sg_tile_delay.png")
const TX_VALVE: Texture2D = preload("res://assets/art/sg/sg_tile_valve.sheet.png")
const TX_FILTER: Texture2D = preload("res://assets/art/sg/sg_tile_filter.sheet.png")
const TX_GATE: Texture2D = preload("res://assets/art/sg/sg_tile_gate.sheet.png")
const TX_ICON_HINT: Texture2D = preload("res://assets/art/ui/ui_icon_hint.png")
const TX_ICON_REMOVE: Texture2D = preload("res://assets/art/ui/ui_icon_remove.png")
const TX_ICON_WATER: Texture2D = preload("res://assets/art/ui/ui_icon_water.png")
const TX_ICON_LIGHT: Texture2D = preload("res://assets/art/ui/ui_icon_light.png")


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
	var frame_duration: float = FLOURISH_FRAME_DURATION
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
	custom_minimum_size = VIEW_SIZE
	size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true


# ---------------------------------------------------------------------------
# Pure geometry and art mapping helpers (testable without drawing)
# ---------------------------------------------------------------------------


static func compute_layout(
	grid_size: Vector2i,
	view_size: Vector2 = VIEW_SIZE,
	frame_margin: float = FRAME_MARGIN,
	preferred_cell: int = PREFERRED_CELL
) -> Dictionary:
	var cols: int = clampi(grid_size.x, MIN_DIMENSION, MAX_DIMENSION)
	var rows: int = clampi(grid_size.y, MIN_DIMENSION, MAX_DIMENSION)
	var safe_view: Vector2 = Vector2(maxf(view_size.x, 1.0), maxf(view_size.y, 1.0))
	var inner: Vector2 = safe_view - Vector2(frame_margin * 2.0, frame_margin * 2.0)
	inner.x = maxf(inner.x, 1.0)
	inner.y = maxf(inner.y, 1.0)
	var fit_x: int = int(floor(inner.x / float(cols)))
	var fit_y: int = int(floor(inner.y / float(rows)))
	var cell_size: int = maxi(1, mini(preferred_cell, mini(fit_x, fit_y)))
	var grid_px: Vector2 = Vector2(cols * cell_size, rows * cell_size)
	var origin: Vector2 = (safe_view - grid_px) * 0.5
	return {
		"cols": cols,
		"rows": rows,
		"cell_size": cell_size,
		"origin": origin,
		"view_size": safe_view,
		"frame_margin": frame_margin,
		"frame_rect": Rect2(Vector2.ZERO, safe_view),
		"grid_rect": Rect2(origin, grid_px),
	}


static func cell_rect(cell: Vector2i, layout: Dictionary) -> Rect2:
	var cell_size: float = float(layout.get("cell_size", PREFERRED_CELL))
	var origin: Vector2 = layout.get("origin", Vector2.ZERO)
	return Rect2(
		origin + Vector2(cell.x * cell_size, cell.y * cell_size), Vector2(cell_size, cell_size)
	)


static func cell_center(cell: Vector2i, layout: Dictionary) -> Vector2:
	return cell_rect(cell, layout).get_center()


static func hit_cell(
	local_pos: Vector2,
	grid_size: Vector2i,
	view_size: Vector2 = VIEW_SIZE,
	snap_padding: float = HIT_SNAP_PADDING
) -> Vector2i:
	if local_pos.x < 0.0 or local_pos.y < 0.0:
		return Vector2i(-1, -1)
	if local_pos.x > view_size.x or local_pos.y > view_size.y:
		return Vector2i(-1, -1)
	var layout: Dictionary = compute_layout(grid_size, view_size)
	var grid_rect: Rect2 = layout["grid_rect"]
	var padded: Rect2 = grid_rect.grow(snap_padding)
	if not padded.has_point(local_pos):
		return Vector2i(-1, -1)
	var origin: Vector2 = layout["origin"]
	var cell_size: float = float(layout["cell_size"])
	var cols: int = int(layout["cols"])
	var rows: int = int(layout["rows"])
	var col: int = 0
	if local_pos.x >= grid_rect.end.x:
		col = cols - 1
	elif local_pos.x <= grid_rect.position.x:
		col = 0
	else:
		col = clampi(int(floor((local_pos.x - origin.x) / cell_size)), 0, cols - 1)
	var row: int = 0
	if local_pos.y >= grid_rect.end.y:
		row = rows - 1
	elif local_pos.y <= grid_rect.position.y:
		row = 0
	else:
		row = clampi(int(floor((local_pos.y - origin.y) / cell_size)), 0, rows - 1)
	return Vector2i(col, row)


static func clockwise_rotation(rotation: int) -> int:
	if not Sg.is_valid_rotation(rotation):
		return 0
	return posmod(rotation, Sg.ROTATION_COUNT)


static func rotation_radians(rotation: int) -> float:
	return float(clockwise_rotation(rotation)) * PI * 0.5


static func tile_texture_path(tile_type: int) -> String:
	if TILE_STATIC_PATHS.has(tile_type):
		return String(TILE_STATIC_PATHS[tile_type])
	if TILE_SHEET_PATHS.has(tile_type):
		return String(TILE_SHEET_PATHS[tile_type])
	return ""


static func tile_uses_sheet(tile_type: int) -> bool:
	return TILE_SHEET_PATHS.has(tile_type)


static func tile_frame_index(tile_type: int, state: Sg.TileState, gate_active: bool = false) -> int:
	match tile_type:
		Sg.TileType.VALVE:
			if state != null and not state.valve_open:
				return 1
			return 0
		Sg.TileType.FILTER:
			if state != null and state.filter_channel == Sg.CHANNEL_LIGHT:
				return 1
			return 0
		Sg.TileType.GATE:
			return 1 if gate_active else 0
		_:
			return 0


static func tile_art_info(
	tile_type: int, state: Sg.TileState = null, gate_active: bool = false
) -> Dictionary:
	var path: String = tile_texture_path(tile_type)
	var frame_count: int = int(TILE_FRAME_COUNTS.get(tile_type, 1))
	return {
		"path": path,
		"uses_sheet": tile_uses_sheet(tile_type),
		"frame": tile_frame_index(tile_type, state, gate_active),
		"frame_count": frame_count,
	}


static func flower_mask_frame(channel_mask: int) -> int:
	match channel_mask:
		Sg.CHANNEL_LIGHT:
			return 1
		Sg.CHANNEL_ALL:
			return 2
		_:
			return 0


static func flower_required_frame(required_channels: int) -> int:
	return flower_mask_frame(required_channels)


static func flower_accumulated_frame(accumulated_channels: int) -> int:
	if accumulated_channels == Sg.CHANNEL_NONE:
		return -1
	return flower_mask_frame(accumulated_channels)


static func flower_art_info(
	required_channels: int, accumulated_channels: int, bloomed: bool, flourish_frame: int = -1
) -> Dictionary:
	var accumulated_frame: int = flower_accumulated_frame(accumulated_channels)
	return {
		"base_path": FLOWER_BASE_PATH,
		"required_path": FLOWER_REQUIRED_PATH,
		"required_frame": flower_required_frame(required_channels),
		"accumulated_path": FLOWER_ACCUMULATED_PATH,
		"accumulated_frame": accumulated_frame,
		"bloomed_path": FLOWER_BLOOMED_PATH,
		"bloomed": bloomed,
		"draw_required": not bloomed and flourish_frame < 0,
		"draw_accumulated": not bloomed and flourish_frame < 0 and accumulated_frame >= 0,
		"flourish_path": FLOWER_FLOURISH_PATH,
		"flourish_frame": flourish_frame,
	}


static func pulse_sheet_path(channel: int) -> String:
	return PULSE_LIGHT_PATH if channel == Sg.CHANNEL_LIGHT else PULSE_WATER_PATH


static func block_reason_label_key(reason: String) -> String:
	return String(BLOCK_REASON_KEYS.get(reason, KEY_BLOCK_EMPTY))


static func block_reason_icon_path(reason: String) -> String:
	return String(BLOCK_REASON_ICON_PATHS.get(reason, ART_UI + "ui_icon_hint.png"))


static func block_reason_icon_frame(reason: String, channel: int = Sg.CHANNEL_WATER) -> int:
	match reason:
		Sim.BLOCK_CLOSED_VALVE:
			return 1
		Sim.BLOCK_FILTERED:
			return 1 if channel == Sg.CHANNEL_LIGHT else 0
		Sim.BLOCK_GATE_CLOSED:
			return 0
		_:
			return 0


static func signal_icon_for_channel(channel: int) -> String:
	if channel == Sg.CHANNEL_LIGHT:
		return ART_UI + "ui_icon_light.png"
	if channel == Sg.CHANNEL_ALL:
		return ART_UI + "ui_icon_grow.png"
	return ART_UI + "ui_icon_water.png"


static func source_texture_path(channel: int) -> String:
	return SOURCE_LIGHT_PATH if channel == Sg.CHANNEL_LIGHT else SOURCE_WATER_PATH


static func side_marker_color(channel: int) -> Color:
	if channel == Sg.CHANNEL_LIGHT:
		return WarmGardenPalette.GOLD
	if channel == Sg.CHANNEL_ALL:
		return WarmGardenPalette.GOLD_LIGHT
	return WarmGardenPalette.WATER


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
		if flourish.elapsed >= float(flourish.frame_count) * flourish.frame_duration:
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
# Drawing
# ---------------------------------------------------------------------------


func _draw() -> void:
	var layout: Dictionary = compute_layout(_grid_size, size)
	_draw_frame(layout)
	_draw_cells(layout)
	_draw_flowers(layout)
	_draw_tiles(layout)
	_draw_sources(layout)
	_draw_selection_cues(layout)
	_draw_nudge(layout)
	_draw_blocks(layout)
	_draw_pulses(layout)
	_draw_signal_cues(layout)


func _draw_frame(layout: Dictionary) -> void:
	var view: Vector2 = layout["view_size"]
	var frame_rect: Rect2 = Rect2(Vector2.ZERO, view)
	draw_rect(frame_rect, WarmGardenPalette.TERRACOTTA_DEEP)
	draw_rect(frame_rect.grow(-1.0), WarmGardenPalette.BARK)
	draw_rect(frame_rect.grow(-3.0), WarmGardenPalette.TERRACOTTA)
	var inner: Rect2 = frame_rect.grow(-4.0)
	draw_rect(inner, WarmGardenPalette.CREAM_SHADOW)
	# Storybook corner vines drawn with palette colours.
	var corner: float = 8.0
	for offset: Vector2 in [
		Vector2(2.0, 2.0),
		Vector2(view.x - 2.0, 2.0),
		Vector2(2.0, view.y - 2.0),
		Vector2(view.x - 2.0, view.y - 2.0),
	]:
		draw_circle(offset, 2.0, WarmGardenPalette.LEAF_LIGHT)
	draw_rect(Rect2(Vector2(2.0, 2.0), Vector2(corner, 2.0)), WarmGardenPalette.LEAF)
	draw_rect(
		Rect2(Vector2(view.x - 2.0 - corner, 2.0), Vector2(corner, 2.0)), WarmGardenPalette.LEAF
	)
	draw_rect(Rect2(Vector2(2.0, view.y - 4.0), Vector2(corner, 2.0)), WarmGardenPalette.LEAF)
	draw_rect(
		Rect2(Vector2(view.x - 2.0 - corner, view.y - 4.0), Vector2(corner, 2.0)),
		WarmGardenPalette.LEAF
	)


func _draw_cells(layout: Dictionary) -> void:
	var cols: int = int(layout["cols"])
	var rows: int = int(layout["rows"])
	for y: int in range(rows):
		for x: int in range(cols):
			var cell: Vector2i = Vector2i(x, y)
			var rect: Rect2 = cell_rect(cell, layout)
			var fill: Color = WarmGardenPalette.CREAM
			if (x + y) % 2 == 1:
				fill = WarmGardenPalette.CREAM_LIGHT
			draw_rect(rect, fill)
			draw_rect(rect, WarmGardenPalette.CREAM_SHADOW, false, 1.0)
			if _board != null and _board.is_blocked(cell):
				_draw_texture_in_rect(TX_BLOCKED_CELL, rect)
			if not _editing_enabled:
				draw_rect(rect, Color(WarmGardenPalette.SOIL_DARK, 0.18))


func _draw_flowers(layout: Dictionary) -> void:
	if _board == null:
		return
	for flower: Sg.FlowerFixture in _board.get_flowers():
		var rect: Rect2 = cell_rect(flower.cell, layout)
		var bloomed: bool = bool(_bloomed_by_cell.get(flower.cell, false))
		var accumulated: int = int(_accumulated_by_cell.get(flower.cell, Sg.CHANNEL_NONE))
		var flourish_frame: int = -1
		var glow_frame: int = -1
		if _flourishes.has(flower.cell):
			var flourish: FlourishVisual = _flourishes[flower.cell]
			flourish_frame = clampi(
				int(floor(flourish.elapsed / flourish.frame_duration)), 0, flourish.frame_count - 1
			)
			glow_frame = _glow_frame_for(flourish.elapsed)
		var info: Dictionary = flower_art_info(
			flower.required_channels, accumulated, bloomed, flourish_frame
		)
		if flourish_frame >= 0:
			if glow_frame >= 0:
				_draw_sheet_frame(TX_BLOOM_GLOW, glow_frame, rect)
			_draw_sheet_frame(TX_FLOWER_FLOURISH, flourish_frame, rect)
		elif bloomed:
			if bool(_static_bloom_highlights.get(flower.cell, false)):
				draw_rect(rect.grow(-2.0), Color(WarmGardenPalette.GOLD_LIGHT, 0.7), false, 2.0)
			_draw_texture_in_rect(TX_FLOWER_BLOOMED, rect)
		else:
			_draw_texture_in_rect(TX_FLOWER_BASE, rect)
			if bool(info["draw_required"]):
				_draw_sheet_frame(TX_FLOWER_REQUIRED, int(info["required_frame"]), rect)
			if bool(info["draw_accumulated"]):
				_draw_sheet_frame(TX_FLOWER_ACCUMULATED, int(info["accumulated_frame"]), rect)


func _glow_frame_for(elapsed: float) -> int:
	if _reduced_motion:
		return -1
	return clampi(int(floor(elapsed / GLOW_FRAME_DURATION)), 0, GLOW_FRAMES - 1)


func _draw_tiles(layout: Dictionary) -> void:
	if _board == null:
		return
	for cell: Vector2i in _board.get_tile_cells():
		var tile: Sg.TileState = _board.get_tile(cell)
		if tile == null:
			continue
		var rect: Rect2 = cell_rect(cell, layout)
		var center: Vector2 = rect.get_center()
		var gate_active: bool = bool(_active_gates.get(cell, false))
		var info: Dictionary = tile_art_info(tile.tile_type, tile, gate_active)
		var texture: Texture2D = _texture_for_path(String(info["path"]))
		draw_set_transform(center, rotation_radians(tile.rotation), Vector2.ONE)
		var local_rect: Rect2 = Rect2(-rect.size * 0.5, rect.size)
		if bool(info["uses_sheet"]):
			var frame: int = int(info["frame"])
			draw_texture_rect_region(
				texture, local_rect, Rect2(frame * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
			)
		elif texture != null:
			draw_texture_rect(texture, local_rect, false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if tile.locked:
			var marker_size: float = maxf(8.0, rect.size.x * 0.5)
			var marker_rect: Rect2 = Rect2(
				rect.position + Vector2(rect.size.x - marker_size, 0.0),
				Vector2(marker_size, marker_size)
			)
			_draw_texture_in_rect(TX_LOCKED_MARKER, marker_rect)


func _draw_sources(layout: Dictionary) -> void:
	if _board == null:
		return
	for source: Sg.SourceFixture in _board.get_sources():
		var rect: Rect2 = cell_rect(source.cell, layout)
		var texture: Texture2D = (
			TX_SOURCE_LIGHT if source.channel == Sg.CHANNEL_LIGHT else TX_SOURCE_WATER
		)
		_draw_texture_in_rect(texture, rect)
		var color: Color = side_marker_color(source.channel)
		for side: int in source.sides:
			var marker_center: Vector2 = _side_marker_center(source.cell, side, layout)
			draw_circle(marker_center, maxf(2.0, rect.size.x * 0.08), WarmGardenPalette.INK)
			draw_circle(marker_center, maxf(1.5, rect.size.x * 0.06), color)


func _side_marker_center(cell: Vector2i, side: int, layout: Dictionary) -> Vector2:
	var rect: Rect2 = cell_rect(cell, layout)
	var center: Vector2 = rect.get_center()
	var inset: float = rect.size.x * 0.5 - 2.0
	match side:
		Sg.Direction.NORTH:
			return center + Vector2(0.0, -inset)
		Sg.Direction.EAST:
			return center + Vector2(inset, 0.0)
		Sg.Direction.SOUTH:
			return center + Vector2(0.0, inset)
		Sg.Direction.WEST:
			return center + Vector2(-inset, 0.0)
		_:
			return center


func _draw_selection_cues(layout: Dictionary) -> void:
	if _board == null:
		return
	var allowed: Array[Vector2i] = _allowed_cells()
	for cell: Vector2i in allowed:
		var rect: Rect2 = cell_rect(cell, layout)
		var dot_size: float = maxf(2.0, rect.size.x * 0.12)
		draw_rect(
			Rect2(
				rect.position + rect.size * 0.5 - Vector2(dot_size, dot_size) * 0.5,
				Vector2(dot_size, dot_size)
			),
			WarmGardenPalette.LEAF_LIGHT
		)
	if _has_selection and _board.is_in_bounds(_selected_cell):
		var selected_rect: Rect2 = cell_rect(_selected_cell, layout)
		draw_rect(selected_rect.grow(-1.0), WarmGardenPalette.INK, false, 3.0)
		draw_rect(selected_rect.grow(-2.5), WarmGardenPalette.GOLD_LIGHT, false, 1.5)
		var tick: float = maxf(3.0, selected_rect.size.x * 0.18)
		draw_rect(Rect2(selected_rect.position, Vector2(tick, tick)), WarmGardenPalette.GOLD_LIGHT)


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


func _draw_nudge(layout: Dictionary) -> void:
	if not _nudge.active:
		return
	var offset: Vector2 = _nudge_offset()
	var rect: Rect2
	if _nudge.cell.x >= 0 and _nudge.cell.y >= 0:
		rect = cell_rect(_nudge.cell, layout).grow(-1.0)
	else:
		rect = Rect2(Vector2(2.0, 2.0), layout["view_size"] - Vector2(4.0, 4.0))
	rect.position += offset
	var alpha: float = 1.0
	if not _nudge.static_marker:
		alpha = clampf(1.0 - _nudge.elapsed / maxf(_nudge.duration, 0.001), 0.2, 1.0)
	draw_rect(rect, Color(WarmGardenPalette.TERRACOTTA_LIGHT, alpha), false, 2.0)


func _draw_blocks(layout: Dictionary) -> void:
	for block: BlockVisual in _blocks:
		if not _board or not _board.is_in_bounds(block.cell):
			continue
		var rect: Rect2 = cell_rect(block.cell, layout)
		var center: Vector2 = rect.get_center()
		var frame: int = 0
		var wobble: Vector2 = Vector2.ZERO
		if not block.static_marker:
			var t: float = clampf(block.elapsed / maxf(block.duration, 0.001), 0.0, 0.999)
			frame = clampi(int(floor(t * 4.0)), 0, 3)
			wobble = Vector2(sin(t * TAU * 1.5) * rect.size.x * 0.08, 0.0)
		var puff_rect: Rect2 = Rect2(rect.position + wobble, rect.size)
		_draw_sheet_frame(TX_BLOCKED_PUFF, frame, puff_rect)
		var badge_size: float = maxf(10.0, rect.size.x * 0.42)
		var badge_rect: Rect2 = Rect2(
			rect.position + Vector2(rect.size.x - badge_size, rect.size.y - badge_size),
			Vector2(badge_size, badge_size)
		)
		draw_rect(badge_rect.grow(1.0), WarmGardenPalette.INK)
		draw_rect(badge_rect, WarmGardenPalette.CREAM_LIGHT)
		var icon_path: String = block_reason_icon_path(block.reason)
		var icon_frame: int = block_reason_icon_frame(block.reason, block.channel)
		_draw_icon_in_rect(icon_path, icon_frame, badge_rect.grow(-1.0))
		draw_circle(
			center + Vector2(0.0, rect.size.y * 0.42),
			maxf(1.5, rect.size.x * 0.06),
			WarmGardenPalette.TERRACOTTA_LIGHT
		)


func _draw_pulses(layout: Dictionary) -> void:
	for pulse: PulseVisual in _pulses:
		var from_center: Vector2 = cell_center(pulse.from_cell, layout)
		var target_center: Vector2 = cell_center(pulse.target_cell, layout)
		var pos: Vector2 = from_center.lerp(target_center, pulse.progress)
		var frame: int = 0
		if not pulse.static_marker:
			frame = clampi(int(floor(pulse.progress * 4.0)), 0, 3)
		var size: float = float(layout["cell_size"]) * 0.8
		var rect: Rect2 = Rect2(pos - Vector2(size, size) * 0.5, Vector2(size, size))
		var texture: Texture2D = (
			TX_PULSE_LIGHT if pulse.channel == Sg.CHANNEL_LIGHT else TX_PULSE_WATER
		)
		draw_texture_rect_region(
			texture, rect, Rect2(frame * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
		)


func _cue_font() -> Font:
	var font: Font = get_theme_font("font", "Label")
	if font == null:
		font = ThemeDB.fallback_font
	return font


func _cue_rect_free(candidate: Rect2, placed: Array[Rect2]) -> bool:
	for rect: Rect2 in placed:
		if candidate.intersects(rect):
			return false
	return true


func _cue_badge_layout(layout: Dictionary) -> Array[Dictionary]:
	var badges: Array[Dictionary] = []
	if not _board:
		return badges
	var font: Font = _cue_font()
	var view_size: Vector2 = layout["view_size"]
	var max_y: float = maxf(CUE_INSET, view_size.y - CUE_BADGE_HEIGHT - CUE_INSET)
	var placed: Array[Rect2] = []
	for cue: SignalCue in _cues:
		if not _board.is_in_bounds(cue.cell):
			continue
		var cell: Rect2 = cell_rect(cue.cell, layout)
		var text: String = tr(cue.text_key)
		var text_width: float = (
			font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, CUE_FONT_SIZE).x
		)
		var badge_width: float = minf(
			CUE_ICON_SIZE + text_width + CUE_PADDING * 3.0, view_size.x - CUE_INSET * 2.0
		)
		var badge_size: Vector2 = Vector2(badge_width, CUE_BADGE_HEIGHT)
		var x_center: float = cell.position.x + (cell.size.x - badge_size.x) * 0.5
		var x_min: float = CUE_INSET
		var x_max: float = maxf(x_min, view_size.x - badge_size.x - CUE_INSET)
		var x_candidates: Array[float] = [clampf(x_center, x_min, x_max), x_min, x_max]
		var above: float = cell.position.y - CUE_BADGE_HEIGHT - CUE_GAP
		var below: float = cell.end.y + CUE_GAP
		var y_candidates: Array[float] = []
		for step: int in range(0, 8):
			var offset: float = float(step) * (CUE_BADGE_HEIGHT + CUE_GAP)
			y_candidates.append(above - offset)
			y_candidates.append(below + offset)
		var chosen: Rect2 = Rect2(Vector2(x_candidates[0], CUE_INSET), badge_size)
		var found: bool = false
		for cx: float in x_candidates:
			for cy: float in y_candidates:
				if cy < CUE_INSET or cy > max_y:
					continue
				var candidate: Rect2 = Rect2(Vector2(cx, cy), badge_size)
				if _cue_rect_free(candidate, placed):
					chosen = candidate
					found = true
					break
			if found:
				break
		placed.append(chosen)
		(
			badges
			. append(
				{
					"cell": cue.cell,
					"kind": cue.kind,
					"channel": cue.channel,
					"text_key": cue.text_key,
					"text": text,
					"icon_path": cue.icon_path,
					"frame": cue.frame,
					"rect": chosen,
				}
			)
		)
	return badges


func get_signal_cue_badges() -> Array[Dictionary]:
	if not _board:
		return []
	return _cue_badge_layout(compute_layout(_grid_size, size))


func _draw_signal_cues(layout: Dictionary) -> void:
	var font: Font = _cue_font()
	for badge: Dictionary in _cue_badge_layout(layout):
		var badge_rect: Rect2 = badge["rect"]
		draw_rect(badge_rect, Color(WarmGardenPalette.CREAM_LIGHT, 0.96))
		draw_rect(badge_rect, WarmGardenPalette.INK, false, 1.0)
		var icon_rect: Rect2 = Rect2(
			badge_rect.position + Vector2(CUE_PADDING, (CUE_BADGE_HEIGHT - CUE_ICON_SIZE) * 0.5),
			Vector2(CUE_ICON_SIZE, CUE_ICON_SIZE)
		)
		_draw_icon_in_rect(badge["icon_path"], badge["frame"], icon_rect)
		draw_string(
			font,
			Vector2(icon_rect.end.x + CUE_PADDING, badge_rect.position.y + CUE_BADGE_HEIGHT - 5.0),
			badge["text"],
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			CUE_FONT_SIZE,
			WarmGardenPalette.INK
		)


func _draw_texture_in_rect(texture: Texture2D, rect: Rect2) -> void:
	if texture == null:
		return
	draw_texture_rect(texture, rect, false)


func _draw_sheet_frame(texture: Texture2D, frame: int, rect: Rect2) -> void:
	if texture == null:
		return
	var safe_frame: int = maxi(frame, 0)
	draw_texture_rect_region(
		texture, rect, Rect2(safe_frame * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
	)


func _draw_icon_in_rect(path: String, frame: int, rect: Rect2) -> void:
	var texture: Texture2D = _texture_for_path(path)
	if texture == null:
		return
	if path.ends_with(".sheet.png"):
		_draw_sheet_frame(texture, frame, rect)
	else:
		draw_texture_rect(texture, rect, false)


func _texture_for_path(path: String) -> Texture2D:
	match path:
		FLOWER_BASE_PATH:
			return TX_FLOWER_BASE
		FLOWER_REQUIRED_PATH:
			return TX_FLOWER_REQUIRED
		FLOWER_ACCUMULATED_PATH:
			return TX_FLOWER_ACCUMULATED
		FLOWER_BLOOMED_PATH:
			return TX_FLOWER_BLOOMED
		FLOWER_FLOURISH_PATH:
			return TX_FLOWER_FLOURISH
		PULSE_WATER_PATH:
			return TX_PULSE_WATER
		PULSE_LIGHT_PATH:
			return TX_PULSE_LIGHT
		BLOCKED_PUFF_PATH:
			return TX_BLOCKED_PUFF
		BLOOM_GLOW_PATH:
			return TX_BLOOM_GLOW
		LOCKED_MARKER_PATH:
			return TX_LOCKED_MARKER
		BLOCKED_CELL_PATH:
			return TX_BLOCKED_CELL
		SOURCE_WATER_PATH:
			return TX_SOURCE_WATER
		SOURCE_LIGHT_PATH:
			return TX_SOURCE_LIGHT
		ART_SG + "sg_tile_straight.png":
			return TX_STRAIGHT
		ART_SG + "sg_tile_elbow.png":
			return TX_ELBOW
		ART_SG + "sg_tile_splitter.png":
			return TX_SPLITTER
		ART_SG + "sg_tile_bridge.png":
			return TX_BRIDGE
		ART_SG + "sg_tile_delay.png":
			return TX_DELAY
		ART_SG + "sg_tile_valve.sheet.png":
			return TX_VALVE
		ART_SG + "sg_tile_filter.sheet.png":
			return TX_FILTER
		ART_SG + "sg_tile_gate.sheet.png":
			return TX_GATE
		ART_UI + "ui_icon_hint.png":
			return TX_ICON_HINT
		ART_UI + "ui_icon_remove.png":
			return TX_ICON_REMOVE
		ART_UI + "ui_icon_water.png":
			return TX_ICON_WATER
		ART_UI + "ui_icon_light.png":
			return TX_ICON_LIGHT
		_:
			var loaded: Resource = load(path)
			return loaded as Texture2D


# ---------------------------------------------------------------------------
# Testable state snapshot
# ---------------------------------------------------------------------------


func get_render_snapshot() -> Dictionary:
	var layout: Dictionary = compute_layout(_grid_size, size)
	var flowers: Dictionary = {}
	if _board != null:
		for flower: Sg.FlowerFixture in _board.get_flowers():
			var bloomed: bool = bool(_bloomed_by_cell.get(flower.cell, false))
			var accumulated: int = int(_accumulated_by_cell.get(flower.cell, Sg.CHANNEL_NONE))
			var flourish_frame: int = -1
			var glow: int = -1
			if _flourishes.has(flower.cell):
				var flourish: FlourishVisual = _flourishes[flower.cell]
				flourish_frame = clampi(
					int(floor(flourish.elapsed / flourish.frame_duration)),
					0,
					flourish.frame_count - 1
				)
				glow = _glow_frame_for(flourish.elapsed)
			flowers[flower.cell] = flower_art_info(
				flower.required_channels, accumulated, bloomed, flourish_frame
			)
			flowers[flower.cell]["glow_frame"] = glow
	var tiles: Dictionary = {}
	var locked_cells: Array[Vector2i] = []
	var tile_markers: Dictionary = {}
	if _board != null:
		for cell: Vector2i in _board.get_tile_cells():
			var tile: Sg.TileState = _board.get_tile(cell)
			if tile == null:
				continue
			var gate_active: bool = bool(_active_gates.get(cell, false))
			var info: Dictionary = tile_art_info(tile.tile_type, tile, gate_active)
			info["rotation"] = tile.rotation
			info["rotation_radians"] = rotation_radians(tile.rotation)
			info["locked"] = tile.locked
			info["gate_active"] = gate_active
			info["valve_open"] = tile.valve_open
			info["filter_channel"] = tile.filter_channel
			tiles[cell] = info
			if tile.locked:
				locked_cells.append(cell)
				tile_markers[cell] = LOCKED_MARKER_PATH
	var sources: Array[Dictionary] = []
	if _board != null:
		for source: Sg.SourceFixture in _board.get_sources():
			(
				sources
				. append(
					{
						"cell": source.cell,
						"channel": source.channel,
						"path": source_texture_path(source.channel),
						"sides": source.sides,
						"side_marker_color": side_marker_color(source.channel),
					}
				)
			)
	var pulses: Array[Dictionary] = []
	for pulse: PulseVisual in _pulses:
		var pulse_frame: int = 0
		if not pulse.static_marker:
			pulse_frame = clampi(int(floor(pulse.progress * 4.0)), 0, 3)
		(
			pulses
			. append(
				{
					"from_cell": pulse.from_cell,
					"target_cell": pulse.target_cell,
					"channel": pulse.channel,
					"direction": pulse.direction,
					"progress": pulse.progress,
					"static_marker": pulse.static_marker,
					"path": pulse_sheet_path(pulse.channel),
					"frame": pulse_frame,
					"wobble_offset": Vector2.ZERO,
				}
			)
		)
	var blocks: Array[Dictionary] = []
	for block: BlockVisual in _blocks:
		var wobble: Vector2 = Vector2.ZERO
		var block_frame: int = 0
		if not block.static_marker:
			var t: float = clampf(block.elapsed / maxf(block.duration, 0.001), 0.0, 0.999)
			block_frame = clampi(int(floor(t * 4.0)), 0, 3)
			wobble = Vector2(sin(t * TAU * 1.5) * 2.0, 0.0)
		(
			blocks
			. append(
				{
					"cell": block.cell,
					"from_cell": block.from_cell,
					"reason": block.reason,
					"channel": block.channel,
					"frame": block_frame,
					"path": BLOCKED_PUFF_PATH,
					"reason_icon_path": block_reason_icon_path(block.reason),
					"reason_icon_frame": block_reason_icon_frame(block.reason, block.channel),
					"reason_text_key": block_reason_label_key(block.reason),
					"static_marker": block.static_marker,
					"wobble_offset": wobble,
				}
			)
		)
	var cues: Array[Dictionary] = []
	for cue: SignalCue in _cues:
		(
			cues
			. append(
				{
					"cell": cue.cell,
					"kind": cue.kind,
					"text_key": cue.text_key,
					"text": tr(cue.text_key),
					"channel": cue.channel,
					"icon_path": cue.icon_path,
					"frame": cue.frame,
				}
			)
		)
	var flourishes: Dictionary = {}
	for cell: Vector2i in _flourishes.keys():
		var flourish: FlourishVisual = _flourishes[cell]
		flourishes[cell] = clampi(
			int(floor(flourish.elapsed / flourish.frame_duration)), 0, flourish.frame_count - 1
		)
	var blocked_cells: Array[Vector2i] = []
	var flower_cells: Array[Vector2i] = []
	var source_cells: Array[Vector2i] = []
	if _board != null:
		blocked_cells = _board.get_blocked_cells()
		for flower: Sg.FlowerFixture in _board.get_flowers():
			flower_cells.append(flower.cell)
		for source: Sg.SourceFixture in _board.get_sources():
			source_cells.append(source.cell)
	return {
		"layout": layout,
		"grid_size": _grid_size,
		"blocked_cells": blocked_cells,
		"flower_cells": flower_cells,
		"source_cells": source_cells,
		"flowers": flowers,
		"tiles": tiles,
		"locked_cells": locked_cells,
		"tile_markers": tile_markers,
		"sources": sources,
		"selection": {"active": _has_selection, "cell": _selected_cell},
		"editing_enabled": _editing_enabled,
		"tray_tile": _tray_tile,
		"reduced_motion": _reduced_motion,
		"signal_labels": _signal_labels,
		"animation_paused": _animation_paused,
		"allowed_cells": _allowed_cells(),
		"disabled_cells": _disabled_cells(),
		"pulses": pulses,
		"blocks": blocks,
		"flourishes": flourishes,
		"cues": cues,
		"static_bloom_highlights": _static_bloom_highlights.keys(),
		"nudge":
		{
			"active": _nudge.active,
			"cell": _nudge.cell,
			"offset": _nudge_offset(),
			"static_marker": _nudge.static_marker,
		},
		"has_transient": has_transient(),
	}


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
	return clampi(
		int(floor(flourish.elapsed / flourish.frame_duration)), 0, flourish.frame_count - 1
	)


func has_flourish(cell: Vector2i) -> bool:
	return _flourishes.has(cell)
