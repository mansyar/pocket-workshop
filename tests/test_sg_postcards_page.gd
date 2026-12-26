# gdlint: disable=max-public-methods,max-file-lines
extends GdToolsTest

## Phase 3 postcards scrapbook page tests (FR-8, NFR-4, NFR-7).

const PageScript := preload("res://games/signal_garden/ui/postcards_page.gd")
const IllustrationScript := preload("res://games/signal_garden/ui/postcard_illustration.gd")
const CardCore := preload("res://games/signal_garden/core/card_definition.gd")
const PostcardCore := preload("res://games/signal_garden/core/postcard_definition.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const ThemeResource := preload("res://common/ui/storybook_theme.tres")
const CARDS_DIR: String = "res://games/signal_garden/data/cards"
const POSTCARDS_DIR: String = "res://games/signal_garden/data/postcards"
const TEST_PATH: String = "user://postcards_page_test_profile.json"
const CSV_PATH: String = "res://common/i18n/sg_strings.csv"

var _saved_path: String = "user://profile.json"
var _saved_profile: Dictionary = {}


func before_each() -> void:
	var store: Node = _store()
	_saved_path = str(store.call("get_profile_path"))
	_saved_profile = (store.call("get_profile") as Dictionary).duplicate(true)
	_cleanup_path(TEST_PATH)
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")


func after_each() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.gui_release_focus()
	var store: Node = _store()
	_cleanup_path(TEST_PATH)
	var file: FileAccess = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(ProfileSchemaCore.serialize(_saved_profile))
		file.close()
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")
	_cleanup_path(TEST_PATH)
	store.call("set_profile_path", _saved_path)


func _store() -> Node:
	return get_node("/root/ProfileStore")


func _cleanup_path(path: String) -> void:
	for suffix: String in ["", ".bak", ".tmp"]:
		var target: String = path + suffix
		if FileAccess.file_exists(target):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(target))


func _make_page() -> SgPostcardsPage:
	var page: SgPostcardsPage = PageScript.new()
	add_child_auto_free(page)
	return page


func _expected_postcard_ids() -> Array[String]:
	var ids: Array[String] = []
	var names: PackedStringArray = DirAccess.get_files_at(CARDS_DIR)
	var files: Array[String] = []
	for file_name: String in names:
		if file_name.ends_with(".json"):
			files.append(file_name)
	files.sort()
	for file_name: String in files:
		var result: Variant = CardCore.load_file(CARDS_DIR.path_join(file_name))
		assert_not_null(result)
		assert_true(result.is_ok(), file_name)
		ids.append(str(result.card.postcard_id))
	return ids


func _postcard_definition(postcard_id: String) -> Variant:
	var result: Variant = PostcardCore.load_file(POSTCARDS_DIR.path_join(postcard_id + ".json"))
	assert_not_null(result)
	assert_true(result.is_ok(), postcard_id)
	return result.postcard


func _node(page: Node, node_name: String) -> Node:
	var found: Node = page.find_child(node_name, true, false)
	assert_not_null(found, "missing node: " + node_name)
	return found


func test_page_lists_twenty_postcards_in_card_order_with_scrapbook_layout() -> void:
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	assert_eq(page.theme, ThemeResource)
	assert_eq(page.custom_minimum_size, SgPostcardsPage.VIEW_SIZE)
	assert_eq(page.custom_minimum_size, Vector2(640, 360))
	assert_false(page.is_open())
	assert_false(page.visible)
	var panel: PanelContainer = _node(page, "PostcardsPanel") as PanelContainer
	assert_not_null(panel)
	assert_eq(panel.theme_type_variation, &"StorybookPanel")
	var page_rect: Rect2 = panel.get_rect()
	assert_gte(page_rect.position.x, 16.0)
	assert_gte(page_rect.position.y, 16.0)
	assert_lte(page_rect.end.x, 624.0)
	assert_lte(page_rect.end.y, 344.0)
	assert_eq(_node(page, "PostcardsPageTitle").text, tr("SG_POSTCARDS_TITLE"))
	assert_eq(_node(page, "PostcardsPageSubtitle").text, tr("SG_POSTCARDS_SUBTITLE"))
	var back: Button = page.back_button()
	assert_not_null(back)
	assert_eq(back.name, "PostcardsBackButton")
	assert_eq(back.text, tr("SG_SHED_BACK"))
	assert_eq(back.tooltip_text, tr("SG_SHED_BACK"))
	assert_eq(back.focus_mode, Control.FOCUS_ALL)
	assert_gte(back.custom_minimum_size.x, 44.0)
	assert_gte(back.custom_minimum_size.y, 44.0)
	assert_gte(back.get_combined_minimum_size().x, 44.0)
	assert_gte(back.get_combined_minimum_size().y, 44.0)

	assert_eq(page.entry_count(), 20)
	var expected_ids: Array[String] = _expected_postcard_ids()
	assert_eq(expected_ids.size(), 20)
	for index: int in range(20):
		assert_eq(page.entry_id_at(index), expected_ids[index], "card order %d" % index)
		assert_eq(page.entry_index_by_id(expected_ids[index]), index)
	assert_eq(page.entry_id_at(-1), "")
	assert_eq(page.entry_id_at(20), "")
	assert_eq(page.entry_index_by_id("postcard_missing"), -1)
	assert_null(page.entry_node_at(20))

	var scroll: ScrollContainer = page.scroll_container()
	assert_not_null(scroll)
	assert_eq(scroll.name, "PostcardsScroll")
	assert_true(scroll.follow_focus)
	assert_eq(scroll.horizontal_scroll_mode, ScrollContainer.SCROLL_MODE_DISABLED)
	assert_eq(scroll.vertical_scroll_mode, ScrollContainer.SCROLL_MODE_AUTO)
	var list: Control = _node(page, "EntriesList") as Control
	var error_row: Control = _node(page, "PostcardsErrorQueueRow") as Control
	page.open_page()
	await wait_process_frame()
	assert_false(error_row.visible, "empty error queue row stays hidden")
	assert_gt(list.get_combined_minimum_size().y, scroll.size.y)
	assert_lte(scroll.get_global_rect().end.y, page_rect.end.y)
	assert_gte(scroll.size.y, 236.0, "scroll viewport fits 3 full postcard rows")
	var widgets_src: String = FileAccess.get_file_as_string(
		"res://games/signal_garden/ui/postcards_page_widgets.gd"
	)
	assert_true(widgets_src.contains("ui_postcard_row.png"))
	assert_true(widgets_src.contains("ui_stamp_locked.png"))
	assert_true(widgets_src.contains("Vector2(96, 64)"))
	assert_true(widgets_src.contains("Rect2(24.0, 8.0, 48.0, 48.0)"))
	assert_false(widgets_src.contains("draw_rect"), "no raw draw_rect postcard chrome")
	assert_false(widgets_src.contains("draw_arc"), "no anti-aliased draw_arc stamp")
	page.close_page()


func test_locked_entries_hide_title_big_idea_and_show_muted_stamp() -> void:
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	for index: int in range(page.entry_count()):
		var postcard: Variant = _postcard_definition(page.entry_id_at(index))
		assert_false(page.is_entry_unlocked(index), "fresh profile locked")
		assert_eq(page.entry_title_text(index), "")
		assert_eq(page.entry_big_idea_text(index), "")
		assert_eq(page.entry_art_key(index), "")
		var row: Control = page.entry_node_at(index)
		assert_eq(row.focus_mode, Control.FOCUS_ALL)
		assert_eq(row.custom_minimum_size.y, 76.0)
		var illustration: Control = row.find_child("EntryIllustration", true, false) as Control
		var stamp: Control = row.find_child("EntryLockedStamp", true, false) as Control
		assert_eq(illustration.custom_minimum_size, Vector2(96, 64))
		assert_eq(stamp.custom_minimum_size, Vector2(96, 64))
		assert_false(illustration.visible)
		assert_true(stamp.visible)
		assert_false((row.find_child("EntryTitle", true, false) as Control).visible)
		assert_false((row.find_child("EntryBigIdea", true, false) as Control).visible)
		var locked_label: Label = row.find_child("EntryLockedLabel", true, false) as Label
		assert_true(locked_label.visible)
		assert_eq(locked_label.text, tr("SG_POSTCARDS_LOCKED"))
		assert_false(row.tooltip_text.contains(tr(postcard.title_key)))
		assert_false(row.tooltip_text.contains(tr(postcard.big_idea_key)))
	# No percentages, counts-as-score, or grading words are shown on the scrapbook.
	for label: Label in page.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree():
			continue
		var text: String = label.text
		assert_false(text.contains("%"), text)
		assert_false(text.to_lower().contains("complete"), text)
	# Every visible button stays at least 44x44 with focus enabled.
	for button: Button in page.find_children("*", "Button", true, false):
		if not button.is_visible_in_tree():
			continue
		assert_eq(button.focus_mode, Control.FOCUS_ALL)
		assert_gte(button.get_combined_minimum_size().x, 44.0)
		assert_gte(button.get_combined_minimum_size().y, 44.0)


func test_unlocked_entries_reveal_art_title_and_big_idea_and_refresh_on_open() -> void:
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	assert_true(page.is_open())
	assert_false(page.is_entry_unlocked(0))
	var store: Node = _store()
	store.record_card_complete("card_01_first_sprout", "postcard_01_first_sprout")
	store.record_card_complete("card_20_grand_bloom", "postcard_20_grand_bloom")
	store.record_card_complete("card_01_first_sprout", "postcard_01_first_sprout")
	assert_eq(store.get_unlocked_postcards().size(), 2)
	page.close_page()
	await wait_process_frame()
	assert_false(page.is_open())
	page.open_page()
	await wait_process_frame()
	assert_true(page.is_open())
	for index: int in [0, 19]:
		var postcard: Variant = _postcard_definition(page.entry_id_at(index))
		assert_true(page.is_entry_unlocked(index))
		assert_eq(page.entry_title_text(index), tr(postcard.title_key))
		assert_eq(page.entry_big_idea_text(index), tr(postcard.big_idea_key))
		assert_eq(page.entry_art_key(index), postcard.art_key)
		var illustration: Control = (
			page.entry_node_at(index).find_child("EntryIllustration", true, false) as Control
		)
		assert_true(illustration.visible)
		assert_true(illustration is SgPostcardIllustration)
		var stamp: Control = (
			page.entry_node_at(index).find_child("EntryLockedStamp", true, false) as Control
		)
		assert_false(stamp.visible)
		var title_label: Label = (
			page.entry_node_at(index).find_child("EntryTitle", true, false) as Label
		)
		var big_label: Label = (
			page.entry_node_at(index).find_child("EntryBigIdea", true, false) as Label
		)
		assert_true(title_label.visible)
		assert_true(big_label.visible)
		assert_eq(big_label.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
		assert_eq(big_label.max_lines_visible, 2)
		assert_false(str(page.entry_node_at(index).tooltip_text).is_empty())
	# Verify a 16-word Big Idea wraps across 2 lines without clipping inside row height.
	var first_big: Label = page.entry_node_at(0).find_child("EntryBigIdea", true, false) as Label
	var saved_text: String = first_big.text
	first_big.text = (
		"Small garden pieces arranged with calm care can guide every gentle signal"
		+ " to help the flowers bloom."
	)
	await wait_process_frame()
	assert_gte(first_big.get_line_count(), 1)
	assert_lte(first_big.get_line_count(), 2)
	assert_lte(first_big.get_combined_minimum_size().y, 44.0)
	first_big.text = saved_text
	for index: int in [1, 18]:
		assert_false(page.is_entry_unlocked(index))
		assert_eq(page.entry_title_text(index), "")
		assert_eq(page.entry_big_idea_text(index), "")
		assert_eq(page.entry_art_key(index), "")
	# Locked and unlocked rows share identical text-column horizontal alignment.
	var unlocked_text: Control = (
		page.entry_node_at(0).find_child("EntryText", true, false) as Control
	)
	var locked_text: Control = page.entry_node_at(1).find_child("EntryText", true, false) as Control
	assert_eq(unlocked_text.position.x, locked_text.position.x)
	assert_eq(unlocked_text.size.x, locked_text.size.x)
	assert_eq(page.entry_node_at(0).size.y, 76.0)
	assert_eq(page.entry_node_at(1).size.y, 76.0)


func test_all_twenty_unlocked_titles_and_big_ideas_fit_at_ninety_six_px_width() -> void:
	var store: Node = _store()
	var expected_ids: Array[String] = _expected_postcard_ids()
	for index: int in range(20):
		store.record_card_complete("card_%02d" % (index + 1), expected_ids[index])
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	for index: int in range(20):
		var postcard: Variant = _postcard_definition(expected_ids[index])
		assert_true(page.is_entry_unlocked(index), expected_ids[index])
		assert_eq(page.entry_title_text(index), tr(postcard.title_key), expected_ids[index])
		assert_eq(page.entry_big_idea_text(index), tr(postcard.big_idea_key), expected_ids[index])
		var row: Control = page.entry_node_at(index)
		var illustration: Control = row.find_child("EntryIllustration", true, false) as Control
		assert_eq(illustration.custom_minimum_size, Vector2(96, 64), expected_ids[index])
		assert_eq(illustration.size, Vector2(96, 64), expected_ids[index])
		var big_label: Label = row.find_child("EntryBigIdea", true, false) as Label
		assert_lte(big_label.get_line_count(), 2, expected_ids[index])
		assert_lte(big_label.get_combined_minimum_size().y, 44.0, expected_ids[index])
		assert_eq(row.size.y, 76.0, expected_ids[index])
	page.close_page()


func test_back_button_focus_enter_restore_keyboard_chain_and_escape() -> void:
	var opener: Button = Button.new()
	opener.name = "Opener"
	opener.focus_mode = Control.FOCUS_ALL
	opener.custom_minimum_size = Vector2(44, 44)
	add_child_auto_free(opener)
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	opener.grab_focus()
	await wait_process_frame()
	assert_eq(get_viewport().gui_get_focus_owner(), opener)
	var back_events: Array[int] = [0]
	var close_events: Array[int] = [0]
	page.back_requested.connect(func() -> void: back_events[0] += 1)
	page.closed.connect(func() -> void: close_events[0] += 1)
	page.open_page()
	await wait_process_frame()
	assert_true(page.is_open())
	assert_eq(get_viewport().gui_get_focus_owner(), page.back_button())
	var controls: Array[Control] = page.focus_controls()
	assert_eq(controls.size(), 21)
	assert_eq(controls[0], page.back_button())
	assert_true(controls[1].is_visible_in_tree())
	assert_false(page.back_button().focus_next.is_empty())
	assert_false(page.back_button().focus_previous.is_empty())
	controls[1].grab_focus()
	await wait_process_frame()
	assert_true(controls[1].has_focus())
	page.back_button().pressed.emit()
	await wait_process_frame()
	assert_false(page.is_open())
	assert_false(page.visible)
	assert_eq(back_events[0], 1)
	assert_eq(close_events[0], 1)
	assert_eq(get_viewport().gui_get_focus_owner(), opener)
	assert_true(page.back_button().focus_next.is_empty())
	# Escape closes the page, requests back, and restores focus to the opener.
	page.open_page()
	await wait_process_frame()
	back_events[0] = 0
	close_events[0] = 0
	var escape: InputEventKey = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	page._unhandled_key_input(escape)
	await wait_process_frame()
	assert_true(close_events[0] >= 1)
	assert_false(page.is_open())
	assert_eq(get_viewport().gui_get_focus_owner(), opener)
	# request_back is a no-op while closed.
	var backs_before_closed: int = back_events[0]
	page.request_back()
	assert_eq(back_events[0], backs_before_closed)


func test_postcard_load_error_queue_navigates_in_order_and_preserves_reload() -> void:
	var temp_dir: String = "user://postcards_page_error_queue_dir"
	var absolute_dir: String = ProjectSettings.globalize_path(temp_dir)
	DirAccess.make_dir_recursive_absolute(absolute_dir)
	for file_name: String in ["a_invalid.json", "b_invalid.json", "c_valid.json"]:
		_cleanup_path(temp_dir.path_join(file_name))
	var source_file: FileAccess = FileAccess.open(
		POSTCARDS_DIR.path_join("postcard_01_first_sprout.json"), FileAccess.READ
	)
	assert_not_null(source_file)
	var source_text: String = source_file.get_as_text()
	source_file.close()
	var a_file: FileAccess = FileAccess.open(temp_dir.path_join("a_invalid.json"), FileAccess.WRITE)
	assert_not_null(a_file)
	a_file.store_string("{ definitely not json")
	a_file.close()
	var b_file: FileAccess = FileAccess.open(temp_dir.path_join("b_invalid.json"), FileAccess.WRITE)
	assert_not_null(b_file)
	b_file.store_string('{"schema_version": 99}')
	b_file.close()
	var c_file: FileAccess = FileAccess.open(temp_dir.path_join("c_valid.json"), FileAccess.WRITE)
	assert_not_null(c_file)
	c_file.store_string(source_text)
	c_file.close()
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	page.reload_postcards(temp_dir)
	await wait_process_frame()
	assert_eq(page.load_error_count(), 2)
	assert_eq(page.active_load_error_position(), 1)
	assert_eq(page.active_load_error().path, temp_dir.path_join("a_invalid.json"))
	assert_eq(page.load_errors()[1].path, temp_dir.path_join("b_invalid.json"))
	assert_eq(page.entry_count(), 1)
	var status: Label = _node(page, "PostcardsErrorStatusLabel") as Label
	var detail: Label = _node(page, "PostcardsErrorDetailLabel") as Label
	var error_row: Control = _node(page, "PostcardsErrorQueueRow") as Control
	var previous_button: Button = _node(page, "PostcardsErrorPreviousButton") as Button
	var next_button: Button = _node(page, "PostcardsErrorNextButton") as Button
	var dismiss_button: Button = _node(page, "PostcardsErrorDismissButton") as Button
	assert_true(error_row.visible, "error queue row shows when errors exist")
	assert_eq(detail.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	assert_eq(detail.max_lines_visible, 2)
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [1, 2])
	assert_string_contains(detail.text, "a_invalid.json")
	assert_string_contains(detail.text, tr("SG_LOAD_ERROR_POSTCARD"))
	assert_true(previous_button.visible)
	assert_true(next_button.visible)
	assert_true(dismiss_button.visible)
	assert_eq(previous_button.custom_minimum_size, Vector2(44, 44))
	assert_eq(next_button.custom_minimum_size, Vector2(44, 44))
	assert_eq(dismiss_button.custom_minimum_size.x, 44.0)
	assert_false(previous_button.disabled)
	assert_false(next_button.disabled)
	next_button.pressed.emit()
	await wait_process_frame()
	assert_eq(page.active_load_error_position(), 2)
	assert_eq(page.active_load_error().path, temp_dir.path_join("b_invalid.json"))
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [2, 2])
	assert_string_contains(detail.text, "b_invalid.json")
	previous_button.pressed.emit()
	await wait_process_frame()
	assert_eq(page.active_load_error_position(), 1)
	assert_eq(page.load_error_count(), 2)
	page.reload_postcards(temp_dir)
	await wait_process_frame()
	assert_eq(page.load_error_count(), 2)
	assert_eq(page.load_errors()[0].path, temp_dir.path_join("a_invalid.json"))
	assert_eq(page.load_errors()[1].path, temp_dir.path_join("b_invalid.json"))
	assert_eq(page.active_load_error_position(), 1)
	next_button.grab_focus()
	await wait_process_frame()
	dismiss_button.pressed.emit()
	await wait_process_frame()
	assert_eq(page.load_error_count(), 0)
	assert_null(page.active_load_error())
	assert_false(error_row.visible, "error queue row hides again after dismiss")
	assert_eq(status.text, tr(page.load_error_queue_empty_key()))
	assert_eq(detail.text, "")
	assert_false(previous_button.visible)
	assert_false(next_button.visible)
	assert_false(dismiss_button.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), page.back_button())
	page.close_page()
	await wait_process_frame()
	for file_name: String in ["a_invalid.json", "b_invalid.json", "c_valid.json"]:
		_cleanup_path(temp_dir.path_join(file_name))
	DirAccess.remove_absolute(absolute_dir)


func test_postcard_single_load_error_hides_navigation_and_dismisses_to_empty_state() -> void:
	var temp_dir: String = "user://postcards_page_single_error_dir"
	var absolute_dir: String = ProjectSettings.globalize_path(temp_dir)
	DirAccess.make_dir_recursive_absolute(absolute_dir)
	var invalid_path: String = temp_dir.path_join("only_invalid.json")
	_cleanup_path(invalid_path)
	var invalid_file: FileAccess = FileAccess.open(invalid_path, FileAccess.WRITE)
	assert_not_null(invalid_file)
	invalid_file.store_string("{ definitely not json")
	invalid_file.close()
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	page.open_page()
	await wait_process_frame()
	page.reload_postcards(temp_dir)
	await wait_process_frame()
	assert_eq(page.load_error_count(), 1)
	assert_eq(page.active_load_error_position(), 1)
	assert_eq(page.active_load_error().path, invalid_path)
	var status: Label = _node(page, "PostcardsErrorStatusLabel") as Label
	var detail: Label = _node(page, "PostcardsErrorDetailLabel") as Label
	var error_row: Control = _node(page, "PostcardsErrorQueueRow") as Control
	var previous_button: Button = _node(page, "PostcardsErrorPreviousButton") as Button
	var next_button: Button = _node(page, "PostcardsErrorNextButton") as Button
	var dismiss_button: Button = _node(page, "PostcardsErrorDismissButton") as Button
	assert_true(error_row.visible, "error queue row shows for single error")
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [1, 1])
	assert_string_contains(detail.text, "only_invalid.json")
	assert_string_contains(detail.text, tr("SG_LOAD_ERROR_POSTCARD"))
	assert_false(previous_button.visible)
	assert_false(next_button.visible)
	assert_true(previous_button.disabled)
	assert_true(next_button.disabled)
	assert_true(dismiss_button.visible)
	assert_false(dismiss_button.disabled)
	dismiss_button.pressed.emit()
	await wait_process_frame()
	assert_eq(page.load_error_count(), 0)
	assert_null(page.active_load_error())
	assert_false(error_row.visible, "error queue row hides again after dismiss")
	assert_eq(status.text, tr(page.load_error_queue_empty_key()))
	assert_eq(detail.text, "")
	assert_false(dismiss_button.visible)
	page.close_page()
	await wait_process_frame()
	_cleanup_path(invalid_path)
	DirAccess.remove_absolute(absolute_dir)


func test_copy_rows_for_new_postcards_strings_are_valid() -> void:
	var file: FileAccess = FileAccess.open(CSV_PATH, FileAccess.READ)
	assert_not_null(file)
	var rows: Dictionary = {}
	while not file.eof_reached():
		var line: String = file.get_line()
		if line.strip_edges() == "" or line.begins_with("keys,"):
			continue
		var separator: int = line.find(",")
		if separator <= 0:
			continue
		rows[line.substr(0, separator)] = line.substr(separator + 1)
	file.close()
	for key: String in [
		"SG_NAV_POSTCARDS",
		"SG_NAV_GARDEN_SHED",
		"SG_ACTION_POSTCARDS",
		"SG_COMPLETION_POSTCARD_SAVED",
		"SG_POSTCARDS_TITLE",
		"SG_POSTCARDS_SUBTITLE",
		"SG_POSTCARDS_LOCKED",
		"SG_LOAD_ERROR_MULTIPLE",
		"SG_LOAD_ERROR_POSTCARD",
		"SG_LOAD_ERROR_QUEUE_EMPTY",
		"SG_LOAD_ERROR_QUEUE_POSITION",
		"SG_LOAD_ERROR_QUEUE_ITEM",
		"SG_ACTION_PREVIOUS_LOAD_ISSUE",
		"SG_ACTION_NEXT_LOAD_ISSUE",
		"SG_ACTION_DISMISS_LOAD_ISSUES"
	]:
		assert_true(rows.has(key), key)
		var value: String = str(rows[key])
		assert_false(value.is_empty(), key)
		assert_false(value.contains("!"), key)
		for banned: String in [
			"wrong", "error", "fail", "boolean", "logic gate", "state machine", "tick rate"
		]:
			assert_false(value.to_lower().contains(banned), key + " contains " + banned)


func test_audio_ui_click_on_back_button_but_not_escape_or_programmatic_back() -> void:
	var page: SgPostcardsPage = _make_page()
	await wait_process_frame()
	var spy: AudioSpy = AudioSpy.new()
	auto_free(spy)
	page.set_audio_director_for_test(spy)
	page.open_page()
	await wait_process_frame()
	page.back_button().pressed.emit()
	assert_eq(spy.cues, ["ui_click"])
	assert_false(page.is_open())
	page.open_page()
	await wait_process_frame()
	spy.cues.clear()
	var escape: InputEventKey = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	page._unhandled_key_input(escape)
	assert_false(page.is_open())
	assert_empty(spy.cues)
	page.open_page()
	spy.cues.clear()
	page.request_back()
	assert_false(page.is_open())
	assert_empty(spy.cues)


class AudioSpy:
	extends Node

	var cues: Array[String] = []

	func play_cue(cue: String) -> bool:
		cues.append(cue)
		return true
