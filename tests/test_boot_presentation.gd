extends GdToolsTest

## Content checks for the Phase 2 boot presentation assets, strings, and theme wiring.
## Kept to plain text resources so the suite does not depend on the import cache.

const Palette := preload("res://common/ui/warm_garden_palette.gd")
const BootScript := preload("res://common/ui/foundation_boot.gd")

const PALETTE_RECIPE_PATH := "res://art/recipes/warm_garden_morning.px.json"
const MOTIF_RECIPE_PATH := "res://art/recipes/boot/seed_sprout_motif.px.json"
const ICON_RECIPE_PATH := "res://art/recipes/brand/app_icon.px.json"
const SPLASH_RECIPE_PATH := "res://art/recipes/brand/boot_splash.px.json"
const TRANSLATION_PATH := "res://common/i18n/boot_strings.en.translation"
const TRANSLATION_SOURCE_PATH := "res://common/i18n/boot_strings.csv"
const THEME_PATH := "res://common/ui/storybook_theme.tres"
const FONT_PATH := "res://assets/fonts/PixelifySans-Regular.ttf"
const OFL_PATH := "res://assets/fonts/OFL.txt"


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


func test_boot_strings_are_externalized_in_translation_resource() -> void:
	assert_true(FileAccess.file_exists(TRANSLATION_SOURCE_PATH))
	var translation: Translation = load(TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	assert_eq(translation.locale, "en")
	assert_eq(translation.get_message(&"BOOT_TITLE"), "Pocket Workshop")
	assert_eq(translation.get_message(&"BOOT_SUBTITLE"), "Signal Garden")
	assert_string_contains(translation.get_message(&"BOOT_NOTE"), "Foundation preview")


func test_boot_script_uses_translation_keys_and_readable_sizes() -> void:
	assert_eq(BootScript.TEXT_TITLE_KEY, &"BOOT_TITLE")
	assert_eq(BootScript.TEXT_SUBTITLE_KEY, &"BOOT_SUBTITLE")
	assert_eq(BootScript.TEXT_NOTE_KEY, &"BOOT_NOTE")
	assert_gte(BootScript.TITLE_FONT_SIZE, 16)
	assert_gte(BootScript.SUBTITLE_FONT_SIZE, 16)
	assert_gte(BootScript.NOTE_FONT_SIZE, 16)
	assert_eq(BootScript.NOTE_FONT_SIZE, 16)
	assert_eq(BootScript.DESIGN_SIZE, Vector2(640.0, 360.0))


func test_theme_stub_wires_pixelify_sans() -> void:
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


func test_project_settings_wire_branding_theme_and_translations() -> void:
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
	assert_eq(
		ProjectSettings.get_setting("application/run/main_scene"),
		"res://common/ui/foundation_boot.tscn"
	)
	var translations: PackedStringArray = ProjectSettings.get_setting(
		"internationalization/locale/translations"
	)
	assert_true(translations.has(TRANSLATION_PATH))


func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(parsed is Dictionary)
	return parsed as Dictionary
