# gdlint: disable=max-public-methods
extends Node

## Runtime display adapter registered as the `DisplayAdapter` autoload.
##
## Applies the pure DisplayPreferences state through DisplayServer, maps the
## F11 and Alt+Enter fullscreen shortcuts, persists the chosen mode through
## ProfileStore on desktop Windows, and is a safe no-op on Android and during
## headless runs.

const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")

const PROFILE_STORE_PATH: String = "/root/ProfileStore"
const TOGGLE_KEY: Key = KEY_F11
const TOGGLE_ALT_KEYS: Array[Key] = [KEY_ENTER, KEY_KP_ENTER]

var preferences: DisplayPreferences = DisplayPreferences.new()


func _ready() -> void:
	if can_toggle():
		load_preferences_from_store(get_node_or_null(PROFILE_STORE_PATH))
	_connect_profile_store()
	apply_current_mode()


func _exit_tree() -> void:
	_disconnect_profile_store()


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


## Maps a persisted ProfileSchema display mode string to a runtime display mode.
static func profile_mode_to_display(mode_text: String) -> DisplayPreferences.Mode:
	if mode_text.strip_edges().to_lower() == ProfileSchemaCore.DISPLAY_MODE_WINDOWED:
		return DisplayPreferences.Mode.WINDOWED
	return DisplayPreferences.Mode.BORDERLESS_FULLSCREEN


## Maps a runtime display mode back to the ProfileSchema string.
static func display_mode_to_profile(mode: DisplayPreferences.Mode) -> String:
	if mode == DisplayPreferences.Mode.WINDOWED:
		return ProfileSchemaCore.DISPLAY_MODE_WINDOWED
	return ProfileSchemaCore.DISPLAY_MODE_BORDERLESS


## Copies the persisted display mode into preferences without touching DisplayServer.
func load_preferences_from_store(store: Node) -> void:
	if store == null or not store.has_method("get_display_mode"):
		return
	preferences.mode = profile_mode_to_display(str(store.call("get_display_mode")))


func can_toggle() -> bool:
	return DisplayPreferences.is_toggle_supported(OS.get_name(), is_headless())


func toggle() -> DisplayPreferences.Mode:
	return toggle_for_environment(OS.get_name(), is_headless())


## Toggles for an explicit environment, optionally persisting to a supplied store.
func toggle_for_environment(
	os_name: String, is_headless_run: bool, store: Node = null
) -> DisplayPreferences.Mode:
	var previous_mode: DisplayPreferences.Mode = preferences.mode
	var next_mode: DisplayPreferences.Mode = preferences.toggle_for_environment(
		os_name, is_headless_run
	)
	if next_mode != previous_mode:
		var target_store: Node = store if store != null else get_node_or_null(PROFILE_STORE_PATH)
		if target_store != null and target_store.has_method("set_display_mode"):
			target_store.call("set_display_mode", display_mode_to_profile(next_mode))
		if DisplayPreferences.is_toggle_supported(os_name, is_headless_run) and can_toggle():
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


static func _is_shortcut_press(event: InputEventKey) -> bool:
	if not event.pressed or event.echo:
		return false
	return not event.ctrl_pressed and not event.meta_pressed and not event.shift_pressed


static func _matches_toggle_chord(event: InputEventKey) -> bool:
	if event.alt_pressed:
		for alt_key: Key in TOGGLE_ALT_KEYS:
			if _matches_key(event, alt_key):
				return true
		return false
	return _matches_key(event, TOGGLE_KEY)


static func _matches_key(event: InputEventKey, key: Key) -> bool:
	return event.keycode == key or event.physical_keycode == key


func _connect_profile_store() -> void:
	var store: Node = get_node_or_null(PROFILE_STORE_PATH)
	if store == null or not store.has_signal(&"settings_changed"):
		return
	if not store.is_connected(&"settings_changed", _on_profile_settings_changed):
		store.connect(&"settings_changed", _on_profile_settings_changed)


func _disconnect_profile_store() -> void:
	var store: Node = get_node_or_null(PROFILE_STORE_PATH)
	if store == null or not store.has_signal(&"settings_changed"):
		return
	if store.is_connected(&"settings_changed", _on_profile_settings_changed):
		store.disconnect(&"settings_changed", _on_profile_settings_changed)


func _on_profile_settings_changed() -> void:
	if not can_toggle():
		return
	var store: Node = get_node_or_null(PROFILE_STORE_PATH)
	if store == null or not store.has_method("get_display_mode"):
		return
	var persisted_mode: DisplayPreferences.Mode = profile_mode_to_display(
		str(store.call("get_display_mode"))
	)
	if persisted_mode == preferences.mode:
		return
	preferences.mode = persisted_mode
	apply_current_mode()
