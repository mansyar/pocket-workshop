extends GdToolsTest

## Content contract checks for the 20 Signal Garden cards, copy, and postcards.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const PostcardCore := preload("res://games/signal_garden/core/postcard_definition.gd")

const CARD_DIR: String = "res://games/signal_garden/data/cards"
const POSTCARD_DIR: String = "res://games/signal_garden/data/postcards"
const SG_TRANSLATION_PATH: String = "res://common/i18n/sg_strings.en.translation"
const SG_TRANSLATION_SOURCE_PATH: String = "res://common/i18n/sg_strings.csv"
const BANNED_COPY_WORDS: Array[String] = ["wrong", "error", "fail"]
const JARGON_TERMS: Array[String] = ["boolean", "logic gate", "state machine", "tick rate"]
const IMPERATIVE_STARTS: Array[String] = [
	"Place",
	"Turn",
	"Open",
	"Guide",
	"Split",
	"Bring",
	"Switch",
	"Cross",
	"Line",
	"Let",
	"Use",
	"Time",
	"Bloom",
	"Send",
]
const EXPECTED_STEMS: Array[String] = [
	"card_01_first_sprout",
	"card_02_little_turn",
	"card_03_open_valve",
	"card_04_sunbeam_path",
	"card_05_share_the_water",
	"card_06_sun_and_rain",
	"card_07_pick_a_channel",
	"card_08_short_rest",
	"card_09_overpass",
	"card_10_gate_and_key",
	"card_11_just_in_time",
	"card_12_quiet_companion",
	"card_13_sorted_stream",
	"card_14_tidy_trail",
	"card_15_color_guard",
	"card_16_round_and_round",
	"card_17_double_duty",
	"card_18_crossed_wires",
	"card_19_clockwork_garden",
	"card_20_grand_bloom",
]
const EXPECTED_TITLES: Array[String] = [
	"First sprout",
	"Little turn",
	"Open valve",
	"Sunbeam path",
	"Share the water",
	"Sun and rain",
	"Pick a channel",
	"Short rest",
	"Overpass",
	"Gate and key",
	"Just in time",
	"Quiet companion",
	"Sorted stream",
	"Tidy trail",
	"Color guard",
	"Round and round",
	"Double duty",
	"Crossed wires",
	"Clockwork garden",
	"Grand bloom",
]
const SOLUTIONS: Array = [
	[
		{"op": "place", "x": 2, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 2, "y": 1, "n": 1}
	],
	[{"op": "rotate", "x": 1, "y": 0, "n": 2}],
	[{"op": "valve", "x": 2, "y": 1}],
	[{"op": "rotate", "x": 2, "y": 0, "n": 2}],
	[{"op": "rotate", "x": 2, "y": 1, "n": 2}],
	[
		{"op": "place", "x": 3, "y": 0, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 3, "y": 0, "n": 1},
		{"op": "rotate", "x": 4, "y": 0, "n": 2},
		{"op": "place", "x": 2, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 2, "y": 1, "n": 1},
		{"op": "place", "x": 3, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 3, "y": 1, "n": 1}
	],
	[{"op": "filter", "x": 2, "y": 0, "channel": "light"}],
	[{"op": "rotate", "x": 2, "y": 0, "n": 1}],
	[{"op": "rotate", "x": 2, "y": 1, "n": 2}],
	[{"op": "rotate", "x": 2, "y": 1, "n": 3}],
	[{"op": "rotate", "x": 2, "y": 1, "n": 1}],
	[
		{"op": "place", "x": 2, "y": 2, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 2, "y": 2, "n": 1},
		{"op": "place", "x": 3, "y": 2, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 3, "y": 2, "n": 1}
	],
	[
		{"op": "filter", "x": 2, "y": 0, "channel": "light"},
		{"op": "place", "x": 2, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 2, "y": 1, "n": 1},
		{"op": "place", "x": 3, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 3, "y": 1, "n": 1}
	],
	[
		{"op": "rotate", "x": 2, "y": 1, "n": 2},
		{"op": "place", "x": 2, "y": 2, "type": "straight", "rot": 0},
		{"op": "place", "x": 2, "y": 3, "type": "elbow", "rot": 0},
		{"op": "place", "x": 3, "y": 3, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 3, "y": 3, "n": 1}
	],
	[
		{"op": "filter", "x": 2, "y": 0, "channel": "water"},
		{"op": "place", "x": 2, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 2, "y": 1, "n": 1},
		{"op": "place", "x": 3, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 3, "y": 1, "n": 1}
	],
	[
		{"op": "rotate", "x": 1, "y": 1, "n": 1},
		{"op": "rotate", "x": 2, "y": 1, "n": 1},
		{"op": "rotate", "x": 3, "y": 1, "n": 2},
		{"op": "rotate", "x": 3, "y": 2, "n": 3}
	],
	[{"op": "rotate", "x": 2, "y": 1, "n": 2}],
	[
		{"op": "filter", "x": 2, "y": 1, "channel": "light"},
		{"op": "rotate", "x": 4, "y": 2, "n": 2}
	],
	[
		{"op": "rotate", "x": 4, "y": 3, "n": 1},
		{"op": "place", "x": 3, "y": 1, "type": "straight", "rot": 0},
		{"op": "rotate", "x": 3, "y": 1, "n": 1}
	],
	[
		{"op": "valve", "x": 2, "y": 2},
		{"op": "rotate", "x": 3, "y": 2, "n": 2},
		{"op": "rotate", "x": 4, "y": 2, "n": 1},
		{"op": "filter", "x": 2, "y": 0, "channel": "light"}
	],
]


func test_exactly_twenty_cards_exist_in_order_and_load() -> void:
	var discovered: Array[String] = SgPlayControllerScript.discover_card_paths()
	assert_eq(discovered.size(), 20)
	var expected: Array[String] = []
	for stem: String in EXPECTED_STEMS:
		expected.append(CARD_DIR.path_join(stem + ".json"))
	assert_eq(discovered, expected)
	var files: Array[String] = _json_files(CARD_DIR)
	assert_eq(files.size(), 20)
	for file_name: String in files:
		assert_false(file_name.to_lower().contains("dev_"), file_name)
	var controller: SgPlayController = SgPlayControllerScript.new()
	assert_eq(controller.card_count(), 20)
	assert_false(controller.has_load_errors())
	assert_eq(controller.load_errors().size(), 0)
	for index: int in range(20):
		assert_eq(controller.card_path_at(index), expected[index])


func test_cards_parse_with_schema_v1_and_create_boards() -> void:
	for index: int in range(20):
		var stem: String = EXPECTED_STEMS[index]
		var path: String = CARD_DIR.path_join(stem + ".json")
		var parsed: SgCardDefinition.ParseResult = SgCardDefinition.load_file(path)
		assert_true(parsed.is_ok(), "%s: %s" % [stem, _first_error_summary(parsed)])
		var card: SgCardDefinition.CardDefinition = parsed.card
		assert_not_null(card)
		assert_eq(card.schema_version, 1, stem)
		assert_eq(card.id, stem, stem)
		assert_eq(card.title_key, "CARD_%02d_TITLE" % (index + 1), stem)
		assert_eq(card.goal_key, "CARD_%02d_GOAL" % (index + 1), stem)
		assert_eq(card.hint.text_key, "CARD_%02d_HINT" % (index + 1), stem)
		assert_true(
			SgPlayControllerScript.KNOWN_HINT_ICONS.has(card.hint.icon),
			"%s: %s" % [stem, card.hint.icon]
		)
		assert_eq(card.postcard_id, "postcard_" + stem.substr(5), stem)
		assert_between(card.width, 1, 7, stem)
		assert_between(card.height, 1, 7, stem)
		_assert_size_ramp(index, card)
		assert_between(card.max_ticks, 1, 64, stem)
		assert_true(card.initial_tiles.size() >= 1, "%s needs initial tiles" % stem)
		var creation: BoardState.CreationResult = card.create_board()
		assert_true(creation.error.is_ok(), stem)
		assert_not_null(creation.board, stem)
		assert_eq(creation.board.width, card.width, stem)
		assert_eq(creation.board.height, card.height, stem)


func test_progression_baseline_and_tile_introductions() -> void:
	var translation: Translation = load(SG_TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	var intro: Dictionary = {
		Sg.TileType.STRAIGHT: 1,
		Sg.TileType.ELBOW: 2,
		Sg.TileType.VALVE: 3,
		Sg.TileType.SPLITTER: 5,
		Sg.TileType.FILTER: 7,
		Sg.TileType.DELAY: 8,
		Sg.TileType.BRIDGE: 9,
		Sg.TileType.GATE: 10,
	}
	var allowed_union: Dictionary = {}
	var initial_union: Dictionary = {}
	var source_channels: int = 0
	var target_channels: int = 0
	var titles: Dictionary = {}
	for index: int in range(20):
		var card: SgCardDefinition.CardDefinition = _load_card(index)
		var card_number: int = index + 1
		var title: String = str(translation.get_message(card.title_key))
		assert_eq(title, EXPECTED_TITLES[index], card.id)
		assert_false(titles.has(title), "duplicate title %s" % title)
		titles[title] = true
		for tile_type: int in card.allowed_tiles:
			allowed_union[tile_type] = true
			assert_true(
				intro[tile_type] <= card_number, "%s allowed early tile %d" % [card.id, tile_type]
			)
		for initial: SgCardDefinition.InitialTileDefinition in card.initial_tiles:
			initial_union[initial.tile_type] = true
			assert_true(
				intro[initial.tile_type] <= card_number,
				"%s initial early tile %d" % [card.id, initial.tile_type]
			)
		for source: SgCardDefinition.SourceDefinition in card.sources:
			source_channels |= source.channel
			if source.channel == Sg.CHANNEL_LIGHT:
				assert_true(card_number >= 4, "%s light source too early" % card.id)
		var flush_mask: int = 0
		for flower: SgCardDefinition.FlowerDefinition in card.flowers:
			assert_true(flower.required_channels & Sg.CHANNEL_LIGHT == 0 or card_number >= 4)
			flush_mask |= flower.required_channels
		for target: String in card.bloom_targets:
			var target_flower: SgCardDefinition.FlowerDefinition = _flower(card, target)
			assert_not_null(target_flower, "%s missing target %s" % [card.id, target])
			target_channels |= target_flower.required_channels
		_assert_focus(card_number, card, target_channels)
	for tile_type: int in Sg.all_tile_types():
		assert_true(allowed_union.has(tile_type), "allowed missing %d" % tile_type)
		assert_true(initial_union.has(tile_type), "initial missing %d" % tile_type)
	assert_true(Sg.has_channel(source_channels, Sg.CHANNEL_WATER))
	assert_true(Sg.has_channel(source_channels, Sg.CHANNEL_LIGHT))
	var water_only: bool = false
	var light_only: bool = false
	var both: bool = false
	for index: int in range(20):
		var card: SgCardDefinition.CardDefinition = _load_card(index)
		for flower: SgCardDefinition.FlowerDefinition in card.flowers:
			if flower.required_channels == Sg.CHANNEL_WATER:
				water_only = true
			elif flower.required_channels == Sg.CHANNEL_LIGHT:
				light_only = true
			elif flower.required_channels == Sg.CHANNEL_ALL:
				both = true
	assert_true(water_only)
	assert_true(light_only)
	assert_true(both)
	for index: int in [11, 14, 16, 19]:
		var card_with_keep: SgCardDefinition.CardDefinition = _load_card(index)
		assert_false(card_with_keep.keep_closed.is_empty(), card_with_keep.id)
	for index: int in [13, 18]:
		var card_with_tiles: SgCardDefinition.CardDefinition = _load_card(index)
		assert_true(card_with_tiles.has_max_tiles, card_with_tiles.id)
		assert_true(card_with_tiles.max_tiles >= 2, card_with_tiles.id)


func test_every_card_starts_unsolved_and_has_a_verified_solution() -> void:
	for index: int in range(20):
		var card: SgCardDefinition.CardDefinition = _load_card(index)
		var board: BoardState = card.create_board().board
		var start_result: CardValidator.ValidationResult = CardValidator.validate(card, board)
		assert_false(start_result.passed, "%s start should fail" % card.id)
		var edit_count: int = _apply_solution(card, board, SOLUTIONS[index])
		assert_true(edit_count >= 1, card.id)
		var result: CardValidator.ValidationResult = CardValidator.validate(card, board)
		assert_true(result.passed, "%s failed: %s" % [card.id, _failure_summary(result)])
		for target: String in card.bloom_targets:
			assert_true(result.simulation.get_flower_state(target).bloomed, card.id)
		for closed: String in card.keep_closed:
			assert_false(result.simulation.get_flower_state(closed).bloomed, card.id)
		if card.has_max_tiles:
			assert_true(result.unlocked_tile_count <= card.max_tiles, card.id)
		if index == 15:
			assert_eq(result.simulation.stop_reason, SgSimulation.STOP_MAX_TICKS, card.id)
			assert_eq(result.simulation.ticks_run, card.max_ticks, card.id)
		else:
			assert_eq(result.simulation.stop_reason, SgSimulation.STOP_QUIESCENT, card.id)
			assert_true(result.simulation.ticks_run <= card.max_ticks, card.id)


func test_copy_keys_translation_and_readability_rules() -> void:
	var translation: Translation = load(SG_TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	assert_eq(translation.locale, "en")
	var translations: PackedStringArray = ProjectSettings.get_setting(
		"internationalization/locale/translations"
	)
	assert_true(translations.has(SG_TRANSLATION_PATH))
	var csv_keys: Dictionary = _read_csv_keys(SG_TRANSLATION_SOURCE_PATH)
	assert_false(csv_keys.has("CARD_DEV_01_TITLE"))
	var raw_csv: String = FileAccess.get_file_as_string(SG_TRANSLATION_SOURCE_PATH)
	for line: String in raw_csv.split("\n"):
		if line.is_empty():
			continue
		assert_false(line.contains("\r"), line)
		var parts: PackedStringArray = line.split(",", true, 1)
		assert_eq(parts.size(), 2, line)
		assert_false(parts[0].begins_with("CARD_DEV"), parts[0])
		if parts[0] == "keys":
			assert_eq(parts[1], "en")
			continue
		var value: String = parts[1]
		if value.begins_with('"'):
			assert_true(value.ends_with('"'), parts[0])
			value = value.substr(1, value.length() - 2)
		assert_false(value.contains('"'), parts[0])
		assert_false(value.is_empty(), parts[0])
		assert_false(value.contains("!"), parts[0])
		var lowered: String = value.to_lower()
		for banned: String in BANNED_COPY_WORDS:
			assert_false(lowered.contains(banned), "%s: %s" % [parts[0], value])
		for jargon: String in JARGON_TERMS:
			assert_false(lowered.contains(jargon), "%s: %s" % [parts[0], value])
	for index: int in range(20):
		var card: SgCardDefinition.CardDefinition = _load_card(index)
		var nn: int = index + 1
		for key: String in [
			card.title_key,
			card.goal_key,
			card.hint.text_key,
			"POSTCARD_%02d_TITLE" % nn,
			"POSTCARD_%02d_BIG_IDEA" % nn
		]:
			assert_true(csv_keys.has(key), key)
			assert_false(str(translation.get_message(key)).is_empty(), key)
		var title: String = str(translation.get_message(card.title_key))
		_assert_title(title, card.title_key)
		assert_eq(str(translation.get_message("POSTCARD_%02d_TITLE" % nn)), title)
		var goal: String = str(translation.get_message(card.goal_key))
		_assert_goal(goal, card.goal_key)
		var hint: String = str(translation.get_message(card.hint.text_key))
		_assert_hint(hint, card.hint.text_key)
		assert_true(SgPlayControllerScript.KNOWN_HINT_ICONS.has(card.hint.icon), card.id)
		var big_idea: String = str(translation.get_message("POSTCARD_%02d_BIG_IDEA" % nn))
		_assert_big_idea(big_idea, "POSTCARD_%02d_BIG_IDEA" % nn)
	for key: String in csv_keys.keys():
		assert_false(str(translation.get_message(key)).is_empty(), key)


func test_postcards_link_one_to_one_with_cards() -> void:
	var files: Array[String] = _json_files(POSTCARD_DIR)
	assert_eq(files.size(), 20)
	var cards_by_postcard: Dictionary = {}
	var card_titles: Dictionary = {}
	var translation: Translation = load(SG_TRANSLATION_PATH) as Translation
	var expected_files: Array[String] = []
	for index: int in range(20):
		var card: SgCardDefinition.CardDefinition = _load_card(index)
		expected_files.append(card.postcard_id + ".json")
		assert_false(cards_by_postcard.has(card.postcard_id), card.postcard_id)
		cards_by_postcard[card.postcard_id] = card
		card_titles[card.id] = str(translation.get_message(card.title_key))
	assert_eq(files, expected_files)
	var seen_ids: Dictionary = {}
	var seen_titles: Dictionary = {}
	var seen_big_ideas: Dictionary = {}
	var seen_art_keys: Dictionary = {}
	var art_regex: RegEx = RegEx.new()
	assert_eq(art_regex.compile("^[a-z0-9_]+$"), OK)
	for file_name: String in files:
		var path: String = POSTCARD_DIR.path_join(file_name)
		var raw: String = FileAccess.get_file_as_string(path)
		assert_false(raw.to_lower().contains("dev_"), file_name)
		var data: Variant = JSON.parse_string(raw)
		assert_true(data is Dictionary, file_name)
		var keys: Array = (data as Dictionary).keys()
		assert_eq(keys.size(), 5, file_name)
		for expected_key: String in [
			"schema_version", "id", "title_key", "big_idea_key", "art_key"
		]:
			assert_true(keys.has(expected_key), "%s: %s" % [file_name, expected_key])
		var parsed: SgPostcardDefinition.ParseResult = PostcardCore.load_file(path)
		assert_true(parsed.is_ok(), "%s: %s" % [file_name, _postcard_error_summary(parsed)])
		var postcard: SgPostcardDefinition.PostcardDefinition = parsed.postcard
		assert_not_null(postcard, file_name)
		var stem: String = file_name.get_basename()
		assert_eq(postcard.schema_version, 1)
		assert_eq(postcard.id, stem)
		assert_true(cards_by_postcard.has(postcard.id), "orphan %s" % postcard.id)
		assert_false(seen_ids.has(postcard.id), "duplicate %s" % postcard.id)
		seen_ids[postcard.id] = true
		var card: SgCardDefinition.CardDefinition = cards_by_postcard[postcard.id]
		var matches: int = 0
		for index: int in range(20):
			if _load_card(index).postcard_id == postcard.id:
				matches += 1
		assert_eq(matches, 1, postcard.id)
		assert_eq(postcard.title_key, card.title_key.replace("CARD_", "POSTCARD_"))
		assert_eq(
			postcard.big_idea_key,
			card.title_key.replace("CARD_", "POSTCARD_").replace("_TITLE", "_BIG_IDEA")
		)
		var postcard_title: String = str(translation.get_message(postcard.title_key))
		var big_idea: String = str(translation.get_message(postcard.big_idea_key))
		assert_eq(postcard_title, card_titles[card.id])
		assert_false(seen_titles.has(postcard_title), "duplicate title %s" % postcard_title)
		seen_titles[postcard_title] = true
		assert_false(seen_big_ideas.has(big_idea), "duplicate big idea %s" % big_idea)
		seen_big_ideas[big_idea] = true
		assert_false(postcard.art_key.is_empty(), postcard.id)
		assert_not_null(art_regex.search(postcard.art_key), postcard.art_key)
		assert_false(seen_art_keys.has(postcard.art_key), "duplicate art %s" % postcard.art_key)
		seen_art_keys[postcard.art_key] = true
	for card_stem: String in EXPECTED_STEMS:
		var stem_idx: int = EXPECTED_STEMS.find(card_stem)
		var card: SgCardDefinition.CardDefinition = _load_card(stem_idx)
		assert_true(seen_ids.has(card.postcard_id), card.postcard_id)
		assert_eq(_json_files(CARD_DIR).size(), 20)


func _load_card(index: int) -> SgCardDefinition.CardDefinition:
	var path: String = CARD_DIR.path_join(EXPECTED_STEMS[index] + ".json")
	var parsed: SgCardDefinition.ParseResult = SgCardDefinition.load_file(path)
	assert_true(parsed.is_ok(), "%s: %s" % [EXPECTED_STEMS[index], _first_error_summary(parsed)])
	return parsed.card


func _assert_size_ramp(index: int, card: SgCardDefinition.CardDefinition) -> void:
	if index <= 3:
		assert_true(card.width <= 4 and card.height <= 4, card.id)
	elif index <= 16:
		assert_true(card.width <= 6 and card.height <= 5, card.id)
	else:
		assert_true(card.width <= 7 and card.height <= 7, card.id)


func _assert_focus(index: int, card: SgCardDefinition.CardDefinition, _mask: int) -> void:
	match index:
		1:
			assert_true(card.allowed_tiles.has(Sg.TileType.STRAIGHT), card.id)
		2:
			assert_true(card.allowed_tiles.has(Sg.TileType.ELBOW), card.id)
		3:
			assert_true(card.allowed_tiles.has(Sg.TileType.VALVE), card.id)
		4:
			assert_true(_has_channel(card, Sg.CHANNEL_LIGHT), card.id)
		5:
			assert_true(card.allowed_tiles.has(Sg.TileType.SPLITTER), card.id)
		6:
			assert_true(_has_channel(card, Sg.CHANNEL_WATER), card.id)
			assert_true(_has_channel(card, Sg.CHANNEL_LIGHT), card.id)
			assert_true(_has_target_mask(card, Sg.CHANNEL_ALL), card.id)
		7:
			assert_true(card.allowed_tiles.has(Sg.TileType.FILTER), card.id)
		8:
			assert_true(card.allowed_tiles.has(Sg.TileType.DELAY), card.id)
		9:
			assert_true(card.allowed_tiles.has(Sg.TileType.BRIDGE), card.id)
		10:
			assert_true(card.allowed_tiles.has(Sg.TileType.GATE), card.id)
		11:
			assert_true(card.allowed_tiles.has(Sg.TileType.DELAY), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.GATE), card.id)
		12:
			assert_false(card.keep_closed.is_empty(), card.id)
		13:
			assert_true(card.allowed_tiles.has(Sg.TileType.FILTER), card.id)
			assert_true(
				(
					card.allowed_tiles.has(Sg.TileType.BRIDGE)
					or card.allowed_tiles.has(Sg.TileType.SPLITTER)
				),
				card.id
			)
		14:
			assert_true(card.has_max_tiles and card.max_tiles >= 2, card.id)
		15:
			assert_true(card.allowed_tiles.has(Sg.TileType.FILTER), card.id)
			assert_false(card.keep_closed.is_empty(), card.id)
		16:
			assert_true(card.allowed_tiles.has(Sg.TileType.SPLITTER), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.DELAY), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.BRIDGE), card.id)
		17:
			assert_true(card.allowed_tiles.has(Sg.TileType.SPLITTER), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.GATE), card.id)
			assert_false(card.keep_closed.is_empty(), card.id)
		18:
			assert_true(card.allowed_tiles.has(Sg.TileType.BRIDGE), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.FILTER), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.SPLITTER), card.id)
			assert_true(_has_channel(card, Sg.CHANNEL_WATER), card.id)
			assert_true(_has_channel(card, Sg.CHANNEL_LIGHT), card.id)
		19:
			assert_true(card.allowed_tiles.has(Sg.TileType.DELAY), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.GATE), card.id)
			assert_true(card.allowed_tiles.has(Sg.TileType.SPLITTER), card.id)
			assert_true(card.has_max_tiles and card.max_tiles >= 2, card.id)
		20:
			for tile_type: int in Sg.all_tile_types():
				assert_true(card.allowed_tiles.has(tile_type), card.id)
			assert_false(card.keep_closed.is_empty(), card.id)


func _has_channel(card: SgCardDefinition.CardDefinition, channel: int) -> bool:
	for source: SgCardDefinition.SourceDefinition in card.sources:
		if source.channel == channel:
			return true
	return false


func _has_target_mask(card: SgCardDefinition.CardDefinition, mask: int) -> bool:
	for target: String in card.bloom_targets:
		var flower: SgCardDefinition.FlowerDefinition = _flower(card, target)
		if flower != null and flower.required_channels == mask:
			return true
	return false


func _flower(
	card: SgCardDefinition.CardDefinition, id: String
) -> SgCardDefinition.FlowerDefinition:
	for flower: SgCardDefinition.FlowerDefinition in card.flowers:
		if flower.id == id:
			return flower
	return null


func _apply_solution(card: SgCardDefinition.CardDefinition, board: BoardState, edits: Array) -> int:
	var count: int = 0
	for edit: Dictionary in edits:
		var cell: Vector2i = Vector2i(int(edit["x"]), int(edit["y"]))
		var error: Variant
		match str(edit["op"]):
			"place":
				var type_id: int = _tile_type_id(str(edit["type"]))
				assert_true(
					card.allowed_tiles.has(type_id),
					"%s uses disallowed %s" % [card.id, edit["type"]]
				)
				error = board.place_tile(cell, type_id, int(edit["rot"]))
				count += 1
				assert_true(error.is_ok(), "%s place %s" % [card.id, cell])
			"rotate":
				for _step: int in range(int(edit["n"])):
					error = board.rotate_tile(cell)
					count += 1
					assert_true(error.is_ok(), "%s rotate %s" % [card.id, cell])
			"valve":
				error = board.toggle_valve(cell)
				count += 1
				assert_true(error.is_ok(), "%s valve %s" % [card.id, cell])
			"filter":
				var channel: int = (
					Sg.CHANNEL_LIGHT if str(edit["channel"]) == "light" else Sg.CHANNEL_WATER
				)
				error = board.set_filter_channel(cell, channel)
				count += 1
				assert_true(error.is_ok(), "%s filter %s" % [card.id, cell])
	return count


func _tile_type_id(type_name: String) -> int:
	var ids: Dictionary = {
		"straight": Sg.TileType.STRAIGHT,
		"elbow": Sg.TileType.ELBOW,
		"splitter": Sg.TileType.SPLITTER,
		"bridge": Sg.TileType.BRIDGE,
		"valve": Sg.TileType.VALVE,
		"delay": Sg.TileType.DELAY,
		"filter": Sg.TileType.FILTER,
		"gate": Sg.TileType.GATE,
	}
	return int(ids.get(type_name, -1))


func _assert_title(title: String, label: String) -> void:
	assert_true(title.length() <= 24, "%s too long: %s" % [label, title])
	assert_false(title.ends_with("."), label)
	assert_true(_sentence_case(title), "%s not sentence case: %s" % [label, title])


func _assert_goal(goal: String, label: String) -> void:
	assert_true(goal.length() <= 90, "%s too long: %s" % [label, goal])
	assert_true(goal.ends_with("."), label)
	assert_eq(goal.count("."), 1, label)
	assert_false(goal.contains("!"), label)
	var first_word: String = goal.split(" ", false)[0]
	assert_true(IMPERATIVE_STARTS.has(first_word), "%s: %s" % [label, first_word])
	_assert_sentence_case(goal, label)


func _assert_hint(hint: String, label: String) -> void:
	assert_true(hint.length() <= 140, "%s too long: %s" % [label, hint])
	assert_true(hint.ends_with("."), label)
	assert_between(hint.count("."), 1, 2, label)
	assert_false(hint.contains("!"), label)
	_assert_sentence_case(hint, label)


func _assert_big_idea(text: String, label: String) -> void:
	assert_true(text.length() <= 100, "%s too long: %s" % [label, text])
	assert_true(text.split(" ", false).size() <= 16, "%s too many words" % label)
	assert_eq(text.count("."), 1, label)
	assert_true(text.ends_with("."), label)
	assert_false(text.contains("!"), label)
	_assert_sentence_case(text, label)


func _assert_sentence_case(text: String, label: String) -> void:
	assert_true(_sentence_case(text), "%s not sentence case: %s" % [label, text])


func _sentence_case(text: String) -> bool:
	if text.is_empty():
		return false
	var sentences: PackedStringArray = text.split(". ", false)
	for sentence: String in sentences:
		if sentence.is_empty():
			continue
		if sentence[0] != sentence[0].to_upper() or sentence[0] == sentence[0].to_lower():
			return false
		if (
			sentence.substr(0, sentence.length() - 1)
			== sentence.substr(0, sentence.length() - 1).to_upper()
		):
			return false
	return true


func _first_error_summary(parsed: SgCardDefinition.ParseResult) -> String:
	for error: SgCardDefinition.CardError in parsed.errors:
		return "%d:%s:%s" % [error.code, error.path, error.message]
	return ""


func _postcard_error_summary(parsed: SgPostcardDefinition.ParseResult) -> String:
	for error: SgPostcardDefinition.PostcardError in parsed.errors:
		return "%d:%s:%s" % [error.code, error.path, error.message]
	return ""


func _failure_summary(result: CardValidator.ValidationResult) -> String:
	var text: String = ""
	for failure: CardValidator.ValidationFailure in result.failures:
		text += " [%s %s]" % [failure.code, failure.message]
	return text


func _json_files(dir_path: String) -> Array[String]:
	var result: Array[String] = []
	for entry: String in DirAccess.get_files_at(dir_path):
		if entry.ends_with(".json"):
			result.append(entry)
	result.sort()
	return result


func _read_csv_keys(path: String) -> Dictionary:
	var keys: Dictionary = {}
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		if line.is_empty() or line.begins_with("keys,"):
			continue
		var parts: PackedStringArray = line.split(",", true, 1)
		if parts.size() >= 1:
			keys[parts[0]] = true
	return keys
