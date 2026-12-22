class_name SgShedSlider
extends Control

signal value_changed(value: float)

const STEP: float = 0.05
const TRACK_INSET: float = 10.0
const TRACK_HEIGHT: float = 12.0
const THUMB_SIZE: Vector2 = Vector2(12.0, 24.0)

var value: float = 1.0
var _dragging: bool = false


func _init() -> void:
	custom_minimum_size = Vector2(120.0, 44.0)
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_entered.connect(_on_visual_changed)
	focus_exited.connect(_on_visual_changed)
	resized.connect(_on_visual_changed)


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
		KEY_LEFT, KEY_DOWN:
			set_value(value - STEP)
			accept_event()
		KEY_RIGHT, KEY_UP:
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


func _on_visual_changed() -> void:
	queue_redraw()


func _draw() -> void:
	var track_width: float = maxf(size.x - TRACK_INSET * 2.0, 1.0)
	var track_rect := Rect2(TRACK_INSET, (size.y - TRACK_HEIGHT) * 0.5, track_width, TRACK_HEIGHT)
	draw_rect(track_rect, WarmGardenPalette.CREAM_SHADOW)
	draw_rect(track_rect, WarmGardenPalette.BARK, false, 1.0)
	var fill_width: float = track_rect.size.x * value
	if fill_width > 0.0:
		var fill_rect := Rect2(track_rect.position, Vector2(fill_width, track_rect.size.y))
		draw_rect(fill_rect, WarmGardenPalette.LEAF)
	var thumb_x: float = track_rect.position.x + fill_width - THUMB_SIZE.x * 0.5
	thumb_x = clampf(
		thumb_x, track_rect.position.x - THUMB_SIZE.x * 0.5, track_rect.end.x - THUMB_SIZE.x * 0.5
	)
	var thumb_rect := Rect2(thumb_x, (size.y - THUMB_SIZE.y) * 0.5, THUMB_SIZE.x, THUMB_SIZE.y)
	draw_rect(thumb_rect, WarmGardenPalette.CREAM_LIGHT)
	draw_rect(thumb_rect, WarmGardenPalette.INK, false, 1.0)
	if has_focus():
		draw_rect(
			Rect2(Vector2.ONE, size - Vector2.ONE * 2.0), WarmGardenPalette.GOLD_DEEP, false, 2.0
		)
