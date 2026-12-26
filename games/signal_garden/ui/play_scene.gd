class_name SgPlayScene
extends Control

## Single-screen Signal Garden play scene (Phase 3). All game rules live in SgPlayController;
## this script only binds controls, timers, focus order, and keyboard accelerators.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const SgBoardViewScript := preload("res://games/signal_garden/ui/board_view.gd")
const SgGardenShedPageScript := preload("res://games/signal_garden/ui/garden_shed_page.gd")
const SgPostcardsPageScript := preload("res://games/signal_garden/ui/postcards_page.gd")
const SceneBuilder := preload("res://games/signal_garden/ui/play_scene_builder.gd")
const SceneRefresh := preload("res://games/signal_garden/ui/play_scene_refresh.gd")
const SceneFocus := preload("res://games/signal_garden/ui/play_scene_focus.gd")
const SceneHandlers := preload("res://games/signal_garden/ui/play_scene_handlers.gd")
const SceneLifecycle := preload("res://games/signal_garden/ui/play_scene_state.gd")
const SceneAudio := preload("res://games/signal_garden/ui/play_scene_audio.gd")

const VIEW_SIZE: Vector2 = Vector2(640.0, 360.0)
const SAFE_MARGIN: int = 16
const HERO_GARDEN_RECT: Rect2 = Rect2(16.0, 16.0, 312.0, 328.0)
const WORKBENCH_RECT: Rect2 = Rect2(336.0, 16.0, 288.0, 328.0)
const BOARD_VIEW_RECT: Rect2 = Rect2(24.0, 60.0, 296.0, 264.0)
const BOARD_VIEW_SIZE: Vector2 = Vector2(296.0, 264.0)
const SEED_NOTE_RECT: Rect2 = Rect2(160.0, 92.0, 320.0, 176.0)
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
var _hero_garden: Control
var _workbench: Control
var _board_header: Control
var _board_view: SgBoardView
var _nav_row: HBoxContainer
var _cards_tab: Button
var _sandbox_tab: Button
var _garden_shed_button: Button
var _postcards_button: Button
var _prev_button: Button
var _next_button: Button
var _prev_seed_button: Button
var _next_seed_button: Button
var _context_row: HBoxContainer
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
var _tray_center: CenterContainer
var _tray_row: GridContainer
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
var _side_info: HBoxContainer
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
	SceneLifecycle._connect_controller_signals(self)


func _disconnect_controller_signals() -> void:
	SceneLifecycle._disconnect_controller_signals(self)


func _on_controller_card_completed(card_id: String, postcard_id: String) -> void:
	SceneLifecycle._on_controller_card_completed(self, card_id, postcard_id)


func _on_controller_card_changed(_card_id: String) -> void:
	SceneLifecycle._on_controller_card_changed(self, _card_id)


func _on_controller_tab_changed(_tab: int) -> void:
	SceneLifecycle._on_controller_tab_changed(self, _tab)


func _on_controller_sandbox_changed(seed: String, layout: Dictionary) -> void:
	SceneLifecycle._on_controller_sandbox_changed(self, seed, layout)


func _restore_profile_position_once() -> void:
	SceneLifecycle._restore_profile_position_once(self)


func _connect_store_settings() -> void:
	SceneLifecycle._connect_store_settings(self)


func _disconnect_store_settings() -> void:
	SceneLifecycle._disconnect_store_settings(self)


func _on_store_settings_changed() -> void:
	SceneLifecycle._on_store_settings_changed(self)


func _sync_accessibility_settings() -> void:
	SceneLifecycle._sync_accessibility_settings(self)


func _persist_last_active() -> void:
	SceneLifecycle._persist_last_active(self)


func _store_node() -> Node:
	return SceneLifecycle._store_node(self)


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
	SceneBuilder._build_interface(self)


func _build_overlay_pages() -> void:
	SceneBuilder._build_overlay_pages(self)


func _build_board_area() -> void:
	SceneBuilder._build_board_area(self)


func _build_context_row() -> void:
	SceneBuilder._build_context_row(self)


func _build_header_panel() -> void:
	SceneBuilder._build_header_panel(self)


func _build_tray_panel() -> void:
	SceneBuilder._build_tray_panel(self)


func _build_action_row() -> void:
	SceneBuilder._build_action_row(self)


func _build_status_row() -> void:
	SceneBuilder._build_status_row(self)


func _build_completion_panel() -> void:
	SceneBuilder._build_completion_panel(self)


func _build_nav_row() -> void:
	SceneBuilder._build_nav_row(self)


func _build_seed_overlay() -> void:
	SceneBuilder._build_seed_overlay(self)


func _build_error_overlay() -> void:
	SceneBuilder._build_error_overlay(self)


func _make_label(node_name: String, variation: String) -> Label:
	return SceneBuilder._make_label(node_name, variation)


func _make_icon(
	node_name: String, texture_path: String, icon_size: Vector2 = Vector2(20, 20)
) -> TextureRect:
	return SceneBuilder._make_icon(self, node_name, texture_path, icon_size)


func _make_button(
	node_name: String,
	variation: String,
	text: String,
	icon_path: String = "",
	connect_ui_click: bool = true
) -> Button:
	return SceneBuilder._make_button(self, node_name, variation, text, icon_path, connect_ui_click)


## Injects an AudioDirector-compatible node for tests.
func set_audio_director_for_test(director: Node) -> void:
	SceneAudio.set_audio_director_for_test(self, director)


func _audio_director_node() -> Node:
	return SceneAudio._audio_director_node(self)


func play_audio_cue(cue: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	SceneAudio.play_audio_cue(self, cue, volume_db, pitch_scale)


func _on_ui_button_pressed() -> void:
	SceneAudio._on_ui_button_pressed(self)


func _set_pulse_hum_state(active: bool, force: bool = false) -> void:
	SceneAudio._set_pulse_hum_state(self, active, force)


func _apply_static_copy() -> void:
	SceneAudio._apply_static_copy(self)


func _wire_button_signals() -> void:
	SceneAudio._wire_button_signals(self)


# ---------------------------------------------------------------------------
# View refresh
# ---------------------------------------------------------------------------


func refresh_view() -> void:
	SceneRefresh.refresh_view(self)


func _refresh_tabs(sandbox: bool) -> void:
	SceneRefresh._refresh_tabs(self, sandbox)


func _refresh_header(sandbox: bool, has_valid: bool) -> void:
	SceneRefresh._refresh_header(self, sandbox, has_valid)


func _refresh_tray(has_board: bool, sandbox: bool) -> void:
	SceneRefresh._refresh_tray(self, has_board, sandbox)


func _rebuild_tray(tiles: Array[int]) -> void:
	SceneRefresh._rebuild_tray(self, tiles)


func _make_slot_icon(tile_type: int) -> Texture2D:
	return SceneRefresh._make_slot_icon(self, tile_type)


func _refresh_board(has_board: bool, _sandbox: bool) -> void:
	SceneRefresh._refresh_board(self, has_board, _sandbox)


func _refresh_actions(
	has_card: bool, has_board: bool, sandbox: bool, has_valid: bool, blocked: bool
) -> void:
	SceneRefresh._refresh_actions(self, has_card, has_board, sandbox, has_valid, blocked)


func _refresh_status() -> void:
	SceneRefresh._refresh_status(self)


func apply_status_text(new_text: String) -> void:
	SceneRefresh.apply_status_text(self, new_text)


func _layout_status_row() -> void:
	SceneRefresh._layout_status_row(self)


func status_text_full() -> String:
	return SceneRefresh.status_text_full(self)


func _refresh_completion(sandbox: bool) -> void:
	SceneRefresh._refresh_completion(self, sandbox)


func _focus_completion_default() -> void:
	SceneRefresh._focus_completion_default(self)


func _refresh_seed_overlay(visible_now: bool) -> void:
	SceneRefresh._refresh_seed_overlay(self, visible_now)


func _refresh_error_overlay(visible_now: bool, _sandbox: bool) -> void:
	SceneRefresh._refresh_error_overlay(self, visible_now, _sandbox)


func _refresh_error_queue_controls() -> void:
	SceneRefresh._refresh_error_queue_controls(self)


func _focus_error_overlay_default() -> void:
	SceneRefresh._focus_error_overlay_default(self)


func _on_previous_load_error_pressed() -> void:
	SceneRefresh._on_previous_load_error_pressed(self)


func _on_next_load_error_pressed() -> void:
	SceneRefresh._on_next_load_error_pressed(self)


func _capture_focus_owner() -> Control:
	return SceneRefresh._capture_focus_owner(self)


func _restore_focus_if_possible(target: Control) -> void:
	SceneRefresh._restore_focus_if_possible(self, target)


func _focus_default_control() -> void:
	SceneRefresh._focus_default_control(self)


func _refresh_timer(_sandbox: bool, hint_visible: bool, error_visible: bool) -> void:
	SceneRefresh._refresh_timer(self, _sandbox, hint_visible, error_visible)


# ---------------------------------------------------------------------------
# Focus order and keyboard accelerators
# ---------------------------------------------------------------------------


func _all_focus_controls() -> Array[Control]:
	return SceneFocus._all_focus_controls(self)


func _is_focusable(control: Control) -> bool:
	return SceneFocus._is_focusable(control)


func _focus_chain() -> Array[Control]:
	return SceneFocus._focus_chain(self)


func _wire_focus_neighbors() -> void:
	SceneFocus._wire_focus_neighbors(self)


func _unhandled_key_input(event: InputEvent) -> void:
	SceneFocus._unhandled_key_input(self, event)


func _handle_shortcut_action(
	action: int,
	keycode: int = 0,
	ctrl_pressed: bool = false,
	shift_pressed: bool = false,
	alt_pressed: bool = false
) -> void:
	SceneFocus._handle_shortcut_action(
		self, action, keycode, ctrl_pressed, shift_pressed, alt_pressed
	)


func _dispatch_keyboard_shortcut_for_test(
	keycode: int, ctrl_pressed: bool = false, shift_pressed: bool = false, alt_pressed: bool = false
) -> void:
	SceneFocus._dispatch_keyboard_shortcut_for_test(
		self, keycode, ctrl_pressed, shift_pressed, alt_pressed
	)


# ---------------------------------------------------------------------------
# Control handlers
# ---------------------------------------------------------------------------


func _after_grow_action(previous_status: int, result: SgPlayController.ActionResult) -> void:
	SceneHandlers._after_grow_action(self, previous_status, result)


func _after_undo_action(result: SgPlayController.ActionResult) -> void:
	SceneHandlers._after_undo_action(self, result)


func _after_hint_action(result: SgPlayController.ActionResult) -> void:
	SceneHandlers._after_hint_action(self, result)


func board_view_nudge(cell: Vector2i) -> void:
	SceneHandlers.board_view_nudge(self, cell)


func _on_grow_pressed() -> void:
	SceneHandlers._on_grow_pressed(self)


func _on_undo_pressed() -> void:
	SceneHandlers._on_undo_pressed(self)


func _on_reset_pressed() -> void:
	SceneHandlers._on_reset_pressed(self)


func _on_hint_pressed() -> void:
	SceneHandlers._on_hint_pressed(self)


func _on_previous_card_pressed() -> void:
	SceneHandlers._on_previous_card_pressed(self)


func _on_next_card_pressed() -> void:
	SceneHandlers._on_next_card_pressed(self)


func _after_card_nav(result: SgPlayController.ActionResult) -> void:
	SceneHandlers._after_card_nav(self, result)


func _on_previous_seed_pressed() -> void:
	SceneHandlers._on_previous_seed_pressed(self)


func _on_next_seed_pressed() -> void:
	SceneHandlers._on_next_seed_pressed(self)


func _prepare_for_seed_switch() -> void:
	SceneHandlers._prepare_for_seed_switch(self)


func _on_cards_tab_pressed() -> void:
	SceneHandlers._on_cards_tab_pressed(self)


func _on_sandbox_tab_pressed() -> void:
	SceneHandlers._on_sandbox_tab_pressed(self)


func _on_tray_tile_pressed(tile_type: int) -> void:
	SceneHandlers._on_tray_tile_pressed(self, tile_type)


func _on_board_cell_clicked(cell: Vector2i) -> void:
	SceneHandlers._on_board_cell_clicked(self, cell)


func _on_rotate_pressed() -> void:
	SceneHandlers._on_rotate_pressed(self)


func _on_remove_pressed() -> void:
	SceneHandlers._on_remove_pressed(self)


func _on_context_pressed() -> void:
	SceneHandlers._on_context_pressed(self)


func _apply_board_action(kind: String) -> void:
	SceneHandlers._apply_board_action(self, kind)


func _on_continue_pressed() -> void:
	SceneHandlers._on_continue_pressed(self)


func _is_any_page_open() -> bool:
	return SceneHandlers._is_any_page_open(self)


func _open_garden_shed() -> void:
	SceneHandlers._open_garden_shed(self)


func _on_garden_shed_pressed() -> void:
	SceneHandlers._on_garden_shed_pressed(self)


func _on_postcards_pressed() -> void:
	SceneHandlers._on_postcards_pressed(self)


func _on_completion_postcards_pressed() -> void:
	SceneHandlers._on_completion_postcards_pressed(self)


func _open_postcards() -> void:
	SceneHandlers._open_postcards(self)


func _on_shed_resume_requested() -> void:
	SceneHandlers._on_shed_resume_requested(self)


func _on_shed_back_requested() -> void:
	SceneHandlers._on_shed_back_requested(self)


func _on_postcards_back_requested() -> void:
	SceneHandlers._on_postcards_back_requested(self)


func _on_reset_confirmed() -> void:
	SceneHandlers._on_reset_confirmed(self)


func _ensure_visible_focus_after_reset() -> void:
	SceneHandlers._ensure_visible_focus_after_reset(self)


func handle_back_request() -> void:
	SceneHandlers.handle_back_request(self)


func _on_playback_timer_timeout() -> void:
	SceneHandlers._on_playback_timer_timeout(self)


func _tick_has_bloom(events: Array[SgSimulation.TraceEvent]) -> bool:
	return SceneHandlers._tick_has_bloom(events)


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
