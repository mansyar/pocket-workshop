# gdlint: disable=max-public-methods,max-returns,max-file-lines
class_name SgPlayScene
extends Control

## Single-screen Signal Garden play scene (Phase 3). All game rules live in SgPlayController;
## this script only binds controls, timers, focus order, and keyboard accelerators.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const SgBoardViewScript := preload("res://games/signal_garden/ui/board_view.gd")
const SgGardenShedPageScript := preload("res://games/signal_garden/ui/garden_shed_page.gd")
const SgPostcardsPageScript := preload("res://games/signal_garden/ui/postcards_page.gd")

const VIEW_SIZE: Vector2 = Vector2(640.0, 360.0)
const SAFE_MARGIN: int = 16
const BOARD_VIEW_SIZE: Vector2 = Vector2(208.0, 208.0)
const TIMER_WAIT: float = 0.25

const ART_SG: String = "res://assets/art/sg/"
const ART_UI: String = "res://assets/art/ui/"
const FALLBACK_HINT_ICON_PATH: String = ART_UI + "ui_icon_hint.png"

const TILE_ICON_NAMES: Dictionary = {
	Sg.TileType.STRAIGHT: "straight",
	Sg.TileType.ELBOW: "elbow",
	Sg.TileType.SPLITTER: "splitter",
	Sg.TileType.BRIDGE: "bridge",
	Sg.TileType.VALVE: "valve",
	Sg.TileType.DELAY: "delay",
	Sg.TileType.FILTER: "filter",
	Sg.TileType.GATE: "gate",
}

const TILE_LABEL_KEYS: Dictionary = {
	Sg.TileType.STRAIGHT: SgPlayControllerScript.KEY_TILE_STRAIGHT,
	Sg.TileType.ELBOW: SgPlayControllerScript.KEY_TILE_ELBOW,
	Sg.TileType.SPLITTER: SgPlayControllerScript.KEY_TILE_SPLITTER,
	Sg.TileType.BRIDGE: SgPlayControllerScript.KEY_TILE_BRIDGE,
	Sg.TileType.VALVE: SgPlayControllerScript.KEY_TILE_VALVE,
	Sg.TileType.DELAY: SgPlayControllerScript.KEY_TILE_DELAY,
	Sg.TileType.FILTER: SgPlayControllerScript.KEY_TILE_FILTER,
	Sg.TileType.GATE: SgPlayControllerScript.KEY_TILE_GATE,
}

const KEY_CONSTRAINT_KEEP_CLOSED: String = "SG_CONSTRAINT_KEEP_CLOSED"
const KEY_CONSTRAINT_MAX_TILES: String = "SG_CONSTRAINT_MAX_TILES"
const KEY_NAV_GARDEN_SHED: String = "SG_NAV_GARDEN_SHED"
const KEY_NAV_POSTCARDS: String = "SG_NAV_POSTCARDS"
const KEY_ACTION_POSTCARDS: String = "SG_ACTION_POSTCARDS"
const KEY_ACTION_CLEAR: String = "SG_ACTION_CLEAR"
const KEY_ACTION_PREVIOUS_SEED: String = "SG_ACTION_PREVIOUS_SEED"
const KEY_ACTION_NEXT_SEED: String = "SG_ACTION_NEXT_SEED"

var controller: SgPlayController = null

var _cards_content: Control
var _board_view: SgBoardView
var _nav_row: HBoxContainer
var _active_tab_marker: ColorRect
var _cards_tab: Button
var _sandbox_tab: Button
var _garden_shed_button: Button
var _postcards_button: Button
var _prev_button: Button
var _next_button: Button
var _prev_seed_button: Button
var _next_seed_button: Button
var _rotate_button: Button
var _remove_button: Button
var _hint_button: Button
var _reset_button: Button
var _header_panel: PanelContainer
var _constraint_row: HBoxContainer
var _title_label: Label
var _goal_label: Label
var _progress_label: Label
var _constraint_keep_icon: TextureRect
var _constraint_keep_label: Label
var _constraint_max_icon: TextureRect
var _constraint_max_label: Label
var _tray_panel: PanelContainer
var _tray_row: HBoxContainer
var _grow_button: Button
var _undo_button: Button
var _context_button: Button
var _status_label: Label
var _tick_label: Label
var _selection_label: Label
var _completion_panel: PanelContainer
var _completion_title: Label
var _completion_note: Label
var _completion_postcard_saved: Label
var _completion_postcards_button: Button
var _next_card_button: Button
var _status_row: HBoxContainer
var _side_info: VBoxContainer
var _seed_overlay: Control
var _seed_panel: PanelContainer
var _seed_title: Label
var _hint_pictogram: TextureRect
var _hint_icon_label: Label
var _hint_text_label: Label
var _seed_close_button: Button
var _error_overlay: Control
var _error_panel: PanelContainer
var _error_message_label: Label
var _error_queue_status_label: Label
var _error_detail_label: Label
var _error_previous_button: Button
var _error_next_button: Button
var _error_continue_button: Button
var _playback_timer: Timer
var _garden_shed_page: SgGardenShedPage = null
var _postcards_page: SgPostcardsPage = null
var _shed_resume_was_playing: bool = false
var _profile_restored: bool = false
var _profile_restoring: bool = false
var _store_settings_connected: bool = false
var _seed_focus_before: Control = null
var _error_focus_before: Control = null
var _completion_focus_before: Control = null
var _audio_override: Node = null
var _pulse_hum_active: bool = false

var _tray_signature: String = ""
var _tray_buttons: Dictionary = {}
var _interface_built: bool = false


func _init() -> void:
	custom_minimum_size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_interface()


func _ready() -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	_wire_focus_neighbors()
	_connect_store_settings()
	if controller == null:
		initialize_for_paths(SgPlayControllerScript.discover_card_paths())
	else:
		_connect_controller_signals()
		_restore_profile_position_once()
		_sync_accessibility_settings()
		refresh_view()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back_request()


func _exit_tree() -> void:
	_disconnect_store_settings()
	if _playback_timer != null:
		_playback_timer.stop()
	_set_pulse_hum_state(false, true)


func initialize_for_paths(card_paths: Array) -> void:
	_ensure_interface()
	if _playback_timer != null:
		_playback_timer.stop()
	_set_pulse_hum_state(false, true)
	_disconnect_controller_signals()
	controller = SgPlayControllerScript.new(card_paths, Callable(), not card_paths.is_empty())
	_connect_controller_signals()
	_profile_restored = false
	_tray_signature = ""
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)
	_sync_accessibility_settings()
	_restore_profile_position_once()
	refresh_view()


func _connect_controller_signals() -> void:
	if controller == null:
		return
	if not controller.card_completed.is_connected(_on_controller_card_completed):
		controller.card_completed.connect(_on_controller_card_completed)
	if not controller.card_changed.is_connected(_on_controller_card_changed):
		controller.card_changed.connect(_on_controller_card_changed)
	if not controller.tab_changed.is_connected(_on_controller_tab_changed):
		controller.tab_changed.connect(_on_controller_tab_changed)
	if not controller.sandbox_changed.is_connected(_on_controller_sandbox_changed):
		controller.sandbox_changed.connect(_on_controller_sandbox_changed)


func _disconnect_controller_signals() -> void:
	if controller == null:
		return
	if controller.card_completed.is_connected(_on_controller_card_completed):
		controller.card_completed.disconnect(_on_controller_card_completed)
	if controller.card_changed.is_connected(_on_controller_card_changed):
		controller.card_changed.disconnect(_on_controller_card_changed)
	if controller.tab_changed.is_connected(_on_controller_tab_changed):
		controller.tab_changed.disconnect(_on_controller_tab_changed)
	if controller.sandbox_changed.is_connected(_on_controller_sandbox_changed):
		controller.sandbox_changed.disconnect(_on_controller_sandbox_changed)


func _on_controller_card_completed(card_id: String, postcard_id: String) -> void:
	var store: Node = _store_node()
	var newly_completed: bool = true
	if store != null:
		var completed: Array = store.get_completed_cards()
		newly_completed = not completed.has(card_id)
		store.record_card_complete(card_id, postcard_id)
	if newly_completed:
		play_audio_cue("card_complete")


func _on_controller_card_changed(_card_id: String) -> void:
	_persist_last_active()


func _on_controller_tab_changed(_tab: int) -> void:
	_persist_last_active()


func _on_controller_sandbox_changed(seed: String, layout: Dictionary) -> void:
	if _profile_restoring:
		return
	var store: Node = _store_node()
	if store == null:
		return
	store.set_sandbox_layout(seed, layout.get("tiles", []))


func _restore_profile_position_once() -> void:
	if controller == null or _profile_restored:
		return
	var store: Node = _store_node()
	if store == null:
		return
	_profile_restored = true
	_profile_restoring = true
	var mode: String = str(store.get_last_mode())
	var card_id: String = str(store.get_last_card_id())
	controller.load_sandbox_layout(str(store.get_sandbox_seed()), store.get_sandbox_tiles())
	var index: int = controller.card_index_by_id(card_id)
	if index < 0 and controller.has_valid_cards():
		index = 0
	if index >= 0:
		controller.select_card(index)
	if mode == "sandbox":
		controller.select_tab(SgPlayControllerScript.Tab.SANDBOX)
	_profile_restoring = false
	_persist_last_active()


func _connect_store_settings() -> void:
	if _store_settings_connected:
		return
	var store: Node = _store_node()
	if store == null or not store.has_signal(&"settings_changed"):
		return
	if not store.is_connected(&"settings_changed", _on_store_settings_changed):
		store.connect(&"settings_changed", _on_store_settings_changed)
	_store_settings_connected = true


func _disconnect_store_settings() -> void:
	if not _store_settings_connected:
		return
	var store: Node = _store_node()
	if store != null and store.has_signal(&"settings_changed"):
		if store.is_connected(&"settings_changed", _on_store_settings_changed):
			store.disconnect(&"settings_changed", _on_store_settings_changed)
	_store_settings_connected = false


func _on_store_settings_changed() -> void:
	_sync_accessibility_settings()
	if controller != null:
		refresh_view()


func _sync_accessibility_settings() -> void:
	if controller == null:
		return
	var store: Node = _store_node()
	if store == null:
		return
	controller.set_reduced_motion(bool(store.is_reduced_motion()))
	controller.set_signal_labels(bool(store.is_signal_labels_enabled()))
	if _board_view != null:
		_board_view.set_reduced_motion(controller.should_reduce_motion())
		_board_view.set_signal_labels(controller.should_show_signal_labels())


func _persist_last_active() -> void:
	if _profile_restoring:
		return
	var store: Node = _store_node()
	if store == null or controller == null:
		return
	var mode: String = "sandbox" if controller.is_sandbox_tab() else "cards"
	var card: SgCardDefinition.CardDefinition = controller.current_card()
	var card_id: String = card.id if card != null else ""
	if card_id == "" and controller.is_sandbox_tab():
		card_id = str(store.get_last_card_id())
	store.set_last_active(mode, card_id)


func _store_node() -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/ProfileStore")


# ---------------------------------------------------------------------------
# Pure external asset mapping helpers
# ---------------------------------------------------------------------------


static func tile_icon_path(tile_type: int) -> String:
	var tile_name: String = String(TILE_ICON_NAMES.get(tile_type, ""))
	if tile_name == "":
		return ""
	return ART_SG + "sg_tile_" + tile_name + ".png"


static func hint_icon_path(icon_name: String) -> String:
	if icon_name.begins_with("hint."):
		var tile_name: String = icon_name.substr(5)
		if TILE_ICON_NAMES.values().has(tile_name):
			return ART_SG + "sg_tile_" + tile_name + ".png"
	return FALLBACK_HINT_ICON_PATH


static func tile_label_key(tile_type: int) -> String:
	return String(TILE_LABEL_KEYS.get(tile_type, ""))


# ---------------------------------------------------------------------------
# Interface construction
# ---------------------------------------------------------------------------


func _ensure_interface() -> void:
	if not _interface_built:
		_build_interface()


func _build_interface() -> void:
	if _interface_built:
		return
	_interface_built = true

	var background: ColorRect = ColorRect.new()
	background.name = "Background"
	background.color = WarmGardenPalette.CREAM_SHADOW
	background.position = Vector2.ZERO
	background.size = VIEW_SIZE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	_cards_content = Control.new()
	_cards_content.name = "CardsContent"
	_cards_content.position = Vector2.ZERO
	_cards_content.size = VIEW_SIZE
	_cards_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cards_content)

	_build_board_area()
	_build_header_panel()
	_build_tray_panel()
	_build_action_row()
	_build_status_row()
	_build_completion_panel()
	_build_nav_row()
	_build_seed_overlay()
	_build_error_overlay()
	_build_overlay_pages()

	_playback_timer = Timer.new()
	_playback_timer.name = "PlaybackTimer"
	_playback_timer.wait_time = TIMER_WAIT
	_playback_timer.one_shot = false
	_playback_timer.autostart = false
	add_child(_playback_timer)
	_playback_timer.timeout.connect(_on_playback_timer_timeout)

	_wire_button_signals()
	_apply_static_copy()


func _build_overlay_pages() -> void:
	_garden_shed_page = SgGardenShedPageScript.new()
	_garden_shed_page.name = "GardenShedPage"
	add_child(_garden_shed_page)
	_garden_shed_page.resume_requested.connect(_on_shed_resume_requested)
	_garden_shed_page.back_requested.connect(_on_shed_back_requested)
	_garden_shed_page.reset_confirmed.connect(_on_reset_confirmed)
	_postcards_page = SgPostcardsPageScript.new()
	_postcards_page.name = "PostcardsPage"
	add_child(_postcards_page)
	_postcards_page.back_requested.connect(_on_postcards_back_requested)


func _build_board_area() -> void:
	_board_view = SgBoardViewScript.new()
	_board_view.name = "BoardView"
	_board_view.position = Vector2(16, 16)
	_board_view.size = BOARD_VIEW_SIZE
	_cards_content.add_child(_board_view)
	_board_view.cell_clicked.connect(_on_board_cell_clicked)

	var row_one: HBoxContainer = HBoxContainer.new()
	row_one.name = "BoardActionRow1"
	row_one.position = Vector2(16, 232)
	row_one.size = Vector2(224, 54)
	row_one.add_theme_constant_override("separation", 4)
	_cards_content.add_child(row_one)
	_rotate_button = _make_button("RotateButton", "IconButton", "", ART_UI + "ui_icon_rotate.png")
	_remove_button = _make_button("RemoveButton", "IconButton", "", ART_UI + "ui_icon_remove.png")
	row_one.add_child(_rotate_button)
	row_one.add_child(_remove_button)

	var row_two: HBoxContainer = HBoxContainer.new()
	row_two.name = "BoardActionRow2"
	row_two.position = Vector2(16, 288)
	row_two.size = Vector2(224, 54)
	row_two.add_theme_constant_override("separation", 4)
	_cards_content.add_child(row_two)
	_hint_button = _make_button("HintButton", "IconButton", "", ART_UI + "ui_icon_hint.png")
	_reset_button = _make_button("ResetButton", "IconButton", "")
	row_two.add_child(_hint_button)
	row_two.add_child(_reset_button)


func _build_header_panel() -> void:
	_header_panel = PanelContainer.new()
	_header_panel.name = "HeaderPanel"
	_header_panel.theme_type_variation = "HeaderPanel"
	_header_panel.position = Vector2(248, 72)
	_header_panel.size = Vector2(376, 104)
	_cards_content.add_child(_header_panel)

	var content: VBoxContainer = VBoxContainer.new()
	content.name = "HeaderContent"
	content.add_theme_constant_override("separation", 0)
	_header_panel.add_child(content)

	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.name = "HeaderTopRow"
	top_row.add_theme_constant_override("separation", 4)
	content.add_child(top_row)
	_title_label = _make_label("TitleLabel", "HeadingLabel")
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.clip_text = true
	top_row.add_child(_title_label)
	_progress_label = _make_label("ProgressLabel", "SubtleLabel")
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_row.add_child(_progress_label)
	_prev_seed_button = _make_button(
		"PreviousSeedButton", "IconButton", "", ART_UI + "ui_icon_prev.png"
	)
	_prev_seed_button.visible = false
	_prev_seed_button.disabled = true
	top_row.add_child(_prev_seed_button)
	_next_seed_button = _make_button(
		"NextSeedButton", "IconButton", "", ART_UI + "ui_icon_next.png"
	)
	_next_seed_button.visible = false
	_next_seed_button.disabled = true
	top_row.add_child(_next_seed_button)

	_goal_label = _make_label("GoalLabel", "BodyLabel")
	_goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_goal_label.custom_minimum_size = Vector2(340, 40)
	_goal_label.max_lines_visible = 2
	content.add_child(_goal_label)

	_constraint_row = HBoxContainer.new()
	_constraint_row.name = "ConstraintRow"
	_constraint_row.custom_minimum_size = Vector2(0, 20)
	_constraint_row.add_theme_constant_override("separation", 4)
	content.add_child(_constraint_row)
	_constraint_keep_icon = _make_icon("ConstraintKeepIcon", ART_UI + "ui_icon_lock.png")
	_constraint_row.add_child(_constraint_keep_icon)
	_constraint_keep_label = _make_label("ConstraintKeepLabel", "SubtleLabel")
	_constraint_row.add_child(_constraint_keep_label)
	var spacer: Control = Control.new()
	spacer.name = "ConstraintSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_constraint_row.add_child(spacer)
	_constraint_max_icon = _make_icon("ConstraintMaxIcon", ART_UI + "ui_icon_cards.png")
	_constraint_row.add_child(_constraint_max_icon)
	_constraint_max_label = _make_label("ConstraintMaxLabel", "SubtleLabel")
	_constraint_row.add_child(_constraint_max_label)


func _build_tray_panel() -> void:
	_tray_panel = PanelContainer.new()
	_tray_panel.name = "TrayPanel"
	_tray_panel.theme_type_variation = "TrayPanel"
	_tray_panel.position = Vector2(248, 176)
	_tray_panel.size = Vector2(376, 56)
	_cards_content.add_child(_tray_panel)
	_tray_row = HBoxContainer.new()
	_tray_row.name = "TrayRow"
	_tray_row.alignment = BoxContainer.ALIGNMENT_CENTER
	# Zero separation keeps eight 44px slots inside the 360px panel content width.
	_tray_row.add_theme_constant_override("separation", 0)
	_tray_panel.add_child(_tray_row)


func _build_action_row() -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "ActionRow"
	row.position = Vector2(248, 232)
	row.size = Vector2(376, 44)
	row.add_theme_constant_override("separation", 2)
	_cards_content.add_child(row)
	_grow_button = _make_button("GrowButton", "GrowButton", "")
	_grow_button.custom_minimum_size = Vector2(64, 44)
	_undo_button = _make_button("UndoButton", "IconButton", "")
	_undo_button.custom_minimum_size = Vector2(44, 44)
	row.add_child(_grow_button)
	row.add_child(_undo_button)


func _build_status_row() -> void:
	_status_row = HBoxContainer.new()
	_status_row.name = "StatusRow"
	_status_row.position = Vector2(248, 296)
	_status_row.size = Vector2(376, 48)
	_status_row.add_theme_constant_override("separation", 4)
	_cards_content.add_child(_status_row)
	_status_label = _make_label("StatusLabel", "BodyLabel")
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_label.size_flags_vertical = Control.SIZE_FILL
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.custom_minimum_size = Vector2(120, 40)
	_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_label.max_lines_visible = 3
	_status_row.add_child(_status_label)
	_context_button = _make_button("ContextButton", "IconButton", "")
	_context_button.custom_minimum_size = Vector2(44, 44)
	_context_button.clip_text = true
	_context_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_context_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_status_row.add_child(_context_button)
	_side_info = VBoxContainer.new()
	_side_info.name = "SideInfo"
	_side_info.add_theme_constant_override("separation", 0)
	_side_info.size_flags_horizontal = Control.SIZE_SHRINK_END
	_status_row.add_child(_side_info)
	_tick_label = _make_label("TickLabel", "SubtleLabel")
	_tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tick_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_tick_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_tick_label.clip_text = true
	_tick_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_info.add_child(_tick_label)
	_selection_label = _make_label("SelectionLabel", "SubtleLabel")
	_selection_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_selection_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_selection_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_selection_label.clip_text = true
	_selection_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_info.add_child(_selection_label)


func _build_completion_panel() -> void:
	_completion_panel = PanelContainer.new()
	_completion_panel.name = "CompletionPanel"
	_completion_panel.theme_type_variation = "CompletionPanel"
	_completion_panel.position = Vector2(232, 72)
	_completion_panel.size = Vector2(392, 112)
	_completion_panel.focus_mode = Control.FOCUS_ALL
	_completion_panel.visible = false
	_cards_content.add_child(_completion_panel)
	var content: HBoxContainer = HBoxContainer.new()
	content.name = "CompletionContent"
	content.add_theme_constant_override("separation", 2)
	_completion_panel.add_child(content)
	var text_column: VBoxContainer = VBoxContainer.new()
	text_column.name = "CompletionText"
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 0)
	content.add_child(text_column)
	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.name = "CompletionTitleRow"
	title_row.add_theme_constant_override("separation", 4)
	text_column.add_child(title_row)
	_completion_title = _make_label("CompletionTitle", "HeadingLabel")
	_completion_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(_completion_title)
	_completion_postcard_saved = _make_label("CompletionPostcardSavedLabel", "SubtleLabel")
	_completion_postcard_saved.custom_minimum_size = Vector2(84, 0)
	_completion_postcard_saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_completion_postcard_saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_completion_postcard_saved.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(_completion_postcard_saved)
	_completion_note = _make_label("CompletionNote", "BodyLabel")
	_completion_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_completion_note.custom_minimum_size = Vector2(200, 40)
	_completion_note.max_lines_visible = 2
	text_column.add_child(_completion_note)
	var buttons: VBoxContainer = VBoxContainer.new()
	buttons.name = "CompletionButtons"
	buttons.add_theme_constant_override("separation", 2)
	buttons.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.add_child(buttons)
	_completion_postcards_button = _make_button(
		"CompletionPostcardsButton", "SecondaryButton", "", ART_UI + "ui_icon_postcards.png"
	)
	_completion_postcards_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.add_child(_completion_postcards_button)
	_next_card_button = _make_button(
		"CompletionNextCardButton", "PrimaryButton", "", ART_UI + "ui_icon_next.png"
	)
	_next_card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.add_child(_next_card_button)


func _build_nav_row() -> void:
	_nav_row = HBoxContainer.new()
	_nav_row.name = "NavRow"
	_nav_row.position = Vector2(248, 16)
	_nav_row.size = Vector2(376, 54)
	_nav_row.add_theme_constant_override("separation", 0)
	add_child(_nav_row)
	_cards_tab = _make_button("CardsTab", "TabButton", "", ART_UI + "ui_icon_cards.png")
	_cards_tab.toggle_mode = true
	_cards_tab.custom_minimum_size = Vector2(44, 44)
	_cards_tab.add_theme_constant_override("h_separation", 0)
	_cards_tab.add_theme_constant_override("icon_max_width", 14)
	_sandbox_tab = _make_button("SandboxTab", "TabButton", "", ART_UI + "ui_icon_sandbox.png")
	_sandbox_tab.toggle_mode = true
	_sandbox_tab.custom_minimum_size = Vector2(44, 44)
	_sandbox_tab.add_theme_constant_override("h_separation", 0)
	_sandbox_tab.add_theme_constant_override("icon_max_width", 14)
	_nav_row.add_child(_cards_tab)
	_nav_row.add_child(_sandbox_tab)
	_garden_shed_button = _make_button(
		"GardenShedButton", "IconButton", "", ART_UI + "ui_icon_garden_shed.png"
	)
	_garden_shed_button.custom_minimum_size = Vector2(44, 44)
	_postcards_button = _make_button(
		"PostcardsButton", "IconButton", "", ART_UI + "ui_icon_postcards.png"
	)
	_postcards_button.custom_minimum_size = Vector2(44, 44)
	_nav_row.add_child(_garden_shed_button)
	_nav_row.add_child(_postcards_button)
	var spacer: Control = Control.new()
	spacer.name = "NavSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nav_row.add_child(spacer)
	_prev_button = _make_button("PreviousCardButton", "IconButton", "", ART_UI + "ui_icon_prev.png")
	_prev_button.custom_minimum_size = Vector2(44, 44)
	_next_button = _make_button("NextCardButton", "IconButton", "", ART_UI + "ui_icon_next.png")
	_next_button.custom_minimum_size = Vector2(44, 44)
	_nav_row.add_child(_prev_button)
	_nav_row.add_child(_next_button)

	_active_tab_marker = ColorRect.new()
	_active_tab_marker.name = "ActiveTabMarker"
	_active_tab_marker.color = WarmGardenPalette.GOLD_LIGHT
	_active_tab_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_tab_marker.position = Vector2(254, 66)
	_active_tab_marker.size = Vector2(96, 4)
	add_child(_active_tab_marker)
	_cards_tab.item_rect_changed.connect(_position_active_tab_marker)
	_sandbox_tab.item_rect_changed.connect(_position_active_tab_marker)


func _build_seed_overlay() -> void:
	_seed_overlay = Control.new()
	_seed_overlay.name = "SeedNoteOverlay"
	_seed_overlay.position = Vector2.ZERO
	_seed_overlay.size = VIEW_SIZE
	_seed_overlay.visible = false
	_seed_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_seed_overlay)
	var dim: ColorRect = ColorRect.new()
	dim.name = "SeedDim"
	dim.color = Color(WarmGardenPalette.INK, 0.45)
	dim.position = Vector2.ZERO
	dim.size = VIEW_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_seed_overlay.add_child(dim)
	_seed_panel = PanelContainer.new()
	_seed_panel.name = "SeedNotePanel"
	_seed_panel.theme_type_variation = "SeedNotePanel"
	_seed_panel.position = Vector2(144, 56)
	_seed_panel.size = Vector2(352, 248)
	_seed_overlay.add_child(_seed_panel)
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "SeedContent"
	content.add_theme_constant_override("separation", 6)
	_seed_panel.add_child(content)
	_seed_title = _make_label("SeedTitle", "HeadingLabel")
	content.add_child(_seed_title)
	var body_row: HBoxContainer = HBoxContainer.new()
	body_row.name = "SeedBodyRow"
	body_row.add_theme_constant_override("separation", 8)
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(body_row)
	_hint_pictogram = TextureRect.new()
	_hint_pictogram.name = "HintPictogram"
	_hint_pictogram.custom_minimum_size = Vector2(48, 48)
	_hint_pictogram.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hint_pictogram.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	body_row.add_child(_hint_pictogram)
	var text_column: VBoxContainer = VBoxContainer.new()
	text_column.name = "SeedTextColumn"
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 4)
	body_row.add_child(text_column)
	_hint_icon_label = _make_label("HintIconLabel", "SubtleLabel")
	text_column.add_child(_hint_icon_label)
	_hint_text_label = _make_label("HintTextLabel", "BodyLabel")
	_hint_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_text_label.custom_minimum_size = Vector2(240, 40)
	_hint_text_label.max_lines_visible = 4
	text_column.add_child(_hint_text_label)
	_seed_close_button = _make_button("SeedCloseButton", "SecondaryButton", "")
	_seed_close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	content.add_child(_seed_close_button)


func _build_error_overlay() -> void:
	_error_overlay = Control.new()
	_error_overlay.name = "ErrorOverlay"
	_error_overlay.position = Vector2.ZERO
	_error_overlay.size = VIEW_SIZE
	_error_overlay.visible = false
	_error_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_error_overlay)
	var dim: ColorRect = ColorRect.new()
	dim.name = "ErrorDim"
	dim.color = Color(WarmGardenPalette.INK, 0.35)
	dim.position = Vector2.ZERO
	dim.size = VIEW_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_error_overlay.add_child(dim)
	_error_panel = PanelContainer.new()
	_error_panel.name = "ErrorPanel"
	_error_panel.theme_type_variation = "ErrorPanel"
	_error_panel.position = Vector2(120, 104)
	_error_panel.size = Vector2(400, 208)
	_error_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_error_panel.focus_mode = Control.FOCUS_ALL
	_error_overlay.add_child(_error_panel)
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "ErrorContent"
	content.add_theme_constant_override("separation", 4)
	_error_panel.add_child(content)
	_error_message_label = _make_label("ErrorMessageLabel", "BodyLabel")
	_error_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error_message_label.custom_minimum_size = Vector2(340, 40)
	_error_message_label.max_lines_visible = 3
	_error_message_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(_error_message_label)
	_error_queue_status_label = _make_label("ErrorQueueStatusLabel", "SubtleLabel")
	_error_queue_status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_error_queue_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_error_queue_status_label.clip_text = true
	_error_queue_status_label.max_lines_visible = 1
	content.add_child(_error_queue_status_label)
	_error_detail_label = _make_label("ErrorDetailLabel", "SubtleLabel")
	_error_detail_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_error_detail_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_error_detail_label.clip_text = true
	_error_detail_label.max_lines_visible = 1
	content.add_child(_error_detail_label)
	var queue_row: HBoxContainer = HBoxContainer.new()
	queue_row.name = "ErrorQueueRow"
	queue_row.add_theme_constant_override("separation", 4)
	content.add_child(queue_row)
	_error_previous_button = _make_button(
		"ErrorPreviousButton", "IconButton", "", ART_UI + "ui_icon_prev.png"
	)
	_error_previous_button.visible = false
	_error_next_button = _make_button(
		"ErrorNextButton", "IconButton", "", ART_UI + "ui_icon_next.png"
	)
	_error_next_button.visible = false
	queue_row.add_child(_error_previous_button)
	queue_row.add_child(_error_next_button)
	var spacer: Control = Control.new()
	spacer.name = "ErrorQueueSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_row.add_child(spacer)
	_error_continue_button = _make_button("ErrorContinueButton", "SecondaryButton", "")
	_error_continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	queue_row.add_child(_error_continue_button)


func _make_label(node_name: String, variation: String) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.theme_type_variation = variation
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_icon(node_name: String, texture_path: String) -> TextureRect:
	var icon: TextureRect = TextureRect.new()
	icon.name = node_name
	icon.custom_minimum_size = Vector2(20, 20)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = _load_texture(texture_path)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _make_button(
	node_name: String, variation: String, text: String, icon_path: String = ""
) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.theme_type_variation = variation
	button.text = text
	if icon_path != "":
		button.icon = _load_texture(icon_path)
	button.custom_minimum_size = Vector2(44, 44)
	button.focus_mode = Control.FOCUS_ALL
	button.tooltip_text = text
	button.pressed.connect(_on_ui_button_pressed)
	return button


## Injects an AudioDirector-compatible node for tests.
func set_audio_director_for_test(director: Node) -> void:
	_audio_override = director
	if _garden_shed_page != null:
		_garden_shed_page.set_audio_director_for_test(director)
	if _postcards_page != null:
		_postcards_page.set_audio_director_for_test(director)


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


func _set_pulse_hum_state(active: bool, force: bool = false) -> void:
	if not force and active == _pulse_hum_active:
		return
	_pulse_hum_active = active
	var director: Node = _audio_director_node()
	if director == null:
		return
	if director.has_method("set_pulse_hum"):
		director.call("set_pulse_hum", active)
	elif active and director.has_method("start_pulse_hum"):
		director.call("start_pulse_hum")
	elif not active and director.has_method("stop_pulse_hum"):
		director.call("stop_pulse_hum")


func _apply_static_copy() -> void:
	_cards_tab.text = tr(SgPlayControllerScript.KEY_TAB_CARDS)
	_sandbox_tab.text = tr(SgPlayControllerScript.KEY_TAB_SANDBOX)
	_garden_shed_button.tooltip_text = tr(KEY_NAV_GARDEN_SHED)
	_postcards_button.tooltip_text = tr(KEY_NAV_POSTCARDS)
	_completion_postcards_button.tooltip_text = tr(KEY_ACTION_POSTCARDS)
	_rotate_button.text = tr(SgPlayControllerScript.KEY_ACTION_ROTATE)
	_rotate_button.tooltip_text = _rotate_button.text
	_remove_button.text = tr(SgPlayControllerScript.KEY_ACTION_REMOVE)
	_remove_button.tooltip_text = _remove_button.text
	_hint_button.text = tr(SgPlayControllerScript.KEY_ACTION_HINT)
	_hint_button.tooltip_text = _hint_button.text
	_reset_button.text = tr(SgPlayControllerScript.KEY_ACTION_RESET)
	_reset_button.tooltip_text = _reset_button.text
	_undo_button.text = tr(SgPlayControllerScript.KEY_ACTION_UNDO)
	_undo_button.tooltip_text = _undo_button.text
	_grow_button.text = tr(SgPlayControllerScript.KEY_ACTION_GROW)
	_grow_button.tooltip_text = _grow_button.text
	_next_card_button.text = tr(SgPlayControllerScript.KEY_ACTION_NEXT_CARD)
	_next_card_button.tooltip_text = _next_card_button.text
	_prev_button.tooltip_text = tr(SgPlayControllerScript.KEY_ACTION_PREVIOUS_CARD)
	_next_button.tooltip_text = tr(SgPlayControllerScript.KEY_ACTION_NEXT_CARD)
	_prev_seed_button.tooltip_text = tr(KEY_ACTION_PREVIOUS_SEED)
	_next_seed_button.tooltip_text = tr(KEY_ACTION_NEXT_SEED)
	_seed_close_button.text = tr(SgPlayControllerScript.KEY_ACTION_CLOSE)
	_seed_close_button.tooltip_text = _seed_close_button.text
	_error_continue_button.text = tr(SgPlayControllerScript.KEY_ACTION_CONTINUE)
	_error_continue_button.tooltip_text = _error_continue_button.text
	_error_previous_button.tooltip_text = tr(SgPlayControllerScript.KEY_ACTION_PREVIOUS_LOAD_ISSUE)
	_error_next_button.tooltip_text = tr(SgPlayControllerScript.KEY_ACTION_NEXT_LOAD_ISSUE)
	_error_queue_status_label.text = tr(SgPlayControllerScript.KEY_LOAD_ERROR_QUEUE_EMPTY)
	_error_queue_status_label.tooltip_text = _error_queue_status_label.text
	_error_detail_label.text = ""
	_constraint_keep_label.text = tr(KEY_CONSTRAINT_KEEP_CLOSED)
	_constraint_max_label.text = tr(KEY_CONSTRAINT_MAX_TILES) % 0


func _wire_button_signals() -> void:
	_cards_tab.pressed.connect(_on_cards_tab_pressed)
	_sandbox_tab.pressed.connect(_on_sandbox_tab_pressed)
	_prev_button.pressed.connect(_on_previous_card_pressed)
	_next_button.pressed.connect(_on_next_card_pressed)
	_prev_seed_button.pressed.connect(_on_previous_seed_pressed)
	_next_seed_button.pressed.connect(_on_next_seed_pressed)
	_rotate_button.pressed.connect(_on_rotate_pressed)
	_remove_button.pressed.connect(_on_remove_pressed)
	_hint_button.pressed.connect(_on_hint_pressed)
	_reset_button.pressed.connect(_on_reset_pressed)
	_grow_button.pressed.connect(_on_grow_pressed)
	_undo_button.pressed.connect(_on_undo_pressed)
	_context_button.pressed.connect(_on_context_pressed)
	_next_card_button.pressed.connect(_on_next_card_pressed)
	_seed_close_button.pressed.connect(_on_hint_pressed)
	_error_previous_button.pressed.connect(_on_previous_load_error_pressed)
	_error_next_button.pressed.connect(_on_next_load_error_pressed)
	_error_continue_button.pressed.connect(_on_continue_pressed)
	_garden_shed_button.pressed.connect(_on_garden_shed_pressed)
	_postcards_button.pressed.connect(_on_postcards_pressed)
	_completion_postcards_button.pressed.connect(_on_completion_postcards_pressed)


# ---------------------------------------------------------------------------
# View refresh
# ---------------------------------------------------------------------------


func refresh_view() -> void:
	_ensure_interface()
	if controller == null:
		return
	var sandbox: bool = controller.is_sandbox_tab()
	var has_board: bool = controller.board() != null
	var has_card: bool = controller.current_card() != null and has_board
	var has_valid: bool = controller.has_valid_cards()
	var active_error: SgPlayController.CardLoadError = controller.active_load_error()
	var error_pending: bool = controller.has_load_errors() and active_error != null
	var error_visible: bool = not sandbox and (error_pending or not has_valid)
	var hint_visible: bool = controller.hint_open() and has_card and not sandbox

	_refresh_tabs(sandbox)
	_refresh_header(sandbox, has_valid)
	_refresh_tray(has_board, sandbox)
	_refresh_board(has_board, sandbox)
	_refresh_actions(has_card, has_board, sandbox, has_valid, error_visible or hint_visible)
	_refresh_status()
	_refresh_completion(sandbox)
	_refresh_seed_overlay(hint_visible)
	_refresh_error_overlay(error_visible, sandbox)
	_refresh_timer(sandbox, hint_visible, error_visible)
	if is_inside_tree():
		_wire_focus_neighbors()


func _refresh_tabs(sandbox: bool) -> void:
	_cards_tab.button_pressed = not sandbox
	_sandbox_tab.button_pressed = sandbox
	_cards_tab.text = tr(SgPlayControllerScript.KEY_TAB_CARDS)
	_sandbox_tab.text = tr(SgPlayControllerScript.KEY_TAB_SANDBOX)
	_cards_tab.icon = _load_texture(ART_UI + "ui_icon_cards.png")
	_sandbox_tab.icon = _load_texture(ART_UI + "ui_icon_sandbox.png")
	_cards_tab.tooltip_text = tr(SgPlayControllerScript.KEY_TAB_CARDS)
	_sandbox_tab.tooltip_text = tr(SgPlayControllerScript.KEY_TAB_SANDBOX)
	_active_tab_marker.visible = true
	_position_active_tab_marker()
	_position_active_tab_marker.call_deferred()


func _position_active_tab_marker() -> void:
	if _active_tab_marker == null or _cards_tab == null or _sandbox_tab == null or _nav_row == null:
		return
	var active: Button = _sandbox_tab if _sandbox_tab.button_pressed else _cards_tab
	var marker_x: float = _nav_row.position.x + active.position.x + 6.0
	_active_tab_marker.position = Vector2(marker_x, 66.0)
	_active_tab_marker.size = Vector2(maxf(44.0, active.size.x - 12.0), 4.0)


func _refresh_header(sandbox: bool, has_valid: bool) -> void:
	var card: SgCardDefinition.CardDefinition = controller.current_card()
	if sandbox:
		_title_label.text = tr(controller.sandbox_title_key())
		_goal_label.text = tr(controller.sandbox_note_key())
		_progress_label.text = ""
	elif card != null:
		_title_label.text = tr(card.title_key)
		_goal_label.text = tr(card.goal_key)
		if controller.card_count() > 0:
			_progress_label.text = (
				tr(SgPlayControllerScript.KEY_LABEL_CARD_PROGRESS)
				% [
					controller.current_card_index() + 1,
					controller.card_count(),
				]
			)
		else:
			_progress_label.text = ""
	else:
		_title_label.text = ""
		_goal_label.text = ""
		_progress_label.text = ""
	_title_label.tooltip_text = _title_label.text
	_goal_label.tooltip_text = _goal_label.text
	_progress_label.visible = not sandbox
	var show_keep: bool = not sandbox and card != null and not card.keep_closed.is_empty()
	_constraint_keep_icon.visible = show_keep
	_constraint_keep_label.visible = show_keep
	_constraint_keep_label.text = tr(KEY_CONSTRAINT_KEEP_CLOSED)
	var show_max: bool = not sandbox and card != null and card.has_max_tiles
	_constraint_max_icon.visible = show_max
	_constraint_max_label.visible = show_max
	_constraint_row.visible = show_keep or show_max
	_constraint_max_label.text = (
		tr(KEY_CONSTRAINT_MAX_TILES) % (card.max_tiles if card != null else 0)
	)
	_prev_seed_button.visible = sandbox
	_next_seed_button.visible = sandbox
	_prev_seed_button.disabled = not sandbox
	_next_seed_button.disabled = not sandbox
	_prev_seed_button.tooltip_text = tr(KEY_ACTION_PREVIOUS_SEED)
	_next_seed_button.tooltip_text = tr(KEY_ACTION_NEXT_SEED)
	_prev_button.visible = not sandbox
	_next_button.visible = not sandbox
	_prev_button.disabled = not has_valid or sandbox
	_next_button.disabled = not has_valid or sandbox


func _refresh_tray(has_board: bool, sandbox: bool) -> void:
	var tiles: Array[int] = []
	if has_board:
		tiles = controller.tray_tiles()
	var seed_part: String = controller.sandbox_seed() if sandbox else ""
	var signature: String = (
		"%d|%s|%s|%s"
		% [
			controller.current_card_index(),
			str(tiles),
			str(sandbox),
			seed_part,
		]
	)
	if signature != _tray_signature:
		_tray_signature = signature
		_rebuild_tray(tiles)
	for tile_type: int in tiles:
		if not _tray_buttons.has(tile_type):
			continue
		var button: Button = _tray_buttons[tile_type]
		var selected: bool = controller.is_tray_tile_selected(tile_type)
		button.button_pressed = selected
		button.disabled = not controller.can_edit()
		var label: String = tr(SgPlayController.tile_label_key(tile_type))
		button.tooltip_text = label
		button.set_meta("selected", selected)
		button.set_meta("tile_type", tile_type)


func _rebuild_tray(tiles: Array[int]) -> void:
	for child: Node in _tray_row.get_children():
		_tray_row.remove_child(child)
		child.queue_free()
	_tray_buttons.clear()
	for tile_type: int in tiles:
		var button: Button = Button.new()
		button.name = "TraySlot_%d" % tile_type
		button.theme_type_variation = "SlotButton"
		button.custom_minimum_size = Vector2(44, 44)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_ALL
		button.icon = _make_slot_icon(tile_type)
		button.pressed.connect(_on_ui_button_pressed)
		button.pressed.connect(_on_tray_tile_pressed.bind(tile_type))
		_tray_row.add_child(button)
		_tray_buttons[tile_type] = button


func _make_slot_icon(tile_type: int) -> Texture2D:
	var path: String = tile_icon_path(tile_type)
	var texture: Texture2D = _load_texture(path)
	if texture == null:
		return null
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(0, 0, 32, 32)
	atlas.set_meta("source_path", path)
	return atlas


func _refresh_board(has_board: bool, _sandbox: bool) -> void:
	_board_view.set_board(controller.board() if has_board else null)
	var board_selected: bool = (
		controller.has_selection()
		and controller.selection_kind() == SgPlayControllerScript.SelectionKind.BOARD
	)
	_board_view.set_selection(controller.selected_cell(), board_selected)
	var tray_selected: int = Sg.NO_TILE_TYPE
	if controller.selection_kind() == SgPlayControllerScript.SelectionKind.TRAY:
		tray_selected = controller.selected_tray_tile()
	_board_view.set_tray_tile(tray_selected)
	_board_view.set_editing_enabled(controller.can_edit())
	_board_view.set_reduced_motion(controller.should_reduce_motion())
	_board_view.set_signal_labels(controller.should_show_signal_labels())


func _refresh_actions(
	has_card: bool, has_board: bool, sandbox: bool, has_valid: bool, blocked: bool
) -> void:
	_grow_button.text = tr(controller.grow_action_label_key())
	_grow_button.tooltip_text = _grow_button.text
	_grow_button.disabled = (
		not has_board or blocked or (not sandbox and (not has_valid or not has_card))
	)
	_undo_button.disabled = not controller.can_undo() or not has_board
	_rotate_button.disabled = not controller.can_rotate_selected()
	_remove_button.disabled = not controller.can_remove_selected()
	_hint_button.visible = not sandbox
	_hint_button.disabled = not controller.hint_available()
	_reset_button.disabled = not has_board
	_hint_button.text = tr(SgPlayControllerScript.KEY_ACTION_HINT)
	_hint_button.tooltip_text = _hint_button.text
	if sandbox:
		_reset_button.text = tr(KEY_ACTION_CLEAR)
	else:
		_reset_button.text = tr(SgPlayControllerScript.KEY_ACTION_RESET)
	_reset_button.tooltip_text = _reset_button.text
	_rotate_button.text = tr(SgPlayControllerScript.KEY_ACTION_ROTATE)
	_rotate_button.tooltip_text = _rotate_button.text
	_remove_button.text = tr(SgPlayControllerScript.KEY_ACTION_REMOVE)
	_remove_button.tooltip_text = _remove_button.text
	_undo_button.text = tr(SgPlayControllerScript.KEY_ACTION_UNDO)
	_undo_button.tooltip_text = _undo_button.text
	var show_valve: bool = controller.can_toggle_valve_selected()
	var show_filter: bool = controller.can_switch_filter_selected()
	_context_button.visible = show_valve or show_filter
	if show_valve:
		_context_button.text = tr(controller.valve_action_label_key())
		_context_button.icon = null
		_context_button.set_meta("context_kind", "valve")
	elif show_filter:
		_context_button.text = tr(SgPlayControllerScript.KEY_ACTION_SWITCH_FILTER)
		var channel_icon: String = (
			ART_UI + "ui_icon_light.png"
			if controller.filter_channel_label_key() == SgPlayControllerScript.KEY_CHANNEL_WATER
			else ART_UI + "ui_icon_water.png"
		)
		_context_button.icon = _load_texture(channel_icon)
		_context_button.set_meta("context_kind", "filter")
	else:
		_context_button.set_meta("context_kind", "")
		_context_button.icon = null
	_context_button.tooltip_text = _context_button.text


func _refresh_status() -> void:
	var key: String = controller.status_key()
	if key == "":
		key = SgPlayControllerScript.KEY_STATUS_READY
	var text: String = tr(key)
	var result: SgPlayController.ActionResult = controller.last_result()
	if result != null and result.message_key != "" and not controller.is_playing():
		if (
			not result.ok
			or result.code == SgPlayControllerScript.ResultCode.RESET_UNCHANGED
			or result.code == SgPlayControllerScript.ResultCode.CLEAR_UNCHANGED
		):
			text = tr(result.message_key)
	apply_status_text(text)
	_tick_label.text = tr(SgPlayControllerScript.KEY_LABEL_TICK) % controller.current_tick()
	var selection_text: String = ""
	if controller.selection_kind() == SgPlayControllerScript.SelectionKind.TRAY:
		selection_text = tr(SgPlayController.tile_label_key(controller.selected_tray_tile()))
	elif controller.selection_kind() == SgPlayControllerScript.SelectionKind.BOARD:
		var board: BoardState = controller.board()
		if board != null and board.has_tile(controller.selected_cell()):
			var tile: Sg.TileState = board.get_tile(controller.selected_cell())
			if tile != null:
				selection_text = tr(SgPlayController.tile_label_key(tile.tile_type))
	_selection_label.text = selection_text
	_selection_label.tooltip_text = selection_text
	_status_label.tooltip_text = status_text_full()
	_layout_status_row()


func apply_status_text(new_text: String) -> void:
	if _status_label == null:
		return
	_status_label.text = new_text
	_layout_status_row()


func _layout_status_row() -> void:
	if _status_row == null or _status_label == null:
		return
	var row_width: float = 376.0
	var max_height: float = 64.0
	var min_height: float = 48.0
	var gap: float = 4.0
	var context_visible: bool = _context_button != null and _context_button.visible
	var context_min: float = 44.0 if context_visible else 0.0
	var side_min: float = 44.0
	var separations: float = (gap if context_visible else 0.0) + gap
	var status_font: Font = _status_label.get_theme_font("font")
	var status_font_size: int = _status_label.get_theme_font_size("font_size")
	var context_min_for_width: float = context_min
	var max_status_width: float = row_width - separations - context_min_for_width - side_min
	var min_status_width: float = 120.0
	var three_line_height: float = (
		status_font
		. get_multiline_string_size("A\nB\nC", HORIZONTAL_ALIGNMENT_LEFT, -1.0, status_font_size)
		. y
	)
	var desired_status_width: float = min_status_width
	var fits_three_lines: bool = false
	var candidate: float = min_status_width
	while candidate <= max_status_width:
		var candidate_height: float = (
			status_font
			. get_multiline_string_size(
				_status_label.text, HORIZONTAL_ALIGNMENT_LEFT, candidate, status_font_size
			)
			. y
		)
		if candidate_height <= three_line_height + 0.5:
			desired_status_width = candidate
			fits_three_lines = true
			break
		candidate += 4.0
	if fits_three_lines:
		_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_status_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		_status_label.clip_text = false
		_status_label.max_lines_visible = 3
	else:
		# When full copy cannot fit in three lines beside the controls, trim the single line
		# within the safe area; the complete status remains available via tooltip.
		_status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_status_label.clip_text = true
		_status_label.max_lines_visible = 1
	var context_desired: float = context_min
	if context_visible:
		var context_font: Font = _context_button.get_theme_font("font")
		var context_font_size: int = _context_button.get_theme_font_size("font_size")
		var context_text_width: float = (
			context_font
			. get_string_size(
				_context_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, context_font_size
			)
			. x
		)
		var style: StyleBox = _context_button.get_theme_stylebox("normal")
		var margins: float = style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT)
		var icon_width: float = 0.0
		if _context_button.icon != null:
			icon_width = 24.0 + float(_context_button.get_theme_constant("h_separation"))
		context_desired = clampf(
			ceilf(context_text_width + icon_width + margins), context_min, 160.0
		)
	var side_desired: float = side_min
	if _side_info != null:
		var side_font: Font = _side_info.get_theme_font("font")
		var side_font_size: int = _side_info.get_theme_font_size("font_size")
		var tick_width: float = (
			side_font
			. get_string_size(_tick_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, side_font_size)
			. x
		)
		var selection_width: float = (
			side_font
			. get_string_size(
				_selection_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, side_font_size
			)
			. x
		)
		side_desired = clampf(ceilf(maxf(tick_width, selection_width)), side_min, 96.0)
	var remaining_for_context_and_side: float = row_width - separations - desired_status_width
	if context_desired + side_desired > remaining_for_context_and_side:
		context_desired = maxf(
			context_min,
			context_desired - (context_desired + side_desired - remaining_for_context_and_side)
		)
	if context_desired + side_desired > remaining_for_context_and_side:
		side_desired = maxf(
			side_min,
			side_desired - (context_desired + side_desired - remaining_for_context_and_side)
		)
	var status_width: float = row_width - separations - context_desired - side_desired
	_status_label.custom_minimum_size = Vector2(status_width, 40.0)
	if context_visible:
		_context_button.custom_minimum_size = Vector2(context_desired, 44.0)
	if _side_info != null:
		_side_info.custom_minimum_size = Vector2(side_desired, 40.0)
	var measured: Vector2 = status_font.get_multiline_string_size(
		_status_label.text, HORIZONTAL_ALIGNMENT_LEFT, status_width, status_font_size
	)
	var raw_height: float = ceilf(measured.y) + 4.0
	var snapped_height: float = ceilf(raw_height / 8.0) * 8.0
	var height: float = clampf(snapped_height, min_height, max_height)
	if not fits_three_lines:
		height = min_height
	_status_row.position = Vector2(248.0, 344.0 - height)
	_status_row.size = Vector2(row_width, height)
	_status_row.notification(Container.NOTIFICATION_SORT_CHILDREN)


func status_text_full() -> String:
	var key: String = controller.status_key() if controller != null else ""
	if key == "":
		key = SgPlayControllerScript.KEY_STATUS_READY
	var text: String = tr(key)
	if controller == null:
		return text
	var result: SgPlayController.ActionResult = controller.last_result()
	if result != null and result.message_key != "" and not controller.is_playing():
		if (
			not result.ok
			or result.code == SgPlayControllerScript.ResultCode.RESET_UNCHANGED
			or result.code == SgPlayControllerScript.ResultCode.CLEAR_UNCHANGED
		):
			text = tr(result.message_key)
	return text


func _refresh_completion(sandbox: bool) -> void:
	var visible_now: bool = controller.completion_visible() and not sandbox
	var was_visible: bool = _completion_panel.visible
	_completion_panel.visible = visible_now
	if visible_now:
		_completion_title.text = tr(controller.completion_title_key())
		_completion_note.text = tr(controller.completion_note_key())
		_completion_postcard_saved.text = tr(controller.completion_postcard_saved_key())
		_completion_postcards_button.tooltip_text = tr(KEY_ACTION_POSTCARDS)
		_next_card_button.text = tr(SgPlayControllerScript.KEY_ACTION_NEXT_CARD)
		_next_card_button.tooltip_text = _next_card_button.text
		_next_card_button.disabled = not controller.has_valid_cards()
		_header_panel.visible = false
		if not was_visible and is_inside_tree():
			_completion_focus_before = _capture_focus_owner()
			_focus_completion_default()
		return
	_header_panel.visible = true
	if was_visible:
		var target: Control = _completion_focus_before
		_completion_focus_before = null
		_restore_focus_if_possible(target)


func _focus_completion_default() -> void:
	if _next_card_button != null and _is_focusable(_next_card_button):
		_next_card_button.grab_focus()
		return
	if _completion_postcards_button != null and _is_focusable(_completion_postcards_button):
		_completion_postcards_button.grab_focus()
		return
	if _completion_panel != null and _is_focusable(_completion_panel):
		_completion_panel.grab_focus()


func _refresh_seed_overlay(visible_now: bool) -> void:
	var was_visible: bool = _seed_overlay.visible
	_seed_overlay.visible = visible_now
	if not visible_now:
		if was_visible:
			var target: Control = _seed_focus_before
			_seed_focus_before = null
			_restore_focus_if_possible(target)
		return
	_seed_title.text = tr(controller.hint_title_key())
	_hint_text_label.text = tr(controller.hint_text_key())
	_hint_text_label.tooltip_text = _hint_text_label.text
	_hint_icon_label.text = tr(controller.hint_icon_label_key())
	_hint_pictogram.texture = _load_texture(hint_icon_path(controller.hint_icon()))
	_seed_close_button.text = tr(SgPlayControllerScript.KEY_ACTION_CLOSE)
	_seed_close_button.tooltip_text = _seed_close_button.text
	if not was_visible and is_inside_tree():
		_seed_focus_before = _capture_focus_owner()
		if _seed_close_button.is_visible_in_tree():
			_seed_close_button.grab_focus()


func _refresh_error_overlay(visible_now: bool, _sandbox: bool) -> void:
	var was_visible: bool = _error_overlay.visible
	_error_overlay.visible = visible_now
	_error_continue_button.disabled = not controller.has_valid_cards()
	_refresh_error_queue_controls()
	if not visible_now:
		if was_visible:
			var target: Control = _error_focus_before
			_error_focus_before = null
			_restore_focus_if_possible(target)
		return
	var key: String = controller.load_error_message_key()
	if key == "":
		key = SgPlayControllerScript.KEY_LOAD_ERROR_NO_CARDS
	var message: String = tr(key)
	if key == SgPlayControllerScript.KEY_LOAD_ERROR_MULTIPLE:
		message = message % controller.load_errors().size()
	_error_message_label.text = message
	_error_message_label.tooltip_text = _error_message_label.text
	_error_continue_button.text = tr(SgPlayControllerScript.KEY_ACTION_CONTINUE)
	_error_continue_button.tooltip_text = _error_continue_button.text
	if not was_visible and is_inside_tree():
		_error_focus_before = _capture_focus_owner()
		_focus_error_overlay_default()


func _refresh_error_queue_controls() -> void:
	if (
		_error_queue_status_label == null
		or _error_detail_label == null
		or _error_previous_button == null
		or _error_next_button == null
		or controller == null
	):
		return
	var count: int = controller.load_error_count()
	var active_error: SgPlayController.CardLoadError = controller.active_load_error()
	if count <= 0 or active_error == null:
		_error_queue_status_label.text = tr(controller.load_error_queue_empty_key())
		_error_queue_status_label.tooltip_text = _error_queue_status_label.text
		_error_detail_label.text = ""
		_error_detail_label.tooltip_text = ""
		_error_previous_button.visible = false
		_error_next_button.visible = false
		_error_previous_button.disabled = true
		_error_next_button.disabled = true
		return
	_error_queue_status_label.text = (
		tr(SgPlayControllerScript.KEY_LOAD_ERROR_QUEUE_POSITION)
		% [
			controller.active_load_error_position(),
			count,
		]
	)
	_error_queue_status_label.tooltip_text = _error_queue_status_label.text
	_error_detail_label.text = (
		tr(SgPlayControllerScript.KEY_LOAD_ERROR_QUEUE_ITEM)
		% [active_error.path.get_file(), tr(active_error.error_key)]
	)
	_error_detail_label.tooltip_text = _error_detail_label.text
	var has_multiple: bool = count > 1
	_error_previous_button.visible = has_multiple
	_error_next_button.visible = has_multiple
	_error_previous_button.disabled = not has_multiple
	_error_next_button.disabled = not has_multiple


func _focus_error_overlay_default() -> void:
	if _error_continue_button.is_visible_in_tree() and not _error_continue_button.disabled:
		_error_continue_button.grab_focus()
		return
	if _error_panel != null and _error_panel.is_visible_in_tree():
		_error_panel.grab_focus()


func _on_previous_load_error_pressed() -> void:
	if controller == null:
		return
	if controller.previous_load_error():
		refresh_view()


func _on_next_load_error_pressed() -> void:
	if controller == null:
		return
	if controller.next_load_error():
		refresh_view()


func _capture_focus_owner() -> Control:
	if not is_inside_tree():
		return null
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused == null or focused == self:
		return null
	return focused


func _restore_focus_if_possible(target: Control) -> void:
	if target != null and is_instance_valid(target):
		if target.is_inside_tree() and target.is_visible_in_tree():
			if target.focus_mode != Control.FOCUS_NONE:
				target.grab_focus()
				return
	_focus_default_control()


func _focus_default_control() -> void:
	if not is_inside_tree():
		return
	var chain: Array[Control] = _focus_chain()
	for control: Control in chain:
		if _is_focusable(control):
			control.grab_focus()
			return
	if _cards_tab != null and _is_focusable(_cards_tab):
		_cards_tab.grab_focus()


func _refresh_timer(_sandbox: bool, hint_visible: bool, error_visible: bool) -> void:
	if _playback_timer == null:
		return
	var should_run: bool = (
		controller.is_playing()
		and not hint_visible
		and not error_visible
		and not _is_any_page_open()
	)
	if should_run:
		if _playback_timer.is_stopped():
			_playback_timer.start(TIMER_WAIT)
	else:
		if not _playback_timer.is_stopped():
			_playback_timer.stop()
	_board_view.set_animation_paused(controller.is_paused())
	_set_pulse_hum_state(should_run)


# ---------------------------------------------------------------------------
# Focus order and keyboard accelerators
# ---------------------------------------------------------------------------


func _all_focus_controls() -> Array[Control]:
	var controls: Array[Control] = [
		_cards_tab,
		_sandbox_tab,
		_prev_button,
		_next_button,
		_prev_seed_button,
		_next_seed_button,
		_rotate_button,
		_remove_button,
		_hint_button,
		_reset_button,
		_grow_button,
		_undo_button,
		_context_button,
		_next_card_button,
		_completion_postcards_button,
		_garden_shed_button,
		_postcards_button,
		_seed_close_button,
		_error_previous_button,
		_error_next_button,
		_error_continue_button,
	]
	for tile_type: int in _tray_buttons.keys():
		var button: Button = _tray_buttons[tile_type]
		if is_instance_valid(button):
			controls.append(button)
	return controls


func _is_focusable(control: Control) -> bool:
	if control == null or not is_instance_valid(control):
		return false
	if not control.is_visible_in_tree():
		return false
	if control.focus_mode == Control.FOCUS_NONE:
		return false
	var button: BaseButton = control as BaseButton
	if button != null and button.disabled:
		return false
	return true


func _focus_chain() -> Array[Control]:
	if _is_any_page_open():
		return []
	var candidates: Array[Control] = []
	if _error_overlay != null and _error_overlay.visible:
		candidates = [
			_error_previous_button,
			_error_next_button,
			_error_continue_button,
		]
	elif _seed_overlay != null and _seed_overlay.visible:
		candidates = [_seed_close_button]
	elif controller != null and controller.is_sandbox_tab():
		candidates = [
			_cards_tab,
			_sandbox_tab,
			_garden_shed_button,
			_postcards_button,
			_prev_seed_button,
			_next_seed_button,
		]
		for tile_type: int in _tray_buttons.keys():
			var button: Button = _tray_buttons[tile_type]
			if is_instance_valid(button):
				candidates.append(button)
		(
			candidates
			. append_array(
				[
					_rotate_button,
					_remove_button,
					_reset_button,
					_grow_button,
					_undo_button,
					_context_button,
				]
			)
		)
	else:
		candidates = [
			_cards_tab,
			_sandbox_tab,
			_garden_shed_button,
			_postcards_button,
			_prev_button,
			_next_button,
			_rotate_button,
			_remove_button,
			_hint_button,
			_reset_button,
			_grow_button,
			_undo_button,
			_context_button,
			_next_card_button,
			_completion_postcards_button,
		]
		for tile_type: int in _tray_buttons.keys():
			var button: Button = _tray_buttons[tile_type]
			if is_instance_valid(button):
				candidates.append(button)
	var chain: Array[Control] = []
	for control: Control in candidates:
		if _is_focusable(control):
			chain.append(control)
	if (
		chain.is_empty()
		and _error_overlay != null
		and _error_overlay.visible
		and _error_panel != null
		and _is_focusable(_error_panel)
	):
		chain.append(_error_panel)
	return chain


func _wire_focus_neighbors() -> void:
	if not is_inside_tree():
		return
	for control: Control in _all_focus_controls():
		if not is_instance_valid(control):
			continue
		control.focus_next = NodePath("")
		control.focus_previous = NodePath("")
		control.focus_neighbor_right = NodePath("")
		control.focus_neighbor_left = NodePath("")
		control.focus_neighbor_bottom = NodePath("")
		control.focus_neighbor_top = NodePath("")
	var chain: Array[Control] = _focus_chain()
	var count: int = chain.size()
	if count == 0:
		return
	for index: int in range(count):
		var node: Control = chain[index]
		if not is_instance_valid(node):
			continue
		var next_node: Control = chain[(index + 1) % count]
		var prev_node: Control = chain[(index - 1 + count) % count]
		node.focus_next = node.get_path_to(next_node)
		node.focus_previous = node.get_path_to(prev_node)
		node.focus_neighbor_right = node.get_path_to(next_node)
		node.focus_neighbor_left = node.get_path_to(prev_node)
		node.focus_neighbor_bottom = node.get_path_to(next_node)
		node.focus_neighbor_top = node.get_path_to(prev_node)


func _unhandled_key_input(event: InputEvent) -> void:
	if controller == null:
		return
	if _is_any_page_open():
		return
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_ESCAPE:
		handle_back_request()
		if get_viewport() != null:
			get_viewport().set_input_as_handled()
		return
	if _error_overlay != null and _error_overlay.visible:
		return
	var action: int = controller.map_shortcut(
		key.keycode, key.ctrl_pressed, key.shift_pressed, key.alt_pressed
	)
	if action == SgPlayControllerScript.ShortcutAction.NONE:
		return
	if controller.is_sandbox_tab():
		return
	if controller.hint_open() and action != SgPlayControllerScript.ShortcutAction.HINT:
		return
	if get_viewport() != null:
		get_viewport().set_input_as_handled()
	_handle_shortcut_action(
		action, key.keycode, key.ctrl_pressed, key.shift_pressed, key.alt_pressed
	)


func _handle_shortcut_action(
	action: int,
	keycode: int = 0,
	ctrl_pressed: bool = false,
	shift_pressed: bool = false,
	alt_pressed: bool = false
) -> void:
	var was_status: int = controller.playback_status()
	var result: SgPlayController.ActionResult
	if keycode != 0:
		result = controller.dispatch_shortcut(keycode, ctrl_pressed, shift_pressed, alt_pressed)
	else:
		result = controller.dispatch_shortcut_action(action)
	if action == SgPlayControllerScript.ShortcutAction.GROW:
		_after_grow_action(was_status, result)
	elif action == SgPlayControllerScript.ShortcutAction.UNDO:
		_after_undo_action(result)
	elif action == SgPlayControllerScript.ShortcutAction.HINT:
		_after_hint_action(result)
	else:
		refresh_view()


func _dispatch_keyboard_shortcut_for_test(
	keycode: int, ctrl_pressed: bool = false, shift_pressed: bool = false, alt_pressed: bool = false
) -> void:
	if controller == null:
		return
	if _is_any_page_open():
		return
	if keycode == KEY_ESCAPE:
		handle_back_request()
		return
	if _error_overlay != null and _error_overlay.visible:
		return
	var action: int = controller.map_shortcut(keycode, ctrl_pressed, shift_pressed, alt_pressed)
	if action == SgPlayControllerScript.ShortcutAction.NONE:
		return
	if controller.is_sandbox_tab():
		return
	if controller.hint_open() and action != SgPlayControllerScript.ShortcutAction.HINT:
		return
	_handle_shortcut_action(action, keycode, ctrl_pressed, shift_pressed, alt_pressed)


# ---------------------------------------------------------------------------
# Control handlers
# ---------------------------------------------------------------------------


func _after_grow_action(previous_status: int, result: SgPlayController.ActionResult) -> void:
	if controller == null:
		return
	if not result.ok:
		play_audio_cue("invalid")
		board_view_nudge(Vector2i(-1, -1))
		refresh_view()
		return
	if previous_status == SgPlayControllerScript.PlaybackStatus.PLAYING:
		_board_view.set_animation_paused(true)
		if _playback_timer != null:
			_playback_timer.stop()
		refresh_view()
		return
	if previous_status == SgPlayControllerScript.PlaybackStatus.PAUSED:
		_board_view.set_animation_paused(false)
		refresh_view()
		return
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)
	if controller.is_completed():
		_board_view.apply_run_result(controller.run_result())
	else:
		_board_view.set_board(controller.board())
	refresh_view()


func _after_undo_action(result: SgPlayController.ActionResult) -> void:
	if _playback_timer != null:
		_playback_timer.stop()
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)
	if controller != null and not result.ok:
		play_audio_cue("invalid")
		board_view_nudge(Vector2i(-1, -1))
	refresh_view()


func _after_hint_action(result: SgPlayController.ActionResult) -> void:
	if controller == null or not result.ok:
		refresh_view()
		return
	if controller.hint_open() and not controller.is_playing():
		if _playback_timer != null:
			_playback_timer.stop()
		_board_view.set_animation_paused(true)
	refresh_view()


func board_view_nudge(cell: Vector2i) -> void:
	if _board_view != null:
		_board_view.play_invalid_nudge(cell)


func _on_grow_pressed() -> void:
	if controller == null:
		return
	var previous_status: int = controller.playback_status()
	var result: SgPlayController.ActionResult = controller.grow()
	_after_grow_action(previous_status, result)


func _on_undo_pressed() -> void:
	if controller == null:
		return
	var result: SgPlayController.ActionResult = controller.undo()
	_after_undo_action(result)


func _on_reset_pressed() -> void:
	if controller == null:
		return
	if _playback_timer != null:
		_playback_timer.stop()
	var result: SgPlayController.ActionResult
	if controller.is_sandbox_tab():
		result = controller.clear_sandbox()
	else:
		result = controller.reset_board()
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)
	if not result.ok:
		play_audio_cue("invalid")
		board_view_nudge(Vector2i(-1, -1))
	refresh_view()


func _on_hint_pressed() -> void:
	if controller == null:
		return
	var result: SgPlayController.ActionResult = controller.toggle_hint()
	_after_hint_action(result)


func _on_previous_card_pressed() -> void:
	if controller == null:
		return
	if _playback_timer != null:
		_playback_timer.stop()
	var result: SgPlayController.ActionResult = controller.previous_card()
	_after_card_nav(result)


func _on_next_card_pressed() -> void:
	if controller == null:
		return
	if _playback_timer != null:
		_playback_timer.stop()
	var result: SgPlayController.ActionResult = controller.next_card()
	_after_card_nav(result)


func _after_card_nav(result: SgPlayController.ActionResult) -> void:
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)
	if not result.ok:
		play_audio_cue("invalid")
		board_view_nudge(Vector2i(-1, -1))
	refresh_view()


func _on_previous_seed_pressed() -> void:
	if controller == null:
		return
	_prepare_for_seed_switch()
	var result: SgPlayController.ActionResult = controller.previous_sandbox_seed()
	if not result.ok:
		play_audio_cue("invalid")
		board_view_nudge(Vector2i(-1, -1))
	refresh_view()


func _on_next_seed_pressed() -> void:
	if controller == null:
		return
	_prepare_for_seed_switch()
	var result: SgPlayController.ActionResult = controller.next_sandbox_seed()
	if not result.ok:
		play_audio_cue("invalid")
		board_view_nudge(Vector2i(-1, -1))
	refresh_view()


func _prepare_for_seed_switch() -> void:
	if _playback_timer != null:
		_playback_timer.stop()
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)


func _on_cards_tab_pressed() -> void:
	if controller == null:
		return
	if _playback_timer != null:
		_playback_timer.stop()
	var was_active_run: bool = controller.is_playing() or controller.is_paused()
	var was_sandbox: bool = controller.is_sandbox_tab()
	controller.select_tab(SgPlayControllerScript.Tab.CARDS)
	if controller.is_playing() or controller.is_paused():
		controller.stop_playback()
	if was_active_run or was_sandbox:
		_board_view.clear_transient()
		_board_view.set_animation_paused(false)
	refresh_view()


func _on_sandbox_tab_pressed() -> void:
	if controller == null:
		return
	if _playback_timer != null:
		_playback_timer.stop()
	controller.select_tab(SgPlayControllerScript.Tab.SANDBOX)
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)
	refresh_view()


func _on_tray_tile_pressed(tile_type: int) -> void:
	if controller == null:
		return
	var result: SgPlayController.ActionResult = controller.select_tray_tile(tile_type)
	if not result.ok:
		play_audio_cue("invalid")
		board_view_nudge(Vector2i(-1, -1))
	refresh_view()


func _on_board_cell_clicked(cell: Vector2i) -> void:
	if controller == null:
		return
	var board: BoardState = controller.board()
	var placing_from_tray: bool = (
		controller.selection_kind() == SgPlayControllerScript.SelectionKind.TRAY
	)
	var had_tile: bool = board != null and board.has_tile(cell)
	var result: SgPlayController.ActionResult = controller.tap_cell(cell)
	if result.ok:
		if placing_from_tray and not had_tile and board != null and board.has_tile(cell):
			play_audio_cue("place")
		_board_view.clear_nudge()
		if controller.playback_status() == SgPlayControllerScript.PlaybackStatus.IDLE:
			_board_view.clear_transient()
	else:
		play_audio_cue("invalid")
		_board_view.play_invalid_nudge(cell)
	refresh_view()


func _on_rotate_pressed() -> void:
	_apply_board_action("rotate")


func _on_remove_pressed() -> void:
	_apply_board_action("remove")


func _on_context_pressed() -> void:
	if controller == null:
		return
	if controller.can_toggle_valve_selected():
		_apply_board_action("valve")
	elif controller.can_switch_filter_selected():
		_apply_board_action("filter")


func _apply_board_action(kind: String) -> void:
	if controller == null:
		return
	var cell: Vector2i = controller.selected_cell()
	var result: SgPlayController.ActionResult
	match kind:
		"rotate":
			result = controller.rotate_selected_tile()
		"remove":
			result = controller.remove_selected_tile()
		"valve":
			result = controller.toggle_selected_valve()
		"filter":
			result = controller.switch_selected_filter()
		_:
			return
	if result.ok:
		if kind == "rotate":
			play_audio_cue("rotate")
		elif kind == "valve" or kind == "filter":
			play_audio_cue("valve_toggle")
		_board_view.clear_transient()
		_board_view.clear_nudge()
	else:
		play_audio_cue("invalid")
		_board_view.play_invalid_nudge(cell)
	refresh_view()


func _on_continue_pressed() -> void:
	if controller == null:
		return
	if _playback_timer != null:
		_playback_timer.stop()
	var result: SgPlayController.ActionResult
	if controller.current_card() == null:
		result = controller.select_first_valid_card()
	else:
		result = controller.select_next_valid_card()
	if result.ok:
		_board_view.clear_transient()
		_board_view.set_animation_paused(false)
	else:
		play_audio_cue("invalid")
	refresh_view()


func _is_any_page_open() -> bool:
	if _garden_shed_page != null and _garden_shed_page.is_open():
		return true
	if _postcards_page != null and _postcards_page.is_open():
		return true
	return false


func _open_garden_shed() -> void:
	if controller == null or _garden_shed_page == null:
		return
	if _garden_shed_page.is_open() or _postcards_page.is_open():
		return
	_shed_resume_was_playing = controller.is_playing()
	if _shed_resume_was_playing:
		controller.grow()
	if _playback_timer != null:
		_playback_timer.stop()
	_garden_shed_page.open_page()
	refresh_view()


func _on_garden_shed_pressed() -> void:
	_open_garden_shed()


func _on_postcards_pressed() -> void:
	_open_postcards()


func _on_completion_postcards_pressed() -> void:
	_open_postcards()


func _open_postcards() -> void:
	if _postcards_page == null:
		return
	if _postcards_page.is_open() or _is_any_page_open():
		return
	_postcards_page.open_page()
	refresh_view()


func _on_shed_resume_requested() -> void:
	var should_resume: bool = _shed_resume_was_playing
	_shed_resume_was_playing = false
	if _garden_shed_page != null:
		_garden_shed_page.close_page()
	if should_resume and controller != null and controller.is_paused():
		controller.grow()
		if _board_view != null:
			_board_view.set_animation_paused(false)
	refresh_view()
	_ensure_visible_focus_after_reset()


func _on_shed_back_requested() -> void:
	_shed_resume_was_playing = false
	if _garden_shed_page != null:
		_garden_shed_page.close_page()
	refresh_view()
	_ensure_visible_focus_after_reset()


func _on_postcards_back_requested() -> void:
	refresh_view()
	_ensure_visible_focus_after_reset()


func _on_reset_confirmed() -> void:
	_shed_resume_was_playing = false
	if _postcards_page != null and _postcards_page.is_open():
		_postcards_page.close_page()
	if _garden_shed_page != null and _garden_shed_page.is_open():
		_garden_shed_page.close_page()
	if controller != null:
		if controller.hint_open():
			controller.toggle_hint()
		if controller.is_playing() or controller.is_paused():
			controller.stop_playback()
		_profile_restoring = true
		controller.load_sandbox_layout(SgSandboxPresets.DEFAULT_SEED, [])
		_profile_restoring = false
		controller.select_tab(SgPlayControllerScript.Tab.CARDS)
		if controller.has_valid_cards():
			controller.select_card(0)
		else:
			controller.stop_playback()
	if _playback_timer != null:
		_playback_timer.stop()
	_board_view.clear_transient()
	_board_view.set_animation_paused(false)
	refresh_view()
	_ensure_visible_focus_after_reset()


func _ensure_visible_focus_after_reset() -> void:
	if not is_inside_tree() or get_viewport() == null:
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused != null and is_instance_valid(focused) and focused.is_visible_in_tree():
		return
	if _cards_tab != null and _cards_tab.is_visible_in_tree():
		_cards_tab.grab_focus()


func handle_back_request() -> void:
	if _postcards_page != null and _postcards_page.is_open():
		_postcards_page.request_back()
		return
	if _garden_shed_page != null and _garden_shed_page.is_open():
		if _garden_shed_page.is_reset_confirm_visible():
			_garden_shed_page.cancel_reset()
		else:
			_on_shed_back_requested()
		return
	if controller != null and controller.hint_open():
		_on_hint_pressed()
		return
	if _error_overlay != null and _error_overlay.visible:
		if not _error_continue_button.disabled:
			_on_continue_pressed()
			return
	_open_garden_shed()


func _on_playback_timer_timeout() -> void:
	if controller == null:
		if _playback_timer != null:
			_playback_timer.stop()
		return
	if (
		controller.hint_open()
		or not controller.is_playing()
		or _is_any_page_open()
		or (_error_overlay != null and _error_overlay.visible)
	):
		if _playback_timer != null:
			_playback_timer.stop()
		refresh_view()
		return
	var result: SgPlayController.ActionResult = controller.advance_playback_tick()
	if not result.ok:
		if _playback_timer != null:
			_playback_timer.stop()
		refresh_view()
		return
	var tick_events: Array[SgSimulation.TraceEvent] = controller.current_tick_events()
	_board_view.apply_tick_events(tick_events)
	if _tick_has_bloom(tick_events):
		play_audio_cue("bloom")
	if controller.is_completed():
		_board_view.apply_run_result(controller.run_result())
		if _playback_timer != null:
			_playback_timer.stop()
	refresh_view()


func _tick_has_bloom(events: Array[SgSimulation.TraceEvent]) -> bool:
	for event: SgSimulation.TraceEvent in events:
		if event != null and event.type == SgSimulation.EVENT_FLOWER_BLOOM:
			return true
	return false


# ---------------------------------------------------------------------------
# Utilities
# ---------------------------------------------------------------------------


func _load_texture(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	var resource: Resource = load(path)
	return resource as Texture2D


func get_tray_buttons() -> Dictionary:
	return _tray_buttons.duplicate()
