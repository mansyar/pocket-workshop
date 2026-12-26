extends RefCounted

## Postcards page widgets and load-error record (FR-8, AC-16).

const ENTRY_HEIGHT: float = 76.0
const KEY_LOAD_ERROR_POSTCARD: String = "SG_LOAD_ERROR_POSTCARD"
const RowTexture: Texture2D = preload("res://assets/art/ui/ui_postcard_row.png")
const LockedStampTexture: Texture2D = preload("res://assets/art/ui/ui_stamp_locked.png")


class PostcardLoadError:
	extends RefCounted

	var path: String = ""
	var error_key: String = KEY_LOAD_ERROR_POSTCARD
	var errors: Array[Dictionary] = []


class EntryRow:
	extends Control

	var unlocked: bool = false
	var _unlocked_style: StyleBoxTexture
	var _locked_style: StyleBoxTexture
	var _focus_style: StyleBoxFlat

	func _init() -> void:
		custom_minimum_size = Vector2(0, ENTRY_HEIGHT)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_unlocked_style = _make_row_style(Color(1.0, 1.0, 1.0, 1.0))
		_locked_style = _make_row_style(Color(0.9, 0.85, 0.78, 1.0))
		_focus_style = _make_focus_style()
		focus_entered.connect(_on_focus_changed)
		focus_exited.connect(_on_focus_changed)

	func _make_row_style(tint: Color) -> StyleBoxTexture:
		var style := StyleBoxTexture.new()
		style.texture = RowTexture
		style.texture_margin_left = 12.0
		style.texture_margin_top = 12.0
		style.texture_margin_right = 12.0
		style.texture_margin_bottom = 12.0
		style.modulate_color = tint
		return style

	func _make_focus_style() -> StyleBoxFlat:
		var style := StyleBoxFlat.new()
		style.draw_center = false
		style.border_color = WarmGardenPalette.GOLD_DEEP
		style.border_width_left = 3
		style.border_width_top = 3
		style.border_width_right = 3
		style.border_width_bottom = 3
		style.corner_radius_top_left = 5
		style.corner_radius_top_right = 5
		style.corner_radius_bottom_left = 5
		style.corner_radius_bottom_right = 5
		return style

	func _on_focus_changed() -> void:
		queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		draw_style_box(_unlocked_style if unlocked else _locked_style, rect)
		if has_focus():
			draw_style_box(_focus_style, rect.grow(-2.0))


class LockedStamp:
	extends Control

	func _init() -> void:
		custom_minimum_size = Vector2(96, 64)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		draw_texture_rect(LockedStampTexture, Rect2(24.0, 8.0, 48.0, 48.0), false)
