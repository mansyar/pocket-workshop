class_name SgTypes
extends RefCounted

## Shared typed constants and value helpers for the Signal Garden core.
## This script is pure data and helpers: no scene tree, RNG, I/O, or global state.

enum Direction {
	NORTH = 0,
	EAST = 1,
	SOUTH = 2,
	WEST = 3,
}

enum TileType {
	STRAIGHT,
	ELBOW,
	SPLITTER,
	BRIDGE,
	VALVE,
	DELAY,
	FILTER,
	GATE,
}

enum ErrorCode {
	NONE,
	INVALID_DIMENSIONS,
	INVALID_CONFIG,
	OUT_OF_BOUNDS,
	BLOCKED_CELL,
	FIXTURE_CELL,
	OCCUPIED_CELL,
	EMPTY_CELL,
	LOCKED_TILE,
	DISALLOWED_TILE_TYPE,
	INVALID_TILE_TYPE,
	INVALID_ROTATION,
	INVALID_CHANNEL,
	INVALID_FILTER_CHANNEL,
	INVALID_FIXTURE,
	DUPLICATE_ID,
	OVERLAPPING_CELL,
	INVALID_SOURCE_SIDES,
	INVALID_ALLOWED_TILES,
	NOT_A_VALVE,
	NOT_A_FILTER,
}

const CHANNEL_NONE: int = 0
const CHANNEL_WATER: int = 1
const CHANNEL_LIGHT: int = 2
const CHANNEL_ALL: int = CHANNEL_WATER | CHANNEL_LIGHT

const MIN_DIMENSION: int = 1
const MAX_DIMENSION: int = 12
const DEFAULT_WIDTH: int = 7
const DEFAULT_HEIGHT: int = 7

const ROTATION_COUNT: int = 4
const DEFAULT_ROTATION: int = 0

const DEFAULT_VALVE_OPEN: bool = true
const DEFAULT_FILTER_CHANNEL: int = CHANNEL_WATER

const NO_DIRECTION: int = -1
const NO_TILE_TYPE: int = -1


class TileState:
	extends RefCounted
	var tile_type: int = 0
	var rotation: int = 0
	var locked: bool = false
	var valve_open: bool = true
	var filter_channel: int = 1

	func _init(
		p_tile_type: int = 0,
		p_rotation: int = 0,
		p_locked: bool = false,
		p_valve_open: bool = true,
		p_filter_channel: int = 1
	) -> void:
		tile_type = p_tile_type
		rotation = p_rotation
		locked = p_locked
		valve_open = p_valve_open
		filter_channel = p_filter_channel

	func copy() -> TileState:
		return TileState.new(tile_type, rotation, locked, valve_open, filter_channel)

	func equals(other: TileState) -> bool:
		if other == null:
			return false
		return (
			tile_type == other.tile_type
			and rotation == other.rotation
			and locked == other.locked
			and valve_open == other.valve_open
			and filter_channel == other.filter_channel
		)


class SourceFixture:
	extends RefCounted
	var id: String = ""
	var cell: Vector2i = Vector2i.ZERO
	var channel: int = 1
	var sides: Array[int] = []

	func _init(
		p_id: String = "",
		p_cell: Vector2i = Vector2i.ZERO,
		p_channel: int = 1,
		p_sides: Array[int] = []
	) -> void:
		id = p_id
		cell = p_cell
		channel = p_channel
		sides.clear()
		sides.append_array(p_sides)

	func copy() -> SourceFixture:
		var copied_sides: Array[int] = []
		copied_sides.append_array(sides)
		return SourceFixture.new(id, cell, channel, copied_sides)


class FlowerFixture:
	extends RefCounted
	var id: String = ""
	var cell: Vector2i = Vector2i.ZERO
	var required_channels: int = 1

	func _init(
		p_id: String = "", p_cell: Vector2i = Vector2i.ZERO, p_required_channels: int = 1
	) -> void:
		id = p_id
		cell = p_cell
		required_channels = p_required_channels

	func copy() -> FlowerFixture:
		return FlowerFixture.new(id, cell, required_channels)


class TileSetup:
	extends RefCounted
	var cell: Vector2i = Vector2i.ZERO
	var state: TileState = null

	func _init(p_cell: Vector2i = Vector2i.ZERO, p_state: TileState = null) -> void:
		cell = p_cell
		if p_state != null:
			state = p_state.copy()
		else:
			state = TileState.new()

	func copy() -> TileSetup:
		return TileSetup.new(cell, state)


static func is_valid_channel_mask(mask: int) -> bool:
	return mask != CHANNEL_NONE and (mask & ~CHANNEL_ALL) == 0


static func has_channel(mask: int, channel: int) -> bool:
	return (mask & channel) != 0


static func is_valid_direction(direction: int) -> bool:
	return direction >= Direction.NORTH and direction <= Direction.WEST


static func opposite(direction: int) -> int:
	if not is_valid_direction(direction):
		return NO_DIRECTION
	return (direction + 2) % ROTATION_COUNT


static func rotate_clockwise(direction: int, steps: int = 1) -> int:
	if not is_valid_direction(direction):
		return NO_DIRECTION
	return posmod(direction + steps, ROTATION_COUNT)


static func is_valid_rotation(rotation: int) -> bool:
	return rotation >= 0 and rotation < ROTATION_COUNT


static func rotate_rotation(rotation: int, steps: int = 1) -> int:
	return posmod(rotation + steps, ROTATION_COUNT)


static func direction_offset(direction: int) -> Vector2i:
	match direction:
		Direction.NORTH:
			return Vector2i(0, -1)
		Direction.EAST:
			return Vector2i(1, 0)
		Direction.SOUTH:
			return Vector2i(0, 1)
		Direction.WEST:
			return Vector2i(-1, 0)
	return Vector2i.ZERO


static func is_valid_tile_type(tile_type: int) -> bool:
	return tile_type >= TileType.STRAIGHT and tile_type <= TileType.GATE


static func all_tile_types() -> Array[int]:
	var result: Array[int] = []
	for tile_type: int in range(TileType.STRAIGHT, TileType.GATE + 1):
		result.append(tile_type)
	return result


static func default_tile_state(tile_type: int = TileType.STRAIGHT) -> TileState:
	return TileState.new(
		tile_type, DEFAULT_ROTATION, false, DEFAULT_VALVE_OPEN, DEFAULT_FILTER_CHANNEL
	)
