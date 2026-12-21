extends Node

## Runtime display adapter registered as the `DisplayAdapter` autoload.
##
## Applies the pure DisplayPreferences state through DisplayServer, maps the
## F11 and Alt+Enter fullscreen shortcuts, and is a safe no-op on Android and
## during headless runs.

const TOGGLE_KEY: Key = KEY_F11
const TOGGLE_ALT_KEYS: Array[Key] = [KEY_ENTER, KEY_KP_ENTER]

var preferences: DisplayPreferences = DisplayPreferences.new()


func _ready() -> void:
	apply_current_mode()


func _unhandled_input(event: InputEvent) -> void:
	if shortcut_requests_toggle(event, OS.get_name(), is_headless()):
		toggle()
		get_viewport().set_input_as_handled()


static func is_headless() -> bool:
	return DisplayServer.get_name() == "headless"


static func is_toggle_shortcut(event: InputEvent) -> bool:
	if not event is InputEventKey:
		return false
	var key_event: InputEventKey = event as InputEventKey
	if not _is_shortcut_press(key_event):
		return false
	return _matches_toggle_chord(key_event)


static func shortcut_requests_toggle(
	event: InputEvent, os_name: String, is_headless_run: bool
) -> bool:
	return (
		is_toggle_shortcut(event)
		and DisplayPreferences.is_toggle_supported(os_name, is_headless_run)
	)


static func _is_shortcut_press(event: InputEventKey) -> bool:
	if not event.pressed or event.echo:
		return false
	return not event.ctrl_pressed and not event.meta_pressed and not event.shift_pressed


static func _matches_toggle_chord(event: InputEventKey) -> bool:
	var matched: bool = _matches_key(event, TOGGLE_KEY)
	if event.alt_pressed:
		for alt_key: Key in TOGGLE_ALT_KEYS:
			matched = matched or _matches_key(event, alt_key)
	return matched


static func _matches_key(event: InputEventKey, key: Key) -> bool:
	return event.keycode == key or event.physical_keycode == key


func can_toggle() -> bool:
	return DisplayPreferences.is_toggle_supported(OS.get_name(), is_headless())


func toggle() -> DisplayPreferences.Mode:
	var previous_mode: DisplayPreferences.Mode = preferences.mode
	var next_mode: DisplayPreferences.Mode = preferences.toggle_for_environment(
		OS.get_name(), is_headless()
	)
	if next_mode != previous_mode:
		apply_current_mode()
	return next_mode


func apply_current_mode() -> void:
	if not can_toggle():
		return
	if preferences.mode == DisplayPreferences.Mode.WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(DisplayPreferences.WINDOWED_SIZE)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
