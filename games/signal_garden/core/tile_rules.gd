class_name TileRules
extends RefCounted

## Rotation-aware port geometry for the eight Signal Garden tile types (FR-1).
## Pure static helpers: no scene tree, RNG, I/O, or global state.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")

const BASE_SIGNAL_PORTS: Dictionary = {
	Sg.TileType.STRAIGHT: [Sg.Direction.NORTH, Sg.Direction.SOUTH],
	Sg.TileType.ELBOW: [Sg.Direction.NORTH, Sg.Direction.EAST],
	Sg.TileType.SPLITTER: [Sg.Direction.NORTH, Sg.Direction.EAST, Sg.Direction.WEST],
	Sg.TileType.BRIDGE:
	[
		Sg.Direction.NORTH,
		Sg.Direction.EAST,
		Sg.Direction.SOUTH,
		Sg.Direction.WEST,
	],
	Sg.TileType.VALVE: [Sg.Direction.NORTH, Sg.Direction.SOUTH],
	Sg.TileType.DELAY: [Sg.Direction.NORTH, Sg.Direction.SOUTH],
	Sg.TileType.FILTER: [Sg.Direction.NORTH, Sg.Direction.SOUTH],
	Sg.TileType.GATE: [Sg.Direction.NORTH, Sg.Direction.SOUTH],
}


static func base_signal_ports(tile_type: int) -> Array[int]:
	var ports: Array[int] = []
	if not BASE_SIGNAL_PORTS.has(tile_type):
		return ports
	ports.assign(BASE_SIGNAL_PORTS[tile_type])
	return ports


static func signal_ports(tile_type: int, rotation: int = Sg.DEFAULT_ROTATION) -> Array[int]:
	var ports: Array[int] = []
	if not Sg.is_valid_tile_type(tile_type) or not Sg.is_valid_rotation(rotation):
		return ports
	var base_ports: Array[int] = base_signal_ports(tile_type)
	for direction: int in base_ports:
		ports.append(Sg.rotate_clockwise(direction, rotation))
	ports.sort()
	return ports


static func base_control_port(tile_type: int) -> int:
	if tile_type == Sg.TileType.GATE:
		return Sg.Direction.EAST
	return Sg.NO_DIRECTION


static func control_port(tile_type: int, rotation: int = Sg.DEFAULT_ROTATION) -> int:
	if not Sg.is_valid_tile_type(tile_type) or not Sg.is_valid_rotation(rotation):
		return Sg.NO_DIRECTION
	var base_port: int = base_control_port(tile_type)
	if base_port == Sg.NO_DIRECTION:
		return Sg.NO_DIRECTION
	return Sg.rotate_clockwise(base_port, rotation)


static func is_signal_port(tile_type: int, rotation: int, direction: int) -> bool:
	return signal_ports(tile_type, rotation).has(direction)
