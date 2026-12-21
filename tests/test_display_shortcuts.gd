extends GdToolsTest

## Unit tests for the F11 / Alt+Enter runtime shortcut mapping and guards (FR-3, AC-4).

const DisplayAdapterScript := preload("res://autoload/display_adapter.gd")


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


func _key_event(
	keycode: Key, pressed: bool = true, alt: bool = false, echo: bool = false
) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = pressed
	event.alt_pressed = alt
	event.echo = echo
	return event
