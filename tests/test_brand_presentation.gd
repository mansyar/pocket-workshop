extends GdToolsTest

## Brand, theme, localization, and main-scene wiring checks for the playable
## Signal Garden build. Kept to plain text resources so the suite does not depend
## on the import cache, except where a compiled resource must load.

const Palette := preload("res://common/ui/warm_garden_palette.gd")

const PALETTE_RECIPE_PATH := "res://art/recipes/warm_garden_morning.px.json"
const MOTIF_RECIPE_PATH := "res://art/recipes/boot/seed_sprout_motif.px.json"
const ICON_RECIPE_PATH := "res://art/recipes/brand/app_icon.px.json"
const SPLASH_RECIPE_PATH := "res://art/recipes/brand/boot_splash.px.json"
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


func test_px_recipe_renders_are_committed() -> void:
	assert_true(FileAccess.file_exists("res://assets/art/boot/seed_sprout_motif.png"))
	assert_true(FileAccess.file_exists("res://assets/art/brand/app_icon.png"))
	assert_true(FileAccess.file_exists("res://assets/art/brand/boot_splash.png"))
	assert_true(FileAccess.file_exists("res://assets/art/palette/warm_garden_morning.png"))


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
	assert_eq(translation.get_message(&"CARD_DEV_01_TITLE"), "First sprout")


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


func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(parsed is Dictionary)
	return parsed as Dictionary
