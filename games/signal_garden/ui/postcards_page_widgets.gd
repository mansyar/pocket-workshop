extends RefCounted

## Postcards page widgets and load-error record (FR-8, AC-16).

const ENTRY_HEIGHT: float = 84.0
const KEY_LOAD_ERROR_POSTCARD: String = "SG_LOAD_ERROR_POSTCARD"
const LockIconTexture: Texture2D = preload("res://assets/art/ui/ui_icon_lock.png")


class PostcardLoadError:
	extends RefCounted

	var path: String = ""
	var error_key: String = KEY_LOAD_ERROR_POSTCARD
	var errors: Array[Dictionary] = []


class EntryRow:
	extends Control

	var unlocked: bool = false

	func _init() -> void:
		custom_minimum_size = Vector2(0, ENTRY_HEIGHT)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_entered.connect(_on_focus_changed)
		focus_exited.connect(_on_focus_changed)

	func _on_focus_changed() -> void:
		queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var paper: Color = (
			WarmGardenPalette.CREAM_LIGHT if unlocked else WarmGardenPalette.CREAM_SHADOW
		)
		draw_rect(rect, paper, true)
		draw_rect(rect.grow(-1.0), WarmGardenPalette.BARK, false, 2.0)
		if not unlocked:
			var right: float = size.x - 18.0
			draw_line(
				Vector2(right - 26.0, 14.0), Vector2(right, 14.0), WarmGardenPalette.SOIL, 2.0
			)
			draw_line(
				Vector2(right - 26.0, 22.0),
				Vector2(right - 10.0, 22.0),
				WarmGardenPalette.SOIL,
				2.0
			)
		if has_focus():
			draw_rect(rect.grow(-4.0), WarmGardenPalette.GOLD_DEEP, false, 3.0)


class LockedStamp:
	extends Control

	func _init() -> void:
		custom_minimum_size = Vector2(64, 64)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var page := Rect2(Vector2(8.0, 2.0), Vector2(48.0, 60.0))
		draw_rect(page, WarmGardenPalette.CREAM_SHADOW, true)
		draw_rect(page, WarmGardenPalette.SOIL, false, 2.0)
		draw_line(Vector2(44.0, 2.0), Vector2(56.0, 14.0), WarmGardenPalette.SOIL, 2.0)
		draw_line(Vector2(44.0, 2.0), Vector2(44.0, 14.0), WarmGardenPalette.SOIL, 2.0)
		draw_line(Vector2(44.0, 14.0), Vector2(56.0, 14.0), WarmGardenPalette.SOIL, 2.0)
		draw_arc(Vector2(32.0, 36.0), 17.0, 0.0, TAU, 24, WarmGardenPalette.SOIL, 2.0, true)
		draw_texture_rect(
			LockIconTexture, Rect2(20.0, 24.0, 24.0, 24.0), false, Color(1, 1, 1, 0.78)
		)
