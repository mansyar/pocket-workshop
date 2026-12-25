class_name SgShedSlider
extends Control

signal value_changed(value: float)

const STEP: float = 0.05
const TRACK_INSET: float = 10.0
const TRACK_HEIGHT: float = 12.0
const THUMB_SIZE: Vector2 = Vector2(16.0, 24.0)
const TEX_TRACK: Texture2D = preload("res://assets/art/ui/ui_slider_track.png")
const TEX_FILL: Texture2D = preload("res://assets/art/ui/ui_slider_fill.png")
const TEX_THUMB: Texture2D = preload("res://assets/art/ui/ui_slider_thumb.png")

var value: float = 1.0
var _dragging: bool = false
var _hovered: bool = false
var _track_style: StyleBoxTexture
var _fill_style: StyleBoxTexture
var _hover_style: StyleBoxFlat
var _focus_style: StyleBoxFlat


func _init() -> void:
	custom_minimum_size = Vector2(120.0, 44.0)
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_track_style = _make_slice_style(TEX_TRACK)
	_fill_style = _make_slice_style(TEX_FILL)
	_hover_style = _make_outline_style(Color(WarmGardenPalette.GOLD, 0.85), 1, 4)
	_focus_style = _make_outline_style(WarmGardenPalette.GOLD_DEEP, 2, 4)
	focus_entered.connect(_on_visual_changed)
	focus_exited.connect(_on_visual_changed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	resized.connect(_on_visual_changed)


func _make_slice_style(tex: Texture2D) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = tex
	style.texture_margin_left = 4.0
	style.texture_margin_top = 4.0
	style.texture_margin_right = 4.0
	style.texture_margin_bottom = 4.0
	return style


func _make_outline_style(border_color: Color, width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.border_color = border_color
	style.border_width_left = width
	style.border_width_top = width
	style.border_width_right = width
	style.border_width_bottom = width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	return style


func set_value(new_value: float) -> void:
	var clamped: float = clampf(new_value, 0.0, 1.0)
	var snapped: float = clampf(snappedf(clamped, STEP), 0.0, 1.0)
	_apply_value(snapped, true)


func sync_value(new_value: float) -> void:
	_apply_value(clampf(new_value, 0.0, 1.0), false)


func _apply_value(next_value: float, emit_change: bool) -> void:
	if is_equal_approx(next_value, value):
		return
	value = next_value
	queue_redraw()
	if emit_change:
		value_changed.emit(value)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_event.pressed:
			_dragging = true
			grab_focus()
			set_value(_value_at_x(mouse_event.position.x))
		else:
			_dragging = false
		accept_event()
		return
	if event is InputEventMouseMotion and _dragging:
		var motion_event: InputEventMouseMotion = event as InputEventMouseMotion
		set_value(_value_at_x(motion_event.position.x))
		accept_event()
		return
	if event is InputEventKey:
		_handle_key(event as InputEventKey)


func _handle_key(key_event: InputEventKey) -> void:
	if not key_event.pressed or key_event.echo:
		return
	match key_event.keycode:
		KEY_LEFT:
			set_value(value - STEP)
			accept_event()
		KEY_RIGHT:
			set_value(value + STEP)
			accept_event()
		KEY_HOME:
			set_value(0.0)
			accept_event()
		KEY_END:
			set_value(1.0)
			accept_event()


func _value_at_x(x_position: float) -> float:
	var usable_width: float = maxf(size.x - TRACK_INSET * 2.0, 1.0)
	return clampf((x_position - TRACK_INSET) / usable_width, 0.0, 1.0)


func _on_mouse_entered() -> void:
	_hovered = true
	queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = false
	queue_redraw()


func _on_visual_changed() -> void:
	queue_redraw()


func _draw() -> void:
	var track_width: float = maxf(size.x - TRACK_INSET * 2.0, 1.0)
	var track_y: float = roundf((size.y - TRACK_HEIGHT) * 0.5)
	var track_rect := Rect2(TRACK_INSET, track_y, track_width, TRACK_HEIGHT)
	draw_style_box(_track_style, track_rect)
	var fill_width: float = roundf(track_rect.size.x * value)
	if fill_width > 0.0:
		var fill_rect := Rect2(track_rect.position, Vector2(fill_width, track_rect.size.y))
		if fill_width >= 8.0:
			draw_style_box(_fill_style, fill_rect)
		else:
			draw_texture_rect_region(
				TEX_FILL, fill_rect, Rect2(0.0, 0.0, maxf(fill_width, 1.0), TRACK_HEIGHT)
			)
	var thumb_x: float = track_rect.position.x + fill_width - THUMB_SIZE.x * 0.5
	thumb_x = clampf(
		thumb_x, track_rect.position.x - THUMB_SIZE.x * 0.5, track_rect.end.x - THUMB_SIZE.x * 0.5
	)
	var thumb_rect := Rect2(
		roundf(thumb_x), roundf((size.y - THUMB_SIZE.y) * 0.5), THUMB_SIZE.x, THUMB_SIZE.y
	)
	draw_texture_rect(TEX_THUMB, thumb_rect, false)
	if has_focus():
		draw_style_box(_focus_style, Rect2(Vector2.ONE, size - Vector2.ONE * 2.0))
	elif _hovered:
		draw_style_box(_hover_style, Rect2(Vector2(2.0, 2.0), size - Vector2(4.0, 4.0)))
