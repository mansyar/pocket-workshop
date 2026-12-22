extends GdToolsTest

## Phase 2 art contract checks for Signal Garden gameplay and UI px recipes/renders.
## Pure FileAccess / JSON / PNG-byte checks so the suite needs no import cache.

const Palette := preload("res://common/ui/warm_garden_palette.gd")

const SG_RECIPE_DIR := "res://art/recipes/sg/"
const SG_ART_DIR := "res://assets/art/sg/"
const UI_RECIPE_DIR := "res://art/recipes/ui/"
const UI_ART_DIR := "res://assets/art/ui/"
const PALETTE_RECIPE_PATH := "res://art/recipes/warm_garden_morning.px.json"

const SG_STATIC: Array[Dictionary] = [
	{"name": "sg_tile_straight", "w": 32, "h": 32},
	{"name": "sg_tile_elbow", "w": 32, "h": 32},
	{"name": "sg_tile_splitter", "w": 32, "h": 32},
	{"name": "sg_tile_bridge", "w": 32, "h": 32},
	{"name": "sg_tile_delay", "w": 32, "h": 32},
	{"name": "sg_locked_marker", "w": 32, "h": 32},
	{"name": "sg_blocked_cell", "w": 32, "h": 32},
	{"name": "sg_source_water", "w": 32, "h": 32},
	{"name": "sg_source_light", "w": 32, "h": 32},
	{"name": "sg_flower_bloomed", "w": 32, "h": 32},
	{"name": "sg_flower_base", "w": 32, "h": 32},
]

const SG_FRAMED: Array[Dictionary] = [
	{"name": "sg_tile_valve", "w": 32, "h": 32, "ids": ["closed"]},
	{"name": "sg_tile_filter", "w": 32, "h": 32, "ids": ["light"]},
	{"name": "sg_tile_gate", "w": 32, "h": 32, "ids": ["active"]},
	{"name": "sg_flower_required", "w": 32, "h": 32, "ids": ["light", "both"]},
	{"name": "sg_flower_accumulated", "w": 32, "h": 32, "ids": ["light", "both"]},
	{
		"name": "sg_flower_bloom_flourish",
		"w": 32,
		"h": 32,
		"ids": ["sprout", "bud", "bloom", "sparkle"]
	},
	{"name": "sg_pulse_water", "w": 32, "h": 32, "ids": ["ripple1", "ripple2", "ripple3"]},
	{"name": "sg_pulse_light", "w": 32, "h": 32, "ids": ["ray1", "ray2", "ray3"]},
	{"name": "sg_blocked_puff", "w": 32, "h": 32, "ids": ["wobble", "disperse", "settle"]},
	{"name": "sg_bloom_glow", "w": 32, "h": 32, "ids": ["spread", "petals", "sparkle"]},
]

const UI_PANELS: Array[Dictionary] = [
	{"name": "ui_panel_storybook", "w": 48, "h": 48},
	{"name": "ui_tray_frame", "w": 48, "h": 48},
	{"name": "ui_seed_note", "w": 64, "h": 48},
	{"name": "ui_frame_completion", "w": 64, "h": 64},
	{"name": "ui_frame_error", "w": 64, "h": 64},
	{"name": "ui_card_header", "w": 64, "h": 32},
	{"name": "ui_sandbox_frame", "w": 64, "h": 64},
]

const UI_ICONS: Array[String] = [
	"ui_icon_water",
	"ui_icon_light",
	"ui_icon_grow",
	"ui_icon_undo",
	"ui_icon_reset",
	"ui_icon_rotate",
	"ui_icon_remove",
	"ui_icon_hint",
	"ui_icon_lock",
	"ui_icon_prev",
	"ui_icon_next",
	"ui_icon_cards",
	"ui_icon_garden_shed",
	"ui_icon_postcards",
	"ui_icon_sandbox",
]

const BUTTON_STATES: Array[String] = ["normal", "hover", "pressed", "focus", "disabled"]
const TAB_STATES: Array[String] = ["active", "inactive", "hover", "focus", "disabled"]
const SLOT_STATES: Array[String] = ["normal", "hover", "selected", "focus", "disabled"]

const INK_INDICES: Array[int] = [0, 1]
const SOIL_INDICES: Array[int] = [2, 3]
const CREAM_INDICES: Array[int] = [4, 5, 6]
const TERRACOTTA_INDICES: Array[int] = [7, 8, 9]
const LEAF_INDICES: Array[int] = [10, 11, 12, 13]
const WATER_INDICES: Array[int] = [14, 15, 16]
const GOLD_INDICES: Array[int] = [17, 18, 19]


func test_palette_recipe_matches_runtime_palette() -> void:
	var recipe: Dictionary = _read_json(PALETTE_RECIPE_PATH)
	var colors: Array = recipe["palette"]["main"]["colors"]
	assert_eq(colors.size(), 20)
	assert_eq(colors.size(), Palette.COLORS.size())
	for index: int in range(colors.size()):
		var expected_hex: String = "#" + Palette.COLORS[index].to_html(false)
		assert_eq(String(colors[index]).to_lower(), expected_hex)


func test_all_required_gameplay_recipes_and_renders_exist() -> void:
	var expected_colors: Array = _expected_palette_hexes()
	for entry: Dictionary in SG_STATIC:
		_check_static_entry(entry, SG_RECIPE_DIR, SG_ART_DIR, expected_colors)
	for entry: Dictionary in SG_FRAMED:
		_check_framed_entry(entry, SG_RECIPE_DIR, SG_ART_DIR, expected_colors)


func test_all_required_ui_recipes_and_renders_exist() -> void:
	var expected_colors: Array = _expected_palette_hexes()
	for entry: Dictionary in _ui_entries():
		_check_static_entry(entry, UI_RECIPE_DIR, UI_ART_DIR, expected_colors)
	# Every UI control texture that hosts text/icons meets the 44 px hit target baseline.
	for prefix: String in ["ui_btn_primary_", "ui_btn_secondary_"]:
		for state: String in BUTTON_STATES:
			var size: Vector2i = _png_size(UI_ART_DIR + prefix + state + ".png")
			assert_gte(size.x, 44, prefix + state)
			assert_gte(size.y, 44, prefix + state)
	for state: String in BUTTON_STATES:
		var grow_size: Vector2i = _png_size(UI_ART_DIR + "ui_btn_grow_" + state + ".png")
		assert_gte(grow_size.x, 48, "grow " + state)
		assert_gte(grow_size.y, 44, "grow " + state)
	for state: String in TAB_STATES:
		var tab_size: Vector2i = _png_size(UI_ART_DIR + "ui_tab_" + state + ".png")
		assert_gte(tab_size.x, 44, "tab " + state)
		assert_gte(tab_size.y, 44, "tab " + state)
	for state: String in SLOT_STATES:
		var slot_size: Vector2i = _png_size(UI_ART_DIR + "ui_slot_" + state + ".png")
		assert_gte(slot_size.x, 44, "slot " + state)
		assert_gte(slot_size.y, 44, "slot " + state)
	for icon_name: String in UI_ICONS:
		var icon_size: Vector2i = _png_size(UI_ART_DIR + icon_name + ".png")
		assert_gte(icon_size.x, 16, icon_name)
		assert_gte(icon_size.y, 16, icon_name)


func test_every_committed_sheet_pair_is_valid_and_single_row() -> void:
	for dir_path: String in [SG_ART_DIR, UI_ART_DIR]:
		var found_sheet: bool = false
		for file_name: String in DirAccess.get_files_at(dir_path):
			if not file_name.ends_with(".sheet.png"):
				continue
			found_sheet = true
			var stem: String = file_name.trim_suffix(".sheet.png")
			var sheet_json_path: String = dir_path + stem + ".sheet.json"
			var meta_json_path: String = dir_path + stem + ".sheet.meta.json"
			assert_true(FileAccess.file_exists(sheet_json_path), sheet_json_path)
			assert_true(FileAccess.file_exists(meta_json_path), meta_json_path)
			var sheet_data: Dictionary = _read_json(sheet_json_path)
			var generic: Dictionary = sheet_data["generic"]
			var canvas: Dictionary = generic["canvas"]
			var frames: Array = generic["sheet"]
			var sheet_size: Vector2i = _png_size(dir_path + file_name)
			assert_eq(sheet_size.x, int(canvas["width"]) * frames.size(), stem)
			assert_eq(sheet_size.y, int(canvas["height"]), stem)
			for index: int in range(frames.size()):
				var frame: Dictionary = frames[index]
				assert_eq(int(frame["index"]), index, stem)
				assert_eq(int(frame["x"]), index * int(canvas["width"]), stem)
				assert_eq(int(frame["y"]), 0, stem)
				assert_eq(int(frame["width"]), int(canvas["width"]), stem)
				assert_eq(int(frame["height"]), int(canvas["height"]), stem)
		if dir_path == SG_ART_DIR:
			assert_true(found_sheet)


func test_gameplay_recipes_use_only_central_palette_slots() -> void:
	var expected_colors: Array = _expected_palette_hexes()
	for entry: Dictionary in SG_STATIC + SG_FRAMED:
		var recipe_path: String = SG_RECIPE_DIR + String(entry["name"]) + ".px.json"
		var recipe: Dictionary = _read_json(recipe_path)
		assert_eq(_collect_hex_strings(recipe), expected_colors, recipe_path)
		assert_eq(recipe["palette"].keys(), ["main"], recipe_path)
		assert_eq(recipe["meta"]["alpha_mode"], "binary", recipe_path)
		_assert_ops_use_palette_slots(recipe, recipe_path)


func test_ui_recipes_use_only_central_palette_slots() -> void:
	var expected_colors: Array = _expected_palette_hexes()
	for entry: Dictionary in _ui_entries():
		var recipe_path: String = UI_RECIPE_DIR + String(entry["name"]) + ".px.json"
		var recipe: Dictionary = _read_json(recipe_path)
		assert_eq(_collect_hex_strings(recipe), expected_colors, recipe_path)
		assert_eq(recipe["palette"].keys(), ["main"], recipe_path)
		assert_eq(recipe["meta"]["alpha_mode"], "binary", recipe_path)
		_assert_ops_use_palette_slots(recipe, recipe_path)


func test_channel_cues_use_colour_plus_distinct_variants() -> void:
	var water_indices: Array[int] = [14, 15, 16]
	var gold_indices: Array[int] = [17, 18, 19]
	var water_img: Image = _load_png(SG_ART_DIR + "sg_source_water.png")
	var light_img: Image = _load_png(SG_ART_DIR + "sg_source_light.png")
	assert_gt(_count_family(water_img, water_indices), 30)
	assert_gt(_count_family(light_img, gold_indices), 30)
	assert_eq(_count_family(light_img, water_indices), 0)
	var filter_img: Image = _load_png(SG_ART_DIR + "sg_tile_filter.sheet.png")
	var filter_water: Image = _frame_region(filter_img, 32, 32, 0)
	var filter_light: Image = _frame_region(filter_img, 32, 32, 1)
	assert_gt(_count_family(filter_water, water_indices), _count_family(filter_water, gold_indices))
	assert_gt(_count_family(filter_light, gold_indices), _count_family(filter_light, water_indices))
	assert_ne(_frame_hash(filter_img, 32, 32, 0), _frame_hash(filter_img, 32, 32, 1))
	var flower_img: Image = _load_png(SG_ART_DIR + "sg_flower_required.sheet.png")
	assert_gt(_count_family(_frame_region(flower_img, 32, 32, 0), water_indices), 10)
	assert_eq(_count_family(_frame_region(flower_img, 32, 32, 0), gold_indices), 0)
	assert_gt(_count_family(_frame_region(flower_img, 32, 32, 1), gold_indices), 10)
	assert_eq(_count_family(_frame_region(flower_img, 32, 32, 1), water_indices), 0)
	# The "both" frame uses two small sockets side by side (droplet + sun).
	assert_gt(_count_family(_frame_region(flower_img, 32, 32, 2), water_indices), 4)
	assert_gt(_count_family(_frame_region(flower_img, 32, 32, 2), gold_indices), 4)
	assert_ne(_frame_hash(flower_img, 32, 32, 0), _frame_hash(flower_img, 32, 32, 2))


func test_tile_and_ui_variants_are_pairwise_distinct() -> void:
	var tile_names: Array[String] = [
		"sg_tile_straight",
		"sg_tile_elbow",
		"sg_tile_splitter",
		"sg_tile_bridge",
		"sg_tile_valve",
		"sg_tile_delay",
		"sg_tile_filter",
		"sg_tile_gate",
	]
	var tile_hashes: Array[String] = []
	for tile_name: String in tile_names:
		var img: Image = _load_png(SG_ART_DIR + tile_name + ".png")
		assert_eq(img.get_width(), 32, tile_name)
		assert_eq(img.get_height(), 32, tile_name)
		tile_hashes.append(_frame_hash(img, 32, 32, 0))
	for first: int in range(tile_hashes.size()):
		for second: int in range(first + 1, tile_hashes.size()):
			assert_ne(
				tile_hashes[first],
				tile_hashes[second],
				"%s vs %s" % [tile_names[first], tile_names[second]]
			)
	var icon_hashes: Array[String] = []
	for icon_name: String in UI_ICONS:
		var icon_img: Image = _load_png(UI_ART_DIR + icon_name + ".png")
		assert_eq(icon_img.get_width(), 24, icon_name)
		assert_eq(icon_img.get_height(), 24, icon_name)
		icon_hashes.append(_frame_hash(icon_img, 24, 24, 0))
	for first: int in range(icon_hashes.size()):
		for second: int in range(first + 1, icon_hashes.size()):
			assert_ne(
				icon_hashes[first],
				icon_hashes[second],
				"%s vs %s" % [UI_ICONS[first], UI_ICONS[second]]
			)
	for prefix: String in ["ui_btn_primary_", "ui_btn_secondary_", "ui_btn_grow_"]:
		var state_hashes: Array[String] = []
		for state: String in BUTTON_STATES:
			state_hashes.append(_file_hash(UI_ART_DIR + prefix + state + ".png"))
		for first: int in range(state_hashes.size()):
			for second: int in range(first + 1, state_hashes.size()):
				assert_ne(
					state_hashes[first],
					state_hashes[second],
					prefix + BUTTON_STATES[first] + "/" + BUTTON_STATES[second]
				)
	var tab_hashes: Array[String] = []
	for state: String in TAB_STATES:
		tab_hashes.append(_file_hash(UI_ART_DIR + "ui_tab_" + state + ".png"))
	for first: int in range(tab_hashes.size()):
		for second: int in range(first + 1, tab_hashes.size()):
			assert_ne(
				tab_hashes[first],
				tab_hashes[second],
				"tab " + TAB_STATES[first] + "/" + TAB_STATES[second]
			)
	var slot_hashes: Array[String] = []
	for state: String in SLOT_STATES:
		slot_hashes.append(_file_hash(UI_ART_DIR + "ui_slot_" + state + ".png"))
	for first: int in range(slot_hashes.size()):
		for second: int in range(first + 1, slot_hashes.size()):
			assert_ne(
				slot_hashes[first],
				slot_hashes[second],
				"slot " + SLOT_STATES[first] + "/" + SLOT_STATES[second]
			)


func test_grow_button_medallion_is_baked_into_its_states() -> void:
	var normal: Image = _load_png(UI_ART_DIR + "ui_btn_grow_normal.png")
	assert_gt(_count_family(normal, GOLD_INDICES), 50, "grow medallion gold")
	assert_gt(_count_family(normal, LEAF_INDICES), 10, "grow medallion sprout")
	var disabled: Image = _load_png(UI_ART_DIR + "ui_btn_grow_disabled.png")
	assert_gt(_count_family(normal, GOLD_INDICES), _count_family(disabled, GOLD_INDICES))
	assert_ne(
		_file_hash(UI_ART_DIR + "ui_btn_grow_normal.png"),
		_file_hash(UI_ART_DIR + "ui_btn_grow_disabled.png")
	)


func test_flower_base_is_neutral_unbloomed_fixture() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var recipe: Dictionary = _read_json(SG_RECIPE_DIR + "sg_flower_base.px.json")
	assert_eq(int(recipe["meta"]["width"]), 32)
	assert_eq(int(recipe["meta"]["height"]), 32)
	assert_eq(recipe["palette"]["main"]["colors"], _expected_palette_hexes())
	var img: Image = _load_png(SG_ART_DIR + "sg_flower_base.png")
	assert_eq(img.get_size(), Vector2i(32, 32))
	_assert_frame_palette(img, 32, 32, 0, hexes, "sg_flower_base")
	var bounds: Dictionary = _frame_bounds(img, 32, 32, 0)
	assert_gte(int(bounds["count"]), 300, "base flower silhouette is non-empty")
	assert_lte(int(bounds["min_x"]), 6, "base flower head fills width")
	assert_gte(int(bounds["max_x"]), 25, "base flower head fills width")
	assert_lte(int(bounds["min_y"]), 6, "base bud rises from the top")
	assert_gte(int(bounds["max_y"]), 28, "base flower is grounded on soil")
	# Neutral fixture: cream/green/soil only, no channel emblem or terracotta petals.
	assert_eq(_count_family(img, WATER_INDICES), 0, "base has no water cue")
	assert_eq(_count_family(img, GOLD_INDICES), 0, "base has no light cue")
	assert_eq(_count_family(img, TERRACOTTA_INDICES), 0, "base is unbloomed cream, not terracotta")
	assert_gt(_count_family(img, CREAM_INDICES), 100, "cream bud cup")
	assert_gt(_count_family(img, LEAF_INDICES), 30, "green stem and leaves")
	assert_gt(_count_family(img, SOIL_INDICES), 5, "soil mound")
	# Calm upper corners and bottom-center overlay zone: corners are transparent.
	assert_eq(_region_painted_count(img, 32, 32, 0, Rect2i(0, 0, 8, 4)), 0, "upper-left calm")
	assert_eq(_region_painted_count(img, 32, 32, 0, Rect2i(24, 0, 8, 4)), 0, "upper-right calm")
	assert_eq(_region_painted_count(img, 32, 32, 0, Rect2i(0, 0, 32, 3)), 0, "top edge calm")


func test_flower_required_overlay_has_bottom_requirement_sockets() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var recipe: Dictionary = _read_json(SG_RECIPE_DIR + "sg_flower_required.px.json")
	var recipe_frames: Array = recipe.get("frames", [])
	assert_eq(recipe_frames.size(), 2)
	assert_eq(String(recipe_frames[0]["id"]), "light")
	assert_eq(String(recipe_frames[1]["id"]), "both")
	var sheet_png: Image = _load_png(SG_ART_DIR + "sg_flower_required.sheet.png")
	assert_eq(sheet_png.get_size(), Vector2i(96, 32))
	var sheet_data: Dictionary = _read_json(SG_ART_DIR + "sg_flower_required.sheet.json")
	var sheet_frames: Array = sheet_data["generic"]["sheet"]
	assert_eq(sheet_frames.size(), 3)
	for index: int in range(3):
		assert_eq(int(sheet_frames[index]["x"]), index * 32)
		assert_eq(int(sheet_frames[index]["y"]), 0)
	assert_eq(String(sheet_frames[1].get("id", "")), "light")
	assert_eq(String(sheet_frames[2].get("id", "")), "both")
	var hashes: Array[String] = []
	for index: int in range(3):
		_assert_frame_palette(sheet_png, 32, 32, index, hexes, "sg_flower_required")
		hashes.append(_frame_hash(sheet_png, 32, 32, index))
		var bounds: Dictionary = _frame_bounds(sheet_png, 32, 32, index)
		assert_gte(int(bounds["min_y"]), 20, "required frame %d stays at bottom" % index)
		assert_gte(int(bounds["max_y"]), 29, "required frame %d tag reaches bottom" % index)
		assert_true(
			int(bounds["count"]) < 320, "required frame %d is an overlay, not a flower" % index
		)
		assert_eq(
			_region_painted_count(sheet_png, 32, 32, index, Rect2i(0, 0, 32, 20)),
			0,
			"required frame %d never covers the flower head" % index
		)
	for first: int in range(3):
		for second: int in range(first + 1, 3):
			assert_ne(hashes[first], hashes[second], "required %d/%d distinct" % [first, second])
	# Water frame (0): blue droplet socket only.
	var water_frame: Image = _frame_region(sheet_png, 32, 32, 0)
	assert_gt(_count_family(water_frame, WATER_INDICES), 10)
	assert_eq(_count_family(water_frame, GOLD_INDICES), 0)
	assert_gt(_count_family(water_frame, CREAM_INDICES), 60, "cream paper tag")
	assert_gt(_count_family(water_frame, INK_INDICES), 50, "outlined socket and tag")
	# Light frame (1): gold sun socket only.
	var light_frame: Image = _frame_region(sheet_png, 32, 32, 1)
	assert_gt(_count_family(light_frame, GOLD_INDICES), 10)
	assert_eq(_count_family(light_frame, WATER_INDICES), 0)
	# Both frame (2): two small sockets side by side.
	var both_frame: Image = _frame_region(sheet_png, 32, 32, 2)
	assert_gt(_count_family(both_frame, WATER_INDICES), 4)
	assert_gt(_count_family(both_frame, GOLD_INDICES), 4)
	var single_bounds: Dictionary = _frame_bounds(sheet_png, 32, 32, 0)
	var both_bounds: Dictionary = _frame_bounds(sheet_png, 32, 32, 2)
	assert_gt(
		int(both_bounds["max_x"]) - int(both_bounds["min_x"]),
		int(single_bounds["max_x"]) - int(single_bounds["min_x"]),
		"both frame fits two sockets side by side"
	)
	# Channel identity is shape + colour, not colour alone.
	var water_shape: Array[Vector2i] = _normalized_family_coords(
		sheet_png, 32, 32, 0, WATER_INDICES
	)
	var light_shape: Array[Vector2i] = _normalized_family_coords(sheet_png, 32, 32, 1, GOLD_INDICES)
	assert_gt(water_shape.size(), 0)
	assert_gt(light_shape.size(), 0)
	assert_ne(water_shape, light_shape, "droplet and sun icons differ in shape")
	var both_water_shape: Array[Vector2i] = _normalized_family_coords(
		sheet_png, 32, 32, 2, WATER_INDICES
	)
	var both_light_shape: Array[Vector2i] = _normalized_family_coords(
		sheet_png, 32, 32, 2, GOLD_INDICES
	)
	assert_ne(both_water_shape, both_light_shape, "both frame keeps droplet and sun distinct")


func test_flower_accumulated_pips_are_top_overlay_channel_cues() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var recipe: Dictionary = _read_json(SG_RECIPE_DIR + "sg_flower_accumulated.px.json")
	var recipe_frames: Array = recipe.get("frames", [])
	assert_eq(recipe_frames.size(), 2)
	assert_eq(String(recipe_frames[0]["id"]), "light")
	assert_eq(String(recipe_frames[1]["id"]), "both")
	var sheet_png: Image = _load_png(SG_ART_DIR + "sg_flower_accumulated.sheet.png")
	assert_eq(sheet_png.get_size(), Vector2i(96, 32))
	var sheet_data: Dictionary = _read_json(SG_ART_DIR + "sg_flower_accumulated.sheet.json")
	var sheet_frames: Array = sheet_data["generic"]["sheet"]
	assert_eq(sheet_frames.size(), 3)
	assert_eq(String(sheet_frames[1].get("id", "")), "light")
	assert_eq(String(sheet_frames[2].get("id", "")), "both")
	var hashes: Array[String] = []
	for index: int in range(3):
		_assert_frame_palette(sheet_png, 32, 32, index, hexes, "sg_flower_accumulated")
		hashes.append(_frame_hash(sheet_png, 32, 32, index))
		var bounds: Dictionary = _frame_bounds(sheet_png, 32, 32, index)
		assert_lte(int(bounds["max_y"]), 6, "accumulated frame %d stays at top" % index)
		assert_true(int(bounds["count"]) < 120, "accumulated frame %d is a compact overlay" % index)
		assert_eq(
			_region_painted_count(sheet_png, 32, 32, index, Rect2i(0, 7, 32, 25)),
			0,
			"accumulated frame %d keeps lower flower and tag clear" % index
		)
	for first: int in range(3):
		for second: int in range(first + 1, 3):
			assert_ne(hashes[first], hashes[second], "accumulated %d/%d distinct" % [first, second])
	var left_rect := Rect2i(0, 0, 7, 7)
	var right_rect := Rect2i(25, 0, 7, 7)
	var center_rect := Rect2i(12, 0, 8, 6)
	var water_frame: Image = _frame_region(sheet_png, 32, 32, 0)
	var light_frame: Image = _frame_region(sheet_png, 32, 32, 1)
	var both_frame: Image = _frame_region(sheet_png, 32, 32, 2)
	# Water frame (0): droplet leaf-check pip at top-left only.
	assert_gt(_count_family(water_frame, WATER_INDICES), 4)
	assert_eq(_count_family(water_frame, GOLD_INDICES), 0)
	assert_gt(_region_painted_count(sheet_png, 32, 32, 0, left_rect), 20, "water pip top-left")
	assert_eq(_region_painted_count(sheet_png, 32, 32, 0, right_rect), 0, "no water at top-right")
	assert_eq(_region_painted_count(sheet_png, 32, 32, 0, center_rect), 0, "water only pip")
	# Light frame (1): sun/ray pip at top-right only.
	assert_gt(_count_family(light_frame, GOLD_INDICES), 4)
	assert_eq(_count_family(light_frame, WATER_INDICES), 0)
	assert_gt(_region_painted_count(sheet_png, 32, 32, 1, right_rect), 20, "light pip top-right")
	assert_eq(_region_painted_count(sheet_png, 32, 32, 1, left_rect), 0, "no light at top-left")
	assert_eq(_region_painted_count(sheet_png, 32, 32, 1, center_rect), 0, "light only pip")
	# Both frame (2): both pips plus attached center sparkle/check.
	assert_gt(_count_family(both_frame, WATER_INDICES), 4)
	assert_gt(_count_family(both_frame, GOLD_INDICES), 4)
	assert_gt(_region_painted_count(sheet_png, 32, 32, 2, left_rect), 20, "both keeps water pip")
	assert_gt(_region_painted_count(sheet_png, 32, 32, 2, right_rect), 20, "both keeps light pip")
	assert_gt(_region_painted_count(sheet_png, 32, 32, 2, center_rect), 0, "center sparkle")
	assert_gt(
		_region_painted_count(sheet_png, 32, 32, 2, center_rect),
		_region_painted_count(sheet_png, 32, 32, 0, center_rect),
		"center sparkle appears only when both channels arrived"
	)
	# Channel identity is shape + colour, not colour alone.
	var water_shape: Array[Vector2i] = _normalized_family_coords(
		sheet_png, 32, 32, 0, WATER_INDICES
	)
	var light_shape: Array[Vector2i] = _normalized_family_coords(sheet_png, 32, 32, 1, GOLD_INDICES)
	assert_gt(water_shape.size(), 0)
	assert_gt(light_shape.size(), 0)
	assert_ne(water_shape, light_shape, "droplet and sun pips differ in shape")
	# Visually distinct from the bottom requirement tag (top vs bottom regions).
	var required_png: Image = _load_png(SG_ART_DIR + "sg_flower_required.sheet.png")
	var required_bounds: Dictionary = _frame_bounds(required_png, 32, 32, 0)
	var accumulated_bounds: Dictionary = _frame_bounds(sheet_png, 32, 32, 0)
	assert_gt(
		int(required_bounds["min_y"]),
		int(accumulated_bounds["max_y"]),
		"required tag sits below accumulated pips with clear separation"
	)


func test_flower_bloom_flourish_grows_ground_up_to_bloomed_flower() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var recipe: Dictionary = _read_json(SG_RECIPE_DIR + "sg_flower_bloom_flourish.px.json")
	var recipe_frames: Array = recipe.get("frames", [])
	var expected_ids: Array[String] = ["sprout", "bud", "bloom", "sparkle"]
	assert_eq(recipe_frames.size(), 4)
	for index: int in range(recipe_frames.size()):
		assert_eq(String(recipe_frames[index]["id"]), expected_ids[index])
		assert_gte(int(recipe_frames[index]["duration"]), 120)
		assert_eq(int(recipe_frames[index]["duration"]), 160)
	var sheet_png: Image = _load_png(SG_ART_DIR + "sg_flower_bloom_flourish.sheet.png")
	assert_eq(sheet_png.get_size(), Vector2i(160, 32))
	var sheet_data: Dictionary = _read_json(SG_ART_DIR + "sg_flower_bloom_flourish.sheet.json")
	var sheet_frames: Array = sheet_data["generic"]["sheet"]
	assert_eq(sheet_frames.size(), 5)
	for index: int in range(5):
		assert_eq(int(sheet_frames[index]["x"]), index * 32)
		assert_eq(int(sheet_frames[index]["y"]), 0)
	for index: int in range(expected_ids.size()):
		assert_eq(String(sheet_frames[index + 1].get("id", "")), expected_ids[index])
		assert_eq(int(sheet_frames[index + 1].get("duration", 0)), 160)
	var hashes: Array[String] = []
	var tops: Array[int] = []
	var bounds_list: Array[Dictionary] = []
	for index: int in range(5):
		_assert_frame_palette(sheet_png, 32, 32, index, hexes, "sg_flower_bloom_flourish")
		hashes.append(_frame_hash(sheet_png, 32, 32, index))
		var bounds: Dictionary = _frame_bounds(sheet_png, 32, 32, index)
		bounds_list.append(bounds)
		tops.append(int(bounds["min_y"]))
		assert_gte(int(bounds["max_y"]), 28, "flourish frame %d stays grounded" % index)
	for first: int in range(5):
		for second: int in range(first + 1, 5):
			assert_ne(hashes[first], hashes[second], "flourish %d/%d distinct" % [first, second])
	# Ground-up progression: growth rises from soil while the base stays anchored.
	assert_gt(tops[0], tops[1], "sprout extends above soil")
	assert_gt(tops[1], tops[2], "bud extends above sprout")
	assert_gt(tops[2], tops[3], "bloom opens above bud")
	assert_gte(tops[4], tops[3], "sparkle stays within full bloom height")
	var soil_frame: Image = _frame_region(sheet_png, 32, 32, 0)
	var sprout_frame: Image = _frame_region(sheet_png, 32, 32, 1)
	var bud_frame: Image = _frame_region(sheet_png, 32, 32, 2)
	var bloom_frame: Image = _frame_region(sheet_png, 32, 32, 3)
	var sparkle_frame: Image = _frame_region(sheet_png, 32, 32, 4)
	# Soil: mound + seed only, low and grounded, no petals yet.
	assert_gte(tops[0], 20, "soil frame has no flower petals yet")
	assert_eq(_count_family(soil_frame, TERRACOTTA_INDICES), 0, "soil frame has no petals")
	assert_eq(_count_family(soil_frame, LEAF_INDICES), 0, "soil frame has no leaves yet")
	assert_gt(_count_family(soil_frame, CREAM_INDICES), 5, "soil frame shows the seed")
	assert_gt(_count_family(soil_frame, SOIL_INDICES), 8, "soil mound")
	# Sprout: stem and two leaves emerging from the soil, still no petals.
	assert_gte(tops[1], 15, "sprout is still short")
	assert_eq(_count_family(sprout_frame, TERRACOTTA_INDICES), 0, "sprout has no petals")
	assert_gt(_count_family(sprout_frame, LEAF_INDICES), 20, "sprout stem and leaves")
	assert_gt(_count_family(sprout_frame, SOIL_INDICES), 8, "sprout remains grounded")
	# Bud: stem, leaves, and a closed terracotta bud.
	assert_gt(_count_family(bud_frame, TERRACOTTA_INDICES), 100, "bud is terracotta")
	assert_gt(_count_family(bud_frame, LEAF_INDICES), 20, "bud has stem and leaves")
	assert_gt(_count_family(bud_frame, SOIL_INDICES), 8, "bud remains grounded")
	# Bloom: matches the settled bloomed flower exactly for a seamless settle.
	var bloomed_img: Image = _load_png(SG_ART_DIR + "sg_flower_bloomed.png")
	assert_eq(bloom_frame.get_size(), bloomed_img.get_size())
	assert_eq(_frame_pixel_diff(bloom_frame, bloomed_img), 0, "bloom matches sg_flower_bloomed")
	assert_gt(_count_family(bloom_frame, TERRACOTTA_INDICES), 100, "bloom shows open petals")
	assert_gt(_count_family(bloom_frame, CREAM_INDICES), 20, "bloom shows cream accents")
	assert_gt(_count_family(bloom_frame, LEAF_INDICES), 20, "bloom has stem and leaves")
	# Sparkle: full bloom kept, plus attached 2x2 sparkle clusters only.
	var bloom_coords: Array[Vector2i] = _frame_painted_coords(sheet_png, 32, 32, 3)
	var sparkle_coords: Array[Vector2i] = _frame_painted_coords(sheet_png, 32, 32, 4)
	var bloom_set: Dictionary = {}
	for coord: Vector2i in bloom_coords:
		bloom_set[coord] = true
	var sparkle_set: Dictionary = {}
	for coord: Vector2i in sparkle_coords:
		sparkle_set[coord] = true
	for coord: Vector2i in bloom_coords:
		assert_true(sparkle_set.has(coord), "sparkle keeps every bloom pixel at %s" % coord)
	var extra_set: Dictionary = {}
	for coord: Vector2i in sparkle_coords:
		if not bloom_set.has(coord):
			extra_set[coord] = true
	assert_gt(extra_set.size(), 0, "sparkle adds gentle clusters")
	assert_true(extra_set.size() <= 40, "sparkle clusters stay gentle and compact")
	assert_true(
		_clusters_are_attached_2x2(extra_set, bloom_set), "sparkle clusters are 2x2 and attached"
	)
	assert_eq(_count_family(sparkle_frame, WATER_INDICES), 0, "sparkle uses no water colour")


func test_effect_frames_are_gentle_and_match_timeline() -> void:
	for entry: Dictionary in SG_FRAMED:
		if not String(entry["name"]).begins_with("sg_"):
			continue
		if not entry.has("ids"):
			continue
		var name: String = String(entry["name"])
		var recipe: Dictionary = _read_json(SG_RECIPE_DIR + name + ".px.json")
		var frames: Array = recipe.get("frames", [])
		var sheet_data: Dictionary = _read_json(SG_ART_DIR + name + ".sheet.json")
		var timeline_frames: Array = sheet_data["generic"]["timeline"]["frames"]
		assert_eq(timeline_frames.size(), 1 + frames.size(), name)
		for index: int in range(frames.size()):
			var duration: int = int(frames[index].get("duration", 0))
			assert_gte(duration, 120, name)
			assert_eq(int(timeline_frames[index + 1].get("duration_ms", 0)), duration, name)


func _palette_hex_set() -> Dictionary:
	var hexes: Dictionary = {}
	for color: Color in Palette.COLORS:
		hexes["#" + color.to_html(false)] = true
	return hexes


func _assert_frame_palette(
	img: Image, width: int, height: int, index: int, hexes: Dictionary, label: String
) -> void:
	var frame: Image = _frame_region(img, width, height, index)
	for y: int in range(height):
		for x: int in range(width):
			var pixel: Color = frame.get_pixel(x, y)
			if pixel.a == 0.0:
				continue
			assert_true(pixel.a == 1.0, "%s frame %d non-binary alpha" % [label, index])
			var hex: String = "#" + pixel.to_html(false)
			assert_true(hexes.has(hex), "%s frame %d off-palette %s" % [label, index, hex])


func _frame_bounds(img: Image, width: int, height: int, index: int) -> Dictionary:
	var frame: Image = _frame_region(img, width, height, index)
	var min_x: int = width
	var min_y: int = height
	var max_x: int = -1
	var max_y: int = -1
	var count: int = 0
	for y: int in range(height):
		for x: int in range(width):
			if frame.get_pixel(x, y).a > 0.5:
				min_x = mini(min_x, x)
				min_y = mini(min_y, y)
				max_x = maxi(max_x, x)
				max_y = maxi(max_y, y)
				count += 1
	return {
		"min_x": min_x,
		"min_y": min_y,
		"max_x": max_x,
		"max_y": max_y,
		"count": count,
	}


func _frame_painted_coords(img: Image, width: int, height: int, index: int) -> Array[Vector2i]:
	var frame: Image = _frame_region(img, width, height, index)
	var coords: Array[Vector2i] = []
	for y: int in range(height):
		for x: int in range(width):
			if frame.get_pixel(x, y).a > 0.5:
				coords.append(Vector2i(x, y))
	return coords


func _region_painted_count(img: Image, width: int, height: int, index: int, rect: Rect2i) -> int:
	var frame: Image = _frame_region(img, width, height, index)
	var count: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			if frame.get_pixel(x, y).a > 0.5:
				count += 1
	return count


func _frame_pixel_diff(first: Image, second: Image) -> int:
	var diff: int = 0
	for y: int in range(first.get_height()):
		for x: int in range(first.get_width()):
			var first_pixel: Color = first.get_pixel(x, y)
			var second_pixel: Color = second.get_pixel(x, y)
			if first_pixel.to_rgba32() != second_pixel.to_rgba32():
				diff += 1
	return diff


func _normalized_family_coords(
	img: Image, width: int, height: int, index: int, indices: Array[int]
) -> Array[Vector2i]:
	var frame: Image = _frame_region(img, width, height, index)
	var hexes: Dictionary = {}
	for palette_index: int in indices:
		hexes["#" + Palette.COLORS[palette_index].to_html(false)] = true
	var coords: Array[Vector2i] = []
	var min_x: int = width
	var min_y: int = height
	for y: int in range(height):
		for x: int in range(width):
			var pixel: Color = frame.get_pixel(x, y)
			if pixel.a > 0.5 and hexes.has("#" + pixel.to_html(false)):
				coords.append(Vector2i(x, y))
				min_x = mini(min_x, x)
				min_y = mini(min_y, y)
	var normalized: Array[Vector2i] = []
	for coord: Vector2i in coords:
		normalized.append(coord - Vector2i(min_x, min_y))
	return normalized


func _clusters_are_attached_2x2(extra_set: Dictionary, base_set: Dictionary) -> bool:
	var visited: Dictionary = {}
	for start: Vector2i in extra_set.keys():
		if visited.has(start):
			continue
		var component: Array[Vector2i] = []
		var queue: Array[Vector2i] = [start]
		visited[start] = true
		while not queue.is_empty():
			var current: Vector2i = queue.pop_back()
			component.append(current)
			for dx: int in [-1, 0, 1]:
				for dy: int in [-1, 0, 1]:
					var neighbor: Vector2i = current + Vector2i(dx, dy)
					if extra_set.has(neighbor) and not visited.has(neighbor):
						visited[neighbor] = true
						queue.append(neighbor)
		if component.size() != 4:
			return false
		var min_x: int = component[0].x
		var max_x: int = component[0].x
		var min_y: int = component[0].y
		var max_y: int = component[0].y
		var attached: bool = false
		for cell: Vector2i in component:
			min_x = mini(min_x, cell.x)
			max_x = maxi(max_x, cell.x)
			min_y = mini(min_y, cell.y)
			max_y = maxi(max_y, cell.y)
			for dx: int in [-1, 0, 1]:
				for dy: int in [-1, 0, 1]:
					if base_set.has(cell + Vector2i(dx, dy)):
						attached = true
		if max_x - min_x != 1 or max_y - min_y != 1:
			return false
		for dx: int in [0, 1]:
			for dy: int in [0, 1]:
				if not extra_set.has(Vector2i(min_x + dx, min_y + dy)):
					return false
		if not attached:
			return false
	return true


func _ui_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	entries.append_array(UI_PANELS)
	for state: String in BUTTON_STATES:
		entries.append({"name": "ui_btn_primary_" + state, "w": 48, "h": 48})
		entries.append({"name": "ui_btn_secondary_" + state, "w": 48, "h": 48})
		entries.append({"name": "ui_btn_grow_" + state, "w": 64, "h": 48})
	for state: String in TAB_STATES:
		entries.append({"name": "ui_tab_" + state, "w": 48, "h": 44})
	for state: String in SLOT_STATES:
		entries.append({"name": "ui_slot_" + state, "w": 48, "h": 48})
	for icon_name: String in UI_ICONS:
		entries.append({"name": icon_name, "w": 24, "h": 24})
	return entries


func _check_static_entry(
	entry: Dictionary, recipe_dir: String, art_dir: String, expected_colors: Array
) -> void:
	var name: String = String(entry["name"])
	var recipe_path: String = recipe_dir + name + ".px.json"
	var png_path: String = art_dir + name + ".png"
	assert_true(FileAccess.file_exists(recipe_path), recipe_path)
	assert_true(FileAccess.file_exists(png_path), png_path)
	var recipe: Dictionary = _read_json(recipe_path)
	assert_eq(int(recipe["meta"]["width"]), int(entry["w"]), name)
	assert_eq(int(recipe["meta"]["height"]), int(entry["h"]), name)
	assert_eq(recipe["palette"]["main"]["colors"], expected_colors, name)
	assert_eq(_png_size(png_path), Vector2i(int(entry["w"]), int(entry["h"])), name)
	assert_false(recipe.has("frames") and not (recipe["frames"] as Array).is_empty(), name)
	assert_false(FileAccess.file_exists(art_dir + name + ".sheet.png"), name)


func _check_framed_entry(
	entry: Dictionary, recipe_dir: String, art_dir: String, expected_colors: Array
) -> void:
	var name: String = String(entry["name"])
	var recipe_path: String = recipe_dir + name + ".px.json"
	var png_path: String = art_dir + name + ".png"
	var sheet_png_path: String = art_dir + name + ".sheet.png"
	var sheet_json_path: String = art_dir + name + ".sheet.json"
	for path: String in [recipe_path, png_path, sheet_png_path, sheet_json_path]:
		assert_true(FileAccess.file_exists(path), path)
	var recipe: Dictionary = _read_json(recipe_path)
	var width: int = int(entry["w"])
	var height: int = int(entry["h"])
	assert_eq(int(recipe["meta"]["width"]), width, name)
	assert_eq(int(recipe["meta"]["height"]), height, name)
	assert_eq(recipe["palette"]["main"]["colors"], expected_colors, name)
	assert_eq(String(recipe["version"]), "1.4", name)
	assert_eq(_png_size(png_path), Vector2i(width, height), name)
	var frames: Array = recipe.get("frames", [])
	var ids: Array = entry["ids"]
	assert_eq(frames.size(), ids.size(), name)
	for index: int in range(frames.size()):
		assert_eq(String(frames[index]["id"]), String(ids[index]), name)
		assert_gt(int(frames[index].get("duration", 0)), 0, name)
	assert_eq(_png_size(sheet_png_path), Vector2i(width * (ids.size() + 1), height), name)
	var sheet_data: Dictionary = _read_json(sheet_json_path)
	var sheet_frames: Array = sheet_data["generic"]["sheet"]
	assert_eq(sheet_frames.size(), ids.size() + 1, name)
	for index: int in range(ids.size()):
		assert_eq(String(sheet_frames[index + 1].get("id", "")), String(ids[index]), name)
		assert_eq(
			int(sheet_frames[index + 1].get("duration", 0)), int(frames[index]["duration"]), name
		)


func _expected_palette_hexes() -> Array:
	var colors: Array = []
	for color: Color in Palette.COLORS:
		colors.append("#" + color.to_html(false))
	return colors


func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(parsed is Dictionary, path)
	return parsed as Dictionary


func _png_size(path: String) -> Vector2i:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	assert_gte(bytes.size(), 24, path)
	for index: int in range(8):
		assert_eq(bytes[index], PackedByteArray([137, 80, 78, 71, 13, 10, 26, 10])[index], path)
	var width: int = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19]
	var height: int = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23]
	return Vector2i(width, height)


func _load_png(path: String) -> Image:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var img := Image.new()
	var err: int = img.load_png_from_buffer(bytes)
	assert_eq(err, OK, path)
	return img


func _frame_region(img: Image, width: int, height: int, index: int) -> Image:
	return img.get_region(Rect2i(index * width, 0, width, height))


func _frame_hash(img: Image, width: int, height: int, index: int) -> String:
	return _hash_bytes(_frame_region(img, width, height, index).get_data())


func _file_hash(path: String) -> String:
	return _hash_bytes(FileAccess.get_file_as_bytes(path))


func _hash_bytes(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()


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


func _collect_hex_strings(value: Variant, out: Array = []) -> Array:
	if value is Dictionary:
		for key: Variant in (value as Dictionary).keys():
			_collect_hex_strings((value as Dictionary)[key], out)
	elif value is Array:
		for item: Variant in value as Array:
			_collect_hex_strings(item, out)
	elif value is String and (value as String).begins_with("#"):
		out.append((value as String).to_lower())
	return out


func _assert_ops_use_palette_slots(recipe: Dictionary, recipe_path: String) -> void:
	var layer_groups: Array = [recipe["layers"]]
	for frame: Dictionary in recipe.get("frames", []):
		layer_groups.append(frame["layers"])
	var slot_regex := RegEx.new()
	slot_regex.compile("^main\\.([0-9]|1[0-9])$")
	for layers: Variant in layer_groups:
		for layer: Dictionary in layers:
			var ops: Array = layer["ops"]
			assert_gt(ops.size(), 0, recipe_path)
			for op: Dictionary in ops:
				if op.has("color"):
					assert_not_null(slot_regex.search(String(op["color"])), recipe_path)
				if op.has("legend"):
					var legend: Dictionary = op["legend"]
					assert_gt(legend.size(), 0, recipe_path)
					for glyph: Variant in legend.keys():
						assert_not_null(slot_regex.search(String(legend[glyph])), recipe_path)
