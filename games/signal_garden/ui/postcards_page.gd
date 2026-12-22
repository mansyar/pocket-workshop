# gdlint: disable=max-public-methods,max-file-lines
class_name SgPostcardsPage
extends Control

## Postcards scrapbook overlay (FR-8, NFR-4, NFR-7).
##
## Lists all twenty postcards in card order. Unlocked entries show a deterministic
## composed illustration, title, and one-line Big Idea. Locked entries show a muted
## page silhouette and stamp with title and Big Idea hidden. No progress score is shown.

signal back_requested
signal closed

const VIEW_SIZE: Vector2 = Vector2(640, 360)
const PANEL_RECT: Rect2 = Rect2(16, 16, 608, 328)
const MIN_TARGET: int = 44
const ENTRY_HEIGHT: float = 84.0
const POSTCARDS_DIR: String = "res://games/signal_garden/data/postcards"
const CARD_FILE_SUFFIX: String = ".json"
const THEME: Theme = preload("res://common/ui/storybook_theme.tres")
const IllustrationScript: Script = preload("res://games/signal_garden/ui/postcard_illustration.gd")
const LockIconTexture: Texture2D = preload("res://assets/art/ui/ui_icon_lock.png")
const PrevIconTexture: Texture2D = preload("res://assets/art/ui/ui_icon_prev.png")
const NextIconTexture: Texture2D = preload("res://assets/art/ui/ui_icon_next.png")

const KEY_TITLE: String = "SG_POSTCARDS_TITLE"
const KEY_SUBTITLE: String = "SG_POSTCARDS_SUBTITLE"
const KEY_LOCKED: String = "SG_POSTCARDS_LOCKED"
const KEY_BACK: String = "SG_SHED_BACK"
const KEY_LOAD_ERROR_POSTCARD: String = "SG_LOAD_ERROR_POSTCARD"
const KEY_LOAD_ERROR_QUEUE_EMPTY: String = "SG_LOAD_ERROR_QUEUE_EMPTY"
const KEY_LOAD_ERROR_QUEUE_POSITION: String = "SG_LOAD_ERROR_QUEUE_POSITION"
const KEY_LOAD_ERROR_QUEUE_ITEM: String = "SG_LOAD_ERROR_QUEUE_ITEM"
const KEY_ACTION_PREVIOUS_LOAD_ISSUE: String = "SG_ACTION_PREVIOUS_LOAD_ISSUE"
const KEY_ACTION_NEXT_LOAD_ISSUE: String = "SG_ACTION_NEXT_LOAD_ISSUE"
const KEY_ACTION_DISMISS_LOAD_ISSUES: String = "SG_ACTION_DISMISS_LOAD_ISSUES"


class PostcardLoadError:
	extends RefCounted

	var path: String = ""
	var error_key: String = KEY_LOAD_ERROR_POSTCARD
	var errors: Array[Dictionary] = []


class EntryRow:
	extends Control

	var unlocked: bool = false

	func _init() -> void:
		custom_minimum_size = Vector2(0, ENTRY_HEIGHT)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_entered.connect(_on_focus_changed)
		focus_exited.connect(_on_focus_changed)

	func _on_focus_changed() -> void:
		queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var paper: Color = (
			WarmGardenPalette.CREAM_LIGHT if unlocked else WarmGardenPalette.CREAM_SHADOW
		)
		draw_rect(rect, paper, true)
		draw_rect(rect.grow(-1.0), WarmGardenPalette.BARK, false, 2.0)
		if not unlocked:
			var right: float = size.x - 18.0
			draw_line(
				Vector2(right - 26.0, 14.0), Vector2(right, 14.0), WarmGardenPalette.SOIL, 2.0
			)
			draw_line(
				Vector2(right - 26.0, 22.0),
				Vector2(right - 10.0, 22.0),
				WarmGardenPalette.SOIL,
				2.0
			)
		if has_focus():
			draw_rect(rect.grow(-4.0), WarmGardenPalette.GOLD_DEEP, false, 3.0)


class LockedStamp:
	extends Control

	func _init() -> void:
		custom_minimum_size = Vector2(64, 64)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var page := Rect2(Vector2(8.0, 2.0), Vector2(48.0, 60.0))
		draw_rect(page, WarmGardenPalette.CREAM_SHADOW, true)
		draw_rect(page, WarmGardenPalette.SOIL, false, 2.0)
		draw_line(Vector2(44.0, 2.0), Vector2(56.0, 14.0), WarmGardenPalette.SOIL, 2.0)
		draw_line(Vector2(44.0, 2.0), Vector2(44.0, 14.0), WarmGardenPalette.SOIL, 2.0)
		draw_line(Vector2(44.0, 14.0), Vector2(56.0, 14.0), WarmGardenPalette.SOIL, 2.0)
		draw_arc(Vector2(32.0, 36.0), 17.0, 0.0, TAU, 24, WarmGardenPalette.SOIL, 2.0, true)
		draw_texture_rect(
			LockIconTexture, Rect2(20.0, 24.0, 24.0, 24.0), false, Color(1, 1, 1, 0.78)
		)


var _back_button: Button = null
var _scroll: ScrollContainer = null
var _entries_list: VBoxContainer = null
var _title_label: Label = null
var _subtitle_label: Label = null
var _entries: Array[Dictionary] = []
var _load_errors: Array[PostcardLoadError] = []
var _active_load_error_index: int = -1
var _error_status_label: Label = null
var _error_detail_label: Label = null
var _error_previous_button: Button = null
var _error_next_button: Button = null
var _error_dismiss_button: Button = null
var _focus_before_open: Control = null
var _built: bool = false
var _audio_override: Node = null


func _init() -> void:
	theme = THEME
	custom_minimum_size = VIEW_SIZE
	size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	visible = false
	_load_postcards()
	_build_interface()
	_apply_static_copy()


func _ready() -> void:
	if not _built:
		_build_interface()
	_apply_static_copy()
	_refresh_from_profile()
	_refresh_error_queue()
	_wire_focus_neighbors()


func _load_postcards(dir_path: String = POSTCARDS_DIR) -> void:
	_entries.clear()
	_load_errors.clear()
	_active_load_error_index = -1
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var names: PackedStringArray = DirAccess.get_files_at(dir_path)
	var files: Array[String] = []
	for file_name: String in names:
		if file_name.ends_with(CARD_FILE_SUFFIX):
			files.append(file_name)
	files.sort()
	var postcard_core := preload("res://games/signal_garden/core/postcard_definition.gd")
	for file_name: String in files:
		var path: String = dir_path.path_join(file_name)
		var result: Variant = postcard_core.load_file(path)
		if result == null or not result.is_ok() or result.postcard == null:
			_load_errors.append(_make_load_error(path, result))
			continue
		var postcard: Variant = result.postcard
		_entries.append({"postcard": postcard})
	if not _load_errors.is_empty():
		_active_load_error_index = 0


func _make_load_error(path: String, result: Variant) -> PostcardLoadError:
	var load_error: PostcardLoadError = PostcardLoadError.new()
	load_error.path = path
	if result == null:
		load_error.errors.append({"code": 0, "field": "", "message": "postcard could not be read"})
		return load_error
	if result.errors is Array:
		for error: Variant in result.errors:
			if error == null:
				continue
			var code: int = int(error.get("code")) if error.get("code") != null else 0
			var field: String = str(error.get("path")) if error.get("path") != null else ""
			var message: String = str(error.get("message")) if error.get("message") != null else ""
			load_error.errors.append({"code": code, "field": field, "message": message})
	return load_error


func reload_postcards(dir_path: String = POSTCARDS_DIR) -> void:
	_load_postcards(dir_path)
	if not _built or _entries_list == null:
		return
	for child: Node in _entries_list.get_children():
		_entries_list.remove_child(child)
		child.queue_free()
	for index: int in range(_entries.size()):
		_build_entry_row(index, _entries[index])
	_apply_static_copy()
	_refresh_from_profile()
	_refresh_error_queue()
	if visible:
		_wire_focus_neighbors()


func _build_interface() -> void:
	if _built:
		return
	_built = true
	var dim := ColorRect.new()
	dim.name = "Dim"
	var dim_color: Color = WarmGardenPalette.INK
	dim_color.a = 0.55
	dim.color = dim_color
	dim.position = Vector2.ZERO
	dim.size = VIEW_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var panel := PanelContainer.new()
	panel.name = "PostcardsPanel"
	panel.theme_type_variation = &"StorybookPanel"
	panel.position = PANEL_RECT.position
	panel.size = PANEL_RECT.size
	add_child(panel)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 8)
	panel.add_child(content)

	var header := HBoxContainer.new()
	header.name = "HeaderRow"
	header.custom_minimum_size = Vector2(0, 52)
	header.add_theme_constant_override("separation", 8)
	content.add_child(header)

	var heading_column := VBoxContainer.new()
	heading_column.name = "HeadingColumn"
	heading_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading_column.alignment = BoxContainer.ALIGNMENT_CENTER
	heading_column.add_theme_constant_override("separation", 0)
	header.add_child(heading_column)

	_title_label = Label.new()
	_title_label.name = "PostcardsPageTitle"
	_title_label.theme_type_variation = &"HeadingLabel"
	heading_column.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.name = "PostcardsPageSubtitle"
	_subtitle_label.theme_type_variation = &"SubtleLabel"
	heading_column.add_child(_subtitle_label)

	_back_button = Button.new()
	_back_button.name = "PostcardsBackButton"
	_back_button.theme_type_variation = &"SecondaryButton"
	_back_button.icon = PrevIconTexture
	_back_button.custom_minimum_size = Vector2(MIN_TARGET, MIN_TARGET)
	_back_button.focus_mode = Control.FOCUS_ALL
	_back_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_back_button.pressed.connect(_on_back_pressed)
	header.add_child(_back_button)

	var error_row := HBoxContainer.new()
	error_row.name = "PostcardsErrorQueueRow"
	error_row.custom_minimum_size = Vector2(0, MIN_TARGET)
	error_row.add_theme_constant_override("separation", 4)
	content.add_child(error_row)
	var error_text_column := VBoxContainer.new()
	error_text_column.name = "PostcardsErrorQueueText"
	error_text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	error_text_column.alignment = BoxContainer.ALIGNMENT_CENTER
	error_text_column.add_theme_constant_override("separation", 0)
	error_row.add_child(error_text_column)
	_error_status_label = Label.new()
	_error_status_label.name = "PostcardsErrorStatusLabel"
	_error_status_label.theme_type_variation = &"SubtleLabel"
	_error_status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_error_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_error_status_label.clip_text = true
	_error_status_label.max_lines_visible = 1
	_error_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	error_text_column.add_child(_error_status_label)
	_error_detail_label = Label.new()
	_error_detail_label.name = "PostcardsErrorDetailLabel"
	_error_detail_label.theme_type_variation = &"SubtleLabel"
	_error_detail_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_error_detail_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_error_detail_label.clip_text = true
	_error_detail_label.max_lines_visible = 1
	_error_detail_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	error_text_column.add_child(_error_detail_label)
	_error_previous_button = _make_queue_button(
		"PostcardsErrorPreviousButton",
		&"IconButton",
		PrevIconTexture,
		KEY_ACTION_PREVIOUS_LOAD_ISSUE,
		_on_previous_error_pressed
	)
	_error_next_button = _make_queue_button(
		"PostcardsErrorNextButton",
		&"IconButton",
		NextIconTexture,
		KEY_ACTION_NEXT_LOAD_ISSUE,
		_on_next_error_pressed
	)
	_error_dismiss_button = Button.new()
	_error_dismiss_button.name = "PostcardsErrorDismissButton"
	_error_dismiss_button.theme_type_variation = &"SecondaryButton"
	_error_dismiss_button.custom_minimum_size = Vector2(MIN_TARGET, MIN_TARGET)
	_error_dismiss_button.focus_mode = Control.FOCUS_ALL
	_error_dismiss_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_error_dismiss_button.pressed.connect(_on_error_dismiss_pressed)
	error_row.add_child(_error_previous_button)
	error_row.add_child(_error_next_button)
	error_row.add_child(_error_dismiss_button)

	_scroll = ScrollContainer.new()
	_scroll.name = "PostcardsScroll"
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.follow_focus = true
	content.add_child(_scroll)

	_entries_list = VBoxContainer.new()
	_entries_list.name = "EntriesList"
	_entries_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_entries_list.add_theme_constant_override("separation", 8)
	_scroll.add_child(_entries_list)

	for index: int in range(_entries.size()):
		_build_entry_row(index, _entries[index])
	_refresh_from_profile()
	_refresh_error_queue()


func _make_queue_button(
	node_name: String,
	variation: StringName,
	icon: Texture2D,
	tooltip_key: String,
	handler: Callable
) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.theme_type_variation = variation
	button.icon = icon
	button.custom_minimum_size = Vector2(MIN_TARGET, MIN_TARGET)
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.tooltip_text = tr(tooltip_key)
	button.pressed.connect(handler)
	return button


func _refresh_error_queue() -> void:
	if (
		_error_status_label == null
		or _error_detail_label == null
		or _error_previous_button == null
		or _error_next_button == null
		or _error_dismiss_button == null
	):
		return
	var count: int = _load_errors.size()
	var active_error: PostcardLoadError = active_load_error()
	if count <= 0 or active_error == null:
		_error_status_label.text = tr(KEY_LOAD_ERROR_QUEUE_EMPTY)
		_error_status_label.tooltip_text = _error_status_label.text
		_error_detail_label.text = ""
		_error_detail_label.tooltip_text = ""
		_error_previous_button.visible = false
		_error_next_button.visible = false
		_error_dismiss_button.visible = false
		return
	_error_status_label.text = (
		tr(KEY_LOAD_ERROR_QUEUE_POSITION)
		% [
			_active_load_error_index + 1,
			count,
		]
	)
	_error_status_label.tooltip_text = _error_status_label.text
	_error_detail_label.text = (
		tr(KEY_LOAD_ERROR_QUEUE_ITEM)
		% [
			active_error.path.get_file(),
			tr(active_error.error_key),
		]
	)
	_error_detail_label.tooltip_text = _error_detail_label.text
	var has_multiple: bool = count > 1
	_error_previous_button.visible = true
	_error_next_button.visible = true
	_error_dismiss_button.visible = true
	_error_previous_button.disabled = not has_multiple
	_error_next_button.disabled = not has_multiple
	_error_dismiss_button.disabled = false


func load_errors() -> Array[PostcardLoadError]:
	return _load_errors.duplicate()


func load_error_count() -> int:
	return _load_errors.size()


func active_load_error_index() -> int:
	return _active_load_error_index


func active_load_error_position() -> int:
	if _active_load_error_index < 0:
		return 0
	return _active_load_error_index + 1


func active_load_error() -> PostcardLoadError:
	if _active_load_error_index < 0 or _active_load_error_index >= _load_errors.size():
		return null
	return _load_errors[_active_load_error_index]


func load_error_queue_empty_key() -> String:
	return KEY_LOAD_ERROR_QUEUE_EMPTY


func select_load_error(index: int) -> bool:
	if _load_errors.is_empty():
		_active_load_error_index = -1
		_refresh_error_queue()
		return false
	_active_load_error_index = posmod(index, _load_errors.size())
	_refresh_error_queue()
	return true


func next_load_error() -> bool:
	if _load_errors.is_empty():
		return false
	return select_load_error(_active_load_error_index + 1)


func previous_load_error() -> bool:
	if _load_errors.is_empty():
		return false
	return select_load_error(_active_load_error_index - 1)


func dismiss_load_errors() -> void:
	_load_errors.clear()
	_active_load_error_index = -1
	_refresh_error_queue()


func _on_previous_error_pressed() -> void:
	previous_load_error()
	_wire_focus_neighbors()


func _on_next_error_pressed() -> void:
	next_load_error()
	_wire_focus_neighbors()


func _on_error_dismiss_pressed() -> void:
	play_audio_cue("ui_click")
	var focus_was_in_queue: bool = _queue_controls().has(get_viewport().gui_get_focus_owner())
	dismiss_load_errors()
	_wire_focus_neighbors()
	if focus_was_in_queue and _back_button != null and _back_button.is_visible_in_tree():
		_back_button.grab_focus()


func _queue_controls() -> Array[Control]:
	var controls: Array[Control] = []
	for control: Button in [
		_error_previous_button,
		_error_next_button,
		_error_dismiss_button,
	]:
		if control != null:
			controls.append(control)
	return controls


func _build_entry_row(index: int, entry: Dictionary) -> void:
	var postcard: Variant = entry["postcard"]
	var row := EntryRow.new()
	row.name = "PostcardEntry_%02d" % (index + 1)
	row.set_meta("postcard_id", postcard.id)
	_entries_list.add_child(row)

	var inner := HBoxContainer.new()
	inner.name = "EntryContent"
	inner.add_theme_constant_override("separation", 12)
	row.add_child(inner)
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 12.0
	inner.offset_top = 10.0
	inner.offset_right = -12.0
	inner.offset_bottom = -10.0

	var illustration: Variant = IllustrationScript.new()
	illustration.name = "EntryIllustration"
	illustration.custom_minimum_size = Vector2(64, 64)
	illustration.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	inner.add_child(illustration)

	var locked_stamp := LockedStamp.new()
	locked_stamp.name = "EntryLockedStamp"
	locked_stamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	inner.add_child(locked_stamp)

	var text_column := VBoxContainer.new()
	text_column.name = "EntryText"
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.alignment = BoxContainer.ALIGNMENT_CENTER
	text_column.add_theme_constant_override("separation", 2)
	inner.add_child(text_column)

	var title_label := Label.new()
	title_label.name = "EntryTitle"
	title_label.theme_type_variation = &"BodyLabel"
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.clip_text = true
	title_label.max_lines_visible = 1
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_child(title_label)

	var big_idea_label := Label.new()
	big_idea_label.name = "EntryBigIdea"
	big_idea_label.theme_type_variation = &"BodyLabel"
	big_idea_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	big_idea_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	big_idea_label.clip_text = true
	big_idea_label.max_lines_visible = 1
	big_idea_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_child(big_idea_label)

	var locked_label := Label.new()
	locked_label.name = "EntryLockedLabel"
	locked_label.theme_type_variation = &"SubtleLabel"
	locked_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_child(locked_label)

	row.focus_entered.connect(_on_entry_focus_entered.bind(index))
	entry["row"] = row
	entry["illustration"] = illustration
	entry["locked_stamp"] = locked_stamp
	entry["title_label"] = title_label
	entry["big_idea_label"] = big_idea_label
	entry["locked_label"] = locked_label


func _apply_static_copy() -> void:
	if _title_label != null:
		_title_label.text = tr(KEY_TITLE)
	if _subtitle_label != null:
		_subtitle_label.text = tr(KEY_SUBTITLE)
	if _back_button != null:
		_back_button.text = tr(KEY_BACK)
		_back_button.tooltip_text = tr(KEY_BACK)
	if _error_previous_button != null:
		_error_previous_button.tooltip_text = tr(KEY_ACTION_PREVIOUS_LOAD_ISSUE)
	if _error_next_button != null:
		_error_next_button.tooltip_text = tr(KEY_ACTION_NEXT_LOAD_ISSUE)
	if _error_dismiss_button != null:
		_error_dismiss_button.text = tr(KEY_ACTION_DISMISS_LOAD_ISSUES)
		_error_dismiss_button.tooltip_text = _error_dismiss_button.text
	_refresh_error_queue()
	for entry: Dictionary in _entries:
		var locked_label: Label = entry.get("locked_label")
		if locked_label != null:
			locked_label.text = tr(KEY_LOCKED)


func _refresh_from_profile() -> void:
	var store: Node = _store_node()
	var unlocked_postcards: Array = []
	if store != null:
		unlocked_postcards = store.get_unlocked_postcards()
	for entry: Dictionary in _entries:
		var postcard: Variant = entry["postcard"]
		var unlocked: bool = unlocked_postcards.has(postcard.id)
		var row: EntryRow = entry["row"]
		var illustration: Variant = entry["illustration"]
		var locked_stamp: LockedStamp = entry["locked_stamp"]
		var title_label: Label = entry["title_label"]
		var big_idea_label: Label = entry["big_idea_label"]
		var locked_label: Label = entry["locked_label"]
		row.unlocked = unlocked
		row.set_meta("unlocked", unlocked)
		row.queue_redraw()
		illustration.visible = unlocked
		locked_stamp.visible = not unlocked
		title_label.visible = unlocked
		big_idea_label.visible = unlocked
		locked_label.visible = not unlocked
		if unlocked:
			illustration.set_art_key(postcard.art_key)
			title_label.text = tr(postcard.title_key)
			big_idea_label.text = tr(postcard.big_idea_key)
			big_idea_label.tooltip_text = tr(postcard.big_idea_key)
			title_label.tooltip_text = ""
			locked_label.text = ""
			row.tooltip_text = tr(postcard.title_key)
		else:
			illustration.set_art_key("")
			title_label.text = ""
			big_idea_label.text = ""
			big_idea_label.tooltip_text = ""
			title_label.tooltip_text = ""
			locked_label.text = tr(KEY_LOCKED)
			row.tooltip_text = tr(KEY_LOCKED)


func _store_node() -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/ProfileStore")


func refresh_from_profile() -> void:
	_refresh_from_profile()


func open_page() -> void:
	if visible:
		_refresh_from_profile()
		return
	_focus_before_open = _capture_focus()
	visible = true
	_refresh_from_profile()
	_wire_focus_neighbors()
	if _back_button != null:
		_back_button.grab_focus()


func close_page() -> void:
	if not visible:
		return
	visible = false
	_clear_all_focus_neighbors()
	var restore_target: Control = _focus_before_open
	_focus_before_open = null
	_restore_focus(restore_target)
	closed.emit()


func is_open() -> bool:
	return visible


func request_back() -> void:
	if not visible:
		return
	close_page()
	back_requested.emit()


func entry_count() -> int:
	return _entries.size()


func entry_id_at(index: int) -> String:
	if index < 0 or index >= _entries.size():
		return ""
	return _entries[index]["postcard"].id


func entry_index_by_id(postcard_id: String) -> int:
	for index: int in range(_entries.size()):
		if entry_id_at(index) == postcard_id:
			return index
	return -1


func entry_node_at(index: int) -> Control:
	if index < 0 or index >= _entries.size():
		return null
	return _entries[index]["row"]


func is_entry_unlocked(index: int) -> bool:
	if index < 0 or index >= _entries.size():
		return false
	return bool(_entries[index]["row"].unlocked)


func entry_title_text(index: int) -> String:
	if index < 0 or index >= _entries.size():
		return ""
	return _entries[index]["title_label"].text


func entry_big_idea_text(index: int) -> String:
	if index < 0 or index >= _entries.size():
		return ""
	return _entries[index]["big_idea_label"].text


func entry_art_key(index: int) -> String:
	if index < 0 or index >= _entries.size():
		return ""
	return _entries[index]["illustration"].current_art_key()


func back_button() -> Button:
	return _back_button


func scroll_container() -> ScrollContainer:
	return _scroll


func focus_controls() -> Array[Control]:
	var chain: Array[Control] = []
	if not visible:
		return chain
	if _back_button != null:
		chain.append(_back_button)
	for control: Control in _queue_controls():
		if _is_focusable(control):
			chain.append(control)
	for entry: Dictionary in _entries:
		var row: EntryRow = entry["row"]
		chain.append(row)
	return chain


func _is_focusable(control: Control) -> bool:
	if control == null or not is_instance_valid(control):
		return false
	if not control.is_visible_in_tree():
		return false
	if control.focus_mode == Control.FOCUS_NONE:
		return false
	var button: BaseButton = control as BaseButton
	if button != null and button.disabled:
		return false
	return true


func _capture_focus() -> Control:
	if not is_inside_tree():
		return null
	var owner_control: Control = get_viewport().gui_get_focus_owner()
	if owner_control == null:
		return null
	if owner_control == self or is_ancestor_of(owner_control):
		return null
	return owner_control


func _restore_focus(target: Control) -> void:
	if target == null or not is_instance_valid(target):
		return
	if not target.is_inside_tree() or not target.is_visible_in_tree():
		return
	if target.focus_mode == Control.FOCUS_NONE:
		return
	var button: BaseButton = target as BaseButton
	if button != null and button.disabled:
		return
	target.grab_focus()


func _on_entry_focus_entered(_index: int) -> void:
	pass


## Injects an AudioDirector-compatible node for tests.
func set_audio_director_for_test(director: Node) -> void:
	_audio_override = director


func _audio_director_node() -> Node:
	if _audio_override != null and is_instance_valid(_audio_override):
		return _audio_override
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/AudioDirector")


func play_audio_cue(cue: String) -> void:
	var director: Node = _audio_director_node()
	if director != null and director.has_method("play_cue"):
		director.call("play_cue", cue)


func _on_back_pressed() -> void:
	play_audio_cue("ui_click")
	request_back()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			request_back()


func _wire_focus_neighbors() -> void:
	if not visible:
		_clear_all_focus_neighbors()
		return
	var chain: Array[Control] = focus_controls()
	if chain.is_empty():
		return
	for index: int in range(chain.size()):
		var control: Control = chain[index]
		var previous: Control = chain[(index - 1 + chain.size()) % chain.size()]
		var next: Control = chain[(index + 1) % chain.size()]
		var to_previous: NodePath = control.get_path_to(previous)
		var to_next: NodePath = control.get_path_to(next)
		control.focus_neighbor_top = to_previous
		control.focus_neighbor_left = to_previous
		control.focus_neighbor_bottom = to_next
		control.focus_neighbor_right = to_next
		control.focus_next = to_next
		control.focus_previous = to_previous


func _clear_all_focus_neighbors() -> void:
	var controls: Array[Control] = []
	if _back_button != null:
		controls.append(_back_button)
	controls.append_array(_queue_controls())
	for entry: Dictionary in _entries:
		var row: EntryRow = entry["row"]
		controls.append(row)
	for control: Control in controls:
		control.focus_neighbor_top = NodePath("")
		control.focus_neighbor_bottom = NodePath("")
		control.focus_neighbor_left = NodePath("")
		control.focus_neighbor_right = NodePath("")
		control.focus_next = NodePath("")
		control.focus_previous = NodePath("")
