extends GdToolsTest

## Content and solvability checks for the four Signal Garden dev cards.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")

const CARD_DIR: String = "res://games/signal_garden/data/cards"
const EXPECTED_FILES: Array[String] = [
	"dev_01_first_sprout.json",
	"dev_02_rainbow_mix.json",
	"dev_03_quiet_companion.json",
	"dev_04_endless_loop.json",
]
const SG_TRANSLATION_PATH: String = "res://common/i18n/sg_strings.en.translation"
const SG_TRANSLATION_SOURCE_PATH: String = "res://common/i18n/sg_strings.csv"
const BOOT_TRANSLATION_PATH: String = "res://common/i18n/boot_strings.en.translation"
const BANNED_COPY_WORDS: Array[String] = ["wrong", "error", "fail"]


func test_exactly_four_dev_cards_exist_in_deterministic_order() -> void:
	var discovered: Array[String] = SgPlayControllerScript.discover_dev_card_paths()
	var expected: Array[String] = []
	for file_name: String in EXPECTED_FILES:
		expected.append(CARD_DIR.path_join(file_name))
	assert_eq(discovered, expected)
	var controller: SgPlayController = SgPlayControllerScript.new()
	assert_eq(controller.card_count(), 4)
	assert_eq(controller.current_card_index(), 0)
	assert_false(controller.has_load_errors())
	assert_null(controller.active_load_error())
	assert_eq(controller.load_errors().size(), 0)
	for index: int in range(4):
		assert_eq(controller.card_path_at(index), expected[index])


func test_all_dev_cards_parse_with_schema_v1_and_valid_boards() -> void:
	for file_name: String in EXPECTED_FILES:
		var path: String = CARD_DIR.path_join(file_name)
		var parsed: SgCardDefinition.ParseResult = SgCardDefinition.load_file(path)
		assert_true(parsed.is_ok(), path)
		assert_eq(_first_error_summary(parsed), "", path)
		var card: SgCardDefinition.CardDefinition = parsed.card
		assert_not_null(card)
		assert_eq(card.schema_version, 1)
		assert_string_contains(card.id, "dev_")
		assert_string_contains(card.postcard_id, "postcard_dev_")
		assert_between(card.width, 1, 7)
		assert_between(card.height, 1, 7)
		assert_false(card.title_key.is_empty())
		assert_false(card.goal_key.is_empty())
		assert_false(card.hint.text_key.is_empty())
		assert_true(SgPlayControllerScript.KNOWN_HINT_ICONS.has(card.hint.icon))
		assert_between(card.max_ticks, 1, 64)
		var creation: BoardState.CreationResult = card.create_board()
		assert_true(creation.error.is_ok())
		assert_not_null(creation.board)
		assert_eq(creation.board.width, card.width)
		assert_eq(creation.board.height, card.height)


func test_dev_cards_cover_all_tile_types_channels_and_constraints() -> void:
	var allowed_union: Dictionary = {}
	var initial_union: Dictionary = {}
	var source_channels: int = 0
	var flower_channels: int = 0
	var has_keep_closed: bool = false
	var has_max_tiles: bool = false
	var controller: SgPlayController = SgPlayControllerScript.new()
	for index: int in range(controller.card_count()):
		var card: SgCardDefinition.CardDefinition = controller.card_at(index)
		for tile_type: int in card.allowed_tiles:
			allowed_union[tile_type] = true
		for tile: SgCardDefinition.InitialTileDefinition in card.initial_tiles:
			initial_union[tile.tile_type] = true
		for source: SgCardDefinition.SourceDefinition in card.sources:
			source_channels |= source.channel
		for flower: SgCardDefinition.FlowerDefinition in card.flowers:
			flower_channels |= flower.required_channels
		if not card.keep_closed.is_empty():
			has_keep_closed = true
		if card.has_max_tiles:
			has_max_tiles = true
	for tile_type: int in Sg.all_tile_types():
		assert_true(allowed_union.has(tile_type), "allowed missing %d" % tile_type)
		assert_true(initial_union.has(tile_type), "initial missing %d" % tile_type)
	assert_true(Sg.has_channel(source_channels, Sg.CHANNEL_WATER))
	assert_true(Sg.has_channel(source_channels, Sg.CHANNEL_LIGHT))
	assert_eq(flower_channels & Sg.CHANNEL_ALL, Sg.CHANNEL_ALL)
	assert_true(has_keep_closed)
	assert_true(has_max_tiles)


func test_dev_cards_reference_translation_keys_in_sg_strings() -> void:
	var translation: Translation = load(SG_TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	assert_eq(translation.locale, "en")
	var csv_keys: Dictionary = _read_csv_keys(SG_TRANSLATION_SOURCE_PATH)
	var translations: PackedStringArray = ProjectSettings.get_setting(
		"internationalization/locale/translations"
	)
	assert_true(translations.has(SG_TRANSLATION_PATH))
	assert_true(translations.has(BOOT_TRANSLATION_PATH))
	var controller: SgPlayController = SgPlayControllerScript.new()
	for index: int in range(controller.card_count()):
		var card: SgCardDefinition.CardDefinition = controller.card_at(index)
		for key: String in [card.title_key, card.goal_key, card.hint.text_key]:
			assert_true(csv_keys.has(key), key)
			assert_false(str(translation.get_message(key)).is_empty(), key)
	for key: String in csv_keys.keys():
		assert_false(str(translation.get_message(key)).is_empty(), key)
	for line: String in FileAccess.get_file_as_string(SG_TRANSLATION_SOURCE_PATH).split("\n"):
		if line.is_empty() or line.begins_with("keys,"):
			continue
		var parts: PackedStringArray = line.split(",", true, 1)
		if parts.size() < 2:
			continue
		var value_lower: String = parts[1].to_lower()
		for banned: String in BANNED_COPY_WORDS:
			assert_false(value_lower.contains(banned), "%s: %s" % [parts[0], parts[1]])


func test_every_dev_card_has_a_verified_solution() -> void:
	var controller: SgPlayController = SgPlayControllerScript.new()
	# Card 1: open the closed valve on the path.
	var card_one: SgCardDefinition.CardDefinition = controller.card_at(0)
	var board_one: BoardState = card_one.create_board().board
	assert_false(CardValidator.validate(card_one, board_one).passed)
	assert_true(board_one.toggle_valve(Vector2i(2, 1)).is_ok())
	_assert_passes(card_one, board_one, "flower_bloom", "dev_01")
	# Card 2: switch the filter to light, turn the corner elbow, open the valve.
	var card_two: SgCardDefinition.CardDefinition = controller.card_at(1)
	var board_two: BoardState = card_two.create_board().board
	assert_true(board_two.set_filter_channel(Vector2i(2, 0), Sg.CHANNEL_LIGHT).is_ok())
	assert_true(board_two.rotate_tile(Vector2i(4, 0)).is_ok())
	assert_true(board_two.rotate_tile(Vector2i(4, 0)).is_ok())
	assert_true(board_two.toggle_valve(Vector2i(3, 1)).is_ok())
	var result_two: CardValidator.ValidationResult = _assert_passes(
		card_two, board_two, "flower_rainbow", "dev_02"
	)
	assert_true(result_two.simulation.get_flower_state("flower_rainbow").bloomed)
	# Card 3: turn the lower elbow twice and add a straight tile below the gate.
	var card_three: SgCardDefinition.CardDefinition = controller.card_at(2)
	var board_three: BoardState = card_three.create_board().board
	assert_true(board_three.rotate_tile(Vector2i(4, 1)).is_ok())
	assert_true(board_three.rotate_tile(Vector2i(4, 1)).is_ok())
	assert_true(board_three.place_tile(Vector2i(3, 2), Sg.TileType.STRAIGHT, 0).is_ok())
	var result_three: CardValidator.ValidationResult = _assert_passes(
		card_three, board_three, "flower_bloom", "dev_03"
	)
	assert_false(result_three.simulation.get_flower_state("flower_sleepy").bloomed)
	assert_eq(result_three.unlocked_tile_count, card_three.max_tiles)
	# Card 4: orient the loop pieces so the signal circles to max_ticks.
	var card_four: SgCardDefinition.CardDefinition = controller.card_at(3)
	var board_four: BoardState = card_four.create_board().board
	assert_true(board_four.rotate_tile(Vector2i(1, 1)).is_ok())
	assert_true(board_four.rotate_tile(Vector2i(2, 1)).is_ok())
	assert_true(board_four.rotate_tile(Vector2i(3, 1)).is_ok())
	assert_true(board_four.rotate_tile(Vector2i(3, 1)).is_ok())
	for _turn: int in range(3):
		assert_true(board_four.rotate_tile(Vector2i(3, 2)).is_ok())
	var result_four: CardValidator.ValidationResult = _assert_passes(
		card_four, board_four, "flower_bloom", "dev_04"
	)
	assert_eq(result_four.simulation.stop_reason, SgSimulation.STOP_MAX_TICKS)
	assert_eq(result_four.simulation.ticks_run, card_four.max_ticks)


func _assert_passes(
	card: SgCardDefinition.CardDefinition, board: BoardState, bloom_id: String, label: String
) -> CardValidator.ValidationResult:
	var result: CardValidator.ValidationResult = CardValidator.validate(card, board)
	var failure_summary: String = ""
	for failure: CardValidator.ValidationFailure in result.failures:
		failure_summary += " [%s %s]" % [failure.code, failure.message]
	assert_true(result.passed, "%s: %s" % [label, failure_summary])
	assert_true(result.simulation.get_flower_state(bloom_id).bloomed, label)
	assert_not_null(result.simulation)
	return result


func _first_error_summary(parsed: SgCardDefinition.ParseResult) -> String:
	for error: SgCardDefinition.CardError in parsed.errors:
		return "%d:%s:%s" % [error.code, error.path, error.message]
	return ""


func _read_csv_keys(path: String) -> Dictionary:
	var keys: Dictionary = {}
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	for line: String in lines:
		if line.is_empty() or line.begins_with("keys,"):
			continue
		var parts: PackedStringArray = line.split(",", true, 1)
		if parts.size() >= 1:
			keys[parts[0]] = true
	return keys
