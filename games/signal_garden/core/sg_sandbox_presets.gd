class_name SgSandboxPresets
extends RefCounted

## Built-in Sandbox seed presets for Signal Garden (FR-1, NFR-1).
## Pure data and helpers: no scene tree, file access, RNG, or global state.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")

const PRESET_IDS: Array[String] = ["blank", "two_brooks", "quiet_corner", "crossroads"]
const DEFAULT_SEED: String = "blank"

const BOARD_WIDTH: int = Sg.DEFAULT_WIDTH
const BOARD_HEIGHT: int = Sg.DEFAULT_HEIGHT


static func ids() -> Array[String]:
	var result: Array[String] = []
	result.append_array(PRESET_IDS)
	return result


static func has_preset(seed: String) -> bool:
	return PRESET_IDS.has(seed)


static func default_seed() -> String:
	return DEFAULT_SEED


## Returns a fresh deep copy of the named preset, falling back to Blank.
static func get_preset(seed: String) -> Dictionary:
	var resolved: String = seed if has_preset(seed) else DEFAULT_SEED
	match resolved:
		"two_brooks":
			return _two_brooks()
		"quiet_corner":
			return _quiet_corner()
		"crossroads":
			return _crossroads()
	return _blank()


static func next_seed(seed: String) -> String:
	var resolved: String = seed if has_preset(seed) else DEFAULT_SEED
	var index: int = PRESET_IDS.find(resolved)
	return PRESET_IDS[(index + 1) % PRESET_IDS.size()]


static func previous_seed(seed: String) -> String:
	var resolved: String = seed if has_preset(seed) else DEFAULT_SEED
	var index: int = PRESET_IDS.find(resolved)
	return PRESET_IDS[(index + PRESET_IDS.size() - 1) % PRESET_IDS.size()]


static func _blank() -> Dictionary:
	return _make_preset(
		"blank",
		"SG_SANDBOX_BLANK_TITLE",
		"SG_SANDBOX_BLANK_NOTE",
		[] as Array[Vector2i],
		[
			_source("src_water", Vector2i(0, 3), Sg.CHANNEL_WATER, [Sg.Direction.EAST]),
			_source("src_light", Vector2i(3, 0), Sg.CHANNEL_LIGHT, [Sg.Direction.SOUTH]),
		],
		[
			_flower("flower_water", Vector2i(6, 3), Sg.CHANNEL_WATER),
			_flower("flower_light", Vector2i(3, 6), Sg.CHANNEL_LIGHT),
			_flower("flower_garden", Vector2i(6, 6), Sg.CHANNEL_ALL),
		],
		[]
	)


static func _two_brooks() -> Dictionary:
	var blocked: Array[Vector2i] = [Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 4), Vector2i(3, 5)]
	return _make_preset(
		"two_brooks",
		"SG_SANDBOX_TWO_BROOKS_TITLE",
		"SG_SANDBOX_TWO_BROOKS_NOTE",
		blocked,
		[
			_source(
				"src_water",
				Vector2i(0, 2),
				Sg.CHANNEL_WATER,
				[Sg.Direction.EAST, Sg.Direction.SOUTH]
			),
			_source(
				"src_light",
				Vector2i(4, 0),
				Sg.CHANNEL_LIGHT,
				[Sg.Direction.SOUTH, Sg.Direction.WEST]
			),
		],
		[
			_flower("flower_water", Vector2i(6, 2), Sg.CHANNEL_WATER),
			_flower("flower_light", Vector2i(1, 5), Sg.CHANNEL_LIGHT),
			_flower("flower_bridge", Vector2i(5, 5), Sg.CHANNEL_ALL),
		],
		[
			_setup(Vector2i(1, 2), Sg.TileType.STRAIGHT, 1),
			_setup(Vector2i(2, 2), Sg.TileType.ELBOW, 1),
			_setup(Vector2i(4, 1), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(5, 4), Sg.TileType.FILTER, 0, true, Sg.CHANNEL_LIGHT),
			_setup(Vector2i(2, 4), Sg.TileType.DELAY, 0),
			_setup(Vector2i(5, 1), Sg.TileType.BRIDGE, 0),
		]
	)


static func _quiet_corner() -> Dictionary:
	var blocked: Array[Vector2i] = [Vector2i(5, 5), Vector2i(6, 5), Vector2i(5, 6), Vector2i(2, 3)]
	return _make_preset(
		"quiet_corner",
		"SG_SANDBOX_QUIET_CORNER_TITLE",
		"SG_SANDBOX_QUIET_CORNER_NOTE",
		blocked,
		[
			_source(
				"src_water",
				Vector2i(0, 4),
				Sg.CHANNEL_WATER,
				[Sg.Direction.EAST, Sg.Direction.NORTH]
			),
			_source(
				"src_light",
				Vector2i(2, 0),
				Sg.CHANNEL_LIGHT,
				[Sg.Direction.SOUTH, Sg.Direction.EAST]
			),
		],
		[
			_flower("flower_water", Vector2i(6, 2), Sg.CHANNEL_WATER),
			_flower("flower_light", Vector2i(4, 6), Sg.CHANNEL_LIGHT),
			_flower("flower_both", Vector2i(0, 0), Sg.CHANNEL_ALL),
		],
		[
			_setup(Vector2i(1, 4), Sg.TileType.STRAIGHT, 1),
			_setup(Vector2i(2, 1), Sg.TileType.SPLITTER, 2),
			_setup(Vector2i(3, 2), Sg.TileType.ELBOW, 1),
			_setup(Vector2i(4, 4), Sg.TileType.GATE, 0),
			_setup(Vector2i(4, 5), Sg.TileType.DELAY, 3),
			_setup(Vector2i(1, 1), Sg.TileType.VALVE, 1, false, Sg.CHANNEL_WATER),
		]
	)


static func _crossroads() -> Dictionary:
	var blocked: Array[Vector2i] = [Vector2i(0, 0), Vector2i(6, 0), Vector2i(0, 6), Vector2i(6, 6)]
	return _make_preset(
		"crossroads",
		"SG_SANDBOX_CROSSROADS_TITLE",
		"SG_SANDBOX_CROSSROADS_NOTE",
		blocked,
		[
			_source(
				"src_water",
				Vector2i(0, 3),
				Sg.CHANNEL_WATER,
				[Sg.Direction.EAST, Sg.Direction.NORTH, Sg.Direction.SOUTH]
			),
			_source(
				"src_light",
				Vector2i(3, 0),
				Sg.CHANNEL_LIGHT,
				[Sg.Direction.SOUTH, Sg.Direction.WEST, Sg.Direction.EAST]
			),
		],
		[
			_flower("flower_water", Vector2i(6, 3), Sg.CHANNEL_WATER),
			_flower("flower_light", Vector2i(3, 6), Sg.CHANNEL_LIGHT),
			_flower("flower_corner_a", Vector2i(1, 1), Sg.CHANNEL_WATER),
			_flower("flower_corner_b", Vector2i(5, 5), Sg.CHANNEL_LIGHT),
		],
		[
			_setup(Vector2i(2, 3), Sg.TileType.STRAIGHT, 1),
			_setup(Vector2i(4, 3), Sg.TileType.STRAIGHT, 1),
			_setup(Vector2i(3, 2), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(3, 4), Sg.TileType.STRAIGHT, 0),
			_setup(Vector2i(3, 3), Sg.TileType.BRIDGE, 0),
			_setup(Vector2i(2, 2), Sg.TileType.FILTER, 0, true, Sg.CHANNEL_LIGHT),
			_setup(Vector2i(4, 4), Sg.TileType.VALVE, 2, false, Sg.CHANNEL_WATER),
			_setup(Vector2i(5, 2), Sg.TileType.GATE, 1),
		]
	)


static func _make_preset(
	id: String,
	title_key: String,
	note_key: String,
	blocked: Array[Vector2i],
	sources: Array,
	flowers: Array,
	tiles: Array
) -> Dictionary:
	var blocked_copy: Array[Vector2i] = []
	blocked_copy.append_array(blocked)
	return {
		"id": id,
		"title_key": title_key,
		"note_key": note_key,
		"width": BOARD_WIDTH,
		"height": BOARD_HEIGHT,
		"allowed_tiles": Sg.all_tile_types(),
		"blocked": blocked_copy,
		"sources": sources,
		"flowers": flowers,
		"tiles": tiles,
	}


static func _source(id: String, cell: Vector2i, channel: int, sides: Array) -> Sg.SourceFixture:
	var typed_sides: Array[int] = []
	for side: int in sides:
		typed_sides.append(side)
	return Sg.SourceFixture.new(id, cell, channel, typed_sides)


static func _flower(id: String, cell: Vector2i, required_channels: int) -> Sg.FlowerFixture:
	return Sg.FlowerFixture.new(id, cell, required_channels)


static func _setup(
	cell: Vector2i,
	tile_type: int,
	rotation: int = 0,
	valve_open: bool = true,
	filter_channel: int = Sg.CHANNEL_WATER
) -> Sg.TileSetup:
	var state: Sg.TileState = Sg.TileState.new(
		tile_type, rotation, false, valve_open, filter_channel
	)
	return Sg.TileSetup.new(cell, state)
