extends RefCounted

## Internal play-controller helper (FR-5, NFR-4). Stateless functions operate on SgPlayController.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")


static func select_tray_tile(ctrl: SgPlayController, tile_type: int) -> Variant:
	if ctrl.is_sandbox_tab():
		if ctrl._sandbox_board == null:
			return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	elif ctrl._entries.is_empty() or ctrl._board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._is_playback_locked():
		return ctrl._fail(ctrl.ResultCode.PLAYBACK_ACTIVE)
	if not Sg.is_valid_tile_type(tile_type):
		return ctrl._fail(ctrl.ResultCode.INVALID_TILE)
	if not ctrl.is_sandbox_tab():
		var card: SgCardDefinition.CardDefinition = ctrl.current_card()
		if card == null or not card.allowed_tiles.has(tile_type):
			return ctrl._fail(ctrl.ResultCode.TRAY_TILE_NOT_ALLOWED)
	ctrl._set_active_selection_kind(ctrl.SelectionKind.TRAY)
	ctrl._set_active_selected_tray_tile(tile_type)
	ctrl._set_active_selected_cell(Vector2i(-1, -1))
	return ctrl._ok()


static func _cell_rejection(
	ctrl: SgPlayController, active_board: BoardState, cell: Vector2i
) -> Variant:
	if not active_board.is_in_bounds(cell):
		return ctrl._fail(ctrl.ResultCode.OUT_OF_BOUNDS)
	if active_board.is_blocked(cell):
		return ctrl._fail(ctrl.ResultCode.BLOCKED_CELL)
	if active_board.is_fixture(cell):
		return ctrl._fail(ctrl.ResultCode.FIXTURE_CELL)
	return null


static func _tap_cell_guard(
	ctrl: SgPlayController, active_board: BoardState, cell: Vector2i
) -> Variant:
	if ctrl.is_sandbox_tab():
		if active_board == null:
			return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	elif ctrl._entries.is_empty() or active_board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._is_playback_locked():
		return ctrl._fail(ctrl.ResultCode.PLAYBACK_ACTIVE)
	return _cell_rejection(ctrl, active_board, cell)


static func _tap_existing_tile(
	ctrl: SgPlayController, active_board: BoardState, cell: Vector2i
) -> Variant:
	var tile: Sg.TileState = active_board.get_tile(cell)
	if tile == null or tile.locked:
		return ctrl._fail(ctrl.ResultCode.LOCKED_TILE)
	ctrl._set_active_selection_kind(ctrl.SelectionKind.BOARD)
	ctrl._set_active_selected_tray_tile(Sg.NO_TILE_TYPE)
	ctrl._set_active_selected_cell(cell)
	return ctrl._ok()


static func _tap_place_tray(
	ctrl: SgPlayController, active_board: BoardState, cell: Vector2i
) -> Variant:
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.place_tile(
		cell, ctrl._active_selected_tray_tile(), Sg.DEFAULT_ROTATION
	)
	if not error.is_ok():
		return ctrl._fail_board_error(error)
	ctrl._finish_board_mutation(before)
	return ctrl._ok()


static func tap_cell(ctrl: SgPlayController, cell: Vector2i) -> Variant:
	var active_board: BoardState = ctrl._active_board()
	var guard: Variant = _tap_cell_guard(ctrl, active_board, cell)
	if guard != null:
		return guard
	if active_board.has_tile(cell):
		return _tap_existing_tile(ctrl, active_board, cell)
	if ctrl._active_selection_kind() == ctrl.SelectionKind.TRAY:
		return _tap_place_tray(ctrl, active_board, cell)
	return ctrl._fail(ctrl.ResultCode.NO_TRAY_SELECTION)


static func rotate_selected_tile(ctrl: SgPlayController) -> Variant:
	var guard: Variant = ctrl._guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = ctrl._active_board()
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.rotate_tile(ctrl._active_selected_cell())
	if not error.is_ok():
		return ctrl._fail_board_error(error)
	ctrl._finish_board_mutation(before)
	return ctrl._ok()


static func remove_selected_tile(ctrl: SgPlayController) -> Variant:
	var guard: Variant = ctrl._guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = ctrl._active_board()
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.remove_tile(ctrl._active_selected_cell())
	if not error.is_ok():
		return ctrl._fail_board_error(error)
	ctrl._finish_board_mutation(before)
	ctrl.clear_selection()
	return ctrl._ok()


static func toggle_selected_valve(ctrl: SgPlayController) -> Variant:
	var guard: Variant = ctrl._guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = ctrl._active_board()
	var selected_cell: Vector2i = ctrl._active_selected_cell()
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.tile_type != Sg.TileType.VALVE:
		return ctrl._fail(ctrl.ResultCode.NOT_A_VALVE)
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.toggle_valve(selected_cell)
	if not error.is_ok():
		return ctrl._fail_board_error(error)
	ctrl._finish_board_mutation(before)
	return ctrl._ok()


static func switch_selected_filter(ctrl: SgPlayController) -> Variant:
	var guard: Variant = ctrl._guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = ctrl._active_board()
	var selected_cell: Vector2i = ctrl._active_selected_cell()
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.tile_type != Sg.TileType.FILTER:
		return ctrl._fail(ctrl.ResultCode.NOT_A_FILTER)
	var next_channel: int = Sg.CHANNEL_LIGHT
	if tile.filter_channel == Sg.CHANNEL_LIGHT:
		next_channel = Sg.CHANNEL_WATER
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.set_filter_channel(selected_cell, next_channel)
	if not error.is_ok():
		return ctrl._fail_board_error(error)
	ctrl._finish_board_mutation(before)
	return ctrl._ok()


static func undo_depth(ctrl: SgPlayController) -> int:
	if ctrl.is_sandbox_tab():
		return ctrl._sandbox_undo_stack.size()
	return ctrl._undo_stack.size()


static func can_undo(ctrl: SgPlayController) -> bool:
	if ctrl.is_sandbox_tab():
		return not ctrl._sandbox_undo_stack.is_empty()
	return not ctrl._undo_stack.is_empty()


static func undo(ctrl: SgPlayController) -> Variant:
	if ctrl.is_sandbox_tab():
		if ctrl._sandbox_board == null:
			return ctrl._fail(ctrl.ResultCode.NO_CARDS)
		if ctrl._sandbox_playback_status != ctrl.PlaybackStatus.IDLE:
			ctrl._stop_sandbox_playback()
		if ctrl._sandbox_undo_stack.is_empty():
			return ctrl._fail(ctrl.ResultCode.UNDO_EMPTY)
		var previous_sandbox: BoardState = ctrl._sandbox_undo_stack.pop_back()
		ctrl._sandbox_board = previous_sandbox.copy()
		ctrl._sync_selection_after_board_change()
		ctrl._emit_sandbox_changed()
		return ctrl._ok()
	if ctrl._entries.is_empty() or ctrl._board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._playback_status != ctrl.PlaybackStatus.IDLE:
		ctrl._stop_cards_playback()
	if ctrl._undo_stack.is_empty():
		return ctrl._fail(ctrl.ResultCode.UNDO_EMPTY)
	var previous: BoardState = ctrl._undo_stack.pop_back()
	ctrl._board = previous.copy()
	ctrl._sync_selection_after_board_change()
	return ctrl._ok()


static func reset_board(ctrl: SgPlayController) -> Variant:
	if ctrl._entries.is_empty() or ctrl._board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._playback_status != ctrl.PlaybackStatus.IDLE:
		ctrl._stop_cards_playback()
	if ctrl._board_matches_initial():
		ctrl._sync_selection_after_board_change()
		return ctrl._record(
			ctrl._new_result(
				true,
				ctrl.ResultCode.RESET_UNCHANGED,
				ctrl.result_message_key(ctrl.ResultCode.RESET_UNCHANGED),
				""
			)
		)
	var before: BoardState = ctrl._board.copy()
	ctrl._board.reset()
	ctrl._stop_cards_playback()
	ctrl._push_undo_snapshot(before)
	ctrl._sync_selection_after_board_change()
	return ctrl._ok()


static func stop_playback(ctrl: SgPlayController) -> void:
	if ctrl.is_sandbox_tab():
		ctrl._stop_sandbox_playback()
	else:
		ctrl._stop_cards_playback()
