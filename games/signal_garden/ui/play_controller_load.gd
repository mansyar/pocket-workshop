extends RefCounted

## Internal play-controller helper (FR-5, NFR-4). Stateless functions operate on SgPlayController.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")


static func load_errors(ctrl: SgPlayController) -> Array[Variant]:
	return ctrl._load_errors.duplicate()


static func active_load_error(ctrl: SgPlayController) -> Variant:
	return ctrl._active_load_error


static func has_load_errors(ctrl: SgPlayController) -> bool:
	return not ctrl._load_errors.is_empty()


static func load_error_count(ctrl: SgPlayController) -> int:
	return ctrl._load_errors.size()


static func active_load_error_index(ctrl: SgPlayController) -> int:
	return ctrl._active_load_error_index


static func active_load_error_position(ctrl: SgPlayController) -> int:
	if ctrl._active_load_error_index < 0:
		return 0
	return ctrl._active_load_error_index + 1


static func load_error_queue_empty_key(ctrl: SgPlayController) -> String:
	return ctrl.KEY_LOAD_ERROR_QUEUE_EMPTY


static func select_load_error(ctrl: SgPlayController, index: int) -> bool:
	if ctrl._load_errors.is_empty():
		ctrl._active_load_error_index = -1
		ctrl._active_load_error = null
		return false
	ctrl._active_load_error_index = posmod(index, ctrl._load_errors.size())
	ctrl._active_load_error = ctrl._load_errors[ctrl._active_load_error_index]
	return true


static func next_load_error(ctrl: SgPlayController) -> bool:
	if ctrl._load_errors.is_empty():
		return false
	return ctrl.select_load_error(ctrl._active_load_error_index + 1)


static func previous_load_error(ctrl: SgPlayController) -> bool:
	if ctrl._load_errors.is_empty():
		return false
	return ctrl.select_load_error(ctrl._active_load_error_index - 1)


static func empty_state_key(ctrl: SgPlayController) -> String:
	if ctrl._entries.is_empty():
		return ctrl.KEY_LOAD_ERROR_NO_CARDS
	return ""


static func load_error_message_key(ctrl: SgPlayController) -> String:
	if ctrl._entries.is_empty():
		return ctrl.KEY_LOAD_ERROR_NO_CARDS
	if ctrl._load_errors.size() > 1:
		return ctrl.KEY_LOAD_ERROR_MULTIPLE
	if ctrl._active_load_error != null:
		return ctrl._active_load_error.error_key
	if not ctrl._load_errors.is_empty():
		return ctrl._load_errors[0].error_key
	return ""


static func dismiss_load_error(ctrl: SgPlayController) -> void:
	ctrl._load_errors.clear()
	ctrl._active_load_error = null
	ctrl._active_load_error_index = -1


static func _discover_card_paths(dir_path: String) -> Array[String]:
	var result: Array[String] = []
	if not DirAccess.dir_exists_absolute(dir_path):
		return result
	var names: PackedStringArray = DirAccess.get_files_at(dir_path)
	var card_names: Array[String] = []
	for name: String in names:
		if name.ends_with(".json"):
			card_names.append(name)
	card_names.sort()
	for name: String in card_names:
		result.append(dir_path.path_join(name))
	return result


static func _parse_error(ctrl: SgPlayController, path: String, errors: Array) -> Variant:
	var load_error: Variant = ctrl.CardLoadError.new()
	load_error.path = path
	load_error.stage = ctrl.LoadStage.PARSE
	load_error.error_key = ctrl.KEY_LOAD_ERROR_CARD
	for error: Variant in errors:
		load_error.errors.append(
			{"code": error.code, "field": error.path, "message": error.message}
		)
	return load_error


static func _board_error(ctrl: SgPlayController, path: String, creation: Variant) -> Variant:
	var load_error: Variant = ctrl.CardLoadError.new()
	load_error.path = path
	load_error.stage = ctrl.LoadStage.BOARD
	load_error.error_key = ctrl.KEY_LOAD_ERROR_BOARD
	var code: int = 0
	var message: String = "board could not be created"
	if creation != null and creation.error != null:
		code = creation.error.code
		message = creation.error.message
	load_error.errors.append({"code": code, "field": "", "message": message})
	return load_error


static func _new_card_entry(
	ctrl: SgPlayController, path: String, card: Variant, initial_board: BoardState
) -> Variant:
	var entry: Variant = ctrl.CardEntry.new()
	entry.path = path
	entry.card = card
	entry.initial_board = initial_board
	return entry


static func _load_cards(ctrl: SgPlayController, paths: Array[String]) -> void:
	for path: String in paths:
		var parsed: SgCardDefinition.ParseResult = SgCardDefinition.load_file(path)
		if not parsed.is_ok() or parsed.card == null:
			ctrl._load_errors.append(ctrl._parse_error(path, parsed.errors))
			continue
		var card: SgCardDefinition.CardDefinition = parsed.card
		var creation: BoardState.CreationResult = card.create_board()
		if creation == null or creation.board == null:
			ctrl._load_errors.append(ctrl._board_error(path, creation))
			continue
		if creation.error != null and not creation.error.is_ok():
			ctrl._load_errors.append(ctrl._board_error(path, creation))
			continue
		var entry: Variant = ctrl._new_card_entry(path, card, creation.board.copy())
		ctrl._entries.append(entry)
	ctrl._active_load_error_index = -1
	if not ctrl._load_errors.is_empty():
		ctrl._active_load_error_index = 0
		ctrl._active_load_error = ctrl._load_errors[0]
	if not ctrl._entries.is_empty():
		ctrl._activate_index(0)
