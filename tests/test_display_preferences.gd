extends GdToolsTest

## Unit tests for the pure display-preferences core (FR-4, AC-3).

const DisplayPreferencesCore := preload("res://common/core/display_preferences.gd")
const FULLSCREEN := DisplayPreferencesCore.Mode.BORDERLESS_FULLSCREEN
const WINDOWED := DisplayPreferencesCore.Mode.WINDOWED


func test_default_mode_is_borderless_fullscreen() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new()
	assert_eq(preferences.mode, FULLSCREEN)
	assert_eq(DisplayPreferencesCore.DEFAULT_MODE, FULLSCREEN)


func test_windowed_size_is_1280_by_720() -> void:
	assert_eq(DisplayPreferencesCore.windowed_size(), Vector2i(1280, 720))
	assert_eq(DisplayPreferencesCore.WINDOWED_SIZE, Vector2i(1280, 720))


func test_explicit_initial_mode_is_kept() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new(WINDOWED)
	assert_eq(preferences.mode, WINDOWED)


func test_toggle_fullscreen_to_windowed() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new()
	assert_eq(preferences.toggle(), WINDOWED)
	assert_eq(preferences.mode, WINDOWED)


func test_toggle_windowed_to_fullscreen() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new(WINDOWED)
	assert_eq(preferences.toggle(), FULLSCREEN)
	assert_eq(preferences.mode, FULLSCREEN)


func test_toggle_round_trip_returns_to_default() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new()
	preferences.toggle()
	assert_eq(preferences.toggle(), FULLSCREEN)
	assert_eq(preferences.mode, DisplayPreferencesCore.DEFAULT_MODE)


func test_toggled_mode_switches_both_directions() -> void:
	assert_eq(DisplayPreferencesCore.toggled_mode(FULLSCREEN), WINDOWED)
	assert_eq(DisplayPreferencesCore.toggled_mode(WINDOWED), FULLSCREEN)


func test_guard_allows_only_desktop_windows() -> void:
	assert_true(DisplayPreferencesCore.is_toggle_supported("Windows", false))
	assert_true(DisplayPreferencesCore.is_toggle_supported("windows", false))
	assert_false(DisplayPreferencesCore.is_toggle_supported("Android", false))
	assert_false(DisplayPreferencesCore.is_toggle_supported("Linux", false))
	assert_false(DisplayPreferencesCore.is_toggle_supported("macOS", false))


func test_guard_rejects_headless_on_every_platform() -> void:
	assert_false(DisplayPreferencesCore.is_toggle_supported("Windows", true))
	assert_false(DisplayPreferencesCore.is_toggle_supported("Android", true))
	assert_false(DisplayPreferencesCore.is_toggle_supported("", true))


func test_headless_toggle_is_a_no_op() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new()
	assert_eq(preferences.toggle_for_environment("Windows", true), FULLSCREEN)
	assert_eq(preferences.mode, FULLSCREEN)


func test_android_toggle_is_a_no_op() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new()
	assert_eq(preferences.toggle_for_environment("Android", false), FULLSCREEN)
	assert_eq(preferences.mode, FULLSCREEN)


func test_windows_desktop_toggle_applies_both_directions() -> void:
	var preferences: DisplayPreferences = DisplayPreferencesCore.new()
	assert_eq(preferences.toggle_for_environment("Windows", false), WINDOWED)
	assert_eq(preferences.mode, WINDOWED)
	assert_eq(preferences.toggle_for_environment("Windows", false), FULLSCREEN)
	assert_eq(preferences.mode, FULLSCREEN)
