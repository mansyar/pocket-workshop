# gdlint: disable=max-public-methods,max-file-lines
extends GdToolsTest

## Phase 2 Garden Shed page tests (FR-4, NFR-3, NFR-4, AC-5).

const PageScript := preload("res://games/signal_garden/ui/garden_shed_page.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const ThemeResource := preload("res://common/ui/storybook_theme.tres")
const TEST_PATH: String = "user://garden_shed_page_test.json"
const CSV_PATH: String = "res://common/i18n/sg_strings.csv"

const MIN_TARGET: float = 44.0

const NEW_COPY: Dictionary = {
	"SG_SHED_TITLE": "Garden shed",
	"SG_SHED_SHORTCUTS_LEGEND":
	"Space: Grow · Ctrl+Z: Undo · H: Hint · Esc: Pause · F11/Alt+Enter: Fullscreen",
	"SG_SHED_SUBTITLE": "Pause and settings",
	"SG_SHED_AUDIO_TITLE": "Sound",
	"SG_SHED_MASTER": "Master",
	"SG_SHED_SFX": "Sound effects",
	"SG_SHED_AMBIENT": "Ambience",
	"SG_SHED_MUTE": "Mute",
	"SG_SHED_ON": "On",
	"SG_SHED_OFF": "Off",
	"SG_SHED_DISPLAY_TITLE": "Display",
	"SG_SHED_DISPLAY_MODE": "Display mode",
	"SG_SHED_DISPLAY_BORDERLESS": "Borderless",
	"SG_SHED_DISPLAY_WINDOWED": "Windowed",
	"SG_SHED_DISPLAY_HINT": "F11 or Alt+Enter switches too",
	"SG_SHED_RESET_PROGRESS": "Reset progress",
	"SG_SHED_RESET_TITLE": "Reset progress?",
	"SG_SHED_RESET_BODY": "This clears your solved cards and postcards. Your settings are kept.",
	"SG_SHED_RESET_CONFIRM": "Reset progress",
	"SG_SHED_CANCEL": "Cancel",
	"SG_SHED_BACK": "Back",
	"SG_SHED_PERCENT": "%d%%",
}

const HEADLESS_FOCUS_ORDER: Array[String] = [
	"MasterSlider",
	"SfxSlider",
	"AmbientSlider",
	"MuteToggle",
	"ReducedMotionToggle",
	"SignalLabelsToggle",
	"ResumeButton",
	"BackButton",
	"ResetProgressButton",
]

const DISPLAY_FOCUS_ORDER: Array[String] = [
	"MasterSlider",
	"SfxSlider",
	"AmbientSlider",
	"MuteToggle",
	"ReducedMotionToggle",
	"SignalLabelsToggle",
	"DisplayModeToggle",
	"ResumeButton",
	"BackButton",
	"ResetProgressButton",
]

var _saved_path: String = "user://profile.json"
var _saved_profile: Dictionary = {}


func before_each() -> void:
	var store: Node = _store()
	_saved_path = str(store.call("get_profile_path"))
	_saved_profile = (store.call("get_profile") as Dictionary).duplicate(true)
	_cleanup_path(TEST_PATH)
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")


func after_each() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.gui_release_focus()
	var store: Node = _store()
	_cleanup_path(TEST_PATH)
	var file: FileAccess = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(ProfileSchemaCore.serialize(_saved_profile))
		file.close()
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")
	_cleanup_path(TEST_PATH)
	store.call("set_profile_path", _saved_path)


func test_page_builds_storybook_layout_targets_and_copy() -> void:
	var page: SgGardenShedPage = _page()
	await wait_process_frame()
	assert_eq(page.theme, ThemeResource)
	assert_eq(page.custom_minimum_size, SgGardenShedPage.VIEW_SIZE)
	assert_false(page.is_open())
	assert_false(page.visible)
	assert_true(page is Control)

	var panel: PanelContainer = _node(page, "GardenShedPanel") as PanelContainer
	assert_not_null(panel)
	assert_eq(panel.theme_type_variation, &"StorybookPanel")
	_assert_within_safe_area(panel.get_rect())

	for node_name: String in [
		"Dim",
		"WordmarkTexture",
		"TitleLabel",
		"ShortcutsLegendLabel",
		"AudioTitle",
		"MasterLabel",
		"MasterValue",
		"SfxLabel",
		"SfxValue",
		"AmbientLabel",
		"AmbientValue",
		"AccessTitle",
		"DisplaySection",
		"DisplayTitle",
		"DisplayHint",
		"ResetConfirmOverlay",
		"ResetConfirmPanel",
		"ResetTitleLabel",
		"ResetBodyLabel",
	]:
		assert_not_null(_node(page, node_name), "missing node: " + node_name)

	var expected_copy_nodes: Dictionary = {
		"TitleLabel": "SG_SHED_TITLE",
		"ShortcutsLegendLabel": "SG_SHED_SHORTCUTS_LEGEND",
		"AudioTitle": "SG_SHED_AUDIO_TITLE",
		"MasterLabel": "SG_SHED_MASTER",
		"SfxLabel": "SG_SHED_SFX",
		"AmbientLabel": "SG_SHED_AMBIENT",
		"AccessTitle": "SG_ACCESS_TITLE",
		"DisplayTitle": "SG_SHED_DISPLAY_TITLE",
		"DisplayHint": "SG_SHED_DISPLAY_HINT",
		"ResetTitleLabel": "SG_SHED_RESET_TITLE",
		"ResetBodyLabel": "SG_SHED_RESET_BODY",
		"ResumeButton": "SG_ACTION_RESUME",
		"BackButton": "SG_SHED_BACK",
		"ResetProgressButton": "SG_SHED_RESET_PROGRESS",
		"ResetCancelButton": "SG_SHED_CANCEL",
		"ResetConfirmButton": "SG_SHED_RESET_CONFIRM",
	}
	for node_name: String in expected_copy_nodes:
		var text_control: Control = _node(page, node_name) as Control
		assert_not_null(text_control, "missing copy node: " + node_name)
		var key: String = str(expected_copy_nodes[node_name])
		assert_eq(str(text_control.get("text")), tr(key), node_name)
		if text_control is Button:
			assert_eq((text_control as Button).tooltip_text, tr(key), node_name)

	assert_eq((_node(page, "ResumeButton") as Button).theme_type_variation, &"PrimaryButton")
	assert_eq((_node(page, "BackButton") as Button).theme_type_variation, &"SecondaryButton")
	assert_eq(
		(_node(page, "ResetProgressButton") as Button).theme_type_variation, &"SecondaryButton"
	)
	assert_eq(
		(_node(page, "ResetConfirmButton") as Button).theme_type_variation, &"DestructiveButton"
	)
	assert_null(page.find_child("SubtitleLabel", true, false), "header decluttered")
	var dim: ColorRect = _node(page, "Dim") as ColorRect
	var confirm_dim: ColorRect = _node(page, "ConfirmDim") as ColorRect
	assert_gte(dim.color.a, 0.65, "dimmer alpha >= 0.65")
	assert_gte(confirm_dim.color.a, 0.65, "confirm dimmer alpha >= 0.65")
	var legend: Label = _node(page, "ShortcutsLegendLabel") as Label
	for shortcut_token: String in ["Space", "Ctrl+Z", "H:", "Esc", "F11", "Alt+Enter"]:
		assert_string_contains(legend.text, shortcut_token, "legend lists " + shortcut_token)
	var reset_icon: Texture2D = (_node(page, "ResetProgressButton") as Button).icon
	assert_not_null(reset_icon)
	assert_true(reset_icon.resource_path.ends_with("ui_icon_reset.png"))

	assert_eq((_node(_node(page, "MuteToggle"), "ToggleLabel") as Label).text, tr("SG_SHED_MUTE"))
	assert_eq(
		(_node(_node(page, "ReducedMotionToggle"), "ToggleLabel") as Label).text,
		tr("SG_ACCESS_REDUCED_MOTION")
	)
	assert_eq(
		(_node(_node(page, "SignalLabelsToggle"), "ToggleLabel") as Label).text,
		tr("SG_ACCESS_SIGNAL_LABELS")
	)
	assert_eq(
		(_node(_node(page, "DisplayModeToggle"), "ToggleLabel") as Label).text,
		tr("SG_SHED_DISPLAY_MODE")
	)

	assert_true(page.find_children("*", "HSlider", true, false).is_empty())
	assert_true(page.find_children("*", "VSlider", true, false).is_empty())
	assert_true(page.find_children("*", "CheckButton", true, false).is_empty())
	assert_true(page.find_children("*", "CheckBox", true, false).is_empty())
	assert_eq((_node(page, "MasterSlider") as Control).get_class(), "Control")
	assert_eq((_node(page, "MuteToggle") as Control).get_class(), "Control")

	for node_name: String in [
		"MasterSlider",
		"SfxSlider",
		"AmbientSlider",
		"MuteToggle",
		"ReducedMotionToggle",
		"SignalLabelsToggle",
		"ResumeButton",
		"BackButton",
		"ResetProgressButton",
		"ResetCancelButton",
		"ResetConfirmButton",
	]:
		var target: Control = _node(page, node_name) as Control
		assert_not_null(target, "missing target: " + node_name)
		var minimum: Vector2 = target.get_combined_minimum_size()
		assert_gte(minimum.x, MIN_TARGET, node_name + " width")
		assert_gte(minimum.y, MIN_TARGET, node_name + " height")
		assert_eq(target.focus_mode, Control.FOCUS_ALL, node_name + " focusable")
	assert_eq((_node(page, "DisplayModeToggle") as Control).focus_mode, Control.FOCUS_NONE)

	var body: Label = _node(page, "ResetBodyLabel") as Label
	assert_eq(body.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	_assert_new_copy_keys()


func test_header_shows_wordmark_with_readable_title_and_aligned_controls() -> void:
	var page: SgGardenShedPage = _page(1)
	page.open_page()
	await wait_process_frame()
	var wordmark: TextureRect = _node(page, "WordmarkTexture") as TextureRect
	assert_not_null(wordmark)
	assert_true(wordmark.visible and wordmark.is_visible_in_tree())
	assert_not_null(wordmark.texture)
	assert_true(wordmark.texture.resource_path.ends_with("ui_wordmark_pocket_workshop.png"))
	assert_eq(wordmark.texture.get_size(), Vector2(208.0, 32.0))
	assert_eq(wordmark.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_eq(wordmark.expand_mode, TextureRect.EXPAND_KEEP_SIZE)
	assert_eq(wordmark.stretch_mode, TextureRect.STRETCH_KEEP)
	assert_eq(wordmark.size, Vector2(208.0, 32.0), "wordmark rendered 1:1 without stretching")
	var title_label: Label = _node(page, "TitleLabel") as Label
	assert_true(title_label.visible and title_label.is_visible_in_tree())
	assert_eq(title_label.text, tr("SG_SHED_TITLE"))
	assert_gte(title_label.size.x, title_label.get_minimum_size().x)
	assert_null(page.find_child("SubtitleLabel", true, false), "redundant subtitle removed")
	var panel: Control = _node(page, "GardenShedPanel") as Control
	var wordmark_rect: Rect2 = wordmark.get_global_rect()
	var title_rect: Rect2 = title_label.get_global_rect()
	_assert_within_safe_area(panel.get_global_rect())
	for child_rect: Rect2 in [wordmark_rect, title_rect]:
		assert_gte(child_rect.position.x, panel.get_global_rect().position.x)
		assert_lte(child_rect.end.x, panel.get_global_rect().end.x)
		assert_gte(child_rect.position.y, panel.get_global_rect().position.y)
		assert_lte(child_rect.end.y, panel.get_global_rect().end.y)
	assert_false(wordmark_rect.intersects(title_rect), "wordmark does not overlap title")

	# Verify slider label alignment (>= 116 px) and shared vertical track left edge.
	var master_label: Label = _node(page, "MasterLabel") as Label
	var sfx_label: Label = _node(page, "SfxLabel") as Label
	var ambient_label: Label = _node(page, "AmbientLabel") as Label
	for lbl: Label in [master_label, sfx_label, ambient_label]:
		assert_gte(lbl.custom_minimum_size.x, 116.0, lbl.name + " min width")
		assert_true(lbl.clip_text, lbl.name + " clips cleanly")
		assert_eq(lbl.tooltip_text, lbl.text, lbl.name + " tooltip")
	var master_slider: Control = _node(page, "MasterSlider") as Control
	var sfx_slider: Control = _node(page, "SfxSlider") as Control
	var ambient_slider: Control = _node(page, "AmbientSlider") as Control
	assert_eq(master_slider.get_global_rect().position.x, sfx_slider.get_global_rect().position.x)
	assert_eq(
		master_slider.get_global_rect().position.x, ambient_slider.get_global_rect().position.x
	)

	# Verify toggle state width, gap, clip_text, tooltip, hover handlers, and textured chrome.
	assert_gte(SgShedToggle.STATE_WIDTH, 96.0)
	assert_gte(SgShedToggle.STATE_SWITCH_GAP, 8.0)
	var display_toggle: SgShedToggle = _node(page, "DisplayModeToggle") as SgShedToggle
	var state_label: Label = _node(display_toggle, "ToggleStateLabel") as Label
	assert_true(state_label.clip_text)
	assert_eq(state_label.tooltip_text, tr("SG_SHED_DISPLAY_BORDERLESS"))
	assert_gte(state_label.size.x, 96.0)
	assert_true(
		(
			SgShedSlider.TEX_TRACK.resource_path.ends_with("ui_slider_track.png")
			and SgShedSlider.TEX_FILL.resource_path.ends_with("ui_slider_fill.png")
			and SgShedSlider.TEX_THUMB.resource_path.ends_with("ui_slider_thumb.png")
		)
	)
	assert_true(
		(
			SgShedToggle.TEX_TOGGLE_OFF.resource_path.ends_with("ui_toggle_off.png")
			and SgShedToggle.TEX_TOGGLE_ON.resource_path.ends_with("ui_toggle_on.png")
		)
	)
	assert_false(
		(
			FileAccess
			. get_file_as_string("res://games/signal_garden/ui/garden_shed_slider.gd")
			. contains("draw_rect")
		),
		"SgShedSlider must not use raw draw_rect"
	)
	assert_false(
		(
			FileAccess
			. get_file_as_string("res://games/signal_garden/ui/garden_shed_toggle.gd")
			. contains("draw_rect")
		),
		"SgShedToggle must not use raw draw_rect"
	)
	master_slider.call("_on_mouse_entered")
	master_slider.call("_on_mouse_exited")
	display_toggle.call("_on_mouse_entered")
	display_toggle.call("_on_mouse_exited")


func test_open_close_focus_chain_and_navigation_signals() -> void:
	var opener: Button = _make_opener()
	opener.grab_focus()
	await wait_process_frame()
	assert_eq(_focus_owner(), opener)

	var page: SgGardenShedPage = _page()
	await wait_process_frame()
	var signals: Dictionary = _watch(page)
	page.open_page()
	await wait_process_frame()
	assert_true(page.is_open())
	assert_true(page.visible)
	assert_eq(_focus_owner(), _node(page, "MasterSlider"))

	var chain: Array[String] = _focused_chain_names(page, "MasterSlider")
	assert_eq(chain, HEADLESS_FOCUS_ORDER)
	var master_slider: Control = _node(page, "MasterSlider") as Control
	assert_true(not master_slider.focus_next.is_empty())
	assert_true(not master_slider.focus_previous.is_empty())
	assert_eq(master_slider.focus_next, master_slider.get_path_to(_node(page, "SfxSlider") as Node))
	assert_eq(
		master_slider.focus_previous,
		master_slider.get_path_to(_node(page, "ResetProgressButton") as Node)
	)

	_press_button(_node(page, "ResumeButton") as Button)
	assert_eq(int(signals["resume"]), 1)
	assert_true(page.is_open())
	_press_button(_node(page, "BackButton") as Button)
	assert_eq(int(signals["back"]), 1)
	assert_true(page.is_open())

	_press_button(_node(page, "ResetProgressButton") as Button)
	assert_true(page.is_reset_confirm_visible())
	assert_true((_node(page, "ResetConfirmOverlay") as Control).visible)
	assert_eq(_focus_owner(), _node(page, "ResetCancelButton"))
	assert_eq(
		_focused_chain_names(page, "ResetCancelButton"), ["ResetCancelButton", "ResetConfirmButton"]
	)
	var cancel_button: Control = _node(page, "ResetCancelButton") as Control
	var confirm_button: Control = _node(page, "ResetConfirmButton") as Control
	assert_eq(cancel_button.focus_next, cancel_button.get_path_to(confirm_button))
	assert_eq(confirm_button.focus_next, confirm_button.get_path_to(cancel_button))

	page.cancel_reset()
	await wait_process_frame()
	assert_false(page.is_reset_confirm_visible())
	assert_eq(_focus_owner(), _node(page, "ResetProgressButton"))
	assert_true(page.is_open())

	page.open_reset_confirm()
	page.open_reset_confirm()
	assert_true(page.is_reset_confirm_visible())
	page.close_page()
	await wait_process_frame()
	assert_false(page.is_open())
	assert_false(page.is_reset_confirm_visible())
	assert_eq(int(signals["closed"]), 1)
	assert_eq(_focus_owner(), opener)
	page.close_page()
	assert_eq(int(signals["closed"]), 1)
	page.open_page()
	assert_true(page.is_open())
	assert_eq(_focus_owner(), _node(page, "MasterSlider"))
	page.open_page()
	assert_eq(int(signals["closed"]), 1)


func test_escape_cancels_dialog_or_requests_back() -> void:
	var page: SgGardenShedPage = _page()
	await wait_process_frame()
	var signals: Dictionary = _watch(page)
	page._unhandled_key_input(_key_event(KEY_ESCAPE))
	assert_eq(int(signals["back"]), 0)
	page.open_page()
	await wait_process_frame()
	page._unhandled_key_input(_key_event(KEY_ESCAPE, false))
	page._unhandled_key_input(_key_event(KEY_ESCAPE, true, true))
	page._unhandled_key_input(_key_event(KEY_SPACE))
	assert_eq(int(signals["back"]), 0)
	page._unhandled_key_input(_key_event(KEY_ESCAPE))
	assert_eq(int(signals["back"]), 1)
	_press_button(_node(page, "ResetProgressButton") as Button)
	assert_true(page.is_reset_confirm_visible())
	page._unhandled_key_input(_key_event(KEY_ESCAPE))
	assert_false(page.is_reset_confirm_visible())
	assert_eq(int(signals["back"]), 1)
	assert_eq(_focus_owner(), _node(page, "ResetProgressButton"))


func test_cancel_reset_falls_back_to_first_page_control_when_opener_unusable() -> void:
	var page: SgGardenShedPage = _page()
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	_press_button(_node(page, "ResetProgressButton") as Button)
	assert_true(page.is_reset_confirm_visible())
	var reset_button: Button = _node(page, "ResetProgressButton") as Button
	reset_button.focus_mode = Control.FOCUS_NONE
	page.cancel_reset()
	await wait_process_frame()
	assert_false(page.is_reset_confirm_visible())
	assert_eq(_focus_owner(), _node(page, "MasterSlider"))
	reset_button.focus_mode = Control.FOCUS_ALL


func test_audio_controls_persist_and_sync_from_profile() -> void:
	var page: SgGardenShedPage = _page()
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	var store: Node = _store()
	var master_slider: Control = _node(page, "MasterSlider") as Control
	var sfx_slider: Control = _node(page, "SfxSlider") as Control
	var ambient_slider: Control = _node(page, "AmbientSlider") as Control
	var master_value: Label = _node(page, "MasterValue") as Label
	var sfx_value: Label = _node(page, "SfxValue") as Label
	var ambient_value: Label = _node(page, "AmbientValue") as Label
	assert_eq(master_value.text, "100%")
	assert_eq(sfx_value.text, "100%")
	assert_eq(ambient_value.text, "100%")

	_press_key(master_slider, KEY_LEFT)
	_assert_close(float(store.call("get_master_volume")), 0.95)
	assert_eq(master_value.text, "95%")
	_press_key(sfx_slider, KEY_HOME)
	_assert_close(float(store.call("get_sfx_volume")), 0.0)
	assert_eq(sfx_value.text, "0%")
	_press_key(ambient_slider, KEY_END)
	_assert_close(float(store.call("get_ambient_volume")), 1.0)
	# KEY_UP / KEY_DOWN must NOT adjust slider value so vertical row traversal works.
	_press_key(ambient_slider, KEY_DOWN)
	_assert_close(float(store.call("get_ambient_volume")), 1.0)
	assert_eq(ambient_value.text, "100%")
	_press_key(ambient_slider, KEY_LEFT)
	_assert_close(float(store.call("get_ambient_volume")), 0.95)
	assert_eq(ambient_value.text, "95%")
	_press_key(ambient_slider, KEY_UP)
	_assert_close(float(store.call("get_ambient_volume")), 0.95)
	assert_eq(ambient_value.text, "95%")
	_press_key(ambient_slider, KEY_RIGHT)
	_assert_close(float(store.call("get_ambient_volume")), 1.0)
	assert_eq(
		sfx_slider.focus_neighbor_top, sfx_slider.get_path_to(master_slider), "KEY_UP neighbor"
	)
	assert_eq(
		sfx_slider.focus_neighbor_bottom,
		sfx_slider.get_path_to(ambient_slider),
		"KEY_DOWN neighbor"
	)
	_press_key(master_slider, KEY_SPACE)
	assert_eq(master_value.text, "95%")

	var slider_width: float = master_slider.size.x
	assert_gte(slider_width, 120.0)
	var mouse_x: float = 10.0 + (slider_width - 20.0) * 0.5
	var click_position := Vector2(mouse_x, master_slider.size.y * 0.5)
	master_slider.call("_gui_input", _mouse_button(MOUSE_BUTTON_RIGHT, true, click_position))
	_assert_close(float(store.call("get_master_volume")), 0.95)
	master_slider.call("_gui_input", _mouse_button(MOUSE_BUTTON_LEFT, true, click_position))
	_assert_close(float(store.call("get_master_volume")), 0.5)
	assert_eq(master_value.text, "50%")
	var drag_position := Vector2(10.0 + (slider_width - 20.0) * 0.75, master_slider.size.y * 0.5)
	master_slider.call("_gui_input", _mouse_motion(drag_position))
	_assert_close(float(store.call("get_master_volume")), 0.75)
	assert_eq(master_value.text, "75%")
	master_slider.call("_gui_input", _mouse_button(MOUSE_BUTTON_LEFT, false, drag_position))
	master_slider.call("_gui_input", _mouse_motion(Vector2(10.0 + slider_width, 4.0)))
	_assert_close(float(store.call("get_master_volume")), 0.75)

	# Sliders driven directly also persist and keep the value labels in range.
	sfx_slider.call("set_value", 0.25)
	_assert_close(float(store.call("get_sfx_volume")), 0.25)
	assert_eq(sfx_value.text, "25%")
	sfx_slider.call("set_value", 0.25)
	assert_eq(sfx_value.text, "25%")
	sfx_slider.call("sync_value", 0.4)
	_assert_close(float(store.call("get_sfx_volume")), 0.25)
	master_slider.call("set_value", -1.0)
	_assert_close(float(store.call("get_master_volume")), 0.0)
	assert_eq(master_value.text, "0%")

	# External ProfileStore changes flow back through settings_changed.
	store.call("set_master_volume", 0.35)
	store.call("set_sfx_volume", 0.6)
	store.call("set_ambient_volume", 0.8)
	await wait_process_frame()
	_assert_close(float(master_slider.get("value")), 0.35)
	_assert_close(float(master_slider.get("value")), 0.35)
	assert_eq(master_value.text, "35%")
	_assert_close(float(sfx_slider.get("value")), 0.6)
	assert_eq(sfx_value.text, "60%")
	_assert_close(float(ambient_slider.get("value")), 0.8)
	assert_eq(ambient_value.text, "80%")

	var mute_toggle: Control = _node(page, "MuteToggle") as Control
	var mute_state: Label = _node(mute_toggle, "ToggleStateLabel") as Label
	assert_eq(mute_state.text, tr("SG_SHED_OFF"))
	_press_control(mute_toggle)
	assert_true(bool(store.call("is_muted")))
	assert_true(bool(mute_toggle.get("is_on")))
	assert_eq(mute_state.text, tr("SG_SHED_ON"))
	_press_key(mute_toggle, KEY_SPACE)
	assert_false(bool(store.call("is_muted")))
	assert_eq(mute_state.text, tr("SG_SHED_OFF"))
	_press_key(mute_toggle, KEY_ENTER)
	assert_true(bool(store.call("is_muted")))
	_press_key(mute_toggle, KEY_A)
	mute_toggle.call("_gui_input", _mouse_button(MOUSE_BUTTON_RIGHT, true, Vector2(8, 8)))
	mute_toggle.call("_gui_input", _key_event(KEY_SPACE, false))
	mute_toggle.call("_gui_input", _key_event(KEY_SPACE, true, true))
	assert_true(bool(store.call("is_muted")))
	mute_toggle.call("set_on", true)
	mute_toggle.call("set_on", true, true)
	assert_true(bool(store.call("is_muted")))
	mute_toggle.call("set_on", false, true)
	assert_false(bool(store.call("is_muted")))
	store.call("set_muted", true)
	await wait_process_frame()
	assert_true(bool(mute_toggle.get("is_on")))
	assert_eq(mute_state.text, tr("SG_SHED_ON"))


func test_accessibility_toggles_persist_and_sync() -> void:
	var page: SgGardenShedPage = _page()
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	var store: Node = _store()
	var reduced_toggle: Control = _node(page, "ReducedMotionToggle") as Control
	var labels_toggle: Control = _node(page, "SignalLabelsToggle") as Control
	var reduced_state: Label = _node(reduced_toggle, "ToggleStateLabel") as Label
	var labels_state: Label = _node(labels_toggle, "ToggleStateLabel") as Label
	assert_false(bool(reduced_toggle.get("is_on")))
	assert_false(bool(labels_toggle.get("is_on")))
	assert_eq(reduced_state.text, tr("SG_SHED_OFF"))
	assert_eq(labels_state.text, tr("SG_SHED_OFF"))

	_press_control(reduced_toggle)
	assert_true(bool(store.call("is_reduced_motion")))
	assert_eq(reduced_state.text, tr("SG_SHED_ON"))
	_press_key(labels_toggle, KEY_ENTER)
	assert_true(bool(store.call("is_signal_labels_enabled")))
	assert_eq(labels_state.text, tr("SG_SHED_ON"))
	_press_control(reduced_toggle)
	assert_false(bool(store.call("is_reduced_motion")))
	assert_eq(reduced_state.text, tr("SG_SHED_OFF"))

	store.call("set_reduced_motion", true)
	store.call("set_signal_labels_enabled", false)
	await wait_process_frame()
	assert_true(bool(reduced_toggle.get("is_on")))
	assert_false(bool(labels_toggle.get("is_on")))
	assert_eq(reduced_state.text, tr("SG_SHED_ON"))
	assert_eq(labels_state.text, tr("SG_SHED_OFF"))


func test_display_section_headless_hidden_and_override_persists() -> void:
	var headless_page: SgGardenShedPage = _page()
	await wait_process_frame()
	var headless_toggle: Control = _node(headless_page, "DisplayModeToggle") as Control
	assert_false((_node(headless_page, "DisplaySection") as Control).visible)
	assert_eq(headless_toggle.focus_mode, Control.FOCUS_NONE)
	assert_eq(headless_toggle.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_false(bool(headless_toggle.get("is_on")))
	headless_page.open_page()
	await wait_process_frame()
	assert_eq(_focused_chain_names(headless_page, "MasterSlider"), HEADLESS_FOCUS_ORDER)
	assert_eq(_focus_owner(), _node(headless_page, "MasterSlider"))
	headless_page.close_page()

	var unsupported_page: SgGardenShedPage = _page(0)
	await wait_process_frame()
	assert_false((_node(unsupported_page, "DisplaySection") as Control).visible)
	assert_eq(
		(_node(unsupported_page, "DisplayModeToggle") as Control).focus_mode, Control.FOCUS_NONE
	)

	var supported_page: SgGardenShedPage = _page(1)
	await wait_process_frame()
	var display_section: Control = _node(supported_page, "DisplaySection") as Control
	var display_toggle: Control = _node(supported_page, "DisplayModeToggle") as Control
	var display_state: Label = _node(display_toggle, "ToggleStateLabel") as Label
	assert_true(display_section.visible)
	assert_eq(display_toggle.focus_mode, Control.FOCUS_ALL)
	assert_eq(display_toggle.mouse_filter, Control.MOUSE_FILTER_STOP)
	assert_eq(display_state.text, tr("SG_SHED_DISPLAY_BORDERLESS"))
	supported_page.open_page()
	await wait_process_frame()
	assert_eq(_focused_chain_names(supported_page, "MasterSlider"), DISPLAY_FOCUS_ORDER)
	var store: Node = _store()
	_press_control(display_toggle)
	assert_true(bool(display_toggle.get("is_on")))
	assert_eq(str(store.call("get_display_mode")), ProfileSchemaCore.DISPLAY_MODE_WINDOWED)
	assert_eq(display_state.text, tr("SG_SHED_DISPLAY_WINDOWED"))
	_press_key(display_toggle, KEY_SPACE)
	assert_false(bool(display_toggle.get("is_on")))
	assert_eq(str(store.call("get_display_mode")), ProfileSchemaCore.DISPLAY_MODE_BORDERLESS)
	assert_eq(display_state.text, tr("SG_SHED_DISPLAY_BORDERLESS"))
	_press_key(display_toggle, KEY_KP_ENTER)
	assert_eq(str(store.call("get_display_mode")), ProfileSchemaCore.DISPLAY_MODE_WINDOWED)
	assert_eq(display_state.text, tr("SG_SHED_DISPLAY_WINDOWED"))
	store.call("set_display_mode", ProfileSchemaCore.DISPLAY_MODE_BORDERLESS)
	await wait_process_frame()
	assert_false(bool(display_toggle.get("is_on")))
	assert_eq(display_state.text, tr("SG_SHED_DISPLAY_BORDERLESS"))


func test_reset_confirmation_preserves_settings_and_clears_progress() -> void:
	var opener: Button = _make_opener()
	opener.grab_focus()
	await wait_process_frame()
	var page: SgGardenShedPage = _page()
	await wait_process_frame()
	var signals: Dictionary = _watch(page)
	var store: Node = _store()
	store.call("set_master_volume", 0.4)
	store.call("set_sfx_volume", 0.3)
	store.call("set_ambient_volume", 0.2)
	store.call("set_muted", true)
	store.call("set_reduced_motion", true)
	store.call("set_signal_labels_enabled", true)
	store.call("set_display_mode", ProfileSchemaCore.DISPLAY_MODE_WINDOWED)
	store.call("record_card_complete", "card_01", "postcard_01")
	store.call("set_last_active", "cards", "card_01")
	store.call("set_sandbox", {"draft": true})
	page.open_page()
	await wait_process_frame()
	page.cancel_reset()
	assert_false(page.is_reset_confirm_visible())

	_press_button(_node(page, "ResetProgressButton") as Button)
	assert_true(page.is_reset_confirm_visible())
	_press_button(_node(page, "ResetCancelButton") as Button)
	assert_false(page.is_reset_confirm_visible())
	assert_true(page.is_open())
	assert_eq((store.call("get_completed_cards") as Array).size(), 1)
	assert_eq((store.call("get_unlocked_postcards") as Array).size(), 1)
	assert_eq(int(signals["reset"]), 0)

	_press_button(_node(page, "ResetProgressButton") as Button)
	var dialog_panel: PanelContainer = _node(page, "ResetConfirmPanel") as PanelContainer
	_assert_within_safe_area(dialog_panel.get_rect())
	await wait_process_frame()
	assert_lte((_node(page, "ResetBodyLabel") as Label).get_line_count(), 2)
	_press_button(_node(page, "ResetConfirmButton") as Button)
	await wait_process_frame()
	assert_true((store.call("get_completed_cards") as Array).is_empty())
	assert_true((store.call("get_unlocked_postcards") as Array).is_empty())
	assert_eq(str(store.call("get_last_mode")), "cards")
	assert_eq(str(store.call("get_last_card_id")), "")
	assert_eq(store.call("get_sandbox"), {"seed": "blank", "tiles": []})
	_assert_close(float(store.call("get_master_volume")), 0.4)
	_assert_close(float(store.call("get_sfx_volume")), 0.3)
	_assert_close(float(store.call("get_ambient_volume")), 0.2)
	assert_true(bool(store.call("is_muted")))
	assert_true(bool(store.call("is_reduced_motion")))
	assert_true(bool(store.call("is_signal_labels_enabled")))
	assert_eq(str(store.call("get_display_mode")), ProfileSchemaCore.DISPLAY_MODE_WINDOWED)
	assert_eq(int(signals["reset"]), 1)
	assert_eq(int(signals["closed"]), 1)
	assert_false(page.is_open())
	assert_false(page.is_reset_confirm_visible())
	assert_eq(_focus_owner(), opener)
	assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"))


func test_page_without_profile_store_is_safe_and_copy_is_clean() -> void:
	var page: SgGardenShedPage = PageScript.new(0)
	auto_free(page)
	# Not added to the tree: no ProfileStore is reachable and calls stay safe.
	assert_null(page.call("_store_node"))
	page.sync_from_profile()
	page.open_page()
	assert_true(page.is_open())
	page.close_page()
	assert_false(page.is_open())
	_assert_new_copy_keys()
	for value: String in NEW_COPY.values():
		var lowered: String = value.to_lower()
		assert_false(lowered.contains("wrong"), value)
		assert_false(lowered.contains("error"), value)
		assert_false(lowered.contains("fail"), value)
		assert_false(lowered.contains("!"), value)
		for jargon: String in ["boolean", "logic gate", "state machine", "tick rate"]:
			assert_false(lowered.contains(jargon), value)


func _page(display_supported_override: int = -1) -> SgGardenShedPage:
	var page: SgGardenShedPage = PageScript.new(display_supported_override)
	add_child_auto_free(page)
	return page


func _make_opener() -> Button:
	var opener := Button.new()
	opener.name = "FocusOpener"
	opener.text = "Open"
	opener.position = Vector2(4.0, 4.0)
	opener.custom_minimum_size = Vector2(64.0, 44.0)
	add_child_auto_free(opener)
	return opener


func _watch(page: SgGardenShedPage) -> Dictionary:
	var signals: Dictionary = {"resume": 0, "back": 0, "reset": 0, "closed": 0}
	page.resume_requested.connect(func() -> void: signals["resume"] = int(signals["resume"]) + 1)
	page.back_requested.connect(func() -> void: signals["back"] = int(signals["back"]) + 1)
	page.reset_confirmed.connect(func() -> void: signals["reset"] = int(signals["reset"]) + 1)
	page.closed.connect(func() -> void: signals["closed"] = int(signals["closed"]) + 1)
	return signals


func _node(root: Node, node_name: String) -> Node:
	var found: Node = root.find_child(node_name, true, false)
	assert_not_null(found, "node not found: " + node_name)
	return found


func _focused_chain_names(page: Node, start_name: String) -> Array[String]:
	var names: Array[String] = []
	var start: Control = _node(page, start_name) as Control
	var current: Control = start
	for _index: int in range(32):
		names.append(str(current.name))
		if current.focus_next.is_empty():
			break
		var next_node: Node = current.get_node_or_null(current.focus_next)
		if next_node == null:
			break
		current = next_node as Control
		if current == start:
			break
	return names


func _assert_within_safe_area(rect: Rect2) -> void:
	assert_gte(rect.position.x, float(SgGardenShedPage.SAFE_MARGIN))
	assert_gte(rect.position.y, float(SgGardenShedPage.SAFE_MARGIN))
	assert_lte(rect.end.x, SgGardenShedPage.VIEW_SIZE.x - float(SgGardenShedPage.SAFE_MARGIN))
	assert_lte(rect.end.y, SgGardenShedPage.VIEW_SIZE.y - float(SgGardenShedPage.SAFE_MARGIN))


func _assert_new_copy_keys() -> void:
	assert_true(not TranslationServer.get_locale().is_empty())
	for key: String in NEW_COPY:
		var expected: String = str(NEW_COPY[key])
		assert_eq(tr(key), expected, key)
		assert_eq(TranslationServer.translate(StringName(key)), expected, key)
	var csv_text: String = FileAccess.get_file_as_string(CSV_PATH)
	assert_false(csv_text.contains("\r"))
	for line: String in csv_text.split("\n"):
		if line.is_empty():
			continue
		var fields: PackedStringArray = line.split(",", true, 1)
		assert_eq(fields.size(), 2, line)
		assert_false(fields[0].is_empty(), line)
		assert_false(fields[1].is_empty(), line)
	for key: String in [
		"SG_ACTION_RESUME", "SG_ACCESS_TITLE", "SG_ACCESS_REDUCED_MOTION", "SG_ACCESS_SIGNAL_LABELS"
	]:
		assert_true(TranslationServer.translate(StringName(key)) != key, key)


func _press_button(button: Button) -> void:
	if (
		button.is_inside_tree()
		and button.is_visible_in_tree()
		and button.focus_mode != Control.FOCUS_NONE
	):
		button.grab_focus()
	button.pressed.emit()


func _press_control(control: Control) -> void:
	control.call("_gui_input", _mouse_button(MOUSE_BUTTON_LEFT, true, Vector2(8.0, 8.0)))
	control.call("_gui_input", _mouse_button(MOUSE_BUTTON_LEFT, false, Vector2(8.0, 8.0)))


func _press_key(control: Control, keycode: Key) -> void:
	control.call("_gui_input", _key_event(keycode))
	control.call("_gui_input", _key_event(keycode, false))


func _mouse_button(button: MouseButton, pressed: bool, position: Vector2) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	event.position = position
	return event


func _mouse_motion(position: Vector2) -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	return event


func _key_event(keycode: Key, pressed: bool = true, echo: bool = false) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	event.echo = echo
	return event


func _focus_owner() -> Control:
	var viewport: Viewport = get_viewport()
	if viewport == null:
		return null
	return viewport.gui_get_focus_owner()


func _assert_close(actual: float, expected: float) -> void:
	assert_true(absf(actual - expected) < 0.0001, "expected %s got %s" % [expected, actual])


func _store() -> Node:
	return get_node("/root/ProfileStore")


func _cleanup_path(path: String) -> void:
	for candidate: String in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(candidate):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(candidate))


func _new_audio_spy() -> AudioSpy:
	var spy: AudioSpy = AudioSpy.new()
	auto_free(spy)
	return spy


func test_audio_ui_click_on_buttons_and_toggles_but_not_sliders_or_escape() -> void:
	var page: SgGardenShedPage = _page(1)
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	var spy: AudioSpy = _new_audio_spy()
	page.set_audio_director_for_test(spy)
	_press_button(_node(page, "ResumeButton") as Button)
	assert_eq(spy.cues, ["ui_click"])
	spy.cues.clear()
	_press_button(_node(page, "BackButton") as Button)
	assert_eq(spy.cues, ["ui_click"])
	spy.cues.clear()
	_press_button(_node(page, "ResetProgressButton") as Button)
	assert_eq(spy.cues, ["ui_click"])
	assert_true(page.is_reset_confirm_visible())
	spy.cues.clear()
	_press_button(_node(page, "ResetCancelButton") as Button)
	assert_eq(spy.cues, ["ui_click"])
	assert_false(page.is_reset_confirm_visible())
	spy.cues.clear()
	_press_button(_node(page, "ResetProgressButton") as Button)
	spy.cues.clear()
	_press_button(_node(page, "ResetConfirmButton") as Button)
	assert_eq(spy.cues, ["ui_click"])
	assert_false(page.is_open())
	page.open_page()
	await wait_process_frame()
	spy.cues.clear()
	for toggle_name: String in [
		"MuteToggle", "ReducedMotionToggle", "SignalLabelsToggle", "DisplayModeToggle"
	]:
		var toggle: Control = _node(page, toggle_name) as Control
		var clicks_before: int = spy.count("ui_click")
		_press_control(toggle)
		assert_eq(spy.count("ui_click"), clicks_before + 1, toggle_name)
		toggle.call("set_on", not bool(toggle.get("is_on")), false)
		assert_eq(spy.count("ui_click"), clicks_before + 1, toggle_name)
	var mute_toggle: Control = _node(page, "MuteToggle") as Control
	var key_clicks_before: int = spy.count("ui_click")
	_press_key(mute_toggle, KEY_SPACE)
	assert_eq(spy.count("ui_click"), key_clicks_before + 1)
	spy.cues.clear()
	var master_slider: Control = _node(page, "MasterSlider") as Control
	var sfx_slider: Control = _node(page, "SfxSlider") as Control
	var slider_width: float = master_slider.size.x
	var click_position := Vector2(10.0 + (slider_width - 20.0) * 0.5, master_slider.size.y * 0.5)
	master_slider.call("_gui_input", _mouse_button(MOUSE_BUTTON_LEFT, true, click_position))
	master_slider.call("_gui_input", _mouse_motion(click_position))
	master_slider.call("_gui_input", _mouse_button(MOUSE_BUTTON_LEFT, false, click_position))
	_press_key(master_slider, KEY_LEFT)
	_press_key(sfx_slider, KEY_DOWN)
	master_slider.call("set_value", 0.4)
	assert_empty(spy.cues)
	page.open_reset_confirm()
	spy.cues.clear()
	page._unhandled_key_input(_key_event(KEY_ESCAPE))
	assert_false(page.is_reset_confirm_visible())
	assert_empty(spy.cues)
	page._unhandled_key_input(_key_event(KEY_ESCAPE))
	assert_empty(spy.cues)
	page.confirm_reset()
	assert_empty(spy.cues)


class AudioSpy:
	extends Node

	var cues: Array[String] = []

	func play_cue(cue: String) -> bool:
		cues.append(cue)
		return true

	func count(cue: String) -> int:
		var total: int = 0
		for entry: String in cues:
			if entry == cue:
				total += 1
		return total
