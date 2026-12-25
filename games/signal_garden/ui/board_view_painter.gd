extends RefCounted

## Custom drawing implementation for SgBoardView (FR-5, NFR-4).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BoardArt := preload("res://games/signal_garden/ui/board_view_art.gd")

const FRAME_SIZE: int = BoardArt.FRAME_SIZE
const CUE_FONT_SIZE: int = BoardArt.CUE_FONT_SIZE
const CUE_ICON_SIZE: float = BoardArt.CUE_ICON_SIZE
const CUE_PADDING: float = BoardArt.CUE_PADDING
const CUE_BADGE_HEIGHT: float = BoardArt.CUE_BADGE_HEIGHT
const CUE_INSET: float = BoardArt.CUE_INSET
const CUE_GAP: float = BoardArt.CUE_GAP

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
const TX_BOARD_FRAME: Texture2D = preload("res://assets/art/ui/ui_board_frame.png")
const TX_SANDBOX_FRAME: Texture2D = preload("res://assets/art/ui/ui_sandbox_frame.png")
const TX_ICON_HINT: Texture2D = preload("res://assets/art/ui/ui_icon_hint.png")
const TX_ICON_REMOVE: Texture2D = preload("res://assets/art/ui/ui_icon_remove.png")
const TX_ICON_WATER: Texture2D = preload("res://assets/art/ui/ui_icon_water.png")
const TX_ICON_LIGHT: Texture2D = preload("res://assets/art/ui/ui_icon_light.png")

const PATH_TEXTURES: Dictionary = {
	BoardArt.FLOWER_BASE_PATH: TX_FLOWER_BASE,
	BoardArt.FLOWER_REQUIRED_PATH: TX_FLOWER_REQUIRED,
	BoardArt.FLOWER_ACCUMULATED_PATH: TX_FLOWER_ACCUMULATED,
	BoardArt.FLOWER_BLOOMED_PATH: TX_FLOWER_BLOOMED,
	BoardArt.FLOWER_FLOURISH_PATH: TX_FLOWER_FLOURISH,
	BoardArt.PULSE_WATER_PATH: TX_PULSE_WATER,
	BoardArt.PULSE_LIGHT_PATH: TX_PULSE_LIGHT,
	BoardArt.BLOCKED_PUFF_PATH: TX_BLOCKED_PUFF,
	BoardArt.BLOOM_GLOW_PATH: TX_BLOOM_GLOW,
	BoardArt.LOCKED_MARKER_PATH: TX_LOCKED_MARKER,
	BoardArt.BLOCKED_CELL_PATH: TX_BLOCKED_CELL,
	BoardArt.SOURCE_WATER_PATH: TX_SOURCE_WATER,
	BoardArt.SOURCE_LIGHT_PATH: TX_SOURCE_LIGHT,
	BoardArt.ART_SG + "sg_tile_straight.png": TX_STRAIGHT,
	BoardArt.ART_SG + "sg_tile_elbow.png": TX_ELBOW,
	BoardArt.ART_SG + "sg_tile_splitter.png": TX_SPLITTER,
	BoardArt.ART_SG + "sg_tile_bridge.png": TX_BRIDGE,
	BoardArt.ART_SG + "sg_tile_delay.png": TX_DELAY,
	BoardArt.ART_SG + "sg_tile_valve.sheet.png": TX_VALVE,
	BoardArt.ART_SG + "sg_tile_filter.sheet.png": TX_FILTER,
	BoardArt.ART_SG + "sg_tile_gate.sheet.png": TX_GATE,
	BoardArt.BOARD_FRAME_PATH: TX_BOARD_FRAME,
	BoardArt.SANDBOX_FRAME_PATH: TX_SANDBOX_FRAME,
	BoardArt.ART_UI + "ui_icon_hint.png": TX_ICON_HINT,
	BoardArt.ART_UI + "ui_icon_remove.png": TX_ICON_REMOVE,
	BoardArt.ART_UI + "ui_icon_water.png": TX_ICON_WATER,
	BoardArt.ART_UI + "ui_icon_light.png": TX_ICON_LIGHT,
}

static var _board_frame_style: StyleBoxTexture = null
static var _sandbox_frame_style: StyleBoxTexture = null


static func _frame_style(is_sandbox: bool) -> StyleBoxTexture:
	if is_sandbox:
		if _sandbox_frame_style == null:
			_sandbox_frame_style = _make_frame_style(TX_SANDBOX_FRAME)
		return _sandbox_frame_style
	if _board_frame_style == null:
		_board_frame_style = _make_frame_style(TX_BOARD_FRAME)
	return _board_frame_style


static func _make_frame_style(texture: Texture2D) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = BoardArt.FRAME_SLICE_MARGIN
	style.texture_margin_top = BoardArt.FRAME_SLICE_MARGIN
	style.texture_margin_right = BoardArt.FRAME_SLICE_MARGIN
	style.texture_margin_bottom = BoardArt.FRAME_SLICE_MARGIN
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return style


static func board_frame_path(is_sandbox: bool) -> String:
	return BoardArt.SANDBOX_FRAME_PATH if is_sandbox else BoardArt.BOARD_FRAME_PATH


static func pulse_draw_rect(center: Vector2, layout: Dictionary) -> Rect2:
	var cell_size: int = int(layout.get("cell_size", BoardArt.PREFERRED_CELL))
	var scale_factor: int = maxi(1, int(floor(float(cell_size) / float(FRAME_SIZE))))
	var pulse_px: float = float(FRAME_SIZE * scale_factor)
	var pos: Vector2 = (center - Vector2(pulse_px, pulse_px) * 0.5).floor()
	return Rect2(pos, Vector2(pulse_px, pulse_px))


static func locked_marker_rect(cell_rect_val: Rect2) -> Rect2:
	var cell_w: int = int(round(cell_rect_val.size.x))
	# On 2x (64 px) tiles, draw the 32x32 padlock at native 1x in the top-right corner.
	# On 1x (32 px) tiles, halve cleanly (1:2 = 16x16) so conduits stay readable on 5x-7x cards.
	var marker_px: int = FRAME_SIZE
	if cell_w >= FRAME_SIZE * 2:
		marker_px = FRAME_SIZE
	elif cell_w >= FRAME_SIZE:
		marker_px = 16
	else:
		marker_px = maxi(8, mini(16, cell_w))
	var pos: Vector2 = (
		Vector2(
			cell_rect_val.position.x + cell_rect_val.size.x - float(marker_px),
			cell_rect_val.position.y
		)
		. floor()
	)
	return Rect2(pos, Vector2(float(marker_px), float(marker_px)))


static func draw(view: SgBoardView) -> void:
	var layout: Dictionary = BoardArt.compute_layout(view._grid_size, view.size)
	_draw_frame(view, layout)
	_draw_cells(view, layout)
	_draw_flowers(view, layout)
	_draw_tiles(view, layout)
	_draw_sources(view, layout)
	_draw_selection_cues(view, layout)
	_draw_nudge(view, layout)
	_draw_blocks(view, layout)
	_draw_pulses(view, layout)
	_draw_signal_cues(view, layout)


static func _draw_frame(view: SgBoardView, layout: Dictionary) -> void:
	var frame_rect: Rect2 = Rect2(Vector2.ZERO, layout["view_size"])
	view.draw_style_box(_frame_style(view.is_sandbox), frame_rect)


static func _draw_cells(view: SgBoardView, layout: Dictionary) -> void:
	var cols: int = int(layout["cols"])
	var rows: int = int(layout["rows"])
	for y: int in range(rows):
		for x: int in range(cols):
			var cell: Vector2i = Vector2i(x, y)
			var rect: Rect2 = BoardArt.cell_rect(cell, layout)
			var fill: Color = WarmGardenPalette.CREAM
			if (x + y) % 2 == 1:
				fill = WarmGardenPalette.CREAM_LIGHT
			view.draw_rect(rect, fill)
			view.draw_rect(rect, WarmGardenPalette.CREAM_SHADOW, false, 1.0)
			if view._board != null and view._board.is_blocked(cell):
				_draw_texture_in_rect(view, TX_BLOCKED_CELL, rect)
			if not view._editing_enabled:
				view.draw_rect(rect, Color(WarmGardenPalette.SOIL_DARK, 0.18))


static func _draw_flowers(view: SgBoardView, layout: Dictionary) -> void:
	if view._board == null:
		return
	for flower: Sg.FlowerFixture in view._board.get_flowers():
		var rect: Rect2 = BoardArt.cell_rect(flower.cell, layout)
		var bloomed: bool = bool(view._bloomed_by_cell.get(flower.cell, false))
		var accumulated: int = int(view._accumulated_by_cell.get(flower.cell, Sg.CHANNEL_NONE))
		var flourish_frame: int = -1
		var glow_frame: int = -1
		if view._flourishes.has(flower.cell):
			var flourish = view._flourishes[flower.cell]
			flourish_frame = BoardArt.flourish_frame_for_elapsed(
				flourish.elapsed, flourish.frame_durations_ms
			)
			glow_frame = view._glow_frame_for(flourish.elapsed)
		var info: Dictionary = BoardArt.flower_art_info(
			flower.required_channels, accumulated, bloomed, flourish_frame
		)
		if flourish_frame >= 0:
			if glow_frame >= 0:
				_draw_sheet_frame(view, TX_BLOOM_GLOW, glow_frame, rect)
			_draw_sheet_frame(view, TX_FLOWER_FLOURISH, flourish_frame, rect)
		elif bloomed:
			if bool(view._static_bloom_highlights.get(flower.cell, false)):
				view.draw_rect(
					rect.grow(-2.0), Color(WarmGardenPalette.GOLD_LIGHT, 0.7), false, 2.0
				)
			_draw_texture_in_rect(view, TX_FLOWER_BLOOMED, rect)
		else:
			_draw_texture_in_rect(view, TX_FLOWER_BASE, rect)
			if bool(info["draw_required"]):
				_draw_sheet_frame(view, TX_FLOWER_REQUIRED, int(info["required_frame"]), rect)
			if bool(info["draw_accumulated"]):
				_draw_sheet_frame(view, TX_FLOWER_ACCUMULATED, int(info["accumulated_frame"]), rect)


static func _draw_tiles(view: SgBoardView, layout: Dictionary) -> void:
	if view._board == null:
		return
	for cell: Vector2i in view._board.get_tile_cells():
		var tile: Sg.TileState = view._board.get_tile(cell)
		if tile == null:
			continue
		var rect: Rect2 = BoardArt.cell_rect(cell, layout)
		var center: Vector2 = rect.get_center()
		var gate_active: bool = bool(view._active_gates.get(cell, false))
		var info: Dictionary = BoardArt.tile_art_info(tile.tile_type, tile, gate_active)
		var texture: Texture2D = _texture_for_path(String(info["path"]))
		view.draw_set_transform(center, BoardArt.rotation_radians(tile.rotation), Vector2.ONE)
		var local_rect: Rect2 = Rect2(-rect.size * 0.5, rect.size)
		if bool(info["uses_sheet"]):
			var frame: int = int(info["frame"])
			view.draw_texture_rect_region(
				texture, local_rect, Rect2(frame * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
			)
		elif texture != null:
			view.draw_texture_rect(texture, local_rect, false)
		view.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if tile.locked:
			var marker_rect: Rect2 = locked_marker_rect(rect)
			_draw_texture_in_rect(view, TX_LOCKED_MARKER, marker_rect)


static func _draw_sources(view: SgBoardView, layout: Dictionary) -> void:
	if view._board == null:
		return
	for source: Sg.SourceFixture in view._board.get_sources():
		var rect: Rect2 = BoardArt.cell_rect(source.cell, layout)
		var texture: Texture2D = (
			TX_SOURCE_LIGHT if source.channel == Sg.CHANNEL_LIGHT else TX_SOURCE_WATER
		)
		_draw_texture_in_rect(view, texture, rect)
		var color: Color = BoardArt.side_marker_color(source.channel)
		for side: int in source.sides:
			var marker_center: Vector2 = _side_marker_center(source.cell, side, layout)
			view.draw_circle(marker_center, maxf(2.0, rect.size.x * 0.08), WarmGardenPalette.INK)
			view.draw_circle(marker_center, maxf(1.5, rect.size.x * 0.06), color)


static func _side_marker_center(cell: Vector2i, side: int, layout: Dictionary) -> Vector2:
	var rect: Rect2 = BoardArt.cell_rect(cell, layout)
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


static func _draw_selection_cues(view: SgBoardView, layout: Dictionary) -> void:
	if view._board == null:
		return
	var allowed: Array[Vector2i] = view._allowed_cells()
	for cell: Vector2i in allowed:
		var rect: Rect2 = BoardArt.cell_rect(cell, layout)
		var dot_size: float = maxf(2.0, rect.size.x * 0.12)
		view.draw_rect(
			Rect2(
				rect.position + rect.size * 0.5 - Vector2(dot_size, dot_size) * 0.5,
				Vector2(dot_size, dot_size)
			),
			WarmGardenPalette.LEAF_LIGHT
		)
	if view._has_selection and view._board.is_in_bounds(view._selected_cell):
		var selected_rect: Rect2 = BoardArt.cell_rect(view._selected_cell, layout)
		view.draw_rect(selected_rect.grow(-1.0), WarmGardenPalette.INK, false, 3.0)
		view.draw_rect(selected_rect.grow(-2.5), WarmGardenPalette.GOLD_LIGHT, false, 1.5)
		var tick: float = maxf(3.0, selected_rect.size.x * 0.18)
		view.draw_rect(
			Rect2(selected_rect.position, Vector2(tick, tick)), WarmGardenPalette.GOLD_LIGHT
		)


static func _draw_nudge(view: SgBoardView, layout: Dictionary) -> void:
	if not view._nudge.active:
		return
	var offset: Vector2 = view._nudge_offset()
	var rect: Rect2
	if view._nudge.cell.x >= 0 and view._nudge.cell.y >= 0:
		rect = BoardArt.cell_rect(view._nudge.cell, layout).grow(-1.0)
	else:
		rect = Rect2(Vector2(2.0, 2.0), layout["view_size"] - Vector2(4.0, 4.0))
	rect.position += offset
	var alpha: float = 1.0
	if not view._nudge.static_marker:
		alpha = clampf(1.0 - view._nudge.elapsed / maxf(view._nudge.duration, 0.001), 0.2, 1.0)
	view.draw_rect(rect, Color(WarmGardenPalette.TERRACOTTA_LIGHT, alpha), false, 2.0)


static func _draw_blocks(view: SgBoardView, layout: Dictionary) -> void:
	for block in view._blocks:
		if not view._board or not view._board.is_in_bounds(block.cell):
			continue
		var rect: Rect2 = BoardArt.cell_rect(block.cell, layout)
		var center: Vector2 = rect.get_center()
		var frame: int = 0
		var wobble: Vector2 = Vector2.ZERO
		if not block.static_marker:
			var t: float = clampf(block.elapsed / maxf(block.duration, 0.001), 0.0, 0.999)
			frame = clampi(int(floor(t * 4.0)), 0, 3)
			wobble = Vector2(sin(t * TAU * 1.5) * rect.size.x * 0.08, 0.0)
		var puff_rect: Rect2 = Rect2(rect.position + wobble, rect.size)
		_draw_sheet_frame(view, TX_BLOCKED_PUFF, frame, puff_rect)
		var badge_size: float = maxf(10.0, rect.size.x * 0.42)
		var badge_rect: Rect2 = Rect2(
			rect.position + Vector2(rect.size.x - badge_size, rect.size.y - badge_size),
			Vector2(badge_size, badge_size)
		)
		view.draw_rect(badge_rect.grow(1.0), WarmGardenPalette.INK)
		view.draw_rect(badge_rect, WarmGardenPalette.CREAM_LIGHT)
		var icon_path: String = BoardArt.block_reason_icon_path(block.reason)
		var icon_frame: int = BoardArt.block_reason_icon_frame(block.reason, block.channel)
		_draw_icon_in_rect(view, icon_path, icon_frame, badge_rect.grow(-1.0))
		view.draw_circle(
			center + Vector2(0.0, rect.size.y * 0.42),
			maxf(1.5, rect.size.x * 0.06),
			WarmGardenPalette.TERRACOTTA_LIGHT
		)


static func _draw_pulses(view: SgBoardView, layout: Dictionary) -> void:
	for pulse in view._pulses:
		var from_center: Vector2 = BoardArt.cell_center(pulse.from_cell, layout)
		var target_center: Vector2 = BoardArt.cell_center(pulse.target_cell, layout)
		var pos: Vector2 = from_center.lerp(target_center, pulse.progress)
		var frame: int = 0
		if not pulse.static_marker:
			frame = clampi(int(floor(pulse.progress * 4.0)), 0, 3)
		var rect: Rect2 = pulse_draw_rect(pos, layout)
		var texture: Texture2D = (
			TX_PULSE_LIGHT if pulse.channel == Sg.CHANNEL_LIGHT else TX_PULSE_WATER
		)
		view.draw_texture_rect_region(
			texture, rect, Rect2(frame * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
		)


static func _cue_font(view: SgBoardView) -> Font:
	var font: Font = view.get_theme_font("font", "Label")
	if font == null:
		font = ThemeDB.fallback_font
	return font


static func _cue_rect_free(candidate: Rect2, placed: Array[Rect2]) -> bool:
	for rect: Rect2 in placed:
		if candidate.intersects(rect):
			return false
	return true


static func cue_badge_layout(view: SgBoardView, layout: Dictionary) -> Array[Dictionary]:
	var badges: Array[Dictionary] = []
	if not view._board:
		return badges
	var font: Font = _cue_font(view)
	var view_size: Vector2 = layout["view_size"]
	var max_y: float = maxf(CUE_INSET, view_size.y - CUE_BADGE_HEIGHT - CUE_INSET)
	var placed: Array[Rect2] = []
	for cue in view._cues:
		if not view._board.is_in_bounds(cue.cell):
			continue
		var cell: Rect2 = BoardArt.cell_rect(cue.cell, layout)
		var text: String = view.tr(cue.text_key)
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


static func _draw_signal_cues(view: SgBoardView, layout: Dictionary) -> void:
	var font: Font = _cue_font(view)
	for badge: Dictionary in cue_badge_layout(view, layout):
		var badge_rect: Rect2 = badge["rect"]
		view.draw_rect(badge_rect, Color(WarmGardenPalette.CREAM_LIGHT, 0.96))
		view.draw_rect(badge_rect, WarmGardenPalette.INK, false, 1.0)
		var icon_rect: Rect2 = Rect2(
			badge_rect.position + Vector2(CUE_PADDING, (CUE_BADGE_HEIGHT - CUE_ICON_SIZE) * 0.5),
			Vector2(CUE_ICON_SIZE, CUE_ICON_SIZE)
		)
		_draw_icon_in_rect(view, badge["icon_path"], badge["frame"], icon_rect)
		view.draw_string(
			font,
			Vector2(icon_rect.end.x + CUE_PADDING, badge_rect.position.y + CUE_BADGE_HEIGHT - 5.0),
			badge["text"],
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			CUE_FONT_SIZE,
			WarmGardenPalette.INK
		)


static func _draw_texture_in_rect(view: SgBoardView, texture: Texture2D, rect: Rect2) -> void:
	if texture == null:
		return
	view.draw_texture_rect(texture, rect, false)


static func _draw_sheet_frame(
	view: SgBoardView, texture: Texture2D, frame: int, rect: Rect2
) -> void:
	if texture == null:
		return
	var safe_frame: int = maxi(frame, 0)
	view.draw_texture_rect_region(
		texture, rect, Rect2(safe_frame * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
	)


static func _draw_icon_in_rect(view: SgBoardView, path: String, frame: int, rect: Rect2) -> void:
	var texture: Texture2D = _texture_for_path(path)
	if texture == null:
		return
	if path.ends_with(".sheet.png"):
		_draw_sheet_frame(view, texture, frame, rect)
	else:
		view.draw_texture_rect(texture, rect, false)


static func _texture_for_path(path: String) -> Texture2D:
	if PATH_TEXTURES.has(path):
		return PATH_TEXTURES[path]
	return load(path) as Texture2D
