extends GdToolsTest

## Pixel-hygiene contracts for the 15 standardized 24x24 UI icons, the 3 refreshed
## brand assets, and the retired seed_sprout_motif relic (RM-12).
## Pure FileAccess / JSON / PNG-byte checks so the suite needs no import cache.

const Palette := preload("res://common/ui/warm_garden_palette.gd")

const UI_ART_DIR := "res://assets/art/ui/"
const BRAND_ART_DIR := "res://assets/art/brand/"

const INK_INDICES: Array[int] = [0, 1]
const WATER_LIGHT_INDEX: int = 16
const NEIGHBORS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
const WORDMARK_SPLASH_OFFSET := Vector2i(24, 14)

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

const RETIRED_MOTIF_PATHS: Array[String] = [
	"res://art/recipes/boot/seed_sprout_motif.px.json",
	"res://assets/art/boot/seed_sprout_motif.png",
	"res://assets/art/boot/seed_sprout_motif.png.import",
]


func test_all_ui_icons_pass_palette_outline_noise_and_distinct_hashes() -> void:
	var disk_icons: Array[String] = []
	for file_name: String in DirAccess.get_files_at(UI_ART_DIR):
		if file_name.begins_with("ui_icon_") and file_name.ends_with(".png"):
			disk_icons.append(file_name.trim_suffix(".png"))
	disk_icons.sort()
	var expected_icons: Array[String] = UI_ICONS.duplicate()
	expected_icons.sort()
	assert_eq(disk_icons, expected_icons, "UI_ICONS list matches ui_icon_*.png files on disk")
	var hexes: Dictionary = _palette_hex_set()
	var hashes: Array[String] = []
	for icon_name: String in UI_ICONS:
		var path: String = UI_ART_DIR + icon_name + ".png"
		var img: Image = _load_png(path)
		assert_eq(img.get_size(), Vector2i(24, 24), icon_name + " size 24x24")
		_assert_palette_and_alpha(img, hexes, icon_name, true)
		var iso4: int = _count_isolated_pixels(img)
		assert_true(iso4 < 10, "%s isolated px %d >= 10" % [icon_name, iso4])
		assert_eq(
			_count_non_ink_edges(img), 0, icon_name + " exterior silhouette must use INK/BARK"
		)
		hashes.append(_hash_bytes(img.get_data()))
	for first: int in range(hashes.size()):
		for second: int in range(first + 1, hashes.size()):
			assert_ne(
				hashes[first], hashes[second], "%s vs %s" % [UI_ICONS[first], UI_ICONS[second]]
			)


func test_rotate_icon_keeps_clean_one_pixel_border_margin() -> void:
	var img: Image = _load_png(UI_ART_DIR + "ui_icon_rotate.png")
	assert_eq(img.get_size(), Vector2i(24, 24), "ui_icon_rotate size")
	for x: int in range(24):
		assert_eq(img.get_pixel(x, 0).a, 0.0, "ui_icon_rotate row 0 transparent at x=%d" % x)
		assert_eq(img.get_pixel(x, 23).a, 0.0, "ui_icon_rotate row 23 transparent at x=%d" % x)
	for y: int in range(24):
		assert_eq(img.get_pixel(0, y).a, 0.0, "ui_icon_rotate col 0 transparent at y=%d" % y)
		assert_eq(img.get_pixel(23, y).a, 0.0, "ui_icon_rotate col 23 transparent at y=%d" % y)


func test_app_icon_has_transparent_corners_and_low_water_light() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var img: Image = _load_png(BRAND_ART_DIR + "app_icon.png")
	assert_eq(img.get_size(), Vector2i(64, 64), "app_icon size")
	_assert_palette_and_alpha(img, hexes, "app_icon", true)
	for corner: Vector2i in [
		Vector2i(0, 0),
		Vector2i(63, 0),
		Vector2i(0, 63),
		Vector2i(63, 63),
	]:
		assert_eq(img.get_pixelv(corner).a, 0.0, "app_icon corner %s transparent" % corner)
	var total: int = 64 * 64
	var water_light: int = _count_palette_index(img, WATER_LIGHT_INDEX)
	assert_true(
		water_light * 100 < total * 30,
		"app_icon WATER_LIGHT %d/%d must be < 30%%" % [water_light, total]
	)


func test_boot_splash_is_opaque_and_low_water_light() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var img: Image = _load_png(BRAND_ART_DIR + "boot_splash.png")
	assert_eq(img.get_size(), Vector2i(256, 144), "boot_splash size")
	_assert_palette_and_alpha(img, hexes, "boot_splash", false)
	var total: int = 256 * 144
	var water_light: int = _count_palette_index(img, WATER_LIGHT_INDEX)
	assert_true(
		water_light * 100 < total * 35,
		"boot_splash WATER_LIGHT %d/%d must be < 35%%" % [water_light, total]
	)


func test_wordmark_has_zero_water_light_and_matches_boot_splash() -> void:
	var hexes: Dictionary = _palette_hex_set()
	var wordmark: Image = _load_png(UI_ART_DIR + "ui_wordmark_pocket_workshop.png")
	var splash: Image = _load_png(BRAND_ART_DIR + "boot_splash.png")
	assert_eq(wordmark.get_size(), Vector2i(208, 32), "wordmark size")
	_assert_palette_and_alpha(wordmark, hexes, "ui_wordmark_pocket_workshop", true)
	assert_eq(
		_count_palette_index(wordmark, WATER_LIGHT_INDEX), 0, "wordmark uses zero WATER_LIGHT"
	)
	var opaque_checked: int = 0
	for y: int in range(wordmark.get_height()):
		for x: int in range(wordmark.get_width()):
			var pixel: Color = wordmark.get_pixel(x, y)
			if pixel.a <= 0.5:
				continue
			opaque_checked += 1
			var splash_pixel: Color = splash.get_pixel(
				WORDMARK_SPLASH_OFFSET.x + x, WORDMARK_SPLASH_OFFSET.y + y
			)
			assert_eq(
				splash_pixel.to_rgba32(),
				pixel.to_rgba32(),
				"wordmark mismatch on boot_splash at (%d, %d)" % [x, y]
			)
	assert_gt(opaque_checked, 0, "wordmark has opaque pixels")


func test_retired_seed_sprout_motif_files_are_removed() -> void:
	for path: String in RETIRED_MOTIF_PATHS:
		assert_false(FileAccess.file_exists(path), "retired motif still exists: " + path)


func _palette_hex_set() -> Dictionary:
	var hexes: Dictionary = {}
	for color: Color in Palette.COLORS:
		hexes["#" + color.to_html(false)] = true
	return hexes


func _assert_palette_and_alpha(
	img: Image, hexes: Dictionary, label: String, allow_transparent: bool
) -> void:
	for y: int in range(img.get_height()):
		for x: int in range(img.get_width()):
			var pixel: Color = img.get_pixel(x, y)
			if pixel.a == 0.0:
				assert_true(
					allow_transparent, "%s must be 100%% opaque at (%d, %d)" % [label, x, y]
				)
				continue
			assert_eq(pixel.a, 1.0, "%s non-binary alpha at (%d, %d)" % [label, x, y])
			var hex: String = "#" + pixel.to_html(false)
			assert_true(hexes.has(hex), "%s off-palette %s at (%d, %d)" % [label, hex, x, y])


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
					break
			if not linked:
				count += 1
	return count


func _count_non_ink_edges(frame: Image) -> int:
	var non_ink: int = 0
	for y: int in range(frame.get_height()):
		for x: int in range(frame.get_width()):
			var pixel: Color = frame.get_pixel(x, y)
			if pixel.a <= 0.5:
				continue
			var is_edge: bool = false
			for step: Vector2i in NEIGHBORS:
				var nx: int = x + step.x
				var ny: int = y + step.y
				if nx < 0 or ny < 0 or nx >= frame.get_width() or ny >= frame.get_height():
					is_edge = true
					break
				if frame.get_pixel(nx, ny).a <= 0.5:
					is_edge = true
					break
			if is_edge and not INK_INDICES.has(_pixel_palette_index(pixel)):
				non_ink += 1
	return non_ink


func _count_palette_index(img: Image, target_index: int) -> int:
	var target_hex: String = "#" + Palette.COLORS[target_index].to_html(false)
	var count: int = 0
	for y: int in range(img.get_height()):
		for x: int in range(img.get_width()):
			var pixel: Color = img.get_pixel(x, y)
			if pixel.a > 0.5 and "#" + pixel.to_html(false) == target_hex:
				count += 1
	return count


func _pixel_palette_index(pixel: Color) -> int:
	var hex: String = "#" + pixel.to_html(false)
	for index: int in range(Palette.COLORS.size()):
		if "#" + Palette.COLORS[index].to_html(false) == hex:
			return index
	return -1


func _hash_bytes(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()


func _load_png(path: String) -> Image:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var img := Image.new()
	var err: int = img.load_png_from_buffer(bytes)
	assert_eq(err, OK, path)
	return img
