class_name SgGardenShedPage
extends Control

## Garden Shed pause/settings page (FR-4, NFR-3, NFR-4, AC-5).
##
## Built entirely in code in the Storybook style. Applies every settings change
## to ProfileStore immediately and syncs back from `settings_changed`. The page
## only emits navigation intents; Phase 3 owns gameplay navigation.

signal resume_requested
signal back_requested
signal reset_confirmed
signal closed

const DisplayAdapterScript := preload("res://autoload/display_adapter.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const ThemeResource := preload("res://common/ui/storybook_theme.tres")

const VIEW_SIZE: Vector2 = Vector2(640.0, 360.0)
const SAFE_MARGIN: int = 16
const PANEL_RECT := Rect2(16.0, 16.0, 608.0, 328.0)
const DIALOG_RECT := Rect2(140.0, 88.0, 360.0, 184.0)
const MIN_TARGET: float = 44.0
const ICON_RESET: Texture2D = preload("res://assets/art/ui/ui_icon_reset.png")
const WORDMARK_TEXTURE: Texture2D = preload("res://assets/art/ui/ui_wordmark_pocket_workshop.png")

const KEY_TITLE: String = "SG_SHED_TITLE"
const KEY_SHORTCUTS_LEGEND: String = "SG_SHED_SHORTCUTS_LEGEND"
const KEY_AUDIO_TITLE: String = "SG_SHED_AUDIO_TITLE"
const DIM_OPACITY: float = 0.7
const SLIDER_LABEL_WIDTH: float = 116.0
const SLIDER_VALUE_WIDTH: float = 42.0
const KEY_MASTER: String = "SG_SHED_MASTER"
const KEY_SFX: String = "SG_SHED_SFX"
const KEY_AMBIENT: String = "SG_SHED_AMBIENT"
const KEY_MUTE: String = "SG_SHED_MUTE"
const KEY_ON: String = "SG_SHED_ON"
const KEY_OFF: String = "SG_SHED_OFF"
const KEY_ACCESS_TITLE: String = "SG_ACCESS_TITLE"
const KEY_REDUCED_MOTION: String = "SG_ACCESS_REDUCED_MOTION"
const KEY_SIGNAL_LABELS: String = "SG_ACCESS_SIGNAL_LABELS"
const KEY_DISPLAY_TITLE: String = "SG_SHED_DISPLAY_TITLE"
const KEY_DISPLAY_MODE: String = "SG_SHED_DISPLAY_MODE"
const KEY_DISPLAY_BORDERLESS: String = "SG_SHED_DISPLAY_BORDERLESS"
const KEY_DISPLAY_WINDOWED: String = "SG_SHED_DISPLAY_WINDOWED"
const KEY_DISPLAY_HINT: String = "SG_SHED_DISPLAY_HINT"
const KEY_RESET_PROGRESS: String = "SG_SHED_RESET_PROGRESS"
const KEY_RESET_TITLE: String = "SG_SHED_RESET_TITLE"
const KEY_RESET_BODY: String = "SG_SHED_RESET_BODY"
const KEY_RESET_CONFIRM: String = "SG_SHED_RESET_CONFIRM"
const KEY_CANCEL: String = "SG_SHED_CANCEL"
const KEY_BACK: String = "SG_SHED_BACK"
const KEY_PERCENT: String = "SG_SHED_PERCENT"
const KEY_RESUME: String = "SG_ACTION_RESUME"

var _display_supported_override: int = -1
var _display_supported: bool = false
var _focus_before_open: Control = null
var _focus_before_confirm: Control = null
var _store_connected: bool = false
var _audio_override: Node = null

var _dim: ColorRect
var _panel: PanelContainer
var _wordmark: TextureRect
var _title_label: Label
var _shortcuts_legend_label: Label
var _audio_title: Label
var _master_label: Label
var _master_slider: SgShedSlider
var _master_value: Label
var _sfx_label: Label
var _sfx_slider: SgShedSlider
var _sfx_value: Label
var _ambient_label: Label
var _ambient_slider: SgShedSlider
var _ambient_value: Label
var _mute_toggle: SgShedToggle
var _access_title: Label
var _reduced_motion_toggle: SgShedToggle
var _signal_labels_toggle: SgShedToggle
var _display_section: VBoxContainer
var _display_title: Label
var _display_mode_toggle: SgShedToggle
var _display_hint: Label
var _resume_button: Button
var _back_button: Button
var _reset_progress_button: Button
var _confirm_overlay: Control
var _confirm_panel: PanelContainer
var _reset_title_label: Label
var _reset_body_label: Label
var _reset_cancel_button: Button
var _reset_confirm_button: Button


func _init(display_supported_override: int = -1) -> void:
	_display_supported_override = display_supported_override
	theme = ThemeResource
	custom_minimum_size = VIEW_SIZE
	size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	visible = false
	_display_supported = _resolve_display_supported()
	_build_interface()
	_apply_copy()
	_wire_controls()
	_sync_visibility()


func _ready() -> void:
	_connect_store()
	sync_from_profile()
	_refresh_focus_chain()


func _exit_tree() -> void:
	_disconnect_store()


## Injects an AudioDirector-compatible node for tests.
func set_audio_director_for_test(director: Node) -> void:
	_audio_override = director


func _audio_director_node() -> Node:
	if _audio_override != null and is_instance_valid(_audio_override):
		return _audio_override
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/AudioDirector")


func play_audio_cue(cue: String) -> void:
	var director: Node = _audio_director_node()
	if director != null and director.has_method("play_cue"):
		director.call("play_cue", cue)


func _on_ui_button_pressed() -> void:
	play_audio_cue("ui_click")


## Opens the page and focuses the first interactive control.
func open_page() -> void:
	if visible:
		sync_from_profile()
		return
	_focus_before_open = _capture_focus()
	visible = true
	sync_from_profile()
	_refresh_focus_chain()
	_focus_first_control()


## Closes the page, restores the previous focus, and emits `closed`.
func close_page() -> void:
	if not visible:
		return
	if _confirm_overlay.visible:
		_confirm_overlay.visible = false
		_focus_before_confirm = null
	visible = false
	_refresh_focus_chain()
	_restore_focus(_focus_before_open)
	_focus_before_open = null
	closed.emit()


func is_open() -> bool:
	return visible


## Opens the custom reset confirmation overlay and focuses its first action.
func open_reset_confirm() -> void:
	if _confirm_overlay.visible:
		return
	_focus_before_confirm = _capture_focus(true)
	_confirm_overlay.visible = true
	_refresh_focus_chain()
	_focus_first_control()


## Cancels the reset confirmation, leaving progress untouched and restoring focus.
func cancel_reset() -> void:
	if not _confirm_overlay.visible:
		return
	_confirm_overlay.visible = false
	_refresh_focus_chain()
	var restored: bool = _restore_focus(_focus_before_confirm)
	_focus_before_confirm = null
	if not restored and visible:
		_focus_first_control()


## Confirms the reset: clears progress (settings are kept), emits `reset_confirmed`,
## and closes the dialog and page.
func confirm_reset() -> void:
	var store: Node = _store_node()
	if store != null:
		store.call("reset_progress")
	_confirm_overlay.visible = false
	_focus_before_confirm = null
	reset_confirmed.emit()
	if visible:
		close_page()


func is_reset_confirm_visible() -> bool:
	return _confirm_overlay.visible


## Copies current ProfileStore settings into every control without emitting changes.
func sync_from_profile() -> void:
	var store: Node = _store_node()
	if store == null:
		return
	var master: float = float(store.call("get_master_volume"))
	var sfx: float = float(store.call("get_sfx_volume"))
	var ambient: float = float(store.call("get_ambient_volume"))
	_master_slider.sync_value(master)
	_master_value.text = _format_percent(master)
	_sfx_slider.sync_value(sfx)
	_sfx_value.text = _format_percent(sfx)
	_ambient_slider.sync_value(ambient)
	_ambient_value.text = _format_percent(ambient)
	_mute_toggle.set_on(bool(store.call("is_muted")))
	_reduced_motion_toggle.set_on(bool(store.call("is_reduced_motion")))
	_signal_labels_toggle.set_on(bool(store.call("is_signal_labels_enabled")))
	var display_mode: String = str(store.call("get_display_mode"))
	_display_mode_toggle.set_on(display_mode == ProfileSchemaCore.DISPLAY_MODE_WINDOWED)


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible:
		return
	var key_event: InputEventKey = event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	if key_event.keycode != KEY_ESCAPE:
		return
	if get_viewport() != null:
		get_viewport().set_input_as_handled()
	if _confirm_overlay.visible:
		cancel_reset()
		return
	_on_back_pressed()


func _resolve_display_supported() -> bool:
	if _display_supported_override >= 0:
		return _display_supported_override != 0
	return DisplayPreferences.is_toggle_supported(OS.get_name(), DisplayAdapterScript.is_headless())


func _sync_visibility() -> void:
	_display_section.visible = _display_supported
	_display_mode_toggle.focus_mode = (
		Control.FOCUS_ALL if _display_supported else Control.FOCUS_NONE
	)
	_display_mode_toggle.mouse_filter = (
		Control.MOUSE_FILTER_STOP if _display_supported else Control.MOUSE_FILTER_IGNORE
	)


func _build_interface() -> void:
	_dim = ColorRect.new()
	_dim.name = "Dim"
	_dim.color = Color(WarmGardenPalette.INK, DIM_OPACITY)
	_dim.position = Vector2.ZERO
	_dim.size = VIEW_SIZE
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	_panel = PanelContainer.new()
	_panel.name = "GardenShedPanel"
	_panel.theme_type_variation = "StorybookPanel"
	_panel.position = PANEL_RECT.position
	_panel.size = PANEL_RECT.size
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 2)
	_panel.add_child(content)

	var header := HBoxContainer.new()
	header.name = "HeaderRow"
	header.custom_minimum_size = Vector2(0.0, 32.0)
	header.add_theme_constant_override("separation", 8)
	content.add_child(header)

	_wordmark = TextureRect.new()
	_wordmark.name = "WordmarkTexture"
	_wordmark.texture = WORDMARK_TEXTURE
	_wordmark.custom_minimum_size = Vector2(208.0, 32.0)
	_wordmark.expand_mode = TextureRect.EXPAND_KEEP_SIZE
	_wordmark.stretch_mode = TextureRect.STRETCH_KEEP
	_wordmark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_wordmark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_wordmark)

	_title_label = Label.new()
	_title_label.name = "TitleLabel"
	_title_label.theme_type_variation = "HeadingLabel"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(_title_label)

	var body := HBoxContainer.new()
	body.name = "BodyRow"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	content.add_child(body)

	var audio_column := VBoxContainer.new()
	audio_column.name = "AudioColumn"
	audio_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audio_column.add_theme_constant_override("separation", 0)
	body.add_child(audio_column)

	_audio_title = _make_section_label(audio_column, "AudioTitle")
	var master_row: Array = _make_slider_row(audio_column, "Master", "MasterSlider", "MasterValue")
	_master_label = master_row[0] as Label
	_master_slider = master_row[1] as SgShedSlider
	_master_value = master_row[2] as Label
	var sfx_row: Array = _make_slider_row(audio_column, "Sfx", "SfxSlider", "SfxValue")
	_sfx_label = sfx_row[0] as Label
	_sfx_slider = sfx_row[1] as SgShedSlider
	_sfx_value = sfx_row[2] as Label
	var ambient_row: Array = _make_slider_row(
		audio_column, "Ambient", "AmbientSlider", "AmbientValue"
	)
	_ambient_label = ambient_row[0] as Label
	_ambient_slider = ambient_row[1] as SgShedSlider
	_ambient_value = ambient_row[2] as Label
	_mute_toggle = _make_toggle(audio_column, "MuteToggle")

	var settings_column := VBoxContainer.new()
	settings_column.name = "SettingsColumn"
	settings_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_column.add_theme_constant_override("separation", 0)
	body.add_child(settings_column)

	_access_title = _make_section_label(settings_column, "AccessTitle")
	_reduced_motion_toggle = _make_toggle(settings_column, "ReducedMotionToggle")
	_signal_labels_toggle = _make_toggle(settings_column, "SignalLabelsToggle")

	_display_section = VBoxContainer.new()
	_display_section.name = "DisplaySection"
	_display_section.add_theme_constant_override("separation", 0)
	settings_column.add_child(_display_section)

	_display_title = _make_section_label(_display_section, "DisplayTitle")
	_display_mode_toggle = _make_toggle(_display_section, "DisplayModeToggle")
	_display_hint = Label.new()
	_display_hint.name = "DisplayHint"
	_display_hint.theme_type_variation = "SubtleLabel"
	_display_hint.custom_minimum_size = Vector2(0.0, 20.0)
	_display_hint.clip_text = true
	_display_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_display_section.add_child(_display_hint)

	_shortcuts_legend_label = Label.new()
	_shortcuts_legend_label.name = "ShortcutsLegendLabel"
	_shortcuts_legend_label.theme_type_variation = "SubtleLabel"
	_shortcuts_legend_label.custom_minimum_size = Vector2(0.0, 20.0)
	_shortcuts_legend_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shortcuts_legend_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_shortcuts_legend_label.clip_text = true
	_shortcuts_legend_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	content.add_child(_shortcuts_legend_label)

	var footer := HBoxContainer.new()
	footer.name = "FooterRow"
	footer.custom_minimum_size = Vector2(0.0, MIN_TARGET)
	footer.add_theme_constant_override("separation", 8)
	content.add_child(footer)

	_resume_button = _make_compact_footer_button(footer, "ResumeButton", "PrimaryButton")
	_back_button = _make_compact_footer_button(footer, "BackButton", "SecondaryButton")
	var spacer := Control.new()
	spacer.name = "FooterSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	_reset_progress_button = _make_compact_footer_button(
		footer, "ResetProgressButton", "SecondaryButton", ICON_RESET
	)

	_build_confirm_overlay()


func _build_confirm_overlay() -> void:
	_confirm_overlay = Control.new()
	_confirm_overlay.name = "ResetConfirmOverlay"
	_confirm_overlay.position = Vector2.ZERO
	_confirm_overlay.size = VIEW_SIZE
	_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_overlay.visible = false
	add_child(_confirm_overlay)

	var confirm_dim := ColorRect.new()
	confirm_dim.name = "ConfirmDim"
	confirm_dim.color = Color(WarmGardenPalette.INK, DIM_OPACITY)
	confirm_dim.position = Vector2.ZERO
	confirm_dim.size = VIEW_SIZE
	confirm_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_overlay.add_child(confirm_dim)

	_confirm_panel = PanelContainer.new()
	_confirm_panel.name = "ResetConfirmPanel"
	_confirm_panel.theme_type_variation = "StorybookPanel"
	_confirm_panel.position = DIALOG_RECT.position
	_confirm_panel.size = DIALOG_RECT.size
	_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_overlay.add_child(_confirm_panel)

	var confirm_content := VBoxContainer.new()
	confirm_content.name = "ConfirmContent"
	confirm_content.add_theme_constant_override("separation", 8)
	_confirm_panel.add_child(confirm_content)

	_reset_title_label = Label.new()
	_reset_title_label.name = "ResetTitleLabel"
	_reset_title_label.theme_type_variation = "HeadingLabel"
	confirm_content.add_child(_reset_title_label)

	_reset_body_label = Label.new()
	_reset_body_label.name = "ResetBodyLabel"
	_reset_body_label.theme_type_variation = "BodyLabel"
	_reset_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reset_body_label.custom_minimum_size = Vector2(300.0, 48.0)
	_reset_body_label.max_lines_visible = 3
	_reset_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	confirm_content.add_child(_reset_body_label)

	var confirm_buttons := HBoxContainer.new()
	confirm_buttons.name = "ResetButtonRow"
	confirm_buttons.alignment = BoxContainer.ALIGNMENT_END
	confirm_buttons.custom_minimum_size = Vector2(0.0, MIN_TARGET)
	confirm_buttons.add_theme_constant_override("separation", 8)
	confirm_content.add_child(confirm_buttons)

	_reset_cancel_button = _make_button(confirm_buttons, "ResetCancelButton", "SecondaryButton")
	_reset_confirm_button = _make_button(confirm_buttons, "ResetConfirmButton", "DestructiveButton")


func _make_section_label(parent: Node, node_name: String) -> Label:
	var label := Label.new()
	label.name = node_name
	label.theme_type_variation = "SubtleLabel"
	label.custom_minimum_size = Vector2(0.0, 18.0)
	parent.add_child(label)
	return label


func _make_slider_row(
	parent: Node, row_key: String, slider_name: String, value_name: String
) -> Array:
	var row := HBoxContainer.new()
	row.name = row_key + "Row"
	row.custom_minimum_size = Vector2(0.0, MIN_TARGET)
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	var label := Label.new()
	label.name = row_key + "Label"
	label.theme_type_variation = "BodyLabel"
	label.custom_minimum_size = Vector2(SLIDER_LABEL_WIDTH, MIN_TARGET)
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var slider := SgShedSlider.new()
	slider.name = slider_name
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size = Vector2(120.0, MIN_TARGET)
	row.add_child(slider)
	var value_label := Label.new()
	value_label.name = value_name
	value_label.theme_type_variation = "SubtleLabel"
	value_label.custom_minimum_size = Vector2(SLIDER_VALUE_WIDTH, MIN_TARGET)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value_label)
	return [label, slider, value_label]


func _make_toggle(parent: Node, node_name: String) -> SgShedToggle:
	var toggle := SgShedToggle.new()
	toggle.name = node_name
	parent.add_child(toggle)
	return toggle


func _make_button(
	parent: Node, node_name: String, variation: String, icon: Texture2D = null
) -> Button:
	var button := Button.new()
	button.name = node_name
	button.theme_type_variation = variation
	button.custom_minimum_size = Vector2(MIN_TARGET, MIN_TARGET)
	button.focus_mode = Control.FOCUS_ALL
	if icon != null:
		button.icon = icon
	parent.add_child(button)
	return button


func _make_compact_footer_button(
	parent: Node, node_name: String, variation: String, icon: Texture2D = null
) -> Button:
	var button: Button = _make_button(parent, node_name, variation, icon)
	for state: StringName in [
		&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"
	]:
		var base: StyleBox = ThemeResource.get_stylebox(state, StringName(variation))
		if base is StyleBoxTexture:
			var copy: StyleBoxTexture = (base as StyleBoxTexture).duplicate() as StyleBoxTexture
			copy.content_margin_top = 8.0
			copy.content_margin_bottom = 10.0
			button.add_theme_stylebox_override(state, copy)
	return button


func _apply_copy() -> void:
	_title_label.text = tr(KEY_TITLE)
	_shortcuts_legend_label.text = tr(KEY_SHORTCUTS_LEGEND)
	_shortcuts_legend_label.tooltip_text = tr(KEY_SHORTCUTS_LEGEND)
	_audio_title.text = tr(KEY_AUDIO_TITLE)
	_master_label.text = tr(KEY_MASTER)
	_master_label.tooltip_text = tr(KEY_MASTER)
	_sfx_label.text = tr(KEY_SFX)
	_sfx_label.tooltip_text = tr(KEY_SFX)
	_ambient_label.text = tr(KEY_AMBIENT)
	_ambient_label.tooltip_text = tr(KEY_AMBIENT)
	_master_value.text = _format_percent(1.0)
	_sfx_value.text = _format_percent(1.0)
	_ambient_value.text = _format_percent(1.0)
	_mute_toggle.set_copy(tr(KEY_MUTE), tr(KEY_ON), tr(KEY_OFF))
	_access_title.text = tr(KEY_ACCESS_TITLE)
	_reduced_motion_toggle.set_copy(tr(KEY_REDUCED_MOTION), tr(KEY_ON), tr(KEY_OFF))
	_signal_labels_toggle.set_copy(tr(KEY_SIGNAL_LABELS), tr(KEY_ON), tr(KEY_OFF))
	_display_title.text = tr(KEY_DISPLAY_TITLE)
	_display_mode_toggle.set_copy(
		tr(KEY_DISPLAY_MODE), tr(KEY_DISPLAY_WINDOWED), tr(KEY_DISPLAY_BORDERLESS)
	)
	_display_hint.text = tr(KEY_DISPLAY_HINT)
	_display_hint.tooltip_text = tr(KEY_DISPLAY_HINT)
	_resume_button.text = tr(KEY_RESUME)
	_resume_button.tooltip_text = tr(KEY_RESUME)
	_back_button.text = tr(KEY_BACK)
	_back_button.tooltip_text = tr(KEY_BACK)
	_reset_progress_button.text = tr(KEY_RESET_PROGRESS)
	_reset_progress_button.tooltip_text = tr(KEY_RESET_PROGRESS)
	_reset_title_label.text = tr(KEY_RESET_TITLE)
	_reset_body_label.text = tr(KEY_RESET_BODY)
	_reset_cancel_button.text = tr(KEY_CANCEL)
	_reset_cancel_button.tooltip_text = tr(KEY_CANCEL)
	_reset_confirm_button.text = tr(KEY_RESET_CONFIRM)
	_reset_confirm_button.tooltip_text = tr(KEY_RESET_CONFIRM)


func _wire_controls() -> void:
	_master_slider.value_changed.connect(_on_master_slider_changed)
	_sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	_ambient_slider.value_changed.connect(_on_ambient_slider_changed)
	_mute_toggle.toggled.connect(_on_mute_toggled)
	_reduced_motion_toggle.toggled.connect(_on_reduced_motion_toggled)
	_signal_labels_toggle.toggled.connect(_on_signal_labels_toggled)
	_display_mode_toggle.toggled.connect(_on_display_mode_toggled)
	_resume_button.pressed.connect(_on_ui_button_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_back_button.pressed.connect(_on_ui_button_pressed)
	_back_button.pressed.connect(_on_back_pressed)
	_reset_progress_button.pressed.connect(_on_ui_button_pressed)
	_reset_progress_button.pressed.connect(_on_reset_progress_pressed)
	_reset_cancel_button.pressed.connect(_on_ui_button_pressed)
	_reset_cancel_button.pressed.connect(cancel_reset)
	_reset_confirm_button.pressed.connect(_on_ui_button_pressed)
	_reset_confirm_button.pressed.connect(confirm_reset)


func _on_master_slider_changed(value: float) -> void:
	var store: Node = _store_node()
	if store != null:
		store.call("set_master_volume", value)
	sync_from_profile()


func _on_sfx_slider_changed(value: float) -> void:
	var store: Node = _store_node()
	if store != null:
		store.call("set_sfx_volume", value)
	sync_from_profile()


func _on_ambient_slider_changed(value: float) -> void:
	var store: Node = _store_node()
	if store != null:
		store.call("set_ambient_volume", value)
	sync_from_profile()


func _on_mute_toggled(on: bool) -> void:
	play_audio_cue("ui_click")
	var store: Node = _store_node()
	if store != null:
		store.call("set_muted", on)
	sync_from_profile()


func _on_reduced_motion_toggled(on: bool) -> void:
	play_audio_cue("ui_click")
	var store: Node = _store_node()
	if store != null:
		store.call("set_reduced_motion", on)
	sync_from_profile()


func _on_signal_labels_toggled(on: bool) -> void:
	play_audio_cue("ui_click")
	var store: Node = _store_node()
	if store != null:
		store.call("set_signal_labels_enabled", on)
	sync_from_profile()


func _on_display_mode_toggled(on: bool) -> void:
	play_audio_cue("ui_click")
	var store: Node = _store_node()
	if store != null:
		store.call(
			"set_display_mode",
			(
				ProfileSchemaCore.DISPLAY_MODE_WINDOWED
				if on
				else ProfileSchemaCore.DISPLAY_MODE_BORDERLESS
			)
		)
	sync_from_profile()


func _on_resume_pressed() -> void:
	resume_requested.emit()


func _on_back_pressed() -> void:
	back_requested.emit()


func _on_reset_progress_pressed() -> void:
	open_reset_confirm()


func _on_store_settings_changed() -> void:
	sync_from_profile()


func _store_node() -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/ProfileStore")


func _connect_store() -> void:
	if _store_connected:
		return
	var store: Node = _store_node()
	if store == null or not store.has_signal(&"settings_changed"):
		return
	if not store.is_connected(&"settings_changed", _on_store_settings_changed):
		store.connect(&"settings_changed", _on_store_settings_changed)
	_store_connected = true


func _disconnect_store() -> void:
	if not _store_connected:
		return
	var store: Node = _store_node()
	if store != null and store.has_signal(&"settings_changed"):
		if store.is_connected(&"settings_changed", _on_store_settings_changed):
			store.disconnect(&"settings_changed", _on_store_settings_changed)
	_store_connected = false


func _format_percent(value: float) -> String:
	return tr(KEY_PERCENT) % int(round(clampf(value, 0.0, 1.0) * 100.0))


func _all_controls() -> Array[Control]:
	return [
		_master_slider,
		_sfx_slider,
		_ambient_slider,
		_mute_toggle,
		_reduced_motion_toggle,
		_signal_labels_toggle,
		_display_mode_toggle,
		_resume_button,
		_back_button,
		_reset_progress_button,
		_reset_cancel_button,
		_reset_confirm_button,
	]


func _focus_chain() -> Array[Control]:
	var chain: Array[Control] = []
	if _confirm_overlay != null and _confirm_overlay.visible:
		for dialog_control: Control in [_reset_cancel_button, _reset_confirm_button]:
			if _is_focusable(dialog_control):
				chain.append(dialog_control)
		return chain
	if not visible or not is_inside_tree():
		return chain
	var page_controls: Array[Control] = [
		_master_slider,
		_sfx_slider,
		_ambient_slider,
		_mute_toggle,
		_reduced_motion_toggle,
		_signal_labels_toggle,
		_display_mode_toggle,
		_resume_button,
		_back_button,
		_reset_progress_button,
	]
	for control: Control in page_controls:
		if control == _display_mode_toggle and not _display_supported:
			continue
		if _is_focusable(control):
			chain.append(control)
	return chain


func _is_focusable(control: Control) -> bool:
	if control == null or not is_instance_valid(control):
		return false
	if not control.is_inside_tree() or not control.is_visible_in_tree():
		return false
	if control.focus_mode == Control.FOCUS_NONE:
		return false
	if control is BaseButton and (control as BaseButton).disabled:
		return false
	return true


func _refresh_focus_chain() -> void:
	for control: Control in _all_controls():
		control.focus_next = NodePath()
		control.focus_previous = NodePath()
		control.focus_neighbor_left = NodePath()
		control.focus_neighbor_right = NodePath()
		control.focus_neighbor_top = NodePath()
		control.focus_neighbor_bottom = NodePath()
	if not is_inside_tree():
		return
	var chain: Array[Control] = _focus_chain()
	if chain.is_empty():
		return
	for index: int in range(chain.size()):
		var current: Control = chain[index]
		var next_control: Control = chain[(index + 1) % chain.size()]
		var previous_control: Control = chain[(index - 1 + chain.size()) % chain.size()]
		current.focus_next = current.get_path_to(next_control)
		current.focus_previous = current.get_path_to(previous_control)
		current.focus_neighbor_left = current.get_path_to(previous_control)
		current.focus_neighbor_right = current.get_path_to(next_control)
		current.focus_neighbor_top = current.get_path_to(previous_control)
		current.focus_neighbor_bottom = current.get_path_to(next_control)


func _focus_first_control() -> void:
	if not is_inside_tree():
		return
	var chain: Array[Control] = _focus_chain()
	if not chain.is_empty():
		chain[0].grab_focus()


func _capture_focus(allow_descendants: bool = false) -> Control:
	if not is_inside_tree():
		return null
	var viewport: Viewport = get_viewport()
	if viewport == null:
		return null
	var focused: Control = viewport.gui_get_focus_owner()
	if focused == null or not is_instance_valid(focused):
		return null
	if focused == self:
		return null
	if not allow_descendants and is_ancestor_of(focused):
		return null
	return focused


func _restore_focus(control: Control) -> bool:
	if _is_focusable(control):
		control.grab_focus()
		return true
	return false
