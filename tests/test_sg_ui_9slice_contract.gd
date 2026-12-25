# gdlint: disable=max-file-lines
extends GdToolsTest

## Phase 3 seam-free 9-slice contracts for in-scope Signal Garden UI textures.
## Pure FileAccess / JSON / PNG-byte checks so the suite needs no import cache.

const Palette := preload("res://common/ui/warm_garden_palette.gd")

const THEME_PATH := "res://common/ui/storybook_theme.tres"
const UI_RECIPE_DIR := "res://art/recipes/ui/"
const UI_ART_DIR := "res://assets/art/ui/"

const UI_PANELS: Array[String] = [
	"ui_panel_storybook",
	"ui_tray_frame",
	"ui_card_header",
	"ui_seed_note",
	"ui_frame_completion",
	"ui_frame_error",
	"ui_sandbox_frame",
	"ui_board_frame",
	"ui_postcard_row",
]
const COMPACT_9SLICE: Dictionary = {
	"ui_scroll_track": Vector2i(24, 24),
	"ui_scroll_grabber": Vector2i(24, 24),
	"ui_scroll_grabber_hover": Vector2i(24, 24),
	"ui_scroll_grabber_pressed": Vector2i(24, 24),
	"ui_slider_track": Vector2i(24, 12),
	"ui_slider_fill": Vector2i(24, 12),
}
const STATIC_UI_SPRITES: Dictionary = {
	"ui_slider_thumb": Vector2i(16, 24),
	"ui_toggle_off": Vector2i(48, 24),
	"ui_toggle_on": Vector2i(48, 24),
	"ui_backdrop_desk": Vector2i(160, 90),
	"ui_stamp_locked": Vector2i(48, 48),
}
const BUTTON_PREFIXES: Array[String] = [
	"ui_btn_primary_",
	"ui_btn_secondary_",
	"ui_btn_destructive_",
	"ui_btn_grow_",
]
const BUTTON_STATES: Array[String] = ["normal", "hover", "pressed", "focus", "disabled"]
const TAB_STATES: Array[String] = ["active", "inactive", "hover", "focus", "disabled"]
const SLOT_STATES: Array[String] = ["normal", "hover", "selected", "focus", "disabled"]

const LEAF_ACCENT: Array[int] = [10, 11, 12, 13]
const GOLD_ACCENT: Array[int] = [17, 18, 19]
const GOLD_FAMILY: Array[int] = [17, 18, 19]
const LEAF_FAMILY: Array[int] = [10, 11, 12, 13]

## Nine-slice margins in pixels: [left, top, right, bottom].
## Mirrors common/ui/storybook_theme.tres texture_margin_* values.
const EXPECTED_MARGINS: Dictionary = {
	"ui_panel_storybook": [12, 12, 12, 12],
	"ui_tray_frame": [14, 14, 14, 14],
	"ui_card_header": [16, 12, 16, 12],
	"ui_seed_note": [16, 14, 16, 14],
	"ui_frame_completion": [20, 20, 20, 20],
	"ui_frame_error": [20, 20, 20, 20],
	"ui_sandbox_frame": [18, 18, 18, 18],
	"ui_board_frame": [18, 18, 18, 18],
	"ui_postcard_row": [12, 12, 12, 12],
	"ui_scroll_track": [4, 4, 4, 4],
	"ui_scroll_grabber": [4, 4, 4, 4],
	"ui_scroll_grabber_hover": [4, 4, 4, 4],
	"ui_scroll_grabber_pressed": [4, 4, 4, 4],
	"ui_slider_track": [4, 4, 4, 4],
	"ui_slider_fill": [4, 4, 4, 4],
	"ui_btn_primary_normal": [14, 14, 14, 14],
	"ui_btn_primary_hover": [14, 14, 14, 14],
	"ui_btn_primary_pressed": [14, 14, 14, 14],
	"ui_btn_primary_focus": [14, 14, 14, 14],
	"ui_btn_primary_disabled": [14, 14, 14, 14],
	"ui_btn_secondary_normal": [14, 14, 14, 14],
	"ui_btn_secondary_hover": [14, 14, 14, 14],
	"ui_btn_secondary_pressed": [14, 14, 14, 14],
	"ui_btn_secondary_focus": [14, 14, 14, 14],
	"ui_btn_secondary_disabled": [14, 14, 14, 14],
	"ui_btn_destructive_normal": [14, 14, 14, 14],
	"ui_btn_destructive_hover": [14, 14, 14, 14],
	"ui_btn_destructive_pressed": [14, 14, 14, 14],
	"ui_btn_destructive_focus": [14, 14, 14, 14],
	"ui_btn_destructive_disabled": [14, 14, 14, 14],
	"ui_btn_grow_normal": [35, 32, 13, 8],
	"ui_btn_grow_hover": [35, 32, 13, 8],
	"ui_btn_grow_pressed": [35, 32, 13, 8],
	"ui_btn_grow_focus": [35, 32, 13, 8],
	"ui_btn_grow_disabled": [35, 32, 13, 8],
	"ui_tab_active": [14, 14, 14, 12],
	"ui_tab_inactive": [14, 14, 14, 12],
	"ui_tab_hover": [14, 14, 14, 12],
	"ui_tab_focus": [14, 14, 14, 12],
	"ui_tab_disabled": [14, 14, 14, 12],
	"ui_slot_normal": [12, 12, 12, 12],
	"ui_slot_hover": [12, 12, 12, 12],
	"ui_slot_selected": [12, 12, 12, 12],
	"ui_slot_focus": [12, 12, 12, 12],
	"ui_slot_disabled": [12, 12, 12, 12],
}

## Ornament accent families per texture, each checked corner-only. Empty arrays
## mark flat disabled states that intentionally carry no corner flourish.
const ORNAMENT_ACCENTS: Dictionary = {
	"ui_panel_storybook": [LEAF_ACCENT, GOLD_ACCENT],
	"ui_tray_frame": [GOLD_ACCENT],
	"ui_card_header": [LEAF_ACCENT],
	"ui_seed_note": [LEAF_ACCENT],
	"ui_frame_completion": [LEAF_ACCENT],
	"ui_frame_error": [GOLD_ACCENT],
	"ui_sandbox_frame": [GOLD_ACCENT],
	"ui_board_frame": [LEAF_ACCENT, GOLD_ACCENT],
	"ui_postcard_row": [LEAF_ACCENT, GOLD_ACCENT],
	"ui_btn_primary_normal": [LEAF_ACCENT],
	"ui_btn_primary_hover": [LEAF_ACCENT],
	"ui_btn_primary_pressed": [LEAF_ACCENT],
	"ui_btn_primary_focus": [LEAF_ACCENT],
	"ui_btn_secondary_normal": [LEAF_ACCENT, GOLD_ACCENT],
	"ui_btn_secondary_hover": [LEAF_ACCENT],
	"ui_btn_secondary_pressed": [LEAF_ACCENT],
	"ui_btn_secondary_focus": [GOLD_ACCENT],
	"ui_btn_destructive_normal": [GOLD_ACCENT],
	"ui_btn_destructive_hover": [GOLD_ACCENT],
	"ui_btn_destructive_pressed": [GOLD_ACCENT],
	# ui_btn_destructive_focus uses a uniform full-perimeter GOLD_LIGHT focus ring.
	"ui_btn_grow_normal": [LEAF_ACCENT],
	"ui_btn_grow_hover": [LEAF_ACCENT],
	"ui_btn_grow_pressed": [LEAF_ACCENT],
	"ui_btn_grow_focus": [LEAF_ACCENT],
	"ui_tab_active": [LEAF_ACCENT],
	"ui_tab_inactive": [LEAF_ACCENT],
	"ui_tab_hover": [LEAF_ACCENT],
	"ui_tab_focus": [GOLD_ACCENT],
	"ui_slot_normal": [LEAF_ACCENT],
	"ui_slot_hover": [LEAF_ACCENT],
	"ui_slot_selected": [LEAF_ACCENT],
	"ui_slot_focus": [GOLD_ACCENT],
}

const DISABLED_TEXTURES: Array[String] = [
	"ui_btn_primary_disabled",
	"ui_btn_secondary_disabled",
	"ui_btn_destructive_disabled",
	"ui_btn_grow_disabled",
	"ui_tab_disabled",
	"ui_slot_disabled",
]
const DISABLED_MUTED_PALETTE: Array[int] = [2, 3, 5, 6]

const EXPECTED_DIMENSIONS: Dictionary = {
	"ui_panel_storybook": Vector2i(48, 48),
	"ui_tray_frame": Vector2i(48, 48),
	"ui_card_header": Vector2i(64, 32),
	"ui_seed_note": Vector2i(64, 48),
	"ui_frame_completion": Vector2i(64, 64),
	"ui_frame_error": Vector2i(64, 64),
	"ui_sandbox_frame": Vector2i(64, 64),
	"ui_board_frame": Vector2i(64, 64),
	"ui_postcard_row": Vector2i(48, 48),
}
const BUTTON_DIMENSIONS: Dictionary = {
	"ui_btn_primary_": Vector2i(48, 48),
	"ui_btn_secondary_": Vector2i(48, 48),
	"ui_btn_destructive_": Vector2i(48, 48),
	"ui_btn_grow_": Vector2i(64, 48),
}
const SOFT_CORNER_OFFSETS: Array[int] = [3, 1, 1, 0, 0]


func test_theme_margins_match_declared_nine_slice_contract() -> void:
	var theme_margins: Dictionary = _theme_margins()
	# All four standalone 9-slice textures are wired directly at runtime
	# (BoardView, PostcardsPage, SgShedSlider) rather than inside storybook_theme.tres.
	var standalone_9slice: Array[String] = [
		"ui_board_frame",
		"ui_postcard_row",
		"ui_slider_track",
		"ui_slider_fill",
	]
	for texture_name: String in _in_scope_names():
		if standalone_9slice.has(texture_name):
			continue
		var png_name: String = texture_name + ".png"
		assert_true(theme_margins.has(png_name), png_name)
		assert_eq(
			theme_margins[png_name],
			EXPECTED_MARGINS[texture_name],
			"%s theme margins match declared 9-slice margins" % texture_name
		)
	for compact_name: String in COMPACT_9SLICE.keys():
		if standalone_9slice.has(compact_name):
			continue
		var png_name: String = compact_name + ".png"
		assert_true(theme_margins.has(png_name), png_name)
		assert_eq(theme_margins[png_name], EXPECTED_MARGINS[compact_name], compact_name)


func test_every_ui_9slice_texture_has_uniform_stretch_bands_and_flat_center() -> void:
	for texture_name: String in _in_scope_names():
		var margins: Array[int] = _margins_for(texture_name)
		var img: Image = _load_png(UI_ART_DIR + texture_name + ".png")
		var width: int = img.get_width()
		var height: int = img.get_height()
		var ml: int = margins[0]
		var mt: int = margins[1]
		var mr: int = margins[2]
		var mb: int = margins[3]
		var label: String = texture_name
		# Top and bottom strips: every row is constant across the horizontal band.
		for y: int in range(0, mt):
			_assert_row_uniform_horizontal(
				img, y, ml, width - mr, "%s top band row %d" % [label, y]
			)
		for y: int in range(height - mb, height):
			_assert_row_uniform_horizontal(
				img, y, ml, width - mr, "%s bottom band row %d" % [label, y]
			)
		# Left and right strips: every column is constant across the vertical band.
		for x: int in range(0, ml):
			_assert_column_uniform_vertical(
				img, x, mt, height - mb, "%s left band col %d" % [label, x]
			)
		for x: int in range(width - mr, width):
			_assert_column_uniform_vertical(
				img, x, mt, height - mb, "%s right band col %d" % [label, x]
			)
		# Center: a single flat color across the whole unstretched interior.
		var center_color: int = img.get_pixel(ml, mt).to_rgba32()
		for y: int in range(mt, height - mb):
			for x: int in range(ml, width - mr):
				assert_eq(
					img.get_pixel(x, y).to_rgba32(),
					center_color,
					"%s flat center pixel (%d,%d)" % [label, x, y]
				)


func test_ornaments_stay_inside_unstretched_corner_regions() -> void:
	for texture_name: String in ORNAMENT_ACCENTS.keys():
		var accent_families: Array = ORNAMENT_ACCENTS[texture_name]
		if accent_families.is_empty():
			continue
		var margins: Array[int] = _margins_for(texture_name)
		var img: Image = _load_png(UI_ART_DIR + texture_name + ".png")
		var width: int = img.get_width()
		var height: int = img.get_height()
		var ml: int = margins[0]
		var mt: int = margins[1]
		var mr: int = margins[2]
		var mb: int = margins[3]
		var corners: Array[Rect2i] = [
			Rect2i(0, 0, ml, mt),
			Rect2i(width - mr, 0, mr, mt),
			Rect2i(0, height - mb, ml, mb),
			Rect2i(width - mr, height - mb, mr, mb),
		]
		for family: Array in accent_families:
			var accent_indices: Array = family
			var corner_pixels: int = 0
			var outside_pixels: int = 0
			for y: int in range(height):
				for x: int in range(width):
					if not accent_indices.has(_pixel_palette_index(img.get_pixel(x, y))):
						continue
					var in_corner: bool = false
					for rect: Rect2i in corners:
						if rect.has_point(Vector2i(x, y)):
							in_corner = true
							break
					if in_corner:
						corner_pixels += 1
					else:
						outside_pixels += 1
			var label: String = "%s family %s" % [texture_name, str(accent_indices)]
			assert_eq(outside_pixels, 0, label + " ornament pixels confined to corners")
			assert_gte(corner_pixels, 4, label + " corner ornaments present")


func test_disabled_ui_textures_stay_flat_and_ornament_free() -> void:
	for texture_name: String in DISABLED_TEXTURES:
		var img: Image = _load_png(UI_ART_DIR + texture_name + ".png")
		for y: int in range(img.get_height()):
			for x: int in range(img.get_width()):
				var pixel: Color = img.get_pixel(x, y)
				if pixel.a <= 0.5:
					continue
				assert_true(
					DISABLED_MUTED_PALETTE.has(_pixel_palette_index(pixel)),
					"%s (%d,%d) disabled muted palette" % [texture_name, x, y]
				)
		assert_eq(_count_family(img, LEAF_FAMILY), 0, texture_name + " no leaf ornaments")
		assert_eq(_count_family(img, GOLD_FAMILY), 0, texture_name + " no gold ornaments")
		var margins: Array[int] = _margins_for(texture_name)
		var width: int = img.get_width()
		var height: int = img.get_height()
		var ml: int = margins[0]
		var mt: int = margins[1]
		var mr: int = margins[2]
		var mb: int = margins[3]
		var bounds: Dictionary = _body_bounds(img)
		var min_x: int = int(bounds["min_x"])
		var min_y: int = int(bounds["min_y"])
		var max_x: int = int(bounds["max_x"])
		var max_y: int = int(bounds["max_y"])
		var center_color: int = img.get_pixel(ml, mt).to_rgba32()
		# Interior corner regions stay flat outside the border/shadow; Grow's
		# top-left corner is the only intentional baked medallion footprint.
		var interior_rects: Array[Rect2i] = [
			Rect2i(min_x + 3, min_y + 3, ml - min_x - 3, mt - min_y - 3),
			Rect2i(
				max(width - mr, min_x + 3),
				min_y + 3,
				max_x - 2 - max(width - mr, min_x + 3),
				mt - min_y - 3
			),
			Rect2i(
				min_x + 3,
				max(height - mb, min_y + 3),
				ml - min_x - 3,
				max_y - 2 - max(height - mb, min_y + 3)
			),
			Rect2i(
				max(width - mr, min_x + 3),
				max(height - mb, min_y + 3),
				max_x - 2 - max(width - mr, min_x + 3),
				max_y - 2 - max(height - mb, min_y + 3)
			),
		]
		for index: int in range(interior_rects.size()):
			if texture_name == "ui_btn_grow_disabled" and index == 0:
				continue
			var rect: Rect2i = interior_rects[index]
			for y: int in range(rect.position.y, rect.end.y):
				for x: int in range(rect.position.x, rect.end.x):
					assert_eq(
						img.get_pixel(x, y).to_rgba32(),
						center_color,
						"%s flat disabled corner %d (%d,%d)" % [texture_name, index, x, y]
					)


func test_ui_textures_use_soft_storybook_rounded_corners() -> void:
	for texture_name: String in _in_scope_names():
		var img: Image = _load_png(UI_ART_DIR + texture_name + ".png")
		var bounds: Dictionary = _body_bounds(img)
		var min_x: int = int(bounds["min_x"])
		var min_y: int = int(bounds["min_y"])
		var max_x: int = int(bounds["max_x"])
		var max_y: int = int(bounds["max_y"])
		var label: String = texture_name
		for offset: int in range(SOFT_CORNER_OFFSETS.size()):
			var expected: int = SOFT_CORNER_OFFSETS[offset]
			var row: int = min_y + offset
			var first_x: int = _first_body_x(img, row, min_x, max_x)
			assert_eq(
				first_x - min_x, expected, "%s top-left row %d soft corner inset" % [label, offset]
			)
			var col: int = min_x + offset
			var first_y: int = _first_body_y(img, col, min_y, max_y)
			assert_eq(
				first_y - min_y, expected, "%s top-left col %d soft corner inset" % [label, offset]
			)
			var last_x: int = _last_body_x(img, row, min_x, max_x)
			assert_eq(
				max_x - last_x, expected, "%s top-right row %d soft corner inset" % [label, offset]
			)
			var tr_x: int = max_x - offset
			var top_y: int = _first_body_y(img, tr_x, min_y, max_y)
			assert_eq(
				top_y - min_y, expected, "%s top-right col %d soft corner inset" % [label, offset]
			)
			var bottom_row: int = max_y - offset
			var left_x: int = _first_body_x(img, bottom_row, min_x, max_x)
			assert_eq(
				left_x - min_x,
				expected,
				"%s bottom-left row %d soft corner inset" % [label, offset]
			)
			var bl_y: int = _last_body_y(img, col, min_y, max_y)
			assert_eq(
				max_y - bl_y, expected, "%s bottom-left col %d soft corner inset" % [label, offset]
			)
			var br_x: int = _last_body_x(img, bottom_row, min_x, max_x)
			assert_eq(
				max_x - br_x, expected, "%s bottom-right row %d soft corner inset" % [label, offset]
			)
			var br_y: int = _last_body_y(img, tr_x, min_y, max_y)
			assert_eq(
				max_y - br_y, expected, "%s bottom-right col %d soft corner inset" % [label, offset]
			)


func test_ui_9slice_state_counts_sizes_and_grow_medallion_preserved() -> void:
	for panel_name: String in UI_PANELS:
		_assert_static_ui_texture(panel_name, EXPECTED_DIMENSIONS[panel_name])
	for prefix: String in BUTTON_PREFIXES:
		var expected_size: Vector2i = BUTTON_DIMENSIONS[prefix]
		assert_eq(
			_recipe_files_with_prefix(prefix).size(), BUTTON_STATES.size(), prefix + " recipe count"
		)
		assert_eq(
			_png_files_with_prefix(prefix).size(), BUTTON_STATES.size(), prefix + " png count"
		)
		for state: String in BUTTON_STATES:
			_assert_static_ui_texture(prefix + state, expected_size)
	assert_eq(_recipe_files_with_prefix("ui_tab_").size(), TAB_STATES.size(), "tab recipe count")
	assert_eq(_png_files_with_prefix("ui_tab_").size(), TAB_STATES.size(), "tab png count")
	for state: String in TAB_STATES:
		_assert_static_ui_texture("ui_tab_" + state, Vector2i(48, 44))
	assert_eq(_recipe_files_with_prefix("ui_slot_").size(), SLOT_STATES.size(), "slot recipe count")
	assert_eq(_png_files_with_prefix("ui_slot_").size(), SLOT_STATES.size(), "slot png count")
	for state: String in SLOT_STATES:
		_assert_static_ui_texture("ui_slot_" + state, Vector2i(48, 48))
	# Baked Grow medallion remains present in the top-left corner and dims when disabled.
	var normal: Image = _load_png(UI_ART_DIR + "ui_btn_grow_normal.png")
	var disabled: Image = _load_png(UI_ART_DIR + "ui_btn_grow_disabled.png")
	var normal_gold: int = _count_family(normal, GOLD_FAMILY)
	var normal_leaf: int = _count_family(normal, LEAF_FAMILY)
	assert_gt(normal_gold, 50, "grow normal gold medallion/face")
	assert_gt(normal_leaf, 10, "grow normal leaf medallion")
	assert_gt(
		normal_gold, _count_family(disabled, GOLD_FAMILY), "grow medallion dims when disabled"
	)
	assert_gte(
		_count_family_in_rect(normal, LEAF_FAMILY, Rect2i(0, 0, 35, 38)), 10, "grow leaf top-left"
	)
	assert_ne(
		FileAccess.get_file_as_bytes(UI_ART_DIR + "ui_btn_grow_normal.png").size(),
		0,
		"grow normal png exists"
	)
	assert_ne(
		_hash_bytes(FileAccess.get_file_as_bytes(UI_ART_DIR + "ui_btn_grow_normal.png")),
		_hash_bytes(FileAccess.get_file_as_bytes(UI_ART_DIR + "ui_btn_grow_disabled.png")),
		"grow normal and disabled differ"
	)


func test_ui_9slice_renders_are_binary_alpha_and_palette_only() -> void:
	var hexes: Dictionary = {}
	for color: Color in Palette.COLORS:
		hexes["#" + color.to_html(false)] = true
	for texture_name: String in _in_scope_names():
		var img: Image = _load_png(UI_ART_DIR + texture_name + ".png")
		for y: int in range(img.get_height()):
			for x: int in range(img.get_width()):
				var pixel: Color = img.get_pixel(x, y)
				if pixel.a == 0.0:
					continue
				assert_eq(pixel.a, 1.0, "%s (%d,%d) binary alpha" % [texture_name, x, y])
				assert_true(
					hexes.has("#" + pixel.to_html(false)),
					"%s (%d,%d) palette-only" % [texture_name, x, y]
				)


func test_compact_9slice_and_static_ui_sprites_are_valid() -> void:
	var hexes: Dictionary = {}
	for color: Color in Palette.COLORS:
		hexes["#" + color.to_html(false)] = true
	for texture_name: String in COMPACT_9SLICE.keys():
		_assert_static_ui_texture(texture_name, COMPACT_9SLICE[texture_name])
		var margins: Array[int] = _margins_for(texture_name)
		var img: Image = _load_png(UI_ART_DIR + texture_name + ".png")
		var width: int = img.get_width()
		var height: int = img.get_height()
		var ml: int = margins[0]
		var mt: int = margins[1]
		var mr: int = margins[2]
		var mb: int = margins[3]
		for y: int in range(0, mt):
			_assert_row_uniform_horizontal(img, y, ml, width - mr, texture_name + " top")
		for y: int in range(height - mb, height):
			_assert_row_uniform_horizontal(img, y, ml, width - mr, texture_name + " bot")
		for x: int in range(0, ml):
			_assert_column_uniform_vertical(img, x, mt, height - mb, texture_name + " left")
		for x: int in range(width - mr, width):
			_assert_column_uniform_vertical(img, x, mt, height - mb, texture_name + " right")
		var center_color: int = img.get_pixel(ml, mt).to_rgba32()
		for y: int in range(mt, height - mb):
			for x: int in range(ml, width - mr):
				assert_eq(img.get_pixel(x, y).to_rgba32(), center_color, texture_name + " center")
		for y: int in range(height):
			for x: int in range(width):
				var pixel: Color = img.get_pixel(x, y)
				if pixel.a == 0.0:
					continue
				assert_eq(pixel.a, 1.0, "%s (%d,%d) binary alpha" % [texture_name, x, y])
				assert_true(
					hexes.has("#" + pixel.to_html(false)),
					"%s (%d,%d) palette-only" % [texture_name, x, y]
				)
	for sprite_name: String in STATIC_UI_SPRITES.keys():
		_assert_static_ui_texture(sprite_name, STATIC_UI_SPRITES[sprite_name])
		var img: Image = _load_png(UI_ART_DIR + sprite_name + ".png")
		for y: int in range(img.get_height()):
			for x: int in range(img.get_width()):
				var pixel: Color = img.get_pixel(x, y)
				if pixel.a == 0.0:
					continue
				assert_eq(pixel.a, 1.0, "%s (%d,%d) binary alpha" % [sprite_name, x, y])
				assert_true(
					hexes.has("#" + pixel.to_html(false)),
					"%s (%d,%d) palette-only" % [sprite_name, x, y]
				)


func _in_scope_names() -> Array[String]:
	var names: Array[String] = []
	names.append_array(UI_PANELS)
	for prefix: String in BUTTON_PREFIXES:
		for state: String in BUTTON_STATES:
			names.append(prefix + state)
	for state: String in TAB_STATES:
		names.append("ui_tab_" + state)
	for state: String in SLOT_STATES:
		names.append("ui_slot_" + state)
	return names


func _margins_for(texture_name: String) -> Array[int]:
	var margins: Array[int] = []
	for value: Variant in EXPECTED_MARGINS[texture_name]:
		margins.append(int(value))
	return margins


func _assert_static_ui_texture(texture_name: String, expected_size: Vector2i) -> void:
	var recipe_path: String = UI_RECIPE_DIR + texture_name + ".px.json"
	var png_path: String = UI_ART_DIR + texture_name + ".png"
	assert_true(FileAccess.file_exists(recipe_path), recipe_path)
	assert_true(FileAccess.file_exists(png_path), png_path)
	assert_false(FileAccess.file_exists(UI_ART_DIR + texture_name + ".sheet.png"), texture_name)
	var recipe: Dictionary = _read_json(recipe_path)
	var meta: Dictionary = recipe["meta"] as Dictionary
	assert_eq(int(meta["width"]), expected_size.x, texture_name + " recipe width")
	assert_eq(int(meta["height"]), expected_size.y, texture_name + " recipe height")
	assert_eq(_png_size(png_path), expected_size, texture_name + " png size")
	assert_false(recipe.has("frames") and not (recipe["frames"] as Array).is_empty(), texture_name)


func _recipe_files_with_prefix(prefix: String) -> Array[String]:
	return _files_with_prefix(UI_RECIPE_DIR, prefix, ".px.json")


func _png_files_with_prefix(prefix: String) -> Array[String]:
	return _files_with_prefix(UI_ART_DIR, prefix, ".png")


func _files_with_prefix(dir_path: String, prefix: String, suffix: String) -> Array[String]:
	var names: Array[String] = []
	for file_name: String in DirAccess.get_files_at(dir_path):
		if file_name.begins_with(prefix) and file_name.ends_with(suffix):
			if file_name.ends_with(".sheet.png"):
				continue
			names.append(file_name)
	return names


func _theme_margins() -> Dictionary:
	var text: String = FileAccess.get_file_as_string(THEME_PATH)
	var ext: Dictionary = {}
	var subs: Dictionary = {}
	var props: Dictionary = {}
	var in_resource: bool = false
	var current_sub: String = ""
	for raw_line: String in text.split("\n"):
		var line: String = raw_line.strip_edges()
		if line.is_empty():
			continue
		if line.begins_with("[ext_resource"):
			var attrs: Dictionary = _attrs(line)
			ext[String(attrs["id"])] = String(attrs["path"]).get_file()
		elif line.begins_with("[sub_resource"):
			var attrs: Dictionary = _attrs(line)
			current_sub = String(attrs["id"])
			subs[current_sub] = {}
		elif line.begins_with("["):
			if line == "[resource]":
				in_resource = true
			current_sub = ""
		elif current_sub != "" or in_resource:
			var eq: int = line.find("=")
			var key: String = line.substr(0, eq).strip_edges()
			var value: String = line.substr(eq + 1).strip_edges()
			if current_sub != "":
				(subs[current_sub] as Dictionary)[key] = value
			else:
				props[key] = value
	var margins_by_texture: Dictionary = {}
	for key: Variant in props.keys():
		var key_text: String = String(key)
		if not key_text.contains("/styles/"):
			continue
		var sub_id: String = _ref_id(String(props[key]), "SubResource")
		var sub_props: Dictionary = subs[sub_id] as Dictionary
		var tex_id: String = _ref_id(String(sub_props["texture"]), "ExtResource")
		var png_name: String = String(ext[tex_id])
		var margins: Array[int] = [
			int(float(sub_props["texture_margin_left"])),
			int(float(sub_props["texture_margin_top"])),
			int(float(sub_props["texture_margin_right"])),
			int(float(sub_props["texture_margin_bottom"])),
		]
		if margins_by_texture.has(png_name):
			assert_eq(
				margins_by_texture[png_name],
				margins,
				"%s margins consistent across styleboxes" % png_name
			)
		else:
			margins_by_texture[png_name] = margins
	return margins_by_texture


func _attrs(line: String) -> Dictionary:
	var result: Dictionary = {}
	var regex := RegEx.new()
	regex.compile('(\\w+)="([^"]*)"')
	for found: RegExMatch in regex.search_all(line):
		result[found.get_string(1)] = found.get_string(2)
	return result


func _ref_id(value: String, prefix: String) -> String:
	var marker: String = prefix + '("'
	var start: int = value.find(marker)
	assert_gte(start, 0, value)
	start += marker.length()
	var finish: int = value.find('"', start)
	assert_gt(finish, start, value)
	return value.substr(start, finish - start)


func _assert_row_uniform_horizontal(
	img: Image, y: int, start_x: int, end_x: int, label: String
) -> void:
	var expected: int = img.get_pixel(start_x, y).to_rgba32()
	for x: int in range(start_x + 1, end_x):
		assert_eq(img.get_pixel(x, y).to_rgba32(), expected, "%s x=%d" % [label, x])


func _assert_column_uniform_vertical(
	img: Image, x: int, start_y: int, end_y: int, label: String
) -> void:
	var expected: int = img.get_pixel(x, start_y).to_rgba32()
	for y: int in range(start_y + 1, end_y):
		assert_eq(img.get_pixel(x, y).to_rgba32(), expected, "%s y=%d" % [label, y])


func _body_bounds(img: Image) -> Dictionary:
	var min_x: int = img.get_width()
	var min_y: int = img.get_height()
	var max_x: int = -1
	var max_y: int = -1
	for y: int in range(img.get_height()):
		for x: int in range(img.get_width()):
			if _body_pixel(img, x, y):
				min_x = mini(min_x, x)
				min_y = mini(min_y, y)
				max_x = maxi(max_x, x)
				max_y = maxi(max_y, y)
	return {"min_x": min_x, "min_y": min_y, "max_x": max_x, "max_y": max_y}


## Excludes the 2px right/bottom drop shadow (BARK on enabled, SOIL on disabled)
## so the rounded silhouette is measured on the body outline.
func _body_pixel(img: Image, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return false
	var pixel: Color = img.get_pixel(x, y)
	if pixel.a <= 0.5:
		return false
	var hex: String = "#" + pixel.to_html(false)
	return hex != "#" + Palette.BARK.to_html(false) and hex != "#" + Palette.SOIL.to_html(false)


func _first_body_x(img: Image, y: int, start_x: int, end_x: int) -> int:
	var x: int = start_x
	while x <= end_x and not _body_pixel(img, x, y):
		x += 1
	return x


func _last_body_x(img: Image, y: int, start_x: int, end_x: int) -> int:
	var x: int = end_x
	while x >= start_x and not _body_pixel(img, x, y):
		x -= 1
	return x


func _first_body_y(img: Image, x: int, start_y: int, end_y: int) -> int:
	var y: int = start_y
	while y <= end_y and not _body_pixel(img, x, y):
		y += 1
	return y


func _last_body_y(img: Image, x: int, start_y: int, end_y: int) -> int:
	var y: int = end_y
	while y >= start_y and not _body_pixel(img, x, y):
		y -= 1
	return y


func _count_family(img: Image, indices: Array[int]) -> int:
	var hexes: Dictionary = {}
	for index: int in indices:
		hexes["#" + Palette.COLORS[index].to_html(false)] = true
	var count: int = 0
	for y: int in range(img.get_height()):
		for x: int in range(img.get_width()):
			var pixel: Color = img.get_pixel(x, y)
			if pixel.a > 0.5 and hexes.has("#" + pixel.to_html(false)):
				count += 1
	return count


func _count_family_in_rect(img: Image, indices: Array[int], rect: Rect2i) -> int:
	var hexes: Dictionary = {}
	for index: int in indices:
		hexes["#" + Palette.COLORS[index].to_html(false)] = true
	var count: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var pixel: Color = img.get_pixel(x, y)
			if pixel.a > 0.5 and hexes.has("#" + pixel.to_html(false)):
				count += 1
	return count


func _pixel_palette_index(pixel: Color) -> int:
	if pixel.a <= 0.5:
		return -1
	var hex: String = "#" + pixel.to_html(false)
	for index: int in range(Palette.COLORS.size()):
		if "#" + Palette.COLORS[index].to_html(false) == hex:
			return index
	return -1


func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(parsed is Dictionary, path)
	return parsed as Dictionary


func _png_size(path: String) -> Vector2i:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	assert_gte(bytes.size(), 24, path)
	var width: int = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19]
	var height: int = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23]
	return Vector2i(width, height)


func _load_png(path: String) -> Image:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var img := Image.new()
	var err: int = img.load_png_from_buffer(bytes)
	assert_eq(err, OK, path)
	return img


func _hash_bytes(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()
