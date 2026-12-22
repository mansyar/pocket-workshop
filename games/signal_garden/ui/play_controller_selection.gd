extends RefCounted

## Internal play-controller helper (FR-5, NFR-4). Stateless functions operate on SgPlayController.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")


static func _active_board(ctrl: SgPlayController) -> BoardState:
	if ctrl.is_sandbox_tab():
		return ctrl._sandbox_board
	return ctrl._board


static func _active_selection_kind(ctrl: SgPlayController) -> int:
	if ctrl.is_sandbox_tab():
		return ctrl._sandbox_selection_kind
	return ctrl._selection_kind


static func _set_active_selection_kind(ctrl: SgPlayController, kind: int) -> void:
	if ctrl.is_sandbox_tab():
		ctrl._sandbox_selection_kind = kind
	else:
		ctrl._selection_kind = kind


static func _active_selected_tray_tile(ctrl: SgPlayController) -> int:
	if ctrl.is_sandbox_tab():
		return ctrl._sandbox_selected_tray_tile
	return ctrl._selected_tray_tile


static func _set_active_selected_tray_tile(ctrl: SgPlayController, tile_type: int) -> void:
	if ctrl.is_sandbox_tab():
		ctrl._sandbox_selected_tray_tile = tile_type
	else:
		ctrl._selected_tray_tile = tile_type


static func _active_selected_cell(ctrl: SgPlayController) -> Vector2i:
	if ctrl.is_sandbox_tab():
		return ctrl._sandbox_selected_cell
	return ctrl._selected_cell


static func _set_active_selected_cell(ctrl: SgPlayController, cell: Vector2i) -> void:
	if ctrl.is_sandbox_tab():
		ctrl._sandbox_selected_cell = cell
	else:
		ctrl._selected_cell = cell


static func _active_playback_status(ctrl: SgPlayController) -> int:
	if ctrl.is_sandbox_tab():
		return ctrl._sandbox_playback_status
	return ctrl._playback_status


static func _clear_sandbox_selection(ctrl: SgPlayController) -> void:
	ctrl._sandbox_selection_kind = ctrl.SelectionKind.NONE
	ctrl._sandbox_selected_tray_tile = Sg.NO_TILE_TYPE
	ctrl._sandbox_selected_cell = Vector2i(-1, -1)


static func _emit_sandbox_changed(ctrl: SgPlayController) -> void:
	ctrl.sandbox_changed.emit(ctrl._sandbox_seed, ctrl.sandbox_layout())


static func tray_tiles(ctrl: SgPlayController) -> Array[int]:
	var tiles: Array[int] = []
	if ctrl.is_sandbox_tab():
		tiles.assign(Sg.all_tile_types())
		return tiles
	var card: SgCardDefinition.CardDefinition = ctrl.current_card()
	if card == null:
		return tiles
	tiles.assign(card.allowed_tiles)
	return tiles


static func selection_kind(ctrl: SgPlayController) -> int:
	return ctrl._active_selection_kind()


static func has_selection(ctrl: SgPlayController) -> bool:
	return ctrl._active_selection_kind() != ctrl.SelectionKind.NONE


static func selected_tray_tile(ctrl: SgPlayController) -> int:
	return ctrl._active_selected_tray_tile()


static func selected_cell(ctrl: SgPlayController) -> Vector2i:
	return ctrl._active_selected_cell()


static func is_tray_tile_selected(ctrl: SgPlayController, tile_type: int) -> bool:
	return (
		ctrl._active_selection_kind() == ctrl.SelectionKind.TRAY
		and ctrl._active_selected_tray_tile() == tile_type
	)


static func is_cell_selected(ctrl: SgPlayController, cell: Vector2i) -> bool:
	return (
		ctrl._active_selection_kind() == ctrl.SelectionKind.BOARD
		and ctrl._active_selected_cell() == cell
	)


static func clear_selection(ctrl: SgPlayController) -> void:
	if ctrl.is_sandbox_tab():
		ctrl._clear_sandbox_selection()
		return
	ctrl._selection_kind = ctrl.SelectionKind.NONE
	ctrl._selected_tray_tile = Sg.NO_TILE_TYPE
	ctrl._selected_cell = Vector2i(-1, -1)


static func is_playback_blocking_edits(ctrl: SgPlayController) -> bool:
	return ctrl._is_playback_locked()


static func can_edit(ctrl: SgPlayController) -> bool:
	if ctrl.is_sandbox_tab():
		return ctrl._sandbox_board != null and not ctrl._is_playback_locked()
	return ctrl.current_card() != null and ctrl._board != null and not ctrl._is_playback_locked()


static func can_rotate_selected(ctrl: SgPlayController) -> bool:
	return ctrl._selected_editable_tile() != null


static func can_remove_selected(ctrl: SgPlayController) -> bool:
	return ctrl._selected_editable_tile() != null


static func can_toggle_valve_selected(ctrl: SgPlayController) -> bool:
	var tile: Sg.TileState = ctrl._selected_editable_tile()
	return tile != null and tile.tile_type == Sg.TileType.VALVE


static func can_switch_filter_selected(ctrl: SgPlayController) -> bool:
	var tile: Sg.TileState = ctrl._selected_editable_tile()
	return tile != null and tile.tile_type == Sg.TileType.FILTER


static func valve_action_label_key(ctrl: SgPlayController) -> String:
	var tile: Sg.TileState = ctrl._selected_editable_tile()
	if tile != null and tile.tile_type == Sg.TileType.VALVE and tile.valve_open:
		return ctrl.KEY_ACTION_CLOSE_VALVE
	return ctrl.KEY_ACTION_OPEN_VALVE


static func filter_channel_label_key(ctrl: SgPlayController) -> String:
	var tile: Sg.TileState = ctrl._selected_editable_tile()
	if tile != null and tile.tile_type == Sg.TileType.FILTER:
		if tile.filter_channel == Sg.CHANNEL_WATER:
			return ctrl.KEY_CHANNEL_WATER
		return ctrl.KEY_CHANNEL_LIGHT
	return ctrl.KEY_CHANNEL_WATER


static func _stop_cards_playback(ctrl: SgPlayController) -> void:
	ctrl._playback_status = ctrl.PlaybackStatus.IDLE
	ctrl._playback_ticks.clear()
	ctrl._playback_tick_index = 0
	ctrl._playback_events.clear()
	ctrl._validation = null
	ctrl._run_result = null
	ctrl._status_key = ctrl.KEY_STATUS_READY
	ctrl._validation_key = ctrl.KEY_STATUS_READY
	ctrl._completion_emitted = false


static func _stop_sandbox_playback(ctrl: SgPlayController) -> void:
	ctrl._sandbox_playback_status = ctrl.PlaybackStatus.IDLE
	ctrl._sandbox_playback_ticks.clear()
	ctrl._sandbox_playback_tick_index = 0
	ctrl._sandbox_playback_events.clear()
	ctrl._sandbox_run_result = null
	ctrl._sandbox_status_key = ctrl.KEY_STATUS_READY


static func _is_playback_locked(ctrl: SgPlayController) -> bool:
	var status: int = ctrl._active_playback_status()
	return status == ctrl.PlaybackStatus.PLAYING or status == ctrl.PlaybackStatus.PAUSED


static func _selected_editable_tile(ctrl: SgPlayController) -> Sg.TileState:
	if ctrl._is_playback_locked():
		return null
	var active_board: BoardState = ctrl._active_board()
	if active_board == null or ctrl._active_selection_kind() != ctrl.SelectionKind.BOARD:
		return null
	var selected_cell: Vector2i = ctrl._active_selected_cell()
	if not active_board.is_in_bounds(selected_cell) or not active_board.has_tile(selected_cell):
		return null
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.locked:
		return null
	return tile


static func _selection_context_error(ctrl: SgPlayController) -> Variant:
	if ctrl.is_sandbox_tab():
		if ctrl._sandbox_board == null:
			return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	elif ctrl._entries.is_empty() or ctrl._board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._is_playback_locked():
		return ctrl._fail(ctrl.ResultCode.PLAYBACK_ACTIVE)
	if ctrl._active_selection_kind() != ctrl.SelectionKind.BOARD:
		return ctrl._fail(ctrl.ResultCode.NO_CELL_SELECTION)
	return null


static func _guard_board_selection(ctrl: SgPlayController) -> Variant:
	var context_error: Variant = _selection_context_error(ctrl)
	if context_error != null:
		return context_error
	var active_board: BoardState = ctrl._active_board()
	var selected_cell: Vector2i = ctrl._active_selected_cell()
	if not active_board.is_in_bounds(selected_cell) or not active_board.has_tile(selected_cell):
		ctrl.clear_selection()
		return ctrl._fail(ctrl.ResultCode.STALE_SELECTION)
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.locked:
		ctrl.clear_selection()
		return ctrl._fail(ctrl.ResultCode.LOCKED_TILE)
	return null


static func _finish_board_mutation(ctrl: SgPlayController, before: BoardState) -> void:
	ctrl.stop_playback()
	ctrl._push_undo_snapshot(before)
	ctrl._sync_selection_after_board_change()
	if ctrl.is_sandbox_tab():
		ctrl._emit_sandbox_changed()


static func _push_undo_snapshot(ctrl: SgPlayController, snapshot: BoardState) -> void:
	if ctrl.is_sandbox_tab():
		ctrl._push_sandbox_undo_snapshot(snapshot)
		return
	ctrl._undo_stack.append(snapshot)
	while ctrl._undo_stack.size() > ctrl.UNDO_HISTORY_LIMIT:
		ctrl._undo_stack.pop_front()


static func _push_sandbox_undo_snapshot(ctrl: SgPlayController, snapshot: BoardState) -> void:
	ctrl._sandbox_undo_stack.append(snapshot)
	while ctrl._sandbox_undo_stack.size() > ctrl.UNDO_HISTORY_LIMIT:
		ctrl._sandbox_undo_stack.pop_front()


static func _fail_board_error(ctrl: SgPlayController, error: BoardState.BoardError) -> Variant:
	var code: int = ctrl.ResultCode.BOARD_REJECTED
	var detail: String = ""
	if error != null:
		code = int(ctrl.BOARD_ERROR_RESULTS.get(error.code, ctrl.ResultCode.BOARD_REJECTED))
		detail = error.message
	return ctrl._fail(code, detail)


static func _sync_selection_after_board_change(ctrl: SgPlayController) -> void:
	var active_board: BoardState = ctrl._active_board()
	if ctrl._active_selection_kind() == ctrl.SelectionKind.BOARD:
		var selected_cell: Vector2i = ctrl._active_selected_cell()
		if active_board == null or not active_board.is_in_bounds(selected_cell):
			ctrl.clear_selection()
			return
		if not active_board.has_tile(selected_cell):
			ctrl.clear_selection()
			return
		var tile: Sg.TileState = active_board.get_tile(selected_cell)
		if tile == null or tile.locked:
			ctrl.clear_selection()
	elif ctrl._active_selection_kind() == ctrl.SelectionKind.TRAY:
		if ctrl.is_sandbox_tab():
			if not Sg.is_valid_tile_type(ctrl._active_selected_tray_tile()):
				ctrl.clear_selection()
			return
		var card: SgCardDefinition.CardDefinition = ctrl.current_card()
		if card == null or not card.allowed_tiles.has(ctrl._active_selected_tray_tile()):
			ctrl.clear_selection()


static func _board_matches_initial(ctrl: SgPlayController) -> bool:
	if ctrl._current_index < 0 or ctrl._current_index >= ctrl._entries.size():
		return false
	var initial: BoardState = ctrl._entries[ctrl._current_index].initial_board
	if initial == null:
		return false
	var current_cells: Array[Vector2i] = ctrl._board.get_tile_cells()
	var initial_cells: Array[Vector2i] = initial.get_tile_cells()
	if current_cells != initial_cells:
		return false
	for cell: Vector2i in current_cells:
		var current_tile: Sg.TileState = ctrl._board.get_tile(cell)
		var initial_tile: Sg.TileState = initial.get_tile(cell)
		if current_tile == null or initial_tile == null:
			return false
		if not current_tile.equals(initial_tile):
			return false
	return true
