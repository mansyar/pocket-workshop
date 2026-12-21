extends Node2D

## Custom-drawn storybook-garden boot title card (640x360 design space).
##
## Static and non-interactive. Player-facing text is read from translation keys
## and the typography comes from the bundled Pixelify Sans theme stub.

const PALETTE := preload("res://common/ui/warm_garden_palette.gd")
const THEME_PATH: String = "res://common/ui/storybook_theme.tres"
const MOTIF_TEXTURE_PATH: String = "res://assets/art/boot/seed_sprout_motif.png"

const DESIGN_SIZE: Vector2 = Vector2(640.0, 360.0)

const TEXT_TITLE_KEY: StringName = &"BOOT_TITLE"
const TEXT_SUBTITLE_KEY: StringName = &"BOOT_SUBTITLE"
const TEXT_NOTE_KEY: StringName = &"BOOT_NOTE"

const TITLE_FONT_SIZE: int = 44
const SUBTITLE_FONT_SIZE: int = 24
const NOTE_FONT_SIZE: int = 16

const PANEL_RECT: Rect2 = Rect2(84.0, 28.0, 472.0, 302.0)
const PANEL_RADIUS: int = 12
const MEDALLION_CENTER: Vector2 = Vector2(320.0, 86.0)
const MOTIF_SIZE: float = 64.0
const MOTIF_TOP_LEFT: Vector2 = Vector2(288.0, 52.0)

const TITLE_BASELINE_Y: float = 181.0
const TITLE_SHADOW_OFFSET: Vector2 = Vector2(2.0, 2.0)
const DIVIDER_Y: float = 200.0
const SUBTITLE_BASELINE_Y: float = 235.0
const NOTE_PILL_RECT: Rect2 = Rect2(220.0, 274.0, 200.0, 32.0)
const NOTE_PILL_RADIUS: int = 14
const NOTE_BASELINE_Y: float = 296.0

const SUN_CENTER: Vector2 = Vector2(594.0, 46.0)

var _storybook_theme: Theme = null
var _motif_texture: Texture2D = null


func _ready() -> void:
	_storybook_theme = load(THEME_PATH) as Theme
	_motif_texture = load(MOTIF_TEXTURE_PATH) as Texture2D
	queue_redraw()


func _draw() -> void:
	_draw_garden_backdrop()
	_draw_storybook_panel()
	_draw_panel_sprigs()
	_draw_motif_medallion()
	_draw_divider()
	_draw_boot_text()


func _draw_garden_backdrop() -> void:
	draw_rect(Rect2(Vector2.ZERO, DESIGN_SIZE), PALETTE.WATER_LIGHT, true)
	_draw_sun()
	_draw_cloud(Vector2(48.0, 52.0), 1.0)
	_draw_cloud(Vector2(594.0, 112.0), 0.8)
	# Rolling garden hills behind the card, then a foreground lawn strip.
	_draw_pixel_ellipse(Vector2(70.0, 372.0), 250.0, 92.0, PALETTE.LEAF_LIGHT)
	_draw_pixel_ellipse(Vector2(590.0, 376.0), 250.0, 88.0, PALETTE.LEAF)
	draw_rect(Rect2(0.0, 335.0, DESIGN_SIZE.x, 2.0), PALETTE.LEAF, true)
	draw_rect(Rect2(0.0, 337.0, DESIGN_SIZE.x, DESIGN_SIZE.y - 337.0), PALETTE.LEAF_DEEP, true)
	_draw_garden_details()


func _draw_sun() -> void:
	_draw_pixel_circle(SUN_CENTER, 28.0, PALETTE.GOLD_LIGHT)
	_draw_pixel_circle(SUN_CENTER, 19.0, PALETTE.GOLD)
	_draw_pixel_circle(SUN_CENTER + Vector2(-6.0, -6.0), 7.0, PALETTE.GOLD_LIGHT)
	draw_rect(Rect2(SUN_CENTER.x - 2.0, SUN_CENTER.y - 40.0, 4.0, 8.0), PALETTE.GOLD, true)
	draw_rect(Rect2(SUN_CENTER.x - 2.0, SUN_CENTER.y + 33.0, 4.0, 8.0), PALETTE.GOLD, true)
	draw_rect(Rect2(SUN_CENTER.x + 34.0, SUN_CENTER.y - 2.0, 7.0, 4.0), PALETTE.GOLD, true)
	draw_rect(Rect2(SUN_CENTER.x - 41.0, SUN_CENTER.y - 2.0, 7.0, 4.0), PALETTE.GOLD, true)


func _draw_cloud(center: Vector2, scale_factor: float) -> void:
	var puff_a := Vector2(-14.0, 2.0) * scale_factor
	var puff_b := Vector2(0.0, -5.0) * scale_factor
	var puff_c := Vector2(15.0, 2.0) * scale_factor
	_draw_pixel_circle(center + puff_a, 11.0 * scale_factor, PALETTE.CREAM_LIGHT)
	_draw_pixel_circle(center + puff_b, 14.0 * scale_factor, PALETTE.CREAM_LIGHT)
	_draw_pixel_circle(center + puff_c, 10.0 * scale_factor, PALETTE.CREAM_LIGHT)
	draw_rect(
		Rect2(
			center.x - 25.0 * scale_factor,
			center.y + 2.0 * scale_factor,
			50.0 * scale_factor,
			9.0 * scale_factor
		),
		PALETTE.CREAM_LIGHT,
		true
	)
	draw_rect(
		Rect2(
			center.x - 18.0 * scale_factor,
			center.y + 10.0 * scale_factor,
			38.0 * scale_factor,
			3.0 * scale_factor
		),
		PALETTE.CREAM_SHADOW,
		true
	)


func _draw_garden_details() -> void:
	# Grass tufts and tiny flowers in the side margins and along the bottom.
	draw_rect(Rect2(16.0, 340.0, 2.0, 10.0), PALETTE.LEAF_LIGHT, true)
	draw_rect(Rect2(21.0, 335.0, 2.0, 15.0), PALETTE.SPROUT_GLOW, true)
	draw_rect(Rect2(26.0, 342.0, 2.0, 8.0), PALETTE.LEAF_LIGHT, true)
	draw_rect(Rect2(616.0, 341.0, 2.0, 9.0), PALETTE.LEAF_LIGHT, true)
	draw_rect(Rect2(610.0, 337.0, 2.0, 13.0), PALETTE.SPROUT_GLOW, true)
	draw_rect(Rect2(605.0, 343.0, 2.0, 7.0), PALETTE.LEAF, true)
	_draw_tiny_flower(Vector2(44.0, 348.0), PALETTE.TERRACOTTA_LIGHT, PALETTE.GOLD_LIGHT)
	_draw_tiny_flower(Vector2(598.0, 349.0), PALETTE.CREAM_LIGHT, PALETTE.GOLD)
	_draw_tiny_flower(Vector2(70.0, 306.0), PALETTE.GOLD_LIGHT, PALETTE.GOLD_DEEP)
	_draw_tiny_flower(Vector2(572.0, 308.0), PALETTE.CREAM_LIGHT, PALETTE.GOLD)


func _draw_tiny_flower(center: Vector2, petal: Color, heart: Color) -> void:
	draw_rect(Rect2(center.x - 2.0, center.y - 6.0, 4.0, 4.0), petal, true)
	draw_rect(Rect2(center.x - 2.0, center.y + 2.0, 4.0, 4.0), petal, true)
	draw_rect(Rect2(center.x - 6.0, center.y - 2.0, 4.0, 4.0), petal, true)
	draw_rect(Rect2(center.x + 2.0, center.y - 2.0, 4.0, 4.0), petal, true)
	draw_rect(Rect2(center.x - 2.0, center.y - 2.0, 4.0, 4.0), heart, true)


func _draw_storybook_panel() -> void:
	# Offset printed shadow, ink border, warm paper fill, and a soft inner rule.
	_draw_pixel_rounded_rect(
		Rect2(PANEL_RECT.position + Vector2(5.0, 6.0), PANEL_RECT.size),
		PANEL_RADIUS,
		PALETTE.LEAF_DEEP
	)
	_draw_pixel_rounded_rect(PANEL_RECT, PANEL_RADIUS, PALETTE.INK)
	_draw_pixel_rounded_rect(PANEL_RECT.grow(-2.0), PANEL_RADIUS - 2, PALETTE.CREAM_LIGHT)
	_draw_pixel_rounded_rect(PANEL_RECT.grow(-8.0), PANEL_RADIUS - 5, PALETTE.CREAM_SHADOW)
	_draw_pixel_rounded_rect(PANEL_RECT.grow(-9.0), PANEL_RADIUS - 6, PALETTE.CREAM_LIGHT)


func _draw_panel_sprigs() -> void:
	# Sparse leaf sprigs tucked into the four inside corners of the card.
	draw_line(Vector2(99.0, 45.0), Vector2(126.0, 56.0), PALETTE.LEAF_DEEP, 2.0)
	_draw_pixel_leaf(
		Vector2(108.0, 41.0), 11.0, 4.2, -0.30, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)
	_draw_pixel_leaf(Vector2(119.0, 55.0), 11.0, 4.2, 0.45, PALETTE.LEAF, PALETTE.LEAF_LIGHT)
	_draw_pixel_leaf(Vector2(103.0, 54.0), 8.0, 3.2, 1.00, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW)

	draw_line(Vector2(541.0, 45.0), Vector2(514.0, 56.0), PALETTE.LEAF_DEEP, 2.0)
	_draw_pixel_leaf(
		Vector2(532.0, 41.0), 11.0, 4.2, PI + 0.30, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)
	_draw_pixel_leaf(Vector2(521.0, 55.0), 11.0, 4.2, PI - 0.45, PALETTE.LEAF, PALETTE.LEAF_LIGHT)
	_draw_pixel_leaf(
		Vector2(537.0, 54.0), 8.0, 3.2, PI - 1.00, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)

	draw_line(Vector2(100.0, 315.0), Vector2(123.0, 307.0), PALETTE.LEAF_DEEP, 2.0)
	_draw_pixel_leaf(
		Vector2(112.0, 305.0), 9.0, 3.6, -0.75, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)
	_draw_pixel_leaf(Vector2(113.0, 315.0), 8.0, 3.2, 0.25, PALETTE.LEAF, PALETTE.LEAF_LIGHT)

	draw_line(Vector2(540.0, 315.0), Vector2(517.0, 307.0), PALETTE.LEAF_DEEP, 2.0)
	_draw_pixel_leaf(
		Vector2(528.0, 305.0), 9.0, 3.6, PI + 0.75, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)
	_draw_pixel_leaf(Vector2(527.0, 315.0), 8.0, 3.2, PI - 0.25, PALETTE.LEAF, PALETTE.LEAF_LIGHT)


func _draw_motif_medallion() -> void:
	_draw_pixel_circle(MEDALLION_CENTER, 50.0, PALETTE.INK)
	_draw_pixel_circle(MEDALLION_CENTER, 47.0, PALETTE.WATER_LIGHT)
	if _motif_texture != null:
		draw_texture_rect(
			_motif_texture,
			Rect2(MOTIF_TOP_LEFT, Vector2(MOTIF_SIZE, MOTIF_SIZE)),
			false,
			Color.WHITE
		)
	# Small leaf sprays flanking the medallion.
	draw_line(Vector2(266.0, 98.0), Vector2(248.0, 102.0), PALETTE.LEAF_DEEP, 2.0)
	_draw_pixel_leaf(
		Vector2(251.0, 90.0), 10.0, 4.0, -PI + 0.30, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)
	_draw_pixel_leaf(Vector2(248.0, 102.0), 10.0, 4.0, PI - 0.35, PALETTE.LEAF, PALETTE.LEAF_LIGHT)
	_draw_pixel_leaf(
		Vector2(241.0, 111.0), 7.0, 3.0, PI - 0.50, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)

	draw_line(Vector2(374.0, 98.0), Vector2(392.0, 102.0), PALETTE.LEAF_DEEP, 2.0)
	_draw_pixel_leaf(
		Vector2(389.0, 90.0), 10.0, 4.0, -0.30, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW
	)
	_draw_pixel_leaf(Vector2(392.0, 102.0), 10.0, 4.0, 0.35, PALETTE.LEAF, PALETTE.LEAF_LIGHT)
	_draw_pixel_leaf(Vector2(399.0, 111.0), 7.0, 3.0, 0.50, PALETTE.LEAF_LIGHT, PALETTE.SPROUT_GLOW)


func _draw_divider() -> void:
	var center := Vector2(DESIGN_SIZE.x * 0.5, DIVIDER_Y)
	draw_rect(Rect2(176.0, DIVIDER_Y - 1.0, 108.0, 2.0), PALETTE.LEAF, true)
	draw_rect(Rect2(356.0, DIVIDER_Y - 1.0, 108.0, 2.0), PALETTE.LEAF, true)
	draw_rect(Rect2(172.0, DIVIDER_Y - 2.0, 4.0, 4.0), PALETTE.GOLD, true)
	draw_rect(Rect2(464.0, DIVIDER_Y - 2.0, 4.0, 4.0), PALETTE.GOLD, true)
	_draw_pixel_diamond(center, 8, PALETTE.INK)
	_draw_pixel_diamond(center, 6, PALETTE.TERRACOTTA)
	draw_rect(Rect2(center.x - 3.0, center.y - 4.0, 3.0, 3.0), PALETTE.TERRACOTTA_LIGHT, true)


func _draw_boot_text() -> void:
	var font: Font = ThemeDB.fallback_font
	if _storybook_theme != null and _storybook_theme.default_font != null:
		font = _storybook_theme.default_font
	var title: String = tr(TEXT_TITLE_KEY)
	var subtitle: String = tr(TEXT_SUBTITLE_KEY)
	var note: String = tr(TEXT_NOTE_KEY)

	var title_size: Vector2 = font.get_string_size(
		title, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_FONT_SIZE
	)
	var title_pos := Vector2(round((DESIGN_SIZE.x - title_size.x) * 0.5), TITLE_BASELINE_Y)
	draw_string(
		font,
		title_pos + TITLE_SHADOW_OFFSET,
		title,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		TITLE_FONT_SIZE,
		PALETTE.CREAM_SHADOW
	)
	draw_string(font, title_pos, title, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_FONT_SIZE, PALETTE.INK)

	var subtitle_size: Vector2 = font.get_string_size(
		subtitle, HORIZONTAL_ALIGNMENT_LEFT, -1, SUBTITLE_FONT_SIZE
	)
	var subtitle_pos := Vector2(round((DESIGN_SIZE.x - subtitle_size.x) * 0.5), SUBTITLE_BASELINE_Y)
	draw_rect(
		Rect2(subtitle_pos.x - 20.0, SUBTITLE_BASELINE_Y - 10.0, 4.0, 4.0), PALETTE.GOLD, true
	)
	draw_rect(
		Rect2(subtitle_pos.x + subtitle_size.x + 16.0, SUBTITLE_BASELINE_Y - 10.0, 4.0, 4.0),
		PALETTE.GOLD,
		true
	)
	draw_string(
		font,
		subtitle_pos,
		subtitle,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		SUBTITLE_FONT_SIZE,
		PALETTE.LEAF_DEEP
	)

	_draw_note_pill(font, note)


func _draw_note_pill(font: Font, note: String) -> void:
	_draw_pixel_rounded_rect(
		Rect2(NOTE_PILL_RECT.position + Vector2(2.0, 2.0), NOTE_PILL_RECT.size),
		NOTE_PILL_RADIUS,
		PALETTE.CREAM_SHADOW
	)
	_draw_pixel_rounded_rect(NOTE_PILL_RECT, NOTE_PILL_RADIUS, PALETTE.INK)
	_draw_pixel_rounded_rect(NOTE_PILL_RECT.grow(-2.0), NOTE_PILL_RADIUS - 2, PALETTE.CREAM)
	var note_size: Vector2 = font.get_string_size(
		note, HORIZONTAL_ALIGNMENT_LEFT, -1, NOTE_FONT_SIZE
	)
	var note_pos := Vector2(round((DESIGN_SIZE.x - note_size.x) * 0.5), NOTE_BASELINE_Y)
	draw_rect(Rect2(234.0, NOTE_PILL_RECT.position.y + 14.0, 4.0, 4.0), PALETTE.LEAF, true)
	draw_rect(Rect2(402.0, NOTE_PILL_RECT.position.y + 14.0, 4.0, 4.0), PALETTE.TERRACOTTA, true)
	draw_string(font, note_pos, note, HORIZONTAL_ALIGNMENT_LEFT, -1, NOTE_FONT_SIZE, PALETTE.BARK)


func _draw_pixel_rounded_rect(rect: Rect2, radius: int, color: Color) -> void:
	var width: int = int(round(rect.size.x))
	var height: int = int(round(rect.size.y))
	var left: int = int(round(rect.position.x))
	var top: int = int(round(rect.position.y))
	for row: int in range(height):
		var inset: int = _corner_inset(row, height, radius)
		var row_width: int = width - inset * 2
		if row_width <= 0:
			continue
		draw_rect(Rect2(left + inset, top + row, row_width, 1), color, true)


func _corner_inset(row: int, height: int, radius: int) -> int:
	if radius <= 0:
		return 0
	var distance: int = mini(row, height - 1 - row)
	if distance >= radius:
		return 0
	var remaining: float = float(radius * radius - (radius - distance) * (radius - distance))
	return int(ceil(float(radius) - sqrt(maxf(remaining, 0.0))))


func _draw_pixel_circle(center: Vector2, radius: float, color: Color) -> void:
	var limit: int = int(ceil(radius))
	for offset_y: int in range(-limit, limit + 1):
		var remaining: float = radius * radius - float(offset_y * offset_y)
		if remaining < 0.0:
			continue
		var half_width: int = int(floor(sqrt(remaining)))
		draw_rect(
			Rect2(center.x - half_width, center.y + offset_y, half_width * 2 + 1, 1), color, true
		)


func _draw_pixel_ellipse(
	center: Vector2, half_width: float, half_height: float, color: Color
) -> void:
	var top: int = int(floor(center.y - half_height))
	var bottom: int = int(ceil(center.y + half_height))
	for y: int in range(top, bottom + 1):
		var relative_y: float = (float(y) - center.y) / half_height
		var remaining: float = 1.0 - relative_y * relative_y
		if remaining < 0.0:
			continue
		var half: int = int(floor(half_width * sqrt(remaining)))
		draw_rect(Rect2(center.x - half, y, half * 2 + 1, 1), color, true)


func _draw_pixel_diamond(center: Vector2, radius: int, color: Color) -> void:
	for offset_y: int in range(-radius, radius + 1):
		var half: int = radius - absi(offset_y)
		draw_rect(Rect2(center.x - half, center.y + offset_y, half * 2 + 1, 1), color, true)


func _draw_pixel_leaf(
	center: Vector2,
	half_length: float,
	half_width: float,
	angle: float,
	fill: Color,
	highlight: Color
) -> void:
	var cos_angle: float = cos(angle)
	var sin_angle: float = sin(angle)
	var reach: int = int(ceil(half_length)) + 2
	var cells: Dictionary[Vector2i, Vector2i] = {}
	for offset_y: int in range(-reach, reach + 1):
		for offset_x: int in range(-reach, reach + 1):
			var along: float = offset_x * cos_angle + offset_y * sin_angle
			var across: float = -offset_x * sin_angle + offset_y * cos_angle
			var normalized: float = (along * along) / (half_length * half_length)
			normalized += (across * across) / (half_width * half_width)
			if normalized <= 1.0:
				cells[Vector2i(int(center.x) + offset_x, int(center.y) + offset_y)] = Vector2i(
					int(along), int(across)
				)
	var neighbors: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)
	]
	var outline: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		for step: Vector2i in neighbors:
			var neighbor: Vector2i = cell + step
			if not cells.has(neighbor):
				outline[neighbor] = true
	for cell: Vector2i in outline:
		draw_rect(Rect2(cell.x, cell.y, 1, 1), PALETTE.INK, true)
	for cell: Vector2i in cells:
		var local: Vector2i = cells[cell]
		var cell_color: Color = fill
		if local.y < 0 and local.y > -int(half_width * 0.8) and local.x < int(half_length * 0.35):
			cell_color = highlight
		draw_rect(Rect2(cell.x, cell.y, 1, 1), cell_color, true)
