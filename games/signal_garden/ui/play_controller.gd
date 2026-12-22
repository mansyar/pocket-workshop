# gdlint: disable=max-public-methods,max-returns,max-file-lines
class_name SgPlayController
extends RefCounted

## Pure play controller for Signal Garden: card loading, navigation, tile editing,
## undo/reset, Grow playback, hint, and in-memory accessibility flags.
## No scene tree, timers, input singletons, RNG, writes, or Engine side effects.

signal card_completed(card_id: String, postcard_id: String)
signal card_changed(card_id: String)
signal tab_changed(tab: int)
signal sandbox_changed(seed: String, layout: Dictionary)

enum Tab { CARDS, SANDBOX }
enum SelectionKind { NONE, TRAY, BOARD }
enum PlaybackStatus { IDLE, PLAYING, PAUSED, COMPLETED }
enum LoadStage { PARSE, BOARD }
enum ShortcutAction { NONE, GROW, UNDO, HINT }

enum ResultCode {
	OK,
	PLAYBACK_ACTIVE,
	INVALID_TAB,
	NO_CARDS,
	CARD_NOT_FOUND,
	TRAY_TILE_NOT_ALLOWED,
	INVALID_TILE,
	OUT_OF_BOUNDS,
	BLOCKED_CELL,
	FIXTURE_CELL,
	LOCKED_TILE,
	NO_TRAY_SELECTION,
	NO_CELL_SELECTION,
	STALE_SELECTION,
	EMPTY_CELL,
	NOT_A_VALVE,
	NOT_A_FILTER,
	UNDO_EMPTY,
	UNKNOWN_SHORTCUT,
	BOARD_REJECTED,
	RESET_UNCHANGED,
	CLEAR_UNCHANGED,
	NOT_PLAYING,
}

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BenchRegistryCore := preload("res://common/core/bench_registry.gd")

const CARDS_DIR: String = "res://games/signal_garden/data/cards"
const CARD_FILE_SUFFIX: String = ".json"
const UNDO_HISTORY_LIMIT: int = 12
const SANDBOX_TICK_CAP: int = 64
const FALLBACK_HINT_ICON: String = "hint"
const KNOWN_HINT_ICONS: Array[String] = [
	"hint",
	"hint.elbow",
	"hint.straight",
	"hint.splitter",
	"hint.filter",
	"hint.valve",
	"hint.delay",
	"hint.gate",
	"hint.bridge",
]

const KEY_TAB_CARDS: String = "SG_TAB_CARDS"
const KEY_TAB_SANDBOX: String = "SG_TAB_SANDBOX"
const KEY_LABEL_CARD_PROGRESS: String = "SG_LABEL_CARD_PROGRESS"
const KEY_LABEL_TICK: String = "SG_LABEL_TICK"
const KEY_LABEL_TRAY: String = "SG_LABEL_TRAY"
const KEY_LABEL_SEED_NOTE: String = "SG_LABEL_SEED_NOTE"
const KEY_ACTION_GROW: String = "SG_ACTION_GROW"
const KEY_ACTION_GROW_AGAIN: String = "SG_ACTION_GROW_AGAIN"
const KEY_ACTION_PAUSE: String = "SG_ACTION_PAUSE"
const KEY_ACTION_RESUME: String = "SG_ACTION_RESUME"
const KEY_ACTION_UNDO: String = "SG_ACTION_UNDO"
const KEY_ACTION_RESET: String = "SG_ACTION_RESET"
const KEY_ACTION_HINT: String = "SG_ACTION_HINT"
const KEY_ACTION_CLOSE: String = "SG_ACTION_CLOSE"
const KEY_ACTION_CONTINUE: String = "SG_ACTION_CONTINUE"
const KEY_ACTION_NEXT_CARD: String = "SG_ACTION_NEXT_CARD"
const KEY_ACTION_PREVIOUS_CARD: String = "SG_ACTION_PREVIOUS_CARD"
const KEY_ACTION_ROTATE: String = "SG_ACTION_ROTATE"
const KEY_ACTION_REMOVE: String = "SG_ACTION_REMOVE"
const KEY_ACTION_OPEN_VALVE: String = "SG_ACTION_OPEN_VALVE"
const KEY_ACTION_CLOSE_VALVE: String = "SG_ACTION_CLOSE_VALVE"
const KEY_ACTION_SWITCH_FILTER: String = "SG_ACTION_SWITCH_FILTER"
const KEY_CHANNEL_WATER: String = "SG_CHANNEL_WATER"
const KEY_CHANNEL_LIGHT: String = "SG_CHANNEL_LIGHT"
const KEY_STATUS_READY: String = "SG_STATUS_READY"
const KEY_STATUS_PLAYING: String = "SG_STATUS_PLAYING"
const KEY_STATUS_PAUSED: String = "SG_STATUS_PAUSED"
const KEY_STATUS_COMPLETED: String = "SG_STATUS_COMPLETED"
const KEY_STATUS_NEEDS_BLOOM: String = "SG_STATUS_NEEDS_BLOOM"
const KEY_STATUS_KEEP_CLOSED: String = "SG_STATUS_KEEP_CLOSED"
const KEY_STATUS_TOO_MANY_TILES: String = "SG_STATUS_TOO_MANY_TILES"
const KEY_STATUS_LAYOUT_CHANGED: String = "SG_STATUS_LAYOUT_CHANGED"
const KEY_STATUS_NOT_READY: String = "SG_STATUS_NOT_READY"
const KEY_STATUS_SANDBOX_SETTLED: String = "SG_STATUS_SANDBOX_SETTLED"
const KEY_COMPLETION_TITLE: String = "SG_COMPLETION_TITLE"
const KEY_COMPLETION_NOTE: String = "SG_COMPLETION_NOTE"
const KEY_COMPLETION_POSTCARD_SAVED: String = "SG_COMPLETION_POSTCARD_SAVED"
const KEY_HINT_TITLE: String = "SG_HINT_TITLE"
const KEY_HINT_ICON_LABEL: String = "SG_HINT_ICON_LABEL"
const KEY_ACCESS_TITLE: String = "SG_ACCESS_TITLE"
const KEY_ACCESS_REDUCED_MOTION: String = "SG_ACCESS_REDUCED_MOTION"
const KEY_ACCESS_SIGNAL_LABELS: String = "SG_ACCESS_SIGNAL_LABELS"
const KEY_LOAD_ERROR_CARD: String = "SG_LOAD_ERROR_CARD"
const KEY_LOAD_ERROR_BOARD: String = "SG_LOAD_ERROR_BOARD"
const KEY_LOAD_ERROR_NO_CARDS: String = "SG_LOAD_ERROR_NO_CARDS"
const KEY_LOAD_ERROR_MULTIPLE: String = "SG_LOAD_ERROR_MULTIPLE"
const KEY_LOAD_ERROR_QUEUE_EMPTY: String = "SG_LOAD_ERROR_QUEUE_EMPTY"
const KEY_LOAD_ERROR_QUEUE_POSITION: String = "SG_LOAD_ERROR_QUEUE_POSITION"
const KEY_LOAD_ERROR_QUEUE_ITEM: String = "SG_LOAD_ERROR_QUEUE_ITEM"
const KEY_ACTION_PREVIOUS_LOAD_ISSUE: String = "SG_ACTION_PREVIOUS_LOAD_ISSUE"
const KEY_ACTION_NEXT_LOAD_ISSUE: String = "SG_ACTION_NEXT_LOAD_ISSUE"
const KEY_RESULT_PLAYBACK_ACTIVE: String = "SG_RESULT_PLAYBACK_ACTIVE"
const KEY_RESULT_INVALID_TAB: String = "SG_RESULT_INVALID_TAB"
const KEY_RESULT_NO_CARDS: String = "SG_RESULT_NO_CARDS"
const KEY_RESULT_CARD_NOT_FOUND: String = "SG_RESULT_CARD_NOT_FOUND"
const KEY_RESULT_TRAY_TILE_NOT_ALLOWED: String = "SG_RESULT_TRAY_TILE_NOT_ALLOWED"
const KEY_RESULT_INVALID_TILE: String = "SG_RESULT_INVALID_TILE"
const KEY_RESULT_OUT_OF_BOUNDS: String = "SG_RESULT_OUT_OF_BOUNDS"
const KEY_RESULT_BLOCKED_CELL: String = "SG_RESULT_BLOCKED_CELL"
const KEY_RESULT_FIXTURE_CELL: String = "SG_RESULT_FIXTURE_CELL"
const KEY_RESULT_LOCKED_TILE: String = "SG_RESULT_LOCKED_TILE"
const KEY_RESULT_NO_TRAY_SELECTION: String = "SG_RESULT_NO_TRAY_SELECTION"
const KEY_RESULT_NO_CELL_SELECTION: String = "SG_RESULT_NO_CELL_SELECTION"
const KEY_RESULT_STALE_SELECTION: String = "SG_RESULT_STALE_SELECTION"
const KEY_RESULT_EMPTY_CELL: String = "SG_RESULT_EMPTY_CELL"
const KEY_RESULT_NOT_A_VALVE: String = "SG_RESULT_NOT_A_VALVE"
const KEY_RESULT_NOT_A_FILTER: String = "SG_RESULT_NOT_A_FILTER"
const KEY_RESULT_UNDO_EMPTY: String = "SG_RESULT_UNDO_EMPTY"
const KEY_RESULT_UNKNOWN_SHORTCUT: String = "SG_RESULT_UNKNOWN_SHORTCUT"
const KEY_RESULT_NOT_PLAYING: String = "SG_RESULT_NOT_PLAYING"
const KEY_RESULT_BOARD_REJECTED: String = "SG_RESULT_BOARD_REJECTED"
const KEY_RESULT_RESET_UNCHANGED: String = "SG_RESULT_RESET_UNCHANGED"
const KEY_RESULT_CLEAR_UNCHANGED: String = "SG_RESULT_CLEAR_UNCHANGED"
const KEY_TILE_STRAIGHT: String = "SG_TILE_STRAIGHT"
const KEY_TILE_ELBOW: String = "SG_TILE_ELBOW"
const KEY_TILE_SPLITTER: String = "SG_TILE_SPLITTER"
const KEY_TILE_BRIDGE: String = "SG_TILE_BRIDGE"
const KEY_TILE_VALVE: String = "SG_TILE_VALVE"
const KEY_TILE_DELAY: String = "SG_TILE_DELAY"
const KEY_TILE_FILTER: String = "SG_TILE_FILTER"
const KEY_TILE_GATE: String = "SG_TILE_GATE"

const RESULT_MESSAGE_KEYS: Dictionary = {
	ResultCode.OK: "",
	ResultCode.PLAYBACK_ACTIVE: KEY_RESULT_PLAYBACK_ACTIVE,
	ResultCode.INVALID_TAB: KEY_RESULT_INVALID_TAB,
	ResultCode.NO_CARDS: KEY_RESULT_NO_CARDS,
	ResultCode.CARD_NOT_FOUND: KEY_RESULT_CARD_NOT_FOUND,
	ResultCode.TRAY_TILE_NOT_ALLOWED: KEY_RESULT_TRAY_TILE_NOT_ALLOWED,
	ResultCode.INVALID_TILE: KEY_RESULT_INVALID_TILE,
	ResultCode.OUT_OF_BOUNDS: KEY_RESULT_OUT_OF_BOUNDS,
	ResultCode.BLOCKED_CELL: KEY_RESULT_BLOCKED_CELL,
	ResultCode.FIXTURE_CELL: KEY_RESULT_FIXTURE_CELL,
	ResultCode.LOCKED_TILE: KEY_RESULT_LOCKED_TILE,
	ResultCode.NO_TRAY_SELECTION: KEY_RESULT_NO_TRAY_SELECTION,
	ResultCode.NO_CELL_SELECTION: KEY_RESULT_NO_CELL_SELECTION,
	ResultCode.STALE_SELECTION: KEY_RESULT_STALE_SELECTION,
	ResultCode.EMPTY_CELL: KEY_RESULT_EMPTY_CELL,
	ResultCode.NOT_A_VALVE: KEY_RESULT_NOT_A_VALVE,
	ResultCode.NOT_A_FILTER: KEY_RESULT_NOT_A_FILTER,
	ResultCode.UNDO_EMPTY: KEY_RESULT_UNDO_EMPTY,
	ResultCode.UNKNOWN_SHORTCUT: KEY_RESULT_UNKNOWN_SHORTCUT,
	ResultCode.BOARD_REJECTED: KEY_RESULT_BOARD_REJECTED,
	ResultCode.RESET_UNCHANGED: KEY_RESULT_RESET_UNCHANGED,
	ResultCode.CLEAR_UNCHANGED: KEY_RESULT_CLEAR_UNCHANGED,
	ResultCode.NOT_PLAYING: KEY_RESULT_NOT_PLAYING,
}

const TILE_LABEL_KEYS: Dictionary = {
	Sg.TileType.STRAIGHT: KEY_TILE_STRAIGHT,
	Sg.TileType.ELBOW: KEY_TILE_ELBOW,
	Sg.TileType.SPLITTER: KEY_TILE_SPLITTER,
	Sg.TileType.BRIDGE: KEY_TILE_BRIDGE,
	Sg.TileType.VALVE: KEY_TILE_VALVE,
	Sg.TileType.DELAY: KEY_TILE_DELAY,
	Sg.TileType.FILTER: KEY_TILE_FILTER,
	Sg.TileType.GATE: KEY_TILE_GATE,
}

const BOARD_ERROR_RESULTS: Dictionary = {
	Sg.ErrorCode.OUT_OF_BOUNDS: ResultCode.OUT_OF_BOUNDS,
	Sg.ErrorCode.BLOCKED_CELL: ResultCode.BLOCKED_CELL,
	Sg.ErrorCode.FIXTURE_CELL: ResultCode.FIXTURE_CELL,
	Sg.ErrorCode.EMPTY_CELL: ResultCode.EMPTY_CELL,
	Sg.ErrorCode.LOCKED_TILE: ResultCode.LOCKED_TILE,
	Sg.ErrorCode.DISALLOWED_TILE_TYPE: ResultCode.TRAY_TILE_NOT_ALLOWED,
	Sg.ErrorCode.INVALID_TILE_TYPE: ResultCode.INVALID_TILE,
	Sg.ErrorCode.NOT_A_VALVE: ResultCode.NOT_A_VALVE,
	Sg.ErrorCode.NOT_A_FILTER: ResultCode.NOT_A_FILTER,
}

const FAILURE_MESSAGE_KEYS: Dictionary = {
	CardValidator.FailureCode.INVALID_ARGUMENT: KEY_STATUS_LAYOUT_CHANGED,
	CardValidator.FailureCode.DIMENSION_MISMATCH: KEY_STATUS_LAYOUT_CHANGED,
	CardValidator.FailureCode.BLOCKED_CELL_MISMATCH: KEY_STATUS_LAYOUT_CHANGED,
	CardValidator.FailureCode.SOURCE_FIXTURE_MISMATCH: KEY_STATUS_LAYOUT_CHANGED,
	CardValidator.FailureCode.FLOWER_FIXTURE_MISMATCH: KEY_STATUS_LAYOUT_CHANGED,
	CardValidator.FailureCode.LOCKED_TILE_MISMATCH: KEY_STATUS_LAYOUT_CHANGED,
	CardValidator.FailureCode.DISALLOWED_TILE_TYPE: KEY_STATUS_LAYOUT_CHANGED,
	CardValidator.FailureCode.MAX_TILES_EXCEEDED: KEY_STATUS_TOO_MANY_TILES,
	CardValidator.FailureCode.BLOOM_TARGET_NOT_BLOOMED: KEY_STATUS_NEEDS_BLOOM,
	CardValidator.FailureCode.KEEP_CLOSED_BLOOMED: KEY_STATUS_KEEP_CLOSED,
}


class ActionResult:
	extends RefCounted
	var ok: bool = false
	var code: int = ResultCode.OK
	var message_key: String = ""
	var detail: String = ""

	func _init(
		p_ok: bool = false,
		p_code: int = ResultCode.OK,
		p_message_key: String = "",
		p_detail: String = ""
	) -> void:
		ok = p_ok
		code = p_code
		message_key = p_message_key
		detail = p_detail


class CardLoadError:
	extends RefCounted
	var path: String = ""
	var stage: int = LoadStage.PARSE
	var error_key: String = KEY_LOAD_ERROR_CARD
	var errors: Array[Dictionary] = []


class CardEntry:
	extends RefCounted
	var path: String = ""
	var card: SgCardDefinition.CardDefinition = null
	var initial_board: BoardState = null


var _entries: Array[CardEntry] = []
var _load_errors: Array[CardLoadError] = []
var _active_load_error: CardLoadError = null
var _active_load_error_index: int = -1
var _current_index: int = -1
var _board: BoardState = null
var _tab: int = Tab.CARDS
var _last_result: ActionResult = ActionResult.new(true)
var _sandbox_last_result: ActionResult = ActionResult.new(true)
var _validator: Callable = Callable()
var _selection_kind: int = SelectionKind.NONE
var _selected_tray_tile: int = Sg.NO_TILE_TYPE
var _selected_cell: Vector2i = Vector2i(-1, -1)
var _undo_stack: Array[BoardState] = []
var _playback_status: int = PlaybackStatus.IDLE
var _playback_ticks: Array[SgSimulation.TickTrace] = []
var _playback_tick_index: int = 0
var _playback_events: Array[SgSimulation.TraceEvent] = []
var _validation: CardValidator.ValidationResult = null
var _run_result: SgSimulation.RunResult = null
var _status_key: String = KEY_STATUS_READY
var _validation_key: String = KEY_STATUS_READY
var _hint_open: bool = false
var _reduced_motion: bool = false
var _signal_labels: bool = false
var _completion_emitted: bool = false
var _completion_hook: PostcardCompletionHook = null
var _sandbox_seed: String = SgSandboxPresets.default_seed()
var _sandbox_board: BoardState = null
var _sandbox_undo_stack: Array[BoardState] = []
var _sandbox_selection_kind: int = SelectionKind.NONE
var _sandbox_selected_tray_tile: int = Sg.NO_TILE_TYPE
var _sandbox_selected_cell: Vector2i = Vector2i(-1, -1)
var _sandbox_playback_status: int = PlaybackStatus.IDLE
var _sandbox_playback_ticks: Array[SgSimulation.TickTrace] = []
var _sandbox_playback_tick_index: int = 0
var _sandbox_playback_events: Array[SgSimulation.TraceEvent] = []
var _sandbox_run_result: SgSimulation.RunResult = null
var _sandbox_status_key: String = KEY_STATUS_READY


func _init(
	card_paths: Array = [], validator: Callable = Callable(), discover_when_empty: bool = true
) -> void:
	_validator = validator
	_initialize_sandbox_board()
	var paths: Array[String] = []
	if card_paths.is_empty():
		if discover_when_empty:
			paths = discover_card_paths()
	else:
		for item: Variant in card_paths:
			paths.append(str(item))
	_load_cards(paths)


func _initialize_sandbox_board() -> void:
	var layout: Dictionary = SgSandboxState.defaults()
	_sandbox_seed = str(layout["seed"])
	var creation: BoardState.CreationResult = SgSandboxState.create_board(layout)
	if creation != null and creation.board != null:
		_sandbox_board = creation.board


static func discover_card_paths(dir_path: String = CARDS_DIR) -> Array[String]:
	var result: Array[String] = []
	if not DirAccess.dir_exists_absolute(dir_path):
		return result
	var names: PackedStringArray = DirAccess.get_files_at(dir_path)
	var card_names: Array[String] = []
	for name: String in names:
		if name.ends_with(CARD_FILE_SUFFIX):
			card_names.append(name)
	card_names.sort()
	for name: String in card_names:
		result.append(dir_path.path_join(name))
	return result


static func result_message_key(code: int) -> String:
	return str(RESULT_MESSAGE_KEYS.get(code, ""))


static func tile_label_key(tile_type: int) -> String:
	return str(TILE_LABEL_KEYS.get(tile_type, ""))


static func channel_label_key(channel: int) -> String:
	if channel == Sg.CHANNEL_WATER:
		return KEY_CHANNEL_WATER
	if channel == Sg.CHANNEL_LIGHT:
		return KEY_CHANNEL_LIGHT
	return ""


static func failure_message_key(code: int) -> String:
	return str(FAILURE_MESSAGE_KEYS.get(code, KEY_STATUS_NOT_READY))


func _load_cards(paths: Array[String]) -> void:
	for path: String in paths:
		var parsed: SgCardDefinition.ParseResult = SgCardDefinition.load_file(path)
		if not parsed.is_ok() or parsed.card == null:
			_load_errors.append(_parse_error(path, parsed.errors))
			continue
		var card: SgCardDefinition.CardDefinition = parsed.card
		var creation: BoardState.CreationResult = card.create_board()
		if creation == null or creation.board == null:
			_load_errors.append(_board_error(path, creation))
			continue
		if creation.error != null and not creation.error.is_ok():
			_load_errors.append(_board_error(path, creation))
			continue
		var entry: CardEntry = CardEntry.new()
		entry.path = path
		entry.card = card
		entry.initial_board = creation.board.copy()
		_entries.append(entry)
	_active_load_error_index = -1
	if not _load_errors.is_empty():
		_active_load_error_index = 0
		_active_load_error = _load_errors[0]
	if not _entries.is_empty():
		_activate_index(0)


func _parse_error(path: String, errors: Array[SgCardDefinition.CardError]) -> CardLoadError:
	var load_error: CardLoadError = CardLoadError.new()
	load_error.path = path
	load_error.stage = LoadStage.PARSE
	load_error.error_key = KEY_LOAD_ERROR_CARD
	for error: SgCardDefinition.CardError in errors:
		load_error.errors.append(
			{"code": error.code, "field": error.path, "message": error.message}
		)
	return load_error


func _board_error(path: String, creation: BoardState.CreationResult) -> CardLoadError:
	var load_error: CardLoadError = CardLoadError.new()
	load_error.path = path
	load_error.stage = LoadStage.BOARD
	load_error.error_key = KEY_LOAD_ERROR_BOARD
	var code: int = 0
	var message: String = "board could not be created"
	if creation != null and creation.error != null:
		code = creation.error.code
		message = creation.error.message
	load_error.errors.append({"code": code, "field": "", "message": message})
	return load_error


func _activate_index(index: int) -> void:
	_stop_cards_playback()
	_current_index = index
	var entry: CardEntry = _entries[index]
	_board = entry.initial_board.copy()
	_undo_stack.clear()
	clear_selection()
	_hint_open = false
	if entry.card != null:
		card_changed.emit(entry.card.id)


func _record(result: ActionResult) -> ActionResult:
	if is_sandbox_tab():
		_sandbox_last_result = result
	else:
		_last_result = result
	return result


func _ok(detail: String = "") -> ActionResult:
	return _record(ActionResult.new(true, ResultCode.OK, "", detail))


func _fail(code: int, detail: String = "") -> ActionResult:
	return _record(ActionResult.new(false, code, result_message_key(code), detail))


func card_count() -> int:
	return _entries.size()


func has_valid_cards() -> bool:
	return not _entries.is_empty()


func card_at(index: int) -> SgCardDefinition.CardDefinition:
	if index < 0 or index >= _entries.size():
		return null
	return _entries[index].card


func card_path_at(index: int) -> String:
	if index < 0 or index >= _entries.size():
		return ""
	return _entries[index].path


func current_card() -> SgCardDefinition.CardDefinition:
	return card_at(_current_index)


func current_card_index() -> int:
	return _current_index


func current_card_path() -> String:
	return card_path_at(_current_index)


func card_index_by_id(card_id: String) -> int:
	var wanted: String = card_id.strip_edges()
	if wanted.is_empty():
		return -1
	for index: int in range(_entries.size()):
		var entry: CardEntry = _entries[index]
		if entry.card != null and entry.card.id == wanted:
			return index
	return -1


func board() -> BoardState:
	if is_sandbox_tab():
		return _sandbox_board
	return _board


func sandbox_seed() -> String:
	return _sandbox_seed


func sandbox_title_key() -> String:
	return str(SgSandboxPresets.get_preset(_sandbox_seed).get("title_key", ""))


func sandbox_note_key() -> String:
	return str(SgSandboxPresets.get_preset(_sandbox_seed).get("note_key", ""))


func sandbox_board() -> BoardState:
	return _sandbox_board


func sandbox_layout() -> Dictionary:
	var encoded: Dictionary = SgSandboxState.encode_board(_sandbox_seed, _sandbox_board)
	return SgSandboxState.normalize(encoded)


func _active_board() -> BoardState:
	if is_sandbox_tab():
		return _sandbox_board
	return _board


func _active_selection_kind() -> int:
	if is_sandbox_tab():
		return _sandbox_selection_kind
	return _selection_kind


func _set_active_selection_kind(kind: int) -> void:
	if is_sandbox_tab():
		_sandbox_selection_kind = kind
	else:
		_selection_kind = kind


func _active_selected_tray_tile() -> int:
	if is_sandbox_tab():
		return _sandbox_selected_tray_tile
	return _selected_tray_tile


func _set_active_selected_tray_tile(tile_type: int) -> void:
	if is_sandbox_tab():
		_sandbox_selected_tray_tile = tile_type
	else:
		_selected_tray_tile = tile_type


func _active_selected_cell() -> Vector2i:
	if is_sandbox_tab():
		return _sandbox_selected_cell
	return _selected_cell


func _set_active_selected_cell(cell: Vector2i) -> void:
	if is_sandbox_tab():
		_sandbox_selected_cell = cell
	else:
		_selected_cell = cell


func _active_playback_status() -> int:
	if is_sandbox_tab():
		return _sandbox_playback_status
	return _playback_status


func _clear_sandbox_selection() -> void:
	_sandbox_selection_kind = SelectionKind.NONE
	_sandbox_selected_tray_tile = Sg.NO_TILE_TYPE
	_sandbox_selected_cell = Vector2i(-1, -1)


func _emit_sandbox_changed() -> void:
	sandbox_changed.emit(_sandbox_seed, sandbox_layout())


func current_tab() -> int:
	return _tab


func is_sandbox_tab() -> bool:
	return _tab == Tab.SANDBOX


func load_errors() -> Array[CardLoadError]:
	return _load_errors.duplicate()


func active_load_error() -> CardLoadError:
	return _active_load_error


func has_load_errors() -> bool:
	return not _load_errors.is_empty()


func load_error_count() -> int:
	return _load_errors.size()


func active_load_error_index() -> int:
	return _active_load_error_index


func active_load_error_position() -> int:
	if _active_load_error_index < 0:
		return 0
	return _active_load_error_index + 1


func load_error_queue_empty_key() -> String:
	return KEY_LOAD_ERROR_QUEUE_EMPTY


func select_load_error(index: int) -> bool:
	if _load_errors.is_empty():
		_active_load_error_index = -1
		_active_load_error = null
		return false
	_active_load_error_index = posmod(index, _load_errors.size())
	_active_load_error = _load_errors[_active_load_error_index]
	return true


func next_load_error() -> bool:
	if _load_errors.is_empty():
		return false
	return select_load_error(_active_load_error_index + 1)


func previous_load_error() -> bool:
	if _load_errors.is_empty():
		return false
	return select_load_error(_active_load_error_index - 1)


func empty_state_key() -> String:
	if _entries.is_empty():
		return KEY_LOAD_ERROR_NO_CARDS
	return ""


func load_error_message_key() -> String:
	if _entries.is_empty():
		return KEY_LOAD_ERROR_NO_CARDS
	if _load_errors.size() > 1:
		return KEY_LOAD_ERROR_MULTIPLE
	if _active_load_error != null:
		return _active_load_error.error_key
	if not _load_errors.is_empty():
		return _load_errors[0].error_key
	return ""


func last_result() -> ActionResult:
	if is_sandbox_tab():
		return _sandbox_last_result
	return _last_result


func dismiss_load_error() -> void:
	_load_errors.clear()
	_active_load_error = null
	_active_load_error_index = -1


func select_tab(tab: int) -> ActionResult:
	if tab != Tab.CARDS and tab != Tab.SANDBOX:
		return _fail(ResultCode.INVALID_TAB)
	if tab == _tab:
		return _ok()
	if tab == Tab.SANDBOX:
		# Leaving Cards centralizes hint dismissal for tab buttons, shortcuts, and navigation.
		_hint_open = false
		_stop_cards_playback()
	else:
		_stop_sandbox_playback()
	_tab = tab
	tab_changed.emit(tab)
	return _ok()


func load_sandbox_layout(seed: String, tiles: Array) -> ActionResult:
	var normalized: Dictionary = SgSandboxState.normalize({"seed": seed, "tiles": tiles})
	var creation: BoardState.CreationResult = SgSandboxState.create_board(normalized)
	if (
		creation == null
		or creation.board == null
		or (creation.error != null and not creation.error.is_ok())
	):
		return _fail(ResultCode.BOARD_REJECTED, "sandbox board rejected")
	_stop_sandbox_playback()
	_sandbox_seed = str(normalized["seed"])
	_sandbox_board = creation.board
	_sandbox_undo_stack.clear()
	_clear_sandbox_selection()
	_emit_sandbox_changed()
	return _ok()


func set_sandbox_seed(seed: String) -> ActionResult:
	var resolved: String = SgSandboxState.normalize_seed(seed)
	var fresh: Dictionary = SgSandboxState.default_for_seed(resolved)
	return load_sandbox_layout(resolved, fresh["tiles"])


func next_sandbox_seed() -> ActionResult:
	return set_sandbox_seed(SgSandboxPresets.next_seed(_sandbox_seed))


func previous_sandbox_seed() -> ActionResult:
	return set_sandbox_seed(SgSandboxPresets.previous_seed(_sandbox_seed))


func clear_sandbox() -> ActionResult:
	if _sandbox_board == null:
		return _ok()
	var cells: Array[Vector2i] = _sandbox_board.get_tile_cells()
	if cells.is_empty():
		if _sandbox_playback_status != PlaybackStatus.IDLE:
			_stop_sandbox_playback()
		return _record(
			ActionResult.new(
				true, ResultCode.CLEAR_UNCHANGED, result_message_key(ResultCode.CLEAR_UNCHANGED), ""
			)
		)
	_stop_sandbox_playback()
	var before: BoardState = _sandbox_board.copy()
	for cell: Vector2i in cells:
		_sandbox_board.remove_tile(cell)
	_push_sandbox_undo_snapshot(before)
	_clear_sandbox_selection()
	_emit_sandbox_changed()
	return _ok()


func select_card(index: int) -> ActionResult:
	if _entries.is_empty():
		return _fail(ResultCode.NO_CARDS)
	if index < 0 or index >= _entries.size():
		return _fail(ResultCode.CARD_NOT_FOUND)
	_activate_index(index)
	return _ok()


func next_card() -> ActionResult:
	if _entries.is_empty():
		return _fail(ResultCode.NO_CARDS)
	var next_index: int = 0
	if _current_index >= 0:
		next_index = (_current_index + 1) % _entries.size()
	_activate_index(next_index)
	return _ok()


func previous_card() -> ActionResult:
	if _entries.is_empty():
		return _fail(ResultCode.NO_CARDS)
	var previous_index: int = _entries.size() - 1
	if _current_index >= 0:
		previous_index = (_current_index - 1 + _entries.size()) % _entries.size()
	_activate_index(previous_index)
	return _ok()


func select_first_valid_card() -> ActionResult:
	if _entries.is_empty():
		return _fail(ResultCode.NO_CARDS)
	_activate_index(0)
	dismiss_load_error()
	return _ok()


func select_next_valid_card() -> ActionResult:
	if _entries.is_empty():
		return _fail(ResultCode.NO_CARDS)
	var next_index: int = 0
	if _current_index >= 0:
		next_index = (_current_index + 1) % _entries.size()
	_activate_index(next_index)
	dismiss_load_error()
	return _ok()


func tray_tiles() -> Array[int]:
	var tiles: Array[int] = []
	if is_sandbox_tab():
		tiles.assign(Sg.all_tile_types())
		return tiles
	var card: SgCardDefinition.CardDefinition = current_card()
	if card == null:
		return tiles
	tiles.assign(card.allowed_tiles)
	return tiles


func selection_kind() -> int:
	return _active_selection_kind()


func has_selection() -> bool:
	return _active_selection_kind() != SelectionKind.NONE


func selected_tray_tile() -> int:
	return _active_selected_tray_tile()


func selected_cell() -> Vector2i:
	return _active_selected_cell()


func is_tray_tile_selected(tile_type: int) -> bool:
	return (
		_active_selection_kind() == SelectionKind.TRAY and _active_selected_tray_tile() == tile_type
	)


func is_cell_selected(cell: Vector2i) -> bool:
	return _active_selection_kind() == SelectionKind.BOARD and _active_selected_cell() == cell


func clear_selection() -> void:
	if is_sandbox_tab():
		_clear_sandbox_selection()
		return
	_selection_kind = SelectionKind.NONE
	_selected_tray_tile = Sg.NO_TILE_TYPE
	_selected_cell = Vector2i(-1, -1)


func is_playback_blocking_edits() -> bool:
	return _is_playback_locked()


func can_edit() -> bool:
	if is_sandbox_tab():
		return _sandbox_board != null and not _is_playback_locked()
	return current_card() != null and _board != null and not _is_playback_locked()


func can_rotate_selected() -> bool:
	return _selected_editable_tile() != null


func can_remove_selected() -> bool:
	return _selected_editable_tile() != null


func can_toggle_valve_selected() -> bool:
	var tile: Sg.TileState = _selected_editable_tile()
	return tile != null and tile.tile_type == Sg.TileType.VALVE


func can_switch_filter_selected() -> bool:
	var tile: Sg.TileState = _selected_editable_tile()
	return tile != null and tile.tile_type == Sg.TileType.FILTER


func valve_action_label_key() -> String:
	var tile: Sg.TileState = _selected_editable_tile()
	if tile != null and tile.tile_type == Sg.TileType.VALVE and tile.valve_open:
		return KEY_ACTION_CLOSE_VALVE
	return KEY_ACTION_OPEN_VALVE


func filter_channel_label_key() -> String:
	var tile: Sg.TileState = _selected_editable_tile()
	if tile != null and tile.tile_type == Sg.TileType.FILTER:
		if tile.filter_channel == Sg.CHANNEL_WATER:
			return KEY_CHANNEL_WATER
		return KEY_CHANNEL_LIGHT
	return KEY_CHANNEL_WATER


func select_tray_tile(tile_type: int) -> ActionResult:
	if is_sandbox_tab():
		if _sandbox_board == null:
			return _fail(ResultCode.NO_CARDS)
	elif _entries.is_empty() or _board == null:
		return _fail(ResultCode.NO_CARDS)
	if _is_playback_locked():
		return _fail(ResultCode.PLAYBACK_ACTIVE)
	if not Sg.is_valid_tile_type(tile_type):
		return _fail(ResultCode.INVALID_TILE)
	if not is_sandbox_tab():
		var card: SgCardDefinition.CardDefinition = current_card()
		if card == null or not card.allowed_tiles.has(tile_type):
			return _fail(ResultCode.TRAY_TILE_NOT_ALLOWED)
	_set_active_selection_kind(SelectionKind.TRAY)
	_set_active_selected_tray_tile(tile_type)
	_set_active_selected_cell(Vector2i(-1, -1))
	return _ok()


func tap_cell(cell: Vector2i) -> ActionResult:
	var active_board: BoardState = _active_board()
	if is_sandbox_tab():
		if active_board == null:
			return _fail(ResultCode.NO_CARDS)
	elif _entries.is_empty() or active_board == null:
		return _fail(ResultCode.NO_CARDS)
	if _is_playback_locked():
		return _fail(ResultCode.PLAYBACK_ACTIVE)
	if not active_board.is_in_bounds(cell):
		return _fail(ResultCode.OUT_OF_BOUNDS)
	if active_board.is_blocked(cell):
		return _fail(ResultCode.BLOCKED_CELL)
	if active_board.is_fixture(cell):
		return _fail(ResultCode.FIXTURE_CELL)
	if active_board.has_tile(cell):
		var tile: Sg.TileState = active_board.get_tile(cell)
		if tile == null or tile.locked:
			return _fail(ResultCode.LOCKED_TILE)
		_set_active_selection_kind(SelectionKind.BOARD)
		_set_active_selected_tray_tile(Sg.NO_TILE_TYPE)
		_set_active_selected_cell(cell)
		return _ok()
	if _active_selection_kind() == SelectionKind.TRAY:
		var before: BoardState = active_board.copy()
		var error: BoardState.BoardError = active_board.place_tile(
			cell, _active_selected_tray_tile(), Sg.DEFAULT_ROTATION
		)
		if not error.is_ok():
			return _fail_board_error(error)
		_finish_board_mutation(before)
		return _ok()
	return _fail(ResultCode.NO_TRAY_SELECTION)


func rotate_selected_tile() -> ActionResult:
	var guard: ActionResult = _guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = _active_board()
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.rotate_tile(_active_selected_cell())
	if not error.is_ok():
		return _fail_board_error(error)
	_finish_board_mutation(before)
	return _ok()


func remove_selected_tile() -> ActionResult:
	var guard: ActionResult = _guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = _active_board()
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.remove_tile(_active_selected_cell())
	if not error.is_ok():
		return _fail_board_error(error)
	_finish_board_mutation(before)
	clear_selection()
	return _ok()


func toggle_selected_valve() -> ActionResult:
	var guard: ActionResult = _guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = _active_board()
	var selected_cell: Vector2i = _active_selected_cell()
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.tile_type != Sg.TileType.VALVE:
		return _fail(ResultCode.NOT_A_VALVE)
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.toggle_valve(selected_cell)
	if not error.is_ok():
		return _fail_board_error(error)
	_finish_board_mutation(before)
	return _ok()


func switch_selected_filter() -> ActionResult:
	var guard: ActionResult = _guard_board_selection()
	if guard != null:
		return guard
	var active_board: BoardState = _active_board()
	var selected_cell: Vector2i = _active_selected_cell()
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.tile_type != Sg.TileType.FILTER:
		return _fail(ResultCode.NOT_A_FILTER)
	var next_channel: int = Sg.CHANNEL_LIGHT
	if tile.filter_channel == Sg.CHANNEL_LIGHT:
		next_channel = Sg.CHANNEL_WATER
	var before: BoardState = active_board.copy()
	var error: BoardState.BoardError = active_board.set_filter_channel(selected_cell, next_channel)
	if not error.is_ok():
		return _fail_board_error(error)
	_finish_board_mutation(before)
	return _ok()


func undo_depth() -> int:
	if is_sandbox_tab():
		return _sandbox_undo_stack.size()
	return _undo_stack.size()


func can_undo() -> bool:
	if is_sandbox_tab():
		return not _sandbox_undo_stack.is_empty()
	return not _undo_stack.is_empty()


func undo() -> ActionResult:
	if is_sandbox_tab():
		if _sandbox_board == null:
			return _fail(ResultCode.NO_CARDS)
		if _sandbox_playback_status != PlaybackStatus.IDLE:
			_stop_sandbox_playback()
		if _sandbox_undo_stack.is_empty():
			return _fail(ResultCode.UNDO_EMPTY)
		var previous_sandbox: BoardState = _sandbox_undo_stack.pop_back()
		_sandbox_board = previous_sandbox.copy()
		_sync_selection_after_board_change()
		_emit_sandbox_changed()
		return _ok()
	if _entries.is_empty() or _board == null:
		return _fail(ResultCode.NO_CARDS)
	if _playback_status != PlaybackStatus.IDLE:
		_stop_cards_playback()
	if _undo_stack.is_empty():
		return _fail(ResultCode.UNDO_EMPTY)
	var previous: BoardState = _undo_stack.pop_back()
	_board = previous.copy()
	_sync_selection_after_board_change()
	return _ok()


func reset_board() -> ActionResult:
	if _entries.is_empty() or _board == null:
		return _fail(ResultCode.NO_CARDS)
	if _playback_status != PlaybackStatus.IDLE:
		_stop_cards_playback()
	if _board_matches_initial():
		_sync_selection_after_board_change()
		return _record(
			ActionResult.new(
				true, ResultCode.RESET_UNCHANGED, result_message_key(ResultCode.RESET_UNCHANGED), ""
			)
		)
	var before: BoardState = _board.copy()
	_board.reset()
	_stop_cards_playback()
	_push_undo_snapshot(before)
	_sync_selection_after_board_change()
	return _ok()


func stop_playback() -> void:
	if is_sandbox_tab():
		_stop_sandbox_playback()
	else:
		_stop_cards_playback()


func _stop_cards_playback() -> void:
	_playback_status = PlaybackStatus.IDLE
	_playback_ticks.clear()
	_playback_tick_index = 0
	_playback_events.clear()
	_validation = null
	_run_result = null
	_status_key = KEY_STATUS_READY
	_validation_key = KEY_STATUS_READY
	_completion_emitted = false


func _stop_sandbox_playback() -> void:
	_sandbox_playback_status = PlaybackStatus.IDLE
	_sandbox_playback_ticks.clear()
	_sandbox_playback_tick_index = 0
	_sandbox_playback_events.clear()
	_sandbox_run_result = null
	_sandbox_status_key = KEY_STATUS_READY


func _is_playback_locked() -> bool:
	var status: int = _active_playback_status()
	return status == PlaybackStatus.PLAYING or status == PlaybackStatus.PAUSED


func _selected_editable_tile() -> Sg.TileState:
	if _is_playback_locked():
		return null
	var active_board: BoardState = _active_board()
	if active_board == null or _active_selection_kind() != SelectionKind.BOARD:
		return null
	var selected_cell: Vector2i = _active_selected_cell()
	if not active_board.is_in_bounds(selected_cell) or not active_board.has_tile(selected_cell):
		return null
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.locked:
		return null
	return tile


func _guard_board_selection() -> ActionResult:
	if is_sandbox_tab():
		if _sandbox_board == null:
			return _fail(ResultCode.NO_CARDS)
	elif _entries.is_empty() or _board == null:
		return _fail(ResultCode.NO_CARDS)
	if _is_playback_locked():
		return _fail(ResultCode.PLAYBACK_ACTIVE)
	if _active_selection_kind() != SelectionKind.BOARD:
		return _fail(ResultCode.NO_CELL_SELECTION)
	var active_board: BoardState = _active_board()
	var selected_cell: Vector2i = _active_selected_cell()
	if not active_board.is_in_bounds(selected_cell) or not active_board.has_tile(selected_cell):
		clear_selection()
		return _fail(ResultCode.STALE_SELECTION)
	var tile: Sg.TileState = active_board.get_tile(selected_cell)
	if tile == null or tile.locked:
		clear_selection()
		return _fail(ResultCode.LOCKED_TILE)
	return null


func _finish_board_mutation(before: BoardState) -> void:
	stop_playback()
	_push_undo_snapshot(before)
	_sync_selection_after_board_change()
	if is_sandbox_tab():
		_emit_sandbox_changed()


func _push_undo_snapshot(snapshot: BoardState) -> void:
	if is_sandbox_tab():
		_push_sandbox_undo_snapshot(snapshot)
		return
	_undo_stack.append(snapshot)
	while _undo_stack.size() > UNDO_HISTORY_LIMIT:
		_undo_stack.pop_front()


func _push_sandbox_undo_snapshot(snapshot: BoardState) -> void:
	_sandbox_undo_stack.append(snapshot)
	while _sandbox_undo_stack.size() > UNDO_HISTORY_LIMIT:
		_sandbox_undo_stack.pop_front()


func _fail_board_error(error: BoardState.BoardError) -> ActionResult:
	var code: int = ResultCode.BOARD_REJECTED
	var detail: String = ""
	if error != null:
		code = int(BOARD_ERROR_RESULTS.get(error.code, ResultCode.BOARD_REJECTED))
		detail = error.message
	return _fail(code, detail)


func _sync_selection_after_board_change() -> void:
	var active_board: BoardState = _active_board()
	if _active_selection_kind() == SelectionKind.BOARD:
		var selected_cell: Vector2i = _active_selected_cell()
		if active_board == null or not active_board.is_in_bounds(selected_cell):
			clear_selection()
			return
		if not active_board.has_tile(selected_cell):
			clear_selection()
			return
		var tile: Sg.TileState = active_board.get_tile(selected_cell)
		if tile == null or tile.locked:
			clear_selection()
	elif _active_selection_kind() == SelectionKind.TRAY:
		if is_sandbox_tab():
			if not Sg.is_valid_tile_type(_active_selected_tray_tile()):
				clear_selection()
			return
		var card: SgCardDefinition.CardDefinition = current_card()
		if card == null or not card.allowed_tiles.has(_active_selected_tray_tile()):
			clear_selection()


func _board_matches_initial() -> bool:
	if _current_index < 0 or _current_index >= _entries.size():
		return false
	var initial: BoardState = _entries[_current_index].initial_board
	if initial == null:
		return false
	var current_cells: Array[Vector2i] = _board.get_tile_cells()
	var initial_cells: Array[Vector2i] = initial.get_tile_cells()
	if current_cells != initial_cells:
		return false
	for cell: Vector2i in current_cells:
		var current_tile: Sg.TileState = _board.get_tile(cell)
		var initial_tile: Sg.TileState = initial.get_tile(cell)
		if current_tile == null or initial_tile == null:
			return false
		if not current_tile.equals(initial_tile):
			return false
	return true


func playback_status() -> int:
	return _active_playback_status()


func is_playing() -> bool:
	return _active_playback_status() == PlaybackStatus.PLAYING


func is_paused() -> bool:
	return _active_playback_status() == PlaybackStatus.PAUSED


func is_completed() -> bool:
	return _active_playback_status() == PlaybackStatus.COMPLETED


func grow_action_label_key() -> String:
	var status: int = _active_playback_status()
	if status == PlaybackStatus.PLAYING:
		return KEY_ACTION_PAUSE
	if status == PlaybackStatus.PAUSED:
		return KEY_ACTION_RESUME
	if status == PlaybackStatus.COMPLETED:
		return KEY_ACTION_GROW_AGAIN
	return KEY_ACTION_GROW


func grow() -> ActionResult:
	if is_sandbox_tab():
		return _grow_sandbox()
	if _entries.is_empty() or _board == null:
		return _fail(ResultCode.NO_CARDS)
	if _playback_status == PlaybackStatus.PLAYING:
		_playback_status = PlaybackStatus.PAUSED
		_status_key = KEY_STATUS_PAUSED
		return _ok("paused")
	if _playback_status == PlaybackStatus.PAUSED:
		_playback_status = PlaybackStatus.PLAYING
		_status_key = KEY_STATUS_PLAYING
		return _ok("resumed")
	return _start_fresh_run()


func _grow_sandbox() -> ActionResult:
	if _sandbox_board == null:
		return _fail(ResultCode.NO_CARDS)
	if _sandbox_playback_status == PlaybackStatus.PLAYING:
		_sandbox_playback_status = PlaybackStatus.PAUSED
		_sandbox_status_key = KEY_STATUS_PAUSED
		return _ok("paused")
	if _sandbox_playback_status == PlaybackStatus.PAUSED:
		_sandbox_playback_status = PlaybackStatus.PLAYING
		_sandbox_status_key = KEY_STATUS_PLAYING
		return _ok("resumed")
	return _start_sandbox_run()


func _start_sandbox_run() -> ActionResult:
	_sandbox_playback_status = PlaybackStatus.IDLE
	_sandbox_playback_ticks.clear()
	_sandbox_playback_tick_index = 0
	_sandbox_playback_events.clear()
	_sandbox_run_result = SgSimulation.run(_sandbox_board, SANDBOX_TICK_CAP)
	if _sandbox_run_result != null:
		for trace: SgSimulation.TickTrace in _sandbox_run_result.ticks:
			_sandbox_playback_ticks.append(trace)
	if _sandbox_playback_ticks.is_empty():
		_sandbox_playback_status = PlaybackStatus.COMPLETED
		_sandbox_status_key = KEY_STATUS_SANDBOX_SETTLED
	else:
		_sandbox_playback_status = PlaybackStatus.PLAYING
		_sandbox_status_key = KEY_STATUS_PLAYING
	return _ok()


func _start_fresh_run() -> ActionResult:
	var card: SgCardDefinition.CardDefinition = current_card()
	if card == null or _board == null:
		return _fail(ResultCode.NO_CARDS)
	_playback_status = PlaybackStatus.IDLE
	_playback_ticks.clear()
	_playback_tick_index = 0
	_playback_events.clear()
	_completion_emitted = false
	_validation = _run_validation(card)
	_run_result = _validation.simulation
	_validation_key = _validation_message_key(_validation)
	if _run_result != null:
		for trace: SgSimulation.TickTrace in _run_result.ticks:
			_playback_ticks.append(trace)
	if _playback_ticks.is_empty():
		_playback_status = PlaybackStatus.COMPLETED
		_status_key = _validation_key
		_maybe_emit_card_completed()
	else:
		_playback_status = PlaybackStatus.PLAYING
		_status_key = KEY_STATUS_PLAYING
	return _ok()


func advance_playback_tick() -> ActionResult:
	if is_sandbox_tab():
		return _advance_sandbox_tick()
	if _entries.is_empty() or _board == null:
		return _fail(ResultCode.NO_CARDS)
	if _playback_status != PlaybackStatus.PLAYING:
		return _fail(ResultCode.NOT_PLAYING)
	if _playback_tick_index >= _playback_ticks.size():
		_playback_events.clear()
		_playback_status = PlaybackStatus.COMPLETED
		_status_key = _validation_key
		_maybe_emit_card_completed()
		return _ok()
	var trace: SgSimulation.TickTrace = _playback_ticks[_playback_tick_index]
	_playback_events.clear()
	for event: SgSimulation.TraceEvent in trace.events:
		_playback_events.append(event)
	_playback_tick_index += 1
	if _playback_tick_index >= _playback_ticks.size():
		_playback_status = PlaybackStatus.COMPLETED
		_status_key = _validation_key
		_maybe_emit_card_completed()
	return _ok()


func _advance_sandbox_tick() -> ActionResult:
	if _sandbox_board == null:
		return _fail(ResultCode.NO_CARDS)
	if _sandbox_playback_status != PlaybackStatus.PLAYING:
		return _fail(ResultCode.NOT_PLAYING)
	if _sandbox_playback_tick_index >= _sandbox_playback_ticks.size():
		_sandbox_playback_events.clear()
		_sandbox_playback_status = PlaybackStatus.COMPLETED
		_sandbox_status_key = KEY_STATUS_SANDBOX_SETTLED
		return _ok()
	var trace: SgSimulation.TickTrace = _sandbox_playback_ticks[_sandbox_playback_tick_index]
	_sandbox_playback_events.clear()
	for event: SgSimulation.TraceEvent in trace.events:
		_sandbox_playback_events.append(event)
	_sandbox_playback_tick_index += 1
	if _sandbox_playback_tick_index >= _sandbox_playback_ticks.size():
		_sandbox_playback_status = PlaybackStatus.COMPLETED
		_sandbox_status_key = KEY_STATUS_SANDBOX_SETTLED
	return _ok()


func _maybe_emit_card_completed() -> void:
	if is_sandbox_tab():
		return
	if _completion_emitted:
		return
	if not completion_visible():
		return
	var card: SgCardDefinition.CardDefinition = current_card()
	if card == null:
		return
	_completion_emitted = true
	card_completed.emit(card.id, card.postcard_id)
	if _completion_hook != null:
		_completion_hook.complete(BenchRegistryCore.SIGNAL_GARDEN_ID, card.id, card.postcard_id)


func set_completion_hook(hook: PostcardCompletionHook) -> void:
	_completion_hook = hook


func completion_hook() -> PostcardCompletionHook:
	return _completion_hook


func current_tick() -> int:
	if is_sandbox_tab():
		return _sandbox_playback_tick_index
	return _playback_tick_index


func total_ticks() -> int:
	if is_sandbox_tab():
		return _sandbox_playback_ticks.size()
	return _playback_ticks.size()


func current_tick_events() -> Array[SgSimulation.TraceEvent]:
	var events: Array[SgSimulation.TraceEvent] = []
	if is_sandbox_tab():
		events.assign(_sandbox_playback_events)
		return events
	events.assign(_playback_events)
	return events


func validation() -> CardValidator.ValidationResult:
	if is_sandbox_tab():
		return null
	return _validation


func run_result() -> SgSimulation.RunResult:
	if is_sandbox_tab():
		return _sandbox_run_result
	return _run_result


func validation_passed() -> bool:
	if is_sandbox_tab():
		return false
	return _validation != null and _validation.passed


func validation_failures() -> Array[CardValidator.ValidationFailure]:
	var failures: Array[CardValidator.ValidationFailure] = []
	if is_sandbox_tab():
		return failures
	if _validation != null:
		failures.assign(_validation.failures)
	return failures


func failure_keys() -> Array[String]:
	var keys: Array[String] = []
	if is_sandbox_tab() or _validation == null:
		return keys
	for failure: CardValidator.ValidationFailure in _validation.failures:
		keys.append(failure_message_key(failure.code))
	return keys


func status_key() -> String:
	if is_sandbox_tab():
		return _sandbox_status_key
	return _status_key


func validation_key() -> String:
	if is_sandbox_tab():
		return _sandbox_status_key
	return _validation_key


func completion_visible() -> bool:
	if is_sandbox_tab():
		return false
	if _playback_status != PlaybackStatus.COMPLETED:
		return false
	return _validation != null and _validation.passed


func completion_title_key() -> String:
	return KEY_COMPLETION_TITLE


func completion_note_key() -> String:
	return KEY_COMPLETION_NOTE


func completion_postcard_saved_key() -> String:
	return KEY_COMPLETION_POSTCARD_SAVED


func _run_validation(card: SgCardDefinition.CardDefinition) -> CardValidator.ValidationResult:
	if _validator.is_valid():
		var custom: Variant = _validator.call(card, _board)
		if custom is CardValidator.ValidationResult:
			return custom as CardValidator.ValidationResult
	return CardValidator.validate(card, _board)


func _validation_message_key(result: CardValidator.ValidationResult) -> String:
	if result == null:
		return KEY_STATUS_READY
	if result.passed:
		return KEY_STATUS_COMPLETED
	if result.failures.is_empty():
		return KEY_STATUS_NOT_READY
	return failure_message_key(result.failures[0].code)


func hint_available() -> bool:
	return not is_sandbox_tab() and current_card() != null and _board != null


func hint_open() -> bool:
	return _hint_open


func hint_text_key() -> String:
	var card: SgCardDefinition.CardDefinition = current_card()
	if card == null:
		return ""
	return card.hint.text_key


func hint_icon() -> String:
	var card: SgCardDefinition.CardDefinition = current_card()
	if card == null:
		return FALLBACK_HINT_ICON
	if KNOWN_HINT_ICONS.has(card.hint.icon):
		return card.hint.icon
	return FALLBACK_HINT_ICON


func hint_title_key() -> String:
	return KEY_HINT_TITLE


func hint_icon_label_key() -> String:
	return KEY_HINT_ICON_LABEL


func toggle_hint() -> ActionResult:
	if is_sandbox_tab():
		return _fail(ResultCode.INVALID_TAB)
	if _entries.is_empty() or _board == null or current_card() == null:
		return _fail(ResultCode.NO_CARDS)
	_hint_open = not _hint_open
	if _hint_open and _playback_status == PlaybackStatus.PLAYING:
		_playback_status = PlaybackStatus.PAUSED
		_status_key = KEY_STATUS_PAUSED
	return _ok()


func reduced_motion() -> bool:
	return _reduced_motion


func should_reduce_motion() -> bool:
	return _reduced_motion


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled


func toggle_reduced_motion() -> bool:
	_reduced_motion = not _reduced_motion
	return _reduced_motion


func signal_labels() -> bool:
	return _signal_labels


func should_show_signal_labels() -> bool:
	return _signal_labels


func set_signal_labels(enabled: bool) -> void:
	_signal_labels = enabled


func toggle_signal_labels() -> bool:
	_signal_labels = not _signal_labels
	return _signal_labels


func map_shortcut(
	keycode: int, ctrl_pressed: bool = false, shift_pressed: bool = false, alt_pressed: bool = false
) -> int:
	if alt_pressed:
		return ShortcutAction.NONE
	if keycode == KEY_SPACE:
		return ShortcutAction.GROW
	if keycode == KEY_Z and ctrl_pressed and not shift_pressed:
		return ShortcutAction.UNDO
	if keycode == KEY_H and not ctrl_pressed and not shift_pressed:
		return ShortcutAction.HINT
	return ShortcutAction.NONE


func dispatch_shortcut_action(action: int) -> ActionResult:
	match action:
		ShortcutAction.GROW:
			return grow()
		ShortcutAction.UNDO:
			return undo()
		ShortcutAction.HINT:
			return toggle_hint()
		_:
			return _fail(ResultCode.UNKNOWN_SHORTCUT)


func dispatch_shortcut(
	keycode: int, ctrl_pressed: bool = false, shift_pressed: bool = false, alt_pressed: bool = false
) -> ActionResult:
	var action: int = map_shortcut(keycode, ctrl_pressed, shift_pressed, alt_pressed)
	return dispatch_shortcut_action(action)
