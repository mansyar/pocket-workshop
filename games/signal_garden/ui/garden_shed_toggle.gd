class_name SgShedToggle
extends Control

signal toggled(on: bool)

const SWITCH_SIZE: Vector2 = Vector2(48.0, 24.0)
const SWITCH_INSET: float = 4.0
const STATE_WIDTH: float = 96.0
const STATE_SWITCH_GAP: float = 8.0
const LABEL_STATE_GAP: float = 4.0
const LEFT_INSET: float = 4.0
const TEX_TOGGLE_OFF: Texture2D = preload("res://assets/art/ui/ui_toggle_off.png")
const TEX_TOGGLE_ON: Texture2D = preload("res://assets/art/ui/ui_toggle_on.png")

var is_on: bool = false
var _hovered: bool = false
var _label: Label
var _state_label: Label
var _on_text: String = ""
var _off_text: String = ""
var _hover_style: StyleBoxFlat
var _focus_style: StyleBoxFlat


func _init() -> void:
	custom_minimum_size = Vector2(200.0, 44.0)
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hover_style = _make_outline_style(Color(WarmGardenPalette.GOLD, 0.85), 1, 4)
	_focus_style = _make_outline_style(WarmGardenPalette.GOLD_DEEP, 2, 4)
	_label = Label.new()
	_label.name = "ToggleLabel"
	_label.theme_type_variation = "BodyLabel"
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.max_lines_visible = 2
	_label.clip_text = true
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.add_theme_constant_override("line_spacing", 0)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_state_label = Label.new()
	_state_label.name = "ToggleStateLabel"
	_state_label.theme_type_variation = "SubtleLabel"
	_state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_state_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_state_label.clip_text = true
	_state_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_state_label)
	resized.connect(_on_visual_changed)
	focus_entered.connect(_on_visual_changed)
	focus_exited.connect(_on_visual_changed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_layout_labels()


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


func set_copy(label_text: String, on_text: String, off_text: String) -> void:
	_label.text = label_text
	_label.tooltip_text = label_text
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
	var state_text: String = _on_text if is_on else _off_text
	_state_label.text = state_text
	_state_label.tooltip_text = state_text
	if _label.text.is_empty():
		tooltip_text = state_text
	else:
		tooltip_text = "%s: %s" % [_label.text, state_text]


func _on_mouse_entered() -> void:
	_hovered = true
	queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = false
	queue_redraw()


func _on_visual_changed() -> void:
	_layout_labels()
	queue_redraw()


func _layout_labels() -> void:
	if _label == null or _state_label == null:
		return
	var switch_left: float = maxf(size.x - SWITCH_INSET - SWITCH_SIZE.x, 0.0)
	var state_left: float = maxf(switch_left - STATE_SWITCH_GAP - STATE_WIDTH, LEFT_INSET)
	var label_width: float = maxf(state_left - LABEL_STATE_GAP - LEFT_INSET, 0.0)
	var label_height: float = maxf(size.y, 22.0)
	var label_y: float = 0.0
	_label.position = Vector2(LEFT_INSET, label_y)
	_label.size = Vector2(label_width, label_height)
	var state_height: float = 22.0
	var state_y: float = maxf((size.y - state_height) * 0.5, 0.0)
	_state_label.position = Vector2(state_left, state_y)
	_state_label.size = Vector2(STATE_WIDTH, state_height)


func _draw() -> void:
	var switch_rect := Rect2(
		roundf(size.x - SWITCH_INSET - SWITCH_SIZE.x),
		roundf((size.y - SWITCH_SIZE.y) * 0.5),
		SWITCH_SIZE.x,
		SWITCH_SIZE.y
	)
	var tex: Texture2D = TEX_TOGGLE_ON if is_on else TEX_TOGGLE_OFF
	draw_texture_rect(tex, switch_rect, false)
	if has_focus():
		draw_style_box(_focus_style, Rect2(Vector2.ONE, size - Vector2.ONE * 2.0))
	elif _hovered:
		draw_style_box(_hover_style, Rect2(Vector2(2.0, 2.0), size - Vector2(4.0, 4.0)))
