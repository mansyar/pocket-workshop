extends GdToolsTest

## Tests for the Signal Garden card validator and integrated core scenario (FR-6, AC-6, AC-7).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const CardCore := preload("res://games/signal_garden/core/card_definition.gd")
const BoardCore := preload("res://games/signal_garden/core/board_state.gd")
const Sim := preload("res://games/signal_garden/core/simulation.gd")
const Validator := preload("res://games/signal_garden/core/card_validator.gd")

const FIXTURE_BASIC_PATH: String = "res://tests/fixtures/cards/fixture_basic.json"
const FIXTURE_CHANNELS_PATH: String = "res://tests/fixtures/cards/fixture_channels.json"
const FIXTURE_LOCKED_PATH: String = "res://tests/fixtures/cards/fixture_locked.json"
const FIXTURE_KEEP_CLOSED_PATH: String = "res://tests/fixtures/cards/fixture_keep_closed.json"
const VALIDATOR_SCRIPT_PATH: String = "res://games/signal_garden/core/card_validator.gd"
const CORE_SCRIPT_PATHS: Array[String] = [
	"res://games/signal_garden/core/sg_types.gd",
	"res://games/signal_garden/core/tile_rules.gd",
	"res://games/signal_garden/core/board_state.gd",
	"res://games/signal_garden/core/simulation.gd",
	"res://games/signal_garden/core/card_definition.gd",
	"res://games/signal_garden/core/card_validator.gd",
]
const FORBIDDEN_CORE_TOKENS: Array[String] = [
	"SceneTree",
	"Node",
	"get_tree",
	"autoload",
	"RandomNumberGenerator",
	"randf",
	"randi",
	"HTTPRequest",
	"HTTPClient",
	"TCPServer",
	"StreamPeer",
	"FileAccess.WRITE",
	"store_string",
	"DirAccess",
	"make_dir",
]
const FORBIDDEN_VALIDATOR_TOKENS: Array[String] = [
	"FileAccess",
	"OS.",
	"ProjectSettings",
	".reset(",
]


func test_validator_accepts_passing_solution_from_loaded_fixture() -> void:
	var card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var board: Variant = _create_board(card)
	assert_true(board.toggle_valve(Vector2i(3, 0)).is_ok())
	var before: Dictionary = _board_snapshot(board)
	var result: Variant = Validator.validate(card, board)
	assert_true(result is Validator.ValidationResult)
	assert_true(result.passed)
	assert_eq(result.failures.size(), 0)
	assert_false(result.has_failure_code(Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED))
	assert_eq(result.unlocked_tile_count, 2)
	assert_eq(result.has_max_tiles, true)
	assert_eq(result.max_tiles, 3)
	assert_not_null(result.simulation)
	assert_true(result.simulation is Sim.RunResult)
	assert_eq(result.simulation.ticks_run, 5)
	assert_eq(result.simulation.stop_reason, Sim.STOP_QUIESCENT)
	var target: Variant = result.simulation.get_flower_state("flower_target")
	assert_true(target.bloomed)
	assert_eq(target.bloom_tick, 5)
	assert_eq(target.accumulated_channels, Sg.CHANNEL_WATER)
	var closed: Variant = result.simulation.get_flower_state("flower_closed")
	assert_false(closed.bloomed)
	assert_eq(closed.bloom_tick, -1)
	assert_eq(_board_snapshot(board), before)
	var repeated: Variant = Validator.validate(card, board)
	assert_eq(JSON.stringify(result.to_dictionary()), JSON.stringify(repeated.to_dictionary()))


func test_validator_accepts_alternative_wirings_for_same_card() -> void:
	var card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var first_board: Variant = _create_board(card)
	assert_true(first_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var first: Variant = Validator.validate(card, first_board)
	assert_true(first.passed, _failure_summary(first))
	var second_board: Variant = _create_board(card)
	assert_true(second_board.remove_tile(Vector2i(2, 0)).is_ok())
	assert_true(second_board.remove_tile(Vector2i(3, 0)).is_ok())
	assert_eq(second_board.unlocked_tile_count(), 0)
	assert_true(second_board.place_tile(Vector2i(2, 0), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(second_board.place_tile(Vector2i(3, 0), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_eq(second_board.unlocked_tile_count(), 2)
	var second: Variant = Validator.validate(card, second_board)
	assert_true(second.passed, _failure_summary(second))
	assert_eq(second.failures.size(), 0)
	assert_eq(second.simulation.get_flower_state("flower_target").bloom_tick, 5)
	assert_ne(_board_snapshot(first_board), _board_snapshot(second_board))
	var third_board: Variant = _create_board(card)
	assert_true(third_board.remove_tile(Vector2i(2, 0)).is_ok())
	assert_true(third_board.toggle_valve(Vector2i(3, 0)).is_ok())
	assert_true(third_board.place_tile(Vector2i(2, 0), Sg.TileType.STRAIGHT, 3).is_ok())
	var third: Variant = Validator.validate(card, third_board)
	assert_true(third.passed, _failure_summary(third))
	assert_eq(third.unlocked_tile_count, 2)
	assert_eq(third.simulation.get_flower_state("flower_target").bloom_tick, 5)


func test_bloom_target_failure_for_closed_valve() -> void:
	var card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var board: Variant = _create_board(card)
	var result: Variant = Validator.validate(card, board)
	assert_false(result.passed)
	assert_eq(_codes(result), [Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED] as Array[int])
	var failure: Variant = result.failures[0]
	assert_eq(failure.fixture_id, "flower_target")
	assert_eq(failure.cell, Vector2i(4, 0))
	assert_eq(failure.reason, "")
	assert_true(failure.message.contains("flower_target"))
	assert_true(_has_block_reason(result.simulation, Sim.BLOCK_CLOSED_VALVE))
	assert_false(result.simulation.get_flower_state("flower_target").bloomed)


func test_bloom_target_failure_for_filtered_disconnected_and_capped_runs() -> void:
	var channels_card: Variant = _load_card(FIXTURE_CHANNELS_PATH)
	var filtered_board: Variant = _create_board(channels_card)
	_solve_channels_card(filtered_board)
	assert_true(filtered_board.set_filter_channel(Vector2i(2, 0), Sg.CHANNEL_LIGHT).is_ok())
	var filtered: Variant = Validator.validate(channels_card, filtered_board)
	assert_false(filtered.passed)
	assert_eq(_codes(filtered), [Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED] as Array[int])
	assert_eq(filtered.failures[0].fixture_id, "flower_all")
	assert_eq(filtered.failures[0].cell, Vector2i(4, 0))
	assert_true(_has_block_reason(filtered.simulation, Sim.BLOCK_FILTERED))
	assert_false(filtered.simulation.get_flower_state("flower_all").bloomed)
	var basic_card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var disconnected_board: Variant = _create_board(basic_card)
	assert_true(disconnected_board.remove_tile(Vector2i(2, 0)).is_ok())
	assert_true(disconnected_board.remove_tile(Vector2i(3, 0)).is_ok())
	var disconnected: Variant = Validator.validate(basic_card, disconnected_board)
	assert_eq(_codes(disconnected), [Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED] as Array[int])
	assert_eq(disconnected.failures[0].fixture_id, "flower_target")
	assert_true(_has_block_reason(disconnected.simulation, Sim.BLOCK_EMPTY))
	var capped_card: Variant = _make_short_ticks_card()
	var capped_board: Variant = _create_board(capped_card)
	var capped: Variant = Validator.validate(capped_card, capped_board)
	assert_eq(_codes(capped), [Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED] as Array[int])
	assert_eq(capped.failures[0].fixture_id, "flower_target")
	assert_eq(capped.simulation.ticks_run, 2)
	assert_eq(capped.simulation.stop_reason, Sim.STOP_MAX_TICKS)
	assert_false(capped.simulation.get_flower_state("flower_target").bloomed)


func test_keep_closed_pass_and_bloomed_failure() -> void:
	var card: Variant = _load_card(FIXTURE_KEEP_CLOSED_PATH)
	var pass_board: Variant = _create_board(card)
	assert_true(pass_board.place_tile(Vector2i(1, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(pass_board.place_tile(Vector2i(2, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	var pass_result: Variant = Validator.validate(card, pass_board)
	assert_true(pass_result.passed, _failure_summary(pass_result))
	assert_true(pass_result.simulation.get_flower_state("flower_target").bloomed)
	assert_false(pass_result.simulation.get_flower_state("flower_forbidden").bloomed)
	var fail_board: Variant = _create_board(card)
	assert_true(fail_board.place_tile(Vector2i(1, 1), Sg.TileType.SPLITTER, 2).is_ok())
	assert_true(fail_board.place_tile(Vector2i(2, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	var fail_result: Variant = Validator.validate(card, fail_board)
	assert_false(fail_result.passed)
	assert_eq(_codes(fail_result), [Validator.FailureCode.KEEP_CLOSED_BLOOMED] as Array[int])
	var failure: Variant = fail_result.failures[0]
	assert_eq(failure.fixture_id, "flower_forbidden")
	assert_eq(failure.cell, Vector2i(1, 2))
	assert_eq(failure.tick, 3)
	assert_true(failure.message.contains("flower_forbidden"))
	assert_true(fail_result.simulation.get_flower_state("flower_target").bloomed)
	assert_true(fail_result.simulation.get_flower_state("flower_forbidden").bloomed)


func test_max_tiles_limit_and_locked_tile_exclusion() -> void:
	var locked_card: Variant = _load_card(FIXTURE_LOCKED_PATH)
	var locked_board: Variant = _create_board(locked_card)
	assert_eq(locked_board.unlocked_tile_count(), 0)
	var locked_result: Variant = Validator.validate(locked_card, locked_board)
	assert_true(locked_result.passed, _failure_summary(locked_result))
	assert_eq(locked_result.unlocked_tile_count, 0)
	assert_eq(locked_result.has_max_tiles, true)
	assert_eq(locked_result.max_tiles, 0)
	assert_true(locked_result.simulation.get_flower_state("flower_target").bloomed)
	var basic_card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var over_board: Variant = _create_board(basic_card)
	assert_true(over_board.toggle_valve(Vector2i(3, 0)).is_ok())
	assert_true(over_board.place_tile(Vector2i(0, 2), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(over_board.place_tile(Vector2i(1, 2), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_eq(over_board.unlocked_tile_count(), 4)
	var over_result: Variant = Validator.validate(basic_card, over_board)
	assert_false(over_result.passed)
	assert_eq(_codes(over_result), [Validator.FailureCode.MAX_TILES_EXCEEDED] as Array[int])
	var over_failure: Variant = over_result.failures[0]
	assert_eq(over_failure.expected, 3)
	assert_eq(over_failure.actual, 4)
	assert_eq(over_result.unlocked_tile_count, 4)
	assert_true(over_failure.message.contains("max_tiles"))
	var zero_card: Variant = _make_zero_unlocked_card()
	var zero_board: Variant = _create_board(zero_card)
	assert_eq(zero_board.unlocked_tile_count(), 1)
	var zero_result: Variant = Validator.validate(zero_card, zero_board)
	assert_eq(_codes(zero_result), [Validator.FailureCode.MAX_TILES_EXCEEDED] as Array[int])
	assert_eq(zero_result.failures[0].expected, 0)
	assert_eq(zero_result.failures[0].actual, 1)
	var unlimited_card: Variant = _make_unlimited_card()
	var unlimited_board: Variant = _create_board(unlimited_card)
	assert_true(unlimited_board.place_tile(Vector2i(1, 0), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(unlimited_board.place_tile(Vector2i(0, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(unlimited_board.place_tile(Vector2i(1, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(unlimited_board.place_tile(Vector2i(2, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	var unlimited_result: Variant = Validator.validate(unlimited_card, unlimited_board)
	assert_true(unlimited_result.passed, _failure_summary(unlimited_result))
	assert_eq(unlimited_result.unlocked_tile_count, 4)
	assert_eq(unlimited_result.has_max_tiles, false)
	assert_false(unlimited_result.has_failure_code(Validator.FailureCode.MAX_TILES_EXCEEDED))


func test_disallowed_tile_type_failure() -> void:
	var card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var config: Dictionary = card.to_board_config()
	config["allowed_tiles"] = Sg.all_tile_types()
	var board: Variant = _create_board_from_config(config)
	assert_true(board.toggle_valve(Vector2i(3, 0)).is_ok())
	assert_true(board.place_tile(Vector2i(0, 2), Sg.TileType.BRIDGE, 0).is_ok())
	var result: Variant = Validator.validate(card, board)
	assert_false(result.passed)
	assert_eq(_codes(result), [Validator.FailureCode.DISALLOWED_TILE_TYPE] as Array[int])
	var failure: Variant = result.failures[0]
	assert_eq(failure.cell, Vector2i(0, 2))
	assert_eq(failure.tile_type, Sg.TileType.BRIDGE)
	assert_eq(failure.reason, "")
	assert_true(failure.message.contains("not allowed"))


func test_layout_dimension_mismatch() -> void:
	var card: Variant = _load_card(FIXTURE_LOCKED_PATH)
	var tall_config: Dictionary = card.to_board_config()
	tall_config["height"] = 2
	var tall_board: Variant = _create_board_from_config(tall_config)
	var tall_result: Variant = Validator.validate(card, tall_board)
	assert_false(tall_result.passed)
	assert_eq(_codes(tall_result), [Validator.FailureCode.DIMENSION_MISMATCH] as Array[int])
	var tall_failure: Variant = tall_result.failures[0]
	assert_eq(tall_failure.expected_size, Vector2i(3, 1))
	assert_eq(tall_failure.actual_size, Vector2i(3, 2))
	assert_eq(tall_failure.reason, "")
	assert_true(tall_failure.message.contains("dimensions"))
	var wide_config: Dictionary = card.to_board_config()
	wide_config["width"] = 4
	var wide_board: Variant = _create_board_from_config(wide_config)
	var wide_result: Variant = Validator.validate(card, wide_board)
	assert_eq(_codes(wide_result), [Validator.FailureCode.DIMENSION_MISMATCH] as Array[int])
	assert_eq(wide_result.failures[0].expected_size, Vector2i(3, 1))
	assert_eq(wide_result.failures[0].actual_size, Vector2i(4, 1))


func test_layout_blocked_cell_mismatches() -> void:
	var card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var missing_config: Dictionary = card.to_board_config()
	var no_blocked: Array[Vector2i] = []
	missing_config["blocked"] = no_blocked
	var missing_board: Variant = _create_board_from_config(missing_config)
	assert_true(missing_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var missing_result: Variant = Validator.validate(card, missing_board)
	assert_false(missing_result.passed)
	assert_eq(_codes(missing_result), [Validator.FailureCode.BLOCKED_CELL_MISMATCH] as Array[int])
	assert_eq(missing_result.failures[0].reason, Validator.REASON_MISSING)
	assert_eq(missing_result.failures[0].cell, Vector2i(2, 2))
	var extra_config: Dictionary = card.to_board_config()
	var extra_cells: Array[Vector2i] = [Vector2i(2, 2), Vector2i(0, 1)]
	extra_config["blocked"] = extra_cells
	var extra_board: Variant = _create_board_from_config(extra_config)
	assert_true(extra_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var extra_result: Variant = Validator.validate(card, extra_board)
	assert_eq(_codes(extra_result), [Validator.FailureCode.BLOCKED_CELL_MISMATCH] as Array[int])
	assert_eq(extra_result.failures[0].reason, Validator.REASON_EXTRA)
	assert_eq(extra_result.failures[0].cell, Vector2i(0, 1))


func test_layout_source_fixture_mismatches() -> void:
	var locked_card: Variant = _load_card(FIXTURE_LOCKED_PATH)
	var east_only: Array[int] = [Sg.Direction.EAST]
	var renamed_config: Dictionary = locked_card.to_board_config()
	renamed_config["sources"] = [
		Sg.SourceFixture.new("other_src", Vector2i(0, 0), Sg.CHANNEL_WATER, east_only)
	]
	var renamed_board: Variant = _create_board_from_config(renamed_config)
	var renamed_result: Variant = Validator.validate(locked_card, renamed_board)
	assert_false(renamed_result.passed)
	assert_eq(
		_codes(renamed_result),
		(
			[
				Validator.FailureCode.SOURCE_FIXTURE_MISMATCH,
				Validator.FailureCode.SOURCE_FIXTURE_MISMATCH,
			]
			as Array[int]
		)
	)
	assert_eq(renamed_result.failures[0].reason, Validator.REASON_EXTRA)
	assert_eq(renamed_result.failures[0].fixture_id, "other_src")
	assert_eq(renamed_result.failures[0].cell, Vector2i(0, 0))
	assert_eq(renamed_result.failures[1].reason, Validator.REASON_MISSING)
	assert_eq(renamed_result.failures[1].fixture_id, "src_water")
	assert_eq(renamed_result.failures[1].cell, Vector2i(0, 0))
	var no_source_config: Dictionary = locked_card.to_board_config()
	no_source_config["sources"] = []
	var no_source_board: Variant = _create_board_from_config(no_source_config)
	var no_source_result: Variant = Validator.validate(locked_card, no_source_board)
	assert_eq(
		_codes(no_source_result),
		(
			[
				Validator.FailureCode.SOURCE_FIXTURE_MISMATCH,
				Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED,
			]
			as Array[int]
		)
	)
	assert_eq(no_source_result.failures[0].reason, Validator.REASON_MISSING)
	var basic_card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var extra_config: Dictionary = basic_card.to_board_config()
	var extra_sources: Array = extra_config["sources"]
	extra_sources.append(
		Sg.SourceFixture.new("src_extra", Vector2i(0, 1), Sg.CHANNEL_LIGHT, east_only)
	)
	extra_config["sources"] = extra_sources
	var extra_board: Variant = _create_board_from_config(extra_config)
	assert_true(extra_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var extra_result: Variant = Validator.validate(basic_card, extra_board)
	assert_eq(_codes(extra_result), [Validator.FailureCode.SOURCE_FIXTURE_MISMATCH] as Array[int])
	assert_eq(extra_result.failures[0].reason, Validator.REASON_EXTRA)
	assert_eq(extra_result.failures[0].fixture_id, "src_extra")
	assert_eq(extra_result.failures[0].cell, Vector2i(0, 1))
	var moved_config: Dictionary = basic_card.to_board_config()
	moved_config["sources"] = [
		Sg.SourceFixture.new("src_water", Vector2i(0, 1), Sg.CHANNEL_WATER, east_only)
	]
	var moved_board: Variant = _create_board_from_config(moved_config)
	assert_true(moved_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var moved_result: Variant = Validator.validate(basic_card, moved_board)
	var moved_failure: Variant = _find_failure(
		moved_result, Validator.FailureCode.SOURCE_FIXTURE_MISMATCH
	)
	assert_not_null(moved_failure)
	assert_eq(moved_failure.reason, Validator.REASON_CHANGED)
	assert_eq(moved_failure.fixture_id, "src_water")
	assert_eq(moved_failure.cell, Vector2i(0, 1))
	var channel_config: Dictionary = basic_card.to_board_config()
	channel_config["sources"] = [
		Sg.SourceFixture.new("src_water", Vector2i(0, 0), Sg.CHANNEL_ALL, east_only)
	]
	var channel_board: Variant = _create_board_from_config(channel_config)
	assert_true(channel_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var channel_result: Variant = Validator.validate(basic_card, channel_board)
	assert_eq(_codes(channel_result), [Validator.FailureCode.SOURCE_FIXTURE_MISMATCH] as Array[int])
	assert_eq(channel_result.failures[0].reason, Validator.REASON_CHANGED)
	var sides_config: Dictionary = basic_card.to_board_config()
	var two_sides: Array[int] = [Sg.Direction.EAST, Sg.Direction.SOUTH]
	sides_config["sources"] = [
		Sg.SourceFixture.new("src_water", Vector2i(0, 0), Sg.CHANNEL_WATER, two_sides)
	]
	var sides_board: Variant = _create_board_from_config(sides_config)
	assert_true(sides_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var sides_result: Variant = Validator.validate(basic_card, sides_board)
	assert_eq(_codes(sides_result), [Validator.FailureCode.SOURCE_FIXTURE_MISMATCH] as Array[int])
	assert_eq(sides_result.failures[0].reason, Validator.REASON_CHANGED)


func test_layout_flower_fixture_mismatches() -> void:
	var locked_card: Variant = _load_card(FIXTURE_LOCKED_PATH)
	var missing_config: Dictionary = locked_card.to_board_config()
	missing_config["flowers"] = []
	var missing_board: Variant = _create_board_from_config(missing_config)
	var missing_result: Variant = Validator.validate(locked_card, missing_board)
	assert_eq(
		_codes(missing_result),
		(
			[
				Validator.FailureCode.FLOWER_FIXTURE_MISMATCH,
				Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED,
			]
			as Array[int]
		)
	)
	assert_eq(missing_result.failures[0].reason, Validator.REASON_MISSING)
	assert_eq(missing_result.failures[0].fixture_id, "flower_target")
	assert_eq(missing_result.failures[0].cell, Vector2i(2, 0))
	assert_eq(missing_result.failures[1].fixture_id, "flower_target")
	assert_eq(missing_result.failures[1].cell, Validator.NO_CELL)
	var basic_card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var extra_config: Dictionary = basic_card.to_board_config()
	var extra_flowers: Array = extra_config["flowers"]
	extra_flowers.append(Sg.FlowerFixture.new("flower_extra", Vector2i(2, 1), Sg.CHANNEL_WATER))
	extra_config["flowers"] = extra_flowers
	var extra_board: Variant = _create_board_from_config(extra_config)
	assert_true(extra_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var extra_result: Variant = Validator.validate(basic_card, extra_board)
	assert_eq(_codes(extra_result), [Validator.FailureCode.FLOWER_FIXTURE_MISMATCH] as Array[int])
	assert_eq(extra_result.failures[0].reason, Validator.REASON_EXTRA)
	assert_eq(extra_result.failures[0].fixture_id, "flower_extra")
	assert_eq(extra_result.failures[0].cell, Vector2i(2, 1))
	var channels_config: Dictionary = basic_card.to_board_config()
	channels_config["flowers"] = [
		Sg.FlowerFixture.new("flower_target", Vector2i(4, 0), Sg.CHANNEL_WATER),
		Sg.FlowerFixture.new("flower_closed", Vector2i(0, 4), Sg.CHANNEL_WATER),
	]
	var channels_board: Variant = _create_board_from_config(channels_config)
	assert_true(channels_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var channels_result: Variant = Validator.validate(basic_card, channels_board)
	assert_eq(
		_codes(channels_result), [Validator.FailureCode.FLOWER_FIXTURE_MISMATCH] as Array[int]
	)
	assert_eq(channels_result.failures[0].reason, Validator.REASON_CHANGED)
	assert_eq(channels_result.failures[0].fixture_id, "flower_closed")
	assert_eq(channels_result.failures[0].cell, Vector2i(0, 4))
	var cell_config: Dictionary = basic_card.to_board_config()
	cell_config["flowers"] = [
		Sg.FlowerFixture.new("flower_target", Vector2i(4, 0), Sg.CHANNEL_WATER),
		Sg.FlowerFixture.new("flower_closed", Vector2i(1, 4), Sg.CHANNEL_LIGHT),
	]
	var cell_board: Variant = _create_board_from_config(cell_config)
	assert_true(cell_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var cell_result: Variant = Validator.validate(basic_card, cell_board)
	assert_eq(_codes(cell_result), [Validator.FailureCode.FLOWER_FIXTURE_MISMATCH] as Array[int])
	assert_eq(cell_result.failures[0].reason, Validator.REASON_CHANGED)
	assert_eq(cell_result.failures[0].fixture_id, "flower_closed")
	assert_eq(cell_result.failures[0].cell, Vector2i(1, 4))


func test_layout_locked_tile_mismatches() -> void:
	var basic_card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var type_config: Dictionary = basic_card.to_board_config()
	type_config["tiles"] = [
		Sg.TileSetup.new(Vector2i(1, 0), Sg.TileState.new(Sg.TileType.SPLITTER, 0, true)),
		Sg.TileSetup.new(
			Vector2i(2, 0), Sg.TileState.new(Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER)
		),
		Sg.TileSetup.new(
			Vector2i(3, 0), Sg.TileState.new(Sg.TileType.VALVE, 1, false, false, Sg.CHANNEL_WATER)
		),
	]
	var type_board: Variant = _create_board_from_config(type_config)
	assert_true(type_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var type_result: Variant = Validator.validate(basic_card, type_board)
	assert_eq(_codes(type_result), [Validator.FailureCode.LOCKED_TILE_MISMATCH] as Array[int])
	assert_eq(type_result.failures[0].reason, Validator.REASON_CHANGED)
	assert_eq(type_result.failures[0].cell, Vector2i(1, 0))
	assert_eq(type_result.failures[0].tile_type, Sg.TileType.SPLITTER)
	var locked_card: Variant = _load_card(FIXTURE_LOCKED_PATH)
	var rotation_config: Dictionary = locked_card.to_board_config()
	rotation_config["tiles"] = [
		Sg.TileSetup.new(Vector2i(1, 0), Sg.TileState.new(Sg.TileType.STRAIGHT, 3, true))
	]
	var rotation_board: Variant = _create_board_from_config(rotation_config)
	var rotation_result: Variant = Validator.validate(locked_card, rotation_board)
	assert_eq(_codes(rotation_result), [Validator.FailureCode.LOCKED_TILE_MISMATCH] as Array[int])
	assert_eq(rotation_result.failures[0].reason, Validator.REASON_CHANGED)
	assert_eq(rotation_result.failures[0].cell, Vector2i(1, 0))
	var unlocked_config: Dictionary = basic_card.to_board_config()
	unlocked_config["tiles"] = [
		Sg.TileSetup.new(Vector2i(1, 0), Sg.TileState.new(Sg.TileType.STRAIGHT, 1, false)),
		Sg.TileSetup.new(
			Vector2i(2, 0), Sg.TileState.new(Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER)
		),
		Sg.TileSetup.new(
			Vector2i(3, 0), Sg.TileState.new(Sg.TileType.VALVE, 1, false, false, Sg.CHANNEL_WATER)
		),
	]
	var unlocked_board: Variant = _create_board_from_config(unlocked_config)
	assert_true(unlocked_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var unlocked_result: Variant = Validator.validate(basic_card, unlocked_board)
	assert_eq(_codes(unlocked_result), [Validator.FailureCode.LOCKED_TILE_MISMATCH] as Array[int])
	assert_eq(unlocked_result.failures[0].reason, Validator.REASON_CHANGED)
	assert_eq(unlocked_result.failures[0].cell, Vector2i(1, 0))
	var missing_config: Dictionary = locked_card.to_board_config()
	missing_config["tiles"] = []
	var missing_board: Variant = _create_board_from_config(missing_config)
	var missing_result: Variant = Validator.validate(locked_card, missing_board)
	assert_eq(
		_codes(missing_result),
		(
			[
				Validator.FailureCode.LOCKED_TILE_MISMATCH,
				Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED,
			]
			as Array[int]
		)
	)
	assert_eq(missing_result.failures[0].reason, Validator.REASON_MISSING)
	assert_eq(missing_result.failures[0].cell, Vector2i(1, 0))
	var extra_config: Dictionary = basic_card.to_board_config()
	extra_config["tiles"] = [
		Sg.TileSetup.new(Vector2i(1, 0), Sg.TileState.new(Sg.TileType.STRAIGHT, 1, true)),
		Sg.TileSetup.new(
			Vector2i(2, 0), Sg.TileState.new(Sg.TileType.FILTER, 1, false, true, Sg.CHANNEL_WATER)
		),
		Sg.TileSetup.new(
			Vector2i(3, 0), Sg.TileState.new(Sg.TileType.VALVE, 1, false, false, Sg.CHANNEL_WATER)
		),
		Sg.TileSetup.new(Vector2i(0, 2), Sg.TileState.new(Sg.TileType.STRAIGHT, 1, true)),
	]
	var extra_board: Variant = _create_board_from_config(extra_config)
	assert_true(extra_board.toggle_valve(Vector2i(3, 0)).is_ok())
	var extra_result: Variant = Validator.validate(basic_card, extra_board)
	assert_eq(_codes(extra_result), [Validator.FailureCode.LOCKED_TILE_MISMATCH] as Array[int])
	assert_eq(extra_result.failures[0].reason, Validator.REASON_EXTRA)
	assert_eq(extra_result.failures[0].cell, Vector2i(0, 2))
	assert_eq(extra_result.failures[0].tile_type, Sg.TileType.STRAIGHT)


func test_layout_locked_tile_state_mismatches() -> void:
	var card: Variant = _make_locked_state_card()
	var baseline_board: Variant = _create_board(card)
	var baseline: Variant = Validator.validate(card, baseline_board)
	assert_true(baseline.passed, _failure_summary(baseline))
	var valve_config: Dictionary = card.to_board_config()
	valve_config["tiles"] = [
		Sg.TileSetup.new(
			Vector2i(1, 0), Sg.TileState.new(Sg.TileType.VALVE, 1, true, false, Sg.CHANNEL_WATER)
		),
		Sg.TileSetup.new(
			Vector2i(2, 0), Sg.TileState.new(Sg.TileType.FILTER, 1, true, true, Sg.CHANNEL_WATER)
		),
	]
	var valve_board: Variant = _create_board_from_config(valve_config)
	var valve_result: Variant = Validator.validate(card, valve_board)
	assert_eq(
		_codes(valve_result),
		(
			[
				Validator.FailureCode.LOCKED_TILE_MISMATCH,
				Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED,
			]
			as Array[int]
		)
	)
	assert_eq(valve_result.failures[0].reason, Validator.REASON_CHANGED)
	assert_eq(valve_result.failures[0].cell, Vector2i(1, 0))
	assert_eq(valve_result.failures[0].tile_type, Sg.TileType.VALVE)
	var filter_config: Dictionary = card.to_board_config()
	filter_config["tiles"] = [
		Sg.TileSetup.new(
			Vector2i(1, 0), Sg.TileState.new(Sg.TileType.VALVE, 1, true, true, Sg.CHANNEL_WATER)
		),
		Sg.TileSetup.new(
			Vector2i(2, 0), Sg.TileState.new(Sg.TileType.FILTER, 1, true, true, Sg.CHANNEL_LIGHT)
		),
	]
	var filter_board: Variant = _create_board_from_config(filter_config)
	var filter_result: Variant = Validator.validate(card, filter_board)
	assert_eq(
		_codes(filter_result),
		(
			[
				Validator.FailureCode.LOCKED_TILE_MISMATCH,
				Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED,
			]
			as Array[int]
		)
	)
	assert_eq(filter_result.failures[0].reason, Validator.REASON_CHANGED)
	assert_eq(filter_result.failures[0].cell, Vector2i(2, 0))
	assert_eq(filter_result.failures[0].tile_type, Sg.TileType.FILTER)


func test_multiple_failures_in_deterministic_order_and_repeated_runs() -> void:
	var card: Variant = _load_card(FIXTURE_LOCKED_PATH)
	var east_only: Array[int] = [Sg.Direction.EAST]
	var config: Dictionary = {
		"width": 3,
		"height": 2,
		"blocked": [Vector2i(0, 1)] as Array[Vector2i],
		"sources": [Sg.SourceFixture.new("other_src", Vector2i(0, 0), Sg.CHANNEL_WATER, east_only)],
		"flowers": [Sg.FlowerFixture.new("flower_target", Vector2i(2, 0), Sg.CHANNEL_LIGHT)],
		"tiles":
		[
			Sg.TileSetup.new(Vector2i(1, 0), Sg.TileState.new(Sg.TileType.STRAIGHT, 3, true)),
			Sg.TileSetup.new(Vector2i(2, 1), Sg.TileState.new(Sg.TileType.BRIDGE, 0, false)),
		],
		"allowed_tiles": Sg.all_tile_types(),
	}
	var board: Variant = _create_board_from_config(config)
	assert_eq(board.unlocked_tile_count(), 1)
	var before: Dictionary = _board_snapshot(board)
	var result: Variant = Validator.validate(card, board)
	assert_false(result.passed)
	var expected_codes: Array[int] = [
		Validator.FailureCode.DIMENSION_MISMATCH,
		Validator.FailureCode.BLOCKED_CELL_MISMATCH,
		Validator.FailureCode.SOURCE_FIXTURE_MISMATCH,
		Validator.FailureCode.SOURCE_FIXTURE_MISMATCH,
		Validator.FailureCode.FLOWER_FIXTURE_MISMATCH,
		Validator.FailureCode.LOCKED_TILE_MISMATCH,
		Validator.FailureCode.DISALLOWED_TILE_TYPE,
		Validator.FailureCode.MAX_TILES_EXCEEDED,
		Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED,
	]
	assert_eq(_codes(result), expected_codes, _failure_summary(result))
	assert_eq(result.unlocked_tile_count, 1)
	assert_eq(result.failures[1].reason, Validator.REASON_EXTRA)
	assert_eq(result.failures[2].reason, Validator.REASON_EXTRA)
	assert_eq(result.failures[2].fixture_id, "other_src")
	assert_eq(result.failures[3].reason, Validator.REASON_MISSING)
	assert_eq(result.failures[3].fixture_id, "src_water")
	assert_eq(result.failures[4].reason, Validator.REASON_CHANGED)
	assert_eq(result.failures[5].reason, Validator.REASON_CHANGED)
	assert_eq(result.failures[6].cell, Vector2i(2, 1))
	assert_eq(result.failures[6].tile_type, Sg.TileType.BRIDGE)
	assert_eq(result.failures[7].expected, 0)
	assert_eq(result.failures[7].actual, 1)
	assert_eq(result.failures[8].fixture_id, "flower_target")
	assert_eq(result.failures[8].cell, Vector2i(2, 0))
	var second: Variant = Validator.validate(card, board)
	assert_eq(result.to_dictionary(), second.to_dictionary())
	assert_eq(JSON.stringify(result.to_dictionary()), JSON.stringify(second.to_dictionary()))
	assert_eq(_board_snapshot(board), before)
	var standalone: Variant = Sim.run(board, card.max_ticks)
	assert_eq(result.simulation.to_dictionary(), standalone.to_dictionary())
	assert_eq(
		JSON.stringify(result.simulation.to_dictionary()),
		JSON.stringify(standalone.to_dictionary())
	)


func test_null_arguments_and_result_helpers() -> void:
	var card: Variant = _load_card(FIXTURE_BASIC_PATH)
	var board: Variant = _create_board(card)
	var no_card: Variant = Validator.validate(null, board)
	assert_false(no_card.passed)
	assert_eq(_codes(no_card), [Validator.FailureCode.INVALID_ARGUMENT] as Array[int])
	assert_eq(no_card.unlocked_tile_count, 2)
	assert_not_null(no_card.simulation)
	var no_board: Variant = Validator.validate(card, null)
	assert_false(no_board.passed)
	assert_eq(_codes(no_board), [Validator.FailureCode.INVALID_ARGUMENT] as Array[int])
	assert_eq(no_board.unlocked_tile_count, 0)
	assert_eq(no_board.has_max_tiles, true)
	assert_eq(no_board.max_tiles, 3)
	assert_not_null(no_board.simulation)
	var neither: Variant = Validator.validate(null, null)
	assert_eq(
		_codes(neither),
		(
			[
				Validator.FailureCode.INVALID_ARGUMENT,
				Validator.FailureCode.INVALID_ARGUMENT,
			]
			as Array[int]
		)
	)
	assert_eq(neither.unlocked_tile_count, 0)
	assert_false(neither.has_failure_code(Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED))
	assert_true(neither.has_failure_code(Validator.FailureCode.INVALID_ARGUMENT))
	var failure: Variant = Validator.ValidationFailure.new(
		Validator.FailureCode.MAX_TILES_EXCEEDED, "too many"
	)
	assert_eq(failure.code, Validator.FailureCode.MAX_TILES_EXCEEDED)
	assert_eq(failure.message, "too many")
	var failure_dict: Dictionary = failure.to_dictionary()
	assert_eq(failure_dict["code"], Validator.FailureCode.MAX_TILES_EXCEEDED)
	assert_eq(failure_dict["message"], "too many")
	assert_eq(failure_dict["cell"], Vector2i(-1, -1))
	assert_eq(failure_dict["tile_type"], Sg.NO_TILE_TYPE)
	assert_eq(failure_dict["tick"], -1)
	var empty_result: Variant = Validator.ValidationResult.new()
	assert_false(empty_result.passed)
	assert_eq(empty_result.failures.size(), 0)
	assert_null(empty_result.simulation)
	assert_eq(empty_result.to_dictionary()["simulation"], {})


func test_validator_script_has_no_scene_tree_network_or_writes() -> void:
	var source_text: String = FileAccess.get_file_as_string(VALIDATOR_SCRIPT_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_CORE_TOKENS:
		assert_false(source_text.contains(token), "card_validator.gd references %s" % token)
	for token: String in FORBIDDEN_VALIDATOR_TOKENS:
		assert_false(source_text.contains(token), "card_validator.gd references %s" % token)
	var validator_script: Variant = Validator.new()
	assert_eq(validator_script.get_class(), "RefCounted")
	assert_false(validator_script is Node)


func test_core_scripts_have_no_scene_tree_network_or_write_tokens() -> void:
	for path: String in CORE_SCRIPT_PATHS:
		var text: String = FileAccess.get_file_as_string(path)
		assert_false(text.is_empty(), "expected core script %s" % path)
		for token: String in FORBIDDEN_CORE_TOKENS:
			assert_false(text.contains(token), "%s references %s" % [path, token])


func test_integrated_loader_board_simulation_validation_scenario() -> void:
	var card: Variant = _load_card(FIXTURE_CHANNELS_PATH)
	assert_eq(card.id, "fixture_channels")
	var board: Variant = _create_board(card)
	assert_eq(board.get_tile_cells().size(), 4)
	assert_eq(board.unlocked_tile_count(), 2)
	var initial_result: Variant = Validator.validate(card, board)
	assert_false(initial_result.passed)
	assert_eq(
		_codes(initial_result), [Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED] as Array[int]
	)
	var initial_failure: Variant = initial_result.failures[0]
	assert_eq(initial_failure.fixture_id, "flower_all")
	assert_eq(initial_failure.cell, Vector2i(4, 0))
	assert_true(_has_block_reason(initial_result.simulation, Sim.BLOCK_FILTERED))
	assert_true(_has_block_reason(initial_result.simulation, Sim.BLOCK_CLOSED_VALVE))
	assert_false(initial_result.simulation.get_flower_state("flower_closed").bloomed)
	assert_true(board.remove_tile(Vector2i(2, 0)).is_ok())
	assert_false(board.has_tile(Vector2i(2, 0)))
	board.reset()
	assert_true(board.has_tile(Vector2i(2, 0)))
	var reset_filter: Variant = board.get_tile(Vector2i(2, 0))
	assert_eq(reset_filter.filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(board.get_tile(Vector2i(2, 1)).valve_open, false)
	assert_eq(board.unlocked_tile_count(), 2)
	assert_true(board.set_filter_channel(Vector2i(2, 0), Sg.CHANNEL_WATER).is_ok())
	assert_true(board.toggle_valve(Vector2i(2, 1)).is_ok())
	assert_true(board.place_tile(Vector2i(3, 0), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(board.place_tile(Vector2i(3, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(board.place_tile(Vector2i(4, 1), Sg.TileType.ELBOW, 2).is_ok())
	assert_eq(board.get_tile(Vector2i(4, 1)).rotation, 2)
	assert_true(board.rotate_tile(Vector2i(4, 1)).is_ok())
	assert_eq(board.get_tile(Vector2i(4, 1)).rotation, 3)
	assert_eq(board.unlocked_tile_count(), 5)
	var before: Dictionary = _board_snapshot(board)
	var standalone: Variant = Sim.run(board, card.max_ticks)
	var result: Variant = Validator.validate(card, board)
	assert_true(result.passed, _failure_summary(result))
	assert_eq(result.failures.size(), 0)
	assert_eq(result.unlocked_tile_count, 5)
	assert_eq(result.has_max_tiles, true)
	assert_eq(result.max_tiles, 7)
	var sim: Variant = result.simulation
	assert_eq(sim.ticks_run, 6)
	assert_eq(sim.stop_reason, Sim.STOP_QUIESCENT)
	var flower_all: Variant = sim.get_flower_state("flower_all")
	assert_true(flower_all.bloomed)
	assert_eq(flower_all.bloom_tick, 6)
	assert_eq(flower_all.accumulated_channels, Sg.CHANNEL_ALL)
	assert_false(sim.get_flower_state("flower_closed").bloomed)
	assert_true(_has_event_type(sim, Sim.EVENT_EMISSION))
	assert_true(_has_event_type(sim, Sim.EVENT_FLOWER_RECEPTION))
	assert_true(_has_event_type(sim, Sim.EVENT_FLOWER_BLOOM))
	var receptions: int = 0
	var emissions: int = 0
	for event: Variant in sim.all_events():
		if event.type == Sim.EVENT_FLOWER_RECEPTION:
			assert_eq(event.fixture_id, "flower_all")
			receptions += 1
		if event.type == Sim.EVENT_EMISSION:
			emissions += 1
	assert_eq(receptions, 2)
	assert_gt(emissions, 0)
	assert_eq(sim.to_dictionary(), standalone.to_dictionary())
	assert_eq(JSON.stringify(sim.to_dictionary()), JSON.stringify(standalone.to_dictionary()))
	var repeated: Variant = Validator.validate(card, board)
	assert_eq(result.to_dictionary(), repeated.to_dictionary())
	assert_eq(JSON.stringify(result.to_dictionary()), JSON.stringify(repeated.to_dictionary()))
	assert_eq(_board_snapshot(board), before)
	var json_text: String = FileAccess.get_file_as_string(FIXTURE_CHANNELS_PATH)
	var parsed: Variant = CardCore.parse_json(json_text)
	assert_true(parsed.is_ok(), _error_summary(parsed))
	var replay_board: Variant = _create_board(parsed.card)
	_solve_channels_card(replay_board)
	var replay: Variant = Validator.validate(parsed.card, replay_board)
	assert_true(replay.passed, _failure_summary(replay))
	assert_eq(JSON.stringify(result.to_dictionary()), JSON.stringify(replay.to_dictionary()))
	assert_true(board.toggle_valve(Vector2i(2, 1)).is_ok())
	var failed: Variant = Validator.validate(card, board)
	assert_false(failed.passed)
	assert_eq(_codes(failed), [Validator.FailureCode.BLOOM_TARGET_NOT_BLOOMED] as Array[int])
	assert_true(_has_block_reason(failed.simulation, Sim.BLOCK_CLOSED_VALVE))


func _load_card(path: String) -> Variant:
	var result: Variant = CardCore.load_file(path)
	assert_true(result.is_ok(), "fixture %s should load: %s" % [path, _error_summary(result)])
	return result.card


func _create_board(card: Variant) -> Variant:
	var creation: Variant = card.create_board()
	assert_not_null(creation.error)
	assert_true(creation.error.is_ok(), "board creation failed: %s" % creation.error.message)
	return creation.board


func _create_board_from_config(config: Dictionary) -> Variant:
	var creation: Variant = BoardCore.create(config)
	assert_not_null(creation.error)
	assert_true(creation.error.is_ok(), "board creation failed: %s" % creation.error.message)
	return creation.board


func _make_card(
	board: Dictionary, allowed: Array, bloom_targets: Array, extra: Dictionary = {}
) -> Variant:
	var data: Dictionary = {
		"schema_version": 1,
		"id": "inline_card",
		"title_key": "CARD_INLINE_TITLE",
		"goal_key": "CARD_INLINE_GOAL",
		"hint": {"text_key": "CARD_INLINE_HINT", "icon": "hint.straight"},
		"postcard_id": "postcard_inline_card",
		"board": board,
		"allowed_tiles": allowed,
		"bloom_targets": bloom_targets,
	}
	for key: Variant in extra.keys():
		data[key] = extra[key]
	var parsed: Variant = CardCore.parse_dictionary(data)
	assert_true(parsed.is_ok(), _error_summary(parsed))
	return parsed.card


func _lane_board_3x1(locked: bool) -> Dictionary:
	return {
		"width": 3,
		"height": 1,
		"blocked": [],
		"sources": [{"id": "src_water", "x": 0, "y": 0, "channel": "water", "sides": ["east"]}],
		"flowers": [{"id": "flower_target", "x": 2, "y": 0, "required_channels": ["water"]}],
		"initial_tiles":
		[{"x": 1, "y": 0, "type": "straight", "rotation": 1, "locked": locked, "state": {}}],
	}


func _make_zero_unlocked_card() -> Variant:
	return _make_card(
		_lane_board_3x1(false), ["straight"], ["flower_target"], {"max_tiles": 0, "max_ticks": 32}
	)


func _make_short_ticks_card() -> Variant:
	return _make_card(
		_lane_board_3x1(true), ["straight"], ["flower_target"], {"max_tiles": 0, "max_ticks": 2}
	)


func _make_unlimited_card() -> Variant:
	var board: Dictionary = {
		"width": 3,
		"height": 2,
		"blocked": [],
		"sources": [{"id": "src_water", "x": 0, "y": 0, "channel": "water", "sides": ["east"]}],
		"flowers": [{"id": "flower_target", "x": 2, "y": 0, "required_channels": ["water"]}],
		"initial_tiles": [],
	}
	return _make_card(board, ["straight"], ["flower_target"], {"max_ticks": 32})


func _make_locked_state_card() -> Variant:
	var board: Dictionary = {
		"width": 4,
		"height": 1,
		"blocked": [],
		"sources": [{"id": "src_water", "x": 0, "y": 0, "channel": "water", "sides": ["east"]}],
		"flowers": [{"id": "flower_target", "x": 3, "y": 0, "required_channels": ["water"]}],
		"initial_tiles":
		[
			{
				"x": 1,
				"y": 0,
				"type": "valve",
				"rotation": 1,
				"locked": true,
				"state": {"valve_open": true},
			},
			{
				"x": 2,
				"y": 0,
				"type": "filter",
				"rotation": 1,
				"locked": true,
				"state": {"filter_channel": "water"},
			},
		],
	}
	return _make_card(
		board, ["valve", "filter"], ["flower_target"], {"max_tiles": 0, "max_ticks": 32}
	)


func _solve_channels_card(board: Variant) -> void:
	assert_true(board.set_filter_channel(Vector2i(2, 0), Sg.CHANNEL_WATER).is_ok())
	assert_true(board.toggle_valve(Vector2i(2, 1)).is_ok())
	assert_true(board.place_tile(Vector2i(3, 0), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(board.place_tile(Vector2i(3, 1), Sg.TileType.STRAIGHT, 1).is_ok())
	assert_true(board.place_tile(Vector2i(4, 1), Sg.TileType.ELBOW, 2).is_ok())
	assert_true(board.rotate_tile(Vector2i(4, 1)).is_ok())


func _board_snapshot(board: Variant) -> Dictionary:
	var tiles: Array = []
	for cell: Vector2i in board.get_tile_cells():
		var tile: Variant = board.get_tile(cell)
		(
			tiles
			. append(
				{
					"cell": cell,
					"type": tile.tile_type,
					"rotation": tile.rotation,
					"locked": tile.locked,
					"valve_open": tile.valve_open,
					"filter_channel": tile.filter_channel,
				}
			)
		)
	var sources: Array = []
	for source: Variant in board.get_sources():
		(
			sources
			. append(
				{
					"id": source.id,
					"cell": source.cell,
					"channel": source.channel,
					"sides": source.sides,
				}
			)
		)
	var flowers: Array = []
	for flower: Variant in board.get_flowers():
		(
			flowers
			. append(
				{
					"id": flower.id,
					"cell": flower.cell,
					"required_channels": flower.required_channels,
				}
			)
		)
	return {
		"width": board.width,
		"height": board.height,
		"blocked": board.get_blocked_cells(),
		"allowed_tiles": board.get_allowed_tile_types(),
		"sources": sources,
		"flowers": flowers,
		"tiles": tiles,
		"unlocked": board.unlocked_tile_count(),
	}


func _codes(result: Variant) -> Array[int]:
	var codes: Array[int] = []
	for failure: Variant in result.failures:
		codes.append(failure.code)
	return codes


func _find_failure(result: Variant, code: int) -> Variant:
	for failure: Variant in result.failures:
		if failure.code == code:
			return failure
	return null


func _failure_summary(result: Variant) -> String:
	var parts: Array[String] = []
	for failure: Variant in result.failures:
		parts.append("%d:%s" % [failure.code, failure.message])
	return "%s | %s" % [result.passed, "; ".join(parts)]


func _error_summary(parse_result: Variant) -> String:
	var parts: Array[String] = []
	for error: Variant in parse_result.errors:
		parts.append("%d@%s:%s" % [error.code, error.path, error.message])
	return "; ".join(parts)


func _has_block_reason(simulation: Variant, reason: String) -> bool:
	for event: Variant in simulation.all_events():
		if event.type == Sim.EVENT_BLOCK and event.reason == reason:
			return true
	return false


func _has_event_type(simulation: Variant, event_type: String) -> bool:
	for event: Variant in simulation.all_events():
		if event.type == event_type:
			return true
	return false
