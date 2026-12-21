class_name DisplayPreferences
extends RefCounted

## Pure display-mode logic for the desktop fullscreen/windowed toggle.
##
## Runtime application lives in autoload/display_adapter.gd. Toggling is a
## safe no-op outside desktop Windows and during headless runs.

enum Mode {
	BORDERLESS_FULLSCREEN,
	WINDOWED,
}

const DEFAULT_MODE: Mode = Mode.BORDERLESS_FULLSCREEN
const WINDOWED_SIZE: Vector2i = Vector2i(1280, 720)
const TOGGLE_OS_NAME: String = "windows"

var mode: Mode = DEFAULT_MODE


func _init(initial_mode: Mode = DEFAULT_MODE) -> void:
	mode = initial_mode


static func is_toggle_supported(os_name: String, is_headless: bool) -> bool:
	if is_headless:
		return false
	return os_name.to_lower() == TOGGLE_OS_NAME


static func toggled_mode(current: Mode) -> Mode:
	if current == Mode.BORDERLESS_FULLSCREEN:
		return Mode.WINDOWED
	return Mode.BORDERLESS_FULLSCREEN


static func windowed_size() -> Vector2i:
	return WINDOWED_SIZE


func toggle() -> Mode:
	mode = toggled_mode(mode)
	return mode


func toggle_for_environment(os_name: String, is_headless: bool) -> Mode:
	if not is_toggle_supported(os_name, is_headless):
		return mode
	return toggle()
