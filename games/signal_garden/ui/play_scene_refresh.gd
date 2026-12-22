extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")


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
	scene._active_tab_marker.visible = true
	scene._position_active_tab_marker()
	scene._position_active_tab_marker.call_deferred()


static func _position_active_tab_marker(scene: SgPlayScene) -> void:
	if (
		scene._active_tab_marker == null
		or scene._cards_tab == null
		or scene._sandbox_tab == null
		or scene._nav_row == null
	):
		return
	var active: Button = (
		scene._sandbox_tab if scene._sandbox_tab.button_pressed else scene._cards_tab
	)
	var marker_x: float = scene._nav_row.position.x + active.position.x + 6.0
	scene._active_tab_marker.position = Vector2(marker_x, 66.0)
	scene._active_tab_marker.size = Vector2(maxf(44.0, active.size.x - 12.0), 4.0)


static func _refresh_header(scene: SgPlayScene, sandbox: bool, has_valid: bool) -> void:
	var card: SgCardDefinition.CardDefinition = scene.controller.current_card()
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
	scene._progress_label.visible = not sandbox
	var show_keep: bool = not sandbox and card != null and not card.keep_closed.is_empty()
	scene._constraint_keep_icon.visible = show_keep
	scene._constraint_keep_label.visible = show_keep
	scene._constraint_keep_label.text = scene.tr(scene.KEY_CONSTRAINT_KEEP_CLOSED)
	var show_max: bool = not sandbox and card != null and card.has_max_tiles
	scene._constraint_max_icon.visible = show_max
	scene._constraint_max_label.visible = show_max
	scene._constraint_row.visible = show_keep or show_max
	scene._constraint_max_label.text = (
		scene.tr(scene.KEY_CONSTRAINT_MAX_TILES) % (card.max_tiles if card != null else 0)
	)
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


static func _refresh_board(scene: SgPlayScene, has_board: bool, _sandbox: bool) -> void:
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
	scene._hint_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_HINT)
	scene._hint_button.tooltip_text = scene._hint_button.text
	if sandbox:
		scene._reset_button.text = scene.tr(scene.KEY_ACTION_CLEAR)
	else:
		scene._reset_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_RESET)
	scene._reset_button.tooltip_text = scene._reset_button.text
	scene._rotate_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_ROTATE)
	scene._rotate_button.tooltip_text = scene._rotate_button.text
	scene._remove_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_REMOVE)
	scene._remove_button.tooltip_text = scene._remove_button.text
	scene._undo_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_UNDO)
	scene._undo_button.tooltip_text = scene._undo_button.text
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
	var row_width: float = 376.0
	var max_height: float = 64.0
	var min_height: float = 48.0
	var gap: float = 4.0
	var context_visible: bool = scene._context_button != null and scene._context_button.visible
	var context_min: float = 44.0 if context_visible else 0.0
	var side_min: float = 44.0
	var separations: float = (gap if context_visible else 0.0) + gap
	var status_font: Font = scene._status_label.get_theme_font("font")
	var status_font_size: int = scene._status_label.get_theme_font_size("font_size")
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
				scene._status_label.text, HORIZONTAL_ALIGNMENT_LEFT, candidate, status_font_size
			)
			. y
		)
		if candidate_height <= three_line_height + 0.5:
			desired_status_width = candidate
			fits_three_lines = true
			break
		candidate += 4.0
	if fits_three_lines:
		scene._status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		scene._status_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		scene._status_label.clip_text = false
		scene._status_label.max_lines_visible = 3
	else:
		# When full copy cannot fit in three lines beside the controls, trim the single line
		# within the safe area; the complete status remains available via tooltip.
		scene._status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		scene._status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		scene._status_label.clip_text = true
		scene._status_label.max_lines_visible = 1
	var context_desired: float = context_min
	if context_visible:
		var context_font: Font = scene._context_button.get_theme_font("font")
		var context_font_size: int = scene._context_button.get_theme_font_size("font_size")
		var context_text_width: float = (
			context_font
			. get_string_size(
				scene._context_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, context_font_size
			)
			. x
		)
		var style: StyleBox = scene._context_button.get_theme_stylebox("normal")
		var margins: float = style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT)
		var icon_width: float = 0.0
		if scene._context_button.icon != null:
			icon_width = 24.0 + float(scene._context_button.get_theme_constant("h_separation"))
		context_desired = clampf(
			ceilf(context_text_width + icon_width + margins), context_min, 160.0
		)
	var side_desired: float = side_min
	if scene._side_info != null:
		var side_font: Font = scene._side_info.get_theme_font("font")
		var side_font_size: int = scene._side_info.get_theme_font_size("font_size")
		var tick_width: float = (
			side_font
			. get_string_size(
				scene._tick_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, side_font_size
			)
			. x
		)
		var selection_width: float = (
			side_font
			. get_string_size(
				scene._selection_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, side_font_size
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
	scene._status_label.custom_minimum_size = Vector2(status_width, 40.0)
	if context_visible:
		scene._context_button.custom_minimum_size = Vector2(context_desired, 44.0)
	if scene._side_info != null:
		scene._side_info.custom_minimum_size = Vector2(side_desired, 40.0)
	var measured: Vector2 = status_font.get_multiline_string_size(
		scene._status_label.text, HORIZONTAL_ALIGNMENT_LEFT, status_width, status_font_size
	)
	var raw_height: float = ceilf(measured.y) + 4.0
	var snapped_height: float = ceilf(raw_height / 8.0) * 8.0
	var height: float = clampf(snapped_height, min_height, max_height)
	if not fits_three_lines:
		height = min_height
	scene._status_row.position = Vector2(248.0, 344.0 - height)
	scene._status_row.size = Vector2(row_width, height)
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
		scene._next_card_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_NEXT_CARD)
		scene._next_card_button.tooltip_text = scene._next_card_button.text
		scene._next_card_button.disabled = not scene.controller.has_valid_cards()
		scene._header_panel.visible = false
		if not was_visible and scene.is_inside_tree():
			scene._completion_focus_before = scene._capture_focus_owner()
			scene._focus_completion_default()
		return
	scene._header_panel.visible = true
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
	scene._error_detail_label.text = (
		scene.tr(SgPlayControllerScript.KEY_LOAD_ERROR_QUEUE_ITEM)
		% [active_error.path.get_file(), scene.tr(active_error.error_key)]
	)
	scene._error_detail_label.tooltip_text = scene._error_detail_label.text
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
