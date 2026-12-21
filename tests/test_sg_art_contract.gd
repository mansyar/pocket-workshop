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
]

const SG_FRAMED: Array[Dictionary] = [
	{"name": "sg_tile_valve", "w": 32, "h": 32, "ids": ["closed"]},
	{"name": "sg_tile_filter", "w": 32, "h": 32, "ids": ["light"]},
	{"name": "sg_tile_gate", "w": 32, "h": 32, "ids": ["active"]},
	{"name": "sg_flower_required", "w": 32, "h": 32, "ids": ["light", "both"]},
	{"name": "sg_flower_accumulated", "w": 32, "h": 32, "ids": ["complete"]},
	{"name": "sg_flower_bloom_flourish", "w": 32, "h": 32, "ids": ["open", "bloom", "sparkle"]},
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
	"ui_icon_sandbox",
]

const BUTTON_STATES: Array[String] = ["normal", "hover", "pressed", "focus", "disabled"]
const TAB_STATES: Array[String] = ["active", "inactive", "hover", "focus", "disabled"]
const SLOT_STATES: Array[String] = ["normal", "hover", "selected", "focus", "disabled"]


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
	assert_gt(_count_family(_frame_region(flower_img, 32, 32, 2), water_indices), 10)
	assert_gt(_count_family(_frame_region(flower_img, 32, 32, 2), gold_indices), 10)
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
