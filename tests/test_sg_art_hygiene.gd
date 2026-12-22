# gdlint: disable=max-file-lines
extends GdToolsTest

## Phase 2 pixel-hygiene and readability contracts for Signal Garden tiles, VFX, and markers.
## Pure FileAccess / JSON / PNG-byte checks so the suite needs no import cache.

const Palette := preload("res://common/ui/warm_garden_palette.gd")

const SG_RECIPE_DIR := "res://art/recipes/sg/"
const SG_ART_DIR := "res://assets/art/sg/"

const INK_INDICES: Array[int] = [0, 1]
const CREAM_LIGHT_INDICES: Array[int] = [4, 5]
const GOLD_INDICES: Array[int] = [17, 18, 19]
const BRIGHT_GOLD_INDICES: Array[int] = [18, 19]
const TERRACOTTA_INDICES: Array[int] = [7, 8, 9]
const DARK_FACET_INDICES: Array[int] = [1, 2]
const WOOD_RIM_INDICES: Array[int] = [1, 2, 3]
const RECESS_INDICES: Array[int] = [6]
const CONDUIT_PORT_BAND: Array[int] = [12, 13, 14, 15, 16, 17, 18, 19]
const NEIGHBORS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

const TILE_PORTS: Dictionary = {
	"sg_tile_straight": {"top": true, "right": false, "bottom": true, "left": false},
	"sg_tile_elbow": {"top": true, "right": true, "bottom": false, "left": false},
	"sg_tile_splitter": {"top": true, "right": true, "bottom": false, "left": true},
	"sg_tile_bridge": {"top": true, "right": true, "bottom": true, "left": true},
	"sg_tile_delay": {"top": true, "right": false, "bottom": true, "left": false},
	"sg_tile_valve": {"top": true, "right": false, "bottom": true, "left": false},
}


func test_remaining_tile_ports_align_to_conduit_band_and_dark_outline() -> void:
	for tile_name: String in TILE_PORTS.keys():
		for frame: Image in _tile_frames(tile_name):
			_assert_tile_ports(frame, TILE_PORTS[tile_name], tile_name)
			var report: Dictionary = _non_port_edge_report(frame, TILE_PORTS[tile_name], 3.0)
			assert_eq(int(report["bad_edges"]), 0, tile_name + " non-port edge contrast >=3:1")
			assert_eq(int(report["non_ink_edges"]), 0, tile_name + " non-port edge INK/BARK")


func test_remaining_tiles_use_recessed_wood_rimmed_plates() -> void:
	for tile_name: String in TILE_PORTS.keys():
		for frame: Image in _tile_frames(tile_name):
			var wood: int = _count_family(frame, WOOD_RIM_INDICES)
			var recess: int = _count_family(frame, RECESS_INDICES)
			assert_gte(wood, 90, tile_name + " wood/stone rim pixels")
			assert_gte(recess, 80, tile_name + " recessed CREAM_SHADOW plate pixels")
			assert_true(
				_count_isolated_pixels(frame) < 10, tile_name + " isolated-pixel noise < 10"
			)


func test_valve_frames_share_brass_wheel_housing() -> void:
	var sheet: Image = _load_png(SG_ART_DIR + "sg_tile_valve.sheet.png")
	var hexes: Dictionary = _palette_hex_set()
	assert_eq(sheet.get_size(), Vector2i(64, 32), "valve sheet")
	_assert_frame_palette(sheet, 32, 32, 0, hexes, "sg_tile_valve")
	_assert_frame_palette(sheet, 32, 32, 1, hexes, "sg_tile_valve")
	var open_frame: Image = _frame_region(sheet, 32, 32, 0)
	var closed_frame: Image = _frame_region(sheet, 32, 32, 1)
	assert_ne(
		_frame_hash(sheet, 32, 32, 0),
		_frame_hash(sheet, 32, 32, 1),
		"valve open/closed frames differ"
	)
	var shutter_rect := Rect2i(7, 13, 18, 6)
	assert_eq(
		_pixel_diff_outside_rect(open_frame, closed_frame, shutter_rect),
		0,
		"valve wheel housing and plate stay identical outside the shutter bar"
	)
	assert_gt(
		_pixel_diff_inside_rect(open_frame, closed_frame, shutter_rect),
		0,
		"valve shutter bar changes the center"
	)
	assert_gte(_count_family(open_frame, GOLD_INDICES), 60, "open frame shared brass wheel")
	assert_gte(_count_family(closed_frame, GOLD_INDICES), 60, "closed frame shared brass wheel")
	assert_eq(_count_family(open_frame, TERRACOTTA_INDICES), 0, "open frame keeps passage clear")
	assert_gte(
		_count_family(closed_frame, TERRACOTTA_INDICES), 40, "closed frame terracotta shutter bar"
	)


func test_all_eight_tile_silhouettes_are_pairwise_distinct() -> void:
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
		assert_eq(img.get_size(), Vector2i(32, 32), tile_name)
		tile_hashes.append(_frame_hash(img, 32, 32, 0))
	for first: int in range(tile_hashes.size()):
		for second: int in range(first + 1, tile_hashes.size()):
			assert_ne(
				tile_hashes[first],
				tile_hashes[second],
				"%s vs %s" % [tile_names[first], tile_names[second]]
			)


func test_vfx_frames_anchor_contrast_on_cream_and_stay_clean() -> void:
	var hexes: Dictionary = _palette_hex_set()
	for sprite_name: String in ["sg_pulse_light", "sg_bloom_glow", "sg_blocked_puff"]:
		var sheet_path: String = SG_ART_DIR + sprite_name + ".sheet.png"
		var sheet: Image = _load_png(sheet_path)
		assert_eq(sheet.get_size(), Vector2i(128, 32), sprite_name)
		for index: int in range(4):
			_assert_frame_palette(sheet, 32, 32, index, hexes, sprite_name)
			var frame: Image = _frame_region(sheet, 32, 32, index)
			var report: Dictionary = _cream_report(frame, 3.0)
			assert_eq(
				int(report["bad_edges"]),
				0,
				"%s[%d] silhouette contrast >=3:1 vs CREAM" % [sprite_name, index]
			)
			assert_eq(
				int(report["non_ink_edges"]),
				0,
				"%s[%d] silhouette INK/BARK outline" % [sprite_name, index]
			)
			var painted: int = int(_frame_bounds(sheet, 32, 32, index)["count"])
			assert_gte(
				int(report["anchors"]) * 100,
				painted * 30,
				"%s[%d] dark contrast anchors" % [sprite_name, index]
			)
			assert_true(
				_count_isolated_pixels(frame) < 10,
				"%s[%d] isolated-pixel noise < 10" % [sprite_name, index]
			)


func test_vfx_and_valve_preserve_frame_ids_counts_and_durations() -> void:
	var specs: Array[Dictionary] = [
		{"name": "sg_tile_valve", "ids": ["closed"], "durations": [200]},
		{"name": "sg_pulse_light", "ids": ["ray1", "ray2", "ray3"], "durations": [140, 140, 140]},
		{
			"name": "sg_bloom_glow",
			"ids": ["spread", "petals", "sparkle"],
			"durations": [160, 160, 160]
		},
		{
			"name": "sg_blocked_puff",
			"ids": ["wobble", "disperse", "settle"],
			"durations": [140, 140, 140]
		},
	]
	for spec: Dictionary in specs:
		var sprite_name: String = String(spec["name"])
		var expected_ids: Array = spec["ids"]
		var expected_durations: Array = spec["durations"]
		var recipe: Dictionary = _read_json(SG_RECIPE_DIR + sprite_name + ".px.json")
		assert_eq(String(recipe["version"]), "1.4", sprite_name)
		assert_eq(int(recipe["meta"]["width"]), 32, sprite_name)
		assert_eq(int(recipe["meta"]["height"]), 32, sprite_name)
		var frames: Array = recipe.get("frames", [])
		assert_eq(frames.size(), expected_ids.size(), sprite_name)
		for index: int in range(frames.size()):
			assert_eq(String(frames[index]["id"]), String(expected_ids[index]), sprite_name)
			assert_eq(int(frames[index]["duration"]), int(expected_durations[index]), sprite_name)
		var sheet_png_path: String = SG_ART_DIR + sprite_name + ".sheet.png"
		assert_eq(
			_png_size(sheet_png_path), Vector2i(32 * (expected_ids.size() + 1), 32), sprite_name
		)
		assert_eq(_png_size(SG_ART_DIR + sprite_name + ".png"), Vector2i(32, 32), sprite_name)
		var sheet_json_path: String = SG_ART_DIR + sprite_name + ".sheet.json"
		var sheet_meta_path: String = SG_ART_DIR + sprite_name + ".sheet.meta.json"
		assert_eq(
			FileAccess.get_file_as_bytes(sheet_json_path),
			FileAccess.get_file_as_bytes(sheet_meta_path),
			sprite_name + " sheet.json matches sheet.meta.json"
		)
		var sheet_data: Dictionary = _read_json(sheet_json_path)
		var sheet_frames: Array = sheet_data["generic"]["sheet"]
		assert_eq(sheet_frames.size(), expected_ids.size() + 1, sprite_name)
		var total_ms: int = 0
		for index: int in range(expected_ids.size()):
			assert_eq(
				String(sheet_frames[index + 1].get("id", "")),
				String(expected_ids[index]),
				sprite_name
			)
			assert_eq(
				int(sheet_frames[index + 1].get("duration", 0)),
				int(expected_durations[index]),
				sprite_name
			)
			total_ms += int(expected_durations[index])
		var timeline_frames: Array = sheet_data["generic"]["timeline"]["frames"]
		assert_eq(timeline_frames.size(), expected_ids.size() + 1, sprite_name)
		assert_eq(int(sheet_data["generic"]["timeline"]["total_ms"]), total_ms, sprite_name)
		var sheet: Image = _load_png(sheet_png_path)
		var hashes: Array[String] = []
		for index: int in range(expected_ids.size() + 1):
			hashes.append(_frame_hash(sheet, 32, 32, index))
		for first: int in range(hashes.size()):
			for second: int in range(first + 1, hashes.size()):
				assert_ne(hashes[first], hashes[second], sprite_name + " frames distinct")


func test_locked_marker_matches_brass_lock_language() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var img: Image = _load_png(SG_ART_DIR + "sg_locked_marker.png")
	assert_eq(img.get_size(), Vector2i(32, 32), "sg_locked_marker")
	_assert_frame_palette(img, 32, 32, 0, hexes, "sg_locked_marker")
	var gold_family: int = _count_family(img, GOLD_INDICES)
	var bright_gold: int = _count_family(img, BRIGHT_GOLD_INDICES)
	var deep_gold: int = _count_family(img, [17])
	assert_gte(gold_family, 180, "locked_marker brass body/shackle")
	assert_gte(bright_gold, 110, "locked_marker bright GOLD/GOLD_LIGHT faces")
	assert_gt(bright_gold, deep_gold, "locked_marker top-left brass catchlight beats deep shadow")
	var report: Dictionary = _cream_report(img, 3.0)
	assert_eq(int(report["bad_edges"]), 0, "locked_marker silhouette contrast >=3:1 vs CREAM")
	assert_eq(int(report["non_ink_edges"]), 0, "locked_marker dark INK/BARK outline")
	assert_true(_count_isolated_pixels(img) < 10, "locked_marker isolated-pixel noise < 10")
	var keyhole_region := Rect2i(13, 17, 6, 8)
	assert_gte(
		_count_family(img.get_region(keyhole_region), [0]),
		10,
		"locked_marker dark keyhole in body center"
	)
	var recipe: Dictionary = _read_json(SG_RECIPE_DIR + "sg_locked_marker.px.json")
	assert_eq(int(recipe["meta"]["width"]), 32, "locked_marker recipe width")
	assert_eq(int(recipe["meta"]["height"]), 32, "locked_marker recipe height")


func test_blocked_cell_uses_directional_faceted_shading() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var img: Image = _load_png(SG_ART_DIR + "sg_blocked_cell.png")
	assert_eq(img.get_size(), Vector2i(32, 32), "sg_blocked_cell")
	_assert_frame_palette(img, 32, 32, 0, hexes, "sg_blocked_cell")
	assert_true(_count_isolated_pixels(img) < 10, "blocked_cell isolated-pixel noise < 10")
	var report: Dictionary = _cream_report(img, 3.0)
	assert_eq(int(report["bad_edges"]), 0, "blocked_cell silhouette contrast >=3:1 vs CREAM")
	assert_eq(int(report["non_ink_edges"]), 0, "blocked_cell dark INK/BARK outline")
	var light_facet: int = _count_family(img, CREAM_LIGHT_INDICES)
	var dark_facet: int = _count_family(img, DARK_FACET_INDICES)
	assert_gte(light_facet, 30, "blocked_cell top-left lit facet")
	assert_gte(dark_facet, 100, "blocked_cell shadowed stone planes")
	var top_left := Rect2i(0, 0, 16, 16)
	var bottom_right := Rect2i(16, 16, 16, 16)
	var tl_light: int = _count_family(img.get_region(top_left), CREAM_LIGHT_INDICES)
	var br_light: int = _count_family(img.get_region(bottom_right), CREAM_LIGHT_INDICES)
	var tl_dark: int = _count_family(img.get_region(top_left), DARK_FACET_INDICES)
	var br_dark: int = _count_family(img.get_region(bottom_right), DARK_FACET_INDICES)
	assert_gte(tl_light, br_light + 20, "blocked_cell key light biases lit facets top-left")
	assert_gt(br_dark, tl_dark, "blocked_cell shadow facets bias bottom-right")
	var recipe: Dictionary = _read_json(SG_RECIPE_DIR + "sg_blocked_cell.px.json")
	assert_eq(int(recipe["meta"]["width"]), 32, "blocked_cell recipe width")
	assert_eq(int(recipe["meta"]["height"]), 32, "blocked_cell recipe height")


func _tile_frames(tile_name: String) -> Array[Image]:
	var frames: Array[Image] = []
	if tile_name == "sg_tile_valve":
		var sheet: Image = _load_png(SG_ART_DIR + tile_name + ".sheet.png")
		frames.append(_frame_region(sheet, 32, 32, 0))
		frames.append(_frame_region(sheet, 32, 32, 1))
	else:
		frames.append(_load_png(SG_ART_DIR + tile_name + ".png"))
	return frames


func _assert_tile_ports(frame: Image, ports: Dictionary, label: String) -> void:
	for side: String in ["top", "bottom", "left", "right"]:
		var expected: Array[int] = []
		if bool(ports[side]):
			expected = CONDUIT_PORT_BAND
		assert_eq(_edge_band(frame, side), expected, "%s %s port" % [label, side])


func _is_port_edge(x: int, y: int, ports: Dictionary) -> bool:
	if y == 0 and bool(ports["top"]) and CONDUIT_PORT_BAND.has(x):
		return true
	if y == 31 and bool(ports["bottom"]) and CONDUIT_PORT_BAND.has(x):
		return true
	if x == 0 and bool(ports["left"]) and CONDUIT_PORT_BAND.has(y):
		return true
	if x == 31 and bool(ports["right"]) and CONDUIT_PORT_BAND.has(y):
		return true
	return false


func _non_port_edge_report(frame: Image, ports: Dictionary, threshold: float) -> Dictionary:
	var bad_edges: int = 0
	var non_ink_edges: int = 0
	for y: int in range(frame.get_height()):
		for x: int in range(frame.get_width()):
			var pixel: Color = frame.get_pixel(x, y)
			if pixel.a <= 0.5:
				continue
			var edge: bool = false
			for step: Vector2i in NEIGHBORS:
				var nx: int = x + step.x
				var ny: int = y + step.y
				if nx < 0 or ny < 0 or nx >= frame.get_width() or ny >= frame.get_height():
					edge = true
				elif frame.get_pixel(nx, ny).a <= 0.5:
					edge = true
			if not edge or _is_port_edge(x, y, ports):
				continue
			if _cream_contrast(pixel) < threshold:
				bad_edges += 1
			if not INK_INDICES.has(_pixel_palette_index(pixel)):
				non_ink_edges += 1
	return {"bad_edges": bad_edges, "non_ink_edges": non_ink_edges}


func _pixel_diff_outside_rect(first: Image, second: Image, rect: Rect2i) -> int:
	var diff: int = 0
	for y: int in range(first.get_height()):
		for x: int in range(first.get_width()):
			if rect.has_point(Vector2i(x, y)):
				continue
			if first.get_pixel(x, y).to_rgba32() != second.get_pixel(x, y).to_rgba32():
				diff += 1
	return diff


func _pixel_diff_inside_rect(first: Image, second: Image, rect: Rect2i) -> int:
	var diff: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			if first.get_pixel(x, y).to_rgba32() != second.get_pixel(x, y).to_rgba32():
				diff += 1
	return diff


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


func _frame_region(img: Image, width: int, height: int, index: int) -> Image:
	return img.get_region(Rect2i(index * width, 0, width, height))


func _frame_hash(img: Image, width: int, height: int, index: int) -> String:
	return _hash_bytes(_frame_region(img, width, height, index).get_data())


func _hash_bytes(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()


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


func _edge_band(frame: Image, side: String) -> Array[int]:
	var coords: Array[int] = []
	var horizontal: bool = side == "top" or side == "bottom"
	var length: int = frame.get_width() if horizontal else frame.get_height()
	for index: int in range(length):
		var x: int = index if horizontal else (0 if side == "left" else frame.get_width() - 1)
		var y: int = 0 if side == "top" else (frame.get_height() - 1 if side == "bottom" else index)
		if frame.get_pixel(x, y).a > 0.5:
			coords.append(index)
	return coords


func _count_isolated_pixels(frame: Image) -> int:
	var count: int = 0
	for y: int in range(frame.get_height()):
		for x: int in range(frame.get_width()):
			var pixel: Color = frame.get_pixel(x, y)
			if pixel.a <= 0.5:
				continue
			var linked: bool = false
			for step: Vector2i in NEIGHBORS:
				var nx: int = x + step.x
				var ny: int = y + step.y
				if nx < 0 or ny < 0 or nx >= frame.get_width() or ny >= frame.get_height():
					continue
				var neighbor: Color = frame.get_pixel(nx, ny)
				if neighbor.a > 0.5 and neighbor.to_rgba32() == pixel.to_rgba32():
					linked = true
			if not linked:
				count += 1
	return count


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


func _pixel_palette_index(pixel: Color) -> int:
	var hex: String = "#" + pixel.to_html(false)
	for index: int in range(Palette.COLORS.size()):
		if "#" + Palette.COLORS[index].to_html(false) == hex:
			return index
	return -1


func _linear(value: float) -> float:
	return value / 12.92 if value <= 0.04045 else pow((value + 0.055) / 1.055, 2.4)


func _cream_contrast(color: Color) -> float:
	var cream: Color = Palette.COLORS[5]
	var lum: float = (
		0.2126 * _linear(color.r) + 0.7152 * _linear(color.g) + 0.0722 * _linear(color.b)
	)
	var cream_lum: float = (
		0.2126 * _linear(cream.r) + 0.7152 * _linear(cream.g) + 0.0722 * _linear(cream.b)
	)
	return (maxf(lum, cream_lum) + 0.05) / (minf(lum, cream_lum) + 0.05)


func _cream_report(frame: Image, threshold: float) -> Dictionary:
	var anchors: int = 0
	var bad_edges: int = 0
	var non_ink_edges: int = 0
	for y: int in range(frame.get_height()):
		for x: int in range(frame.get_width()):
			var pixel: Color = frame.get_pixel(x, y)
			if pixel.a <= 0.5:
				continue
			var contrast: float = _cream_contrast(pixel)
			if contrast >= threshold:
				anchors += 1
			var edge: bool = false
			for step: Vector2i in NEIGHBORS:
				var nx: int = x + step.x
				var ny: int = y + step.y
				if nx < 0 or ny < 0 or nx >= frame.get_width() or ny >= frame.get_height():
					edge = true
				elif frame.get_pixel(nx, ny).a <= 0.5:
					edge = true
			if edge and contrast < threshold:
				bad_edges += 1
			if edge and not INK_INDICES.has(_pixel_palette_index(pixel)):
				non_ink_edges += 1
	return {"anchors": anchors, "bad_edges": bad_edges, "non_ink_edges": non_ink_edges}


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
