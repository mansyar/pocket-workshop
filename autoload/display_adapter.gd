extends Node

## Runtime display adapter registered as the `DisplayAdapter` autoload.
##
## Applies the pure DisplayPreferences state through DisplayServer.
## It is a safe no-op on Android and during headless runs.

var preferences: DisplayPreferences = DisplayPreferences.new()


func _ready() -> void:
	apply_current_mode()


static func is_headless() -> bool:
	return DisplayServer.get_name() == "headless"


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
