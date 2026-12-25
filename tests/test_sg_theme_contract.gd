extends GdToolsTest

## Phase 2 Storybook Garden Theme contract checks.
## Primary checks parse common/ui/storybook_theme.tres text and PNG headers directly,
## so they stay valid before Godot has built its import cache. Runtime lookups run
## when the resource cache is available.

const Palette := preload("res://common/ui/warm_garden_palette.gd")

const THEME_PATH := "res://common/ui/storybook_theme.tres"
const FONT_PATH := "res://assets/fonts/PixelifySans-Regular.ttf"
const UI_ART_DIR := "res://assets/art/ui/"

const PANEL_VARIATIONS: Dictionary = {
	"StorybookPanel": "ui_panel_storybook.png",
	"TrayPanel": "ui_tray_frame.png",
	"SeedNotePanel": "ui_seed_note.png",
	"HeaderPanel": "ui_card_header.png",
	"CompletionPanel": "ui_frame_completion.png",
	"ErrorPanel": "ui_frame_error.png",
	"SandboxPanel": "ui_sandbox_frame.png",
}

const BUTTON_STATES: Array[String] = [
	"normal", "hover", "pressed", "hover_pressed", "disabled", "focus"
]
const BUTTON_PREFIXES: Dictionary = {
	"Button": "ui_btn_secondary",
	"SecondaryButton": "ui_btn_secondary",
	"PrimaryButton": "ui_btn_primary",
	"DestructiveButton": "ui_btn_destructive",
	"GrowButton": "ui_btn_grow",
	"IconButton": "ui_btn_secondary",
}
const SCROLLBAR_STYLES: Dictionary = {
	"scroll": "ui_scroll_track.png",
	"scroll_focus": "ui_scroll_track.png",
	"grabber": "ui_scroll_grabber.png",
	"grabber_highlight": "ui_scroll_grabber_hover.png",
	"grabber_pressed": "ui_scroll_grabber_pressed.png",
}
const OPENTYPE_LIGA := "1818847073"
const OPENTYPE_CLIG := "1668049249"
const TAB_STATES: Array[String] = [
	"normal", "hover", "pressed", "hover_pressed", "disabled", "focus", "selected"
]
const SLOT_STATES: Array[String] = [
	"normal", "hover", "pressed", "hover_pressed", "disabled", "focus", "selected"
]

var _parse_cache: Dictionary = {}


func test_theme_text_keeps_boot_font_invariants() -> void:
	var text: String = FileAccess.get_file_as_string(THEME_PATH)
	assert_string_contains(text, 'type="Theme"')
	assert_string_contains(text, "res://assets/fonts/PixelifySans-Regular.ttf")
	assert_string_contains(text, 'type="FontVariation"')
	assert_string_contains(text, "default_font =")
	assert_string_contains(text, "default_font_size = 16")
	var theme: Dictionary = _theme()
	var font_sub_id: String = _ref_id(String(theme["props"]["default_font"]), "SubResource")
	assert_true((theme["subs"] as Dictionary).has(font_sub_id), "FontVariation sub_resource")
	var font_sub: Dictionary = theme["subs"][font_sub_id]
	assert_eq(String(font_sub["type"]), "FontVariation")
	var base_ref: String = _ref_id(String(font_sub["props"]["base_font"]), "ExtResource")
	assert_eq(String(theme["ext"][base_ref]["path"]), FONT_PATH)
	var features_text: String = _subresource_block_text(text, font_sub_id)
	assert_string_contains(features_text, OPENTYPE_LIGA + ": 0", "liga disabled")
	assert_string_contains(features_text, OPENTYPE_CLIG + ": 0", "clig disabled")
	assert_eq(int(String(theme["props"]["default_font_size"])), 16)
	assert_true(FileAccess.file_exists(FONT_PATH))
	assert_gte(FileAccess.get_file_as_bytes(FONT_PATH).size(), 1000)


func test_scrollbars_and_destructive_button_styles_are_themed() -> void:
	var theme: Dictionary = _theme()
	for sb_type: String in ["VScrollBar", "HScrollBar"]:
		for key: String in SCROLLBAR_STYLES.keys():
			assert_stylebox_texture(theme, sb_type, key, String(SCROLLBAR_STYLES[key]))
	assert_eq(_variation_base(theme, "DestructiveButton"), "Button")
	# Verify DestructiveButton WCAG AA >= 4.5:1 text contrast on interior fills.
	assert_gte(_contrast(Palette.INK, Palette.TERRACOTTA), 4.5, "INK on TERRA")
	assert_gte(_contrast(Palette.INK, Palette.TERRACOTTA_LIGHT), 4.5, "INK on TERRA_LIGHT")
	assert_gte(_contrast(Palette.BARK, Palette.CREAM_SHADOW), 4.5, "BARK on CREAM_SHADOW")
	# Verify GrowButton vertical margins fit <= 44px CTA height without bevel warping.
	for state: String in BUTTON_STATES:
		var grow_sb: Dictionary = _stylebox_for(theme, "GrowButton", state)
		var mt: float = float(grow_sb["props"]["texture_margin_top"])
		var mb: float = float(grow_sb["props"]["texture_margin_bottom"])
		assert_lte(mt + mb, 44.0, "GrowButton " + state + " margins fit 44px")
		assert_eq(mt, 32.0, "GrowButton " + state + " top margin")


func test_panels_and_named_panel_variations_are_9_slice_textured() -> void:
	var theme: Dictionary = _theme()
	assert_stylebox_texture(theme, "Panel", "panel", "ui_panel_storybook.png")
	assert_stylebox_texture(theme, "PanelContainer", "panel", "ui_panel_storybook.png")
	for variation: String in PANEL_VARIATIONS.keys():
		assert_eq(_variation_base(theme, variation), "PanelContainer", variation)
		assert_stylebox_texture(theme, variation, "panel", String(PANEL_VARIATIONS[variation]))


func test_storybook_panel_texture_margins_keep_corner_vines_unstretched() -> void:
	# The 48x48 ui_panel_storybook.png uses soft 5px rounded corners and 4x4
	# leaf/gold corner vines at (5..9) and (36..40). A 12px 9-slice margin keeps
	# every vine pixel inside an unstretched corner and the center flat.
	var theme: Dictionary = _theme()
	var panel_types: Array[String] = [
		"StorybookPanel",
		"Panel",
		"PanelContainer",
		"TabContainer",
		"TooltipPanel",
	]
	for type_name: String in panel_types:
		var sb: Dictionary = _stylebox_for(theme, type_name, "panel")
		for side: String in ["left", "top", "right", "bottom"]:
			var margin: float = float(sb["props"]["texture_margin_" + side])
			assert_eq(margin, 12.0, type_name + " " + side)
	var png_size: Vector2i = _png_size(UI_ART_DIR + "ui_panel_storybook.png")
	assert_eq(png_size, Vector2i(48, 48))
	var image: Image = Image.new()
	var load_err: Error = image.load_png_from_buffer(
		FileAccess.get_file_as_bytes(UI_ART_DIR + "ui_panel_storybook.png")
	)
	assert_eq(load_err, OK, "ui_panel_storybook.png loads")
	var accent_colors: Array[Color] = [
		Palette.LEAF_DEEP,
		Palette.LEAF,
		Palette.LEAF_LIGHT,
		Palette.GOLD_DEEP,
	]
	var corner_pixels: int = 0
	for y: int in range(png_size.y):
		for x: int in range(png_size.x):
			if not accent_colors.has(image.get_pixel(x, y)):
				continue
			var in_corner_x: bool = x < 12 or x >= png_size.x - 12
			var in_corner_y: bool = y < 12 or y >= png_size.y - 12
			assert_true(in_corner_x and in_corner_y, "vine pixel (%d,%d) in corner" % [x, y])
			corner_pixels += 1
	assert_gte(corner_pixels, 4, "corner vine pixels present")


func test_button_variations_define_every_state_and_44px_targets() -> void:
	var theme: Dictionary = _theme()
	for type_name: String in BUTTON_PREFIXES.keys():
		if type_name != "Button":
			assert_eq(_variation_base(theme, type_name), "Button", type_name)
		var prefix: String = String(BUTTON_PREFIXES[type_name])
		for state: String in BUTTON_STATES:
			var expected_suffix: String = state
			if state == "hover_pressed":
				expected_suffix = "pressed"
			assert_stylebox_texture(
				theme, type_name, state, prefix + "_" + expected_suffix + ".png"
			)
		var normal_sb: Dictionary = _stylebox_for(theme, type_name, "normal")
		var tex_size: Vector2i = _png_size(UI_ART_DIR + prefix + "_normal.png")
		assert_gte(tex_size.x, 44, type_name)
		assert_gte(tex_size.y, 44, type_name)
		var font_size: int = _font_size(theme, type_name)
		var icon_max: int = _constant(theme, type_name, "icon_max_width")
		if type_name == "SlotButton":
			assert_gte(
				_content_margin(normal_sb, "top") + _content_margin(normal_sb, "bottom") + 32,
				44,
				type_name
			)
			assert_gte(
				_content_margin(normal_sb, "left") + _content_margin(normal_sb, "right") + 32,
				44,
				type_name
			)
		elif type_name == "IconButton":
			assert_gte(icon_max, 24, type_name)
			assert_gte(
				_content_margin(normal_sb, "top") + _content_margin(normal_sb, "bottom") + icon_max,
				44,
				type_name
			)
			# Horizontal chrome is compact so three actions fit the 376px action row;
			# scene buttons enforce the 44px minimum target via custom_minimum_size.
			assert_gte(
				_content_margin(normal_sb, "left") + _content_margin(normal_sb, "right") + icon_max,
				32,
				type_name
			)
		else:
			assert_gte(
				(
					_content_margin(normal_sb, "top")
					+ _content_margin(normal_sb, "bottom")
					+ font_size
				),
				44,
				type_name
			)
		if type_name == "GrowButton":
			assert_gte(font_size, 24)
			assert_gte(_content_margin(normal_sb, "left"), 35)
	assert_gt(_font_size(theme, "GrowButton"), _font_size(theme, "Button"))


func test_tab_and_slot_button_variations_and_builtin_tabs_are_styled() -> void:
	var theme: Dictionary = _theme()
	assert_eq(_variation_base(theme, "TabButton"), "Button")
	assert_eq(_variation_base(theme, "SlotButton"), "Button")
	var tab_map: Dictionary = {
		"normal": "ui_tab_inactive.png",
		"hover": "ui_tab_hover.png",
		"pressed": "ui_tab_active.png",
		"hover_pressed": "ui_tab_active.png",
		"disabled": "ui_tab_disabled.png",
		"focus": "ui_tab_focus.png",
		"selected": "ui_tab_active.png",
	}
	for state: String in TAB_STATES:
		assert_stylebox_texture(theme, "TabButton", state, String(tab_map[state]))
		var sb: Dictionary = _stylebox_for(theme, "TabButton", state)
		assert_gte(
			(
				_content_margin(sb, "top")
				+ _content_margin(sb, "bottom")
				+ _font_size(theme, "TabButton")
			),
			44,
			state
		)
		assert_gte(_png_size(UI_ART_DIR + String(tab_map[state])).y, 44, state)
	var slot_map: Dictionary = {
		"normal": "ui_slot_normal.png",
		"hover": "ui_slot_hover.png",
		"pressed": "ui_slot_selected.png",
		"hover_pressed": "ui_slot_selected.png",
		"disabled": "ui_slot_disabled.png",
		"focus": "ui_slot_focus.png",
		"selected": "ui_slot_selected.png",
	}
	for state: String in SLOT_STATES:
		assert_stylebox_texture(theme, "SlotButton", state, String(slot_map[state]))
	var builtin_map: Dictionary = {
		"tab_selected": "ui_tab_active.png",
		"tab_unselected": "ui_tab_inactive.png",
		"tab_hovered": "ui_tab_hover.png",
		"tab_disabled": "ui_tab_disabled.png",
		"tab_focus": "ui_tab_focus.png",
	}
	for type_name: String in ["TabBar", "TabContainer"]:
		for key: String in builtin_map.keys():
			assert_stylebox_texture(theme, type_name, key, String(builtin_map[key]))
	assert_stylebox_texture(theme, "TabContainer", "panel", "ui_panel_storybook.png")
	assert_stylebox_texture(theme, "TooltipPanel", "panel", "ui_panel_storybook.png")


func test_button_icon_colors_keep_art_untinted_and_fade_when_disabled() -> void:
	# Art icons are full-colour PNGs; neutral cream keeps their authored colours visible
	# instead of multiplying them into dark ink silhouettes.
	var theme: Dictionary = _theme()
	for type_name: String in [
		"Button",
		"PrimaryButton",
		"SecondaryButton",
		"DestructiveButton",
		"GrowButton",
		"TabButton",
		"SlotButton",
		"IconButton"
	]:
		for color_key: String in [
			"icon_normal_color",
			"icon_hover_color",
			"icon_pressed_color",
			"icon_hover_pressed_color",
			"icon_focus_color"
		]:
			var color: Color = _type_color(theme, type_name, color_key)
			assert_eq(_color_hex(color), "f9efd7", type_name + "/" + color_key)
			assert_eq(color.a, 1.0, type_name + "/" + color_key)
		var disabled: Color = _type_color(theme, type_name, "icon_disabled_color")
		assert_eq(_color_hex(disabled), "f9efd7", type_name + "/icon_disabled_color")
		assert_lt(disabled.a, 0.9, type_name)
		assert_gt(disabled.a, 0.3, type_name)


func test_action_row_chrome_is_compact_while_targets_and_panels_keep_padding() -> void:
	var theme: Dictionary = _theme()
	var icon_sb: Dictionary = _stylebox_for(theme, "IconButton", "normal")
	assert_lte(_content_margin(icon_sb, "left"), 6.0)
	assert_lte(_content_margin(icon_sb, "right"), 6.0)
	assert_gte(_content_margin(icon_sb, "top") + _content_margin(icon_sb, "bottom"), 20.0)
	assert_lte(float(_constant(theme, "IconButton", "h_separation")), 4.0)
	var grow_sb: Dictionary = _stylebox_for(theme, "GrowButton", "normal")
	assert_gte(_content_margin(grow_sb, "left"), 35.0)
	assert_gte(_content_margin(grow_sb, "right"), 14.0)
	assert_lte(_content_margin(grow_sb, "right"), 16.0)
	assert_lte(float(_constant(theme, "GrowButton", "h_separation")), 10.0)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		var grow_state_sb: Dictionary = _stylebox_for(theme, "GrowButton", state)
		assert_gte(_content_margin(grow_state_sb, "right"), 14.0, "GrowButton " + state)
		assert_lte(_content_margin(grow_state_sb, "right"), 16.0, "GrowButton " + state)
	var primary_sb: Dictionary = _stylebox_for(theme, "PrimaryButton", "normal")
	assert_gte(_content_margin(primary_sb, "left"), 8.0)
	assert_gte(_content_margin(primary_sb, "right"), 8.0)
	assert_lte(float(_constant(theme, "PrimaryButton", "h_separation")), 4.0)
	var completion_sb: Dictionary = _stylebox_for(theme, "CompletionPanel", "panel")
	assert_gte(_content_margin(completion_sb, "left"), 8.0)
	assert_gte(_content_margin(completion_sb, "right"), 8.0)
	assert_lte(_content_margin(completion_sb, "left"), 14.0)
	assert_lte(_content_margin(completion_sb, "right"), 14.0)


func test_labels_use_pixelify_sizes_and_readable_palette_colors() -> void:
	var theme: Dictionary = _theme()
	for type_name: String in ["Label", "BodyLabel", "SubtleLabel", "HeadingLabel", "TooltipLabel"]:
		assert_gte(_font_size(theme, type_name), 16, type_name)
	assert_eq(_font_size(theme, "Label"), 16)
	assert_eq(_font_size(theme, "BodyLabel"), 16)
	assert_eq(_font_size(theme, "SubtleLabel"), 16)
	assert_eq(_font_size(theme, "HeadingLabel"), 24)
	assert_eq(_variation_base(theme, "BodyLabel"), "Label")
	assert_eq(_variation_base(theme, "SubtleLabel"), "Label")
	assert_eq(_variation_base(theme, "HeadingLabel"), "Label")
	assert_eq(_color_hex(_type_color(theme, "Label", "font_color")), "2b2119")
	assert_eq(_color_hex(_type_color(theme, "HeadingLabel", "font_color")), "2b2119")
	assert_eq(_color_hex(_type_color(theme, "BodyLabel", "font_color")), "2b2119")
	assert_eq(_color_hex(_type_color(theme, "SubtleLabel", "font_color")), "4a3324")
	assert_eq(_color_hex(_type_color(theme, "TooltipLabel", "font_color")), "2b2119")


func test_theme_colors_are_palette_only_and_meet_wcag_contrast() -> void:
	var theme: Dictionary = _theme()
	var palette_set: Dictionary = {}
	for color: Color in Palette.COLORS:
		palette_set[color.to_html(false)] = true
	var color_count: int = 0
	for key: Variant in (theme["props"] as Dictionary).keys():
		var key_text: String = String(key)
		if not key_text.contains("/colors/"):
			continue
		var color: Color = _parse_color(String(theme["props"][key]))
		color_count += 1
		assert_true(palette_set.has(color.to_html(false)), key_text)
	assert_gte(color_count, 20)
	var text: String = FileAccess.get_file_as_string(THEME_PATH)
	var hex_regex := RegEx.new()
	hex_regex.compile("#[0-9a-fA-F]{6}")
	assert_null(hex_regex.search(text))
	# WCAG AA text pairings used by the theme.
	assert_gte(_contrast(Palette.INK, Palette.CREAM), 4.5)
	assert_gte(_contrast(Palette.INK, Palette.CREAM_LIGHT), 4.5)
	assert_gte(_contrast(Palette.INK, Palette.CREAM_SHADOW), 4.5)
	assert_gte(_contrast(Palette.INK, Palette.GOLD), 4.5)
	assert_gte(_contrast(Palette.INK, Palette.GOLD_LIGHT), 4.5)
	assert_gte(_contrast(Palette.INK, Palette.GOLD_DEEP), 4.5)
	assert_gte(_contrast(Palette.SOIL_DARK, Palette.CREAM), 4.5)
	assert_gte(_contrast(Palette.SOIL_DARK, Palette.CREAM_LIGHT), 4.5)
	assert_gte(_contrast(Palette.BARK, Palette.CREAM), 4.5)
	assert_gte(_contrast(Palette.BARK, Palette.CREAM_SHADOW), 4.5)
	assert_gte(_contrast(Palette.BARK, Palette.GOLD_LIGHT), 4.5)
	# Essential boundary/focus ring contrast.
	assert_gte(_contrast(Palette.LEAF_DEEP, Palette.CREAM), 3.0)
	assert_gte(_contrast(Palette.INK, Palette.CREAM), 3.0)
	for type_name: String in [
		"Button",
		"PrimaryButton",
		"SecondaryButton",
		"DestructiveButton",
		"GrowButton",
		"TabButton",
		"SlotButton",
		"IconButton"
	]:
		for color_key: String in [
			"font_color",
			"font_hover_color",
			"font_pressed_color",
			"font_hover_pressed_color",
			"font_focus_color"
		]:
			assert_eq(
				_color_hex(_type_color(theme, type_name, color_key)),
				"2b2119",
				type_name + "/" + color_key
			)
		assert_eq(
			_color_hex(_type_color(theme, type_name, "font_disabled_color")), "4a3324", type_name
		)
		assert_eq(
			_color_hex(_type_color(theme, type_name, "font_outline_color")), "2b2119", type_name
		)
	for type_name: String in ["TabBar", "TabContainer"]:
		assert_eq(_color_hex(_type_color(theme, type_name, "font_selected_color")), "2b2119")
		assert_eq(_color_hex(_type_color(theme, type_name, "font_unselected_color")), "2b2119")
		assert_eq(_color_hex(_type_color(theme, type_name, "font_hovered_color")), "2b2119")
		assert_eq(_color_hex(_type_color(theme, type_name, "font_disabled_color")), "4a3324")


func test_all_styleboxes_are_custom_textured_9_slice_and_resolve_to_ui_assets() -> void:
	var theme: Dictionary = _theme()
	var used_textures: Dictionary = {}
	var stylebox_count: int = 0
	for key: Variant in (theme["props"] as Dictionary).keys():
		var key_text: String = String(key)
		if not key_text.contains("/styles/"):
			continue
		stylebox_count += 1
		var sub_id: String = _ref_id(String(theme["props"][key]), "SubResource")
		assert_true((theme["subs"] as Dictionary).has(sub_id), key_text)
		var sub: Dictionary = theme["subs"][sub_id]
		assert_eq(String(sub["type"]), "StyleBoxTexture", key_text)
		var props: Dictionary = sub["props"]
		var tex_ref: String = _ref_id(String(props["texture"]), "ExtResource")
		assert_true((theme["ext"] as Dictionary).has(tex_ref), key_text)
		var tex_path: String = String(theme["ext"][tex_ref]["path"])
		assert_string_contains(tex_path, "res://assets/art/ui/", key_text)
		assert_true(tex_path.ends_with(".png"), key_text)
		assert_true(FileAccess.file_exists(tex_path), tex_path)
		used_textures[tex_path] = true
		var size: Vector2i = _png_size(tex_path)
		var ml: float = float(props["texture_margin_left"])
		var mt: float = float(props["texture_margin_top"])
		var mr: float = float(props["texture_margin_right"])
		var mb: float = float(props["texture_margin_bottom"])
		assert_gt(ml, 0.0, key_text)
		assert_gt(mt, 0.0, key_text)
		assert_gt(mr, 0.0, key_text)
		assert_gt(mb, 0.0, key_text)
		assert_lt(ml + mr, float(size.x), key_text)
		assert_lt(mt + mb, float(size.y), key_text)
		assert_gte(float(props["content_margin_left"]), 0.0, key_text)
		assert_gte(float(props["content_margin_top"]), 0.0, key_text)
		assert_gte(float(props["content_margin_right"]), 0.0, key_text)
		assert_gte(float(props["content_margin_bottom"]), 0.0, key_text)
	assert_gte(stylebox_count, 45)
	assert_gte(used_textures.size(), 30)
	# Every ext_resource is either the bundled font or a committed UI art PNG.
	for ext_id: Variant in (theme["ext"] as Dictionary).keys():
		var ext: Dictionary = theme["ext"][ext_id]
		var path: String = String(ext["path"])
		if path == FONT_PATH:
			continue
		assert_string_contains(path, "res://assets/art/ui/")
		assert_true(FileAccess.file_exists(path), path)


func test_theme_runtime_resource_lookup_when_import_cache_available() -> void:
	var loaded: Resource = null
	if ResourceLoader.exists(THEME_PATH):
		loaded = ResourceLoader.load(THEME_PATH)
	if loaded == null:
		# Fresh checkout before `godot --import`: text checks above remain authoritative.
		assert_string_contains(FileAccess.get_file_as_string(THEME_PATH), "[resource]")
		return
	assert_true(loaded is Theme)
	var theme: Theme = loaded as Theme
	assert_not_null(theme.default_font)
	assert_eq(theme.default_font_size, 16)
	assert_true(theme.default_font is FontVariation, "default_font is FontVariation")
	var font_var: FontVariation = theme.default_font as FontVariation
	assert_not_null(font_var.base_font)
	assert_eq(font_var.base_font.resource_path, FONT_PATH)
	assert_eq(int(font_var.opentype_features.get(int(OPENTYPE_LIGA), -1)), 0, "liga == 0")
	assert_eq(int(font_var.opentype_features.get(int(OPENTYPE_CLIG), -1)), 0, "clig == 0")
	var primary: StyleBoxTexture = theme.get_stylebox("normal", "PrimaryButton") as StyleBoxTexture
	assert_not_null(primary)
	assert_not_null(primary.texture)
	assert_string_contains(primary.texture.resource_path, "res://assets/art/ui/")
	var destructive: StyleBoxTexture = (
		theme.get_stylebox("normal", "DestructiveButton") as StyleBoxTexture
	)
	assert_not_null(destructive)
	assert_not_null(destructive.texture)
	assert_string_contains(destructive.texture.resource_path, "ui_btn_destructive_normal.png")
	assert_not_null(theme.get_stylebox("scroll", "VScrollBar") as StyleBoxTexture)
	assert_not_null(theme.get_stylebox("grabber", "VScrollBar") as StyleBoxTexture)
	assert_not_null(theme.get_stylebox("scroll", "HScrollBar") as StyleBoxTexture)
	assert_not_null(theme.get_stylebox("grabber", "HScrollBar") as StyleBoxTexture)
	var grow: StyleBoxTexture = theme.get_stylebox("normal", "GrowButton") as StyleBoxTexture
	assert_not_null(grow)
	assert_eq(theme.get_font_size("font_size", "GrowButton"), 24)
	assert_eq(theme.get_font_size("font_size", "HeadingLabel"), 24)
	assert_eq(theme.get_font_size("font_size", "Label"), 16)
	assert_eq(theme.get_type_variation_base("HeadingLabel"), &"Label")
	assert_eq(theme.get_type_variation_base("StorybookPanel"), &"PanelContainer")
	assert_not_null(theme.get_stylebox("focus", "Button"))
	assert_not_null(theme.get_stylebox("disabled", "TabButton"))
	assert_not_null(theme.get_stylebox("selected", "SlotButton"))


func _theme() -> Dictionary:
	if not _parse_cache.is_empty():
		return _parse_cache
	var path: String = THEME_PATH
	var text: String = FileAccess.get_file_as_string(path)
	var ext: Dictionary = {}
	var subs: Dictionary = {}
	var props: Dictionary = {}
	var in_resource: bool = false
	var current_sub: String = ""
	var in_multiline_dict: bool = false
	for raw_line: String in text.split("\n"):
		var line: String = raw_line.strip_edges()
		if line.is_empty():
			continue
		if in_multiline_dict:
			if line == "}":
				in_multiline_dict = false
			continue
		if line.begins_with("[ext_resource"):
			var attrs: Dictionary = _attrs(line)
			ext[String(attrs["id"])] = {
				"type": String(attrs["type"]), "path": String(attrs["path"])
			}
		elif line.begins_with("[sub_resource"):
			var attrs: Dictionary = _attrs(line)
			current_sub = String(attrs["id"])
			subs[current_sub] = {"type": String(attrs["type"]), "props": {}}
		elif line.begins_with("["):
			if line == "[resource]":
				in_resource = true
			current_sub = ""
		elif current_sub != "" or in_resource:
			var eq: int = line.find("=")
			assert_gt(eq, 0, line)
			var key: String = line.substr(0, eq).strip_edges()
			var value: String = line.substr(eq + 1).strip_edges()
			if value == "{":
				in_multiline_dict = true
			props[key] = value
			if current_sub != "":
				(subs[current_sub]["props"] as Dictionary)[key] = value
	_parse_cache["ext"] = ext
	_parse_cache["subs"] = subs
	_parse_cache["props"] = props
	return _parse_cache


func _subresource_block_text(text: String, sub_id: String) -> String:
	var header: String = 'id="' + sub_id + '"'
	var start: int = text.find(header)
	assert_gte(start, 0, sub_id)
	var next_section: int = text.find("\n[", start)
	if next_section < 0:
		return text.substr(start)
	return text.substr(start, next_section - start)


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


func _variation_base(theme: Dictionary, type_name: String) -> String:
	var key: String = type_name + "/base_type"
	assert_true((theme["props"] as Dictionary).has(key), key)
	return String(theme["props"][key]).trim_prefix("&").trim_prefix('"').trim_suffix('"')


func _stylebox_for(theme: Dictionary, type_name: String, style_name: String) -> Dictionary:
	var key: String = type_name + "/styles/" + style_name
	assert_true((theme["props"] as Dictionary).has(key), key)
	var sub_id: String = _ref_id(String(theme["props"][key]), "SubResource")
	assert_true((theme["subs"] as Dictionary).has(sub_id), key)
	var sub: Dictionary = theme["subs"][sub_id]
	assert_eq(String(sub["type"]), "StyleBoxTexture", key)
	return sub


func assert_stylebox_texture(
	theme: Dictionary, type_name: String, style_name: String, expected_png: String
) -> void:
	var sb: Dictionary = _stylebox_for(theme, type_name, style_name)
	var sub_id: String = _ref_id(String(sb["props"]["texture"]), "ExtResource")
	assert_true((theme["ext"] as Dictionary).has(sub_id), type_name + "/" + style_name)
	var path: String = String(theme["ext"][sub_id]["path"])
	assert_eq(path, UI_ART_DIR + expected_png, type_name + "/" + style_name)
	assert_true(FileAccess.file_exists(path), path)


func _content_margin(sb: Dictionary, side: String) -> float:
	return float(sb["props"]["content_margin_" + side])


func _font_size(theme: Dictionary, type_name: String) -> int:
	var key: String = type_name + "/font_sizes/font_size"
	assert_true((theme["props"] as Dictionary).has(key), key)
	return int(String(theme["props"][key]))


func _constant(theme: Dictionary, type_name: String, constant_name: String) -> int:
	var key: String = type_name + "/constants/" + constant_name
	if not (theme["props"] as Dictionary).has(key):
		return 0
	return int(String(theme["props"][key]))


func _type_color(theme: Dictionary, type_name: String, color_name: String) -> Color:
	var key: String = type_name + "/colors/" + color_name
	assert_true((theme["props"] as Dictionary).has(key), key)
	return _parse_color(String(theme["props"][key]))


func _parse_color(value: String) -> Color:
	var inner: String = value.trim_prefix("Color(").trim_suffix(")")
	var parts: PackedStringArray = inner.split(",")
	assert_gte(parts.size(), 3, value)
	var alpha: float = 1.0
	if parts.size() >= 4:
		alpha = float(parts[3])
	return Color(float(parts[0]), float(parts[1]), float(parts[2]), alpha)


func _color_hex(color: Color) -> String:
	return color.to_html(false).to_lower()


func _contrast(first: Color, second: Color) -> float:
	var l1: float = _luminance(first)
	var l2: float = _luminance(second)
	var lighter: float = maxf(l1, l2)
	var darker: float = minf(l1, l2)
	return (lighter + 0.05) / (darker + 0.05)


func _luminance(color: Color) -> float:
	var channels: Array[float] = [color.r, color.g, color.b]
	var linear: Array[float] = []
	for channel: float in channels:
		if channel <= 0.03928:
			linear.append(channel / 12.92)
		else:
			linear.append(pow((channel + 0.055) / 1.055, 2.4))
	return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]


func _png_size(path: String) -> Vector2i:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	assert_gte(bytes.size(), 24, path)
	var width: int = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19]
	var height: int = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23]
	return Vector2i(width, height)
