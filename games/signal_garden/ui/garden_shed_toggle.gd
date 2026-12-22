class_name SgShedToggle
extends Control

signal toggled(on: bool)

const SWITCH_SIZE: Vector2 = Vector2(48.0, 24.0)
const SWITCH_INSET: float = 6.0
const STATE_WIDTH: float = 76.0

var is_on: bool = false
var _label: Label
var _state_label: Label
var _on_text: String = ""
var _off_text: String = ""


func _init() -> void:
	custom_minimum_size = Vector2(200.0, 44.0)
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label = Label.new()
	_label.name = "ToggleLabel"
	_label.theme_type_variation = "BodyLabel"
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_state_label = Label.new()
	_state_label.name = "ToggleStateLabel"
	_state_label.theme_type_variation = "SubtleLabel"
	_state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_state_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_state_label)
	resized.connect(_on_visual_changed)
	focus_entered.connect(_on_visual_changed)
	focus_exited.connect(_on_visual_changed)
	_layout_labels()


func set_copy(label_text: String, on_text: String, off_text: String) -> void:
	_label.text = label_text
	_on_text = on_text
	_off_text = off_text
	_update_state_label()


func set_on(on: bool, emit_change: bool = false) -> void:
	if on == is_on:
		return
	is_on = on
	_update_state_label()
	queue_redraw()
	if emit_change:
		toggled.emit(is_on)


func toggle() -> void:
	set_on(not is_on, true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			grab_focus()
			toggle()
			accept_event()
		return
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		if key_event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			toggle()
			accept_event()


func _update_state_label() -> void:
	_state_label.text = _on_text if is_on else _off_text


func _on_visual_changed() -> void:
	_layout_labels()
	queue_redraw()


func _layout_labels() -> void:
	if _label == null or _state_label == null:
		return
	var switch_left: float = maxf(size.x - SWITCH_INSET - SWITCH_SIZE.x, 0.0)
	var state_left: float = maxf(switch_left - 6.0 - STATE_WIDTH, 8.0)
	var label_width: float = maxf(state_left - 12.0, 0.0)
	var label_height: float = 22.0
	var label_y: float = maxf((size.y - label_height) * 0.5, 0.0)
	_label.position = Vector2(8.0, label_y)
	_label.size = Vector2(label_width, label_height)
	_state_label.position = Vector2(state_left, label_y)
	_state_label.size = Vector2(STATE_WIDTH, label_height)


func _draw() -> void:
	var switch_rect := Rect2(
		size.x - SWITCH_INSET - SWITCH_SIZE.x,
		(size.y - SWITCH_SIZE.y) * 0.5,
		SWITCH_SIZE.x,
		SWITCH_SIZE.y
	)
	var track_color: Color = WarmGardenPalette.LEAF if is_on else WarmGardenPalette.CREAM_SHADOW
	draw_rect(switch_rect, track_color)
	draw_rect(switch_rect, WarmGardenPalette.INK, false, 1.0)
	var knob_size: float = SWITCH_SIZE.y - 8.0
	var knob_left: float = switch_rect.position.x + 4.0
	if is_on:
		knob_left = switch_rect.end.x - knob_size - 4.0
	var knob_rect := Rect2(knob_left, switch_rect.position.y + 4.0, knob_size, knob_size)
	draw_rect(knob_rect, WarmGardenPalette.CREAM_LIGHT)
	draw_rect(knob_rect, WarmGardenPalette.INK, false, 1.0)
	if has_focus():
		draw_rect(
			Rect2(Vector2.ONE, size - Vector2.ONE * 2.0), WarmGardenPalette.GOLD_DEEP, false, 2.0
		)
