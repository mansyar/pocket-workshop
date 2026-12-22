extends GdToolsTest

## Brand, theme, localization, and main-scene wiring checks for the playable
## Signal Garden build. Kept to plain text resources so the suite does not depend
## on the import cache, except where a compiled resource must load.

const Palette := preload("res://common/ui/warm_garden_palette.gd")

const PALETTE_RECIPE_PATH := "res://art/recipes/warm_garden_morning.px.json"
const MOTIF_RECIPE_PATH := "res://art/recipes/boot/seed_sprout_motif.px.json"
const ICON_RECIPE_PATH := "res://art/recipes/brand/app_icon.px.json"
const SPLASH_RECIPE_PATH := "res://art/recipes/brand/boot_splash.px.json"
const WORDMARK_RECIPE_PATH := "res://art/recipes/ui/ui_wordmark_pocket_workshop.px.json"
const WORDMARK_RENDER_PATH := "res://assets/art/ui/ui_wordmark_pocket_workshop.png"
const ICON_RENDER_PATH := "res://assets/art/brand/app_icon.png"
const SPLASH_RENDER_PATH := "res://assets/art/brand/boot_splash.png"
const MOTIF_RENDER_PATH := "res://assets/art/boot/seed_sprout_motif.png"
const SG_TRANSLATION_PATH := "res://common/i18n/sg_strings.en.translation"
const SG_TRANSLATION_SOURCE_PATH := "res://common/i18n/sg_strings.csv"
const BOOT_TRANSLATION_PATH := "res://common/i18n/boot_strings.en.translation"
const THEME_PATH := "res://common/ui/storybook_theme.tres"
const FONT_PATH := "res://assets/fonts/PixelifySans-Regular.ttf"
const OFL_PATH := "res://assets/fonts/OFL.txt"
const PLAY_SCENE_PATH := "res://games/signal_garden/ui/play_scene.tscn"
const RETIRED_BOOT_PATHS: Array[String] = [
	"res://common/ui/foundation_boot.gd",
	"res://common/ui/foundation_boot.gd.uid",
	"res://common/ui/foundation_boot.tscn",
	"res://common/i18n/boot_strings.csv",
	"res://common/i18n/boot_strings.csv.import",
	"res://common/i18n/boot_strings.en.translation",
]


func test_palette_recipe_matches_runtime_constants() -> void:
	var recipe: Dictionary = _read_json(PALETTE_RECIPE_PATH)
	var colors: Array = recipe["palette"]["main"]["colors"]
	assert_between(colors.size(), 16, 24)
	assert_eq(colors.size(), Palette.COLORS.size())
	for index: int in range(colors.size()):
		var runtime_hex: String = "#" + Palette.COLORS[index].to_html(false)
		assert_eq(String(colors[index]).to_lower(), runtime_hex)


func test_px_recipes_share_the_warm_garden_palette() -> void:
	var expected: Array = _read_json(PALETTE_RECIPE_PATH)["palette"]["main"]["colors"]
	assert_eq(_read_json(MOTIF_RECIPE_PATH)["palette"]["main"]["colors"], expected)
	assert_eq(_read_json(ICON_RECIPE_PATH)["palette"]["main"]["colors"], expected)
	assert_eq(_read_json(SPLASH_RECIPE_PATH)["palette"]["main"]["colors"], expected)
	assert_eq(_read_json(WORDMARK_RECIPE_PATH)["palette"]["main"]["colors"], expected)


func test_px_recipe_renders_are_committed() -> void:
	assert_true(FileAccess.file_exists(MOTIF_RENDER_PATH))
	assert_true(FileAccess.file_exists(ICON_RENDER_PATH))
	assert_true(FileAccess.file_exists(SPLASH_RENDER_PATH))
	assert_true(FileAccess.file_exists(WORDMARK_RENDER_PATH))
	assert_true(FileAccess.file_exists("res://assets/art/palette/warm_garden_morning.png"))


func test_brand_recipes_and_renders_share_palette_dims_and_binary_alpha() -> void:
	var expected_colors: Array = _read_json(PALETTE_RECIPE_PATH)["palette"]["main"]["colors"]
	var hexes: Dictionary = {}
	for raw_hex: Variant in expected_colors:
		hexes[String(raw_hex).to_lower()] = true
	for spec: Dictionary in _brand_asset_specs():
		var name: String = String(spec["name"])
		var recipe_path: String = String(spec["recipe"])
		var render_path: String = String(spec["render"])
		assert_true(FileAccess.file_exists(recipe_path), name)
		assert_true(FileAccess.file_exists(render_path), name)
		var recipe: Dictionary = _read_json(recipe_path)
		assert_eq(int(recipe["meta"]["width"]), int(spec["w"]), name)
		assert_eq(int(recipe["meta"]["height"]), int(spec["h"]), name)
		assert_eq(String(recipe["meta"]["alpha_mode"]), "binary", name)
		assert_eq(recipe["palette"]["main"]["colors"], expected_colors, name)
		assert_false(recipe.has("frames") and not (recipe["frames"] as Array).is_empty(), name)
		assert_true(recipe.has("anchors") and (recipe["anchors"] as Dictionary).has("pivot"), name)
		for layer: Dictionary in recipe["layers"]:
			var ops: Array = layer["ops"]
			assert_gt(ops.size(), 0, name)
			for op: Dictionary in ops:
				if op.has("color"):
					var color: String = String(op["color"])
					var slot: String = color.trim_prefix("main.")
					assert_true(color.begins_with("main."), name)
					assert_true(slot.is_valid_int(), name)
					assert_between(int(slot), 0, expected_colors.size() - 1)
		assert_eq(_png_size(render_path), Vector2i(int(spec["w"]), int(spec["h"])), name)
		var img: Image = _load_png(render_path)
		var painted: int = 0
		var transparent: int = 0
		for y: int in range(img.get_height()):
			for x: int in range(img.get_width()):
				var pixel: Color = img.get_pixel(x, y)
				if pixel.a == 0.0:
					transparent += 1
					continue
				assert_eq(pixel.a, 1.0, "%s non-binary alpha" % name)
				painted += 1
				var hex: String = "#" + pixel.to_html(false)
				assert_true(hexes.has(hex), "%s off-palette pixel %s" % [name, hex])
		assert_gt(painted, 0, name)
		if bool(spec["allows_transparency"]):
			assert_gt(transparent, 0, name)
		else:
			assert_eq(transparent, 0, name)


func test_wordmark_is_crisp_pixel_lettering_that_fits_the_shed_header() -> void:
	var recipe: Dictionary = _read_json(WORDMARK_RECIPE_PATH)
	var width: int = int(recipe["meta"]["width"])
	var height: int = int(recipe["meta"]["height"])
	assert_eq(width, 208)
	assert_eq(height, 32)
	# Fits the 640x360 view with safe margins and the 32 px Garden Shed header row.
	assert_lte(width, 608 - 32)
	assert_lte(height, 32)
	var layers: Array = recipe["layers"]
	assert_eq(layers.size(), 1)
	var ops: Array = (layers[0] as Dictionary)["ops"]
	assert_gte(ops.size(), 2)
	for op: Dictionary in ops:
		assert_eq(String(op["op"]), "ascii_blit")
		var grid: Array = op["grid"]
		assert_gt(grid.size(), 0)
		var row_width: int = String(grid[0]).length()
		for row: Variant in grid:
			assert_eq(String(row).length(), row_width)
		assert_true(op.has("legend"))
		for slot_value: Variant in (op["legend"] as Dictionary).values():
			var slot_color: String = String(slot_value)
			assert_true(slot_color.begins_with("main."), "wordmark legend slot")
			assert_between(int(slot_color.trim_prefix("main.")), 0, 19)


func test_credits_describe_final_brand_art_without_placeholder_wording() -> void:
	var credits_text: String = FileAccess.get_file_as_string("res://CREDITS.md")
	assert_false(credits_text.contains("Placeholder application icon"))
	assert_false(credits_text.to_lower().contains("placeholder"))
	assert_string_contains(credits_text, "art/recipes/ui/ui_wordmark_pocket_workshop.px.json")
	assert_string_contains(credits_text, "assets/art/ui/ui_wordmark_pocket_workshop.png")
	assert_string_contains(credits_text.to_lower(), "wordmark")
	assert_string_contains(credits_text, "Final application icon")
	assert_string_contains(credits_text, "Final boot splash")
	assert_string_contains(credits_text, "source of truth")
	assert_string_contains(credits_text, "No third-party or stock art is used")
	assert_string_contains(credits_text, "no engine-default Godot icon")
	assert_string_contains(credits_text, "splash is used in the build")


func test_theme_wires_pixelify_sans_with_default_size() -> void:
	var theme_text: String = FileAccess.get_file_as_string(THEME_PATH)
	assert_string_contains(theme_text, 'type="Theme"')
	assert_string_contains(theme_text, "res://assets/fonts/PixelifySans-Regular.ttf")
	assert_string_contains(theme_text, "default_font =")
	assert_string_contains(theme_text, "default_font_size = 16")
	assert_true(FileAccess.file_exists(FONT_PATH))
	var font_bytes: PackedByteArray = FileAccess.get_file_as_bytes(FONT_PATH)
	assert_gt(font_bytes.size(), 1000)


func test_pixelify_sans_license_is_bundled_and_verified() -> void:
	var license_text: String = FileAccess.get_file_as_string(OFL_PATH)
	assert_string_contains(license_text, "Pixelify Sans Project Authors")
	assert_string_contains(license_text, "SIL OPEN FONT LICENSE Version 1.1")
	var credits_text: String = FileAccess.get_file_as_string("res://CREDITS.md")
	assert_string_contains(credits_text, "Pixelify Sans")
	assert_string_contains(credits_text, "SIL Open Font License")


func test_sg_strings_are_externalized_in_translation_resource() -> void:
	assert_true(FileAccess.file_exists(SG_TRANSLATION_SOURCE_PATH))
	var translation: Translation = load(SG_TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	assert_eq(translation.locale, "en")
	assert_eq(translation.get_message(&"SG_TAB_CARDS"), "Cards")
	assert_eq(translation.get_message(&"SG_ACTION_GROW"), "Grow")
	assert_eq(translation.get_message(&"SG_HINT_TITLE"), "Seed note")
	assert_eq(translation.get_message(&"CARD_01_TITLE"), "First sprout")


func test_project_settings_wire_branding_theme_and_new_main_scene() -> void:
	assert_eq(
		ProjectSettings.get_setting("application/config/icon"),
		"res://assets/art/brand/app_icon.png"
	)
	assert_eq(
		ProjectSettings.get_setting("application/boot_splash/image"),
		"res://assets/art/brand/boot_splash.png"
	)
	assert_true(bool(ProjectSettings.get_setting("application/boot_splash/use_filter")) == false)
	assert_eq(ProjectSettings.get_setting("gui/theme/custom"), THEME_PATH)
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), PLAY_SCENE_PATH)
	assert_true(FileAccess.file_exists(PLAY_SCENE_PATH))
	var packed: PackedScene = load(PLAY_SCENE_PATH) as PackedScene
	assert_not_null(packed)
	assert_true(packed.can_instantiate())
	var translations: PackedStringArray = ProjectSettings.get_setting(
		"internationalization/locale/translations"
	)
	assert_true(translations.has(SG_TRANSLATION_PATH))
	assert_false(translations.has(BOOT_TRANSLATION_PATH))


func test_retired_boot_scene_script_and_strings_are_removed() -> void:
	for path: String in RETIRED_BOOT_PATHS:
		assert_false(FileAccess.file_exists(path), "retired boot path still exists: " + path)
	var translations: PackedStringArray = ProjectSettings.get_setting(
		"internationalization/locale/translations"
	)
	for entry: String in translations:
		assert_false(entry.contains("boot_strings"), "boot translation still registered: " + entry)


func _brand_asset_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = [
		{
			"name": "seed_sprout_motif",
			"recipe": MOTIF_RECIPE_PATH,
			"render": MOTIF_RENDER_PATH,
			"w": 64,
			"h": 64,
			"allows_transparency": true,
		},
		{
			"name": "app_icon",
			"recipe": ICON_RECIPE_PATH,
			"render": ICON_RENDER_PATH,
			"w": 64,
			"h": 64,
			"allows_transparency": true,
		},
		{
			"name": "boot_splash",
			"recipe": SPLASH_RECIPE_PATH,
			"render": SPLASH_RENDER_PATH,
			"w": 256,
			"h": 144,
			"allows_transparency": false,
		},
		{
			"name": "ui_wordmark_pocket_workshop",
			"recipe": WORDMARK_RECIPE_PATH,
			"render": WORDMARK_RENDER_PATH,
			"w": 208,
			"h": 32,
			"allows_transparency": true,
		},
	]
	return specs


func _png_size(path: String) -> Vector2i:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	assert_gte(bytes.size(), 24, path)
	var signature: PackedByteArray = PackedByteArray([137, 80, 78, 71, 13, 10, 26, 10])
	for index: int in range(signature.size()):
		assert_eq(bytes[index], signature[index], path)
	var width: int = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19]
	var height: int = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23]
	return Vector2i(width, height)


func _load_png(path: String) -> Image:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var img := Image.new()
	var err: int = img.load_png_from_buffer(bytes)
	assert_eq(err, OK, path)
	return img


func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(parsed is Dictionary)
	return parsed as Dictionary
