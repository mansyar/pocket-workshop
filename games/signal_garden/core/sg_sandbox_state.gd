class_name SgSandboxState
extends RefCounted

## Pure Sandbox profile schema helpers for Signal Garden (FR-5, FR-6, NFR-1, NFR-2).
## Pure data logic only: no scene tree, file access, network, or randomness.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const Presets := preload("res://games/signal_garden/core/sg_sandbox_presets.gd")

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
const CHANNEL_NAMES: Dictionary = {"water": Sg.CHANNEL_WATER, "light": Sg.CHANNEL_LIGHT}
const DEFAULT_VALVE_OPEN: bool = Sg.DEFAULT_VALVE_OPEN
const DEFAULT_FILTER_CHANNEL: String = "water"
const SAFE_INT_LIMIT: float = 9007199254740992.0


static func defaults() -> Dictionary:
	return {"seed": Presets.DEFAULT_SEED, "tiles": []}


## Returns the canonical fresh starting layout for a known seed, or defaults.
static func default_for_seed(seed: String) -> Dictionary:
	if not Presets.has_preset(seed):
		return defaults()
	var preset: Dictionary = Presets.get_preset(seed)
	var tiles: Array = []
	for setup: Sg.TileSetup in preset["tiles"]:
		tiles.append(tile_to_dict(setup.cell, setup.state))
	_sort_tiles(tiles)
	return {"seed": seed, "tiles": tiles}


static func normalize_seed(value: Variant) -> String:
	if typeof(value) == TYPE_STRING:
		var seed: String = (value as String).strip_edges()
		if Presets.has_preset(seed):
			return seed
	return Presets.DEFAULT_SEED


## Normalizes any persisted sandbox-shaped value to the canonical schema shape.
static func normalize(value: Variant) -> Dictionary:
	if not (value is Dictionary):
		return defaults()
	var source: Dictionary = value
	var seed_value: Variant = source.get("seed", null)
	if typeof(seed_value) != TYPE_STRING:
		return defaults()
	var seed: String = (seed_value as String).strip_edges()
	if not Presets.has_preset(seed):
		return defaults()
	var tiles_value: Variant = source.get("tiles", null)
	if not (tiles_value is Array):
		return default_for_seed(seed)
	var preset: Dictionary = Presets.get_preset(seed)
	var width: int = int(preset["width"])
	var height: int = int(preset["height"])
	var blocked: Dictionary = _cell_set(preset["blocked"])
	var fixtures: Dictionary = _fixture_cell_set(preset)
	var seen: Dictionary = {}
	var tiles: Array = []
	for entry: Variant in tiles_value as Array:
		var tile: Variant = _normalize_tile(entry, width, height, blocked, fixtures)
		if tile == null:
			continue
		var cell: Vector2i = Vector2i(tile["x"], tile["y"])
		if seen.has(cell):
			continue
		seen[cell] = true
		tiles.append(tile)
	_sort_tiles(tiles)
	return {"seed": seed, "tiles": tiles}


static func tile_to_dict(cell: Vector2i, tile: Sg.TileState) -> Dictionary:
	if tile == null:
		return {}
	return {
		"x": cell.x,
		"y": cell.y,
		"type": _tile_type_name(tile.tile_type),
		"rotation": tile.rotation,
		"valve_open": tile.valve_open,
		"filter_channel": _channel_name(tile.filter_channel),
	}


## Serializes every placed tile on a board (including preset starters) in canonical order.
static func encode_board(seed: String, board: Variant) -> Dictionary:
	var resolved_seed: String = normalize_seed(seed)
	if board == null or not (board is BoardCore):
		return default_for_seed(resolved_seed)
	var tiles: Array = []
	for cell: Vector2i in board.get_tile_cells():
		var tile: Sg.TileState = board.get_tile(cell)
		tiles.append(tile_to_dict(cell, tile))
	_sort_tiles(tiles)
	return normalize({"seed": resolved_seed, "tiles": tiles})


## Builds a BoardState config preserving the seed's fixtures/blocked cells and saved tiles.
static func to_board_config(layout: Variant) -> Dictionary:
	var normalized: Dictionary = normalize(layout)
	var seed: String = normalized["seed"]
	var preset: Dictionary = Presets.get_preset(seed)
	var tile_setups: Array = []
	for entry: Dictionary in normalized["tiles"]:
		var cell: Vector2i = Vector2i(int(entry["x"]), int(entry["y"]))
		var tile_type: int = TILE_TYPE_NAMES[entry["type"]]
		var filter_channel: int = CHANNEL_NAMES[entry["filter_channel"]]
		var state: Sg.TileState = Sg.TileState.new(
			tile_type, int(entry["rotation"]), false, bool(entry["valve_open"]), filter_channel
		)
		tile_setups.append(Sg.TileSetup.new(cell, state))
	return {
		"width": preset["width"],
		"height": preset["height"],
		"allowed_tiles": preset["allowed_tiles"],
		"blocked": preset["blocked"],
		"sources": preset["sources"],
		"flowers": preset["flowers"],
		"tiles": tile_setups,
	}


static func create_board(layout: Variant) -> BoardState.CreationResult:
	return BoardCore.create(to_board_config(layout))


static func _normalize_tile(
	entry: Variant, width: int, height: int, blocked: Dictionary, fixtures: Dictionary
) -> Variant:
	if not (entry is Dictionary):
		return null
	var source: Dictionary = entry
	var cell_value: Variant = _normalize_cell(source, width, height, blocked, fixtures)
	if cell_value == null:
		return null
	var cell: Vector2i = cell_value
	var type_name: String = _normalize_type_name(source.get("type", null))
	if type_name.is_empty():
		return null
	var rotation_value: Variant = _normalize_rotation(source)
	if rotation_value == null:
		return null
	var valve_open: bool = DEFAULT_VALVE_OPEN
	if source.has("valve_open") and typeof(source["valve_open"]) == TYPE_BOOL:
		valve_open = source["valve_open"]
	var filter_channel: String = DEFAULT_FILTER_CHANNEL
	if source.has("filter_channel"):
		var channel_value: Variant = source["filter_channel"]
		if typeof(channel_value) == TYPE_STRING and CHANNEL_NAMES.has(channel_value as String):
			filter_channel = channel_value as String
	return {
		"x": cell.x,
		"y": cell.y,
		"type": type_name,
		"rotation": int(rotation_value),
		"valve_open": valve_open,
		"filter_channel": filter_channel,
	}


static func _normalize_cell(
	source: Dictionary, width: int, height: int, blocked: Dictionary, fixtures: Dictionary
) -> Variant:
	if not source.has("x") or not source.has("y"):
		return null
	var x_value: Variant = _as_int(source.get("x", null))
	var y_value: Variant = _as_int(source.get("y", null))
	if x_value == null or y_value == null:
		return null
	var x: int = x_value
	var y: int = y_value
	if x < 0 or x >= width or y < 0 or y >= height:
		return null
	var cell: Vector2i = Vector2i(x, y)
	if blocked.has(cell) or fixtures.has(cell):
		return null
	return cell


static func _normalize_type_name(value: Variant) -> String:
	if typeof(value) != TYPE_STRING:
		return ""
	var type_name: String = value as String
	if not TILE_TYPE_NAMES.has(type_name):
		return ""
	return type_name


static func _normalize_rotation(source: Dictionary) -> Variant:
	if not source.has("rotation"):
		return Sg.DEFAULT_ROTATION
	var rotation_value: Variant = _as_int(source.get("rotation", null))
	if rotation_value == null:
		return null
	if not Sg.is_valid_rotation(rotation_value):
		return null
	return rotation_value


static func _as_int(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) == TYPE_FLOAT:
		var number: float = value
		if (
			is_finite(number)
			and number == floor(number)
			and number >= -SAFE_INT_LIMIT
			and number <= SAFE_INT_LIMIT
		):
			return int(number)
	return null


static func _cell_set(cells: Array) -> Dictionary:
	var result: Dictionary = {}
	for cell: Vector2i in cells:
		result[cell] = true
	return result


static func _fixture_cell_set(preset: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for source: Sg.SourceFixture in preset["sources"]:
		result[source.cell] = true
	for flower: Sg.FlowerFixture in preset["flowers"]:
		result[flower.cell] = true
	return result


static func _tile_type_name(tile_type: int) -> String:
	for name: String in TILE_TYPE_NAMES.keys():
		if TILE_TYPE_NAMES[name] == tile_type:
			return name
	return ""


static func _channel_name(channel: int) -> String:
	if channel == Sg.CHANNEL_LIGHT:
		return "light"
	return "water"


static func _sort_tiles(tiles: Array) -> void:
	tiles.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			if a["y"] != b["y"]:
				return int(a["y"]) < int(b["y"])
			return int(a["x"]) < int(b["x"])
	)
