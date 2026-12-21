class_name SgCardDefinition
extends RefCounted

## Signal Garden card schema v1 parsing, validation, JSON loading, and board factory (FR-5).
## Pure data and local reads: no scene tree, globals, network, writes, or RNG.

enum ErrorCode {
	NONE,
	MALFORMED_JSON,
	NON_OBJECT_ROOT,
	FILE_ERROR,
	WRONG_SCHEMA_VERSION,
	MISSING_KEY,
	UNKNOWN_KEY,
	WRONG_TYPE,
	INVALID_VALUE,
	INVALID_RANGE,
	DUPLICATE_ID,
	OVERLAPPING_CELL,
	OUT_OF_BOUNDS,
	SOURCE_SIDE_LEAVES_BOARD,
	INVALID_ALLOWED_TILES,
	INVALID_BLOOM_TARGETS,
	UNKNOWN_CONSTRAINT_ID,
	OVERLAPPING_CONSTRAINT_ID,
	DISALLOWED_INITIAL_TILE_TYPE,
	INCOMPATIBLE_TILE_STATE,
}

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const SCHEMA_VERSION: int = 1
const MIN_DIMENSION: int = 1
const MAX_DIMENSION: int = 12
const MIN_MAX_TICKS: int = 1
const MAX_MAX_TICKS: int = 256
const DEFAULT_MAX_TICKS: int = 64

const CHANNEL_NAMES: Dictionary = {"water": Sg.CHANNEL_WATER, "light": Sg.CHANNEL_LIGHT}
const DIRECTION_NAMES: Dictionary = {
	"north": Sg.Direction.NORTH,
	"east": Sg.Direction.EAST,
	"south": Sg.Direction.SOUTH,
	"west": Sg.Direction.WEST,
}
const TILE_TYPE_NAMES: Dictionary = {
	"straight": Sg.TileType.STRAIGHT,
	"elbow": Sg.TileType.ELBOW,
	"splitter": Sg.TileType.SPLITTER,
	"bridge": Sg.TileType.BRIDGE,
	"valve": Sg.TileType.VALVE,
	"delay": Sg.TileType.DELAY,
	"filter": Sg.TileType.FILTER,
	"gate": Sg.TileType.GATE,
}

const ROOT_REQUIRED: Array[String] = [
	"schema_version",
	"id",
	"title_key",
	"goal_key",
	"hint",
	"postcard_id",
	"board",
	"allowed_tiles",
	"bloom_targets",
]
const ROOT_OPTIONAL: Array[String] = ["keep_closed", "max_tiles", "max_ticks"]
const HINT_REQUIRED: Array[String] = ["text_key", "icon"]
const BOARD_REQUIRED: Array[String] = [
	"width", "height", "blocked", "sources", "flowers", "initial_tiles"
]
const BLOCKED_REQUIRED: Array[String] = ["x", "y"]
const SOURCE_REQUIRED: Array[String] = ["id", "x", "y", "channel", "sides"]
const FLOWER_REQUIRED: Array[String] = ["id", "x", "y", "required_channels"]
const TILE_REQUIRED: Array[String] = ["x", "y", "type"]
const TILE_OPTIONAL: Array[String] = ["rotation", "locked", "state"]


class CardError:
	extends RefCounted
	var code: int = ErrorCode.NONE
	var path: String = ""
	var message: String = ""

	func _init(p_code: int = ErrorCode.NONE, p_path: String = "", p_message: String = "") -> void:
		code = p_code
		path = p_path
		message = p_message

	func is_error() -> bool:
		return code != ErrorCode.NONE


class ParseResult:
	extends RefCounted
	var card: Variant = null
	var errors: Array[CardError] = []

	func is_ok() -> bool:
		return errors.is_empty() and card != null

	func has_error_code(code: int) -> bool:
		for error: CardError in errors:
			if error.code == code:
				return true
		return false


class HintDefinition:
	extends RefCounted
	var text_key: String = ""
	var icon: String = ""

	func _init(p_text_key: String = "", p_icon: String = "") -> void:
		text_key = p_text_key
		icon = p_icon


class SourceDefinition:
	extends RefCounted
	var id: String = ""
	var cell: Vector2i = Vector2i.ZERO
	var channel: int = Sg.CHANNEL_WATER
	var sides: Array[int] = []

	func _init(p_id: String, p_cell: Vector2i, p_channel: int, p_sides: Array[int]) -> void:
		id = p_id
		cell = p_cell
		channel = p_channel
		sides.assign(p_sides)


class FlowerDefinition:
	extends RefCounted
	var id: String = ""
	var cell: Vector2i = Vector2i.ZERO
	var required_channels: int = Sg.CHANNEL_WATER

	func _init(p_id: String, p_cell: Vector2i, p_channels: int) -> void:
		id = p_id
		cell = p_cell
		required_channels = p_channels


class InitialTileDefinition:
	extends RefCounted
	var cell: Vector2i = Vector2i.ZERO
	var tile_type: int = Sg.TileType.STRAIGHT
	var rotation: int = 0
	var locked: bool = false
	var valve_open: bool = true
	var filter_channel: int = Sg.CHANNEL_WATER

	func to_tile_state() -> Sg.TileState:
		return Sg.TileState.new(tile_type, rotation, locked, valve_open, filter_channel)


class CardDefinition:
	extends RefCounted
	var schema_version: int = SCHEMA_VERSION
	var id: String = ""
	var title_key: String = ""
	var goal_key: String = ""
	var hint: HintDefinition = null
	var postcard_id: String = ""
	var width: int = 0
	var height: int = 0
	var blocked: Array[Vector2i] = []
	var sources: Array[SourceDefinition] = []
	var flowers: Array[FlowerDefinition] = []
	var initial_tiles: Array[InitialTileDefinition] = []
	var allowed_tiles: Array[int] = []
	var bloom_targets: Array[String] = []
	var keep_closed: Array[String] = []
	var has_max_tiles: bool = false
	var max_tiles: int = 0
	var max_ticks: int = DEFAULT_MAX_TICKS

	func to_board_config() -> Dictionary:
		var board_sources: Array = []
		for source: SourceDefinition in sources:
			var sides: Array[int] = []
			sides.assign(source.sides)
			board_sources.append(
				Sg.SourceFixture.new(source.id, source.cell, source.channel, sides)
			)
		var board_flowers: Array = []
		for flower: FlowerDefinition in flowers:
			board_flowers.append(
				Sg.FlowerFixture.new(flower.id, flower.cell, flower.required_channels)
			)
		var tile_setups: Array = []
		for tile: InitialTileDefinition in initial_tiles:
			tile_setups.append(Sg.TileSetup.new(tile.cell, tile.to_tile_state()))
		var blocked_copy: Array[Vector2i] = []
		blocked_copy.assign(blocked)
		var allowed_copy: Array[int] = []
		allowed_copy.assign(allowed_tiles)
		return {
			"width": width,
			"height": height,
			"blocked": blocked_copy,
			"sources": board_sources,
			"flowers": board_flowers,
			"tiles": tile_setups,
			"allowed_tiles": allowed_copy,
		}

	func create_board() -> BoardState.CreationResult:
		return BoardState.create(to_board_config())


static func parse_dictionary(data: Dictionary) -> ParseResult:
	var errors: Array[CardError] = []
	var card: CardDefinition = _parse_root(data, errors)
	var result: ParseResult = ParseResult.new()
	if errors.is_empty() and card != null:
		result.card = card
	result.errors = errors
	return result


## Parses card JSON text into typed schema v1 definitions.
##
## Godot's JSON parser yields floats for all JSON numbers. Before dictionary
## validation, finite integer-valued floats in [-2^53, 2^53] are normalized to
## ints, so `1.0` is accepted as an integer, while fractional floats (such as
## `1.5`) are rejected with `WRONG_SCHEMA_VERSION` / `WRONG_TYPE`.
static func parse_json(text: String) -> ParseResult:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return _single_error(
			ErrorCode.MALFORMED_JSON, "$", "malformed JSON: %s" % json.get_error_message()
		)
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return _single_error(ErrorCode.NON_OBJECT_ROOT, "$", "card root must be a JSON object")
	return parse_dictionary(_normalize_json_numbers(parsed))


static func load_file(path: String) -> ParseResult:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _single_error(
			ErrorCode.FILE_ERROR,
			"$",
			"cannot open card file '%s': open error %d" % [path, FileAccess.get_open_error()]
		)
	return parse_json(file.get_as_text())


static func _normalize_json_numbers(value: Variant) -> Variant:
	if value is Dictionary:
		var result: Dictionary = {}
		var source: Dictionary = value
		for key: Variant in source.keys():
			result[key] = _normalize_json_numbers(source[key])
		return result
	if value is Array:
		var result_array: Array = []
		var source_array: Array = value
		for item: Variant in source_array:
			result_array.append(_normalize_json_numbers(item))
		return result_array
	if typeof(value) == TYPE_FLOAT:
		var number: float = value
		if is_finite(number) and number == floor(number):
			if number >= -9007199254740992.0 and number <= 9007199254740992.0:
				return int(number)
	return value


static func _single_error(code: int, path: String, message: String) -> ParseResult:
	var result: ParseResult = ParseResult.new()
	result.errors.append(CardError.new(code, path, message))
	return result


static func _parse_root(data: Dictionary, errors: Array[CardError]) -> CardDefinition:
	var card: CardDefinition = CardDefinition.new()
	_check_keys(data, ROOT_REQUIRED, ROOT_OPTIONAL, "", errors)
	if data.has("schema_version"):
		var version_value: Variant = data["schema_version"]
		if typeof(version_value) != TYPE_INT or version_value != SCHEMA_VERSION:
			_err(errors, ErrorCode.WRONG_SCHEMA_VERSION, "schema_version", "must be integer 1")
		else:
			card.schema_version = version_value
	card.id = _require_string(data, "id", "id", errors)
	card.title_key = _require_string(data, "title_key", "title_key", errors)
	card.goal_key = _require_string(data, "goal_key", "goal_key", errors)
	card.postcard_id = _require_string(data, "postcard_id", "postcard_id", errors)
	_parse_hint(data, card, errors)
	var allowed_set: Dictionary = {}
	var allowed_valid: bool = _parse_allowed_tiles(data, card, allowed_set, errors)
	_parse_limits(data, card, errors)
	_parse_board(data, card, allowed_set, allowed_valid, errors)
	_parse_bloom_targets(data, card, errors)
	_parse_keep_closed(data, card, errors)
	return card


static func _parse_hint(data: Dictionary, card: CardDefinition, errors: Array[CardError]) -> void:
	if not data.has("hint"):
		return
	var value: Variant = data["hint"]
	if not (value is Dictionary):
		_err(errors, ErrorCode.WRONG_TYPE, "hint", "must be an object")
		return
	var hint_data: Dictionary = value
	_check_keys(hint_data, HINT_REQUIRED, [], "hint", errors)
	var text_key: String = _require_string(hint_data, "text_key", "hint.text_key", errors)
	var icon: String = _require_string(hint_data, "icon", "hint.icon", errors)
	card.hint = HintDefinition.new(text_key, icon)


static func _parse_allowed_tiles(
	data: Dictionary, card: CardDefinition, allowed_set: Dictionary, errors: Array[CardError]
) -> bool:
	if not data.has("allowed_tiles"):
		return false
	var code: int = ErrorCode.INVALID_ALLOWED_TILES
	var value: Variant = data["allowed_tiles"]
	if not (value is Array):
		_err(errors, code, "allowed_tiles", "must be an array")
		return false
	var entries: Array = value
	if entries.is_empty():
		_err(errors, code, "allowed_tiles", "must not be empty")
		return false
	var before: int = errors.size()
	var seen: Dictionary = {}
	for index: int in range(entries.size()):
		var path: String = "allowed_tiles[%d]" % index
		var entry: Variant = entries[index]
		if typeof(entry) != TYPE_STRING:
			_err(errors, code, path, "entry must be a string")
			continue
		var name: String = entry
		if name.strip_edges().is_empty() or not TILE_TYPE_NAMES.has(name):
			_err(errors, code, path, "unknown tile type '%s'" % name)
			continue
		if seen.has(name):
			_err(errors, code, path, "duplicate tile type '%s'" % name)
			continue
		seen[name] = true
		var tile_type: int = TILE_TYPE_NAMES[name]
		allowed_set[tile_type] = true
		card.allowed_tiles.append(tile_type)
	return errors.size() == before


static func _parse_limits(data: Dictionary, card: CardDefinition, errors: Array[CardError]) -> void:
	var parsed_max_tiles: Array = _parse_int(data, "max_tiles", "", 0, 2147483647, errors)
	if parsed_max_tiles[1]:
		card.has_max_tiles = true
		card.max_tiles = parsed_max_tiles[0]
	var parsed_max_ticks: Array = _parse_int(
		data, "max_ticks", "", MIN_MAX_TICKS, MAX_MAX_TICKS, errors
	)
	if parsed_max_ticks[1]:
		card.max_ticks = parsed_max_ticks[0]


static func _parse_int(
	data: Dictionary,
	key: String,
	base: String,
	min_value: int,
	max_value: int,
	errors: Array[CardError]
) -> Array:
	if not data.has(key):
		return [0, false]
	var value: Variant = data[key]
	var path: String = _join_path(base, key)
	if typeof(value) != TYPE_INT:
		_err(errors, ErrorCode.WRONG_TYPE, path, "'%s' must be an integer" % key)
		return [0, false]
	var number: int = value
	if number < min_value or number > max_value:
		_err(errors, ErrorCode.INVALID_RANGE, path, "'%s' is out of range" % key)
		return [0, false]
	return [number, true]


static func _parse_board(
	data: Dictionary,
	card: CardDefinition,
	allowed_set: Dictionary,
	allowed_valid: bool,
	errors: Array[CardError]
) -> void:
	if not data.has("board"):
		return
	var board_value: Variant = data["board"]
	if not (board_value is Dictionary):
		_err(errors, ErrorCode.WRONG_TYPE, "board", "must be an object")
		return
	var board: Dictionary = board_value
	_check_keys(board, BOARD_REQUIRED, [], "board", errors)
	var width_parsed: Array = _parse_int(
		board, "width", "board", MIN_DIMENSION, MAX_DIMENSION, errors
	)
	var height_parsed: Array = _parse_int(
		board, "height", "board", MIN_DIMENSION, MAX_DIMENSION, errors
	)
	var width: int = width_parsed[0]
	var height: int = height_parsed[0]
	card.width = width
	card.height = height
	var dims_valid: bool = width_parsed[1] and height_parsed[1]
	var occupied: Dictionary = {}
	_parse_blocked(board, card, occupied, width, height, dims_valid, errors)
	var seen_ids: Dictionary = {}
	var fixture_cells: Dictionary = {}
	_parse_sources(
		board, card, seen_ids, occupied, fixture_cells, width, height, dims_valid, errors
	)
	_parse_flowers(
		board, card, seen_ids, occupied, fixture_cells, width, height, dims_valid, errors
	)
	_parse_initial_tiles(
		board, card, occupied, allowed_set, allowed_valid, width, height, dims_valid, errors
	)


static func _parse_blocked(
	board: Dictionary,
	card: CardDefinition,
	occupied: Dictionary,
	width: int,
	height: int,
	dims_valid: bool,
	errors: Array[CardError]
) -> void:
	if not board.has("blocked"):
		return
	var value: Variant = board["blocked"]
	if not (value is Array):
		_err(errors, ErrorCode.WRONG_TYPE, "board.blocked", "must be an array")
		return
	var entries: Array = value
	for index: int in range(entries.size()):
		var base: String = "board.blocked[%d]" % index
		var entry: Variant = entries[index]
		if not (entry is Dictionary):
			_err(errors, ErrorCode.WRONG_TYPE, base, "entry must be an object")
			continue
		var item: Dictionary = entry
		var before: int = errors.size()
		_check_keys(item, BLOCKED_REQUIRED, [], base, errors)
		var parsed_cell: Array = _parse_cell(item, base, errors)
		var cell: Vector2i = parsed_cell[0]
		if parsed_cell[1] and dims_valid:
			if not _is_in_bounds(cell, width, height):
				_err(errors, ErrorCode.OUT_OF_BOUNDS, base, "cell is out of bounds")
			elif occupied.has(cell):
				_err(errors, ErrorCode.OVERLAPPING_CELL, base, "duplicate blocked cell")
			else:
				occupied[cell] = true
		if errors.size() == before:
			card.blocked.append(cell)


static func _parse_sources(
	board: Dictionary,
	card: CardDefinition,
	seen_ids: Dictionary,
	occupied: Dictionary,
	fixture_cells: Dictionary,
	width: int,
	height: int,
	dims_valid: bool,
	errors: Array[CardError]
) -> void:
	var path_key: String = "sources"
	_parse_fixture_entries(
		board,
		path_key,
		errors,
		func(entries: Array) -> void:
			for index: int in range(entries.size()):
				var base: String = "board.sources[%d]" % index
				var entry: Variant = entries[index]
				if not (entry is Dictionary):
					_err(errors, ErrorCode.WRONG_TYPE, base, "entry must be an object")
					continue
				var source: Dictionary = entry
				var before: int = errors.size()
				_check_keys(source, SOURCE_REQUIRED, [], base, errors)
				var id: String = _register_id(source, "id", base, seen_ids, errors)
				var parsed_cell: Array = _parse_cell(source, base, errors)
				var cell: Vector2i = parsed_cell[0]
				var in_bounds: bool = _register_fixture_cell(
					cell,
					parsed_cell[1],
					occupied,
					fixture_cells,
					base,
					"source",
					width,
					height,
					dims_valid,
					errors
				)
				var channel: int = _parse_channel(source, base, errors)
				var sides: Array[int] = _parse_source_sides(
					source, base, cell, in_bounds, width, height, errors
				)
				if errors.size() == before:
					card.sources.append(SourceDefinition.new(id, cell, channel, sides))
	)


static func _parse_fixture_entries(
	board: Dictionary, key: String, errors: Array[CardError], callback: Callable
) -> void:
	if not board.has(key):
		return
	var value: Variant = board[key]
	if not (value is Array):
		_err(errors, ErrorCode.WRONG_TYPE, "board.%s" % key, "must be an array")
		return
	var entries: Array = value
	callback.call(entries)


static func _register_id(
	data: Dictionary, key: String, base: String, seen_ids: Dictionary, errors: Array[CardError]
) -> String:
	var id: String = _require_string(data, key, "%s.%s" % [base, key], errors)
	if id.is_empty():
		return id
	if seen_ids.has(id):
		_err(errors, ErrorCode.DUPLICATE_ID, "%s.%s" % [base, key], "duplicate id '%s'" % id)
	else:
		seen_ids[id] = true
	return id


static func _parse_channel(source: Dictionary, base: String, errors: Array[CardError]) -> int:
	if not source.has("channel"):
		return Sg.CHANNEL_NONE
	var value: Variant = source["channel"]
	var path: String = base + ".channel"
	if typeof(value) != TYPE_STRING:
		_err(errors, ErrorCode.WRONG_TYPE, path, "must be a string")
		return Sg.CHANNEL_NONE
	if CHANNEL_NAMES.has(value):
		return CHANNEL_NAMES[value]
	_err(errors, ErrorCode.INVALID_VALUE, path, "must be 'water' or 'light'")
	return Sg.CHANNEL_NONE


static func _parse_source_sides(
	source: Dictionary,
	base: String,
	cell: Vector2i,
	cell_in_bounds: bool,
	width: int,
	height: int,
	errors: Array[CardError]
) -> Array[int]:
	var sides: Array[int] = []
	if not source.has("sides"):
		return sides
	var value: Variant = source["sides"]
	var path: String = base + ".sides"
	if not (value is Array):
		_err(errors, ErrorCode.WRONG_TYPE, path, "must be an array")
		return sides
	var entries: Array = value
	if entries.is_empty():
		_err(errors, ErrorCode.INVALID_VALUE, path, "must not be empty")
		return sides
	var seen: Dictionary = {}
	for index: int in range(entries.size()):
		var entry_path: String = "%s[%d]" % [path, index]
		var entry: Variant = entries[index]
		if typeof(entry) != TYPE_STRING:
			_err(errors, ErrorCode.WRONG_TYPE, entry_path, "must be a string")
			continue
		var side_name: String = entry
		if not DIRECTION_NAMES.has(side_name):
			_err(errors, ErrorCode.INVALID_VALUE, entry_path, "unknown side '%s'" % side_name)
			continue
		if seen.has(side_name):
			_err(errors, ErrorCode.INVALID_VALUE, entry_path, "duplicate side")
			continue
		seen[side_name] = true
		var direction: int = DIRECTION_NAMES[side_name]
		sides.append(direction)
		if cell_in_bounds:
			var target: Vector2i = cell + Sg.direction_offset(direction)
			if not _is_in_bounds(target, width, height):
				_err(errors, ErrorCode.SOURCE_SIDE_LEAVES_BOARD, entry_path, "side leaves board")
	return sides


static func _parse_flowers(
	board: Dictionary,
	card: CardDefinition,
	seen_ids: Dictionary,
	occupied: Dictionary,
	fixture_cells: Dictionary,
	width: int,
	height: int,
	dims_valid: bool,
	errors: Array[CardError]
) -> void:
	_parse_fixture_entries(
		board,
		"flowers",
		errors,
		func(entries: Array) -> void:
			for index: int in range(entries.size()):
				var base: String = "board.flowers[%d]" % index
				var entry: Variant = entries[index]
				if not (entry is Dictionary):
					_err(errors, ErrorCode.WRONG_TYPE, base, "entry must be an object")
					continue
				var flower: Dictionary = entry
				var before: int = errors.size()
				_check_keys(flower, FLOWER_REQUIRED, [], base, errors)
				var id: String = _register_id(flower, "id", base, seen_ids, errors)
				var parsed_cell: Array = _parse_cell(flower, base, errors)
				var cell: Vector2i = parsed_cell[0]
				_register_fixture_cell(
					cell,
					parsed_cell[1],
					occupied,
					fixture_cells,
					base,
					"flower",
					width,
					height,
					dims_valid,
					errors
				)
				var channels: int = _parse_required_channels(flower, base, errors)
				if errors.size() == before:
					card.flowers.append(FlowerDefinition.new(id, cell, channels))
	)


static func _parse_required_channels(
	flower: Dictionary, base: String, errors: Array[CardError]
) -> int:
	var mask: int = Sg.CHANNEL_NONE
	if not flower.has("required_channels"):
		return mask
	var path: String = base + ".required_channels"
	var value: Variant = flower["required_channels"]
	if not (value is Array):
		_err(errors, ErrorCode.WRONG_TYPE, path, "must be an array")
		return mask
	var entries: Array = value
	if entries.is_empty():
		_err(errors, ErrorCode.INVALID_VALUE, path, "must not be empty")
		return mask
	var seen: Dictionary = {}
	for index: int in range(entries.size()):
		var entry_path: String = "%s[%d]" % [path, index]
		var entry: Variant = entries[index]
		if typeof(entry) != TYPE_STRING:
			_err(errors, ErrorCode.WRONG_TYPE, entry_path, "must be a string")
			continue
		var channel_name: String = entry
		if not CHANNEL_NAMES.has(channel_name):
			_err(errors, ErrorCode.INVALID_VALUE, entry_path, "unknown channel")
			continue
		if seen.has(channel_name):
			_err(errors, ErrorCode.INVALID_VALUE, entry_path, "duplicate channel")
			continue
		seen[channel_name] = true
		mask |= CHANNEL_NAMES[channel_name]
	return mask


static func _parse_initial_tiles(
	board: Dictionary,
	card: CardDefinition,
	occupied: Dictionary,
	allowed_set: Dictionary,
	allowed_valid: bool,
	width: int,
	height: int,
	dims_valid: bool,
	errors: Array[CardError]
) -> void:
	if not board.has("initial_tiles"):
		return
	var value: Variant = board["initial_tiles"]
	if not (value is Array):
		_err(errors, ErrorCode.WRONG_TYPE, "board.initial_tiles", "must be an array")
		return
	var entries: Array = value
	var tile_cells: Dictionary = {}
	for index: int in range(entries.size()):
		var base: String = "board.initial_tiles[%d]" % index
		var entry: Variant = entries[index]
		if not (entry is Dictionary):
			_err(errors, ErrorCode.WRONG_TYPE, base, "entry must be an object")
			continue
		var tile_data: Dictionary = entry
		var before: int = errors.size()
		_check_keys(tile_data, TILE_REQUIRED, TILE_OPTIONAL, base, errors)
		var parsed_cell: Array = _parse_cell(tile_data, base, errors)
		var cell: Vector2i = parsed_cell[0]
		if parsed_cell[1] and dims_valid:
			if not _is_in_bounds(cell, width, height):
				_err(errors, ErrorCode.OUT_OF_BOUNDS, base, "cell is out of bounds")
			elif occupied.has(cell) or tile_cells.has(cell):
				_err(errors, ErrorCode.OVERLAPPING_CELL, base, "cell overlaps another cell")
			else:
				tile_cells[cell] = true
		var parsed_type: Array = _parse_tile_type(
			tile_data, base, allowed_set, allowed_valid, errors
		)
		var tile_type: int = parsed_type[0]
		var type_valid: bool = parsed_type[1]
		var rotation: int = _parse_int(tile_data, "rotation", base, 0, 3, errors)[0]
		var locked: bool = false
		if tile_data.has("locked"):
			var locked_value: Variant = tile_data["locked"]
			if typeof(locked_value) != TYPE_BOOL:
				_err(errors, ErrorCode.WRONG_TYPE, base + ".locked", "must be a bool")
			else:
				locked = locked_value
		var state_values: Array = _parse_tile_state(tile_data, base, tile_type, type_valid, errors)
		if errors.size() == before:
			var definition: InitialTileDefinition = InitialTileDefinition.new()
			definition.cell = cell
			definition.tile_type = tile_type
			definition.rotation = rotation
			definition.locked = locked
			definition.valve_open = state_values[0]
			definition.filter_channel = state_values[1]
			card.initial_tiles.append(definition)


static func _parse_tile_type(
	tile_data: Dictionary,
	base: String,
	allowed_set: Dictionary,
	allowed_valid: bool,
	errors: Array[CardError]
) -> Array:
	if not tile_data.has("type"):
		return [Sg.NO_TILE_TYPE, false]
	var value: Variant = tile_data["type"]
	var path: String = base + ".type"
	if typeof(value) != TYPE_STRING:
		_err(errors, ErrorCode.WRONG_TYPE, path, "must be a string")
		return [Sg.NO_TILE_TYPE, false]
	var type_name: String = value
	if not TILE_TYPE_NAMES.has(type_name):
		_err(errors, ErrorCode.INVALID_VALUE, path, "unknown tile type '%s'" % type_name)
		return [Sg.NO_TILE_TYPE, false]
	var tile_type: int = TILE_TYPE_NAMES[type_name]
	if allowed_valid and not allowed_set.has(tile_type):
		_err(
			errors,
			ErrorCode.DISALLOWED_INITIAL_TILE_TYPE,
			path,
			"initial tile type '%s' is not allowed" % type_name
		)
	return [tile_type, true]


static func _parse_tile_state(
	tile_data: Dictionary, base: String, tile_type: int, type_valid: bool, errors: Array[CardError]
) -> Array:
	var valve_open: bool = Sg.DEFAULT_VALVE_OPEN
	var filter_channel: int = Sg.DEFAULT_FILTER_CHANNEL
	if not tile_data.has("state"):
		return [valve_open, filter_channel]
	var value: Variant = tile_data["state"]
	var state_path: String = base + ".state"
	if not (value is Dictionary):
		_err(errors, ErrorCode.WRONG_TYPE, state_path, "must be an object")
		return [valve_open, filter_channel]
	var state: Dictionary = value
	var keys: Array = state.keys()
	keys.sort_custom(_variant_key_less)
	for key: Variant in keys:
		if typeof(key) != TYPE_STRING:
			_err(errors, ErrorCode.UNKNOWN_KEY, state_path, "state keys must be strings")
			continue
		var key_name: String = key
		var key_path: String = "%s.%s" % [state_path, key_name]
		if key_name != "valve_open" and key_name != "filter_channel":
			_err(errors, ErrorCode.UNKNOWN_KEY, key_path, "unknown state key '%s'" % key_name)
			continue
		if not type_valid:
			continue
		if key_name == "valve_open":
			if tile_type != Sg.TileType.VALVE:
				_err(errors, ErrorCode.INCOMPATIBLE_TILE_STATE, key_path, "requires a valve")
				continue
			var open_value: Variant = state[key]
			if typeof(open_value) != TYPE_BOOL:
				_err(errors, ErrorCode.WRONG_TYPE, key_path, "must be a bool")
			else:
				valve_open = open_value
			continue
		if tile_type != Sg.TileType.FILTER:
			_err(errors, ErrorCode.INCOMPATIBLE_TILE_STATE, key_path, "requires a filter")
			continue
		var channel_value: Variant = state[key]
		if typeof(channel_value) != TYPE_STRING:
			_err(errors, ErrorCode.WRONG_TYPE, key_path, "must be a string")
		elif not CHANNEL_NAMES.has(channel_value):
			_err(errors, ErrorCode.INVALID_VALUE, key_path, "must be 'water' or 'light'")
		else:
			filter_channel = CHANNEL_NAMES[channel_value]
	return [valve_open, filter_channel]


static func _flower_ids(card: CardDefinition) -> Dictionary:
	var ids: Dictionary = {}
	for flower: FlowerDefinition in card.flowers:
		ids[flower.id] = true
	return ids


static func _parse_bloom_targets(
	data: Dictionary, card: CardDefinition, errors: Array[CardError]
) -> void:
	if not data.has("bloom_targets"):
		return
	var code: int = ErrorCode.INVALID_BLOOM_TARGETS
	var value: Variant = data["bloom_targets"]
	if not (value is Array):
		_err(errors, code, "bloom_targets", "must be an array")
		return
	var entries: Array = value
	if entries.is_empty():
		_err(errors, code, "bloom_targets", "must not be empty")
		return
	var flower_ids: Dictionary = _flower_ids(card)
	var seen: Dictionary = {}
	for index: int in range(entries.size()):
		var path: String = "bloom_targets[%d]" % index
		var entry: Variant = entries[index]
		if typeof(entry) != TYPE_STRING:
			_err(errors, code, path, "must be a string")
			continue
		var id: String = entry
		if id.strip_edges().is_empty():
			_err(errors, code, path, "must not be empty")
			continue
		if seen.has(id):
			_err(errors, code, path, "duplicate bloom target '%s'" % id)
			continue
		seen[id] = true
		if not flower_ids.has(id):
			_err(errors, ErrorCode.UNKNOWN_CONSTRAINT_ID, path, "unknown flower id '%s'" % id)
			continue
		card.bloom_targets.append(id)


static func _parse_keep_closed(
	data: Dictionary, card: CardDefinition, errors: Array[CardError]
) -> void:
	if not data.has("keep_closed"):
		return
	var value: Variant = data["keep_closed"]
	if not (value is Array):
		_err(errors, ErrorCode.WRONG_TYPE, "keep_closed", "must be an array")
		return
	var entries: Array = value
	var flower_ids: Dictionary = _flower_ids(card)
	var seen: Dictionary = {}
	for index: int in range(entries.size()):
		var path: String = "keep_closed[%d]" % index
		var entry: Variant = entries[index]
		if typeof(entry) != TYPE_STRING:
			_err(errors, ErrorCode.WRONG_TYPE, path, "must be a string")
			continue
		var id: String = entry
		if id.strip_edges().is_empty():
			_err(errors, ErrorCode.INVALID_VALUE, path, "must not be empty")
			continue
		if seen.has(id):
			_err(errors, ErrorCode.DUPLICATE_ID, path, "duplicate keep_closed id '%s'" % id)
			continue
		seen[id] = true
		if not flower_ids.has(id):
			_err(errors, ErrorCode.UNKNOWN_CONSTRAINT_ID, path, "unknown flower id '%s'" % id)
			continue
		if card.bloom_targets.has(id):
			_err(
				errors,
				ErrorCode.OVERLAPPING_CONSTRAINT_ID,
				path,
				"%s is both bloom target and keep_closed" % id
			)
			continue
		card.keep_closed.append(id)


static func _register_fixture_cell(
	cell: Vector2i,
	coords_ok: bool,
	occupied: Dictionary,
	fixture_cells: Dictionary,
	base: String,
	label: String,
	width: int,
	height: int,
	dims_valid: bool,
	errors: Array[CardError]
) -> bool:
	if not coords_ok or not dims_valid:
		return false
	if not _is_in_bounds(cell, width, height):
		_err(errors, ErrorCode.OUT_OF_BOUNDS, base, "%s cell is out of bounds" % label)
		return false
	if occupied.has(cell):
		_err(errors, ErrorCode.OVERLAPPING_CELL, base, "%s cell overlaps another cell" % label)
		return false
	occupied[cell] = true
	fixture_cells[cell] = true
	return true


static func _parse_cell(item: Dictionary, base: String, errors: Array[CardError]) -> Array:
	var x: int = 0
	var y: int = 0
	var ok: bool = true
	for key: String in ["x", "y"]:
		if not item.has(key):
			ok = false
			continue
		var value: Variant = item[key]
		if typeof(value) != TYPE_INT:
			_err(errors, ErrorCode.WRONG_TYPE, "%s.%s" % [base, key], "must be an integer")
			ok = false
		elif key == "x":
			x = value
		else:
			y = value
	return [Vector2i(x, y), ok]


static func _require_string(
	data: Dictionary, key: String, path: String, errors: Array[CardError]
) -> String:
	if not data.has(key):
		return ""
	var value: Variant = data[key]
	if typeof(value) != TYPE_STRING:
		_err(errors, ErrorCode.WRONG_TYPE, path, "'%s' must be a string" % key)
		return ""
	var text: String = value
	if text.strip_edges().is_empty():
		_err(errors, ErrorCode.INVALID_VALUE, path, "'%s' must not be empty" % key)
		return ""
	return text


static func _check_keys(
	data: Dictionary,
	required: Array[String],
	optional: Array[String],
	path: String,
	errors: Array[CardError]
) -> void:
	for key: String in required:
		if not data.has(key):
			_err(errors, ErrorCode.MISSING_KEY, _join_path(path, key), "missing key '%s'" % key)
	var allowed: Dictionary = {}
	for key: String in required:
		allowed[key] = true
	for key: String in optional:
		allowed[key] = true
	var keys: Array = data.keys()
	keys.sort_custom(_variant_key_less)
	for key: Variant in keys:
		if typeof(key) != TYPE_STRING or not allowed.has(key):
			_err(errors, ErrorCode.UNKNOWN_KEY, _join_path(path, str(key)), "unknown key")


static func _join_path(path: String, key: String) -> String:
	if path.is_empty():
		return key
	return "%s.%s" % [path, key]


static func _variant_key_less(a: Variant, b: Variant) -> bool:
	return str(a) < str(b)


static func _is_in_bounds(cell: Vector2i, width: int, height: int) -> bool:
	return cell.x >= 0 and cell.x < width and cell.y >= 0 and cell.y < height


static func _err(errors: Array[CardError], code: int, path: String, message: String) -> void:
	errors.append(CardError.new(code, path, message))
