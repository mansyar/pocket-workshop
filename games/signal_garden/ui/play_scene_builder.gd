extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const SgBoardViewScript := preload("res://games/signal_garden/ui/board_view.gd")
const SgGardenShedPageScript := preload("res://games/signal_garden/ui/garden_shed_page.gd")
const SgPostcardsPageScript := preload("res://games/signal_garden/ui/postcards_page.gd")


static func _build_interface(scene: SgPlayScene) -> void:
	if scene._interface_built:
		return
	scene._interface_built = true

	var background: ColorRect = ColorRect.new()
	background.name = "Background"
	background.color = WarmGardenPalette.CREAM_SHADOW
	background.position = Vector2.ZERO
	background.size = scene.VIEW_SIZE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.add_child(background)

	scene._cards_content = Control.new()
	scene._cards_content.name = "CardsContent"
	scene._cards_content.position = Vector2.ZERO
	scene._cards_content.size = scene.VIEW_SIZE
	scene._cards_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.add_child(scene._cards_content)

	scene._build_board_area()
	scene._build_header_panel()
	scene._build_tray_panel()
	scene._build_action_row()
	scene._build_status_row()
	scene._build_completion_panel()
	scene._build_nav_row()
	scene._build_seed_overlay()
	scene._build_error_overlay()
	scene._build_overlay_pages()

	scene._playback_timer = Timer.new()
	scene._playback_timer.name = "PlaybackTimer"
	scene._playback_timer.wait_time = scene.TIMER_WAIT
	scene._playback_timer.one_shot = false
	scene._playback_timer.autostart = false
	scene.add_child(scene._playback_timer)
	scene._playback_timer.timeout.connect(scene._on_playback_timer_timeout)

	scene._wire_button_signals()
	scene._apply_static_copy()


static func _build_overlay_pages(scene: SgPlayScene) -> void:
	scene._garden_shed_page = SgGardenShedPageScript.new()
	scene._garden_shed_page.name = "GardenShedPage"
	scene.add_child(scene._garden_shed_page)
	scene._garden_shed_page.resume_requested.connect(scene._on_shed_resume_requested)
	scene._garden_shed_page.back_requested.connect(scene._on_shed_back_requested)
	scene._garden_shed_page.reset_confirmed.connect(scene._on_reset_confirmed)
	scene._postcards_page = SgPostcardsPageScript.new()
	scene._postcards_page.name = "PostcardsPage"
	scene.add_child(scene._postcards_page)
	scene._postcards_page.back_requested.connect(scene._on_postcards_back_requested)


static func _build_board_area(scene: SgPlayScene) -> void:
	scene._board_view = SgBoardViewScript.new()
	scene._board_view.name = "BoardView"
	scene._board_view.position = Vector2(16, 16)
	scene._board_view.size = scene.BOARD_VIEW_SIZE
	scene._cards_content.add_child(scene._board_view)
	scene._board_view.cell_clicked.connect(scene._on_board_cell_clicked)

	var row_one: HBoxContainer = HBoxContainer.new()
	row_one.name = "BoardActionRow1"
	row_one.position = Vector2(16, 232)
	row_one.size = Vector2(224, 54)
	row_one.add_theme_constant_override("separation", 4)
	scene._cards_content.add_child(row_one)
	scene._rotate_button = scene._make_button(
		"RotateButton", "IconButton", "", scene.ART_UI + "ui_icon_rotate.png"
	)
	scene._remove_button = scene._make_button(
		"RemoveButton", "IconButton", "", scene.ART_UI + "ui_icon_remove.png"
	)
	row_one.add_child(scene._rotate_button)
	row_one.add_child(scene._remove_button)

	var row_two: HBoxContainer = HBoxContainer.new()
	row_two.name = "BoardActionRow2"
	row_two.position = Vector2(16, 288)
	row_two.size = Vector2(224, 54)
	row_two.add_theme_constant_override("separation", 4)
	scene._cards_content.add_child(row_two)
	scene._hint_button = scene._make_button(
		"HintButton", "IconButton", "", scene.ART_UI + "ui_icon_hint.png"
	)
	scene._reset_button = scene._make_button("ResetButton", "IconButton", "")
	row_two.add_child(scene._hint_button)
	row_two.add_child(scene._reset_button)


static func _build_header_panel(scene: SgPlayScene) -> void:
	scene._header_panel = PanelContainer.new()
	scene._header_panel.name = "HeaderPanel"
	scene._header_panel.theme_type_variation = "HeaderPanel"
	scene._header_panel.position = Vector2(248, 72)
	scene._header_panel.size = Vector2(376, 104)
	scene._cards_content.add_child(scene._header_panel)

	var content: VBoxContainer = VBoxContainer.new()
	content.name = "HeaderContent"
	content.add_theme_constant_override("separation", 0)
	scene._header_panel.add_child(content)

	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.name = "HeaderTopRow"
	top_row.add_theme_constant_override("separation", 4)
	content.add_child(top_row)
	scene._title_label = scene._make_label("TitleLabel", "HeadingLabel")
	scene._title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._title_label.clip_text = true
	top_row.add_child(scene._title_label)
	scene._progress_label = scene._make_label("ProgressLabel", "SubtleLabel")
	scene._progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_row.add_child(scene._progress_label)
	scene._prev_seed_button = scene._make_button(
		"PreviousSeedButton", "IconButton", "", scene.ART_UI + "ui_icon_prev.png"
	)
	scene._prev_seed_button.visible = false
	scene._prev_seed_button.disabled = true
	top_row.add_child(scene._prev_seed_button)
	scene._next_seed_button = scene._make_button(
		"NextSeedButton", "IconButton", "", scene.ART_UI + "ui_icon_next.png"
	)
	scene._next_seed_button.visible = false
	scene._next_seed_button.disabled = true
	top_row.add_child(scene._next_seed_button)

	scene._goal_label = scene._make_label("GoalLabel", "BodyLabel")
	scene._goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._goal_label.custom_minimum_size = Vector2(340, 40)
	scene._goal_label.max_lines_visible = 2
	content.add_child(scene._goal_label)

	scene._constraint_row = HBoxContainer.new()
	scene._constraint_row.name = "ConstraintRow"
	scene._constraint_row.custom_minimum_size = Vector2(0, 20)
	scene._constraint_row.add_theme_constant_override("separation", 4)
	content.add_child(scene._constraint_row)
	scene._constraint_keep_icon = scene._make_icon(
		"ConstraintKeepIcon", scene.ART_UI + "ui_icon_lock.png"
	)
	scene._constraint_row.add_child(scene._constraint_keep_icon)
	scene._constraint_keep_label = scene._make_label("ConstraintKeepLabel", "SubtleLabel")
	scene._constraint_row.add_child(scene._constraint_keep_label)
	var spacer: Control = Control.new()
	spacer.name = "ConstraintSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._constraint_row.add_child(spacer)
	scene._constraint_max_icon = scene._make_icon(
		"ConstraintMaxIcon", scene.ART_UI + "ui_icon_cards.png"
	)
	scene._constraint_row.add_child(scene._constraint_max_icon)
	scene._constraint_max_label = scene._make_label("ConstraintMaxLabel", "SubtleLabel")
	scene._constraint_row.add_child(scene._constraint_max_label)


static func _build_tray_panel(scene: SgPlayScene) -> void:
	scene._tray_panel = PanelContainer.new()
	scene._tray_panel.name = "TrayPanel"
	scene._tray_panel.theme_type_variation = "TrayPanel"
	scene._tray_panel.position = Vector2(248, 176)
	scene._tray_panel.size = Vector2(376, 56)
	scene._cards_content.add_child(scene._tray_panel)
	scene._tray_row = HBoxContainer.new()
	scene._tray_row.name = "TrayRow"
	scene._tray_row.alignment = BoxContainer.ALIGNMENT_CENTER
	# Zero separation keeps eight 44px slots inside the 360px panel content width.
	scene._tray_row.add_theme_constant_override("separation", 0)
	scene._tray_panel.add_child(scene._tray_row)


static func _build_action_row(scene: SgPlayScene) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "ActionRow"
	row.position = Vector2(248, 232)
	row.size = Vector2(376, 44)
	row.add_theme_constant_override("separation", 2)
	scene._cards_content.add_child(row)
	scene._grow_button = scene._make_button("GrowButton", "GrowButton", "")
	scene._grow_button.custom_minimum_size = Vector2(64, 44)
	scene._undo_button = scene._make_button("UndoButton", "IconButton", "")
	scene._undo_button.custom_minimum_size = Vector2(44, 44)
	row.add_child(scene._grow_button)
	row.add_child(scene._undo_button)


static func _build_status_row(scene: SgPlayScene) -> void:
	scene._status_row = HBoxContainer.new()
	scene._status_row.name = "StatusRow"
	scene._status_row.position = Vector2(248, 296)
	scene._status_row.size = Vector2(376, 48)
	scene._status_row.add_theme_constant_override("separation", 4)
	scene._cards_content.add_child(scene._status_row)
	scene._status_label = scene._make_label("StatusLabel", "BodyLabel")
	scene._status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._status_label.size_flags_vertical = Control.SIZE_FILL
	scene._status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._status_label.custom_minimum_size = Vector2(120, 40)
	scene._status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._status_label.max_lines_visible = 3
	scene._status_row.add_child(scene._status_label)
	scene._context_button = scene._make_button("ContextButton", "IconButton", "")
	scene._context_button.custom_minimum_size = Vector2(44, 44)
	scene._context_button.clip_text = true
	scene._context_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._context_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	scene._status_row.add_child(scene._context_button)
	scene._side_info = VBoxContainer.new()
	scene._side_info.name = "SideInfo"
	scene._side_info.add_theme_constant_override("separation", 0)
	scene._side_info.size_flags_horizontal = Control.SIZE_SHRINK_END
	scene._status_row.add_child(scene._side_info)
	scene._tick_label = scene._make_label("TickLabel", "SubtleLabel")
	scene._tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scene._tick_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene._tick_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._tick_label.clip_text = true
	scene._tick_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._side_info.add_child(scene._tick_label)
	scene._selection_label = scene._make_label("SelectionLabel", "SubtleLabel")
	scene._selection_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scene._selection_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene._selection_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._selection_label.clip_text = true
	scene._selection_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._side_info.add_child(scene._selection_label)


static func _build_completion_panel(scene: SgPlayScene) -> void:
	scene._completion_panel = PanelContainer.new()
	scene._completion_panel.name = "CompletionPanel"
	scene._completion_panel.theme_type_variation = "CompletionPanel"
	scene._completion_panel.position = Vector2(232, 72)
	scene._completion_panel.size = Vector2(392, 112)
	scene._completion_panel.focus_mode = Control.FOCUS_ALL
	scene._completion_panel.visible = false
	scene._cards_content.add_child(scene._completion_panel)
	var content: HBoxContainer = HBoxContainer.new()
	content.name = "CompletionContent"
	content.add_theme_constant_override("separation", 2)
	scene._completion_panel.add_child(content)
	var text_column: VBoxContainer = VBoxContainer.new()
	text_column.name = "CompletionText"
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 0)
	content.add_child(text_column)
	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.name = "CompletionTitleRow"
	title_row.add_theme_constant_override("separation", 4)
	text_column.add_child(title_row)
	scene._completion_title = scene._make_label("CompletionTitle", "HeadingLabel")
	scene._completion_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(scene._completion_title)
	scene._completion_postcard_saved = scene._make_label(
		"CompletionPostcardSavedLabel", "SubtleLabel"
	)
	scene._completion_postcard_saved.custom_minimum_size = Vector2(84, 0)
	scene._completion_postcard_saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._completion_postcard_saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scene._completion_postcard_saved.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(scene._completion_postcard_saved)
	scene._completion_note = scene._make_label("CompletionNote", "BodyLabel")
	scene._completion_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._completion_note.custom_minimum_size = Vector2(200, 40)
	scene._completion_note.max_lines_visible = 2
	text_column.add_child(scene._completion_note)
	var buttons: VBoxContainer = VBoxContainer.new()
	buttons.name = "CompletionButtons"
	buttons.add_theme_constant_override("separation", 2)
	buttons.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.add_child(buttons)
	scene._completion_postcards_button = scene._make_button(
		"CompletionPostcardsButton", "SecondaryButton", "", scene.ART_UI + "ui_icon_postcards.png"
	)
	scene._completion_postcards_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.add_child(scene._completion_postcards_button)
	scene._next_card_button = scene._make_button(
		"CompletionNextCardButton", "PrimaryButton", "", scene.ART_UI + "ui_icon_next.png"
	)
	scene._next_card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.add_child(scene._next_card_button)


static func _build_nav_row(scene: SgPlayScene) -> void:
	scene._nav_row = HBoxContainer.new()
	scene._nav_row.name = "NavRow"
	scene._nav_row.position = Vector2(248, 16)
	scene._nav_row.size = Vector2(376, 54)
	scene._nav_row.add_theme_constant_override("separation", 0)
	scene.add_child(scene._nav_row)
	scene._cards_tab = scene._make_button(
		"CardsTab", "TabButton", "", scene.ART_UI + "ui_icon_cards.png"
	)
	scene._cards_tab.toggle_mode = true
	scene._cards_tab.custom_minimum_size = Vector2(44, 44)
	scene._cards_tab.add_theme_constant_override("h_separation", 0)
	scene._cards_tab.add_theme_constant_override("icon_max_width", 14)
	scene._sandbox_tab = scene._make_button(
		"SandboxTab", "TabButton", "", scene.ART_UI + "ui_icon_sandbox.png"
	)
	scene._sandbox_tab.toggle_mode = true
	scene._sandbox_tab.custom_minimum_size = Vector2(44, 44)
	scene._sandbox_tab.add_theme_constant_override("h_separation", 0)
	scene._sandbox_tab.add_theme_constant_override("icon_max_width", 14)
	scene._nav_row.add_child(scene._cards_tab)
	scene._nav_row.add_child(scene._sandbox_tab)
	scene._garden_shed_button = scene._make_button(
		"GardenShedButton", "IconButton", "", scene.ART_UI + "ui_icon_garden_shed.png"
	)
	scene._garden_shed_button.custom_minimum_size = Vector2(44, 44)
	scene._postcards_button = scene._make_button(
		"PostcardsButton", "IconButton", "", scene.ART_UI + "ui_icon_postcards.png"
	)
	scene._postcards_button.custom_minimum_size = Vector2(44, 44)
	scene._nav_row.add_child(scene._garden_shed_button)
	scene._nav_row.add_child(scene._postcards_button)
	var spacer: Control = Control.new()
	spacer.name = "NavSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._nav_row.add_child(spacer)
	scene._prev_button = scene._make_button(
		"PreviousCardButton", "IconButton", "", scene.ART_UI + "ui_icon_prev.png"
	)
	scene._prev_button.custom_minimum_size = Vector2(44, 44)
	scene._next_button = scene._make_button(
		"NextCardButton", "IconButton", "", scene.ART_UI + "ui_icon_next.png"
	)
	scene._next_button.custom_minimum_size = Vector2(44, 44)
	scene._nav_row.add_child(scene._prev_button)
	scene._nav_row.add_child(scene._next_button)

	scene._active_tab_marker = ColorRect.new()
	scene._active_tab_marker.name = "ActiveTabMarker"
	scene._active_tab_marker.color = WarmGardenPalette.GOLD_LIGHT
	scene._active_tab_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._active_tab_marker.position = Vector2(254, 66)
	scene._active_tab_marker.size = Vector2(96, 4)
	scene.add_child(scene._active_tab_marker)
	scene._cards_tab.item_rect_changed.connect(scene._position_active_tab_marker)
	scene._sandbox_tab.item_rect_changed.connect(scene._position_active_tab_marker)


static func _build_seed_overlay(scene: SgPlayScene) -> void:
	scene._seed_overlay = Control.new()
	scene._seed_overlay.name = "SeedNoteOverlay"
	scene._seed_overlay.position = Vector2.ZERO
	scene._seed_overlay.size = scene.VIEW_SIZE
	scene._seed_overlay.visible = false
	scene._seed_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	scene.add_child(scene._seed_overlay)
	var dim: ColorRect = ColorRect.new()
	dim.name = "SeedDim"
	dim.color = Color(WarmGardenPalette.INK, 0.45)
	dim.position = Vector2.ZERO
	dim.size = scene.VIEW_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	scene._seed_overlay.add_child(dim)
	scene._seed_panel = PanelContainer.new()
	scene._seed_panel.name = "SeedNotePanel"
	scene._seed_panel.theme_type_variation = "SeedNotePanel"
	scene._seed_panel.position = Vector2(144, 56)
	scene._seed_panel.size = Vector2(352, 248)
	scene._seed_overlay.add_child(scene._seed_panel)
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "SeedContent"
	content.add_theme_constant_override("separation", 6)
	scene._seed_panel.add_child(content)
	scene._seed_title = scene._make_label("SeedTitle", "HeadingLabel")
	content.add_child(scene._seed_title)
	var body_row: HBoxContainer = HBoxContainer.new()
	body_row.name = "SeedBodyRow"
	body_row.add_theme_constant_override("separation", 8)
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(body_row)
	scene._hint_pictogram = TextureRect.new()
	scene._hint_pictogram.name = "HintPictogram"
	scene._hint_pictogram.custom_minimum_size = Vector2(48, 48)
	scene._hint_pictogram.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene._hint_pictogram.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	body_row.add_child(scene._hint_pictogram)
	var text_column: VBoxContainer = VBoxContainer.new()
	text_column.name = "SeedTextColumn"
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 4)
	body_row.add_child(text_column)
	scene._hint_icon_label = scene._make_label("HintIconLabel", "SubtleLabel")
	text_column.add_child(scene._hint_icon_label)
	scene._hint_text_label = scene._make_label("HintTextLabel", "BodyLabel")
	scene._hint_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._hint_text_label.custom_minimum_size = Vector2(240, 40)
	scene._hint_text_label.max_lines_visible = 4
	text_column.add_child(scene._hint_text_label)
	scene._seed_close_button = scene._make_button("SeedCloseButton", "SecondaryButton", "")
	scene._seed_close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	content.add_child(scene._seed_close_button)


static func _build_error_overlay(scene: SgPlayScene) -> void:
	scene._error_overlay = Control.new()
	scene._error_overlay.name = "ErrorOverlay"
	scene._error_overlay.position = Vector2.ZERO
	scene._error_overlay.size = scene.VIEW_SIZE
	scene._error_overlay.visible = false
	scene._error_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	scene.add_child(scene._error_overlay)
	var dim: ColorRect = ColorRect.new()
	dim.name = "ErrorDim"
	dim.color = Color(WarmGardenPalette.INK, 0.35)
	dim.position = Vector2.ZERO
	dim.size = scene.VIEW_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	scene._error_overlay.add_child(dim)
	scene._error_panel = PanelContainer.new()
	scene._error_panel.name = "ErrorPanel"
	scene._error_panel.theme_type_variation = "ErrorPanel"
	scene._error_panel.position = Vector2(120, 104)
	scene._error_panel.size = Vector2(400, 208)
	scene._error_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	scene._error_panel.focus_mode = Control.FOCUS_ALL
	scene._error_overlay.add_child(scene._error_panel)
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "ErrorContent"
	content.add_theme_constant_override("separation", 4)
	scene._error_panel.add_child(content)
	scene._error_message_label = scene._make_label("ErrorMessageLabel", "BodyLabel")
	scene._error_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._error_message_label.custom_minimum_size = Vector2(340, 40)
	scene._error_message_label.max_lines_visible = 3
	scene._error_message_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scene._error_message_label)
	scene._error_queue_status_label = scene._make_label("ErrorQueueStatusLabel", "SubtleLabel")
	scene._error_queue_status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene._error_queue_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._error_queue_status_label.clip_text = true
	scene._error_queue_status_label.max_lines_visible = 1
	content.add_child(scene._error_queue_status_label)
	scene._error_detail_label = scene._make_label("ErrorDetailLabel", "SubtleLabel")
	scene._error_detail_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene._error_detail_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._error_detail_label.clip_text = true
	scene._error_detail_label.max_lines_visible = 1
	content.add_child(scene._error_detail_label)
	var queue_row: HBoxContainer = HBoxContainer.new()
	queue_row.name = "ErrorQueueRow"
	queue_row.add_theme_constant_override("separation", 4)
	content.add_child(queue_row)
	scene._error_previous_button = scene._make_button(
		"ErrorPreviousButton", "IconButton", "", scene.ART_UI + "ui_icon_prev.png"
	)
	scene._error_previous_button.visible = false
	scene._error_next_button = scene._make_button(
		"ErrorNextButton", "IconButton", "", scene.ART_UI + "ui_icon_next.png"
	)
	scene._error_next_button.visible = false
	queue_row.add_child(scene._error_previous_button)
	queue_row.add_child(scene._error_next_button)
	var spacer: Control = Control.new()
	spacer.name = "ErrorQueueSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_row.add_child(spacer)
	scene._error_continue_button = scene._make_button("ErrorContinueButton", "SecondaryButton", "")
	scene._error_continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	queue_row.add_child(scene._error_continue_button)


static func _make_label(node_name: String, variation: String) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.theme_type_variation = variation
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func _make_icon(scene: SgPlayScene, node_name: String, texture_path: String) -> TextureRect:
	var icon: TextureRect = TextureRect.new()
	icon.name = node_name
	icon.custom_minimum_size = Vector2(20, 20)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = scene._load_texture(texture_path)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


static func _make_button(
	scene: SgPlayScene, node_name: String, variation: String, text: String, icon_path: String = ""
) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.theme_type_variation = variation
	button.text = text
	if icon_path != "":
		button.icon = scene._load_texture(icon_path)
	button.custom_minimum_size = Vector2(44, 44)
	button.focus_mode = Control.FOCUS_ALL
	button.tooltip_text = text
	button.pressed.connect(scene._on_ui_button_pressed)
	return button
