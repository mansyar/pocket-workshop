class_name CardValidator
extends RefCounted

## Deterministic Signal Garden card constraint validator (FR-6).
## Pure static checks over typed card and board definitions: no randomness, scene tree, I/O, or
## global state, and validation never mutates the supplied board.

enum FailureCode {
	INVALID_ARGUMENT,
	DIMENSION_MISMATCH,
	BLOCKED_CELL_MISMATCH,
	SOURCE_FIXTURE_MISMATCH,
	FLOWER_FIXTURE_MISMATCH,
	LOCKED_TILE_MISMATCH,
	DISALLOWED_TILE_TYPE,
	MAX_TILES_EXCEEDED,
	BLOOM_TARGET_NOT_BLOOMED,
	KEEP_CLOSED_BLOOMED,
}

const Sg := preload("res://games/signal_garden/core/sg_types.gd")

const REASON_MISSING: String = "missing"
const REASON_EXTRA: String = "extra"
const REASON_CHANGED: String = "changed"
const NO_CELL: Vector2i = Vector2i(-1, -1)


class ValidationFailure:
	extends RefCounted
	var code: int = FailureCode.INVALID_ARGUMENT
	var message: String = ""
	var fixture_id: String = ""
	var cell: Vector2i = Vector2i(-1, -1)
	var tile_type: int = Sg.NO_TILE_TYPE
	var reason: String = ""
	var expected: int = 0
	var actual: int = 0
	var expected_size: Vector2i = Vector2i.ZERO
	var actual_size: Vector2i = Vector2i.ZERO
	var tick: int = -1

	func _init(p_code: int = FailureCode.INVALID_ARGUMENT, p_message: String = "") -> void:
		code = p_code
		message = p_message

	func to_dictionary() -> Dictionary:
		return {
			"code": code,
			"message": message,
			"fixture_id": fixture_id,
			"cell": cell,
			"tile_type": tile_type,
			"reason": reason,
			"expected": expected,
			"actual": actual,
			"expected_size": expected_size,
			"actual_size": actual_size,
			"tick": tick,
		}


class ValidationResult:
	extends RefCounted
	var passed: bool = false
	var failures: Array[ValidationFailure] = []
	var simulation: SgSimulation.RunResult = null
	var unlocked_tile_count: int = 0
	var has_max_tiles: bool = false
	var max_tiles: int = 0

	func has_failure_code(code: int) -> bool:
		for failure: ValidationFailure in failures:
			if failure.code == code:
				return true
		return false

	func to_dictionary() -> Dictionary:
		var failure_dicts: Array = []
		for failure: ValidationFailure in failures:
			failure_dicts.append(failure.to_dictionary())
		var simulation_dict: Dictionary = {}
		if simulation != null:
			simulation_dict = simulation.to_dictionary()
		return {
			"passed": passed,
			"failures": failure_dicts,
			"simulation": simulation_dict,
			"unlocked_tile_count": unlocked_tile_count,
			"has_max_tiles": has_max_tiles,
			"max_tiles": max_tiles,
		}


static func validate(card: SgCardDefinition.CardDefinition, board: BoardState) -> ValidationResult:
	var result: ValidationResult = ValidationResult.new()
	if board != null:
		result.unlocked_tile_count = board.unlocked_tile_count()
	if card != null:
		result.has_max_tiles = card.has_max_tiles
		result.max_tiles = card.max_tiles
	if card == null:
		result.failures.append(_argument_failure("card is null"))
	if board == null:
		result.failures.append(_argument_failure("board is null"))
	if card == null or board == null:
		result.simulation = SgSimulation.run(board)
		return result
	_check_dimensions(card, board, result.failures)
	_check_blocked(card, board, result.failures)
	_check_sources(card, board, result.failures)
	_check_flowers_layout(card, board, result.failures)
	_check_locked_layout(card, board, result.failures)
	_check_allowed_tile_types(card, board, result.failures)
	_check_max_tiles(card, result, result.failures)
	result.simulation = SgSimulation.run(board, card.max_ticks)
	_check_bloom_targets(card, result.simulation, result.failures)
	_check_keep_closed(card, result.simulation, result.failures)
	result.passed = result.failures.is_empty()
	return result


static func _check_dimensions(
	card: SgCardDefinition.CardDefinition, board: BoardState, failures: Array[ValidationFailure]
) -> void:
	if board.width == card.width and board.height == card.height:
		return
	var failure: ValidationFailure = ValidationFailure.new(
		FailureCode.DIMENSION_MISMATCH,
		(
			"board dimensions %dx%d do not match card %dx%d"
			% [board.width, board.height, card.width, card.height]
		)
	)
	failure.expected_size = Vector2i(card.width, card.height)
	failure.actual_size = Vector2i(board.width, board.height)
	failures.append(failure)


static func _check_blocked(
	card: SgCardDefinition.CardDefinition, board: BoardState, failures: Array[ValidationFailure]
) -> void:
	var expected: Dictionary = {}
	for cell: Vector2i in card.blocked:
		expected[cell] = true
	var actual: Dictionary = {}
	for cell: Vector2i in board.get_blocked_cells():
		actual[cell] = true
	var cells: Array[Vector2i] = []
	for cell: Vector2i in expected.keys():
		cells.append(cell)
	for cell: Vector2i in actual.keys():
		if not expected.has(cell):
			cells.append(cell)
	cells.sort_custom(_cell_less_than)
	for cell: Vector2i in cells:
		var is_expected: bool = expected.has(cell)
		var is_actual: bool = actual.has(cell)
		if is_expected and is_actual:
			continue
		if is_expected:
			var missing: ValidationFailure = ValidationFailure.new(
				FailureCode.BLOCKED_CELL_MISMATCH, "board is missing blocked cell %s" % str(cell)
			)
			missing.reason = REASON_MISSING
			missing.cell = cell
			failures.append(missing)
		else:
			var extra: ValidationFailure = ValidationFailure.new(
				FailureCode.BLOCKED_CELL_MISMATCH, "board has extra blocked cell %s" % str(cell)
			)
			extra.reason = REASON_EXTRA
			extra.cell = cell
			failures.append(extra)


static func _check_sources(
	card: SgCardDefinition.CardDefinition, board: BoardState, failures: Array[ValidationFailure]
) -> void:
	var card_by_id: Dictionary = {}
	for source: SgCardDefinition.SourceDefinition in card.sources:
		card_by_id[source.id] = source
	var board_by_id: Dictionary = {}
	for source: SgTypes.SourceFixture in board.get_sources():
		board_by_id[source.id] = source
	for fixture_id: String in _sorted_union_keys(card_by_id, board_by_id):
		var expected: Variant = card_by_id.get(fixture_id, null)
		var actual: Variant = board_by_id.get(fixture_id, null)
		if expected == null:
			var extra: ValidationFailure = ValidationFailure.new(
				FailureCode.SOURCE_FIXTURE_MISMATCH,
				"board has extra source fixture '%s'" % fixture_id
			)
			extra.reason = REASON_EXTRA
			extra.fixture_id = fixture_id
			extra.cell = actual.cell
			failures.append(extra)
			continue
		if actual == null:
			var missing: ValidationFailure = ValidationFailure.new(
				FailureCode.SOURCE_FIXTURE_MISMATCH,
				"board is missing source fixture '%s'" % fixture_id
			)
			missing.reason = REASON_MISSING
			missing.fixture_id = fixture_id
			missing.cell = expected.cell
			failures.append(missing)
			continue
		if (
			expected.cell == actual.cell
			and expected.channel == actual.channel
			and _same_side_set(expected.sides, actual.sides)
		):
			continue
		var changed: ValidationFailure = (
			ValidationFailure
			. new(
				FailureCode.SOURCE_FIXTURE_MISMATCH,
				(
					"source fixture '%s' differs from card (card cell %s channel %d; board cell %s channel %d)"
					% [
						fixture_id,
						str(expected.cell),
						expected.channel,
						str(actual.cell),
						actual.channel
					]
				)
			)
		)
		changed.reason = REASON_CHANGED
		changed.fixture_id = fixture_id
		changed.cell = actual.cell
		failures.append(changed)


static func _check_flowers_layout(
	card: SgCardDefinition.CardDefinition, board: BoardState, failures: Array[ValidationFailure]
) -> void:
	var card_by_id: Dictionary = {}
	for flower: SgCardDefinition.FlowerDefinition in card.flowers:
		card_by_id[flower.id] = flower
	var board_by_id: Dictionary = {}
	for flower: SgTypes.FlowerFixture in board.get_flowers():
		board_by_id[flower.id] = flower
	for fixture_id: String in _sorted_union_keys(card_by_id, board_by_id):
		var expected: Variant = card_by_id.get(fixture_id, null)
		var actual: Variant = board_by_id.get(fixture_id, null)
		if expected == null:
			var extra: ValidationFailure = ValidationFailure.new(
				FailureCode.FLOWER_FIXTURE_MISMATCH,
				"board has extra flower fixture '%s'" % fixture_id
			)
			extra.reason = REASON_EXTRA
			extra.fixture_id = fixture_id
			extra.cell = actual.cell
			failures.append(extra)
			continue
		if actual == null:
			var missing: ValidationFailure = ValidationFailure.new(
				FailureCode.FLOWER_FIXTURE_MISMATCH,
				"board is missing flower fixture '%s'" % fixture_id
			)
			missing.reason = REASON_MISSING
			missing.fixture_id = fixture_id
			missing.cell = expected.cell
			failures.append(missing)
			continue
		if expected.cell == actual.cell and expected.required_channels == actual.required_channels:
			continue
		var changed: ValidationFailure = (
			ValidationFailure
			. new(
				FailureCode.FLOWER_FIXTURE_MISMATCH,
				(
					"flower fixture '%s' differs from card (card cell %s mask %d; board cell %s mask %d)"
					% [
						fixture_id,
						str(expected.cell),
						expected.required_channels,
						str(actual.cell),
						actual.required_channels,
					]
				)
			)
		)
		changed.reason = REASON_CHANGED
		changed.fixture_id = fixture_id
		changed.cell = actual.cell
		failures.append(changed)


static func _check_locked_layout(
	card: SgCardDefinition.CardDefinition, board: BoardState, failures: Array[ValidationFailure]
) -> void:
	var card_locked: Dictionary = {}
	for tile: SgCardDefinition.InitialTileDefinition in card.initial_tiles:
		if tile.locked:
			card_locked[tile.cell] = tile
	var board_locked: Dictionary = {}
	for cell: Vector2i in board.get_tile_cells():
		var tile: SgTypes.TileState = board.get_tile(cell)
		if tile != null and tile.locked:
			board_locked[cell] = tile
	var cells: Array[Vector2i] = []
	for cell: Vector2i in card_locked.keys():
		cells.append(cell)
	for cell: Vector2i in board_locked.keys():
		if not card_locked.has(cell):
			cells.append(cell)
	cells.sort_custom(_cell_less_than)
	for cell: Vector2i in cells:
		var expected: Variant = card_locked.get(cell, null)
		var actual: Variant = board_locked.get(cell, null)
		if expected != null and actual != null:
			if _locked_tile_matches_initial(expected, actual):
				continue
			var changed: ValidationFailure = ValidationFailure.new(
				FailureCode.LOCKED_TILE_MISMATCH,
				"locked tile at %s differs from the card" % str(cell)
			)
			changed.reason = REASON_CHANGED
			changed.cell = cell
			changed.tile_type = actual.tile_type
			failures.append(changed)
			continue
		if expected != null:
			var board_tile: Variant = board.get_tile(cell)
			var missing: ValidationFailure
			if board_tile == null:
				missing = ValidationFailure.new(
					FailureCode.LOCKED_TILE_MISMATCH,
					"locked tile at %s is missing from the board" % str(cell)
				)
				missing.reason = REASON_MISSING
				missing.tile_type = expected.tile_type
			else:
				missing = ValidationFailure.new(
					FailureCode.LOCKED_TILE_MISMATCH,
					"tile at %s must be locked like the card" % str(cell)
				)
				missing.reason = REASON_CHANGED
				missing.tile_type = board_tile.tile_type
			missing.cell = cell
			failures.append(missing)
			continue
		var extra: ValidationFailure = ValidationFailure.new(
			FailureCode.LOCKED_TILE_MISMATCH, "board has extra locked tile at %s" % str(cell)
		)
		extra.reason = REASON_EXTRA
		extra.cell = cell
		extra.tile_type = actual.tile_type
		failures.append(extra)


static func _check_allowed_tile_types(
	card: SgCardDefinition.CardDefinition, board: BoardState, failures: Array[ValidationFailure]
) -> void:
	var allowed: Dictionary = {}
	for tile_type: int in card.allowed_tiles:
		allowed[tile_type] = true
	for cell: Vector2i in board.get_tile_cells():
		var tile: SgTypes.TileState = board.get_tile(cell)
		if tile == null or allowed.has(tile.tile_type):
			continue
		var failure: ValidationFailure = ValidationFailure.new(
			FailureCode.DISALLOWED_TILE_TYPE,
			"tile type %d at %s is not allowed" % [tile.tile_type, str(cell)]
		)
		failure.cell = cell
		failure.tile_type = tile.tile_type
		failures.append(failure)


static func _check_max_tiles(
	card: SgCardDefinition.CardDefinition,
	result: ValidationResult,
	failures: Array[ValidationFailure]
) -> void:
	if not card.has_max_tiles:
		return
	if result.unlocked_tile_count <= card.max_tiles:
		return
	var failure: ValidationFailure = ValidationFailure.new(
		FailureCode.MAX_TILES_EXCEEDED,
		"unlocked tile count %d exceeds max_tiles %d" % [result.unlocked_tile_count, card.max_tiles]
	)
	failure.expected = card.max_tiles
	failure.actual = result.unlocked_tile_count
	failures.append(failure)


static func _check_bloom_targets(
	card: SgCardDefinition.CardDefinition,
	simulation: SgSimulation.RunResult,
	failures: Array[ValidationFailure]
) -> void:
	for flower_id: String in card.bloom_targets:
		var state: SgSimulation.FlowerRunState = simulation.get_flower_state(flower_id)
		if state != null and state.bloomed:
			continue
		var failure: ValidationFailure = ValidationFailure.new(
			FailureCode.BLOOM_TARGET_NOT_BLOOMED, "bloom target '%s' did not bloom" % flower_id
		)
		failure.fixture_id = flower_id
		if state != null:
			failure.cell = state.cell
		failures.append(failure)


static func _check_keep_closed(
	card: SgCardDefinition.CardDefinition,
	simulation: SgSimulation.RunResult,
	failures: Array[ValidationFailure]
) -> void:
	for flower_id: String in card.keep_closed:
		var state: SgSimulation.FlowerRunState = simulation.get_flower_state(flower_id)
		if state == null or not state.bloomed:
			continue
		var failure: ValidationFailure = ValidationFailure.new(
			FailureCode.KEEP_CLOSED_BLOOMED,
			"keep-closed flower '%s' bloomed at tick %d" % [flower_id, state.bloom_tick]
		)
		failure.fixture_id = flower_id
		failure.cell = state.cell
		failure.tick = state.bloom_tick
		failures.append(failure)


static func _argument_failure(message: String) -> ValidationFailure:
	return ValidationFailure.new(FailureCode.INVALID_ARGUMENT, message)


static func _locked_tile_matches_initial(
	expected: SgCardDefinition.InitialTileDefinition, actual: SgTypes.TileState
) -> bool:
	return (
		actual.locked
		and actual.tile_type == expected.tile_type
		and actual.rotation == expected.rotation
		and actual.valve_open == expected.valve_open
		and actual.filter_channel == expected.filter_channel
	)


static func _same_side_set(first: Array[int], second: Array[int]) -> bool:
	var first_set: Dictionary = {}
	for side: int in first:
		first_set[side] = true
	var second_set: Dictionary = {}
	for side: int in second:
		second_set[side] = true
	if first_set.size() != second_set.size():
		return false
	for side: int in first_set.keys():
		if not second_set.has(side):
			return false
	return true


static func _sorted_union_keys(first: Dictionary, second: Dictionary) -> Array[String]:
	var seen: Dictionary = {}
	for key: Variant in first.keys():
		seen[str(key)] = true
	for key: Variant in second.keys():
		seen[str(key)] = true
	var keys: Array[String] = []
	for key: Variant in seen.keys():
		keys.append(str(key))
	keys.sort()
	return keys


static func _cell_less_than(a: Vector2i, b: Vector2i) -> bool:
	if a.y != b.y:
		return a.y < b.y
	return a.x < b.x
