extends GdToolsTest

## Unit tests for the F11 / Alt+Enter runtime shortcut mapping and guards (FR-3, AC-4).

const DisplayAdapterScript := preload("res://autoload/display_adapter.gd")
const ProfileStoreScript := preload("res://autoload/profile_store.gd")
const TEST_PATH: String = "user://display_adapter_test.json"


func test_f11_press_is_a_toggle_shortcut() -> void:
	assert_true(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_F11)))


func test_alt_enter_and_keypad_enter_are_toggle_shortcuts() -> void:
	assert_true(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_ENTER, true, true)))
	assert_true(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_KP_ENTER, true, true)))


func test_release_and_echo_events_are_ignored() -> void:
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_F11, false)))
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_ENTER, false, true)))
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_F11, true, false, true)))
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_ENTER, true, true, true)))


func test_enter_without_alt_and_other_keys_are_ignored() -> void:
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_ENTER)))
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_KP_ENTER)))
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_F10)))
	assert_false(DisplayAdapterScript.is_toggle_shortcut(_key_event(KEY_ESCAPE, true, true)))


func test_extra_modifiers_block_shortcuts() -> void:
	var ctrl_alt_enter := _key_event(KEY_ENTER, true, true)
	ctrl_alt_enter.ctrl_pressed = true
	assert_false(DisplayAdapterScript.is_toggle_shortcut(ctrl_alt_enter))
	var shift_alt_enter := _key_event(KEY_ENTER, true, true)
	shift_alt_enter.shift_pressed = true
	assert_false(DisplayAdapterScript.is_toggle_shortcut(shift_alt_enter))
	var meta_alt_enter := _key_event(KEY_ENTER, true, true)
	meta_alt_enter.meta_pressed = true
	assert_false(DisplayAdapterScript.is_toggle_shortcut(meta_alt_enter))
	var ctrl_f11 := _key_event(KEY_F11)
	ctrl_f11.ctrl_pressed = true
	assert_false(DisplayAdapterScript.is_toggle_shortcut(ctrl_f11))
	var alt_f11 := _key_event(KEY_F11, true, true)
	assert_false(DisplayAdapterScript.is_toggle_shortcut(alt_f11))


func test_physical_keycode_matches_shortcuts() -> void:
	var physical_f11 := InputEventKey.new()
	physical_f11.physical_keycode = KEY_F11
	physical_f11.pressed = true
	assert_true(DisplayAdapterScript.is_toggle_shortcut(physical_f11))
	var physical_alt_enter := InputEventKey.new()
	physical_alt_enter.physical_keycode = KEY_ENTER
	physical_alt_enter.alt_pressed = true
	physical_alt_enter.pressed = true
	assert_true(DisplayAdapterScript.is_toggle_shortcut(physical_alt_enter))


func test_non_key_events_are_ignored() -> void:
	assert_false(DisplayAdapterScript.is_toggle_shortcut(InputEventMouseButton.new()))
	assert_false(DisplayAdapterScript.is_toggle_shortcut(InputEventAction.new()))


func test_shortcut_request_honors_platform_and_headless_guard() -> void:
	var f11 := _key_event(KEY_F11)
	var alt_enter := _key_event(KEY_ENTER, true, true)
	assert_true(DisplayAdapterScript.shortcut_requests_toggle(f11, "Windows", false))
	assert_true(DisplayAdapterScript.shortcut_requests_toggle(alt_enter, "Windows", false))
	assert_false(DisplayAdapterScript.shortcut_requests_toggle(f11, "Android", false))
	assert_false(DisplayAdapterScript.shortcut_requests_toggle(alt_enter, "Android", false))
	assert_false(DisplayAdapterScript.shortcut_requests_toggle(f11, "Windows", true))
	assert_false(DisplayAdapterScript.shortcut_requests_toggle(alt_enter, "Windows", true))
	assert_false(DisplayAdapterScript.shortcut_requests_toggle(f11, "", true))
	assert_false(
		DisplayAdapterScript.shortcut_requests_toggle(_key_event(KEY_ESCAPE), "Windows", false)
	)
	assert_false(
		DisplayAdapterScript.shortcut_requests_toggle(InputEventMouseButton.new(), "Windows", false)
	)


func test_shortcut_constants_match_expected_keys() -> void:
	assert_eq(DisplayAdapterScript.TOGGLE_KEY, KEY_F11)
	assert_eq(DisplayAdapterScript.TOGGLE_ALT_KEYS, [KEY_ENTER, KEY_KP_ENTER] as Array[Key])


func test_profile_mode_mapping_helpers() -> void:
	assert_eq(
		DisplayAdapterScript.profile_mode_to_display("windowed"), DisplayPreferences.Mode.WINDOWED
	)
	assert_eq(
		DisplayAdapterScript.profile_mode_to_display("  Windowed "),
		DisplayPreferences.Mode.WINDOWED
	)
	assert_eq(
		DisplayAdapterScript.profile_mode_to_display("borderless"),
		DisplayPreferences.Mode.BORDERLESS_FULLSCREEN
	)
	assert_eq(
		DisplayAdapterScript.profile_mode_to_display("unexpected"),
		DisplayPreferences.Mode.BORDERLESS_FULLSCREEN
	)
	assert_eq(
		DisplayAdapterScript.display_mode_to_profile(DisplayPreferences.Mode.WINDOWED), "windowed"
	)
	assert_eq(
		DisplayAdapterScript.display_mode_to_profile(DisplayPreferences.Mode.BORDERLESS_FULLSCREEN),
		"borderless"
	)


func test_load_preferences_from_store_reads_persisted_mode_without_window() -> void:
	_cleanup_path(TEST_PATH)
	var store: Node = _new_temp_store()
	var adapter: Node = auto_free(DisplayAdapterScript.new())
	adapter.call("load_preferences_from_store", store)
	assert_eq(adapter.preferences.mode, DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	store.call("set_display_mode", "windowed")
	adapter.call("load_preferences_from_store", store)
	assert_eq(adapter.preferences.mode, DisplayPreferences.Mode.WINDOWED)
	store.call("set_display_mode", "invalid-mode")
	adapter.call("load_preferences_from_store", store)
	assert_eq(adapter.preferences.mode, DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	adapter.call("load_preferences_from_store", null)
	var dummy: Node = auto_free(Node.new())
	adapter.call("load_preferences_from_store", dummy)
	assert_eq(adapter.preferences.mode, DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	_cleanup_path(TEST_PATH)


func test_windows_toggle_persists_mode_to_profile_store() -> void:
	_cleanup_path(TEST_PATH)
	var store: Node = _new_temp_store()
	var adapter: Node = auto_free(DisplayAdapterScript.new())
	var next_mode: DisplayPreferences.Mode = adapter.call(
		"toggle_for_environment", "Windows", false, store
	)
	assert_eq(next_mode, DisplayPreferences.Mode.WINDOWED)
	assert_eq(store.call("get_display_mode"), "windowed")
	assert_true(FileAccess.file_exists(TEST_PATH))
	var reopened: Node = _new_temp_store()
	assert_eq(reopened.call("get_display_mode"), "windowed")
	next_mode = adapter.call("toggle_for_environment", "Windows", false, store)
	assert_eq(next_mode, DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	assert_eq(store.call("get_display_mode"), "borderless")
	_cleanup_path(TEST_PATH)


func test_headless_and_other_platforms_are_safe_noops() -> void:
	_cleanup_path(TEST_PATH)
	var store: Node = _new_temp_store()
	var adapter: Node = DisplayAdapterScript.new()
	add_child_auto_free(adapter)
	assert_false(adapter.call("can_toggle"))
	assert_eq(adapter.preferences.mode, DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	assert_eq(adapter.call("toggle"), DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	assert_eq(adapter.preferences.mode, DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	store.call("set_display_mode", "borderless")
	assert_eq(
		adapter.call("toggle_for_environment", "Android", false, store),
		DisplayPreferences.Mode.BORDERLESS_FULLSCREEN
	)
	assert_eq(
		adapter.call("toggle_for_environment", "Linux", false, store),
		DisplayPreferences.Mode.BORDERLESS_FULLSCREEN
	)
	assert_eq(
		adapter.call("toggle_for_environment", "Windows", true, store),
		DisplayPreferences.Mode.BORDERLESS_FULLSCREEN
	)
	assert_eq(store.call("get_display_mode"), "borderless")
	adapter.call("apply_current_mode")
	adapter.call("_unhandled_input", _key_event(KEY_F11))
	assert_eq(adapter.preferences.mode, DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	var autoload_adapter: Node = get_node("/root/DisplayAdapter")
	assert_false(autoload_adapter.call("can_toggle"))
	assert_eq(autoload_adapter.call("toggle"), DisplayPreferences.Mode.BORDERLESS_FULLSCREEN)
	_cleanup_path(TEST_PATH)


func _new_temp_store() -> Node:
	var store: Node = auto_free(ProfileStoreScript.new())
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")
	return store


func _cleanup_path(path: String) -> void:
	for candidate: String in [path, path + ".bak", path + ".tmp"]:
		var absolute_path: String = ProjectSettings.globalize_path(candidate)
		if FileAccess.file_exists(candidate) or DirAccess.dir_exists_absolute(absolute_path):
			DirAccess.remove_absolute(absolute_path)


func _key_event(
	keycode: Key, pressed: bool = true, alt: bool = false, echo: bool = false
) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = pressed
	event.alt_pressed = alt
	event.echo = echo
	return event
