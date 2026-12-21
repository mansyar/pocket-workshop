class_name BoardState
extends RefCounted

## Editable, deterministic board state for Signal Garden (FR-2).
## Pure data: no scene tree, RNG, I/O, or global state.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")


class BoardError:
	extends RefCounted
	var code: int = 0
	var message: String = ""

	func _init(p_code: int = 0, p_message: String = "") -> void:
		code = p_code
		message = p_message

	func is_ok() -> bool:
		return code == 0


class CreationResult:
	extends RefCounted
	var board: Variant = null
	var error: Variant = null

	func _init(p_board: Variant = null, p_error: Variant = null) -> void:
		board = p_board
		error = p_error


var width: int:
	get:
		return _width
var height: int:
	get:
		return _height

var _width: int = Sg.DEFAULT_WIDTH
var _height: int = Sg.DEFAULT_HEIGHT
var _blocked: Dictionary = {}
var _sources: Array[Sg.SourceFixture] = []
var _flowers: Array[Sg.FlowerFixture] = []
var _fixture_cells: Dictionary = {}
var _fixture_ids: Dictionary = {}
var _tiles: Dictionary = {}
var _initial_tiles: Dictionary = {}
var _allowed_tile_types: Array[int] = []


func _init() -> void:
	_allowed_tile_types = Sg.all_tile_types()


static func create(config: Dictionary = {}) -> CreationResult:
	var board: BoardState = BoardState.new()
	var error: BoardError = board._apply_config(config)
	if not error.is_ok():
		return CreationResult.new(null, error)
	board._capture_initial_state()
	return CreationResult.new(board, BoardError.new())


func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < _width and cell.y >= 0 and cell.y < _height


func is_blocked(cell: Vector2i) -> bool:
	return _blocked.has(cell)


func is_fixture(cell: Vector2i) -> bool:
	return _fixture_cells.has(cell)


func has_tile(cell: Vector2i) -> bool:
	return _tiles.has(cell)


func get_tile(cell: Vector2i) -> Sg.TileState:
	if not _tiles.has(cell):
		return null
	var tile: Sg.TileState = _tiles[cell]
	return tile.copy()


func get_tile_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for cell: Vector2i in _tiles.keys():
		cells.append(cell)
	cells.sort_custom(_cell_less_than)
	return cells


func get_blocked_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for cell: Vector2i in _blocked.keys():
		cells.append(cell)
	cells.sort_custom(_cell_less_than)
	return cells


func get_sources() -> Array[Sg.SourceFixture]:
	var result: Array[Sg.SourceFixture] = []
	for source: Sg.SourceFixture in _sources:
		result.append(source.copy())
	return result


func get_flowers() -> Array[Sg.FlowerFixture]:
	var result: Array[Sg.FlowerFixture] = []
	for flower: Sg.FlowerFixture in _flowers:
		result.append(flower.copy())
	return result


func get_allowed_tile_types() -> Array[int]:
	var result: Array[int] = []
	result.append_array(_allowed_tile_types)
	return result


func is_tile_type_allowed(tile_type: int) -> bool:
	return _allowed_tile_types.has(tile_type)


func unlocked_tile_count() -> int:
	var count: int = 0
	for cell: Vector2i in _tiles.keys():
		var tile: Sg.TileState = _tiles[cell]
		if not tile.locked:
			count += 1
	return count


func place_tile(
	cell: Vector2i, tile_type: int, rotation: int = Sg.DEFAULT_ROTATION, locked: bool = false
) -> BoardError:
	var target_error: BoardError = _validate_target_cell(cell)
	if not target_error.is_ok():
		return target_error
	if _tiles.has(cell):
		return _error(Sg.ErrorCode.OCCUPIED_CELL, "cell already has a tile")
	if not Sg.is_valid_tile_type(tile_type):
		return _error(Sg.ErrorCode.INVALID_TILE_TYPE, "unknown tile type")
	if not _allowed_tile_types.has(tile_type):
		return _error(Sg.ErrorCode.DISALLOWED_TILE_TYPE, "tile type is not allowed")
	if not Sg.is_valid_rotation(rotation):
		return _error(Sg.ErrorCode.INVALID_ROTATION, "rotation must be 0..3")
	_tiles[cell] = Sg.TileState.new(tile_type, rotation, locked)
	return _ok()


func rotate_tile(cell: Vector2i) -> BoardError:
	var tile_error: BoardError = _validate_existing_tile(cell)
	if not tile_error.is_ok():
		return tile_error
	var tile: Sg.TileState = _tiles[cell]
	tile.rotation = Sg.rotate_rotation(tile.rotation, 1)
	return _ok()


func remove_tile(cell: Vector2i) -> BoardError:
	var tile_error: BoardError = _validate_existing_tile(cell)
	if not tile_error.is_ok():
		return tile_error
	_tiles.erase(cell)
	return _ok()


func toggle_valve(cell: Vector2i) -> BoardError:
	var tile_error: BoardError = _validate_existing_tile(cell)
	if not tile_error.is_ok():
		return tile_error
	var tile: Sg.TileState = _tiles[cell]
	if tile.tile_type != Sg.TileType.VALVE:
		return _error(Sg.ErrorCode.NOT_A_VALVE, "tile is not a valve")
	tile.valve_open = not tile.valve_open
	return _ok()


func set_filter_channel(cell: Vector2i, channel: int) -> BoardError:
	var tile_error: BoardError = _validate_existing_tile(cell)
	if not tile_error.is_ok():
		return tile_error
	var tile: Sg.TileState = _tiles[cell]
	if tile.tile_type != Sg.TileType.FILTER:
		return _error(Sg.ErrorCode.NOT_A_FILTER, "tile is not a filter")
	if channel != Sg.CHANNEL_WATER and channel != Sg.CHANNEL_LIGHT:
		return _error(Sg.ErrorCode.INVALID_FILTER_CHANNEL, "filter channel must be Water or Light")
	tile.filter_channel = channel
	return _ok()


func reset() -> void:
	_tiles.clear()
	var cells: Array[Vector2i] = []
	for cell: Vector2i in _initial_tiles.keys():
		cells.append(cell)
	cells.sort_custom(_cell_less_than)
	for cell: Vector2i in cells:
		var initial: Sg.TileState = _initial_tiles[cell]
		_tiles[cell] = initial.copy()


func copy() -> BoardState:
	var duplicate: BoardState = BoardState.new()
	duplicate._width = _width
	duplicate._height = _height
	duplicate._blocked = _blocked.duplicate()
	duplicate._fixture_cells = _fixture_cells.duplicate()
	duplicate._fixture_ids = _fixture_ids.duplicate()
	duplicate._allowed_tile_types = []
	duplicate._allowed_tile_types.append_array(_allowed_tile_types)
	for source: Sg.SourceFixture in _sources:
		duplicate._sources.append(source.copy())
	for flower: Sg.FlowerFixture in _flowers:
		duplicate._flowers.append(flower.copy())
	for cell: Vector2i in get_tile_cells():
		var tile: Sg.TileState = _tiles[cell]
		duplicate._tiles[cell] = tile.copy()
	var initial_cells: Array[Vector2i] = []
	for cell: Vector2i in _initial_tiles.keys():
		initial_cells.append(cell)
	initial_cells.sort_custom(_cell_less_than)
	for cell: Vector2i in initial_cells:
		var initial: Sg.TileState = _initial_tiles[cell]
		duplicate._initial_tiles[cell] = initial.copy()
	return duplicate


func _apply_config(config: Dictionary) -> BoardError:
	var dimensions_error: BoardError = _apply_dimensions(config)
	if not dimensions_error.is_ok():
		return dimensions_error
	var allowed_error: BoardError = _apply_allowed_tiles(config)
	if not allowed_error.is_ok():
		return allowed_error
	var blocked_error: BoardError = _apply_blocked(config)
	if not blocked_error.is_ok():
		return blocked_error
	var fixtures_error: BoardError = _apply_fixtures(config)
	if not fixtures_error.is_ok():
		return fixtures_error
	return _apply_tiles(config)


func _apply_dimensions(config: Dictionary) -> BoardError:
	var width_value: Variant = config.get("width", Sg.DEFAULT_WIDTH)
	if typeof(width_value) != TYPE_INT:
		return _error(Sg.ErrorCode.INVALID_DIMENSIONS, "width must be an integer")
	var new_width: int = width_value
	if new_width < Sg.MIN_DIMENSION or new_width > Sg.MAX_DIMENSION:
		return _error(Sg.ErrorCode.INVALID_DIMENSIONS, "width must be 1..12")
	var height_value: Variant = config.get("height", Sg.DEFAULT_HEIGHT)
	if typeof(height_value) != TYPE_INT:
		return _error(Sg.ErrorCode.INVALID_DIMENSIONS, "height must be an integer")
	var new_height: int = height_value
	if new_height < Sg.MIN_DIMENSION or new_height > Sg.MAX_DIMENSION:
		return _error(Sg.ErrorCode.INVALID_DIMENSIONS, "height must be 1..12")
	_width = new_width
	_height = new_height
	return _ok()


func _apply_allowed_tiles(config: Dictionary) -> BoardError:
	var allowed_value: Variant = config.get("allowed_tiles", null)
	if allowed_value == null:
		_allowed_tile_types = Sg.all_tile_types()
		return _ok()
	if not (allowed_value is Array):
		return _error(Sg.ErrorCode.INVALID_ALLOWED_TILES, "allowed_tiles must be an array")
	var allowed_entries: Array = allowed_value
	if allowed_entries.is_empty():
		return _error(Sg.ErrorCode.INVALID_ALLOWED_TILES, "allowed_tiles must not be empty")
	var seen: Dictionary = {}
	var parsed: Array[int] = []
	for entry: Variant in allowed_entries:
		if typeof(entry) != TYPE_INT:
			return _error(Sg.ErrorCode.INVALID_ALLOWED_TILES, "allowed tile types must be ints")
		var tile_type: int = entry
		if not Sg.is_valid_tile_type(tile_type) or seen.has(tile_type):
			return _error(Sg.ErrorCode.INVALID_ALLOWED_TILES, "invalid or duplicate tile type")
		seen[tile_type] = true
		parsed.append(tile_type)
	parsed.sort()
	_allowed_tile_types = parsed
	return _ok()


func _apply_blocked(config: Dictionary) -> BoardError:
	var blocked_value: Variant = config.get("blocked", [])
	if not (blocked_value is Array):
		return _error(Sg.ErrorCode.INVALID_CONFIG, "blocked must be an array")
	var blocked_entries: Array = blocked_value
	for entry: Variant in blocked_entries:
		if typeof(entry) != TYPE_VECTOR2I:
			return _error(Sg.ErrorCode.INVALID_CONFIG, "blocked entries must be cells")
		var cell: Vector2i = entry
		if not is_in_bounds(cell):
			return _error(Sg.ErrorCode.OUT_OF_BOUNDS, "blocked cell is out of bounds")
		if _blocked.has(cell):
			return _error(Sg.ErrorCode.OVERLAPPING_CELL, "duplicate blocked cell")
		_blocked[cell] = true
	return _ok()


func _apply_fixtures(config: Dictionary) -> BoardError:
	var sources_error: BoardError = _apply_sources(config)
	if not sources_error.is_ok():
		return sources_error
	var flowers_error: BoardError = _apply_flowers(config)
	if not flowers_error.is_ok():
		return flowers_error
	_sources.sort_custom(_source_id_less)
	_flowers.sort_custom(_flower_id_less)
	return _ok()


func _apply_sources(config: Dictionary) -> BoardError:
	var sources_value: Variant = config.get("sources", [])
	if not (sources_value is Array):
		return _error(Sg.ErrorCode.INVALID_CONFIG, "sources must be an array")
	var source_entries: Array = sources_value
	for entry: Variant in source_entries:
		if not (entry is Sg.SourceFixture):
			return _error(Sg.ErrorCode.INVALID_FIXTURE, "source entries must be fixtures")
		var source_error: BoardError = _add_source(entry)
		if not source_error.is_ok():
			return source_error
	return _ok()


func _apply_flowers(config: Dictionary) -> BoardError:
	var flowers_value: Variant = config.get("flowers", [])
	if not (flowers_value is Array):
		return _error(Sg.ErrorCode.INVALID_CONFIG, "flowers must be an array")
	var flower_entries: Array = flowers_value
	for entry: Variant in flower_entries:
		if not (entry is Sg.FlowerFixture):
			return _error(Sg.ErrorCode.INVALID_FIXTURE, "flower entries must be fixtures")
		var flower_error: BoardError = _add_flower(entry)
		if not flower_error.is_ok():
			return flower_error
	return _ok()


func _add_source(fixture: Sg.SourceFixture) -> BoardError:
	var common_error: BoardError = _validate_fixture_common(fixture.id, fixture.cell)
	if not common_error.is_ok():
		return common_error
	if not Sg.is_valid_channel_mask(fixture.channel):
		return _error(Sg.ErrorCode.INVALID_CHANNEL, "source channel mask is invalid")
	var sides_error: BoardError = _validate_source_sides(fixture.cell, fixture.sides)
	if not sides_error.is_ok():
		return sides_error
	_sources.append(fixture.copy())
	_fixture_cells[fixture.cell] = true
	_fixture_ids[fixture.id] = true
	return _ok()


func _add_flower(fixture: Sg.FlowerFixture) -> BoardError:
	var common_error: BoardError = _validate_fixture_common(fixture.id, fixture.cell)
	if not common_error.is_ok():
		return common_error
	if not Sg.is_valid_channel_mask(fixture.required_channels):
		return _error(Sg.ErrorCode.INVALID_CHANNEL, "flower channel mask is invalid")
	_flowers.append(fixture.copy())
	_fixture_cells[fixture.cell] = true
	_fixture_ids[fixture.id] = true
	return _ok()


func _validate_fixture_common(fixture_id: String, cell: Vector2i) -> BoardError:
	if fixture_id.strip_edges().is_empty():
		return _error(Sg.ErrorCode.INVALID_FIXTURE, "fixture id must not be empty")
	if _fixture_ids.has(fixture_id):
		return _error(Sg.ErrorCode.DUPLICATE_ID, "duplicate fixture id")
	if not is_in_bounds(cell):
		return _error(Sg.ErrorCode.OUT_OF_BOUNDS, "fixture cell is out of bounds")
	if _blocked.has(cell) or _fixture_cells.has(cell):
		return _error(Sg.ErrorCode.OVERLAPPING_CELL, "fixture overlaps another cell")
	return _ok()


func _validate_source_sides(cell: Vector2i, sides: Array[int]) -> BoardError:
	if sides.is_empty():
		return _error(Sg.ErrorCode.INVALID_SOURCE_SIDES, "source needs an output side")
	var seen: Dictionary = {}
	for side: int in sides:
		if not Sg.is_valid_direction(side):
			return _error(Sg.ErrorCode.INVALID_SOURCE_SIDES, "source side is not a direction")
		if seen.has(side):
			return _error(Sg.ErrorCode.INVALID_SOURCE_SIDES, "source sides must be unique")
		seen[side] = true
		var target: Vector2i = cell + Sg.direction_offset(side)
		if not is_in_bounds(target):
			return _error(Sg.ErrorCode.INVALID_SOURCE_SIDES, "source side leaves the board")
	return _ok()


func _apply_tiles(config: Dictionary) -> BoardError:
	var tiles_value: Variant = config.get("tiles", [])
	if not (tiles_value is Array):
		return _error(Sg.ErrorCode.INVALID_CONFIG, "tiles must be an array")
	var tile_entries: Array = tiles_value
	for entry: Variant in tile_entries:
		if not (entry is Sg.TileSetup):
			return _error(Sg.ErrorCode.INVALID_CONFIG, "tile entries must be setups")
		var tile_error: BoardError = _add_initial_tile(entry)
		if not tile_error.is_ok():
			return tile_error
	return _ok()


func _add_initial_tile(setup: Sg.TileSetup) -> BoardError:
	var cell: Vector2i = setup.cell
	var target_error: BoardError = _validate_target_cell(cell)
	if not target_error.is_ok():
		return target_error
	if _tiles.has(cell):
		return _error(Sg.ErrorCode.OCCUPIED_CELL, "tile cell is already occupied")
	var state_error: BoardError = _validate_tile_state(setup.state)
	if not state_error.is_ok():
		return state_error
	_tiles[cell] = setup.state.copy()
	return _ok()


func _validate_tile_state(state: Sg.TileState) -> BoardError:
	if state == null:
		return _error(Sg.ErrorCode.INVALID_CONFIG, "tile setup needs state")
	if not Sg.is_valid_tile_type(state.tile_type):
		return _error(Sg.ErrorCode.INVALID_TILE_TYPE, "unknown tile type")
	if not _allowed_tile_types.has(state.tile_type):
		return _error(Sg.ErrorCode.DISALLOWED_TILE_TYPE, "tile type is not allowed")
	if not Sg.is_valid_rotation(state.rotation):
		return _error(Sg.ErrorCode.INVALID_ROTATION, "rotation must be 0..3")
	if state.filter_channel != Sg.CHANNEL_WATER and state.filter_channel != Sg.CHANNEL_LIGHT:
		return _error(Sg.ErrorCode.INVALID_FILTER_CHANNEL, "filter channel must be Water or Light")
	return _ok()


func _capture_initial_state() -> void:
	_initial_tiles.clear()
	for cell: Vector2i in get_tile_cells():
		var tile: Sg.TileState = _tiles[cell]
		_initial_tiles[cell] = tile.copy()


func _validate_target_cell(cell: Vector2i) -> BoardError:
	if not is_in_bounds(cell):
		return _error(Sg.ErrorCode.OUT_OF_BOUNDS, "cell is outside the board")
	if _blocked.has(cell):
		return _error(Sg.ErrorCode.BLOCKED_CELL, "cell is blocked")
	if _fixture_cells.has(cell):
		return _error(Sg.ErrorCode.FIXTURE_CELL, "cell holds a fixture")
	return _ok()


func _validate_existing_tile(cell: Vector2i) -> BoardError:
	var target_error: BoardError = _validate_target_cell(cell)
	if not target_error.is_ok():
		return target_error
	if not _tiles.has(cell):
		return _error(Sg.ErrorCode.EMPTY_CELL, "cell has no tile")
	var tile: Sg.TileState = _tiles[cell]
	if tile.locked:
		return _error(Sg.ErrorCode.LOCKED_TILE, "tile is locked")
	return _ok()


func _cell_less_than(a: Vector2i, b: Vector2i) -> bool:
	if a.y != b.y:
		return a.y < b.y
	return a.x < b.x


func _source_id_less(a: Sg.SourceFixture, b: Sg.SourceFixture) -> bool:
	return a.id < b.id


func _flower_id_less(a: Sg.FlowerFixture, b: Sg.FlowerFixture) -> bool:
	return a.id < b.id


func _ok() -> BoardError:
	return BoardError.new(Sg.ErrorCode.NONE, "")


func _error(code: int, message: String) -> BoardError:
	return BoardError.new(code, message)
