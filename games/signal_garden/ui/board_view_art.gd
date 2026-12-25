extends RefCounted

## Pure board geometry and art mapping helpers (FR-5, NFR-4).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")

const VIEW_SIZE: Vector2 = Vector2(296.0, 264.0)
const FRAME_MARGIN: float = 4.0
const FRAME_SLICE_MARGIN: float = 18.0
const PREFERRED_CELL: int = 32
const MAX_INTEGER_SCALE: int = 2
const HIT_SNAP_PADDING: float = 8.0
const MIN_DIMENSION: int = 1
const MAX_DIMENSION: int = 12

const ART_SG: String = "res://assets/art/sg/"
const ART_UI: String = "res://assets/art/ui/"
const BOARD_FRAME_PATH: String = ART_UI + "ui_board_frame.png"
const SANDBOX_FRAME_PATH: String = ART_UI + "ui_sandbox_frame.png"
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
## Per-frame bloom flourish durations in milliseconds (RM-16).
## Synced by contract test to sg_flower_bloom_flourish.sheet.json frames 1..4;
## frame 0 omits duration in px 1.4 and defaults to 120 ms (740 ms total).
const FLOURISH_FRAME_DURATIONS_MS: Array[int] = [120, 120, 140, 160, 200]
const FLOURISH_FRAMES: int = 5
const FLOURISH_TIME_EPSILON_MS: float = 0.0001
const GLOW_FRAME_DURATION: float = 0.16
const GLOW_FRAMES: int = 4


static func compute_layout(
	grid_size: Vector2i,
	view_size: Vector2 = VIEW_SIZE,
	frame_margin: float = FRAME_MARGIN,
	preferred_cell: int = PREFERRED_CELL,
	max_integer_scale: int = MAX_INTEGER_SCALE
) -> Dictionary:
	var cols: int = clampi(grid_size.x, MIN_DIMENSION, MAX_DIMENSION)
	var rows: int = clampi(grid_size.y, MIN_DIMENSION, MAX_DIMENSION)
	var safe_view: Vector2 = Vector2(maxf(view_size.x, 1.0), maxf(view_size.y, 1.0))
	var inner: Vector2 = safe_view - Vector2(frame_margin * 2.0, frame_margin * 2.0)
	inner.x = maxf(inner.x, 1.0)
	inner.y = maxf(inner.y, 1.0)
	var fit_x: int = int(floor(inner.x / float(cols)))
	var fit_y: int = int(floor(inner.y / float(rows)))
	var max_fit: int = mini(fit_x, fit_y)
	var safe_preferred: int = maxi(preferred_cell, 1)
	var cell_size: int = 1
	var cell_scale: int = 1
	if max_fit >= safe_preferred:
		cell_scale = clampi(
			int(floor(float(max_fit) / float(safe_preferred))), 1, maxi(max_integer_scale, 1)
		)
		cell_size = safe_preferred * cell_scale
	else:
		cell_size = maxi(1, max_fit)
	var grid_px: Vector2 = Vector2(cols * cell_size, rows * cell_size)
	var origin: Vector2 = ((safe_view - grid_px) * 0.5).floor()
	return {
		"cols": cols,
		"rows": rows,
		"cell_size": cell_size,
		"cell_scale": cell_scale,
		"origin": origin,
		"view_size": safe_view,
		"frame_margin": frame_margin,
		"frame_rect": Rect2(Vector2.ZERO, safe_view),
		"grid_rect": Rect2(origin, grid_px),
	}


static func flourish_total_duration(
	durations_ms: Array[int] = FLOURISH_FRAME_DURATIONS_MS
) -> float:
	if durations_ms.is_empty():
		return 0.0
	var total_ms: int = 0
	for duration_ms: int in durations_ms:
		total_ms += maxi(duration_ms, 0)
	return float(total_ms) * 0.001


static func flourish_frame_for_elapsed(
	elapsed: float, durations_ms: Array[int] = FLOURISH_FRAME_DURATIONS_MS
) -> int:
	if durations_ms.is_empty():
		return -1
	var elapsed_ms: float = maxf(elapsed, 0.0) * 1000.0
	var cursor_ms: float = 0.0
	for index: int in range(durations_ms.size()):
		cursor_ms += float(maxi(durations_ms[index], 0))
		if elapsed_ms + FLOURISH_TIME_EPSILON_MS < cursor_ms:
			return index
	return durations_ms.size() - 1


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


static func _tile_uses_sheet(tile_type: int) -> bool:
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
		"uses_sheet": _tile_uses_sheet(tile_type),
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


static func _flower_required_frame(required_channels: int) -> int:
	return flower_mask_frame(required_channels)


static func _flower_accumulated_frame(accumulated_channels: int) -> int:
	if accumulated_channels == Sg.CHANNEL_NONE:
		return -1
	return flower_mask_frame(accumulated_channels)


static func flower_art_info(
	required_channels: int, accumulated_channels: int, bloomed: bool, flourish_frame: int = -1
) -> Dictionary:
	var accumulated_frame: int = _flower_accumulated_frame(accumulated_channels)
	return {
		"base_path": FLOWER_BASE_PATH,
		"required_path": FLOWER_REQUIRED_PATH,
		"required_frame": _flower_required_frame(required_channels),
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
