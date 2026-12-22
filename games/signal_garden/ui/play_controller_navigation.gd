extends RefCounted

## Internal play-controller helper (FR-5, NFR-4). Stateless functions operate on SgPlayController.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")


static func select_tab(ctrl: SgPlayController, tab: int) -> Variant:
	if tab != ctrl.Tab.CARDS and tab != ctrl.Tab.SANDBOX:
		return ctrl._fail(ctrl.ResultCode.INVALID_TAB)
	if tab == ctrl._tab:
		return ctrl._ok()
	if tab == ctrl.Tab.SANDBOX:
		# Leaving Cards centralizes hint dismissal for tab buttons, shortcuts, and navigation.
		ctrl._hint_open = false
		ctrl._stop_cards_playback()
	else:
		ctrl._stop_sandbox_playback()
	ctrl._tab = tab
	ctrl.tab_changed.emit(tab)
	return ctrl._ok()


static func _initialize_sandbox_board(ctrl: SgPlayController) -> void:
	var layout: Dictionary = SgSandboxState.defaults()
	ctrl._sandbox_seed = str(layout["seed"])
	var creation: BoardState.CreationResult = SgSandboxState.create_board(layout)
	if creation != null and creation.board != null:
		ctrl._sandbox_board = creation.board


static func load_sandbox_layout(ctrl: SgPlayController, seed: String, tiles: Array) -> Variant:
	var normalized: Dictionary = SgSandboxState.normalize({"seed": seed, "tiles": tiles})
	var creation: BoardState.CreationResult = SgSandboxState.create_board(normalized)
	if (
		creation == null
		or creation.board == null
		or (creation.error != null and not creation.error.is_ok())
	):
		return ctrl._fail(ctrl.ResultCode.BOARD_REJECTED, "sandbox board rejected")
	ctrl._stop_sandbox_playback()
	ctrl._sandbox_seed = str(normalized["seed"])
	ctrl._sandbox_board = creation.board
	ctrl._sandbox_undo_stack.clear()
	ctrl._clear_sandbox_selection()
	ctrl._emit_sandbox_changed()
	return ctrl._ok()


static func set_sandbox_seed(ctrl: SgPlayController, seed: String) -> Variant:
	var resolved: String = SgSandboxState.normalize_seed(seed)
	var fresh: Dictionary = SgSandboxState.default_for_seed(resolved)
	return ctrl.load_sandbox_layout(resolved, fresh["tiles"])


static func next_sandbox_seed(ctrl: SgPlayController) -> Variant:
	return ctrl.set_sandbox_seed(SgSandboxPresets.next_seed(ctrl._sandbox_seed))


static func previous_sandbox_seed(ctrl: SgPlayController) -> Variant:
	return ctrl.set_sandbox_seed(SgSandboxPresets.previous_seed(ctrl._sandbox_seed))


static func clear_sandbox(ctrl: SgPlayController) -> Variant:
	if ctrl._sandbox_board == null:
		return ctrl._ok()
	var cells: Array[Vector2i] = ctrl._sandbox_board.get_tile_cells()
	if cells.is_empty():
		if ctrl._sandbox_playback_status != ctrl.PlaybackStatus.IDLE:
			ctrl._stop_sandbox_playback()
		return ctrl._record(
			ctrl._new_result(
				true,
				ctrl.ResultCode.CLEAR_UNCHANGED,
				ctrl.result_message_key(ctrl.ResultCode.CLEAR_UNCHANGED),
				""
			)
		)
	ctrl._stop_sandbox_playback()
	var before: BoardState = ctrl._sandbox_board.copy()
	for cell: Vector2i in cells:
		ctrl._sandbox_board.remove_tile(cell)
	ctrl._push_sandbox_undo_snapshot(before)
	ctrl._clear_sandbox_selection()
	ctrl._emit_sandbox_changed()
	return ctrl._ok()


static func select_card(ctrl: SgPlayController, index: int) -> Variant:
	if ctrl._entries.is_empty():
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if index < 0 or index >= ctrl._entries.size():
		return ctrl._fail(ctrl.ResultCode.CARD_NOT_FOUND)
	ctrl._activate_index(index)
	return ctrl._ok()


static func next_card(ctrl: SgPlayController) -> Variant:
	if ctrl._entries.is_empty():
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	var next_index: int = 0
	if ctrl._current_index >= 0:
		next_index = (ctrl._current_index + 1) % ctrl._entries.size()
	ctrl._activate_index(next_index)
	return ctrl._ok()


static func previous_card(ctrl: SgPlayController) -> Variant:
	if ctrl._entries.is_empty():
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	var previous_index: int = ctrl._entries.size() - 1
	if ctrl._current_index >= 0:
		previous_index = (ctrl._current_index - 1 + ctrl._entries.size()) % ctrl._entries.size()
	ctrl._activate_index(previous_index)
	return ctrl._ok()


static func select_first_valid_card(ctrl: SgPlayController) -> Variant:
	if ctrl._entries.is_empty():
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	ctrl._activate_index(0)
	ctrl.dismiss_load_error()
	return ctrl._ok()


static func select_next_valid_card(ctrl: SgPlayController) -> Variant:
	if ctrl._entries.is_empty():
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	var next_index: int = 0
	if ctrl._current_index >= 0:
		next_index = (ctrl._current_index + 1) % ctrl._entries.size()
	ctrl._activate_index(next_index)
	ctrl.dismiss_load_error()
	return ctrl._ok()
