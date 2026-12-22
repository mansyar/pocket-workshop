extends GdToolsTest

const PRESETS_PATH := "res://export_presets.cfg"
const PROJECT_PATH := "res://project.godot"
const GITIGNORE_PATH := "res://.gitignore"
const APP_ICON_PATH := "res://assets/art/brand/app_icon.png"
const PLAY_SCENE_PATH := "res://games/signal_garden/ui/play_scene.tscn"
const WINDOWS_PRESET_NAME := "Windows Desktop"
const ANDROID_PRESET_NAME := "Android"
const WINDOWS_EXPORT_PATH := "build/windows/PocketWorkshop.exe"
const ANDROID_EXPORT_PATH := "build/android/PocketWorkshop-debug.apk"
const ANDROID_GRADLE_DIR := "res://build/android"
const ANDROID_PACKAGE_ID := "com.mansyar.pocketworkshop"
const PRODUCT_NAME := "Pocket Workshop"
const ANDROID_MIN_SDK := "29"
const DEVELOPMENT_EXCLUDE_FILTERS: Array[String] = [
	"addons/gd-tools-*",
	"tests/*",
	"art/recipes/*",
	"conductor/*",
	"tools/*",
]
const AUDIO_ASSET_PATHS: Array[String] = [
	"res://assets/audio/sfx/place.wav",
	"res://assets/audio/sfx/rotate.wav",
	"res://assets/audio/sfx/invalid.wav",
	"res://assets/audio/sfx/valve_toggle.wav",
	"res://assets/audio/sfx/pulse_hum.wav",
	"res://assets/audio/sfx/bloom.wav",
	"res://assets/audio/sfx/card_complete.wav",
	"res://assets/audio/sfx/ui_click.wav",
	"res://assets/audio/ambient/garden_ambience.ogg",
]


func _load_presets() -> ConfigFile:
	var presets := ConfigFile.new()
	var err: int = presets.parse(FileAccess.get_file_as_string(PRESETS_PATH))
	assert_eq(err, OK, "export_presets.cfg should parse")
	return presets


func _preset_section(presets: ConfigFile, preset_name: String) -> String:
	for section: String in presets.get_sections():
		if not section.begins_with("preset.") or section.ends_with(".options"):
			continue
		if presets.get_value(section, "name", "") == preset_name:
			return section
	assert_true(false, "missing export preset: %s" % preset_name)
	return ""


func _preset_count(presets: ConfigFile) -> int:
	var count := 0
	for section: String in presets.get_sections():
		if section.begins_with("preset.") and not section.ends_with(".options"):
			count += 1
	return count


func test_presets_define_local_windows_and_android_targets() -> void:
	var presets := _load_presets()
	assert_eq(_preset_count(presets), 2, "only the Windows and Android presets should be defined")

	var windows_section := _preset_section(presets, WINDOWS_PRESET_NAME)
	assert_ne(windows_section, "")
	assert_eq(presets.get_value(windows_section, "platform", ""), "Windows Desktop")
	assert_eq(presets.get_value(windows_section, "export_path", ""), WINDOWS_EXPORT_PATH)
	assert_eq(presets.get_value(windows_section, "runnable", false), true)
	assert_eq(presets.get_value(windows_section, "export_filter", ""), "all_resources")

	var android_section := _preset_section(presets, ANDROID_PRESET_NAME)
	assert_ne(android_section, "")
	assert_eq(presets.get_value(android_section, "platform", ""), "Android")
	assert_eq(presets.get_value(android_section, "export_path", ""), ANDROID_EXPORT_PATH)
	assert_eq(presets.get_value(android_section, "runnable", false), true)
	assert_eq(presets.get_value(android_section, "export_filter", ""), "all_resources")


func test_windows_release_preset_targets_x86_64_exe_with_original_icon() -> void:
	var presets := _load_presets()
	var options := _preset_section(presets, WINDOWS_PRESET_NAME) + ".options"
	assert_eq(presets.get_value(options, "binary_format/architecture", ""), "x86_64")
	assert_eq(presets.get_value(options, "binary_format/embed_pck", false), true)
	assert_eq(presets.get_value(options, "application/modify_resources", false), true)
	assert_eq(presets.get_value(options, "application/icon", ""), APP_ICON_PATH)
	assert_eq(presets.get_value(options, "application/product_name", ""), PRODUCT_NAME)
	assert_eq(presets.get_value(options, "application/icon_interpolation", -1), 0)
	assert_eq(presets.get_value(options, "codesign/enable", true), false)
	assert_eq(presets.get_value(options, "debug/export_debug_symbols", -1), 0)
	assert_eq(presets.get_value(options, "custom_template/debug", "missing"), "")
	assert_eq(presets.get_value(options, "custom_template/release", "missing"), "")
	assert_true(FileAccess.file_exists(APP_ICON_PATH))
	assert_eq(ProjectSettings.get_setting("application/config/icon"), APP_ICON_PATH)
	assert_eq(ProjectSettings.get_setting("application/config/name"), PRODUCT_NAME)


func test_android_preset_uses_gradle_min_sdk_29_arm64_and_package_id() -> void:
	var presets := _load_presets()
	var options := _preset_section(presets, ANDROID_PRESET_NAME) + ".options"
	assert_eq(presets.get_value(options, "gradle_build/use_gradle_build", false), true)
	assert_eq(presets.get_value(options, "gradle_build/min_sdk", ""), ANDROID_MIN_SDK)
	assert_eq(presets.get_value(options, "gradle_build/export_format", -1), 0)
	assert_eq(
		presets.get_value(options, "gradle_build/gradle_build_directory", ""), ANDROID_GRADLE_DIR
	)
	assert_eq(presets.get_value(options, "gradle_build/android_source_template", "x"), "")
	assert_eq(presets.get_value(options, "architectures/arm64-v8a", false), true)
	assert_eq(presets.get_value(options, "architectures/armeabi-v7a", true), false)
	assert_eq(presets.get_value(options, "architectures/x86", true), false)
	assert_eq(presets.get_value(options, "architectures/x86_64", true), false)
	assert_eq(presets.get_value(options, "package/unique_name", ""), ANDROID_PACKAGE_ID)
	assert_eq(presets.get_value(options, "package/name", ""), PRODUCT_NAME)
	assert_eq(presets.get_value(options, "package/signed", false), true)
	assert_eq(presets.get_value(options, "package/app_category", -1), 2)
	assert_gte(presets.get_value(options, "version/code", 0), 1)
	assert_eq(presets.get_value(options, "custom_template/debug", "missing"), "")
	assert_eq(presets.get_value(options, "custom_template/release", "missing"), "")


func test_android_preset_is_landscape_immersive_and_uses_original_brand_art() -> void:
	var presets := _load_presets()
	var options := _preset_section(presets, ANDROID_PRESET_NAME) + ".options"
	assert_eq(ProjectSettings.get_setting("display/window/handheld/orientation"), 0)
	assert_eq(presets.get_value(options, "screen/immersive_mode", false), true)
	assert_eq(presets.get_value(options, "screen/edge_to_edge", true), false)
	assert_eq(presets.get_value(options, "gesture/swipe_to_dismiss", true), false)
	assert_eq(presets.get_value(options, "launcher_icons/main_192x192", ""), APP_ICON_PATH)
	assert_eq(presets.get_value(options, "splash_screen/icon", ""), APP_ICON_PATH)
	assert_eq(presets.get_value(options, "splash_screen/branding_image", "unset"), "")
	assert_eq(presets.get_value(options, "splash_screen/disable_godot_boot_splash", true), false)

	var boot_background: Color = ProjectSettings.get_setting("application/boot_splash/bg_color")
	var screen_background: Color = presets.get_value(
		options, "screen/background_color", Color.BLACK
	)
	var splash_background: Color = presets.get_value(
		options, "splash_screen/background_color", Color.BLACK
	)
	assert_true(screen_background.is_equal_approx(boot_background))
	assert_true(splash_background.is_equal_approx(boot_background))


func test_project_enables_android_export_prerequisites() -> void:
	assert_eq(
		ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc"), true
	)
	assert_eq(
		ProjectSettings.get_setting("rendering/renderer/rendering_method"), "gl_compatibility"
	)
	assert_eq(
		ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile"),
		"gl_compatibility"
	)
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), PLAY_SCENE_PATH)
	assert_true(FileAccess.file_exists(PLAY_SCENE_PATH))
	assert_eq(ProjectSettings.get_setting("application/config/icon"), APP_ICON_PATH)

	var project_text := FileAccess.get_file_as_string(PROJECT_PATH)
	assert_string_contains(project_text, "window/handheld/orientation=0")
	assert_string_contains(project_text, "textures/vram_compression/import_etc2_astc=true")


func test_export_presets_keep_signing_material_out_of_repo() -> void:
	var presets := _load_presets()
	var options := _preset_section(presets, ANDROID_PRESET_NAME) + ".options"
	for key: String in [
		"keystore/debug",
		"keystore/debug_user",
		"keystore/debug_password",
		"keystore/release",
		"keystore/release_user",
		"keystore/release_password",
	]:
		assert_eq(
			presets.get_value(options, key, "missing"),
			"",
			"keystore setting must stay empty: %s" % key
		)

	var raw := FileAccess.get_file_as_string(PRESETS_PATH).to_lower()
	for forbidden: String in ["c:/", "c:\\", "appdata", ".keystore", ".jks", "users/"]:
		assert_false(raw.contains(forbidden), "preset file must not embed %s" % forbidden)


func test_export_presets_exclude_development_only_paths() -> void:
	var presets := _load_presets()
	for preset_name: String in [WINDOWS_PRESET_NAME, ANDROID_PRESET_NAME]:
		var section := _preset_section(presets, preset_name)
		var exclude_filter: String = presets.get_value(section, "exclude_filter", "")
		var patterns: Array[String] = []
		for pattern: String in exclude_filter.split(","):
			patterns.append(pattern.strip_edges())
		for expected: String in DEVELOPMENT_EXCLUDE_FILTERS:
			assert_true(
				patterns.has(expected), "%s preset should exclude %s" % [preset_name, expected]
			)


func test_export_presets_keep_runtime_cards_assets_and_translations() -> void:
	# Audio assets are runtime resources and must not be excluded by tools/* or
	# any other development-only wildcard.
	var runtime_paths: Array[String] = [
		"res://games/signal_garden/ui/play_scene.gd",
		"res://games/signal_garden/ui/board_view.gd",
		"res://games/signal_garden/data/cards/card_01_first_sprout.json",
		"res://common/i18n/sg_strings.en.translation",
		"res://common/ui/storybook_theme.tres",
		"res://assets/art/sg/sg_tile_straight.png",
		"res://assets/art/ui/ui_panel_storybook.png",
		APP_ICON_PATH,
		"res://assets/art/brand/boot_splash.png",
	]
	runtime_paths.append_array(AUDIO_ASSET_PATHS)
	for path: String in runtime_paths:
		assert_true(FileAccess.file_exists(path), "runtime resource missing: " + path)
	var translations: PackedStringArray = ProjectSettings.get_setting(
		"internationalization/locale/translations"
	)
	assert_true(translations.has("res://common/i18n/sg_strings.en.translation"))
	var presets := _load_presets()
	for preset_name: String in [WINDOWS_PRESET_NAME, ANDROID_PRESET_NAME]:
		var section := _preset_section(presets, preset_name)
		var exclude_filter: String = presets.get_value(section, "exclude_filter", "")
		var patterns: Array[String] = []
		for pattern: String in exclude_filter.split(","):
			patterns.append(pattern.strip_edges())
		for path: String in runtime_paths:
			var relative: String = path.trim_prefix("res://")
			for pattern: String in patterns:
				if pattern.ends_with("*"):
					var prefix: String = pattern.trim_suffix("*")
					assert_false(
						relative.begins_with(prefix),
						"%s preset must not exclude %s" % [preset_name, path]
					)


func test_export_outputs_and_gradle_workspace_stay_ignored() -> void:
	var normalized: Array[String] = []
	for line: String in FileAccess.get_file_as_string(GITIGNORE_PATH).split("\n"):
		normalized.append(line.strip_edges())
	assert_true(normalized.has("build/"), ".gitignore should ignore build/")

	var presets := _load_presets()
	for preset_name: String in [WINDOWS_PRESET_NAME, ANDROID_PRESET_NAME]:
		var section := _preset_section(presets, preset_name)
		var export_path: String = presets.get_value(section, "export_path", "")
		assert_true(
			export_path.begins_with("build/"), "%s output must stay under build/" % preset_name
		)
		assert_false(export_path.contains(":"))
		assert_false(export_path.contains(".."))

	var android_options := _preset_section(presets, ANDROID_PRESET_NAME) + ".options"
	var gradle_dir: String = presets.get_value(
		android_options, "gradle_build/gradle_build_directory", ""
	)
	assert_true(gradle_dir.begins_with("res://build/"))
	assert_false(gradle_dir.contains(".."))
