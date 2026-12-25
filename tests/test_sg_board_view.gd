# gdlint: disable=max-public-methods,max-file-lines
extends GdToolsTest

## Phase 3 BoardView tests: geometry, art mapping, layered rendering state, trace visuals,
## reduced motion, signal labels, transient cleanup, and pointer input.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")
const Rules := preload("res://games/signal_garden/core/tile_rules.gd")
const ControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const BoardViewScript := preload("res://games/signal_garden/ui/board_view.gd")

const CARD_01: String = "res://games/signal_garden/data/cards/card_01_first_sprout.json"
const FIXTURE_CHANNELS: String = "res://tests/fixtures/cards/fixture_channels.json"
const FIXTURE_LOCKED: String = "res://tests/fixtures/cards/fixture_locked.json"
const GATE_FIXTURE_JSON: String = """{
  "schema_version": 1,
  "id": "fixture_gate",
  "title_key": "CARD_10_TITLE",
  "goal_key": "CARD_10_GOAL",
  "hint": {"text_key": "CARD_10_HINT", "icon": "hint.gate"},
  "postcard_id": "postcard_10_gate_and_key",
  "board": {
    "width": 5,
    "height": 4,
    "blocked": [{"x": 1, "y": 2}],
    "sources": [
      {"id": "src_water", "x": 4, "y": 0, "channel": "water", "sides": ["south", "west"]}
    ],
    "flowers": [
      {"id": "flower_bloom", "x": 3, "y": 3, "required_channels": ["water"]},
      {"id": "flower_sleepy", "x": 1, "y": 1, "required_channels": ["water"]}
    ],
    "initial_tiles": [
      {"x": 3, "y": 0, "type": "elbow", "rotation": 1, "locked": true, "state": {}},
      {"x": 4, "y": 1, "type": "elbow", "rotation": 1, "locked": false, "state": {}},
      {"x": 3, "y": 1, "type": "gate", "rotation": 0, "locked": false, "state": {}}
    ]
  },
  "allowed_tiles": ["straight", "elbow", "splitter", "gate"],
  "bloom_targets": ["flower_bloom"],
  "keep_closed": ["flower_sleepy"],
  "max_tiles": 3,
  "max_ticks": 32
}"""


func _view() -> SgBoardView:
	var view: SgBoardView = BoardViewScript.new()
	auto_free(view)
	view.size = Vector2(208.0, 208.0)
	return view


func _hero_view() -> SgBoardView:
	var view: SgBoardView = BoardViewScript.new()
	auto_free(view)
	return view


func _board_for(path: String) -> BoardState:
	var controller: SgPlayController = ControllerScript.new([path])
	return controller.board()


func _gate_fixture_board() -> BoardState:
	var parsed: SgCardDefinition.ParseResult = SgCardDefinition.parse_json(GATE_FIXTURE_JSON)
	assert_true(parsed.is_ok(), "inline gate fixture should parse")
	return parsed.card.create_board().board


func _event(
	event_type: String,
	cell: Vector2i,
	from_cell: Vector2i,
	target_cell: Vector2i,
	channel: int = Sg.CHANNEL_WATER,
	direction: int = Sg.Direction.EAST,
	reason: String = "",
	accumulated: int = Sg.CHANNEL_NONE
) -> SgSimulation.TraceEvent:
	var event: SgSimulation.TraceEvent = Sim.TraceEvent.new()
	event.type = event_type
	event.tick = 1
	event.cell = cell
	event.from_cell = from_cell
	event.target_cell = target_cell
	event.channel = channel
	event.direction = direction
	event.reason = reason
	event.accumulated_channels = accumulated
	return event


func test_geometry_layouts_cover_1x1_4x3_7x7_and_12x12_without_clipping() -> void:
	var legacy_view_size: Vector2 = Vector2(208.0, 208.0)
	var sizes: Array[Vector2i] = [
		Vector2i(1, 1),
		Vector2i(4, 3),
		Vector2i(5, 4),
		Vector2i(7, 7),
		Vector2i(12, 12),
	]
	for grid_size: Vector2i in sizes:
		var layout: Dictionary = BoardViewScript.compute_layout(grid_size, legacy_view_size)
		var cell_size: int = int(layout["cell_size"])
		var origin: Vector2 = layout["origin"]
		var grid_rect: Rect2 = layout["grid_rect"]
		assert_gt(cell_size, 0, "cell size positive")
		assert_gte(origin.x, BoardViewScript.FRAME_MARGIN, "left frame clear")
		assert_gte(origin.y, BoardViewScript.FRAME_MARGIN, "top frame clear")
		assert_lte(
			grid_rect.end.x, legacy_view_size.x - BoardViewScript.FRAME_MARGIN, "right clear"
		)
		assert_lte(
			grid_rect.end.y, legacy_view_size.y - BoardViewScript.FRAME_MARGIN, "bottom clear"
		)
		assert_eq(
			cell_size,
			mini(BoardViewScript.PREFERRED_CELL * BoardViewScript.MAX_INTEGER_SCALE, cell_size)
		)
		for y: int in range(grid_size.y):
			for x: int in range(grid_size.x):
				var cell: Vector2i = Vector2i(x, y)
				var rect: Rect2 = BoardViewScript.cell_rect(cell, layout)
				assert_true(grid_rect.encloses(rect), "cell inside grid")
				assert_almost_eq(rect.size.x, rect.size.y, 0.001)
				var hit: Vector2i = BoardViewScript.hit_cell(
					rect.get_center(), grid_size, legacy_view_size
				)
				assert_eq(hit, cell, "center maps to cell")
		assert_gte(absf(origin.x - origin.y), 0.0)
	# Exact cell sizes for the legacy 208x208 footprints.
	assert_eq(
		int(BoardViewScript.compute_layout(Vector2i(4, 3), legacy_view_size)["cell_size"]), 32
	)
	assert_eq(
		int(BoardViewScript.compute_layout(Vector2i(7, 7), legacy_view_size)["cell_size"]), 28
	)
	assert_eq(
		int(BoardViewScript.compute_layout(Vector2i(12, 12), legacy_view_size)["cell_size"]), 16
	)
	var single: Dictionary = BoardViewScript.compute_layout(Vector2i(1, 1), legacy_view_size)
	var single_rect: Rect2 = BoardViewScript.cell_rect(Vector2i.ZERO, single)
	assert_eq(single_rect.size, Vector2(64, 64))
	assert_eq(
		BoardViewScript.hit_cell(Vector2(100, 100), Vector2i(1, 1), legacy_view_size), Vector2i.ZERO
	)
	assert_eq(
		BoardViewScript.hit_cell(Vector2(-1, 10), Vector2i(1, 1), legacy_view_size),
		Vector2i(-1, -1)
	)
	assert_eq(
		BoardViewScript.hit_cell(Vector2(210, 10), Vector2i(1, 1), legacy_view_size),
		Vector2i(-1, -1)
	)
	assert_eq(
		BoardViewScript.hit_cell(Vector2(10, 10), Vector2i(1, 1), legacy_view_size),
		Vector2i(-1, -1)
	)
	# Generous snapping around grid corners and edges for a 7x7 board.
	var seven: Dictionary = BoardViewScript.compute_layout(Vector2i(7, 7), legacy_view_size)
	var seven_grid: Rect2 = seven["grid_rect"]
	var near_right: Vector2 = Vector2(seven_grid.end.x + 3.0, seven_grid.position.y + 10.0)
	assert_eq(
		BoardViewScript.hit_cell(near_right, Vector2i(7, 7), legacy_view_size), Vector2i(6, 0)
	)
	var near_left: Vector2 = seven_grid.position - Vector2(3, 0)
	assert_eq(BoardViewScript.hit_cell(near_left, Vector2i(7, 7), legacy_view_size), Vector2i(0, 0))
	assert_eq(
		BoardViewScript.hit_cell(Vector2(0, 0), Vector2i(7, 7), legacy_view_size), Vector2i(0, 0)
	)
	var four_layout: Dictionary = BoardViewScript.compute_layout(Vector2i(4, 3), legacy_view_size)
	assert_eq(four_layout["grid_rect"], Rect2(40, 56, 128, 96))
	assert_eq(
		BoardViewScript.hit_cell(Vector2(2, 2), Vector2i(4, 3), legacy_view_size), Vector2i(-1, -1)
	)


func test_hero_plot_integer_scaling_pulse_rects_locked_markers_and_frame_variants() -> void:
	assert_eq(BoardViewScript.VIEW_SIZE, Vector2(296.0, 264.0))
	var view: SgBoardView = _hero_view()
	assert_eq(view.size, Vector2(296.0, 264.0))
	# 3x3 and 4x4 render at exact 2x (64x64) inside the 296x264 hero plot.
	for grid_2x: Vector2i in [Vector2i(3, 3), Vector2i(4, 3), Vector2i(4, 4)]:
		var layout_2x: Dictionary = BoardViewScript.compute_layout(grid_2x)
		assert_eq(int(layout_2x["cell_size"]), 64, "2x cell size for %s" % str(grid_2x))
		assert_eq(int(layout_2x["cell_scale"]), 2, "integer scale 2 for %s" % str(grid_2x))
		var origin_2x: Vector2 = layout_2x["origin"]
		assert_eq(origin_2x, origin_2x.floor(), "integer origin")
		var pulse_2x: Rect2 = BoardViewScript.pulse_draw_rect(
			BoardViewScript.cell_center(Vector2i.ZERO, layout_2x), layout_2x
		)
		assert_eq(pulse_2x.size, Vector2(64.0, 64.0), "2x native pulse size")
		assert_eq(pulse_2x.position, pulse_2x.position.floor(), "pixel-snapped pulse")
		var lock_2x: Rect2 = BoardViewScript.locked_marker_rect(
			BoardViewScript.cell_rect(Vector2i.ZERO, layout_2x)
		)
		assert_eq(lock_2x.size, Vector2(32.0, 32.0), "native 1x lock badge on 2x tile")
		assert_eq(lock_2x.position, lock_2x.position.floor(), "pixel-snapped lock badge")
	# 5x5, 6x6, and 7x7 render at exact 1x (32x32) inside the 296x264 hero plot.
	for grid_1x: Vector2i in [
		Vector2i(5, 4), Vector2i(5, 5), Vector2i(6, 5), Vector2i(6, 6), Vector2i(7, 7)
	]:
		var layout_1x: Dictionary = BoardViewScript.compute_layout(grid_1x)
		assert_eq(int(layout_1x["cell_size"]), 32, "1x cell size for %s" % str(grid_1x))
		assert_eq(int(layout_1x["cell_scale"]), 1, "integer scale 1 for %s" % str(grid_1x))
		var origin_1x: Vector2 = layout_1x["origin"]
		assert_eq(origin_1x, origin_1x.floor(), "integer origin")
		var pulse_1x: Rect2 = BoardViewScript.pulse_draw_rect(
			BoardViewScript.cell_center(Vector2i.ZERO, layout_1x), layout_1x
		)
		assert_eq(pulse_1x.size, Vector2(32.0, 32.0), "1x native pulse size (no 0.8x)")
		assert_eq(pulse_1x.position, pulse_1x.position.floor(), "pixel-snapped pulse")
		var lock_1x: Rect2 = BoardViewScript.locked_marker_rect(
			BoardViewScript.cell_rect(Vector2i.ZERO, layout_1x)
		)
		assert_eq(lock_1x.size, Vector2(16.0, 16.0), "1:2 lock badge keeps 32x32 conduit readable")
		assert_eq(lock_1x.position, lock_1x.position.floor(), "pixel-snapped lock badge")
	# Tiny fallback views clamp safely without division-by-zero or zero cells.
	var tiny_layout: Dictionary = BoardViewScript.compute_layout(
		Vector2i(7, 7), Vector2(16.0, 16.0)
	)
	assert_gte(int(tiny_layout["cell_size"]), 1)
	# Frame variant switches cleanly between Cards (ui_board_frame) and Sandbox (ui_sandbox_frame).
	assert_false(view.is_sandbox)
	assert_eq(BoardViewScript.board_frame_path(false), "res://assets/art/ui/ui_board_frame.png")
	assert_eq(BoardViewScript.board_frame_path(true), "res://assets/art/ui/ui_sandbox_frame.png")
	assert_eq(view.get_render_snapshot()["frame_path"], "res://assets/art/ui/ui_board_frame.png")
	assert_false(bool(view.get_render_snapshot()["is_sandbox"]))
	view.set_sandbox(true)
	assert_true(view.is_sandbox)
	assert_true(bool(view.get_render_snapshot()["is_sandbox"]))
	assert_eq(view.get_render_snapshot()["frame_path"], "res://assets/art/ui/ui_sandbox_frame.png")
	# Snapshot pulse_rect and locked_marker_rect match the integer helpers.
	view.set_board(_board_for(CARD_01))
	var card_snap: Dictionary = view.get_render_snapshot()
	var locked_cell: Vector2i = card_snap["locked_cells"][0]
	assert_eq(card_snap["tiles"][locked_cell]["locked_marker_rect"].size, Vector2(32.0, 32.0))
	view.apply_tick_events(
		[
			_event(
				Sim.EVENT_EMISSION,
				Vector2i(0, 1),
				Vector2i(0, 1),
				Vector2i(1, 1),
				Sg.CHANNEL_WATER,
				Sg.Direction.EAST
			)
		]
	)
	var pulse_snap: Dictionary = view.get_render_snapshot()["pulses"][0]
	assert_eq(pulse_snap["pulse_rect"].size, Vector2(64.0, 64.0))


func test_tile_art_mapping_all_types_states_and_clockwise_rotation() -> void:
	var state: Sg.TileState = Sg.TileState.new()
	state.tile_type = Sg.TileType.VALVE
	state.valve_open = true
	assert_eq(BoardViewScript.tile_frame_index(Sg.TileType.VALVE, state), 0)
	state.valve_open = false
	assert_eq(BoardViewScript.tile_frame_index(Sg.TileType.VALVE, state), 1)
	var closed_info: Dictionary = BoardViewScript.tile_art_info(Sg.TileType.VALVE, state)
	assert_eq(closed_info["path"], BoardViewScript.ART_SG + "sg_tile_valve.sheet.png")
	assert_true(bool(closed_info["uses_sheet"]))
	assert_eq(int(closed_info["frame"]), 1)
	assert_eq(int(closed_info["frame_count"]), 2)
	state.tile_type = Sg.TileType.FILTER
	state.filter_channel = Sg.CHANNEL_WATER
	assert_eq(BoardViewScript.tile_frame_index(Sg.TileType.FILTER, state), 0)
	assert_eq(
		BoardViewScript.tile_texture_path(Sg.TileType.FILTER),
		BoardViewScript.ART_SG + "sg_tile_filter.sheet.png"
	)
	state.filter_channel = Sg.CHANNEL_LIGHT
	assert_eq(BoardViewScript.tile_frame_index(Sg.TileType.FILTER, state), 1)
	state.tile_type = Sg.TileType.GATE
	assert_eq(BoardViewScript.tile_frame_index(Sg.TileType.GATE, state, false), 0)
	assert_eq(BoardViewScript.tile_frame_index(Sg.TileType.GATE, state, true), 1)
	assert_eq(
		BoardViewScript.tile_art_info(Sg.TileType.GATE, state, true)["path"],
		BoardViewScript.ART_SG + "sg_tile_gate.sheet.png"
	)
	var static_types: Array[int] = [
		Sg.TileType.STRAIGHT,
		Sg.TileType.ELBOW,
		Sg.TileType.SPLITTER,
		Sg.TileType.BRIDGE,
		Sg.TileType.DELAY,
	]
	var expected_names: Array[String] = ["straight", "elbow", "splitter", "bridge", "delay"]
	for index: int in range(static_types.size()):
		var tile_type: int = static_types[index]
		var info: Dictionary = BoardViewScript.tile_art_info(tile_type, state)
		assert_eq(
			info["path"], BoardViewScript.ART_SG + "sg_tile_" + expected_names[index] + ".png"
		)
		assert_false(bool(info["uses_sheet"]))
		assert_eq(int(info["frame"]), 0)
		assert_true(ResourceLoader.exists(String(info["path"])))
	for rotation: int in range(4):
		assert_almost_eq(
			BoardViewScript.rotation_radians(rotation), float(rotation) * PI * 0.5, 0.001
		)
		assert_eq(BoardViewScript.clockwise_rotation(rotation), rotation)
	assert_eq(BoardViewScript.clockwise_rotation(4), 0)
	assert_eq(BoardViewScript.clockwise_rotation(-1), 0)


func test_flower_art_contract_layers_required_accumulated_bloomed_and_flourish() -> void:
	assert_eq(BoardViewScript.flower_mask_frame(Sg.CHANNEL_WATER), 0)
	assert_eq(BoardViewScript.flower_mask_frame(Sg.CHANNEL_LIGHT), 1)
	assert_eq(BoardViewScript.flower_mask_frame(Sg.CHANNEL_ALL), 2)
	assert_eq(BoardViewScript.flower_required_frame(Sg.CHANNEL_WATER), 0)
	assert_eq(BoardViewScript.flower_required_frame(Sg.CHANNEL_LIGHT), 1)
	assert_eq(BoardViewScript.flower_required_frame(Sg.CHANNEL_ALL), 2)
	assert_eq(BoardViewScript.flower_accumulated_frame(Sg.CHANNEL_NONE), -1)
	assert_eq(BoardViewScript.flower_accumulated_frame(Sg.CHANNEL_WATER), 0)
	assert_eq(BoardViewScript.flower_accumulated_frame(Sg.CHANNEL_LIGHT), 1)
	assert_eq(BoardViewScript.flower_accumulated_frame(Sg.CHANNEL_ALL), 2)
	var unbloomed: Dictionary = BoardViewScript.flower_art_info(
		Sg.CHANNEL_WATER, Sg.CHANNEL_NONE, false
	)
	assert_eq(unbloomed["base_path"], "res://assets/art/sg/sg_flower_base.png")
	assert_eq(unbloomed["required_path"], "res://assets/art/sg/sg_flower_required.sheet.png")
	assert_eq(unbloomed["accumulated_path"], "res://assets/art/sg/sg_flower_accumulated.sheet.png")
	assert_eq(unbloomed["bloomed_path"], "res://assets/art/sg/sg_flower_bloomed.png")
	assert_eq(int(unbloomed["required_frame"]), 0)
	assert_eq(int(unbloomed["accumulated_frame"]), -1)
	assert_true(bool(unbloomed["draw_required"]))
	assert_false(bool(unbloomed["draw_accumulated"]))
	var partial: Dictionary = BoardViewScript.flower_art_info(
		Sg.CHANNEL_ALL, Sg.CHANNEL_WATER, false
	)
	assert_eq(int(partial["required_frame"]), 2)
	assert_eq(int(partial["accumulated_frame"]), 0)
	assert_true(bool(partial["draw_required"]))
	assert_true(bool(partial["draw_accumulated"]))
	var bloomed: Dictionary = BoardViewScript.flower_art_info(Sg.CHANNEL_ALL, Sg.CHANNEL_ALL, true)
	assert_false(bool(bloomed["draw_required"]))
	assert_false(bool(bloomed["draw_accumulated"]))
	assert_true(bool(bloomed["bloomed"]))
	var flourishing: Dictionary = BoardViewScript.flower_art_info(
		Sg.CHANNEL_WATER, Sg.CHANNEL_WATER, true, 3
	)
	assert_false(bool(flourishing["draw_required"]))
	assert_false(bool(flourishing["draw_accumulated"]))
	assert_eq(int(flourishing["flourish_frame"]), 3)
	assert_eq(BoardViewScript.FLOURISH_FRAMES, 5)
	assert_eq(BoardViewScript.FLOURISH_FRAME_DURATIONS_MS, [120, 120, 140, 160, 200])
	assert_almost_eq(BoardViewScript.flourish_total_duration(), 0.74, 0.0001)
	for path: String in [
		unbloomed["base_path"],
		unbloomed["required_path"],
		unbloomed["accumulated_path"],
		unbloomed["bloomed_path"],
		unbloomed["flourish_path"],
		BoardViewScript.PULSE_WATER_PATH,
		BoardViewScript.PULSE_LIGHT_PATH,
		BoardViewScript.BLOCKED_PUFF_PATH,
		BoardViewScript.BLOOM_GLOW_PATH,
	]:
		assert_true(ResourceLoader.exists(String(path)), "asset exists: " + String(path))


func test_block_reason_keys_and_icon_mapping_for_all_six_reasons() -> void:
	var reasons: Array[String] = [
		Sim.BLOCK_EMPTY,
		Sim.BLOCK_BLOCKED_CELL,
		Sim.BLOCK_NO_PORT,
		Sim.BLOCK_CLOSED_VALVE,
		Sim.BLOCK_FILTERED,
		Sim.BLOCK_GATE_CLOSED,
	]
	var keys: Array[String] = []
	for reason: String in reasons:
		var key: String = BoardViewScript.block_reason_label_key(reason)
		assert_true(key.begins_with("SG_BLOCK_"), reason)
		assert_ne(TranslationServer.translate(key), key, "block key resolves: " + key)
		keys.append(key)
		var icon_path: String = BoardViewScript.block_reason_icon_path(reason)
		assert_true(ResourceLoader.exists(icon_path), "icon exists: " + icon_path)
		assert_ne(icon_path, "", reason)
	assert_eq(keys.size(), 6)
	for first: int in range(keys.size()):
		for second: int in range(first + 1, keys.size()):
			assert_ne(keys[first], keys[second])
	assert_eq(BoardViewScript.block_reason_icon_frame(Sim.BLOCK_CLOSED_VALVE, Sg.CHANNEL_WATER), 1)
	assert_eq(BoardViewScript.block_reason_icon_frame(Sim.BLOCK_FILTERED, Sg.CHANNEL_WATER), 0)
	assert_eq(BoardViewScript.block_reason_icon_frame(Sim.BLOCK_FILTERED, Sg.CHANNEL_LIGHT), 1)
	assert_eq(BoardViewScript.block_reason_icon_frame(Sim.BLOCK_GATE_CLOSED, Sg.CHANNEL_WATER), 0)
	assert_eq(BoardViewScript.pulse_sheet_path(Sg.CHANNEL_WATER), BoardViewScript.PULSE_WATER_PATH)
	assert_eq(BoardViewScript.pulse_sheet_path(Sg.CHANNEL_LIGHT), BoardViewScript.PULSE_LIGHT_PATH)
	assert_eq(
		BoardViewScript.source_texture_path(Sg.CHANNEL_LIGHT), BoardViewScript.SOURCE_LIGHT_PATH
	)
	assert_eq(BoardViewScript.side_marker_color(Sg.CHANNEL_WATER), WarmGardenPalette.WATER)
	assert_eq(BoardViewScript.side_marker_color(Sg.CHANNEL_LIGHT), WarmGardenPalette.GOLD)


func test_board_snapshot_renders_blocked_sources_flowers_tiles_locked_and_cues() -> void:
	var view: SgBoardView = _view()
	view.set_board(_gate_fixture_board())
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_eq(snapshot["grid_size"], Vector2i(5, 4))
	assert_eq(int(snapshot["layout"]["cell_size"]), 32)
	assert_eq(snapshot["blocked_cells"], [Vector2i(1, 2)])
	assert_eq(snapshot["source_cells"], [Vector2i(4, 0)])
	assert_eq(snapshot["sources"].size(), 1)
	var source: Dictionary = snapshot["sources"][0]
	assert_eq(int(source["channel"]), Sg.CHANNEL_WATER)
	assert_eq(source["path"], BoardViewScript.SOURCE_WATER_PATH)
	assert_eq(source["sides"], [Sg.Direction.SOUTH, Sg.Direction.WEST])
	assert_eq(source["side_marker_color"], WarmGardenPalette.WATER)
	assert_eq(snapshot["flower_cells"], [Vector2i(3, 3), Vector2i(1, 1)])
	var flower: Dictionary = snapshot["flowers"][Vector2i(3, 3)]
	assert_eq(int(flower["required_frame"]), 0)
	assert_eq(int(flower["accumulated_frame"]), -1)
	assert_true(bool(flower["draw_required"]))
	assert_false(bool(flower["draw_accumulated"]))
	assert_false(bool(flower["bloomed"]))
	assert_eq(snapshot["locked_cells"], [Vector2i(3, 0)])
	assert_eq(snapshot["tile_markers"][Vector2i(3, 0)], BoardViewScript.LOCKED_MARKER_PATH)
	var locked_tile: Dictionary = snapshot["tiles"][Vector2i(3, 0)]
	assert_true(bool(locked_tile["locked"]))
	assert_eq(int(locked_tile["rotation"]), 1)
	var gate: Dictionary = snapshot["tiles"][Vector2i(3, 1)]
	assert_false(bool(gate["gate_active"]))
	assert_eq(int(gate["frame"]), 0)
	view.set_selection(Vector2i(4, 1), true)
	view.set_tray_tile(Sg.TileType.ELBOW)
	view.set_editing_enabled(true)
	snapshot = view.get_render_snapshot()
	assert_eq(snapshot["selection"]["active"], true)
	assert_eq(snapshot["selection"]["cell"], Vector2i(4, 1))
	assert_true(snapshot["allowed_cells"].has(Vector2i(0, 0)))
	assert_false(snapshot["allowed_cells"].has(Vector2i(1, 2)))
	assert_false(snapshot["allowed_cells"].has(Vector2i(3, 1)))
	assert_false(snapshot["allowed_cells"].has(Vector2i(4, 1)))
	assert_true(snapshot["disabled_cells"].has(Vector2i(1, 2)))
	assert_true(snapshot["disabled_cells"].has(Vector2i(3, 0)))
	assert_true(snapshot["disabled_cells"].has(Vector2i(4, 0)))
	view.set_editing_enabled(false)
	assert_true(view.get_render_snapshot()["allowed_cells"].is_empty())
	view.set_tray_tile(Sg.NO_TILE_TYPE)
	view.set_editing_enabled(true)
	assert_true(view.get_render_snapshot()["allowed_cells"].is_empty())


func test_snapshot_tile_states_for_filter_light_valve_closed_and_both_flower() -> void:
	var view: SgBoardView = _view()
	view.set_board(_board_for(FIXTURE_CHANNELS))
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_eq(snapshot["sources"].size(), 2)
	assert_eq(snapshot["sources"][0]["path"], BoardViewScript.SOURCE_LIGHT_PATH)
	assert_eq(snapshot["sources"][1]["path"], BoardViewScript.SOURCE_WATER_PATH)
	assert_eq(snapshot["sources"][0]["side_marker_color"], WarmGardenPalette.GOLD)
	assert_eq(snapshot["sources"][1]["side_marker_color"], WarmGardenPalette.WATER)
	var flower: Dictionary = snapshot["flowers"][Vector2i(4, 0)]
	assert_eq(int(flower["required_frame"]), 2)
	assert_eq(int(flower["accumulated_frame"]), -1)
	var filter: Dictionary = snapshot["tiles"][Vector2i(2, 0)]
	assert_eq(int(filter["frame"]), 1)
	assert_true(String(filter["path"]).ends_with("sg_tile_filter.sheet.png"))
	var valve: Dictionary = snapshot["tiles"][Vector2i(2, 1)]
	assert_eq(int(valve["frame"]), 1)
	assert_false(bool(valve["valve_open"]))
	var locked_cells: Array = snapshot["locked_cells"]
	assert_true(locked_cells.has(Vector2i(1, 0)))
	assert_true(locked_cells.has(Vector2i(1, 1)))
	# Locked fixture board also reports its locked marker.
	var locked_view: SgBoardView = _view()
	locked_view.set_board(_board_for(FIXTURE_LOCKED))
	assert_gt(locked_view.get_render_snapshot()["locked_cells"].size(), 0)


func test_trace_events_pulses_blocks_receptions_flourish_and_final_settle() -> void:
	var view: SgBoardView = _view()
	view.set_board(_board_for(CARD_01))
	var flower_cell := Vector2i(3, 1)
	var emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION,
		Vector2i(0, 1),
		Vector2i(0, 1),
		Vector2i(1, 1),
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST
	)
	view.apply_tick_events([emission])
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_eq(snapshot["pulses"].size(), 1)
	var pulse: Dictionary = snapshot["pulses"][0]
	assert_eq(pulse["from_cell"], Vector2i(0, 1))
	assert_eq(pulse["target_cell"], Vector2i(1, 1))
	assert_eq(pulse["path"], BoardViewScript.PULSE_WATER_PATH)
	assert_false(bool(pulse["static_marker"]))
	assert_eq(int(pulse["frame"]), 0)
	view.advance_visual_time(0.11)
	pulse = view.get_render_snapshot()["pulses"][0]
	assert_almost_eq(float(pulse["progress"]), 0.5, 0.01)
	assert_eq(int(pulse["frame"]), 2)
	view.advance_visual_time(0.2)
	assert_true(view.get_pulses().is_empty())
	var light_emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION,
		Vector2i(0, 0),
		Vector2i(0, 0),
		Vector2i(1, 0),
		Sg.CHANNEL_LIGHT,
		Sg.Direction.EAST
	)
	view.apply_tick_events([light_emission])
	assert_eq(view.get_pulses()[0].channel, Sg.CHANNEL_LIGHT)
	assert_eq(view.get_render_snapshot()["pulses"][0]["path"], BoardViewScript.PULSE_LIGHT_PATH)
	# All six block reasons create gentle puffs with reason cues.
	var reasons: Array[String] = [
		Sim.BLOCK_EMPTY,
		Sim.BLOCK_BLOCKED_CELL,
		Sim.BLOCK_NO_PORT,
		Sim.BLOCK_CLOSED_VALVE,
		Sim.BLOCK_FILTERED,
		Sim.BLOCK_GATE_CLOSED,
	]
	var block_events: Array = []
	for reason: String in reasons:
		block_events.append(
			_event(
				Sim.EVENT_BLOCK,
				Vector2i(2, 0),
				Vector2i(0, 1),
				Vector2i(2, 0),
				Sg.CHANNEL_WATER,
				Sg.Direction.EAST,
				reason
			)
		)
	view.apply_tick_events(block_events)
	snapshot = view.get_render_snapshot()
	assert_eq(snapshot["blocks"].size(), 6)
	for index: int in range(6):
		var block: Dictionary = snapshot["blocks"][index]
		assert_eq(block["reason"], reasons[index])
		assert_eq(block["path"], BoardViewScript.BLOCKED_PUFF_PATH)
		assert_eq(int(block["frame"]), 0)
		assert_true(ResourceLoader.exists(String(block["reason_icon_path"])))
		assert_true(String(block["reason_text_key"]).begins_with("SG_BLOCK_"))
		assert_eq(
			(
				TranslationServer.translate(String(block["reason_text_key"]))
				!= String(block["reason_text_key"])
			),
			true
		)
	view.advance_visual_time(0.17)
	var wobble_seen: bool = false
	for block: Dictionary in view.get_render_snapshot()["blocks"]:
		if int(block["frame"]) >= 1:
			assert_ne(block["wobble_offset"], Vector2.ZERO)
			wobble_seen = true
	assert_true(wobble_seen)
	view.advance_visual_time(0.5)
	assert_true(view.get_blocks().is_empty())
	# Reception adds accumulated top pips immediately.
	var reception: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_RECEPTION,
		flower_cell,
		Vector2i(2, 1),
		flower_cell,
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	view.apply_tick_events([reception])
	var flower: Dictionary = view.get_render_snapshot()["flowers"][flower_cell]
	assert_eq(int(flower["accumulated_frame"]), 0)
	assert_true(bool(flower["draw_accumulated"]))
	assert_false(bool(flower["bloomed"]))
	# Bloom plays the 5-frame ground-up flourish then settles to bloomed.
	var bloom: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_BLOOM,
		flower_cell,
		flower_cell,
		flower_cell,
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	view.apply_tick_events([bloom])
	flower = view.get_render_snapshot()["flowers"][flower_cell]
	assert_eq(int(flower["flourish_frame"]), 0)
	assert_false(bool(flower["draw_required"]))
	assert_false(bool(flower["draw_accumulated"]))
	assert_true(view.has_flourish(flower_cell))
	var expected_steps: Array[float] = [0.12, 0.12, 0.14, 0.16]
	for step_index: int in range(expected_steps.size()):
		view.advance_visual_time(expected_steps[step_index])
		assert_eq(view.get_flourish_frame(flower_cell), step_index + 1)
		flower = view.get_render_snapshot()["flowers"][flower_cell]
		assert_gte(int(flower["glow_frame"]), 0)
	view.advance_visual_time(0.20)
	assert_false(view.has_flourish(flower_cell))
	flower = view.get_render_snapshot()["flowers"][flower_cell]
	assert_true(bool(flower["bloomed"]))
	assert_eq(int(flower["flourish_frame"]), -1)
	# Final RunResult state settles partial and bloomed flowers without simulation.
	var partial_view: SgBoardView = _view()
	partial_view.set_board(_gate_fixture_board())
	var result: SgSimulation.RunResult = Sim.RunResult.new()
	var partial_state: SgSimulation.FlowerRunState = Sim.FlowerRunState.new()
	partial_state.id = "flower_sleepy"
	partial_state.cell = Vector2i(1, 1)
	partial_state.required_channels = Sg.CHANNEL_WATER
	partial_state.accumulated_channels = Sg.CHANNEL_WATER
	partial_state.bloomed = false
	var bloomed_state: SgSimulation.FlowerRunState = Sim.FlowerRunState.new()
	bloomed_state.id = "flower_bloom"
	bloomed_state.cell = Vector2i(3, 3)
	bloomed_state.required_channels = Sg.CHANNEL_WATER
	bloomed_state.accumulated_channels = Sg.CHANNEL_WATER
	bloomed_state.bloomed = true
	result.flowers = [bloomed_state, partial_state] as Array[Sim.FlowerRunState]
	partial_view.apply_run_result(result)
	snapshot = partial_view.get_render_snapshot()
	assert_true(bool(snapshot["flowers"][Vector2i(3, 3)]["bloomed"]))
	assert_eq(int(snapshot["flowers"][Vector2i(1, 1)]["accumulated_frame"]), 0)
	assert_true(bool(snapshot["flowers"][Vector2i(1, 1)]["draw_accumulated"]))
	partial_view.apply_tick_events([emission])
	assert_false(partial_view.get_pulses().is_empty())
	partial_view.settle_run_result(result)
	snapshot = partial_view.get_render_snapshot()
	assert_true(partial_view.get_pulses().is_empty())
	assert_true(partial_view.get_blocks().is_empty())
	assert_false(partial_view.has_flourish(Vector2i(3, 3)))
	assert_true(bool(snapshot["flowers"][Vector2i(3, 3)]["bloomed"]))
	assert_eq(int(snapshot["flowers"][Vector2i(1, 1)]["accumulated_frame"]), 0)


func test_gate_activation_from_control_side_emission() -> void:
	var view: SgBoardView = _view()
	view.set_board(_gate_fixture_board())
	var gate_cell := Vector2i(3, 1)
	var gate: Dictionary = view.get_render_snapshot()["tiles"][gate_cell]
	assert_false(bool(gate["gate_active"]))
	var tile: Sg.TileState = _gate_fixture_board().get_tile(gate_cell)
	var control_side: int = Rules.control_port(tile.tile_type, tile.rotation)
	var outbound_direction: int = Sg.opposite(control_side)
	var from_cell: Vector2i = gate_cell + Sg.direction_offset(outbound_direction)
	var emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION, from_cell, from_cell, gate_cell, Sg.CHANNEL_WATER, outbound_direction
	)
	view.apply_tick_events([emission])
	gate = view.get_render_snapshot()["tiles"][gate_cell]
	assert_true(bool(gate["gate_active"]))
	assert_eq(int(gate["frame"]), 1)
	var signal_direction: int = control_side
	assert_ne(Sg.opposite(signal_direction), control_side)
	var signal_side_emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION, gate_cell, gate_cell, gate_cell, Sg.CHANNEL_WATER, signal_direction
	)
	# A signal-side emission later in the same tick never overwrites an active gate.
	view.apply_tick_events([emission, signal_side_emission])
	gate = view.get_render_snapshot()["tiles"][gate_cell]
	assert_true(bool(gate["gate_active"]))
	assert_eq(int(gate["frame"]), 1)
	# A later tick without a control-side emission clears the active gate.
	view.apply_tick_events([signal_side_emission])
	gate = view.get_render_snapshot()["tiles"][gate_cell]
	assert_false(bool(gate["gate_active"]))
	assert_eq(int(gate["frame"]), 0)
	view.apply_tick_events([emission])
	gate = view.get_render_snapshot()["tiles"][gate_cell]
	assert_true(bool(gate["gate_active"]))
	assert_eq(int(gate["frame"]), 1)
	# Even an empty tick clears the per-tick gate highlight.
	view.apply_tick_events([])
	gate = view.get_render_snapshot()["tiles"][gate_cell]
	assert_false(bool(gate["gate_active"]))
	assert_eq(int(gate["frame"]), 0)


func test_flourish_per_frame_boundaries_and_bounds_safety() -> void:
	var empty_durations: Array[int] = []
	assert_almost_eq(BoardViewScript.flourish_total_duration(empty_durations), 0.0, 0.0001)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.0, empty_durations), -1)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(-0.5), 0)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.0), 0)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.119), 0)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.120), 1)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.239), 1)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.240), 2)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.379), 2)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.380), 3)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.539), 3)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.540), 4)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.739), 4)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(0.740), 4)
	assert_eq(BoardViewScript.flourish_frame_for_elapsed(2.0), 4)
	# Runtime step-by-step playback settles cleanly at 740 ms.
	var view: SgBoardView = _view()
	view.set_board(_board_for(CARD_01))
	var flower_cell := Vector2i(3, 1)
	var bloom: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_BLOOM,
		flower_cell,
		flower_cell,
		flower_cell,
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	view.apply_tick_events([bloom])
	assert_eq(view.get_flourish_frame(flower_cell), 0)
	view.advance_visual_time(0.119)
	assert_eq(view.get_flourish_frame(flower_cell), 0)
	view.advance_visual_time(0.001)
	assert_eq(view.get_flourish_frame(flower_cell), 1)
	view.advance_visual_time(0.119)
	assert_eq(view.get_flourish_frame(flower_cell), 1)
	view.advance_visual_time(0.001)
	assert_eq(view.get_flourish_frame(flower_cell), 2)
	view.advance_visual_time(0.139)
	assert_eq(view.get_flourish_frame(flower_cell), 2)
	view.advance_visual_time(0.001)
	assert_eq(view.get_flourish_frame(flower_cell), 3)
	view.advance_visual_time(0.159)
	assert_eq(view.get_flourish_frame(flower_cell), 3)
	view.advance_visual_time(0.001)
	assert_eq(view.get_flourish_frame(flower_cell), 4)
	view.advance_visual_time(0.199)
	assert_true(view.has_flourish(flower_cell))
	assert_eq(view.get_flourish_frame(flower_cell), 4)
	view.advance_visual_time(0.001)
	assert_false(view.has_flourish(flower_cell))
	var flower: Dictionary = view.get_render_snapshot()["flowers"][flower_cell]
	assert_true(bool(flower["bloomed"]))


func test_terminal_completion_clears_bloom_flourish_to_settled_bloomed_sprite() -> void:
	var view: SgBoardView = _view()
	view.set_board(_board_for(CARD_01))
	var flower_cell := Vector2i(3, 1)
	var reception: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_RECEPTION,
		flower_cell,
		Vector2i(2, 1),
		flower_cell,
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	var bloom: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_BLOOM,
		flower_cell,
		flower_cell,
		flower_cell,
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	view.apply_tick_events([reception, bloom])
	assert_true(view.has_flourish(flower_cell))
	assert_eq(view.get_flourish_frame(flower_cell), 0)
	# A later non-terminal tick keeps the ground-up flourish playing.
	view.apply_tick_events([reception])
	assert_true(view.has_flourish(flower_cell))
	view.advance_visual_time(0.12)
	assert_eq(view.get_flourish_frame(flower_cell), 1)
	var result: SgSimulation.RunResult = Sim.RunResult.new()
	var bloomed_state: SgSimulation.FlowerRunState = Sim.FlowerRunState.new()
	bloomed_state.id = "flower_sprout"
	bloomed_state.cell = flower_cell
	bloomed_state.required_channels = Sg.CHANNEL_WATER
	bloomed_state.accumulated_channels = Sg.CHANNEL_WATER
	bloomed_state.bloomed = true
	result.flowers = [bloomed_state] as Array[Sim.FlowerRunState]
	view.apply_run_result(result)
	assert_false(view.has_flourish(flower_cell))
	var snapshot: Dictionary = view.get_render_snapshot()
	var flower: Dictionary = snapshot["flowers"][flower_cell]
	assert_true(bool(flower["bloomed"]))
	assert_eq(int(flower["flourish_frame"]), -1)
	assert_eq(int(flower["glow_frame"]), -1)
	assert_true((snapshot["flourishes"] as Dictionary).is_empty())
	# Reduced Motion never starts a flourish and still settles directly to bloomed art.
	var reduced_view: SgBoardView = _view()
	reduced_view.set_board(_board_for(CARD_01))
	reduced_view.set_reduced_motion(true)
	reduced_view.apply_tick_events([reception, bloom])
	assert_false(reduced_view.has_flourish(flower_cell))
	var reduced_flower: Dictionary = reduced_view.get_render_snapshot()["flowers"][flower_cell]
	assert_true(bool(reduced_flower["bloomed"]))
	assert_eq(int(reduced_flower["flourish_frame"]), -1)
	assert_eq(int(reduced_flower["glow_frame"]), -1)


func test_reduced_motion_uses_discrete_static_markers_without_flourish_or_glow() -> void:
	var view: SgBoardView = _view()
	view.set_board(_board_for(CARD_01))
	view.set_reduced_motion(true)
	var flower_cell := Vector2i(3, 1)
	var emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION,
		Vector2i(0, 1),
		Vector2i(0, 1),
		Vector2i(1, 1),
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST
	)
	var block: SgSimulation.TraceEvent = _event(
		Sim.EVENT_BLOCK,
		Vector2i(1, 0),
		Vector2i(0, 1),
		Vector2i(1, 0),
		Sg.CHANNEL_WATER,
		Sg.Direction.NORTH,
		Sim.BLOCK_CLOSED_VALVE
	)
	var reception: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_RECEPTION,
		flower_cell,
		Vector2i(2, 1),
		flower_cell,
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	var bloom: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_BLOOM,
		flower_cell,
		flower_cell,
		flower_cell,
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	view.apply_tick_events([emission, block, reception, bloom])
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_false(snapshot["pulses"].is_empty())
	assert_true(bool(snapshot["pulses"][0]["static_marker"]))
	assert_eq(int(snapshot["pulses"][0]["frame"]), 0)
	assert_almost_eq(float(snapshot["pulses"][0]["progress"]), 1.0, 0.001)
	assert_eq(snapshot["blocks"].size(), 1)
	assert_true(bool(snapshot["blocks"][0]["static_marker"]))
	assert_eq(snapshot["blocks"][0]["wobble_offset"], Vector2.ZERO)
	assert_eq(int(snapshot["blocks"][0]["frame"]), 0)
	var flower: Dictionary = snapshot["flowers"][flower_cell]
	assert_true(bool(flower["bloomed"]))
	assert_false(view.has_flourish(flower_cell))
	assert_eq(int(flower["flourish_frame"]), -1)
	assert_eq(int(flower["glow_frame"]), -1)
	assert_true(snapshot["static_bloom_highlights"].has(flower_cell))
	view.advance_visual_time(0.5)
	assert_eq(view.get_pulses().size(), 1, "static marker holds until next tick")
	var next_emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION,
		Vector2i(0, 1),
		Vector2i(0, 1),
		Vector2i(1, 1),
		Sg.CHANNEL_LIGHT,
		Sg.Direction.EAST
	)
	view.apply_tick_events([next_emission])
	assert_eq(view.get_pulses().size(), 1, "discrete per-tick replacement")
	assert_eq(view.get_pulses()[0].channel, Sg.CHANNEL_LIGHT)
	assert_true(view.get_blocks().is_empty())
	view.play_invalid_nudge(Vector2i(2, 1))
	var nudge: Dictionary = view.get_render_snapshot()["nudge"]
	assert_true(bool(nudge["static_marker"]))
	assert_eq(nudge["offset"], Vector2.ZERO)


func test_signal_labels_add_diagnostic_icon_text_cues() -> void:
	var view: SgBoardView = _view()
	view.set_board(_gate_fixture_board())
	view.set_signal_labels(true)
	var source_cell := Vector2i(4, 0)
	var emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION,
		source_cell,
		source_cell,
		Vector2i(3, 0),
		Sg.CHANNEL_WATER,
		Sg.Direction.WEST
	)
	var block: SgSimulation.TraceEvent = _event(
		Sim.EVENT_BLOCK,
		Vector2i(3, 2),
		source_cell,
		Vector2i(3, 2),
		Sg.CHANNEL_WATER,
		Sg.Direction.SOUTH,
		Sim.BLOCK_NO_PORT
	)
	var reception: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_RECEPTION,
		Vector2i(3, 3),
		Vector2i(3, 2),
		Vector2i(3, 3),
		Sg.CHANNEL_WATER,
		Sg.Direction.SOUTH,
		"",
		Sg.CHANNEL_WATER
	)
	view.apply_tick_events([emission, block, reception])
	var cues: Array[Dictionary] = view.get_render_snapshot()["cues"]
	assert_gte(cues.size(), 4)
	var found_source: bool = false
	var found_target: bool = false
	var found_block: bool = false
	for cue: Dictionary in cues:
		assert_ne(String(cue["text"]), String(cue["text_key"]))
		assert_true(ResourceLoader.exists(String(cue["icon_path"])))
		if cue["kind"] == "source" and cue["cell"] == source_cell:
			found_source = true
			assert_eq(cue["text_key"], ControllerScript.KEY_CHANNEL_WATER)
			assert_eq(cue["icon_path"], BoardViewScript.ART_UI + "ui_icon_water.png")
		if cue["kind"] == "target" and cue["cell"] == Vector2i(3, 3):
			found_target = true
		if cue["kind"] == "block" and cue["cell"] == Vector2i(3, 2):
			found_block = true
			assert_eq(cue["text_key"], BoardViewScript.KEY_BLOCK_NO_PORT)
			assert_eq(cue["icon_path"], BoardViewScript.block_reason_icon_path(Sim.BLOCK_NO_PORT))
	assert_true(found_source)
	assert_true(found_target)
	assert_true(found_block)
	var badges: Array[Dictionary] = view.get_signal_cue_badges()
	assert_eq(badges.size(), cues.size())
	assert_gte(BoardViewScript.CUE_FONT_SIZE, 16)
	assert_gte(BoardViewScript.CUE_BADGE_HEIGHT, 24.0)
	var placed: Array[Rect2] = []
	for badge: Dictionary in badges:
		assert_ne(String(badge["text"]), "")
		var rect: Rect2 = badge["rect"]
		assert_gte(rect.size.y, 24.0)
		assert_gte(rect.position.x, BoardViewScript.CUE_INSET - 0.01)
		assert_gte(rect.position.y, BoardViewScript.CUE_INSET - 0.01)
		assert_lte(rect.end.x, 208.0 - BoardViewScript.CUE_INSET + 0.01)
		assert_lte(rect.end.y, 208.0 - BoardViewScript.CUE_INSET + 0.01)
		for other: Rect2 in placed:
			assert_false(rect.intersects(other))
		placed.append(rect)


func test_signal_label_badges_stack_without_overlap_for_crowded_ticks() -> void:
	var view: SgBoardView = _view()
	view.set_board(_gate_fixture_board())
	view.set_signal_labels(true)
	var events: Array = []
	for index: int in 3:
		var cell := Vector2i(index * 2, 0)
		var target := Vector2i(index * 2, 1)
		events.append(
			_event(Sim.EVENT_EMISSION, cell, cell, target, Sg.CHANNEL_WATER, Sg.Direction.SOUTH)
		)
		events.append(
			_event(
				Sim.EVENT_BLOCK,
				target,
				cell,
				target,
				Sg.CHANNEL_WATER,
				Sg.Direction.SOUTH,
				Sim.BLOCK_NO_PORT
			)
		)
	view.apply_tick_events(events)
	var cues: Array[Dictionary] = view.get_render_snapshot()["cues"]
	var badges: Array[Dictionary] = view.get_signal_cue_badges()
	assert_eq(badges.size(), cues.size())
	assert_gte(badges.size(), 6)
	var placed: Array[Rect2] = []
	for badge: Dictionary in badges:
		var rect: Rect2 = badge["rect"]
		assert_gte(rect.position.x, BoardViewScript.CUE_INSET - 0.01)
		assert_gte(rect.position.y, BoardViewScript.CUE_INSET - 0.01)
		assert_lte(rect.end.x, 208.0 - BoardViewScript.CUE_INSET + 0.01)
		assert_lte(rect.end.y, 208.0 - BoardViewScript.CUE_INSET + 0.01)
		for other: Rect2 in placed:
			assert_false(rect.intersects(other))
		placed.append(rect)


func test_invalid_nudge_and_clear_transient_clear_pulses_nudges_and_flower_state() -> void:
	var view: SgBoardView = _view()
	view.set_board(_board_for(CARD_01))
	view.play_invalid_nudge(Vector2i(2, 1))
	var nudge: Dictionary = view.get_render_snapshot()["nudge"]
	assert_true(bool(nudge["active"]))
	assert_eq(nudge["cell"], Vector2i(2, 1))
	assert_false(bool(nudge["static_marker"]))
	view.advance_visual_time(0.07)
	var moved: Dictionary = view.get_render_snapshot()["nudge"]
	assert_ne(moved["offset"], Vector2.ZERO)
	view.advance_visual_time(0.5)
	assert_false(bool(view.get_render_snapshot()["nudge"]["active"]))
	var emission: SgSimulation.TraceEvent = _event(
		Sim.EVENT_EMISSION,
		Vector2i(0, 1),
		Vector2i(0, 1),
		Vector2i(1, 1),
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST
	)
	var bloom: SgSimulation.TraceEvent = _event(
		Sim.EVENT_FLOWER_BLOOM,
		Vector2i(3, 1),
		Vector2i(3, 1),
		Vector2i(3, 1),
		Sg.CHANNEL_WATER,
		Sg.Direction.EAST,
		"",
		Sg.CHANNEL_WATER
	)
	view.play_invalid_nudge(Vector2i(1, 1))
	view.apply_tick_events([emission, bloom])
	assert_true(view.has_transient())
	assert_false(view.get_pulses().is_empty())
	assert_true(view.has_flourish(Vector2i(3, 1)))
	view.clear_transient()
	assert_false(view.has_transient())
	assert_true(view.get_pulses().is_empty())
	assert_true(view.get_blocks().is_empty())
	assert_true(view.get_signal_cues().is_empty())
	assert_false(view.has_flourish(Vector2i(3, 1)))
	assert_false(bool(view.get_render_snapshot()["nudge"]["active"]))
	var flower: Dictionary = view.get_render_snapshot()["flowers"][Vector2i(3, 1)]
	assert_false(bool(flower["bloomed"]))
	assert_true(bool(flower["draw_required"]))
	assert_false(bool(flower["draw_accumulated"]))


func test_left_click_and_primary_touch_activate_cells_other_inputs_ignored() -> void:
	var view: SgBoardView = _view()
	add_child_auto_free(view)
	view.set_board(_board_for(CARD_01))
	var clicked: Array[Vector2i] = []
	view.cell_clicked.connect(func(cell: Vector2i) -> void: clicked.append(cell))
	var layout: Dictionary = BoardViewScript.compute_layout(Vector2i(4, 3), view.size)
	var center_one: Vector2 = BoardViewScript.cell_center(Vector2i(1, 1), layout)
	var left_click: InputEventMouseButton = InputEventMouseButton.new()
	left_click.button_index = MOUSE_BUTTON_LEFT
	left_click.pressed = true
	left_click.position = center_one
	view._gui_input(left_click)
	assert_eq(clicked.size(), 1)
	assert_eq(clicked[0], Vector2i(1, 1))
	var right_click: InputEventMouseButton = InputEventMouseButton.new()
	right_click.button_index = MOUSE_BUTTON_RIGHT
	right_click.pressed = true
	right_click.position = center_one
	view._gui_input(right_click)
	assert_eq(clicked.size(), 1)
	var release: InputEventMouseButton = InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = center_one
	view._gui_input(release)
	assert_eq(clicked.size(), 1)
	var empty_click: InputEventMouseButton = InputEventMouseButton.new()
	empty_click.button_index = MOUSE_BUTTON_LEFT
	empty_click.pressed = true
	empty_click.position = Vector2(2, 2)
	view._gui_input(empty_click)
	assert_eq(clicked.size(), 1)
	var touch: InputEventScreenTouch = InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = true
	touch.position = BoardViewScript.cell_center(Vector2i(0, 1), layout)
	view._gui_input(touch)
	assert_eq(clicked.size(), 2)
	assert_eq(clicked[1], Vector2i(0, 1))
	var second_touch: InputEventScreenTouch = InputEventScreenTouch.new()
	second_touch.index = 1
	second_touch.pressed = true
	second_touch.position = BoardViewScript.cell_center(Vector2i(0, 0), layout)
	view._gui_input(second_touch)
	assert_eq(clicked.size(), 2)
	var hover: InputEventMouseMotion = InputEventMouseMotion.new()
	hover.position = center_one
	view._gui_input(hover)
	assert_eq(clicked.size(), 2)
