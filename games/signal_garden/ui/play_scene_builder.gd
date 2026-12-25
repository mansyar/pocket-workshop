extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const SgBoardViewScript := preload("res://games/signal_garden/ui/board_view.gd")
const SgGardenShedPageScript := preload("res://games/signal_garden/ui/garden_shed_page.gd")
const SgPostcardsPageScript := preload("res://games/signal_garden/ui/postcards_page.gd")
const STORYBOOK_THEME: Theme = preload("res://common/ui/storybook_theme.tres")


static func _build_interface(scene: SgPlayScene) -> void:
	if scene._interface_built:
		return
	scene._interface_built = true

	var background: TextureRect = TextureRect.new()
	background.name = "Background"
	background.texture = scene._load_texture(scene.ART_UI + "ui_backdrop_desk.png")
	background.position = Vector2.ZERO
	background.size = scene.VIEW_SIZE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scene.add_child(background)

	scene._cards_content = Control.new()
	scene._cards_content.name = "CardsContent"
	scene._cards_content.position = Vector2.ZERO
	scene._cards_content.size = scene.VIEW_SIZE
	scene._cards_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.add_child(scene._cards_content)

	scene._hero_garden = Control.new()
	scene._hero_garden.name = "HeroGarden"
	scene._hero_garden.position = scene.HERO_GARDEN_RECT.position
	scene._hero_garden.size = scene.HERO_GARDEN_RECT.size
	scene._hero_garden.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._cards_content.add_child(scene._hero_garden)

	scene._workbench = Control.new()
	scene._workbench.name = "Workbench"
	scene._workbench.position = scene.WORKBENCH_RECT.position
	scene._workbench.size = scene.WORKBENCH_RECT.size
	scene._workbench.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._cards_content.add_child(scene._workbench)

	scene._build_board_area()
	scene._build_status_row()
	scene._build_nav_row()
	scene._build_header_panel()
	scene._build_tray_panel()
	scene._build_completion_panel()
	scene._build_context_row()
	scene._build_action_row()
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
	scene._board_header = Control.new()
	scene._board_header.name = "BoardHeader"
	scene._board_header.position = Vector2.ZERO
	scene._board_header.size = Vector2(312, 44)
	scene._board_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._hero_garden.add_child(scene._board_header)

	var header_bg: NinePatchRect = NinePatchRect.new()
	header_bg.name = "BoardHeaderBg"
	header_bg.texture = scene._load_texture(scene.ART_UI + "ui_card_header.png")
	header_bg.patch_margin_left = 16
	header_bg.patch_margin_top = 12
	header_bg.patch_margin_right = 16
	header_bg.patch_margin_bottom = 12
	header_bg.position = Vector2(4, 2)
	header_bg.size = Vector2(304, 40)
	header_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	header_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._board_header.add_child(header_bg)

	var header_row: HBoxContainer = HBoxContainer.new()
	header_row.name = "BoardHeaderRow"
	header_row.position = Vector2.ZERO
	header_row.size = Vector2(312, 44)
	header_row.add_theme_constant_override("separation", 4)
	header_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._board_header.add_child(header_row)

	scene._prev_button = scene._make_button(
		"PreviousCardButton", "IconButton", "", scene.ART_UI + "ui_icon_prev.png", false
	)
	scene._prev_button.custom_minimum_size = Vector2(44, 44)
	scene._prev_button.add_theme_constant_override("h_separation", 0)
	header_row.add_child(scene._prev_button)

	scene._prev_seed_button = scene._make_button(
		"PreviousSeedButton", "IconButton", "", scene.ART_UI + "ui_icon_prev.png", false
	)
	scene._prev_seed_button.custom_minimum_size = Vector2(44, 44)
	scene._prev_seed_button.add_theme_constant_override("h_separation", 0)
	scene._prev_seed_button.visible = false
	scene._prev_seed_button.disabled = true
	header_row.add_child(scene._prev_seed_button)

	var title_box: VBoxContainer = VBoxContainer.new()
	title_box.name = "BoardTitleBox"
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.size_flags_vertical = Control.SIZE_FILL
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", -2)
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_row.add_child(title_box)

	scene._title_label = scene._make_label("TitleLabel", "HeadingLabel")
	scene._title_label.add_theme_font_size_override("font_size", 16)
	scene._title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scene._title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._title_label.clip_text = true
	scene._title_label.max_lines_visible = 1
	title_box.add_child(scene._title_label)

	scene._progress_label = scene._make_label("ProgressLabel", "SubtleLabel")
	scene._progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scene._progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._progress_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._progress_label.clip_text = true
	scene._progress_label.max_lines_visible = 1
	title_box.add_child(scene._progress_label)

	scene._next_button = scene._make_button(
		"NextCardButton", "IconButton", "", scene.ART_UI + "ui_icon_next.png", false
	)
	scene._next_button.custom_minimum_size = Vector2(44, 44)
	scene._next_button.add_theme_constant_override("h_separation", 0)
	header_row.add_child(scene._next_button)

	scene._next_seed_button = scene._make_button(
		"NextSeedButton", "IconButton", "", scene.ART_UI + "ui_icon_next.png", false
	)
	scene._next_seed_button.custom_minimum_size = Vector2(44, 44)
	scene._next_seed_button.add_theme_constant_override("h_separation", 0)
	scene._next_seed_button.visible = false
	scene._next_seed_button.disabled = true
	header_row.add_child(scene._next_seed_button)

	scene._board_view = SgBoardViewScript.new()
	scene._board_view.name = "BoardView"
	scene._board_view.position = Vector2(8, 44)
	scene._board_view.size = scene.BOARD_VIEW_SIZE
	scene._hero_garden.add_child(scene._board_view)
	scene._board_view.cell_clicked.connect(scene._on_board_cell_clicked)


static func _build_context_row(scene: SgPlayScene) -> void:
	scene._context_row = HBoxContainer.new()
	scene._context_row.name = "ContextRow"
	scene._context_row.position = Vector2(0, 236)
	scene._context_row.size = Vector2(288, 44)
	scene._context_row.add_theme_constant_override("separation", 6)
	scene._workbench.add_child(scene._context_row)

	scene._rotate_button = scene._make_button(
		"RotateButton", "IconButton", "", scene.ART_UI + "ui_icon_rotate.png", false
	)
	scene._rotate_button.custom_minimum_size = Vector2(44, 44)
	scene._rotate_button.add_theme_constant_override("h_separation", 0)
	scene._context_row.add_child(scene._rotate_button)

	scene._remove_button = scene._make_button(
		"RemoveButton", "IconButton", "", scene.ART_UI + "ui_icon_remove.png", false
	)
	scene._remove_button.custom_minimum_size = Vector2(44, 44)
	scene._remove_button.add_theme_constant_override("h_separation", 0)
	scene._context_row.add_child(scene._remove_button)

	scene._context_button = scene._make_button("ContextButton", "IconButton", "", "", false)
	scene._context_button.custom_minimum_size = Vector2(44, 44)
	scene._context_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._context_button.clip_text = true
	scene._context_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._context_button.visible = false
	scene._context_row.add_child(scene._context_button)


static func _build_header_panel(scene: SgPlayScene) -> void:
	scene._header_panel = PanelContainer.new()
	scene._header_panel.name = "HeaderPanel"
	scene._header_panel.theme_type_variation = "HeaderPanel"
	scene._header_panel.position = Vector2(0, 48)
	scene._header_panel.size = Vector2(288, 76)
	scene._workbench.add_child(scene._header_panel)
	_apply_panel_content_margins(scene._header_panel, "HeaderPanel", 12.0, 6.0, 12.0, 6.0)

	var content: VBoxContainer = VBoxContainer.new()
	content.name = "HeaderContent"
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 2)
	scene._header_panel.add_child(content)

	scene._goal_label = scene._make_label("GoalLabel", "BodyLabel")
	scene._goal_label.add_theme_constant_override("line_spacing", 0)
	scene._goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._goal_label.custom_minimum_size = Vector2(240, 20)
	scene._goal_label.max_lines_visible = 2
	scene._goal_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scene._goal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._goal_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._goal_label.clip_text = true
	content.add_child(scene._goal_label)

	scene._constraint_row = HBoxContainer.new()
	scene._constraint_row.name = "ConstraintRow"
	scene._constraint_row.custom_minimum_size = Vector2(0, 20)
	scene._constraint_row.add_theme_constant_override("separation", 4)
	content.add_child(scene._constraint_row)
	scene._constraint_keep_icon = scene._make_icon(
		"ConstraintKeepIcon", scene.ART_UI + "ui_icon_lock.png", Vector2(16, 16)
	)
	scene._constraint_row.add_child(scene._constraint_keep_icon)
	scene._constraint_keep_label = scene._make_label("ConstraintKeepLabel", "SubtleLabel")
	scene._constraint_keep_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._constraint_row.add_child(scene._constraint_keep_label)
	var spacer: Control = Control.new()
	spacer.name = "ConstraintSpacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._constraint_row.add_child(spacer)
	scene._constraint_max_icon = scene._make_icon(
		"ConstraintMaxIcon", scene.ART_UI + "ui_icon_cards.png", Vector2(16, 16)
	)
	scene._constraint_row.add_child(scene._constraint_max_icon)
	scene._constraint_max_label = scene._make_label("ConstraintMaxLabel", "SubtleLabel")
	scene._constraint_max_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._constraint_row.add_child(scene._constraint_max_label)


static func _build_tray_panel(scene: SgPlayScene) -> void:
	scene._tray_panel = PanelContainer.new()
	scene._tray_panel.name = "TrayPanel"
	scene._tray_panel.theme_type_variation = "TrayPanel"
	scene._tray_panel.position = Vector2(0, 128)
	scene._tray_panel.size = Vector2(288, 104)
	scene._workbench.add_child(scene._tray_panel)
	_apply_panel_content_margins(scene._tray_panel, "TrayPanel", 8.0, 6.0, 8.0, 6.0)

	scene._tray_center = CenterContainer.new()
	scene._tray_center.name = "TrayCenter"
	scene._tray_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._tray_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scene._tray_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._tray_panel.add_child(scene._tray_center)

	scene._tray_row = GridContainer.new()
	scene._tray_row.name = "TrayRow"
	scene._tray_row.columns = 4
	scene._tray_row.add_theme_constant_override("h_separation", 8)
	scene._tray_row.add_theme_constant_override("v_separation", 4)
	scene._tray_center.add_child(scene._tray_row)


static func _build_action_row(scene: SgPlayScene) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "ActionRow"
	row.position = Vector2(0, 284)
	row.size = Vector2(288, 44)
	row.add_theme_constant_override("separation", 4)
	scene._workbench.add_child(row)

	scene._grow_button = scene._make_button("GrowButton", "GrowButton", "", "", false)
	scene._grow_button.custom_minimum_size = Vector2(120, 44)
	scene._grow_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._grow_button.clip_text = true
	scene._grow_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._grow_button.add_theme_font_size_override("font_size", 16)
	_apply_button_content_margins(scene._grow_button, "GrowButton", 44.0, 8.0, 10.0, 10.0)
	row.add_child(scene._grow_button)

	scene._undo_button = scene._make_button(
		"UndoButton", "IconButton", "", scene.ART_UI + "ui_icon_undo.png", false
	)
	scene._undo_button.custom_minimum_size = Vector2(44, 44)
	scene._undo_button.add_theme_constant_override("h_separation", 0)
	row.add_child(scene._undo_button)

	scene._reset_button = scene._make_button(
		"ResetButton", "IconButton", "", scene.ART_UI + "ui_icon_reset.png", false
	)
	scene._reset_button.custom_minimum_size = Vector2(44, 44)
	scene._reset_button.add_theme_constant_override("h_separation", 0)
	row.add_child(scene._reset_button)

	scene._hint_button = scene._make_button(
		"HintButton", "IconButton", "", scene.ART_UI + "ui_icon_hint.png"
	)
	scene._hint_button.custom_minimum_size = Vector2(44, 44)
	scene._hint_button.add_theme_constant_override("h_separation", 0)
	row.add_child(scene._hint_button)


static func _build_status_row(scene: SgPlayScene) -> void:
	scene._status_row = HBoxContainer.new()
	scene._status_row.name = "StatusRow"
	scene._status_row.position = Vector2(8, 308)
	scene._status_row.size = Vector2(296, 20)
	scene._status_row.add_theme_constant_override("separation", 6)
	scene._status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._hero_garden.add_child(scene._status_row)

	scene._status_label = scene._make_label("StatusLabel", "BodyLabel")
	scene._status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._status_label.size_flags_vertical = Control.SIZE_FILL
	scene._status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene._status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._status_label.clip_text = true
	scene._status_label.max_lines_visible = 1
	scene._status_row.add_child(scene._status_label)

	scene._side_info = HBoxContainer.new()
	scene._side_info.name = "SideInfo"
	scene._side_info.add_theme_constant_override("separation", 6)
	scene._side_info.size_flags_horizontal = Control.SIZE_SHRINK_END
	scene._side_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene._status_row.add_child(scene._side_info)

	scene._tick_label = scene._make_label("TickLabel", "SubtleLabel")
	scene._tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scene._tick_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._tick_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene._tick_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._tick_label.clip_text = true
	scene._side_info.add_child(scene._tick_label)

	scene._selection_label = scene._make_label("SelectionLabel", "SubtleLabel")
	scene._selection_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scene._selection_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._selection_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene._selection_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._selection_label.clip_text = true
	scene._selection_label.custom_minimum_size = Vector2(0, 20)
	scene._side_info.add_child(scene._selection_label)


static func _build_completion_panel(scene: SgPlayScene) -> void:
	scene._completion_panel = PanelContainer.new()
	scene._completion_panel.name = "CompletionPanel"
	scene._completion_panel.theme_type_variation = "CompletionPanel"
	scene._completion_panel.position = Vector2(0, 48)
	scene._completion_panel.size = Vector2(288, 128)
	scene._completion_panel.focus_mode = Control.FOCUS_ALL
	scene._completion_panel.visible = false
	scene._workbench.add_child(scene._completion_panel)
	_apply_panel_content_margins(scene._completion_panel, "CompletionPanel", 12.0, 8.0, 12.0, 8.0)

	var content: VBoxContainer = VBoxContainer.new()
	content.name = "CompletionContent"
	content.add_theme_constant_override("separation", 4)
	scene._completion_panel.add_child(content)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.name = "CompletionTitleRow"
	title_row.add_theme_constant_override("separation", 4)
	content.add_child(title_row)

	scene._completion_title = scene._make_label("CompletionTitle", "HeadingLabel")
	scene._completion_title.add_theme_font_size_override("font_size", 16)
	scene._completion_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._completion_title.clip_text = true
	scene._completion_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_row.add_child(scene._completion_title)

	scene._completion_postcard_saved = scene._make_label(
		"CompletionPostcardSavedLabel", "SubtleLabel"
	)
	scene._completion_postcard_saved.size_flags_horizontal = Control.SIZE_SHRINK_END
	scene._completion_postcard_saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scene._completion_postcard_saved.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._completion_postcard_saved.clip_text = true
	scene._completion_postcard_saved.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_row.add_child(scene._completion_postcard_saved)

	scene._completion_note = scene._make_label("CompletionNote", "BodyLabel")
	scene._completion_note.add_theme_constant_override("line_spacing", 0)
	scene._completion_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._completion_note.custom_minimum_size = Vector2(240, 40)
	scene._completion_note.max_lines_visible = 2
	scene._completion_note.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scene._completion_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	content.add_child(scene._completion_note)

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.name = "CompletionButtons"
	buttons.add_theme_constant_override("separation", 6)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	content.add_child(buttons)

	scene._completion_postcards_button = scene._make_button(
		"CompletionPostcardsButton", "SecondaryButton", "", scene.ART_UI + "ui_icon_postcards.png"
	)
	scene._completion_postcards_button.custom_minimum_size = Vector2(44, 44)
	scene._completion_postcards_button.add_theme_constant_override("h_separation", 0)
	_apply_button_content_margins(
		scene._completion_postcards_button, "SecondaryButton", 6.0, 10.0, 6.0, 10.0
	)
	scene._completion_postcards_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.add_child(scene._completion_postcards_button)

	scene._next_card_button = scene._make_button(
		"CompletionNextCardButton", "PrimaryButton", "", scene.ART_UI + "ui_icon_next.png", false
	)
	scene._next_card_button.custom_minimum_size = Vector2(44, 44)
	scene._next_card_button.add_theme_constant_override("h_separation", 0)
	_apply_button_content_margins(scene._next_card_button, "PrimaryButton", 6.0, 10.0, 6.0, 10.0)
	scene._next_card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.add_child(scene._next_card_button)


static func _build_nav_row(scene: SgPlayScene) -> void:
	scene._nav_row = HBoxContainer.new()
	scene._nav_row.name = "NavRow"
	scene._nav_row.position = Vector2(0, 0)
	scene._nav_row.size = Vector2(288, 44)
	scene._nav_row.add_theme_constant_override("separation", 4)
	scene._workbench.add_child(scene._nav_row)

	scene._cards_tab = scene._make_button(
		"CardsTab", "TabButton", "", scene.ART_UI + "ui_icon_cards.png"
	)
	scene._cards_tab.toggle_mode = true
	scene._cards_tab.custom_minimum_size = Vector2(82, 44)
	scene._cards_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._cards_tab.size_flags_stretch_ratio = 0.85
	scene._cards_tab.clip_text = true
	scene._cards_tab.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._cards_tab.add_theme_constant_override("h_separation", 3)
	scene._cards_tab.add_theme_constant_override("icon_max_width", 16)
	_apply_button_content_margins(scene._cards_tab, "TabButton", 6.0, 10.0, 6.0, 10.0)
	scene._nav_row.add_child(scene._cards_tab)

	scene._sandbox_tab = scene._make_button(
		"SandboxTab", "TabButton", "", scene.ART_UI + "ui_icon_sandbox.png"
	)
	scene._sandbox_tab.toggle_mode = true
	scene._sandbox_tab.custom_minimum_size = Vector2(102, 44)
	scene._sandbox_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._sandbox_tab.size_flags_stretch_ratio = 1.15
	scene._sandbox_tab.clip_text = true
	scene._sandbox_tab.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._sandbox_tab.add_theme_constant_override("h_separation", 3)
	scene._sandbox_tab.add_theme_constant_override("icon_max_width", 16)
	_apply_button_content_margins(scene._sandbox_tab, "TabButton", 6.0, 10.0, 6.0, 10.0)
	scene._nav_row.add_child(scene._sandbox_tab)

	scene._postcards_button = scene._make_button(
		"PostcardsButton", "IconButton", "", scene.ART_UI + "ui_icon_postcards.png"
	)
	scene._postcards_button.custom_minimum_size = Vector2(44, 44)
	scene._postcards_button.add_theme_constant_override("h_separation", 0)
	scene._nav_row.add_child(scene._postcards_button)

	scene._garden_shed_button = scene._make_button(
		"GardenShedButton", "IconButton", "", scene.ART_UI + "ui_icon_garden_shed.png"
	)
	scene._garden_shed_button.custom_minimum_size = Vector2(44, 44)
	scene._garden_shed_button.add_theme_constant_override("h_separation", 0)
	scene._nav_row.add_child(scene._garden_shed_button)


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
	dim.color = Color(WarmGardenPalette.INK, 0.7)
	dim.position = Vector2.ZERO
	dim.size = scene.VIEW_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	scene._seed_overlay.add_child(dim)
	scene._seed_panel = PanelContainer.new()
	scene._seed_panel.name = "SeedNotePanel"
	scene._seed_panel.theme_type_variation = "SeedNotePanel"
	scene._seed_panel.position = scene.SEED_NOTE_RECT.position
	scene._seed_panel.size = scene.SEED_NOTE_RECT.size
	scene._seed_overlay.add_child(scene._seed_panel)
	_apply_panel_content_margins(scene._seed_panel, "SeedNotePanel", 14.0, 10.0, 14.0, 10.0)
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "SeedContent"
	content.add_theme_constant_override("separation", 4)
	scene._seed_panel.add_child(content)
	var header_row: HBoxContainer = HBoxContainer.new()
	header_row.name = "SeedHeaderRow"
	header_row.add_theme_constant_override("separation", 8)
	content.add_child(header_row)
	var header_text: VBoxContainer = VBoxContainer.new()
	header_text.name = "SeedHeaderText"
	header_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_text.alignment = BoxContainer.ALIGNMENT_CENTER
	header_text.add_theme_constant_override("separation", 0)
	header_row.add_child(header_text)
	scene._seed_title = scene._make_label("SeedTitle", "HeadingLabel")
	scene._seed_title.add_theme_font_size_override("font_size", 16)
	scene._seed_title.add_theme_constant_override("line_spacing", 0)
	header_text.add_child(scene._seed_title)
	scene._hint_icon_label = scene._make_label("HintIconLabel", "SubtleLabel")
	scene._hint_icon_label.add_theme_constant_override("line_spacing", 0)
	header_text.add_child(scene._hint_icon_label)
	scene._seed_close_button = scene._make_button("SeedCloseButton", "SecondaryButton", "")
	scene._seed_close_button.custom_minimum_size = Vector2(88, 44)
	_apply_button_content_margins(
		scene._seed_close_button, "SecondaryButton", 14.0, 8.0, 14.0, 10.0
	)
	scene._seed_close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	scene._seed_close_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header_row.add_child(scene._seed_close_button)
	var body_row: HBoxContainer = HBoxContainer.new()
	body_row.name = "SeedBodyRow"
	body_row.add_theme_constant_override("separation", 8)
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(body_row)
	scene._hint_pictogram = TextureRect.new()
	scene._hint_pictogram.name = "HintPictogram"
	scene._hint_pictogram.custom_minimum_size = Vector2(64, 64)
	scene._hint_pictogram.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	scene._hint_pictogram.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene._hint_pictogram.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	scene._hint_pictogram.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body_row.add_child(scene._hint_pictogram)
	scene._hint_text_label = scene._make_label("HintTextLabel", "BodyLabel")
	scene._hint_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._hint_text_label.add_theme_constant_override("line_spacing", 0)
	scene._hint_text_label.custom_minimum_size = Vector2(180, 40)
	scene._hint_text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene._hint_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scene._hint_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene._hint_text_label.max_lines_visible = 5
	scene._hint_text_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	body_row.add_child(scene._hint_text_label)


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
	dim.color = Color(WarmGardenPalette.INK, 0.7)
	dim.position = Vector2.ZERO
	dim.size = scene.VIEW_SIZE
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	scene._error_overlay.add_child(dim)
	scene._error_panel = PanelContainer.new()
	scene._error_panel.name = "ErrorPanel"
	scene._error_panel.theme_type_variation = "ErrorPanel"
	scene._error_panel.position = Vector2(120, 80)
	scene._error_panel.size = Vector2(400, 200)
	scene._error_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	scene._error_panel.focus_mode = Control.FOCUS_ALL
	scene._error_overlay.add_child(scene._error_panel)
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "ErrorContent"
	content.add_theme_constant_override("separation", 4)
	scene._error_panel.add_child(content)
	scene._error_message_label = scene._make_label("ErrorMessageLabel", "BodyLabel")
	scene._error_message_label.add_theme_constant_override("line_spacing", 0)
	scene._error_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._error_message_label.custom_minimum_size = Vector2(340, 36)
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
	scene._error_detail_label.add_theme_constant_override("line_spacing", 0)
	scene._error_detail_label.custom_minimum_size = Vector2(340, 40)
	scene._error_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene._error_detail_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	scene._error_detail_label.max_lines_visible = 2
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
	scene._error_continue_button = scene._make_button(
		"ErrorContinueButton", "SecondaryButton", "", "", false
	)
	scene._error_continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	queue_row.add_child(scene._error_continue_button)


static func _make_label(node_name: String, variation: String) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.theme_type_variation = variation
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func _make_icon(
	scene: SgPlayScene,
	node_name: String,
	texture_path: String,
	icon_size: Vector2 = Vector2(20, 20)
) -> TextureRect:
	var icon: TextureRect = TextureRect.new()
	icon.name = node_name
	icon.custom_minimum_size = icon_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = scene._load_texture(texture_path)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


static func _make_button(
	scene: SgPlayScene,
	node_name: String,
	variation: String,
	text: String,
	icon_path: String = "",
	connect_ui_click: bool = true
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
	if connect_ui_click:
		button.pressed.connect(scene._on_ui_button_pressed)
	return button


static func _apply_panel_content_margins(
	panel: PanelContainer, variation: String, left: float, top: float, right: float, bottom: float
) -> void:
	if STORYBOOK_THEME == null:
		return
	var base_box: StyleBox = STORYBOOK_THEME.get_stylebox("panel", variation)
	if base_box == null:
		return
	var copy: StyleBox = base_box.duplicate()
	copy.content_margin_left = left
	copy.content_margin_top = top
	copy.content_margin_right = right
	copy.content_margin_bottom = bottom
	panel.add_theme_stylebox_override("panel", copy)


static func _apply_button_content_margins(
	button: Button, variation: String, left: float, top: float, right: float, bottom: float
) -> void:
	if STORYBOOK_THEME == null:
		return
	for state: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		if not STORYBOOK_THEME.has_stylebox(state, variation):
			continue
		var base_box: StyleBox = STORYBOOK_THEME.get_stylebox(state, variation)
		if base_box == null:
			continue
		var copy: StyleBox = base_box.duplicate()
		copy.content_margin_left = left
		copy.content_margin_top = top
		copy.content_margin_right = right
		copy.content_margin_bottom = bottom
		button.add_theme_stylebox_override(state, copy)
