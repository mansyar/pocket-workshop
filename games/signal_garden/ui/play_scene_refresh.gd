extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const SceneBuilder := preload("res://games/signal_garden/ui/play_scene_builder.gd")


static func refresh_view(scene: SgPlayScene) -> void:
	scene._ensure_interface()
	if scene.controller == null:
		return
	var sandbox: bool = scene.controller.is_sandbox_tab()
	var has_board: bool = scene.controller.board() != null
	var has_card: bool = scene.controller.current_card() != null and has_board
	var has_valid: bool = scene.controller.has_valid_cards()
	var active_error: SgPlayController.CardLoadError = scene.controller.active_load_error()
	var error_pending: bool = scene.controller.has_load_errors() and active_error != null
	var error_visible: bool = not sandbox and (error_pending or not has_valid)
	var hint_visible: bool = scene.controller.hint_open() and has_card and not sandbox

	scene._refresh_tabs(sandbox)
	scene._refresh_header(sandbox, has_valid)
	scene._refresh_tray(has_board, sandbox)
	scene._refresh_board(has_board, sandbox)
	scene._refresh_actions(has_card, has_board, sandbox, has_valid, error_visible or hint_visible)
	scene._refresh_status()
	scene._refresh_completion(sandbox)
	scene._refresh_seed_overlay(hint_visible)
	scene._refresh_error_overlay(error_visible, sandbox)
	scene._refresh_timer(sandbox, hint_visible, error_visible)
	if scene.is_inside_tree():
		scene._wire_focus_neighbors()


static func _refresh_tabs(scene: SgPlayScene, sandbox: bool) -> void:
	scene._cards_tab.button_pressed = not sandbox
	scene._sandbox_tab.button_pressed = sandbox
	scene._cards_tab.text = scene.tr(SgPlayControllerScript.KEY_TAB_CARDS)
	scene._sandbox_tab.text = scene.tr(SgPlayControllerScript.KEY_TAB_SANDBOX)
	scene._cards_tab.icon = scene._load_texture(scene.ART_UI + "ui_icon_cards.png")
	scene._sandbox_tab.icon = scene._load_texture(scene.ART_UI + "ui_icon_sandbox.png")
	scene._cards_tab.tooltip_text = scene.tr(SgPlayControllerScript.KEY_TAB_CARDS)
	scene._sandbox_tab.tooltip_text = scene.tr(SgPlayControllerScript.KEY_TAB_SANDBOX)


static func _refresh_header(scene: SgPlayScene, sandbox: bool, has_valid: bool) -> void:
	var card: SgCardDefinition.CardDefinition = scene.controller.current_card()
	var panel_variation: String = "SandboxPanel" if sandbox else "HeaderPanel"
	if scene._header_panel.theme_type_variation != panel_variation:
		scene._header_panel.theme_type_variation = panel_variation
		SceneBuilder._apply_panel_content_margins(
			scene._header_panel, panel_variation, 12.0, 6.0, 12.0, 6.0
		)
	if sandbox:
		scene._title_label.text = scene.tr(scene.controller.sandbox_title_key())
		scene._goal_label.text = scene.tr(scene.controller.sandbox_note_key())
		scene._progress_label.text = ""
	elif card != null:
		scene._title_label.text = scene.tr(card.title_key)
		scene._goal_label.text = scene.tr(card.goal_key)
		if scene.controller.card_count() > 0:
			scene._progress_label.text = (
				scene.tr(SgPlayControllerScript.KEY_LABEL_CARD_PROGRESS)
				% [
					scene.controller.current_card_index() + 1,
					scene.controller.card_count(),
				]
			)
		else:
			scene._progress_label.text = ""
	else:
		scene._title_label.text = ""
		scene._goal_label.text = ""
		scene._progress_label.text = ""
	scene._title_label.tooltip_text = scene._title_label.text
	scene._goal_label.tooltip_text = scene._goal_label.text
	scene._progress_label.visible = not sandbox and scene._progress_label.text != ""
	var show_keep: bool = not sandbox and card != null and not card.keep_closed.is_empty()
	scene._constraint_keep_icon.visible = show_keep
	scene._constraint_keep_label.visible = show_keep
	scene._constraint_keep_label.text = scene.tr(scene.KEY_CONSTRAINT_KEEP_CLOSED)
	scene._constraint_keep_label.tooltip_text = scene._constraint_keep_label.text
	var show_max: bool = not sandbox and card != null and card.has_max_tiles
	scene._constraint_max_icon.visible = show_max
	scene._constraint_max_label.visible = show_max
	scene._constraint_row.visible = show_keep or show_max
	scene._goal_label.max_lines_visible = 2 if scene._constraint_row.visible else 3
	scene._constraint_max_label.text = (
		scene.tr(scene.KEY_CONSTRAINT_MAX_TILES) % (card.max_tiles if card != null else 0)
	)
	scene._constraint_max_label.tooltip_text = scene._constraint_max_label.text
	scene._prev_seed_button.visible = sandbox
	scene._next_seed_button.visible = sandbox
	scene._prev_seed_button.disabled = not sandbox
	scene._next_seed_button.disabled = not sandbox
	scene._prev_seed_button.tooltip_text = scene.tr(scene.KEY_ACTION_PREVIOUS_SEED)
	scene._next_seed_button.tooltip_text = scene.tr(scene.KEY_ACTION_NEXT_SEED)
	scene._prev_button.visible = not sandbox
	scene._next_button.visible = not sandbox
	scene._prev_button.disabled = not has_valid or sandbox
	scene._next_button.disabled = not has_valid or sandbox


static func _refresh_tray(scene: SgPlayScene, has_board: bool, sandbox: bool) -> void:
	var tiles: Array[int] = []
	if has_board:
		tiles = scene.controller.tray_tiles()
	var seed_part: String = scene.controller.sandbox_seed() if sandbox else ""
	var signature: String = (
		"%d|%s|%s|%s"
		% [
			scene.controller.current_card_index(),
			str(tiles),
			str(sandbox),
			seed_part,
		]
	)
	if signature != scene._tray_signature:
		scene._tray_signature = signature
		scene._rebuild_tray(tiles)
	for tile_type: int in tiles:
		if not scene._tray_buttons.has(tile_type):
			continue
		var button: Button = scene._tray_buttons[tile_type]
		var selected: bool = scene.controller.is_tray_tile_selected(tile_type)
		button.button_pressed = selected
		button.disabled = not scene.controller.can_edit()
		var label: String = scene.tr(SgPlayController.tile_label_key(tile_type))
		button.tooltip_text = label
		button.set_meta("selected", selected)
		button.set_meta("tile_type", tile_type)


static func _rebuild_tray(scene: SgPlayScene, tiles: Array[int]) -> void:
	for child: Node in scene._tray_row.get_children():
		scene._tray_row.remove_child(child)
		child.queue_free()
	scene._tray_buttons.clear()
	scene._tray_row.columns = maxi(1, tiles.size()) if tiles.size() <= 4 else 4
	for tile_type: int in tiles:
		var button: Button = Button.new()
		button.name = "TraySlot_%d" % tile_type
		button.theme_type_variation = "SlotButton"
		button.custom_minimum_size = Vector2(48, 44)
		SceneBuilder._apply_button_content_margins(button, "SlotButton", 6.0, 6.0, 6.0, 6.0)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_ALL
		button.icon = scene._make_slot_icon(tile_type)
		button.pressed.connect(scene._on_ui_button_pressed)
		button.pressed.connect(scene._on_tray_tile_pressed.bind(tile_type))
		scene._tray_row.add_child(button)
		scene._tray_buttons[tile_type] = button


static func _make_slot_icon(scene: SgPlayScene, tile_type: int) -> Texture2D:
	var path: String = scene.tile_icon_path(tile_type)
	var texture: Texture2D = scene._load_texture(path)
	if texture == null:
		return null
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(0, 0, 32, 32)
	atlas.set_meta("source_path", path)
	return atlas


static func _refresh_board(scene: SgPlayScene, has_board: bool, sandbox: bool) -> void:
	scene._board_view.set_sandbox(sandbox)
	scene._board_view.set_board(scene.controller.board() if has_board else null)
	var board_selected: bool = (
		scene.controller.has_selection()
		and scene.controller.selection_kind() == SgPlayControllerScript.SelectionKind.BOARD
	)
	scene._board_view.set_selection(scene.controller.selected_cell(), board_selected)
	var tray_selected: int = Sg.NO_TILE_TYPE
	if scene.controller.selection_kind() == SgPlayControllerScript.SelectionKind.TRAY:
		tray_selected = scene.controller.selected_tray_tile()
	scene._board_view.set_tray_tile(tray_selected)
	scene._board_view.set_editing_enabled(scene.controller.can_edit())
	scene._board_view.set_reduced_motion(scene.controller.should_reduce_motion())
	scene._board_view.set_signal_labels(scene.controller.should_show_signal_labels())


static func _refresh_actions(
	scene: SgPlayScene,
	has_card: bool,
	has_board: bool,
	sandbox: bool,
	has_valid: bool,
	blocked: bool
) -> void:
	scene._grow_button.text = scene.tr(scene.controller.grow_action_label_key())
	scene._grow_button.tooltip_text = scene._grow_button.text
	scene._grow_button.disabled = (
		not has_board or blocked or (not sandbox and (not has_valid or not has_card))
	)
	scene._undo_button.disabled = not scene.controller.can_undo() or not has_board
	scene._rotate_button.disabled = not scene.controller.can_rotate_selected()
	scene._remove_button.disabled = not scene.controller.can_remove_selected()
	scene._hint_button.visible = not sandbox
	scene._hint_button.disabled = not scene.controller.hint_available()
	scene._reset_button.disabled = not has_board
	scene._hint_button.text = ""
	scene._hint_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_HINT)
	scene._reset_button.text = ""
	if sandbox:
		scene._reset_button.tooltip_text = scene.tr(scene.KEY_ACTION_CLEAR)
	else:
		scene._reset_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_RESET)
	scene._rotate_button.text = ""
	scene._rotate_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_ROTATE)
	scene._remove_button.text = ""
	scene._remove_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_REMOVE)
	scene._undo_button.text = ""
	scene._undo_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_UNDO)
	var show_valve: bool = scene.controller.can_toggle_valve_selected()
	var show_filter: bool = scene.controller.can_switch_filter_selected()
	scene._context_button.visible = show_valve or show_filter
	if show_valve:
		scene._context_button.text = scene.tr(scene.controller.valve_action_label_key())
		scene._context_button.icon = null
		scene._context_button.set_meta("context_kind", "valve")
	elif show_filter:
		scene._context_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_SWITCH_FILTER)
		var channel_icon: String = (
			scene.ART_UI + "ui_icon_light.png"
			if (
				scene.controller.filter_channel_label_key()
				== SgPlayControllerScript.KEY_CHANNEL_WATER
			)
			else scene.ART_UI + "ui_icon_water.png"
		)
		scene._context_button.icon = scene._load_texture(channel_icon)
		scene._context_button.set_meta("context_kind", "filter")
	else:
		scene._context_button.set_meta("context_kind", "")
		scene._context_button.icon = null
	scene._context_button.tooltip_text = scene._context_button.text


static func _refresh_status(scene: SgPlayScene) -> void:
	var key: String = scene.controller.status_key()
	if key == "":
		key = SgPlayControllerScript.KEY_STATUS_READY
	var text: String = scene.tr(key)
	var result: SgPlayController.ActionResult = scene.controller.last_result()
	if result != null and result.message_key != "" and not scene.controller.is_playing():
		if (
			not result.ok
			or result.code == SgPlayControllerScript.ResultCode.RESET_UNCHANGED
			or result.code == SgPlayControllerScript.ResultCode.CLEAR_UNCHANGED
		):
			text = scene.tr(result.message_key)
	scene.apply_status_text(text)
	scene._tick_label.text = (
		scene.tr(SgPlayControllerScript.KEY_LABEL_TICK) % scene.controller.current_tick()
	)
	var selection_text: String = ""
	if scene.controller.selection_kind() == SgPlayControllerScript.SelectionKind.TRAY:
		selection_text = scene.tr(
			SgPlayController.tile_label_key(scene.controller.selected_tray_tile())
		)
	elif scene.controller.selection_kind() == SgPlayControllerScript.SelectionKind.BOARD:
		var board: BoardState = scene.controller.board()
		if board != null and board.has_tile(scene.controller.selected_cell()):
			var tile: Sg.TileState = board.get_tile(scene.controller.selected_cell())
			if tile != null:
				selection_text = scene.tr(SgPlayController.tile_label_key(tile.tile_type))
	scene._selection_label.text = selection_text
	scene._selection_label.tooltip_text = selection_text
	scene._status_label.tooltip_text = scene.status_text_full()
	scene._layout_status_row()


static func apply_status_text(scene: SgPlayScene, new_text: String) -> void:
	if scene._status_label == null:
		return
	scene._status_label.text = new_text
	scene._layout_status_row()


static func _layout_status_row(scene: SgPlayScene) -> void:
	if scene._status_row == null or scene._status_label == null:
		return
	scene._status_row.position = Vector2(8.0, 308.0)
	scene._status_row.size = Vector2(296.0, 20.0)
	scene._status_label.tooltip_text = scene._status_label.text
	if scene._selection_label != null:
		scene._selection_label.visible = scene._selection_label.text.strip_edges() != ""
	scene._status_row.notification(Container.NOTIFICATION_SORT_CHILDREN)


static func status_text_full(scene: SgPlayScene) -> String:
	var key: String = scene.controller.status_key() if scene.controller != null else ""
	if key == "":
		key = SgPlayControllerScript.KEY_STATUS_READY
	var text: String = scene.tr(key)
	if scene.controller == null:
		return text
	var result: SgPlayController.ActionResult = scene.controller.last_result()
	if result != null and result.message_key != "" and not scene.controller.is_playing():
		if (
			not result.ok
			or result.code == SgPlayControllerScript.ResultCode.RESET_UNCHANGED
			or result.code == SgPlayControllerScript.ResultCode.CLEAR_UNCHANGED
		):
			text = scene.tr(result.message_key)
	return text


static func _refresh_completion(scene: SgPlayScene, sandbox: bool) -> void:
	var visible_now: bool = scene.controller.completion_visible() and not sandbox
	var was_visible: bool = scene._completion_panel.visible
	scene._completion_panel.visible = visible_now
	if visible_now:
		scene._completion_title.text = scene.tr(scene.controller.completion_title_key())
		scene._completion_note.text = scene.tr(scene.controller.completion_note_key())
		scene._completion_postcard_saved.text = scene.tr(
			scene.controller.completion_postcard_saved_key()
		)
		scene._completion_postcards_button.tooltip_text = scene.tr(scene.KEY_ACTION_POSTCARDS)
		scene._next_card_button.text = ""
		scene._next_card_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_NEXT_CARD)
		scene._next_card_button.disabled = not scene.controller.has_valid_cards()
		scene._header_panel.visible = false
		scene._tray_panel.visible = false
		if not was_visible and scene.is_inside_tree():
			scene._completion_focus_before = scene._capture_focus_owner()
			scene._focus_completion_default()
		return
	scene._header_panel.visible = true
	scene._tray_panel.visible = true
	if was_visible:
		var target: Control = scene._completion_focus_before
		scene._completion_focus_before = null
		scene._restore_focus_if_possible(target)


static func _focus_completion_default(scene: SgPlayScene) -> void:
	if scene._next_card_button != null and scene._is_focusable(scene._next_card_button):
		scene._next_card_button.grab_focus()
		return
	if (
		scene._completion_postcards_button != null
		and scene._is_focusable(scene._completion_postcards_button)
	):
		scene._completion_postcards_button.grab_focus()
		return
	if scene._completion_panel != null and scene._is_focusable(scene._completion_panel):
		scene._completion_panel.grab_focus()


static func _refresh_seed_overlay(scene: SgPlayScene, visible_now: bool) -> void:
	var was_visible: bool = scene._seed_overlay.visible
	scene._seed_overlay.visible = visible_now
	if not visible_now:
		if was_visible:
			var target: Control = scene._seed_focus_before
			scene._seed_focus_before = null
			scene._restore_focus_if_possible(target)
		return
	scene._seed_title.text = scene.tr(scene.controller.hint_title_key())
	scene._hint_text_label.text = scene.tr(scene.controller.hint_text_key())
	scene._hint_text_label.tooltip_text = scene._hint_text_label.text
	scene._hint_icon_label.text = scene.tr(scene.controller.hint_icon_label_key())
	scene._hint_pictogram.texture = scene._load_texture(
		scene.hint_icon_path(scene.controller.hint_icon())
	)
	scene._seed_close_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_CLOSE)
	scene._seed_close_button.tooltip_text = scene._seed_close_button.text
	if not was_visible and scene.is_inside_tree():
		scene._seed_focus_before = scene._capture_focus_owner()
		if scene._seed_close_button.is_visible_in_tree():
			scene._seed_close_button.grab_focus()


static func _refresh_error_overlay(scene: SgPlayScene, visible_now: bool, _sandbox: bool) -> void:
	var was_visible: bool = scene._error_overlay.visible
	scene._error_overlay.visible = visible_now
	scene._error_continue_button.disabled = not scene.controller.has_valid_cards()
	scene._refresh_error_queue_controls()
	if not visible_now:
		if was_visible:
			var target: Control = scene._error_focus_before
			scene._error_focus_before = null
			scene._restore_focus_if_possible(target)
		return
	var key: String = scene.controller.load_error_message_key()
	if key == "":
		key = SgPlayControllerScript.KEY_LOAD_ERROR_NO_CARDS
	var message: String = scene.tr(key)
	if key == SgPlayControllerScript.KEY_LOAD_ERROR_MULTIPLE:
		message = message % scene.controller.load_errors().size()
	scene._error_message_label.text = message
	scene._error_message_label.tooltip_text = scene._error_message_label.text
	scene._error_continue_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_CONTINUE)
	scene._error_continue_button.tooltip_text = scene._error_continue_button.text
	if not was_visible and scene.is_inside_tree():
		scene._error_focus_before = scene._capture_focus_owner()
		scene._focus_error_overlay_default()


static func _refresh_error_queue_controls(scene: SgPlayScene) -> void:
	if (
		scene._error_queue_status_label == null
		or scene._error_detail_label == null
		or scene._error_previous_button == null
		or scene._error_next_button == null
		or scene.controller == null
	):
		return
	var count: int = scene.controller.load_error_count()
	var active_error: SgPlayController.CardLoadError = scene.controller.active_load_error()
	if count <= 0 or active_error == null:
		scene._error_queue_status_label.text = scene.tr(
			scene.controller.load_error_queue_empty_key()
		)
		scene._error_queue_status_label.tooltip_text = scene._error_queue_status_label.text
		scene._error_detail_label.text = ""
		scene._error_detail_label.tooltip_text = ""
		scene._error_previous_button.visible = false
		scene._error_next_button.visible = false
		scene._error_previous_button.disabled = true
		scene._error_next_button.disabled = true
		return
	scene._error_queue_status_label.text = (
		scene.tr(SgPlayControllerScript.KEY_LOAD_ERROR_QUEUE_POSITION)
		% [
			scene.controller.active_load_error_position(),
			count,
		]
	)
	scene._error_queue_status_label.tooltip_text = scene._error_queue_status_label.text
	var friendly_detail: String = scene.tr(active_error.error_key)
	scene._error_detail_label.text = friendly_detail
	scene._error_detail_label.tooltip_text = (
		scene.tr(SgPlayControllerScript.KEY_LOAD_ERROR_QUEUE_ITEM)
		% [active_error.path.get_file(), friendly_detail]
	)
	var has_multiple: bool = count > 1
	scene._error_previous_button.visible = has_multiple
	scene._error_next_button.visible = has_multiple
	scene._error_previous_button.disabled = not has_multiple
	scene._error_next_button.disabled = not has_multiple


static func _focus_error_overlay_default(scene: SgPlayScene) -> void:
	if (
		scene._error_continue_button.is_visible_in_tree()
		and not scene._error_continue_button.disabled
	):
		scene._error_continue_button.grab_focus()
		return
	if scene._error_panel != null and scene._error_panel.is_visible_in_tree():
		scene._error_panel.grab_focus()


static func _on_previous_load_error_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene.controller.previous_load_error():
		scene.refresh_view()


static func _on_next_load_error_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene.controller.next_load_error():
		scene.refresh_view()


static func _capture_focus_owner(scene: SgPlayScene) -> Control:
	if not scene.is_inside_tree():
		return null
	var focused: Control = scene.get_viewport().gui_get_focus_owner()
	if focused == null or focused == scene:
		return null
	return focused


static func _restore_focus_if_possible(scene: SgPlayScene, target: Control) -> void:
	if target != null and is_instance_valid(target):
		if target.is_inside_tree() and target.is_visible_in_tree():
			if target.focus_mode != Control.FOCUS_NONE:
				target.grab_focus()
				return
	scene._focus_default_control()


static func _focus_default_control(scene: SgPlayScene) -> void:
	if not scene.is_inside_tree():
		return
	var chain: Array[Control] = scene._focus_chain()
	for control: Control in chain:
		if scene._is_focusable(control):
			control.grab_focus()
			return
	if scene._cards_tab != null and scene._is_focusable(scene._cards_tab):
		scene._cards_tab.grab_focus()


static func _refresh_timer(
	scene: SgPlayScene, _sandbox: bool, hint_visible: bool, error_visible: bool
) -> void:
	if scene._playback_timer == null:
		return
	var should_run: bool = (
		scene.controller.is_playing()
		and not hint_visible
		and not error_visible
		and not scene._is_any_page_open()
	)
	if should_run:
		if scene._playback_timer.is_stopped():
			scene._playback_timer.start(scene.TIMER_WAIT)
	else:
		if not scene._playback_timer.is_stopped():
			scene._playback_timer.stop()
	scene._board_view.set_animation_paused(scene.controller.is_paused())
	scene._set_pulse_hum_state(should_run)
