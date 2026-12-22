extends GdToolsTest

## Phase 4 MVP QA sweep (FR-8, FR-9, NFR-2, NFR-6, AC-8, AC-9, AC-16).
## End-to-end objective checks across the 20 shipped cards, postcard unlocks,
## the four Sandbox seeds, profile recovery, and copy/translation rules.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const ControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const PostcardsPageScript := preload("res://games/signal_garden/ui/postcards_page.gd")
const IllustrationScript := preload("res://games/signal_garden/ui/postcard_illustration.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const TRANSLATION_PATH: String = "res://common/i18n/sg_strings.en.translation"
const CSV_PATH: String = "res://common/i18n/sg_strings.csv"
const TEST_PROFILE_PATH: String = "user://mvp_qa_sweep_test_profile.json"
const SANDBOX_SEEDS: Array[String] = ["blank", "two_brooks", "quiet_corner", "crossroads"]
const SANDBOX_STARTERS: Dictionary = {
	"blank": 0, "two_brooks": 6, "quiet_corner": 6, "crossroads": 8
}
const BANNED_COPY_WORDS: Array[String] = [
	"wrong", "error", "fail", "oops", "sorry", "shame", "stupid", "dumb", "loser", "idiot"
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

var _saved_path: String = "user://profile.json"
var _saved_profile: Dictionary = {}


func before_each() -> void:
	var store: Node = _store()
	_saved_path = str(store.call("get_profile_path"))
	_saved_profile = (store.call("get_profile") as Dictionary).duplicate(true)
	_cleanup_path(TEST_PROFILE_PATH)
	store.call("set_profile_path", TEST_PROFILE_PATH)
	store.call("load_profile")
	store.call("reset_progress")


func after_each() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.gui_release_focus()
	var store: Node = _store()
	_cleanup_path(TEST_PROFILE_PATH)
	var file: FileAccess = FileAccess.open(TEST_PROFILE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(ProfileSchemaCore.serialize(_saved_profile))
		file.close()
	store.call("set_profile_path", TEST_PROFILE_PATH)
	store.call("load_profile")
	_cleanup_path(TEST_PROFILE_PATH)
	store.call("set_profile_path", _saved_path)


func test_all_twenty_cards_solve_through_controller_and_unlock_postcards_end_to_end() -> void:
	var store: Node = _store()
	var translation: Translation = load(TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	var controller: SgPlayController = ControllerScript.new()
	assert_eq(controller.card_count(), 20)
	assert_false(controller.has_load_errors())
	var completed_events: Array = []
	controller.card_completed.connect(
		func(card_id: String, postcard_id: String) -> void:
			completed_events.append([card_id, postcard_id])
	)
	var expected_cards: Array[String] = []
	var expected_postcards: Array[String] = []
	for index: int in range(20):
		var selected: SgPlayController.ActionResult = controller.select_card(index)
		assert_true(selected.ok, "select card %d: %s" % [index, selected.detail])
		var card: SgCardDefinition.CardDefinition = controller.current_card()
		assert_not_null(card)
		expected_cards.append(card.id)
		expected_postcards.append(card.postcard_id)
		_apply_solution_through_controller(controller, SOLUTIONS[index])
		var grow_result: SgPlayController.ActionResult = controller.grow()
		assert_true(grow_result.ok, "%s grow: %s" % [card.id, grow_result.detail])
		var guard: int = 0
		while controller.is_playing():
			assert_true(controller.advance_playback_tick().ok, card.id)
			guard += 1
			assert_lte(guard, card.max_ticks + 2, card.id)
		assert_true(controller.completion_visible(), card.id)
		assert_true(controller.validation_passed(), card.id)
		assert_eq(completed_events.size(), index + 1, card.id)
		assert_eq(completed_events[index], [card.id, card.postcard_id], card.id)
		store.call("record_card_complete", card.id, card.postcard_id)
		assert_true(store.call("get_completed_cards").has(card.id), card.id)
		assert_true(store.call("get_unlocked_postcards").has(card.postcard_id), card.id)
	assert_eq(store.call("get_completed_cards"), expected_cards)
	assert_eq(store.call("get_unlocked_postcards"), expected_postcards)
	assert_true(bool(store.call("save_profile")))
	assert_true(bool(store.call("load_profile")))
	assert_eq(store.call("get_completed_cards"), expected_cards)
	assert_eq(store.call("get_unlocked_postcards"), expected_postcards)
	var page: SgPostcardsPage = PostcardsPageScript.new()
	add_child_auto_free(page)
	page.open_page()
	assert_eq(page.entry_count(), 20)
	for index: int in range(20):
		var postcard_id: String = expected_postcards[index]
		var postcard_number: int = index + 1
		assert_eq(page.entry_index_by_id(postcard_id), index, postcard_id)
		assert_eq(page.entry_id_at(index), postcard_id)
		assert_true(page.is_entry_unlocked(index), postcard_id)
		assert_eq(
			page.entry_title_text(index),
			str(translation.get_message("POSTCARD_%02d_TITLE" % postcard_number)),
			postcard_id
		)
		assert_eq(
			page.entry_big_idea_text(index),
			str(translation.get_message("POSTCARD_%02d_BIG_IDEA" % postcard_number)),
			postcard_id
		)
		var art_key: String = page.entry_art_key(index)
		assert_false(art_key.is_empty(), postcard_id)
		assert_false(IllustrationScript.composition_for(art_key)["fallback"], art_key)


func test_all_four_sandbox_seeds_cycle_settle_and_persist_through_profile() -> void:
	var store: Node = _store()
	var translation: Translation = load(TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	var controller: SgPlayController = ControllerScript.new()
	assert_true(controller.select_tab(ControllerScript.Tab.SANDBOX).ok)
	for seed: String in SANDBOX_SEEDS:
		assert_true(controller.set_sandbox_seed(seed).ok, seed)
		assert_eq(controller.sandbox_seed(), seed)
		assert_true(controller.is_sandbox_tab())
		assert_false(str(translation.get_message(controller.sandbox_title_key())).is_empty(), seed)
		assert_false(str(translation.get_message(controller.sandbox_note_key())).is_empty(), seed)
		var board: BoardState = controller.sandbox_board()
		assert_not_null(board, seed)
		assert_eq(board.width, 7, seed)
		assert_eq(board.height, 7, seed)
		assert_eq(board.get_tile_cells().size(), int(SANDBOX_STARTERS[seed]), seed)
		assert_true(controller.grow().ok, seed)
		var guard: int = 0
		while controller.is_playing():
			assert_true(controller.advance_playback_tick().ok, seed)
			guard += 1
			assert_lte(guard, ControllerScript.SANDBOX_TICK_CAP + 2, seed)
		assert_eq(controller.status_key(), ControllerScript.KEY_STATUS_SANDBOX_SETTLED, seed)
		var layout: Dictionary = controller.sandbox_layout()
		store.call("set_sandbox", layout)
		assert_true(bool(store.call("save_profile")), seed)
		assert_true(bool(store.call("load_profile")), seed)
		assert_eq(store.call("get_sandbox_seed"), seed)
		assert_eq(store.call("get_sandbox"), layout)
		assert_eq(store.call("get_completed_cards").size(), 0)
		assert_eq(store.call("get_unlocked_postcards").size(), 0)


func test_copy_and_accessibility_sweep_matches_compiled_translation() -> void:
	var translation: Translation = load(TRANSLATION_PATH) as Translation
	assert_not_null(translation)
	assert_eq(translation.locale, "en")
	var rows: Dictionary = _read_csv_rows(CSV_PATH)
	assert_gte(rows.size(), 200)
	for key: String in rows.keys():
		var value: String = str(rows[key])
		assert_eq(str(translation.get_message(key)), value, "%s compiled message mismatch" % key)
		assert_eq(value, value.strip_edges(), "%s has outer whitespace" % key)
		assert_false(value.contains("!"), "%s has exclamation mark" % key)
		var lowered: String = value.to_lower()
		for banned: String in BANNED_COPY_WORDS:
			assert_false(lowered.contains(banned), "%s has banned word %s" % [key, banned])
		if not value.begins_with("%"):
			var sentence_text: String = _strip_placeholders(value)
			if _has_letter(sentence_text):
				assert_true(
					_sentence_case(sentence_text), "%s not sentence case: %s" % [key, value]
				)


func _apply_solution_through_controller(controller: SgPlayController, edits: Array) -> void:
	for edit: Dictionary in edits:
		var cell: Vector2i = Vector2i(int(edit["x"]), int(edit["y"]))
		match str(edit["op"]):
			"place":
				var type_id: int = _tile_type_id(str(edit["type"]))
				var tray_result: SgPlayController.ActionResult = controller.select_tray_tile(
					type_id
				)
				assert_true(tray_result.ok, "tray %s: %s" % [edit["type"], tray_result.detail])
				var place_result: SgPlayController.ActionResult = controller.tap_cell(cell)
				assert_true(place_result.ok, "place %s: %s" % [cell, place_result.detail])
			"rotate":
				var select_result: SgPlayController.ActionResult = controller.tap_cell(cell)
				assert_true(select_result.ok, "select %s: %s" % [cell, select_result.detail])
				for _step: int in range(int(edit["n"])):
					var rotate_result: SgPlayController.ActionResult = (
						controller.rotate_selected_tile()
					)
					assert_true(rotate_result.ok, "rotate %s: %s" % [cell, rotate_result.detail])
			"valve":
				var valve_select: SgPlayController.ActionResult = controller.tap_cell(cell)
				assert_true(valve_select.ok, "select valve %s: %s" % [cell, valve_select.detail])
				var valve_result: SgPlayController.ActionResult = controller.toggle_selected_valve()
				assert_true(valve_result.ok, "valve %s: %s" % [cell, valve_result.detail])
			"filter":
				var filter_select: SgPlayController.ActionResult = controller.tap_cell(cell)
				assert_true(filter_select.ok, "select filter %s: %s" % [cell, filter_select.detail])
				var target_channel: int = (
					Sg.CHANNEL_LIGHT if str(edit["channel"]) == "light" else Sg.CHANNEL_WATER
				)
				var tile: Sg.TileState = controller.board().get_tile(cell)
				assert_not_null(tile)
				if tile.filter_channel != target_channel:
					var switch_result: SgPlayController.ActionResult = (
						controller.switch_selected_filter()
					)
					assert_true(switch_result.ok, "filter %s: %s" % [cell, switch_result.detail])
				assert_eq(controller.board().get_tile(cell).filter_channel, target_channel)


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


func _read_csv_rows(path: String) -> Dictionary:
	var rows: Dictionary = {}
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		if line.is_empty() or line.begins_with("keys,"):
			continue
		var parts: PackedStringArray = line.split(",", true, 1)
		assert_eq(parts.size(), 2, line)
		var key: String = parts[0]
		var value: String = parts[1]
		if value.begins_with('"'):
			assert_true(value.ends_with('"'), key)
			value = value.substr(1, value.length() - 2)
		assert_false(rows.has(key), "duplicate CSV key %s" % key)
		rows[key] = value
	return rows


func _strip_placeholders(text: String) -> String:
	var stripped: String = text.replace("%%", "")
	stripped = stripped.replace("%s", "").replace("%d", "")
	return stripped.strip_edges()


func _has_letter(text: String) -> bool:
	for character: String in text:
		if character.to_upper() != character.to_lower():
			return true
	return false


func _sentence_case(text: String) -> bool:
	var sentences: PackedStringArray = text.split(". ", false)
	for raw_sentence: String in sentences:
		var sentence: String = raw_sentence.strip_edges()
		if sentence.is_empty():
			continue
		var first_letter: String = ""
		for character: String in sentence:
			if character.to_upper() != character.to_lower():
				first_letter = character
				break
		if first_letter.is_empty() or first_letter != first_letter.to_upper():
			return false
		var letter_count: int = 0
		var has_lowercase: bool = false
		for character: String in sentence:
			if character.to_upper() != character.to_lower():
				letter_count += 1
				if character == character.to_lower():
					has_lowercase = true
		if letter_count > 1 and not has_lowercase:
			return false
	return true


func _store() -> Node:
	return get_node("/root/ProfileStore")


func _cleanup_path(path: String) -> void:
	for suffix: String in ["", ".bak", ".tmp"]:
		var target: String = path + suffix
		if FileAccess.file_exists(target):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(target))
