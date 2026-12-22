# gdlint: disable=max-public-methods
# Public controller facade: the gameplay API is consumed by scene, tests, and future screens.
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
const CtrlLoad := preload("res://games/signal_garden/ui/play_controller_load.gd")
const CtrlNavigation := preload("res://games/signal_garden/ui/play_controller_navigation.gd")
const CtrlSelection := preload("res://games/signal_garden/ui/play_controller_selection.gd")
const CtrlBoardActions := preload("res://games/signal_garden/ui/play_controller_board_actions.gd")
const CtrlPlayback := preload("res://games/signal_garden/ui/play_controller_playback.gd")
const CtrlStatus := preload("res://games/signal_garden/ui/play_controller_status.gd")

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


func _new_result(
	a_ok: bool, a_code: int = ResultCode.OK, a_message_key: String = "", a_detail: String = ""
) -> ActionResult:
	return ActionResult.new(a_ok, a_code, a_message_key, a_detail)


func _new_card_entry(
	path: String, card: SgCardDefinition.CardDefinition, initial_board: BoardState
) -> CardEntry:
	return CtrlLoad._new_card_entry(self, path, card, initial_board)


func _initialize_sandbox_board() -> void:
	CtrlNavigation._initialize_sandbox_board(self)


static func discover_card_paths(dir_path: String = CARDS_DIR) -> Array[String]:
	return CtrlLoad._discover_card_paths(dir_path)


static func result_message_key(code: int) -> String:
	return str(RESULT_MESSAGE_KEYS.get(code, ""))


static func tile_label_key(tile_type: int) -> String:
	return str(TILE_LABEL_KEYS.get(tile_type, ""))


static func channel_label_key(channel: int) -> String:
	if channel == Sg.CHANNEL_WATER:
		return KEY_CHANNEL_WATER
	return KEY_CHANNEL_LIGHT if channel == Sg.CHANNEL_LIGHT else ""


static func failure_message_key(code: int) -> String:
	return str(FAILURE_MESSAGE_KEYS.get(code, KEY_STATUS_NOT_READY))


func _load_cards(paths: Array[String]) -> void:
	CtrlLoad._load_cards(self, paths)


func _parse_error(path: String, errors: Array[SgCardDefinition.CardError]) -> CardLoadError:
	return CtrlLoad._parse_error(self, path, errors)


func _board_error(path: String, creation: BoardState.CreationResult) -> CardLoadError:
	return CtrlLoad._board_error(self, path, creation)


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
	return CtrlSelection._active_board(self)


func _active_selection_kind() -> int:
	return CtrlSelection._active_selection_kind(self)


func _set_active_selection_kind(kind: int) -> void:
	CtrlSelection._set_active_selection_kind(self, kind)


func _active_selected_tray_tile() -> int:
	return CtrlSelection._active_selected_tray_tile(self)


func _set_active_selected_tray_tile(tile_type: int) -> void:
	CtrlSelection._set_active_selected_tray_tile(self, tile_type)


func _active_selected_cell() -> Vector2i:
	return CtrlSelection._active_selected_cell(self)


func _set_active_selected_cell(cell: Vector2i) -> void:
	CtrlSelection._set_active_selected_cell(self, cell)


func _active_playback_status() -> int:
	return CtrlSelection._active_playback_status(self)


func _clear_sandbox_selection() -> void:
	CtrlSelection._clear_sandbox_selection(self)


func _emit_sandbox_changed() -> void:
	CtrlSelection._emit_sandbox_changed(self)


func current_tab() -> int:
	return _tab


func is_sandbox_tab() -> bool:
	return _tab == Tab.SANDBOX


func load_errors() -> Array[CardLoadError]:
	return CtrlLoad.load_errors(self)


func active_load_error() -> CardLoadError:
	return CtrlLoad.active_load_error(self)


func has_load_errors() -> bool:
	return CtrlLoad.has_load_errors(self)


func load_error_count() -> int:
	return CtrlLoad.load_error_count(self)


func active_load_error_index() -> int:
	return CtrlLoad.active_load_error_index(self)


func active_load_error_position() -> int:
	return CtrlLoad.active_load_error_position(self)


func load_error_queue_empty_key() -> String:
	return CtrlLoad.load_error_queue_empty_key(self)


func select_load_error(index: int) -> bool:
	return CtrlLoad.select_load_error(self, index)


func next_load_error() -> bool:
	return CtrlLoad.next_load_error(self)


func previous_load_error() -> bool:
	return CtrlLoad.previous_load_error(self)


func empty_state_key() -> String:
	return CtrlLoad.empty_state_key(self)


func load_error_message_key() -> String:
	return CtrlLoad.load_error_message_key(self)


func last_result() -> ActionResult:
	if is_sandbox_tab():
		return _sandbox_last_result
	return _last_result


func dismiss_load_error() -> void:
	CtrlLoad.dismiss_load_error(self)


func select_tab(tab: int) -> ActionResult:
	return CtrlNavigation.select_tab(self, tab)


func load_sandbox_layout(seed: String, tiles: Array) -> ActionResult:
	return CtrlNavigation.load_sandbox_layout(self, seed, tiles)


func set_sandbox_seed(seed: String) -> ActionResult:
	return CtrlNavigation.set_sandbox_seed(self, seed)


func next_sandbox_seed() -> ActionResult:
	return CtrlNavigation.next_sandbox_seed(self)


func previous_sandbox_seed() -> ActionResult:
	return CtrlNavigation.previous_sandbox_seed(self)


func clear_sandbox() -> ActionResult:
	return CtrlNavigation.clear_sandbox(self)


func select_card(index: int) -> ActionResult:
	return CtrlNavigation.select_card(self, index)


func next_card() -> ActionResult:
	return CtrlNavigation.next_card(self)


func previous_card() -> ActionResult:
	return CtrlNavigation.previous_card(self)


func select_first_valid_card() -> ActionResult:
	return CtrlNavigation.select_first_valid_card(self)


func select_next_valid_card() -> ActionResult:
	return CtrlNavigation.select_next_valid_card(self)


func tray_tiles() -> Array[int]:
	return CtrlSelection.tray_tiles(self)


func selection_kind() -> int:
	return CtrlSelection.selection_kind(self)


func has_selection() -> bool:
	return CtrlSelection.has_selection(self)


func selected_tray_tile() -> int:
	return CtrlSelection.selected_tray_tile(self)


func selected_cell() -> Vector2i:
	return CtrlSelection.selected_cell(self)


func is_tray_tile_selected(tile_type: int) -> bool:
	return CtrlSelection.is_tray_tile_selected(self, tile_type)


func is_cell_selected(cell: Vector2i) -> bool:
	return CtrlSelection.is_cell_selected(self, cell)


func clear_selection() -> void:
	CtrlSelection.clear_selection(self)


func is_playback_blocking_edits() -> bool:
	return CtrlSelection.is_playback_blocking_edits(self)


func can_edit() -> bool:
	return CtrlSelection.can_edit(self)


func can_rotate_selected() -> bool:
	return CtrlSelection.can_rotate_selected(self)


func can_remove_selected() -> bool:
	return CtrlSelection.can_remove_selected(self)


func can_toggle_valve_selected() -> bool:
	return CtrlSelection.can_toggle_valve_selected(self)


func can_switch_filter_selected() -> bool:
	return CtrlSelection.can_switch_filter_selected(self)


func valve_action_label_key() -> String:
	return CtrlSelection.valve_action_label_key(self)


func filter_channel_label_key() -> String:
	return CtrlSelection.filter_channel_label_key(self)


func select_tray_tile(tile_type: int) -> ActionResult:
	return CtrlBoardActions.select_tray_tile(self, tile_type)


func tap_cell(cell: Vector2i) -> ActionResult:
	return CtrlBoardActions.tap_cell(self, cell)


func rotate_selected_tile() -> ActionResult:
	return CtrlBoardActions.rotate_selected_tile(self)


func remove_selected_tile() -> ActionResult:
	return CtrlBoardActions.remove_selected_tile(self)


func toggle_selected_valve() -> ActionResult:
	return CtrlBoardActions.toggle_selected_valve(self)


func switch_selected_filter() -> ActionResult:
	return CtrlBoardActions.switch_selected_filter(self)


func undo_depth() -> int:
	return CtrlBoardActions.undo_depth(self)


func can_undo() -> bool:
	return CtrlBoardActions.can_undo(self)


func undo() -> ActionResult:
	return CtrlBoardActions.undo(self)


func reset_board() -> ActionResult:
	return CtrlBoardActions.reset_board(self)


func stop_playback() -> void:
	CtrlBoardActions.stop_playback(self)


func _stop_cards_playback() -> void:
	CtrlSelection._stop_cards_playback(self)


func _stop_sandbox_playback() -> void:
	CtrlSelection._stop_sandbox_playback(self)


func _is_playback_locked() -> bool:
	return CtrlSelection._is_playback_locked(self)


func _selected_editable_tile() -> Sg.TileState:
	return CtrlSelection._selected_editable_tile(self)


func _guard_board_selection() -> ActionResult:
	return CtrlSelection._guard_board_selection(self)


func _finish_board_mutation(before: BoardState) -> void:
	CtrlSelection._finish_board_mutation(self, before)


func _push_undo_snapshot(snapshot: BoardState) -> void:
	CtrlSelection._push_undo_snapshot(self, snapshot)


func _push_sandbox_undo_snapshot(snapshot: BoardState) -> void:
	CtrlSelection._push_sandbox_undo_snapshot(self, snapshot)


func _fail_board_error(error: BoardState.BoardError) -> ActionResult:
	return CtrlSelection._fail_board_error(self, error)


func _sync_selection_after_board_change() -> void:
	CtrlSelection._sync_selection_after_board_change(self)


func _board_matches_initial() -> bool:
	return CtrlSelection._board_matches_initial(self)


func playback_status() -> int:
	return _active_playback_status()


func is_playing() -> bool:
	return _active_playback_status() == PlaybackStatus.PLAYING


func is_paused() -> bool:
	return _active_playback_status() == PlaybackStatus.PAUSED


func is_completed() -> bool:
	return _active_playback_status() == PlaybackStatus.COMPLETED


func grow_action_label_key() -> String:
	return CtrlPlayback.grow_action_label_key(self)


func grow() -> ActionResult:
	return CtrlPlayback.grow(self)


func _grow_sandbox() -> ActionResult:
	return CtrlPlayback._grow_sandbox(self)


func _start_sandbox_run() -> ActionResult:
	return CtrlPlayback._start_sandbox_run(self)


func _start_fresh_run() -> ActionResult:
	return CtrlPlayback._start_fresh_run(self)


func advance_playback_tick() -> ActionResult:
	return CtrlPlayback.advance_playback_tick(self)


func _advance_sandbox_tick() -> ActionResult:
	return CtrlPlayback._advance_sandbox_tick(self)


func _maybe_emit_card_completed() -> void:
	CtrlPlayback._maybe_emit_card_completed(self)


func set_completion_hook(hook: PostcardCompletionHook) -> void:
	CtrlPlayback.set_completion_hook(self, hook)


func completion_hook() -> PostcardCompletionHook:
	return CtrlPlayback.completion_hook(self)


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
	return CtrlStatus._run_validation(self, card)


func _validation_message_key(result: CardValidator.ValidationResult) -> String:
	return CtrlStatus._validation_message_key(self, result)


func hint_available() -> bool:
	return CtrlStatus.hint_available(self)


func hint_open() -> bool:
	return CtrlStatus.hint_open(self)


func hint_text_key() -> String:
	return CtrlStatus.hint_text_key(self)


func hint_icon() -> String:
	return CtrlStatus.hint_icon(self)


func hint_title_key() -> String:
	return CtrlStatus.hint_title_key(self)


func hint_icon_label_key() -> String:
	return CtrlStatus.hint_icon_label_key(self)


func toggle_hint() -> ActionResult:
	return CtrlStatus.toggle_hint(self)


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
	return CtrlStatus.map_shortcut(self, keycode, ctrl_pressed, shift_pressed, alt_pressed)


func dispatch_shortcut_action(action: int) -> ActionResult:
	return CtrlStatus.dispatch_shortcut_action(self, action)


func dispatch_shortcut(
	keycode: int, ctrl_pressed: bool = false, shift_pressed: bool = false, alt_pressed: bool = false
) -> ActionResult:
	return CtrlStatus.dispatch_shortcut(self, keycode, ctrl_pressed, shift_pressed, alt_pressed)
