# gdlint: disable=max-public-methods,max-file-lines
extends GdToolsTest

## Phase 3 play scene integration tests: headless scene contract, theme/accessibility,
## controller bindings for editing/playback/hint/completion/error/Sandbox, timers,
## keyboard shortcuts, and externalized copy.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const ControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const BoardViewScript := preload("res://games/signal_garden/ui/board_view.gd")
const SceneScript := preload("res://games/signal_garden/ui/play_scene.gd")
const SceneResource := preload("res://games/signal_garden/ui/play_scene.tscn")
const ThemeResource := preload("res://common/ui/storybook_theme.tres")
const WarmGardenPalette := preload("res://common/ui/warm_garden_palette.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const TEST_PROFILE_PATH: String = "user://sg_play_scene_test_profile.json"

const FIXTURE_CHANNELS: String = "res://tests/fixtures/cards/fixture_channels.json"
const FIXTURE_BASIC: String = "res://tests/fixtures/cards/fixture_basic.json"
const CARD_FIXTURE_01: String = "user://sg_scene_fixture_01.json"
const CARD_FIXTURE_02: String = "user://sg_scene_fixture_02.json"
const CARD_FIXTURE_03: String = "user://sg_scene_fixture_03.json"
const CARD_FIXTURE_04: String = "user://sg_scene_fixture_04.json"
const CARD_FIXTURE_05: String = "user://sg_scene_fixture_05.json"
const ALL_CARD_FIXTURES: Array[String] = [
	CARD_FIXTURE_01, CARD_FIXTURE_02, CARD_FIXTURE_03, CARD_FIXTURE_04
]
const CARD_FIXTURE_FILES: Dictionary = {
	"user://sg_scene_fixture_01.json": "fixture_01_valve",
	"user://sg_scene_fixture_02.json": "fixture_02_channels",
	"user://sg_scene_fixture_03.json": "fixture_03_gate",
	"user://sg_scene_fixture_04.json": "fixture_04_loop",
	"user://sg_scene_fixture_05.json": "fixture_05_twin_bloom",
}
const CARD_FIXTURE_JSON: Dictionary = {
	"fixture_01_valve":
	"""{
  "schema_version": 1,
  "id": "fixture_01_valve",
  "title_key": "CARD_01_TITLE",
  "goal_key": "CARD_01_GOAL",
  "hint": {
    "text_key": "CARD_01_HINT",
    "icon": "hint.valve"
  },
  "postcard_id": "postcard_01_fixture",
  "board": {
    "width": 4,
    "height": 3,
    "blocked": [],
    "sources": [
      {
        "id": "src_water",
        "x": 0,
        "y": 1,
        "channel": "water",
        "sides": [
          "east"
        ]
      }
    ],
    "flowers": [
      {
        "id": "flower_bloom",
        "x": 3,
        "y": 1,
        "required_channels": [
          "water"
        ]
      }
    ],
    "initial_tiles": [
      {
        "x": 1,
        "y": 1,
        "type": "straight",
        "rotation": 1,
        "locked": true,
        "state": {}
      },
      {
        "x": 2,
        "y": 1,
        "type": "valve",
        "rotation": 1,
        "locked": false,
        "state": {
          "valve_open": false
        }
      }
    ]
  },
  "allowed_tiles": [
    "straight",
    "elbow",
    "valve",
    "bridge"
  ],
  "bloom_targets": [
    "flower_bloom"
  ],
  "max_ticks": 24
}""",
	"fixture_02_channels":
	"""{
  "schema_version": 1,
  "id": "fixture_02_channels",
  "title_key": "CARD_02_TITLE",
  "goal_key": "CARD_02_GOAL",
  "hint": {
    "text_key": "CARD_02_HINT",
    "icon": "hint.filter"
  },
  "postcard_id": "postcard_02_fixture",
  "board": {
    "width": 5,
    "height": 3,
    "blocked": [],
    "sources": [
      {
        "id": "src_water",
        "x": 0,
        "y": 1,
        "channel": "water",
        "sides": [
          "east"
        ]
      },
      {
        "id": "src_light",
        "x": 0,
        "y": 0,
        "channel": "light",
        "sides": [
          "east"
        ]
      }
    ],
    "flowers": [
      {
        "id": "flower_rainbow",
        "x": 4,
        "y": 1,
        "required_channels": [
          "water",
          "light"
        ]
      }
    ],
    "initial_tiles": [
      {
        "x": 1,
        "y": 0,
        "type": "straight",
        "rotation": 1,
        "locked": true,
        "state": {}
      },
      {
        "x": 2,
        "y": 0,
        "type": "filter",
        "rotation": 1,
        "locked": false,
        "state": {
          "filter_channel": "water"
        }
      },
      {
        "x": 3,
        "y": 0,
        "type": "delay",
        "rotation": 1,
        "locked": false,
        "state": {}
      },
      {
        "x": 4,
        "y": 0,
        "type": "elbow",
        "rotation": 0,
        "locked": false,
        "state": {}
      },
      {
        "x": 1,
        "y": 1,
        "type": "straight",
        "rotation": 1,
        "locked": true,
        "state": {}
      },
      {
        "x": 2,
        "y": 1,
        "type": "bridge",
        "rotation": 0,
        "locked": false,
        "state": {}
      },
      {
        "x": 3,
        "y": 1,
        "type": "valve",
        "rotation": 1,
        "locked": false,
        "state": {
          "valve_open": false
        }
      }
    ]
  },
  "allowed_tiles": [
    "straight",
    "elbow",
    "bridge",
    "valve",
    "delay",
    "filter"
  ],
  "bloom_targets": [
    "flower_rainbow"
  ],
  "max_ticks": 32
}""",
	"fixture_03_gate":
	"""{
  "schema_version": 1,
  "id": "fixture_03_gate",
  "title_key": "CARD_03_TITLE",
  "goal_key": "CARD_03_GOAL",
  "hint": {
    "text_key": "CARD_03_HINT",
    "icon": "hint.gate"
  },
  "postcard_id": "postcard_03_fixture",
  "board": {
    "width": 5,
    "height": 4,
    "blocked": [
      {
        "x": 1,
        "y": 2
      }
    ],
    "sources": [
      {
        "id": "src_water",
        "x": 4,
        "y": 0,
        "channel": "water",
        "sides": [
          "south",
          "west"
        ]
      }
    ],
    "flowers": [
      {
        "id": "flower_bloom",
        "x": 3,
        "y": 3,
        "required_channels": [
          "water"
        ]
      },
      {
        "id": "flower_sleepy",
        "x": 1,
        "y": 1,
        "required_channels": [
          "water"
        ]
      }
    ],
    "initial_tiles": [
      {
        "x": 3,
        "y": 0,
        "type": "elbow",
        "rotation": 1,
        "locked": true,
        "state": {}
      },
      {
        "x": 4,
        "y": 1,
        "type": "elbow",
        "rotation": 1,
        "locked": false,
        "state": {}
      },
      {
        "x": 3,
        "y": 1,
        "type": "gate",
        "rotation": 0,
        "locked": false,
        "state": {}
      }
    ]
  },
  "allowed_tiles": [
    "straight",
    "elbow",
    "splitter",
    "gate"
  ],
  "bloom_targets": [
    "flower_bloom"
  ],
  "keep_closed": [
    "flower_sleepy"
  ],
  "max_tiles": 3,
  "max_ticks": 32
}""",
	"fixture_04_loop":
	"""{
  "schema_version": 1,
  "id": "fixture_04_loop",
  "title_key": "CARD_04_TITLE",
  "goal_key": "CARD_04_GOAL",
  "hint": {
    "text_key": "CARD_04_HINT",
    "icon": "hint.splitter"
  },
  "postcard_id": "postcard_04_fixture",
  "board": {
    "width": 5,
    "height": 4,
    "blocked": [
      {
        "x": 0,
        "y": 2
      }
    ],
    "sources": [
      {
        "id": "src_water",
        "x": 1,
        "y": 0,
        "channel": "water",
        "sides": [
          "south"
        ]
      }
    ],
    "flowers": [
      {
        "id": "flower_bloom",
        "x": 4,
        "y": 1,
        "required_channels": [
          "water"
        ]
      }
    ],
    "initial_tiles": [
      {
        "x": 1,
        "y": 1,
        "type": "splitter",
        "rotation": 0,
        "locked": false,
        "state": {}
      },
      {
        "x": 2,
        "y": 1,
        "type": "delay",
        "rotation": 0,
        "locked": false,
        "state": {}
      },
      {
        "x": 3,
        "y": 1,
        "type": "splitter",
        "rotation": 0,
        "locked": false,
        "state": {}
      },
      {
        "x": 3,
        "y": 2,
        "type": "elbow",
        "rotation": 0,
        "locked": false,
        "state": {}
      },
      {
        "x": 2,
        "y": 2,
        "type": "bridge",
        "rotation": 0,
        "locked": false,
        "state": {}
      },
      {
        "x": 1,
        "y": 2,
        "type": "elbow",
        "rotation": 0,
        "locked": false,
        "state": {}
      }
    ]
  },
  "allowed_tiles": [
    "elbow",
    "splitter",
    "bridge",
    "delay"
  ],
  "bloom_targets": [
    "flower_bloom"
  ],
  "max_ticks": 12
}""",
	"fixture_05_twin_bloom":
	"""{
  "schema_version": 1,
  "id": "fixture_05_twin_bloom",
  "title_key": "CARD_04_TITLE",
  "goal_key": "CARD_04_GOAL",
  "hint": {
    "text_key": "CARD_04_HINT",
    "icon": "hint.splitter"
  },
  "postcard_id": "postcard_05_fixture",
  "board": {
    "width": 3,
    "height": 3,
    "blocked": [],
    "sources": [
      {
        "id": "src_water",
        "x": 0,
        "y": 1,
        "channel": "water",
        "sides": [
          "east"
        ]
      }
    ],
    "flowers": [
      {
        "id": "flower_north",
        "x": 1,
        "y": 0,
        "required_channels": [
          "water"
        ]
      },
      {
        "id": "flower_east",
        "x": 2,
        "y": 1,
        "required_channels": [
          "water"
        ]
      }
    ],
    "initial_tiles": [
      {
        "x": 1,
        "y": 1,
        "type": "splitter",
        "rotation": 0,
        "locked": false,
        "state": {}
      }
    ]
  },
  "allowed_tiles": [
    "straight",
    "elbow",
    "splitter"
  ],
  "bloom_targets": [
    "flower_north",
    "flower_east"
  ],
  "max_ticks": 12
}""",
}

const REQUIRED_NODES: Array[String] = [
	"Background",
	"CardsContent",
	"HeroGarden",
	"Workbench",
	"BoardHeader",
	"BoardHeaderBg",
	"BoardHeaderRow",
	"BoardView",
	"ContextRow",
	"RotateButton",
	"RemoveButton",
	"HintButton",
	"ResetButton",
	"HeaderPanel",
	"TitleLabel",
	"ProgressLabel",
	"GoalLabel",
	"ConstraintRow",
	"ConstraintKeepIcon",
	"ConstraintKeepLabel",
	"ConstraintMaxIcon",
	"ConstraintMaxLabel",
	"TrayPanel",
	"TrayCenter",
	"TrayRow",
	"ActionRow",
	"GrowButton",
	"UndoButton",
	"ContextButton",
	"StatusRow",
	"StatusLabel",
	"TickLabel",
	"SelectionLabel",
	"CompletionPanel",
	"CompletionTitle",
	"CompletionNote",
	"CompletionNextCardButton",
	"NavRow",
	"CardsTab",
	"SandboxTab",
	"PreviousCardButton",
	"NextCardButton",
	"PreviousSeedButton",
	"NextSeedButton",
	"SeedNoteOverlay",
	"SeedNotePanel",
	"SeedTitle",
	"HintPictogram",
	"HintIconLabel",
	"HintTextLabel",
	"SeedCloseButton",
	"ErrorOverlay",
	"ErrorPanel",
	"ErrorMessageLabel",
	"ErrorContinueButton",
	"PlaybackTimer",
]

const THEME_VARIATIONS: Array[String] = [
	"StorybookPanel",
	"HeaderPanel",
	"TrayPanel",
	"SeedNotePanel",
	"CompletionPanel",
	"ErrorPanel",
	"SandboxPanel",
	"GrowButton",
	"PrimaryButton",
	"SecondaryButton",
	"IconButton",
	"TabButton",
	"SlotButton",
	"HeadingLabel",
	"BodyLabel",
	"SubtleLabel",
]

var _saved_profile_path: String = "user://profile.json"
var _saved_profile_state: Dictionary = {}


func before_each() -> void:
	var store: Node = _store()
	_saved_profile_path = str(store.call("get_profile_path"))
	_saved_profile_state = (store.call("get_profile") as Dictionary).duplicate(true)
	_cleanup_profile_path(TEST_PROFILE_PATH)
	store.call("set_profile_path", TEST_PROFILE_PATH)
	store.call("load_profile")


func after_each() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.gui_release_focus()
	_remove_card_fixtures()
	var store: Node = _store()
	_cleanup_profile_path(TEST_PROFILE_PATH)
	var file: FileAccess = FileAccess.open(TEST_PROFILE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(ProfileSchemaCore.serialize(_saved_profile_state))
		file.close()
	store.call("set_profile_path", TEST_PROFILE_PATH)
	store.call("load_profile")
	_cleanup_profile_path(TEST_PROFILE_PATH)
	store.call("set_profile_path", _saved_profile_path)


func _store() -> Node:
	return get_node("/root/ProfileStore")


func _cleanup_profile_path(path: String) -> void:
	for suffix: String in ["", ".bak", ".tmp"]:
		var target: String = path + suffix
		if FileAccess.file_exists(target):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(target))


func _ensure_card_fixtures() -> void:
	for path: String in CARD_FIXTURE_FILES.keys():
		var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		assert_not_null(file)
		file.store_string(String(CARD_FIXTURE_JSON[CARD_FIXTURE_FILES[path]]))
		file.close()


func _remove_card_fixtures() -> void:
	for path: String in CARD_FIXTURE_FILES.keys():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _new_scene(paths: Array) -> SgPlayScene:
	_ensure_card_fixtures()
	var scene: SgPlayScene = SceneResource.instantiate()
	scene.initialize_for_paths(paths)
	add_child_auto_free(scene)
	_remove_card_fixtures()
	return scene


func _new_default_scene() -> SgPlayScene:
	var scene: SgPlayScene = SceneResource.instantiate()
	add_child_auto_free(scene)
	return scene


func _node(scene: Node, node_name: String) -> Node:
	var found: Node = scene.find_child(node_name, true, false)
	assert_not_null(found, "missing node: " + node_name)
	return found


func _button(scene: Node, node_name: String) -> Button:
	return _node(scene, node_name) as Button


func _label(scene: Node, node_name: String) -> Label:
	return _node(scene, node_name) as Label


func _timer(scene: Node) -> Timer:
	return _node(scene, "PlaybackTimer") as Timer


func _press(scene: Node, node_name: String) -> void:
	_button(scene, node_name).pressed.emit()


func _click_cell(scene: SgPlayScene, cell: Vector2i) -> void:
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var board: BoardState = scene.controller.board()
	var layout: Dictionary = BoardViewScript.compute_layout(
		Vector2i(board.width, board.height), view.size
	)
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = BoardViewScript.cell_center(cell, layout)
	view._gui_input(click)


func _key_event(
	keycode: int,
	ctrl_pressed: bool = false,
	shift_pressed: bool = false,
	alt_pressed: bool = false,
	pressed: bool = true,
	echo: bool = false
) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = keycode
	event.ctrl_pressed = ctrl_pressed
	event.shift_pressed = shift_pressed
	event.alt_pressed = alt_pressed
	event.pressed = pressed
	event.echo = echo
	return event


func _read_translation_templates() -> Dictionary:
	var file: FileAccess = FileAccess.open("res://common/i18n/sg_strings.csv", FileAccess.READ)
	assert_not_null(file)
	var english_by_key: Dictionary = {}
	var templates: Array[RegEx] = []
	if file != null:
		file.get_csv_line()
		while not file.eof_reached():
			var row: PackedStringArray = file.get_csv_line()
			if row.size() < 2:
				continue
			assert_eq(row.size(), 2, "CSV columns for " + row[0].strip_edges())
			var key: String = row[0].strip_edges()
			var english: String = row[1].strip_edges()
			if key == "":
				continue
			english_by_key[key] = english
			var escaped: String = _regex_escape(english)
			escaped = escaped.replace("%d", "[0-9]+")
			escaped = escaped.replace("%s", ".+")
			var regex: RegEx = RegEx.new()
			regex.compile("^" + escaped + "$")
			templates.append(regex)
	return {"english": english_by_key, "templates": templates}


func _regex_escape(value: String) -> String:
	var escaped: String = ""
	for index: int in range(value.length()):
		var ch: String = value[index]
		if "\\^$.|?*+()[]{}".contains(ch):
			escaped += "\\"
		escaped += ch
	return escaped


func _matches_template(templates: Array[RegEx], text: String) -> bool:
	for regex: RegEx in templates:
		if regex.search(text) != null:
			return true
	return false


func _assert_all_visible_copy_is_localized(scene: Node, templates: Array[RegEx]) -> void:
	var labels: Array[Node] = scene.find_children("*", "Label", true, false)
	for node: Node in labels:
		var label: Label = node as Label
		if not label.is_visible_in_tree():
			continue
		if label.text.strip_edges() == "":
			continue
		assert_true(
			_matches_template(templates, label.text),
			"untranslated label %s: %s" % [label.name, label.text]
		)
	var buttons: Array[Node] = scene.find_children("*", "Button", true, false)
	for node: Node in buttons:
		var button: Button = node as Button
		if not button.is_visible_in_tree():
			continue
		if button.text.strip_edges() != "":
			assert_true(
				_matches_template(templates, button.text),
				"untranslated button %s: %s" % [button.name, button.text]
			)
		if button.tooltip_text.strip_edges() != "":
			assert_true(
				_matches_template(templates, button.tooltip_text),
				"untranslated tooltip %s: %s" % [button.name, button.tooltip_text]
			)


func test_scene_loads_headlessly_with_required_nodes_theme_variations_sizes_and_layout() -> void:
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	assert_not_null(scene.controller)
	assert_true(scene is SgPlayScene)
	assert_eq(scene.theme, ThemeResource)
	assert_eq(scene.custom_minimum_size, SceneScript.VIEW_SIZE)
	assert_gte(scene.size.x, SceneScript.VIEW_SIZE.x)
	assert_gte(scene.size.y, SceneScript.VIEW_SIZE.y)
	assert_eq(scene.anchor_right, 1.0)
	assert_eq(scene.anchor_bottom, 1.0)
	for node_name: String in REQUIRED_NODES:
		assert_not_null(_node(scene, node_name), "required node: " + node_name)
	for variation: String in THEME_VARIATIONS:
		assert_ne(
			scene.theme.get_type_variation_base(variation),
			"",
			"theme variation exists: " + variation
		)
	assert_eq(_button(scene, "GrowButton").theme_type_variation, "GrowButton")
	assert_eq(_button(scene, "UndoButton").theme_type_variation, "IconButton")
	assert_eq(_button(scene, "ContextButton").theme_type_variation, "IconButton")
	assert_eq(_button(scene, "ResetButton").theme_type_variation, "IconButton")
	assert_eq(_button(scene, "CardsTab").theme_type_variation, "TabButton")
	assert_eq(_button(scene, "CompletionNextCardButton").theme_type_variation, "PrimaryButton")
	assert_eq(_button(scene, "SeedCloseButton").theme_type_variation, "SecondaryButton")
	# Grow's medallion is baked into the GrowButton stylebox; icon buttons wire crisp 24px icons.
	assert_null(_button(scene, "GrowButton").icon)
	assert_true(_button(scene, "UndoButton").icon.resource_path.ends_with("ui_icon_undo.png"))
	assert_true(_button(scene, "ResetButton").icon.resource_path.ends_with("ui_icon_reset.png"))
	assert_true(_button(scene, "HintButton").icon.resource_path.ends_with("ui_icon_hint.png"))
	assert_true(_button(scene, "RotateButton").icon.resource_path.ends_with("ui_icon_rotate.png"))
	assert_true(_button(scene, "RemoveButton").icon.resource_path.ends_with("ui_icon_remove.png"))
	assert_null(scene.find_child("ActiveTabMarker", true, false))
	var bg: TextureRect = _node(scene, "Background") as TextureRect
	assert_not_null(bg)
	assert_true(bg.texture.resource_path.ends_with("ui_backdrop_desk.png"))
	assert_eq(bg.size, SceneScript.VIEW_SIZE)
	assert_eq(bg.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_eq(bg.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_true(_button(scene, "CardsTab").icon.resource_path.ends_with("ui_icon_cards.png"))
	assert_true(_button(scene, "SandboxTab").icon.resource_path.ends_with("ui_icon_sandbox.png"))
	assert_true(
		_button(scene, "GardenShedButton").icon.resource_path.ends_with("ui_icon_garden_shed.png")
	)
	assert_false(
		_button(scene, "GardenShedButton").icon.resource_path.ends_with("ui_icon_grow.png")
	)
	assert_true(
		_button(scene, "PostcardsButton").icon.resource_path.ends_with("ui_icon_postcards.png")
	)
	assert_true(
		_button(scene, "CompletionPostcardsButton").icon.resource_path.ends_with(
			"ui_icon_postcards.png"
		)
	)
	assert_false(
		_button(scene, "PostcardsButton").icon.resource_path.ends_with("ui_icon_cards.png")
	)
	assert_false(
		_button(scene, "CompletionPostcardsButton").icon.resource_path.ends_with(
			"ui_icon_cards.png"
		)
	)
	assert_eq(_label(scene, "TitleLabel").theme_type_variation, "HeadingLabel")
	assert_eq(_label(scene, "GoalLabel").theme_type_variation, "BodyLabel")
	assert_eq(_label(scene, "ProgressLabel").theme_type_variation, "SubtleLabel")
	for panel_name: String in ["HeaderPanel", "TrayPanel", "CompletionPanel"]:
		assert_eq((_node(scene, panel_name) as Control).theme_type_variation, panel_name)
	assert_null(scene.find_child("SandboxPanel", true, false))
	assert_null(scene.find_child("SandboxTitle", true, false))
	assert_null(scene.find_child("SandboxBody", true, false))
	assert_null(scene.find_child("ReturnToCardsButton", true, false))
	for seed_button_name: String in ["PreviousSeedButton", "NextSeedButton"]:
		var seed_button: Button = _button(scene, seed_button_name)
		assert_eq(seed_button.theme_type_variation, "IconButton")
		assert_false(seed_button.visible)
		assert_true(seed_button.disabled)
	assert_true(
		_button(scene, "PreviousSeedButton").icon.resource_path.ends_with("ui_icon_prev.png")
	)
	assert_true(_button(scene, "NextSeedButton").icon.resource_path.ends_with("ui_icon_next.png"))
	assert_null(scene.find_child("BoardBackdrop", true, false))
	assert_eq(_button(scene, "GrowButton").get_parent(), _node(scene, "ActionRow"))
	assert_eq(_button(scene, "UndoButton").get_parent(), _node(scene, "ActionRow"))
	assert_eq(_button(scene, "ResetButton").get_parent(), _node(scene, "ActionRow"))
	assert_eq(_button(scene, "HintButton").get_parent(), _node(scene, "ActionRow"))
	assert_eq(_button(scene, "RotateButton").get_parent(), _node(scene, "ContextRow"))
	assert_eq(_button(scene, "RemoveButton").get_parent(), _node(scene, "ContextRow"))
	assert_eq(_button(scene, "ContextButton").get_parent(), _node(scene, "ContextRow"))
	assert_null((_node(scene, "ActionRow") as Node).find_child("ContextButton", true, false))
	# Buttons meet minimum hit targets; Grow meets the larger hero target.
	var seen_buttons: Array[Button] = []
	for button: Button in scene.find_children("*", "Button", true, false):
		if seen_buttons.has(button):
			continue
		seen_buttons.append(button)
		var minimum: Vector2 = button.get_combined_minimum_size()
		assert_gte(minimum.x, 44.0, "button min width: " + button.name)
		assert_gte(minimum.y, 44.0, "button min height: " + button.name)
		assert_eq(button.focus_mode, Control.FOCUS_ALL, "keyboard focus: " + button.name)
	var grow_min: Vector2 = _button(scene, "GrowButton").get_combined_minimum_size()
	assert_gte(grow_min.x, 120.0)
	assert_gte(grow_min.y, 44.0)
	var tray_buttons: Dictionary = scene.get_tray_buttons()
	assert_eq(tray_buttons.size(), scene.controller.tray_tiles().size())
	var tray_grid: GridContainer = _node(scene, "TrayRow") as GridContainer
	assert_not_null(tray_grid)
	assert_eq(tray_grid.columns, 4, "4 tiles stay centered on 1 row")
	assert_gte(tray_grid.get_theme_constant("h_separation"), 4)
	assert_gte(tray_grid.get_theme_constant("v_separation"), 4)
	for tile_type: int in tray_buttons.keys():
		var slot: Button = tray_buttons[tile_type]
		assert_eq(slot.theme_type_variation, "SlotButton")
		assert_gte(slot.get_combined_minimum_size().x, 44.0)
		assert_gte(slot.get_combined_minimum_size().y, 44.0)
		assert_is_instance_of(slot.icon, "AtlasTexture")
		var atlas: AtlasTexture = slot.icon as AtlasTexture
		assert_eq(atlas.region.size, Vector2(32, 32))
		assert_true(ResourceLoader.exists(String(atlas.get_meta("source_path"))))
		assert_eq(atlas.get_meta("source_path"), SceneScript.tile_icon_path(tile_type))
	# Option A Hero Garden + Workbench rects and safe-margin compliance.
	var hero_rect: Rect2 = (_node(scene, "HeroGarden") as Control).get_global_rect()
	var workbench_rect: Rect2 = (_node(scene, "Workbench") as Control).get_global_rect()
	assert_eq(hero_rect, Rect2(16, 16, 312, 328))
	assert_eq(workbench_rect, Rect2(336, 16, 288, 328))
	assert_false(hero_rect.intersects(workbench_rect))
	var global_nodes: Dictionary = {
		"HeroGarden": Rect2(16, 16, 312, 328),
		"BoardHeader": Rect2(16, 16, 312, 44),
		"BoardView": Rect2(24, 60, 296, 264),
		"StatusRow": Rect2(24, 324, 296, 20),
		"Workbench": Rect2(336, 16, 288, 328),
		"NavRow": Rect2(336, 16, 288, 44),
		"HeaderPanel": Rect2(336, 64, 288, 76),
		"CompletionPanel": Rect2(336, 64, 288, 128),
		"TrayPanel": Rect2(336, 144, 288, 104),
		"ContextRow": Rect2(336, 252, 288, 44),
		"ActionRow": Rect2(336, 300, 288, 44),
		"SeedNotePanel": Rect2(160, 92, 320, 176),
		"ErrorPanel": Rect2(120, 80, 400, 200),
	}
	for node_name: String in global_nodes.keys():
		var control: Control = _node(scene, node_name) as Control
		var expected: Rect2 = global_nodes[node_name]
		assert_eq(control.get_global_rect(), expected, "global rect: " + node_name)
		assert_gte(expected.position.x, float(SceneScript.SAFE_MARGIN), node_name)
		assert_gte(expected.position.y, float(SceneScript.SAFE_MARGIN), node_name)
		assert_lte(
			expected.end.x, 640.0 - SceneScript.SAFE_MARGIN, "right safe margin: " + node_name
		)
		assert_lte(
			expected.end.y, 360.0 - SceneScript.SAFE_MARGIN, "bottom safe margin: " + node_name
		)
	var pictogram: TextureRect = _node(scene, "HintPictogram") as TextureRect
	assert_eq(pictogram.custom_minimum_size, Vector2(64, 64))
	assert_eq(pictogram.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST)
	var err_detail: Label = _label(scene, "ErrorDetailLabel")
	assert_eq(err_detail.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	assert_eq(err_detail.max_lines_visible, 2)
	var board_view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	assert_false(board_view.is_sandbox)
	var board_view_rect: Rect2 = board_view.get_global_rect()
	assert_eq(board_view_rect, Rect2(24, 60, 296, 264))
	_assert_visible_buttons_hit_targets_and_gaps(scene)
	var timer: Timer = _timer(scene)
	assert_almost_eq(timer.wait_time, 0.25, 0.0001)
	assert_false(timer.one_shot)
	assert_true(timer.is_stopped())
	assert_false((_node(scene, "CompletionPanel") as Control).visible)
	assert_false((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_false((_node(scene, "ErrorOverlay") as Control).visible)
	assert_eq((_node(scene, "ErrorOverlay") as Control).mouse_filter, Control.MOUSE_FILTER_STOP)
	assert_eq((_node(scene, "ErrorDim") as Control).mouse_filter, Control.MOUSE_FILTER_STOP)
	assert_true((_node(scene, "CardsContent") as Control).visible)
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_01_TITLE"))
	assert_eq(_label(scene, "GoalLabel").text, tr("CARD_01_GOAL"))
	assert_eq(_label(scene, "ProgressLabel").text, tr("SG_LABEL_CARD_PROGRESS") % [1, 4])
	assert_eq(_label(scene, "TickLabel").text, tr("SG_LABEL_TICK") % 0)


func test_external_icon_and_hint_mapping_and_all_new_strings_resolve() -> void:
	var expected_names: Array[String] = [
		"straight", "elbow", "splitter", "bridge", "valve", "delay", "filter", "gate"
	]
	for index: int in range(8):
		var path: String = SceneScript.tile_icon_path(index)
		assert_eq(path, "res://assets/art/sg/sg_tile_" + expected_names[index] + ".png")
		assert_true(ResourceLoader.exists(path))
		assert_eq(SceneScript.hint_icon_path("hint." + expected_names[index]), path)
		assert_eq(SceneScript.tile_label_key(index), ControllerScript.TILE_LABEL_KEYS[index])
		var label_key: String = ControllerScript.tile_label_key(index)
		assert_ne(TranslationServer.translate(label_key), label_key)
	assert_eq(SceneScript.tile_icon_path(Sg.NO_TILE_TYPE), "")
	assert_eq(SceneScript.tile_label_key(99), "")
	assert_eq(SceneScript.hint_icon_path("hint"), SceneScript.FALLBACK_HINT_ICON_PATH)
	assert_eq(SceneScript.hint_icon_path("hint.unknown"), SceneScript.FALLBACK_HINT_ICON_PATH)
	assert_eq(SceneScript.hint_icon_path("unknown"), SceneScript.FALLBACK_HINT_ICON_PATH)
	assert_true(ResourceLoader.exists(SceneScript.FALLBACK_HINT_ICON_PATH))
	for key: String in [
		"SG_CONSTRAINT_KEEP_CLOSED",
		"SG_CONSTRAINT_MAX_TILES",
		"SG_BLOCK_EMPTY",
		"SG_BLOCK_BLOCKED_CELL",
		"SG_BLOCK_NO_PORT",
		"SG_BLOCK_CLOSED_VALVE",
		"SG_BLOCK_FILTERED",
		"SG_BLOCK_GATE_CLOSED",
	]:
		var translated: String = TranslationServer.translate(key)
		assert_ne(translated, key, "new string resolves: " + key)
		assert_true(translated.strip_edges() != "")
		assert_false(translated.to_lower().contains("wrong"))
		assert_false(translated.to_lower().contains("error"))
		assert_false(translated.to_lower().contains("fail"))


func test_all_visible_labels_and_buttons_resolve_from_translation_keys() -> void:
	var templates_data: Dictionary = _read_translation_templates()
	var templates: Array[RegEx] = templates_data["templates"]
	var english: Dictionary = templates_data["english"]
	var banned_terms: Array[String] = [
		"wrong", "error", "fail", "boolean", "logic gate", "state machine", "tick rate"
	]
	for key: String in english.keys():
		var raw: String = String(english[key])
		assert_true(raw.strip_edges() != "", "empty copy in " + key)
		assert_false(raw.contains("\n"), "single-line copy in " + key)
		assert_false(raw.contains("!"), "exclamation mark in " + key)
		var value: String = raw.to_lower()
		for term: String in banned_terms:
			assert_false(value.contains(term), "banned term %s in %s" % [term, key])
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	for card_index: int in range(ALL_CARD_FIXTURES.size()):
		scene.controller.select_card(card_index)
		scene.refresh_view()
		_assert_all_visible_copy_is_localized(scene, templates)
		_press(scene, "CardsTab")
		_button(scene, "HintButton").pressed.emit()
		_assert_all_visible_copy_is_localized(scene, templates)
		_button(scene, "SeedCloseButton").pressed.emit()
	scene.controller.select_card(0)
	scene.refresh_view()
	_press(scene, "SandboxTab")
	_assert_all_visible_copy_is_localized(scene, templates)
	for _step: int in range(4):
		_press(scene, "NextSeedButton")
		_assert_all_visible_copy_is_localized(scene, templates)
	_press(scene, "CardsTab")
	var empty_scene: SgPlayScene = _new_scene([])
	await wait_process_frame()
	_assert_all_visible_copy_is_localized(empty_scene, templates)


func test_default_scene_loads_all_twenty_cards_and_progress_labels() -> void:
	var scene: SgPlayScene = _new_default_scene()
	await wait_process_frame()
	assert_eq(scene.controller.card_count(), 20)
	assert_eq(scene.controller.current_card().id, "card_01_first_sprout")
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_01_TITLE"))
	assert_eq(_label(scene, "ProgressLabel").text, tr("SG_LABEL_CARD_PROGRESS") % [1, 20])
	assert_true(scene.controller.select_card(19).ok)
	scene.refresh_view()
	assert_eq(scene.controller.current_card().id, "card_20_grand_bloom")
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_20_TITLE"))
	assert_eq(_label(scene, "ProgressLabel").text, tr("SG_LABEL_CARD_PROGRESS") % [20, 20])


func test_eight_tile_tray_fits_safe_area_on_cards_and_sandbox() -> void:
	var scene: SgPlayScene = _new_default_scene()
	await wait_process_frame()
	assert_true(scene.controller.select_card(19).ok)
	scene.refresh_view()
	await wait_process_frame()
	assert_eq(scene.controller.current_card().id, "card_20_grand_bloom")
	assert_eq(scene.controller.tray_tiles().size(), 8)
	_assert_eight_tile_tray_fits(scene)
	for slot: Button in scene.get_tray_buttons().values():
		assert_true(scene._focus_chain().has(slot), "cards tray focus: " + slot.name)
	_assert_focus_neighbors_visible(scene)
	_press(scene, "SandboxTab")
	await wait_process_frame()
	for seed: String in ["blank", "two_brooks", "quiet_corner", "crossroads"]:
		assert_true(scene.controller.set_sandbox_seed(seed).ok)
		scene.refresh_view()
		await wait_process_frame()
		assert_eq(scene.controller.tray_tiles().size(), 8, "sandbox worst-case tray: " + seed)
		_assert_eight_tile_tray_fits(scene)
	for slot: Button in scene.get_tray_buttons().values():
		assert_true(scene._focus_chain().has(slot), "sandbox tray focus: " + slot.name)
	_assert_focus_neighbors_visible(scene)


func test_tray_selection_place_select_rotate_remove_and_undo_reset() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var board: BoardState = scene.controller.board()
	assert_true(_button(scene, "UndoButton").disabled)
	assert_true(_button(scene, "RotateButton").disabled)
	assert_true(_button(scene, "RemoveButton").disabled)
	assert_false(_button(scene, "ContextButton").visible)
	var tray_buttons: Dictionary = scene.get_tray_buttons()
	var elbow_type: int = Sg.TileType.ELBOW
	var elbow_slot: Button = tray_buttons[elbow_type]
	assert_eq(elbow_slot.tooltip_text, tr(ControllerScript.tile_label_key(elbow_type)))
	elbow_slot.pressed.emit()
	assert_true(scene.controller.is_tray_tile_selected(elbow_type))
	assert_true(elbow_slot.button_pressed)
	assert_true(bool(elbow_slot.get_meta("selected")))
	assert_eq(elbow_slot.tooltip_text, tr("SG_TILE_ELBOW"))
	assert_eq(_label(scene, "SelectionLabel").text, tr("SG_TILE_ELBOW"))
	assert_eq(view.get_render_snapshot()["tray_tile"], elbow_type)
	assert_true(view.get_render_snapshot()["allowed_cells"].has(Vector2i(0, 0)))
	# Place the selected tile by clicking an empty board cell.
	_click_cell(scene, Vector2i(0, 0))
	assert_true(board.has_tile(Vector2i(0, 0)))
	assert_eq(board.get_tile(Vector2i(0, 0)).tile_type, Sg.TileType.ELBOW)
	assert_eq(board.get_tile(Vector2i(0, 0)).rotation, Sg.DEFAULT_ROTATION)
	assert_false(_button(scene, "UndoButton").disabled)
	assert_eq(scene.controller.undo_depth(), 1)
	# Select the placed tile on the board and turn it.
	_click_cell(scene, Vector2i(0, 0))
	assert_true(scene.controller.is_cell_selected(Vector2i(0, 0)))
	assert_false(_button(scene, "RotateButton").disabled)
	assert_false(_button(scene, "RemoveButton").disabled)
	assert_eq(view.get_render_snapshot()["selection"]["cell"], Vector2i(0, 0))
	_press(scene, "RotateButton")
	assert_eq(board.get_tile(Vector2i(0, 0)).rotation, 1)
	assert_eq(scene.controller.undo_depth(), 2)
	_press(scene, "RemoveButton")
	assert_false(board.has_tile(Vector2i(0, 0)))
	assert_eq(view.get_render_snapshot()["tiles"].has(Vector2i(0, 0)), false)
	assert_true(_button(scene, "RotateButton").disabled)
	_press(scene, "UndoButton")
	assert_true(scene.controller.board().has_tile(Vector2i(0, 0)))
	assert_eq(scene.controller.board().get_tile(Vector2i(0, 0)).rotation, 1)
	_press(scene, "ResetButton")
	assert_false(scene.controller.board().has_tile(Vector2i(0, 0)))
	assert_eq(scene.controller.undo_depth(), scene.controller.undo_depth())
	_press(scene, "ResetButton")
	assert_eq(scene.controller.last_result().code, SgPlayController.ResultCode.RESET_UNCHANGED)
	assert_eq(_label(scene, "StatusLabel").text, tr(ControllerScript.KEY_RESULT_RESET_UNCHANGED))
	# Locked cell selection is rejected with no mutation.
	var locked_before: int = scene.controller.undo_depth()
	_click_cell(scene, Vector2i(1, 1))
	assert_true(view.get_render_snapshot()["nudge"]["active"])
	assert_eq(view.get_render_snapshot()["nudge"]["cell"], Vector2i(1, 1))
	assert_eq(scene.controller.undo_depth(), locked_before)
	assert_false(scene.controller.is_cell_selected(Vector2i(1, 1)))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_RESULT_LOCKED_TILE"))


func test_valve_and_filter_context_controls_only_when_applicable() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var context: Button = _button(scene, "ContextButton")
	assert_false(context.visible)
	_click_cell(scene, Vector2i(2, 1))
	assert_true(context.visible)
	assert_eq(context.get_meta("context_kind"), "valve")
	assert_eq(context.text, tr("SG_ACTION_OPEN_VALVE"))
	assert_eq(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open, false)
	context.pressed.emit()
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(context.text, tr("SG_ACTION_CLOSE_VALVE"))
	assert_eq(
		(
			(_node(scene, "BoardView") as SgBoardView)
			. get_render_snapshot()["tiles"][Vector2i(2, 1)]["frame"]
		),
		0
	)
	context.pressed.emit()
	assert_false(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(context.text, tr("SG_ACTION_OPEN_VALVE"))
	# Deselecting / selecting a plain tile hides the contextual control.
	_click_cell(scene, Vector2i(1, 1))
	assert_true(scene.controller.is_cell_selected(Vector2i(1, 1)) == false)
	var filter_scene: SgPlayScene = _new_scene([FIXTURE_CHANNELS])
	await wait_process_frame()
	var filter_context: Button = _button(filter_scene, "ContextButton")
	_click_cell(filter_scene, Vector2i(2, 0))
	assert_true(filter_context.visible)
	assert_eq(filter_context.get_meta("context_kind"), "filter")
	assert_eq(filter_context.text, tr("SG_ACTION_SWITCH_FILTER"))
	assert_true(filter_context.icon.resource_path.ends_with("ui_icon_water.png"))
	assert_eq(
		(
			(_node(filter_scene, "BoardView") as SgBoardView)
			. get_render_snapshot()["tiles"][Vector2i(2, 0)]["frame"]
		),
		1
	)
	filter_context.pressed.emit()
	assert_eq(
		filter_scene.controller.board().get_tile(Vector2i(2, 0)).filter_channel, Sg.CHANNEL_WATER
	)
	assert_true(filter_context.icon.resource_path.ends_with("ui_icon_light.png"))
	assert_eq(filter_context.text, tr("SG_ACTION_SWITCH_FILTER"))
	assert_eq(
		(
			(_node(filter_scene, "BoardView") as SgBoardView)
			. get_render_snapshot()["tiles"][Vector2i(2, 0)]["frame"]
		),
		0
	)


func test_gentle_invalid_edit_feedback_and_fixtures_blocked_cells_never_mutate() -> void:
	var scene: SgPlayScene = _new_scene([FIXTURE_CHANNELS])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var board: BoardState = scene.controller.board()
	var before: BoardState = board.copy()
	_click_cell(scene, Vector2i(2, 2))
	assert_true(view.get_render_snapshot()["nudge"]["active"])
	assert_eq(view.get_render_snapshot()["nudge"]["cell"], Vector2i(2, 2))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_RESULT_BLOCKED_CELL"))
	assert_eq(scene.controller.undo_depth(), 0)
	_click_cell(scene, Vector2i(0, 0))
	assert_true(view.get_render_snapshot()["nudge"]["active"])
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_RESULT_FIXTURE_CELL"))
	_click_cell(scene, Vector2i(1, 0))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_RESULT_LOCKED_TILE"))
	# Empty cell with no tray selection prompts gently.
	_click_cell(scene, Vector2i(3, 2))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_RESULT_NO_TRAY_SELECTION"))
	assert_eq(scene.controller.undo_depth(), 0)
	for y: int in range(board.height):
		for x: int in range(board.width):
			var cell := Vector2i(x, y)
			assert_eq(board.has_tile(cell), before.has_tile(cell))
	assert_eq(_label(scene, "StatusLabel").text.to_lower().contains("wrong"), false)
	assert_eq(_label(scene, "StatusLabel").text.to_lower().contains("error"), false)
	assert_eq(_label(scene, "StatusLabel").text.to_lower().contains("fail"), false)


func test_grow_pause_resume_replay_hint_pause_and_timer_binding() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var timer: Timer = _timer(scene)
	var grow: Button = _button(scene, "GrowButton")
	assert_eq(grow.text, tr("SG_ACTION_GROW"))
	assert_true(timer.is_stopped())
	# Open the valve so the card can bloom.
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	assert_eq(grow.text, tr("SG_ACTION_PAUSE"))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_PLAYING"))
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_false(bool(snapshot["editing_enabled"]))
	assert_false(bool(snapshot["animation_paused"]))
	for slot: Button in scene.get_tray_buttons().values():
		assert_true(slot.disabled)
	# Pause freezes the timer and animation.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	assert_eq(grow.text, tr("SG_ACTION_RESUME"))
	assert_true(bool(view.get_render_snapshot()["animation_paused"]))
	assert_true(timer.is_stopped())
	# Resume restarts the timer.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	assert_false(bool(view.get_render_snapshot()["animation_paused"]))
	# Seed Note pauses playback and closing leaves it paused.
	_press(scene, "HintButton")
	assert_true(scene.controller.hint_open())
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	assert_true(bool(view.get_render_snapshot()["animation_paused"]))
	_press(scene, "SeedCloseButton")
	assert_false(scene.controller.hint_open())
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	# Reset stops any active playback and clears transient visuals.
	_press(scene, "ResetButton")
	assert_false(scene.controller.is_playing())
	assert_true(timer.is_stopped())
	assert_false(view.has_transient())
	assert_false(bool(view.get_render_snapshot()["animation_paused"]))
	assert_eq(grow.text, tr("SG_ACTION_GROW"))
	# Undo and card navigation also stop playback.
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_click_cell(scene, Vector2i(0, 0))
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	_press(scene, "UndoButton")
	assert_false(scene.controller.is_playing())
	assert_true(timer.is_stopped())
	assert_false(view.has_transient())
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	_press(scene, "NextCardButton")
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())
	assert_false(view.has_transient())


func test_completion_banner_next_card_replay_and_gentle_validation_copy() -> void:
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var timer: Timer = _timer(scene)
	var grow: Button = _button(scene, "GrowButton")
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(scene.controller.is_completed())
	assert_true(scene.controller.validation_passed())
	assert_true(scene.controller.completion_visible())
	assert_true(timer.is_stopped())
	await wait_process_frame()
	var completion: PanelContainer = _node(scene, "CompletionPanel") as PanelContainer
	assert_true(completion.visible)
	assert_false((_node(scene, "HeaderPanel") as Control).visible)
	assert_eq(_label(scene, "CompletionTitle").text, tr("SG_COMPLETION_TITLE"))
	var completion_note: Label = _label(scene, "CompletionNote")
	assert_eq(completion_note.text, tr("SG_COMPLETION_NOTE"))
	assert_lte(completion_note.get_line_count(), 2)
	assert_eq(completion_note.get_visible_line_count(), completion_note.get_line_count())
	assert_lte(completion_note.get_global_rect().end.x, completion.get_global_rect().end.x - 8.0)
	assert_eq(grow.text, tr("SG_ACTION_GROW_AGAIN"))
	var completed_flower: Dictionary = view.get_render_snapshot()["flowers"][Vector2i(3, 1)]
	assert_true(bool(completed_flower["bloomed"]))
	assert_false(view.has_flourish(Vector2i(3, 1)))
	assert_eq(int(completed_flower["flourish_frame"]), -1)
	assert_eq(int(completed_flower["glow_frame"]), -1)
	assert_true((view.get_render_snapshot()["flourishes"] as Dictionary).is_empty())
	assert_eq(_label(scene, "TickLabel").text, tr("SG_LABEL_TICK") % scene.controller.total_ticks())
	# Replay clears transient state and starts a fresh run.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(completion.visible)
	assert_true((_node(scene, "HeaderPanel") as Control).visible)
	assert_false(view.has_transient())
	# Complete again and use the inline Next card action.
	guard = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(completion.visible)
	assert_eq(scene.controller.current_card_index(), 0)
	_press(scene, "CompletionNextCardButton")
	assert_eq(scene.controller.current_card_index(), 1)
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_02_TITLE"))
	assert_false(completion.visible)
	# A failed validation shows gentle status copy, never completion.
	var failed_scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	_press(failed_scene, "GrowButton")
	guard = 0
	while failed_scene.controller.is_playing() and guard < 80:
		failed_scene._on_playback_timer_timeout()
		guard += 1
	assert_true(failed_scene.controller.is_completed())
	assert_false(failed_scene.controller.validation_passed())
	assert_false(failed_scene.controller.completion_visible())
	assert_false((_node(failed_scene, "CompletionPanel") as Control).visible)
	var status_text: String = _label(failed_scene, "StatusLabel").text
	assert_true(status_text.strip_edges() != "")
	assert_true(status_text == tr(failed_scene.controller.status_key()))
	assert_true(status_text == tr(failed_scene.controller.validation_key()))
	assert_false(status_text.to_lower().contains("wrong"))
	assert_false(status_text.to_lower().contains("error"))
	assert_false(status_text.to_lower().contains("fail"))
	assert_false(
		bool(
			(
				(_node(failed_scene, "BoardView") as SgBoardView)
				. get_render_snapshot()["flowers"][Vector2i(3, 1)]["bloomed"]
			)
		)
	)


func test_seed_note_overlay_content_icon_close_and_no_board_or_completion_mutation() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var board: BoardState = scene.controller.board()
	var before_tiles: Array = board.get_tile_cells()
	var undo_before: int = scene.controller.undo_depth()
	var overlay: Control = _node(scene, "SeedNoteOverlay") as Control
	assert_false(overlay.visible)
	_press(scene, "HintButton")
	assert_true(overlay.visible)
	assert_true(scene.controller.hint_open())
	assert_eq(_label(scene, "SeedTitle").text, tr("SG_HINT_TITLE"))
	assert_eq(_label(scene, "HintTextLabel").text, tr("CARD_01_HINT"))
	assert_eq(_label(scene, "HintIconLabel").text, tr("SG_HINT_ICON_LABEL"))
	var pictogram: TextureRect = _node(scene, "HintPictogram") as TextureRect
	assert_not_null(pictogram.texture)
	assert_eq(pictogram.texture.resource_path, "res://assets/art/sg/sg_tile_valve.png")
	assert_eq(_button(scene, "SeedCloseButton").text, tr("SG_ACTION_CLOSE"))
	_press(scene, "SeedCloseButton")
	assert_false(overlay.visible)
	assert_false(scene.controller.hint_open())
	assert_eq(board.get_tile_cells(), before_tiles)
	assert_eq(scene.controller.undo_depth(), undo_before)
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_READY"))
	# Hint icon falls back cleanly to the generic hint icon.
	var basic_scene: SgPlayScene = _new_scene([FIXTURE_BASIC])
	await wait_process_frame()
	basic_scene.controller.toggle_hint()
	basic_scene.refresh_view()
	var basic_pictogram: TextureRect = _node(basic_scene, "HintPictogram") as TextureRect
	assert_not_null(basic_pictogram.texture)
	assert_true(ResourceLoader.exists(basic_pictogram.texture.resource_path))
	assert_eq(
		basic_pictogram.texture.resource_path,
		SceneScript.hint_icon_path(basic_scene.controller.hint_icon())
	)
	# Opening the seed note over a completed card preserves the completion state.
	var completed_scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	_click_cell(completed_scene, Vector2i(2, 1))
	_press(completed_scene, "ContextButton")
	_press(completed_scene, "GrowButton")
	var guard: int = 0
	while completed_scene.controller.is_playing() and guard < 80:
		completed_scene._on_playback_timer_timeout()
		guard += 1
	assert_true(completed_scene.controller.completion_visible())
	var tiles_before: Array = completed_scene.controller.board().get_tile_cells()
	_press(completed_scene, "HintButton")
	assert_true(completed_scene.controller.hint_open())
	assert_true((_node(completed_scene, "SeedNoteOverlay") as Control).visible)
	assert_true(completed_scene.controller.completion_visible())
	_press(completed_scene, "SeedCloseButton")
	assert_false(completed_scene.controller.hint_open())
	assert_true(completed_scene.controller.completion_visible())
	assert_true((_node(completed_scene, "CompletionPanel") as Control).visible)
	assert_eq(completed_scene.controller.board().get_tile_cells(), tiles_before)


func test_sandbox_tab_clears_hint_state_centrally_from_button_and_keyboard_paths() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var overlay: Control = _node(scene, "SeedNoteOverlay") as Control
	_press(scene, "HintButton")
	assert_true(scene.controller.hint_open())
	assert_true(overlay.visible)
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_false(scene.controller.hint_open())
	assert_false(overlay.visible)
	assert_false(scene._focus_chain().has(_button(scene, "SeedCloseButton")))
	assert_false(scene._focus_chain().has(_button(scene, "HintButton")))
	assert_true(scene._focus_chain().has(_button(scene, "GrowButton")))
	# Open the hint from the H keyboard shortcut, then leave Cards through the tab button.
	_press(scene, "CardsTab")
	await wait_process_frame()
	scene._dispatch_keyboard_shortcut_for_test(KEY_H)
	assert_true(scene.controller.hint_open())
	assert_true(overlay.visible)
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_false(scene.controller.hint_open())
	assert_false(overlay.visible)
	assert_false(scene._focus_chain().has(_button(scene, "SeedCloseButton")))
	# A direct controller select_tab also clears the hint before the scene refreshes.
	_press(scene, "CardsTab")
	await wait_process_frame()
	_press(scene, "HintButton")
	assert_true(scene.controller.hint_open())
	assert_true(scene.controller.select_tab(ControllerScript.Tab.SANDBOX).ok)
	scene.refresh_view()
	await wait_process_frame()
	assert_false(scene.controller.hint_open())
	assert_false(overlay.visible)
	assert_false(scene._focus_chain().has(_button(scene, "SeedCloseButton")))
	assert_false(scene._focus_chain().has(_button(scene, "HintButton")))


func test_sandbox_tab_stops_playback_shows_live_board_and_return_preserves_state() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var board: BoardState = scene.controller.board()
	var timer: Timer = _timer(scene)
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var cards_content: Control = _node(scene, "CardsContent") as Control
	var marker_missing: Node = scene.find_child("ActiveTabMarker", true, false)
	assert_null(marker_missing)
	var cards_tab: Button = _button(scene, "CardsTab")
	var sandbox_tab: Button = _button(scene, "SandboxTab")
	assert_true(cards_tab.button_pressed)
	assert_false(sandbox_tab.button_pressed)
	assert_eq(cards_tab.text, tr("SG_TAB_CARDS"))
	assert_eq(sandbox_tab.text, tr("SG_TAB_SANDBOX"))
	var cards_prev_rect: Rect2 = _button(scene, "PreviousCardButton").get_global_rect()
	var cards_next_rect: Rect2 = _button(scene, "NextCardButton").get_global_rect()
	assert_eq((_node(scene, "HeaderPanel") as Control).theme_type_variation, "HeaderPanel")
	assert_false(view.is_sandbox)
	# Place a tile and open a playing run before switching tabs.
	var slot: Button = scene.get_tray_buttons()[Sg.TileType.ELBOW]
	slot.pressed.emit()
	_click_cell(scene, Vector2i(0, 0))
	assert_true(board.has_tile(Vector2i(0, 0)))
	assert_true(scene.controller.board().has_tile(Vector2i(0, 0)))
	var cards_tiles_after_edit: Array = scene.controller.board().get_tile_cells()
	var undo_depth_after_edit: int = scene.controller.undo_depth()
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())
	assert_true(cards_content.visible)
	assert_null(scene.find_child("SandboxPanel", true, false))
	assert_eq((_node(scene, "HeaderPanel") as Control).theme_type_variation, "SandboxPanel")
	assert_true(view.is_sandbox)
	assert_true(sandbox_tab.button_pressed)
	assert_false(cards_tab.button_pressed)
	assert_true(cards_tab.icon.resource_path.ends_with("ui_icon_cards.png"))
	assert_true(sandbox_tab.icon.resource_path.ends_with("ui_icon_sandbox.png"))
	# Unified header Prev/Next sit at the exact same screen coordinates in Cards and Sandbox.
	assert_eq(_button(scene, "PreviousSeedButton").get_global_rect(), cards_prev_rect)
	assert_eq(_button(scene, "NextSeedButton").get_global_rect(), cards_next_rect)
	_assert_visible_buttons_hit_targets_and_gaps(scene)
	# The Sandbox renders the live header, board, tray and actions in CardsContent.
	assert_eq(_label(scene, "TitleLabel").text, tr("SG_SANDBOX_BLANK_TITLE"))
	assert_eq(_label(scene, "GoalLabel").text, tr("SG_SANDBOX_BLANK_NOTE"))
	assert_eq(_label(scene, "TitleLabel").text, tr(scene.controller.sandbox_title_key()))
	assert_eq(_label(scene, "GoalLabel").text, tr(scene.controller.sandbox_note_key()))
	assert_false(_label(scene, "ProgressLabel").visible)
	for constraint_name: String in [
		"ConstraintKeepLabel", "ConstraintMaxLabel", "ConstraintKeepIcon", "ConstraintMaxIcon"
	]:
		assert_false((_node(scene, constraint_name) as Control).visible)
	var prev_seed: Button = _button(scene, "PreviousSeedButton")
	var next_seed: Button = _button(scene, "NextSeedButton")
	assert_true(prev_seed.visible)
	assert_true(next_seed.visible)
	assert_false(prev_seed.disabled)
	assert_false(next_seed.disabled)
	assert_eq(prev_seed.tooltip_text, tr("SG_ACTION_PREVIOUS_SEED"))
	assert_eq(next_seed.tooltip_text, tr("SG_ACTION_NEXT_SEED"))
	assert_eq(prev_seed.custom_minimum_size, Vector2(44, 44))
	assert_eq(next_seed.custom_minimum_size, Vector2(44, 44))
	assert_false(_button(scene, "PreviousCardButton").visible)
	assert_false(_button(scene, "NextCardButton").visible)
	assert_true(_button(scene, "PreviousCardButton").disabled)
	assert_true(_button(scene, "NextCardButton").disabled)
	assert_false(_button(scene, "HintButton").visible)
	assert_eq(_button(scene, "ResetButton").text, "")
	assert_eq(_button(scene, "ResetButton").tooltip_text, tr("SG_ACTION_CLEAR"))
	assert_true(_button(scene, "ResetButton").icon.resource_path.ends_with("ui_icon_reset.png"))
	assert_false(_button(scene, "GrowButton").disabled)
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_READY"))
	assert_false((_node(scene, "CompletionPanel") as Control).visible)
	assert_true((_node(scene, "HeaderPanel") as Control).visible)
	assert_true(bool(view.get_render_snapshot()["editing_enabled"]))
	var sandbox_board: BoardState = scene.controller.board()
	assert_false(sandbox_board.has_tile(Vector2i(0, 0)))
	var tray_buttons: Dictionary = scene.get_tray_buttons()
	assert_eq(tray_buttons.size(), 8)
	for slot_button: Button in tray_buttons.values():
		assert_false(slot_button.disabled)
		assert_gte(slot_button.get_combined_minimum_size().x, 44.0)
		assert_gte(slot_button.get_combined_minimum_size().y, 44.0)
	# Return to Cards keeps the in-memory card board and undo state.
	_press(scene, "CardsTab")
	await wait_process_frame()
	assert_false(scene.controller.is_sandbox_tab())
	assert_eq((_node(scene, "HeaderPanel") as Control).theme_type_variation, "HeaderPanel")
	assert_false(view.is_sandbox)
	assert_true(cards_content.visible)
	assert_true(cards_tab.button_pressed)
	assert_true(cards_tab.icon.resource_path.ends_with("ui_icon_cards.png"))
	assert_true(sandbox_tab.icon.resource_path.ends_with("ui_icon_sandbox.png"))
	assert_eq(scene.controller.board().get_tile_cells(), cards_tiles_after_edit)
	assert_true(scene.controller.board().has_tile(Vector2i(0, 0)))
	assert_eq(scene.controller.undo_depth(), undo_depth_after_edit)
	assert_false(_button(scene, "PreviousCardButton").disabled)
	assert_false(_button(scene, "NextCardButton").disabled)
	assert_false(prev_seed.visible)
	assert_false(next_seed.visible)
	assert_true(_button(scene, "HintButton").visible)
	assert_eq(_button(scene, "ResetButton").text, "")
	assert_eq(_button(scene, "ResetButton").tooltip_text, tr("SG_ACTION_RESET"))
	assert_true(bool(view.get_render_snapshot()["editing_enabled"]))
	# Hint overlay is closed when entering Sandbox and cannot open there.
	_press(scene, "HintButton")
	assert_true(scene.controller.hint_open())
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_false(scene.controller.hint_open())
	assert_false((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_false(_button(scene, "HintButton").visible)
	assert_false(scene._focus_chain().has(_button(scene, "HintButton")))


func test_card_navigation_header_progress_constraints_and_wrap() -> void:
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	assert_false((_node(scene, "ConstraintKeepLabel") as Label).visible)
	assert_false((_node(scene, "ConstraintMaxLabel") as Label).visible)
	assert_false((_node(scene, "ConstraintKeepIcon") as TextureRect).visible)
	assert_false((_node(scene, "ConstraintMaxIcon") as TextureRect).visible)
	assert_eq(_label(scene, "ProgressLabel").text, tr("SG_LABEL_CARD_PROGRESS") % [1, 4])
	_press(scene, "NextCardButton")
	assert_eq(scene.controller.current_card_index(), 1)
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_02_TITLE"))
	assert_eq(_label(scene, "GoalLabel").text, tr("CARD_02_GOAL"))
	assert_eq(_label(scene, "ProgressLabel").text, tr("SG_LABEL_CARD_PROGRESS") % [2, 4])
	_press(scene, "NextCardButton")
	assert_eq(scene.controller.current_card_index(), 2)
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_03_TITLE"))
	var keep_label: Label = _label(scene, "ConstraintKeepLabel")
	var max_label: Label = _label(scene, "ConstraintMaxLabel")
	var keep_icon: TextureRect = _node(scene, "ConstraintKeepIcon") as TextureRect
	var max_icon: TextureRect = _node(scene, "ConstraintMaxIcon") as TextureRect
	assert_true(keep_label.visible)
	assert_true(max_label.visible)
	assert_true(keep_icon.visible)
	assert_true(max_icon.visible)
	assert_eq(keep_label.text, tr("SG_CONSTRAINT_KEEP_CLOSED"))
	assert_eq(max_label.text, tr("SG_CONSTRAINT_MAX_TILES") % 3)
	assert_not_null(keep_icon.texture)
	assert_not_null(max_icon.texture)
	assert_true(keep_icon.texture.resource_path.ends_with("ui_icon_lock.png"))
	assert_true(max_icon.texture.resource_path.ends_with("ui_icon_cards.png"))
	_press(scene, "NextCardButton")
	assert_eq(scene.controller.current_card_index(), 3)
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_04_TITLE"))
	assert_false(keep_label.visible)
	assert_false(max_label.visible)
	_press(scene, "NextCardButton")
	assert_eq(scene.controller.current_card_index(), 0)
	assert_eq(_label(scene, "ProgressLabel").text, tr("SG_LABEL_CARD_PROGRESS") % [1, 4])
	_press(scene, "PreviousCardButton")
	assert_eq(scene.controller.current_card_index(), 3)
	assert_eq(_label(scene, "ProgressLabel").text, tr("SG_LABEL_CARD_PROGRESS") % [4, 4])


func test_error_state_load_error_continue_and_zero_card_paths_no_crash() -> void:
	var scene: SgPlayScene = _new_scene(["res://project.godot", CARD_FIXTURE_01])
	await wait_process_frame()
	var overlay: Control = _node(scene, "ErrorOverlay") as Control
	var panel: PanelContainer = _node(scene, "ErrorPanel") as PanelContainer
	var message: Label = _label(scene, "ErrorMessageLabel")
	var continue_button: Button = _button(scene, "ErrorContinueButton")
	assert_eq(panel.theme_type_variation, "ErrorPanel")
	assert_true(scene.controller.has_load_errors())
	assert_not_null(scene.controller.active_load_error())
	assert_true(overlay.visible)
	assert_eq(overlay.mouse_filter, Control.MOUSE_FILTER_STOP)
	var dim: ColorRect = _node(scene, "ErrorDim") as ColorRect
	assert_eq(dim.mouse_filter, Control.MOUSE_FILTER_STOP)
	assert_gte(dim.color.a, 0.3)
	assert_false(continue_button.disabled)
	assert_eq(continue_button.text, tr("SG_ACTION_CONTINUE"))
	assert_eq(message.text, tr(scene.controller.active_load_error().error_key))
	assert_false(message.text.to_lower().contains("wrong"))
	assert_false(message.text.to_lower().contains("error"))
	assert_false(message.text.to_lower().contains("fail"))
	continue_button.pressed.emit()
	assert_null(scene.controller.active_load_error())
	assert_false(overlay.visible)
	assert_not_null(scene.controller.current_card())
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_01_TITLE"))
	# No cards at all: safe empty state, disabled Continue, no crash if invoked.
	var empty_scene: SgPlayScene = _new_scene([])
	await wait_process_frame()
	var empty_overlay: Control = _node(empty_scene, "ErrorOverlay") as Control
	var empty_continue: Button = _button(empty_scene, "ErrorContinueButton")
	var empty_message: Label = _label(empty_scene, "ErrorMessageLabel")
	assert_true(empty_overlay.visible)
	assert_eq(empty_overlay.mouse_filter, Control.MOUSE_FILTER_STOP)
	assert_true(empty_continue.disabled)
	assert_eq(empty_message.text, tr("SG_LOAD_ERROR_NO_CARDS"))
	assert_false(empty_message.text.to_lower().contains("other cards"))
	assert_true(_button(empty_scene, "GrowButton").disabled)
	assert_true(_button(empty_scene, "UndoButton").disabled)
	assert_true(_button(empty_scene, "ResetButton").disabled)
	assert_true(
		(
			_button(empty_scene, "HintButton").disabled
			or empty_scene.controller.hint_available() == false
		)
	)
	empty_continue.pressed.emit()
	assert_true(empty_overlay.visible)
	assert_null(empty_scene.controller.current_card())
	# A single missing file produces a load error with no current card and safe Continue.
	var missing_scene: SgPlayScene = _new_scene(["res://does/not/exist.json"])
	await wait_process_frame()
	assert_true((_node(missing_scene, "ErrorOverlay") as Control).visible)
	assert_true(_button(missing_scene, "ErrorContinueButton").disabled)
	assert_not_null(missing_scene.controller.active_load_error())
	assert_eq(_label(missing_scene, "ErrorMessageLabel").text, tr("SG_LOAD_ERROR_NO_CARDS"))
	assert_false(_label(missing_scene, "ErrorMessageLabel").text.to_lower().contains("other cards"))
	_button(missing_scene, "ErrorContinueButton").pressed.emit()
	assert_true((_node(missing_scene, "ErrorOverlay") as Control).visible)
	assert_null(missing_scene.controller.current_card())


func test_keyboard_shortcuts_focus_order_and_equivalent_visible_buttons() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var timer: Timer = _timer(scene)
	# Cards-layer focus chain links every visible, enabled control and clears hidden ones.
	var focusable: Array[Button] = []
	var linked_count: int = 0
	for button: Button in scene.find_children("*", "Button", true, false):
		if button.focus_mode == Control.FOCUS_ALL:
			focusable.append(button)
	assert_gte(focusable.size(), 12)
	for button: Button in focusable:
		if not button.is_visible_in_tree() or button.disabled:
			continue
		linked_count += 1
		assert_ne(button.focus_next, NodePath(""), "focus_next: " + button.name)
		assert_ne(button.focus_previous, NodePath(""), "focus_previous: " + button.name)
		var next_node: Node = button.get_node_or_null(button.focus_next)
		assert_not_null(next_node, "focus target exists: " + button.name)
		var prev_node: Node = button.get_node_or_null(button.focus_previous)
		assert_not_null(prev_node, "focus previous exists: " + button.name)
	assert_gte(linked_count, 8)
	# Space grows; Space again pauses; Space resumes.
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	var grow_button: Button = _button(scene, "GrowButton")
	assert_eq(grow_button.text, tr("SG_ACTION_GROW"))
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	assert_eq(grow_button.text, tr("SG_ACTION_RESUME"))
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	# H opens the Seed Note and pauses; other shortcuts are ignored while it is open.
	scene._unhandled_key_input(_key_event(KEY_H))
	assert_true(scene.controller.hint_open())
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(scene.controller.hint_open())
	assert_true(scene.controller.is_paused())
	scene._unhandled_key_input(_key_event(KEY_H))
	assert_false(scene.controller.hint_open())
	# Ctrl+Z undoes and stops playback.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	scene._unhandled_key_input(_key_event(KEY_Z, true, false, false))
	assert_false(scene.controller.is_playing())
	assert_true(timer.is_stopped())
	assert_eq(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open, false)
	assert_true(view.has_transient() == false)
	# Modified/ignored shortcuts do nothing.
	var board_before: Array = scene.controller.board().get_tile_cells()
	scene._unhandled_key_input(_key_event(KEY_SPACE, false, false, true))
	assert_false(scene.controller.is_playing())
	scene._unhandled_key_input(_key_event(KEY_H, false, true, false))
	assert_false(scene.controller.hint_open())
	scene._unhandled_key_input(_key_event(KEY_Z, true, true, false))
	assert_eq(scene.controller.board().get_tile_cells(), board_before)
	scene._unhandled_key_input(_key_event(KEY_SPACE, false, false, false, false))
	assert_false(scene.controller.is_playing())
	scene._unhandled_key_input(_key_event(KEY_SPACE, false, false, false, true, true))
	assert_false(scene.controller.is_playing())
	scene._unhandled_key_input(_key_event(KEY_NONE))
	assert_false(scene.controller.is_playing())
	# Sandbox enables Space (Grow) and Ctrl+Z (Undo), while keeping H (Hint) disabled.
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	var sandbox_slot: Button = scene.get_tray_buttons()[Sg.TileType.STRAIGHT]
	sandbox_slot.pressed.emit()
	_click_cell(scene, Vector2i(1, 3))
	assert_true(scene.controller.board().has_tile(Vector2i(1, 3)))
	scene._unhandled_key_input(_key_event(KEY_H))
	assert_false(scene.controller.hint_open())
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(scene.controller.is_playing(), "Space starts Grow in Sandbox")
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(scene.controller.is_paused(), "Space pauses Grow in Sandbox")
	scene._unhandled_key_input(_key_event(KEY_Z, true, false, false))
	assert_false(scene.controller.is_playing(), "Ctrl+Z stops playback in Sandbox")
	assert_false(scene.controller.board().has_tile(Vector2i(1, 3)), "Ctrl+Z undoes edit in Sandbox")


func test_error_overlay_blocks_shortcuts_and_timer_advance() -> void:
	var scene: SgPlayScene = _new_scene(["res://project.godot", CARD_FIXTURE_01])
	await wait_process_frame()
	assert_true((_node(scene, "ErrorOverlay") as Control).visible)
	assert_eq(scene.controller.current_card_index(), 0)
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	var timer: Timer = _timer(scene)
	var tiles_before: Array = scene.controller.board().get_tile_cells()
	var status_before: String = _label(scene, "StatusLabel").text
	var undo_before: int = scene.controller.undo_depth()
	assert_false(scene.controller.is_playing())
	assert_true(timer.is_stopped())
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_false(scene.controller.is_playing())
	assert_true(timer.is_stopped())
	scene._dispatch_keyboard_shortcut_for_test(KEY_SPACE)
	assert_false(scene.controller.is_playing())
	scene._unhandled_key_input(_key_event(KEY_Z, true, false, false))
	assert_eq(scene.controller.undo_depth(), undo_before)
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(scene.controller.board().get_tile_cells(), tiles_before)
	scene._dispatch_keyboard_shortcut_for_test(KEY_Z, true, false, false)
	assert_eq(scene.controller.undo_depth(), undo_before)
	assert_eq(scene.controller.board().get_tile_cells(), tiles_before)
	scene._unhandled_key_input(_key_event(KEY_H))
	assert_false(scene.controller.hint_open())
	assert_false((_node(scene, "SeedNoteOverlay") as Control).visible)
	scene._dispatch_keyboard_shortcut_for_test(KEY_H)
	assert_false(scene.controller.hint_open())
	assert_false((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_eq(_label(scene, "StatusLabel").text, status_before)
	# A stale timer callback during the modal guard neither advances nor restarts playback.
	var grow_result: SgPlayController.ActionResult = scene.controller.grow()
	assert_true(grow_result.ok)
	assert_true(scene.controller.is_playing())
	var tick_before: int = scene.controller.current_tick()
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), tick_before)
	assert_true(timer.is_stopped())
	assert_true((_node(scene, "ErrorOverlay") as Control).visible)


func test_focus_neighbors_are_scoped_to_visible_active_layer() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var cards_chain: Array[Control] = scene._focus_chain()
	assert_true(cards_chain.has(_button(scene, "GrowButton")))
	assert_true(cards_chain.has(_button(scene, "CardsTab")))
	assert_false(cards_chain.has(_button(scene, "SeedCloseButton")))
	assert_false(cards_chain.has(_button(scene, "ErrorContinueButton")))
	assert_false(cards_chain.has(_button(scene, "PreviousSeedButton")))
	assert_false(cards_chain.has(_button(scene, "NextSeedButton")))
	_assert_focus_neighbors_visible(scene)
	_assert_focus_traversal_stays_visible(cards_chain)
	# Sandbox layer exposes tabs, seed controls, tray and actions; card-only controls stay out.
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	var sandbox_chain: Array[Control] = scene._focus_chain()
	assert_eq(sandbox_chain.size(), 16)
	for expected_name: String in [
		"CardsTab",
		"SandboxTab",
		"GardenShedButton",
		"PostcardsButton",
		"PreviousSeedButton",
		"NextSeedButton",
		"ResetButton",
		"GrowButton",
	]:
		assert_true(sandbox_chain.has(_button(scene, expected_name)), expected_name)
	for unavailable_name: String in ["RotateButton", "RemoveButton", "UndoButton"]:
		assert_false(sandbox_chain.has(_button(scene, unavailable_name)), unavailable_name)
	for slot: Button in scene.get_tray_buttons().values():
		assert_true(sandbox_chain.has(slot), "sandbox tray focus: " + slot.name)
		assert_ne(slot.focus_next, NodePath(""))
		assert_ne(slot.focus_previous, NodePath(""))
	assert_false(sandbox_chain.has(_button(scene, "HintButton")))
	assert_false(sandbox_chain.has(_button(scene, "PreviousCardButton")))
	assert_false(sandbox_chain.has(_button(scene, "NextCardButton")))
	assert_false(sandbox_chain.has(_button(scene, "CompletionNextCardButton")))
	assert_false(sandbox_chain.has(_button(scene, "CompletionPostcardsButton")))
	_assert_focus_neighbors_visible(scene)
	_assert_focus_traversal_stays_visible(sandbox_chain)
	_press(scene, "CardsTab")
	await wait_process_frame()
	# Seed Note modal layer exposes only its close control.
	_press(scene, "HintButton")
	await wait_process_frame()
	assert_true(scene.controller.hint_open())
	var seed_chain: Array[Control] = scene._focus_chain()
	assert_eq(seed_chain.size(), 1)
	assert_eq(seed_chain[0], _button(scene, "SeedCloseButton"))
	_assert_focus_neighbors_visible(scene)
	_assert_focus_traversal_stays_visible(seed_chain)
	_press(scene, "SeedCloseButton")
	await wait_process_frame()
	assert_false(scene.controller.hint_open())
	assert_true(scene._focus_chain().has(_button(scene, "GrowButton")))
	# Error modal layer exposes only Continue when a fallback valid card exists.
	var error_scene: SgPlayScene = _new_scene(["res://project.godot", CARD_FIXTURE_01])
	await wait_process_frame()
	assert_true((_node(error_scene, "ErrorOverlay") as Control).visible)
	var error_chain: Array[Control] = error_scene._focus_chain()
	assert_eq(error_chain.size(), 1)
	assert_eq(error_chain[0], _button(error_scene, "ErrorContinueButton"))
	_assert_focus_neighbors_visible(error_scene)
	_assert_focus_traversal_stays_visible(error_chain)


func test_timer_timeout_applies_tick_events_and_stops_on_completion_and_guards() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var timer: Timer = _timer(scene)
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	var total_before: int = scene.controller.total_ticks()
	assert_gte(total_before, 1)
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), 1)
	assert_eq(_label(scene, "TickLabel").text, tr("SG_LABEL_TICK") % 1)
	assert_false(view.get_pulses().is_empty())
	assert_false(timer.is_stopped())
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), 2)
	assert_false(view.get_pulses().is_empty())
	# Hint open or a tab switch prevents stale timer callbacks from advancing.
	_press(scene, "HintButton")
	assert_true(scene.controller.is_paused())
	var tick_at_pause: int = scene.controller.current_tick()
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), tick_at_pause)
	assert_true(timer.is_stopped())
	_press(scene, "SeedCloseButton")
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), tick_at_pause)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	_press(scene, "SandboxTab")
	var tick_in_sandbox: int = scene.controller.current_tick()
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), tick_in_sandbox)
	assert_true(timer.is_stopped())
	_press(scene, "CardsTab")
	# Fresh run to completion via timeout handler, then stale callbacks are no-ops.
	_press(scene, "ResetButton")
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	var guard: int = 0
	var saw_block: bool = false
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		if not view.get_blocks().is_empty():
			saw_block = true
		guard += 1
	assert_true(saw_block)
	assert_true(scene.controller.is_completed())
	assert_true(timer.is_stopped())
	var completed_tick: int = scene.controller.current_tick()
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), completed_tick)
	assert_true(timer.is_stopped())
	# initialize_for_paths stops any running timer.
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ResetButton")
	scene.initialize_for_paths([CARD_FIXTURE_01])
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())


func test_tab_press_while_playing_stops_playback_and_clears_transient() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var timer: Timer = _timer(scene)
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	scene._on_playback_timer_timeout()
	assert_false(view.get_pulses().is_empty())
	# Pressing the already active Cards tab still stops an active run.
	_press(scene, "CardsTab")
	assert_false(scene.controller.is_playing())
	assert_true(timer.is_stopped())
	assert_eq(scene.controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_false(view.has_transient())
	assert_eq(_button(scene, "GrowButton").text, tr("SG_ACTION_GROW"))
	assert_eq(_label(scene, "TickLabel").text, tr("SG_LABEL_TICK") % 0)


func test_reduced_motion_and_signal_labels_binding_refresh_view() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	scene.controller.set_reduced_motion(true)
	scene.controller.set_signal_labels(true)
	scene.refresh_view()
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_true(bool(snapshot["reduced_motion"]))
	assert_true(bool(snapshot["signal_labels"]))
	assert_eq(snapshot["tray_tile"], Sg.NO_TILE_TYPE)
	scene.controller.set_reduced_motion(false)
	scene.controller.set_signal_labels(false)
	scene.refresh_view()
	snapshot = view.get_render_snapshot()
	assert_false(bool(snapshot["reduced_motion"]))
	assert_false(bool(snapshot["signal_labels"]))
	# Reduced motion playback emits static markers and settles immediately.
	scene.controller.set_reduced_motion(true)
	scene.controller.set_signal_labels(true)
	scene.refresh_view()
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	scene._on_playback_timer_timeout()
	snapshot = view.get_render_snapshot()
	var reduced_badges: Array[Dictionary] = view.get_signal_cue_badges()
	assert_eq(reduced_badges.size(), (snapshot["cues"] as Array).size())
	assert_gte(reduced_badges.size(), 1)
	for badge: Dictionary in reduced_badges:
		var badge_rect: Rect2 = badge["rect"]
		assert_gte(badge_rect.position.x, 0.0)
		assert_gte(badge_rect.position.y, 0.0)
		assert_lte(badge_rect.end.x, view.size.x)
		assert_lte(badge_rect.end.y, view.size.y)
	if not snapshot["pulses"].is_empty():
		assert_true(bool(snapshot["pulses"][0]["static_marker"]))
	if not snapshot["blocks"].is_empty():
		assert_true(bool(snapshot["blocks"][0]["static_marker"]))
	if not scene.controller.is_completed():
		var guard: int = 0
		while scene.controller.is_playing() and guard < 80:
			scene._on_playback_timer_timeout()
			guard += 1
	snapshot = view.get_render_snapshot()
	assert_true(bool(snapshot["flowers"][Vector2i(3, 1)]["bloomed"]))
	assert_false(view.has_flourish(Vector2i(3, 1)))


func test_exit_tree_stops_timer() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var timer: Timer = _timer(scene)
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	assert_false(timer.is_stopped())
	remove_child(scene)
	assert_true(timer.is_stopped())


func test_action_row_fits_longest_labels_and_tabs_mark_active_without_colour() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_02, CARD_FIXTURE_01])
	await wait_process_frame()
	_click_cell(scene, Vector2i(2, 0))
	assert_true(_button(scene, "ContextButton").visible)
	assert_eq(_button(scene, "ContextButton").text, tr("SG_ACTION_SWITCH_FILTER"))
	_assert_action_row_fits(scene)
	_assert_status_row_fits(scene)
	_press(scene, "ContextButton")
	_click_cell(scene, Vector2i(3, 1))
	assert_eq(_button(scene, "ContextButton").text, tr("SG_ACTION_OPEN_VALVE"))
	_assert_action_row_fits(scene)
	_assert_status_row_fits(scene)
	_press(scene, "ContextButton")
	assert_eq(_button(scene, "ContextButton").text, tr("SG_ACTION_CLOSE_VALVE"))
	_assert_action_row_fits(scene)
	_assert_status_row_fits(scene)
	_click_cell(scene, Vector2i(4, 0))
	var guard: int = 0
	while guard < 4 and not scene.controller.completion_visible():
		_press(scene, "GrowButton")
		scene._playback_timer.stop()
		var inner: int = 0
		while scene.controller.is_playing() and inner < 80:
			scene._on_playback_timer_timeout()
			inner += 1
		if not scene.controller.completion_visible():
			_press(scene, "RotateButton")
		guard += 1
	assert_true(scene.controller.completion_visible())
	# Longest combo: Grow again + Undo + Reset + Hint in ActionRow; Switch filter in ContextRow.
	_click_cell(scene, Vector2i(2, 0))
	await wait_process_frame()
	assert_eq(_button(scene, "GrowButton").text, tr("SG_ACTION_GROW_AGAIN"))
	assert_eq(_button(scene, "ContextButton").text, tr("SG_ACTION_SWITCH_FILTER"))
	assert_true(_button(scene, "UndoButton").visible)
	var action_row: Node = _node(scene, "ActionRow")
	assert_eq(action_row.get_child_count(), 4)
	assert_true(_button(scene, "GrowButton").get_parent() == action_row)
	assert_true(_button(scene, "UndoButton").get_parent() == action_row)
	assert_true(_button(scene, "ResetButton").get_parent() == action_row)
	assert_true(_button(scene, "HintButton").get_parent() == action_row)
	assert_true(_button(scene, "ContextButton").get_parent() == _node(scene, "ContextRow"))
	assert_true(_button(scene, "ContextButton").visible)
	_assert_action_row_fits(scene)
	_assert_status_row_fits(scene)
	var row: Control = _node(scene, "ActionRow") as Control
	assert_lte(row.get_global_rect().end.x, 624.0)
	var completion: PanelContainer = _node(scene, "CompletionPanel") as PanelContainer
	var note: Label = _label(scene, "CompletionNote")
	assert_true(completion.visible)
	assert_lte(note.get_line_count(), 2)
	assert_eq(note.get_visible_line_count(), note.get_line_count())
	assert_lte(note.get_global_rect().end.x, completion.get_global_rect().end.x - 8.0)
	# Tabs keep semantic icons and rely solely on ui_tab_active.png (no duplicate ActiveTabMarker).
	var cards_tab: Button = _button(scene, "CardsTab")
	var sandbox_tab: Button = _button(scene, "SandboxTab")
	assert_true(cards_tab.icon.resource_path.ends_with("ui_icon_cards.png"))
	assert_true(sandbox_tab.icon.resource_path.ends_with("ui_icon_sandbox.png"))
	assert_true(cards_tab.button_pressed)
	var cards_normal: StyleBoxTexture = cards_tab.get_theme_stylebox("normal") as StyleBoxTexture
	var cards_pressed: StyleBoxTexture = cards_tab.get_theme_stylebox("pressed") as StyleBoxTexture
	assert_not_null(cards_normal)
	assert_not_null(cards_pressed)
	assert_true(cards_normal.texture.resource_path.ends_with("ui_tab_inactive.png"))
	assert_true(cards_pressed.texture.resource_path.ends_with("ui_tab_active.png"))
	assert_null(scene.find_child("ActiveTabMarker", true, false))
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_false(cards_tab.button_pressed)
	assert_true(sandbox_tab.button_pressed)
	assert_eq(cards_tab.icon.resource_path, "res://assets/art/ui/ui_icon_cards.png")
	assert_eq(sandbox_tab.icon.resource_path, "res://assets/art/ui/ui_icon_sandbox.png")


func test_resume_restores_last_valid_mode_and_card_with_fallback_and_fresh_boards() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	# First launch starts on Card 1 and records it as the last active card.
	assert_false(scene.controller.is_sandbox_tab())
	assert_eq(scene.controller.current_card().id, "fixture_01_valve")
	assert_eq(store.get_last_mode(), "cards")
	assert_eq(store.get_last_card_id(), "fixture_01_valve")
	# Card boards start from each card's initial layout, never a mutated snapshot.
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	_press(scene, "NextCardButton")
	assert_eq(scene.controller.current_card().id, "fixture_02_channels")
	assert_eq(store.get_last_card_id(), "fixture_02_channels")
	_press(scene, "PreviousCardButton")
	assert_eq(scene.controller.current_card().id, "fixture_01_valve")
	assert_false(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(store.get_last_card_id(), "fixture_01_valve")
	# Switching tabs persists the mode and the current card id.
	_press(scene, "NextCardButton")
	_press(scene, "SandboxTab")
	assert_true(scene.controller.is_sandbox_tab())
	assert_eq(store.get_last_mode(), "sandbox")
	assert_eq(store.get_last_card_id(), "fixture_02_channels")
	# Sandbox resume persists without transient card/mode writes.
	var progress_signals: Array[int] = [0]
	store.progress_changed.connect(func() -> void: progress_signals[0] = progress_signals[0] + 1)
	var sandbox_resume: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	assert_true(sandbox_resume.controller.is_sandbox_tab())
	assert_eq(sandbox_resume.controller.current_card().id, "fixture_02_channels")
	assert_eq(store.get_last_mode(), "sandbox")
	assert_eq(store.get_last_card_id(), "fixture_02_channels")
	assert_eq(progress_signals[0], 0)
	# Sandbox resumes with the saved card when the saved id is unknown, keeping mode.
	store.set_last_active("sandbox", "missing_card_id")
	var sandbox_fallback: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	assert_true(sandbox_fallback.controller.is_sandbox_tab())
	assert_eq(sandbox_fallback.controller.current_card().id, "fixture_01_valve")
	assert_eq(store.get_last_card_id(), "fixture_01_valve")
	# Cards mode resumes a valid saved card.
	store.set_last_active("cards", "fixture_03_gate")
	var card_resume: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	assert_false(card_resume.controller.is_sandbox_tab())
	assert_eq(card_resume.controller.current_card().id, "fixture_03_gate")
	assert_eq(store.get_last_mode(), "cards")
	# Unknown or missing card ids fall back to the first valid card.
	store.set_last_active("cards", "missing_card_id")
	var fallback: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	assert_false(fallback.controller.is_sandbox_tab())
	assert_eq(fallback.controller.current_card().id, "fixture_01_valve")
	assert_eq(store.get_last_card_id(), "fixture_01_valve")
	# A saved card that is no longer available falls back to the first loaded card.
	store.set_last_active("cards", "fixture_04_loop")
	var partial: SgPlayScene = _new_scene([CARD_FIXTURE_01, CARD_FIXTURE_02])
	await wait_process_frame()
	assert_eq(partial.controller.current_card().id, "fixture_01_valve")
	assert_eq(store.get_last_card_id(), "fixture_01_valve")


func test_accessibility_settings_sync_live_from_shed_and_store_and_on_reload() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_false(scene.controller.should_reduce_motion())
	assert_false(scene.controller.should_show_signal_labels())
	assert_false(bool(snapshot["reduced_motion"]))
	assert_false(bool(snapshot["signal_labels"]))
	assert_eq(_settings_connection_count(store, scene), 1)
	# Rebuilding the controller keeps a single settings connection.
	scene.initialize_for_paths([CARD_FIXTURE_01])
	await wait_process_frame()
	assert_eq(_settings_connection_count(store, scene), 1)
	# Toggling through Garden Shed controls applies live to controller and BoardView.
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	var shed: SgGardenShedPage = scene._garden_shed_page
	assert_true(shed.is_open())
	var reduced_toggle: Control = _node(shed, "ReducedMotionToggle") as Control
	var labels_toggle: Control = _node(shed, "SignalLabelsToggle") as Control
	reduced_toggle.call("toggle")
	await wait_process_frame()
	assert_true(store.is_reduced_motion())
	assert_true(scene.controller.should_reduce_motion())
	snapshot = view.get_render_snapshot()
	assert_true(bool(snapshot["reduced_motion"]))
	labels_toggle.call("toggle")
	await wait_process_frame()
	assert_true(store.is_signal_labels_enabled())
	assert_true(scene.controller.should_show_signal_labels())
	snapshot = view.get_render_snapshot()
	assert_true(bool(snapshot["signal_labels"]))
	# ProfileStore changes refresh a live scene even while the shed is closed.
	_press(scene, "BackButton")
	await wait_process_frame()
	assert_false(shed.is_open())
	store.set_reduced_motion(false)
	store.set_signal_labels_enabled(false)
	await wait_process_frame()
	assert_false(scene.controller.should_reduce_motion())
	assert_false(scene.controller.should_show_signal_labels())
	snapshot = view.get_render_snapshot()
	assert_false(bool(snapshot["reduced_motion"]))
	assert_false(bool(snapshot["signal_labels"]))
	# Persisted settings apply at startup on a freshly loaded scene.
	store.set_reduced_motion(true)
	store.set_signal_labels_enabled(true)
	await wait_process_frame()
	store.load_profile()
	assert_true(store.is_reduced_motion())
	assert_true(store.is_signal_labels_enabled())
	var reloaded: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var reloaded_view: SgBoardView = _node(reloaded, "BoardView") as SgBoardView
	assert_true(reloaded.controller.should_reduce_motion())
	assert_true(reloaded.controller.should_show_signal_labels())
	var reloaded_snapshot: Dictionary = reloaded_view.get_render_snapshot()
	assert_true(bool(reloaded_snapshot["reduced_motion"]))
	assert_true(bool(reloaded_snapshot["signal_labels"]))
	# Leaving the tree disconnects from ProfileStore settings similarly.
	remove_child(scene)
	assert_eq(_settings_connection_count(store, scene), 0)


func test_error_overlay_disabled_continue_opens_garden_shed_on_esc_and_back() -> void:
	var scene: SgPlayScene = _new_scene([])
	await wait_process_frame()
	var overlay: Control = _node(scene, "ErrorOverlay") as Control
	var continue_button: Button = _button(scene, "ErrorContinueButton")
	assert_true(overlay.visible)
	assert_true(continue_button.disabled)
	var shed: SgGardenShedPage = scene._garden_shed_page
	scene._unhandled_key_input(_key_event(KEY_ESCAPE))
	await wait_process_frame()
	assert_true(shed.is_open())
	# Back closes the open shed, then reopens it from the disabled error overlay.
	scene._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_true(overlay.visible)
	scene._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frame()
	assert_true(shed.is_open())
	# The test shortcut helper matches runtime Esc precedence while overlay is shown.
	scene._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frame()
	assert_false(shed.is_open())
	scene._dispatch_keyboard_shortcut_for_test(KEY_ESCAPE)
	await wait_process_frame()
	assert_true(shed.is_open())


func test_escape_with_visible_error_overlay_continues_when_enabled_and_skips_shortcuts() -> void:
	var scene: SgPlayScene = _new_scene(["res://project.godot", CARD_FIXTURE_01])
	await wait_process_frame()
	var overlay: Control = _node(scene, "ErrorOverlay") as Control
	var continue_button: Button = _button(scene, "ErrorContinueButton")
	assert_true(overlay.visible)
	assert_false(continue_button.disabled)
	var shed: SgGardenShedPage = scene._garden_shed_page
	# Space remains blocked by the error overlay while Esc continues like runtime input.
	scene._dispatch_keyboard_shortcut_for_test(KEY_SPACE)
	assert_false(scene.controller.is_playing())
	assert_true(overlay.visible)
	scene._unhandled_key_input(_key_event(KEY_ESCAPE))
	await wait_process_frame()
	assert_false(overlay.visible)
	assert_false(shed.is_open())
	# Helper Esc path also resolves the error overlay through handle_back_request.
	var helper_scene: SgPlayScene = _new_scene(["res://project.godot", CARD_FIXTURE_01])
	await wait_process_frame()
	var helper_overlay: Control = _node(helper_scene, "ErrorOverlay") as Control
	assert_true(helper_overlay.visible)
	helper_scene._dispatch_keyboard_shortcut_for_test(KEY_ESCAPE)
	await wait_process_frame()
	assert_false(helper_overlay.visible)
	assert_false(helper_scene._garden_shed_page.is_open())


func test_reset_confirmed_from_sandbox_resets_blank_cards_fallback_preserves_settings_and_focus(
) -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	store.set_reduced_motion(true)
	_press(scene, "NextCardButton")
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	_press(scene, "NextSeedButton")
	assert_eq(scene.controller.sandbox_seed(), "two_brooks")
	assert_eq(store.get_sandbox_seed(), "two_brooks")
	var prev_seed: Button = _button(scene, "PreviousSeedButton")
	prev_seed.grab_focus()
	await wait_process_frame()
	assert_eq(get_viewport().gui_get_focus_owner(), prev_seed)
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	var shed: SgGardenShedPage = scene._garden_shed_page
	assert_true(shed.is_open())
	_press(scene, "ResetProgressButton")
	await wait_process_frame()
	assert_true(shed.is_reset_confirm_visible())
	_press(scene, "ResetConfirmButton")
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_false(scene.controller.is_sandbox_tab())
	assert_eq(scene.controller.current_card().id, "fixture_01_valve")
	assert_eq(scene.controller.sandbox_seed(), "blank")
	assert_eq(scene.controller.sandbox_layout(), {"seed": "blank", "tiles": []})
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_eq(store.get_last_mode(), "cards")
	assert_eq(store.get_last_card_id(), "fixture_01_valve")
	assert_true(store.is_reduced_motion())
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	assert_not_null(focus_owner)
	assert_true(focus_owner.is_visible_in_tree())
	assert_true(
		(
			focus_owner == _button(scene, "CardsTab")
			or focus_owner == _button(scene, "GardenShedButton")
		)
	)


func _settings_connection_count(store: Node, scene: SgPlayScene) -> int:
	var count: int = 0
	for conn: Dictionary in store.get_signal_connection_list(&"settings_changed"):
		var callable: Callable = conn["callable"]
		if callable.get_object() == scene:
			count += 1
	return count


func _solve_fixture_01(scene: SgPlayScene) -> void:
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(scene.controller.completion_visible())


func test_completion_unlocks_postcard_once_shows_saved_note_and_opens_postcards() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	_solve_fixture_01(scene)
	await wait_process_frame()
	assert_true(scene.controller.completion_visible())
	assert_eq(store.get_completed_cards().size(), 1)
	assert_eq(store.get_completed_cards()[0], "fixture_01_valve")
	assert_eq(store.get_unlocked_postcards().size(), 1)
	assert_eq(store.get_unlocked_postcards()[0], "postcard_01_fixture")
	assert_true((_node(scene, "CompletionPanel") as Control).visible)
	var saved: Label = _label(scene, "CompletionPostcardSavedLabel")
	assert_true(saved.visible)
	assert_eq(saved.text, tr("SG_COMPLETION_POSTCARD_SAVED"))
	assert_eq(scene.controller.completion_postcard_saved_key(), "SG_COMPLETION_POSTCARD_SAVED")
	var postcards_button: Button = _button(scene, "CompletionPostcardsButton")
	assert_true(postcards_button.visible)
	assert_eq(postcards_button.focus_mode, Control.FOCUS_ALL)
	assert_gte(postcards_button.get_combined_minimum_size().x, 44.0)
	assert_gte(postcards_button.get_combined_minimum_size().y, 44.0)
	assert_eq(postcards_button.tooltip_text, tr("SG_ACTION_POSTCARDS"))
	# Replaying the solved card keeps completion data idempotent.
	_press(scene, "GrowButton")
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(scene.controller.completion_visible())
	assert_eq(store.get_completed_cards().size(), 1)
	assert_eq(store.get_unlocked_postcards().size(), 1)
	# Unlock a real scrapbook page and open Postcards from the completion panel.
	store.record_card_complete("card_01_first_sprout", "postcard_01_first_sprout")
	await wait_process_frame()
	assert_eq(store.get_unlocked_postcards().size(), 2)
	postcards_button.grab_focus()
	await wait_process_frame()
	_press(scene, "CompletionPostcardsButton")
	await wait_process_frame()
	var page: SgPostcardsPage = scene._postcards_page
	assert_not_null(page)
	assert_true(page.is_open())
	assert_true(page.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), page.back_button())
	assert_eq(page.entry_count(), 20)
	assert_true(page.is_entry_unlocked(0))
	assert_eq(page.entry_title_text(0), tr("POSTCARD_01_TITLE"))
	assert_eq(page.entry_big_idea_text(0), tr("POSTCARD_01_BIG_IDEA"))
	assert_false(page.is_entry_unlocked(1))
	# Shortcuts are ignored while Postcards is open.
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(scene.controller.completion_visible())
	# Back closes Postcards and returns to the same completion board state and focus.
	_press(scene, "PostcardsBackButton")
	await wait_process_frame()
	assert_false(page.is_open())
	assert_false(page.visible)
	assert_true(scene.controller.completion_visible())
	assert_true((_node(scene, "CompletionPanel") as Control).visible)
	assert_true((_node(scene, "HeaderPanel") as Control).visible == false)
	assert_eq(get_viewport().gui_get_focus_owner(), postcards_button)


func test_garden_shed_nav_esc_back_pause_resume_cancel_and_reset_flow() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	var shed_button: Button = _button(scene, "GardenShedButton")
	assert_true(shed_button.visible)
	assert_eq(shed_button.focus_mode, Control.FOCUS_ALL)
	assert_gte(shed_button.get_combined_minimum_size().x, 44.0)
	assert_gte(shed_button.get_combined_minimum_size().y, 44.0)
	assert_eq(shed_button.tooltip_text, tr("SG_NAV_GARDEN_SHED"))
	var shed: SgGardenShedPage = scene._garden_shed_page
	assert_not_null(shed)
	assert_false(shed.is_open())
	var timer: Timer = _timer(scene)
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	# Main-nav button opens the shed, pauses playback, and traps focus in the shed.
	shed_button.grab_focus()
	await wait_process_frame()
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	assert_true(shed.is_open())
	assert_true(shed.visible)
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	assert_not_null(focus_owner)
	assert_true(shed.is_ancestor_of(focus_owner))
	assert_eq(scene._focus_chain().size(), 0)
	var undo_before: int = scene.controller.undo_depth()
	var status_before: int = scene.controller.playback_status()
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	scene._unhandled_key_input(_key_event(KEY_Z, true))
	scene._unhandled_key_input(_key_event(KEY_H))
	assert_true(shed.is_open())
	assert_eq(scene.controller.playback_status(), status_before)
	assert_eq(scene.controller.undo_depth(), undo_before)
	assert_false(scene.controller.hint_open())
	# Resume closes the shed, resumes playback, and keeps the same board state.
	_press(scene, "ResumeButton")
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_false(shed.visible)
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	# Esc opens the shed from gameplay; while paused the shed keeps it paused.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_paused())
	scene._unhandled_key_input(_key_event(KEY_ESCAPE))
	await wait_process_frame()
	assert_true(shed.is_open())
	assert_true(scene.controller.is_paused())
	assert_true(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	# Android Back / handle_back_request backs out of the shed without quitting.
	scene._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_true(scene.controller.is_paused())
	var back_owner: Control = get_viewport().gui_get_focus_owner()
	assert_true(back_owner != null)
	# Record progress and reopen the shed for cancel and confirmed reset checks.
	store.record_card_complete("card_01_first_sprout", "postcard_01_first_sprout")
	store.set_sandbox({"notes": "kept"})
	assert_eq(store.get_completed_cards().size(), 1)
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	assert_true(shed.is_open())
	_press(scene, "ResetProgressButton")
	await wait_process_frame()
	assert_true(shed.is_reset_confirm_visible())
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(shed.is_reset_confirm_visible())
	_press(scene, "ResetCancelButton")
	await wait_process_frame()
	assert_false(shed.is_reset_confirm_visible())
	assert_true(shed.is_open())
	assert_eq(store.get_completed_cards().size(), 1)
	assert_eq(store.get_unlocked_postcards().size(), 1)
	_press(scene, "ResetConfirmButton")
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_false(shed.visible)
	assert_false(shed.is_reset_confirm_visible())
	assert_false(scene.controller.is_sandbox_tab())
	assert_eq(scene.controller.current_card().id, "fixture_01_valve")
	assert_false(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(scene.controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_true(timer.is_stopped())
	assert_false(view.has_transient())
	assert_eq(scene.controller.undo_depth(), 0)
	assert_true(store.get_completed_cards().is_empty())
	assert_true(store.get_unlocked_postcards().is_empty())
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_eq(store.get_last_mode(), "cards")
	assert_eq(store.get_last_card_id(), "fixture_01_valve")


func test_main_nav_postcards_button_shortcuts_back_and_focus_restore() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var postcards_button: Button = _button(scene, "PostcardsButton")
	assert_true(postcards_button.visible)
	assert_eq(postcards_button.focus_mode, Control.FOCUS_ALL)
	assert_gte(postcards_button.get_combined_minimum_size().x, 44.0)
	assert_gte(postcards_button.get_combined_minimum_size().y, 44.0)
	assert_eq(postcards_button.tooltip_text, tr("SG_NAV_POSTCARDS"))
	var page: SgPostcardsPage = scene._postcards_page
	assert_not_null(page)
	assert_false(page.is_open())
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "RotateButton")
	var board_before: Dictionary = {
		"current": scene.controller.current_card().id,
		"valve": scene.controller.board().get_tile(Vector2i(2, 1)).valve_open,
		"undo": scene.controller.undo_depth(),
	}
	postcards_button.grab_focus()
	await wait_process_frame()
	_press(scene, "PostcardsButton")
	await wait_process_frame()
	assert_true(page.is_open())
	assert_true(page.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), page.back_button())
	assert_eq(scene._focus_chain().size(), 0)
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	scene._unhandled_key_input(_key_event(KEY_Z, true))
	assert_eq(scene.controller.current_card().id, board_before["current"])
	assert_eq(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open, board_before["valve"])
	assert_eq(scene.controller.undo_depth(), board_before["undo"])
	# Back closes the page and returns focus to the opener with board state intact.
	_press(scene, "PostcardsBackButton")
	await wait_process_frame()
	assert_false(page.is_open())
	assert_eq(get_viewport().gui_get_focus_owner(), postcards_button)
	assert_eq(scene.controller.current_card().id, board_before["current"])
	assert_eq(scene.controller.board().get_tile(Vector2i(2, 1)).valve_open, board_before["valve"])
	assert_eq(scene.controller.undo_depth(), board_before["undo"])
	# Android Back while Postcards is open closes Postcards rather than opening the shed.
	_press(scene, "PostcardsButton")
	await wait_process_frame()
	assert_true(page.is_open())
	scene._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frame()
	assert_false(page.is_open())
	assert_false(scene._garden_shed_page.is_open())
	assert_eq(scene.controller.current_card().id, board_before["current"])
	# Android Back closes the hint overlay first, then opens the shed when idle.
	_press(scene, "HintButton")
	await wait_process_frame()
	assert_true(scene.controller.hint_open())
	scene.handle_back_request()
	await wait_process_frame()
	assert_false(scene.controller.hint_open())
	assert_false(scene._garden_shed_page.is_open())
	scene.handle_back_request()
	await wait_process_frame()
	assert_true(scene._garden_shed_page.is_open())
	assert_eq(scene.controller.current_card().id, board_before["current"])


func test_hint_and_error_overlay_focus_enter_and_restore() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var seed_overlay: Control = _node(scene, "SeedNoteOverlay") as Control
	var seed_close: Button = _button(scene, "SeedCloseButton")
	var previous_focus: Button = _button(scene, "GrowButton")
	previous_focus.grab_focus()
	await wait_process_frame()
	assert_eq(get_viewport().gui_get_focus_owner(), previous_focus)
	_press(scene, "HintButton")
	await wait_process_frame()
	assert_true(seed_overlay.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), seed_close)
	_press(scene, "SeedCloseButton")
	await wait_process_frame()
	assert_false(seed_overlay.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), previous_focus)
	# Error overlay focuses Continue on open and restores focus after dismissal.
	_ensure_card_fixtures()
	_button(scene, "RotateButton").grab_focus()
	await wait_process_frame()
	assert_eq(get_viewport().gui_get_focus_owner(), _button(scene, "RotateButton"))
	scene.initialize_for_paths(["res://project.godot", CARD_FIXTURE_01])
	_remove_card_fixtures()
	await wait_process_frame()
	assert_true((_node(scene, "ErrorOverlay") as Control).visible)
	var continue_button: Button = _button(scene, "ErrorContinueButton")
	assert_false(continue_button.disabled)
	assert_eq(get_viewport().gui_get_focus_owner(), continue_button)
	continue_button.pressed.emit()
	await wait_process_frame()
	assert_false((_node(scene, "ErrorOverlay") as Control).visible)
	assert_false(scene.controller.has_load_errors())
	assert_eq(get_viewport().gui_get_focus_owner(), _button(scene, "RotateButton"))


func test_completion_overlay_focus_enters_and_restores_on_next_card() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01, CARD_FIXTURE_02])
	await wait_process_frame()
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	var grow_button: Button = _button(scene, "GrowButton")
	grow_button.grab_focus()
	await wait_process_frame()
	assert_eq(get_viewport().gui_get_focus_owner(), grow_button)
	_press(scene, "GrowButton")
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	await wait_process_frame()
	assert_true(scene.controller.completion_visible())
	var panel: Control = _node(scene, "CompletionPanel") as Control
	var next_button: Button = _button(scene, "CompletionNextCardButton")
	assert_true(panel.visible)
	assert_true(panel.is_ancestor_of(get_viewport().gui_get_focus_owner()))
	assert_eq(get_viewport().gui_get_focus_owner(), next_button)
	var chain: Array[Control] = scene._focus_chain()
	assert_true(chain.has(next_button))
	assert_true(chain.has(_button(scene, "CompletionPostcardsButton")))
	next_button.pressed.emit()
	await wait_process_frame()
	assert_false(scene.controller.completion_visible())
	assert_false(panel.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), grow_button)


func test_modal_focus_restores_on_escape_back_and_hidden_opener_fallback() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01, CARD_FIXTURE_02])
	await wait_process_frame()
	var hint_button: Button = _button(scene, "HintButton")
	hint_button.grab_focus()
	await wait_process_frame()
	_press(scene, "HintButton")
	await wait_process_frame()
	assert_true((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_eq(get_viewport().gui_get_focus_owner(), _button(scene, "SeedCloseButton"))
	scene._unhandled_key_input(_key_event(KEY_ESCAPE))
	await wait_process_frame()
	assert_false((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_eq(get_viewport().gui_get_focus_owner(), hint_button)
	_press(scene, "HintButton")
	await wait_process_frame()
	scene.handle_back_request()
	await wait_process_frame()
	assert_false((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_eq(get_viewport().gui_get_focus_owner(), hint_button)
	# If the invoking control is no longer usable, focus falls back to a logical default.
	var prev_button: Button = _button(scene, "PreviousCardButton")
	prev_button.grab_focus()
	await wait_process_frame()
	scene._on_hint_pressed()
	await wait_process_frame()
	assert_true((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_eq(get_viewport().gui_get_focus_owner(), _button(scene, "SeedCloseButton"))
	prev_button.focus_mode = Control.FOCUS_NONE
	_press(scene, "SeedCloseButton")
	await wait_process_frame()
	assert_false((_node(scene, "SeedNoteOverlay") as Control).visible)
	assert_eq(get_viewport().gui_get_focus_owner(), _button(scene, "NextCardButton"))
	# Error overlay Escape resolves through Continue and restores the invoking control.
	_ensure_card_fixtures()
	var rotate_button: Button = _button(scene, "RotateButton")
	rotate_button.grab_focus()
	await wait_process_frame()
	scene.initialize_for_paths(["res://project.godot", CARD_FIXTURE_01])
	_remove_card_fixtures()
	await wait_process_frame()
	assert_eq(get_viewport().gui_get_focus_owner(), _button(scene, "ErrorContinueButton"))
	scene._unhandled_key_input(_key_event(KEY_ESCAPE))
	await wait_process_frame()
	assert_false(scene.controller.has_load_errors())
	assert_false((_node(scene, "ErrorOverlay") as Control).visible)
	assert_eq(get_viewport().gui_get_focus_owner(), rotate_button)
	# Garden Shed reset confirmation returns focus on Android Back/cancel.
	var shed_button: Button = _button(scene, "GardenShedButton")
	shed_button.grab_focus()
	await wait_process_frame()
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	var reset_button: Button = _button(scene, "ResetProgressButton")
	reset_button.grab_focus()
	await wait_process_frame()
	_press(scene, "ResetProgressButton")
	await wait_process_frame()
	assert_true(scene._garden_shed_page.is_reset_confirm_visible())
	assert_eq(get_viewport().gui_get_focus_owner(), _button(scene, "ResetCancelButton"))
	scene.handle_back_request()
	await wait_process_frame()
	assert_false(scene._garden_shed_page.is_reset_confirm_visible())
	assert_eq(get_viewport().gui_get_focus_owner(), reset_button)


func test_status_row_keeps_long_locale_context_button_and_side_info_in_safe_area() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_02, CARD_FIXTURE_01])
	await wait_process_frame()
	_click_cell(scene, Vector2i(2, 0))
	await wait_process_frame()
	var row: Control = _node(scene, "StatusRow") as Control
	var context_button: Button = _button(scene, "ContextButton")
	var side_info: Control = _node(scene, "SideInfo") as Control
	var status_label: Label = _label(scene, "StatusLabel")
	var tick_label: Label = _label(scene, "TickLabel")
	var selection_label: Label = _label(scene, "SelectionLabel")
	assert_true(context_button.visible)
	var long_context: String = (
		"Switch the garden water filter to the other channel " + "for this tile right now"
	)
	var long_status: String = (
		"Streams rest while the garden waits for a gentle turn of the channel "
		+ "and soft light reaches every flower today."
	)
	context_button.text = long_context
	context_button.tooltip_text = long_context
	tick_label.text = "Tick 12345678901234567890"
	selection_label.text = "A very long selected tile name with extra localized detail"
	scene.apply_status_text(long_status)
	await wait_process_frame()
	_assert_status_row_fits(scene)
	assert_eq(row.get_global_rect(), Rect2(24, 324, 296, 20))
	assert_lte(row.get_global_rect().end.y, 344.0)
	assert_eq(context_button.text, long_context)
	assert_eq(context_button.tooltip_text, long_context)
	assert_true(context_button.clip_text)
	assert_eq(context_button.text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_gte(context_button.get_global_rect().size.x, 44.0)
	assert_gte(context_button.get_global_rect().size.y, 44.0)
	assert_lte(context_button.get_global_rect().end.x, 624.0)
	assert_lte(side_info.get_global_rect().end.x, row.get_global_rect().end.x + 0.5)
	assert_lte(status_label.get_global_rect().end.x, row.get_global_rect().end.x + 0.5)
	assert_eq(status_label.tooltip_text, long_status)
	assert_lte(status_label.get_line_count(), 1)
	assert_eq(status_label.get_visible_line_count(), status_label.get_line_count())
	assert_eq(tick_label.get_visible_line_count(), tick_label.get_line_count())
	assert_eq(selection_label.get_visible_line_count(), selection_label.get_line_count())


func test_status_row_wraps_long_localized_copy_without_clipping_or_overlap() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01, CARD_FIXTURE_02])
	await wait_process_frame()
	var row: Control = _node(scene, "StatusRow") as Control
	var label: Label = _label(scene, "StatusLabel")
	var context_button: Button = _button(scene, "ContextButton")
	var short_rect: Rect2 = row.get_global_rect()
	assert_eq(short_rect, Rect2(24, 324, 296, 20))
	var long_text: String = (
		"Streams rest while the garden waits for a gentle turn of the channel "
		+ "and soft light reaches every flower today."
	)
	scene.apply_status_text(long_text)
	await wait_process_frame()
	assert_eq(label.text, long_text)
	assert_eq(label.tooltip_text, long_text)
	assert_true(label.clip_text)
	assert_eq(label.text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_eq(label.max_lines_visible, 1)
	var strip_rect: Rect2 = row.get_global_rect()
	assert_eq(strip_rect, Rect2(24, 324, 296, 20))
	assert_lte(strip_rect.end.x, 328.0)
	assert_lte(strip_rect.end.y, 344.0)
	assert_gte(context_button.get_global_rect().size.x, 44.0)
	assert_gte(context_button.get_global_rect().size.y, 44.0)
	_assert_status_row_fits(scene)
	scene.apply_status_text(tr("SG_STATUS_IDLE"))
	await wait_process_frame()
	assert_eq(row.get_global_rect(), Rect2(24, 324, 296, 20))
	_assert_status_row_fits(scene)


func test_multiple_load_errors_are_dismissed_together_and_land_on_valid_card() -> void:
	var malformed_path: String = "user://sg_scene_malformed_fixture.json"
	var malformed_file: FileAccess = FileAccess.open(malformed_path, FileAccess.WRITE)
	assert_not_null(malformed_file)
	malformed_file.store_string("{ definitely not json")
	malformed_file.close()
	var scene: SgPlayScene = _new_scene([malformed_path, "res://project.godot", CARD_FIXTURE_01])
	await wait_process_frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(malformed_path))
	assert_true(scene.controller.has_load_errors())
	assert_eq(scene.controller.load_errors().size(), 2)
	var overlay: Control = _node(scene, "ErrorOverlay") as Control
	var message: Label = _label(scene, "ErrorMessageLabel")
	var continue_button: Button = _button(scene, "ErrorContinueButton")
	assert_true(overlay.visible)
	assert_false(continue_button.disabled)
	assert_eq(message.text, tr("SG_LOAD_ERROR_MULTIPLE") % 2)
	assert_false(message.text.to_lower().contains("wrong"))
	assert_false(message.text.to_lower().contains("error"))
	assert_false(message.text.to_lower().contains("fail"))
	assert_eq(message.text, tr(scene.controller.load_error_message_key()) % 2)
	continue_button.pressed.emit()
	await wait_process_frame()
	assert_false(overlay.visible)
	assert_false(scene.controller.has_load_errors())
	assert_eq(scene.controller.load_errors().size(), 0)
	assert_null(scene.controller.active_load_error())
	assert_not_null(scene.controller.current_card())
	assert_eq(scene.controller.current_card().id, "fixture_01_valve")
	assert_eq(_label(scene, "TitleLabel").text, tr("CARD_01_TITLE"))
	_assert_focus_neighbors_visible(scene)


func test_load_error_overlay_queue_controls_inspect_every_entry_in_order_across_reload() -> void:
	var paths: Array = [
		"res://project.godot",
		"res://missing_queue_card_a.json",
		"user://sg_scene_malformed_queue_fixture.json",
		"res://games/signal_garden/data/cards/card_01_first_sprout.json",
	]
	var malformed_file: FileAccess = FileAccess.open(str(paths[2]), FileAccess.WRITE)
	assert_not_null(malformed_file)
	malformed_file.store_string("{ definitely not json")
	malformed_file.close()
	var scene: SgPlayScene = _new_scene(paths)
	await wait_process_frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(str(paths[2])))
	var overlay: Control = _node(scene, "ErrorOverlay") as Control
	var status: Label = _label(scene, "ErrorQueueStatusLabel")
	var detail: Label = _label(scene, "ErrorDetailLabel")
	var previous_button: Button = _button(scene, "ErrorPreviousButton")
	var next_button: Button = _button(scene, "ErrorNextButton")
	assert_true(overlay.visible)
	assert_eq(scene.controller.load_error_count(), 3)
	assert_true(previous_button.visible)
	assert_true(next_button.visible)
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [1, 3])
	assert_eq(detail.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	assert_eq(detail.max_lines_visible, 2)
	assert_eq(detail.text, tr(ControllerScript.KEY_LOAD_ERROR_CARD))
	assert_string_contains(detail.tooltip_text, "project.godot")
	assert_string_contains(detail.tooltip_text, tr(ControllerScript.KEY_LOAD_ERROR_CARD))
	var seen_paths: Array[String] = [scene.controller.active_load_error().path]
	next_button.pressed.emit()
	await wait_process_frame()
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [2, 3])
	assert_eq(scene.controller.active_load_error().path, "res://missing_queue_card_a.json")
	seen_paths.append(scene.controller.active_load_error().path)
	next_button.pressed.emit()
	await wait_process_frame()
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [3, 3])
	seen_paths.append(scene.controller.active_load_error().path)
	next_button.pressed.emit()
	await wait_process_frame()
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [1, 3])
	assert_eq(seen_paths.size(), 3)
	assert_eq(scene.controller.load_error_count(), 3)
	previous_button.pressed.emit()
	await wait_process_frame()
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [3, 3])
	# Reloading the same paths keeps every queued entry in original order.
	scene.initialize_for_paths(paths)
	await wait_process_frame()
	assert_eq(scene.controller.load_error_count(), 3)
	assert_eq(scene.controller.load_errors()[0].path, "res://project.godot")
	assert_eq(scene.controller.load_errors()[1].path, "res://missing_queue_card_a.json")
	assert_eq(scene.controller.load_errors()[2].path, str(paths[2]))
	assert_eq(status.text, tr("SG_LOAD_ERROR_QUEUE_POSITION") % [1, 3])
	assert_eq(scene.controller.active_load_error_index(), 0)
	var continue_button: Button = _button(scene, "ErrorContinueButton")
	continue_button.pressed.emit()
	await wait_process_frame()
	assert_false(overlay.visible)
	assert_false(scene.controller.has_load_errors())
	# With no queued issues, the queue exposes an unambiguous empty state.
	scene.apply_status_text(tr("SG_STATUS_IDLE"))
	assert_eq(
		_label(scene, "ErrorQueueStatusLabel").text,
		tr(scene.controller.load_error_queue_empty_key())
	)
	assert_false(previous_button.visible)
	assert_false(next_button.visible)


func test_sandbox_tray_all_tiles_edit_rotate_remove_context_undo_clear_and_autosave() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	_press(scene, "SandboxTab")
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var board: BoardState = scene.controller.board()
	assert_eq(scene.controller.sandbox_seed(), "blank")
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_true(board.get_tile_cells().is_empty())
	var tray_buttons: Dictionary = scene.get_tray_buttons()
	assert_eq(tray_buttons.size(), 8)
	# Every tray tile is selectable and editable in Sandbox.
	for tile_type: int in tray_buttons.keys():
		var slot: Button = tray_buttons[tile_type]
		assert_false(slot.disabled)
		slot.pressed.emit()
		assert_true(scene.controller.is_tray_tile_selected(tile_type))
		assert_true(slot.button_pressed)
		assert_eq(view.get_render_snapshot()["tray_tile"], tile_type)
	# Place an elbow at (2, 2) and verify immediate autosave.
	var elbow_type: int = Sg.TileType.ELBOW
	tray_buttons[elbow_type].pressed.emit()
	_click_cell(scene, Vector2i(2, 2))
	assert_true(board.has_tile(Vector2i(2, 2)))
	assert_eq(board.get_tile(Vector2i(2, 2)).tile_type, elbow_type)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_eq(store.get_sandbox_tiles().size(), 1)
	assert_eq(store.get_sandbox_tiles()[0]["type"], "elbow")
	# Select, rotate and remove the placed tile, saving after each step.
	_click_cell(scene, Vector2i(2, 2))
	assert_true(scene.controller.is_cell_selected(Vector2i(2, 2)))
	assert_false(_button(scene, "RotateButton").disabled)
	assert_false(_button(scene, "RemoveButton").disabled)
	_press(scene, "RotateButton")
	assert_eq(board.get_tile(Vector2i(2, 2)).rotation, 1)
	assert_eq(store.get_sandbox_tiles()[0]["rotation"], 1)
	_press(scene, "RemoveButton")
	assert_false(board.has_tile(Vector2i(2, 2)))
	assert_true(store.get_sandbox_tiles().is_empty())
	_press(scene, "UndoButton")
	assert_true(scene.controller.board().has_tile(Vector2i(2, 2)))
	assert_eq(scene.controller.board().get_tile(Vector2i(2, 2)).rotation, 1)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_eq(store.get_sandbox_tiles().size(), 1)
	assert_eq(store.get_sandbox_tiles()[0]["rotation"], 1)
	# Valve and filter context controls work in Sandbox and autosave their state.
	tray_buttons[Sg.TileType.VALVE].pressed.emit()
	_click_cell(scene, Vector2i(0, 0))
	_click_cell(scene, Vector2i(0, 0))
	var context: Button = _button(scene, "ContextButton")
	assert_true(context.visible)
	assert_true(scene.controller.is_cell_selected(Vector2i(0, 0)))
	assert_eq(context.get_meta("context_kind"), "valve")
	assert_eq(context.text, tr("SG_ACTION_CLOSE_VALVE"))
	_press(scene, "ContextButton")
	assert_false(scene.controller.board().get_tile(Vector2i(0, 0)).valve_open)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_false(bool(_sandbox_saved_tile(store.get_sandbox_tiles(), Vector2i(0, 0))["valve_open"]))
	assert_eq(context.text, tr("SG_ACTION_OPEN_VALVE"))
	_press(scene, "ContextButton")
	assert_true(scene.controller.board().get_tile(Vector2i(0, 0)).valve_open)
	assert_true(bool(_sandbox_saved_tile(store.get_sandbox_tiles(), Vector2i(0, 0))["valve_open"]))
	tray_buttons[Sg.TileType.FILTER].pressed.emit()
	_click_cell(scene, Vector2i(0, 1))
	_click_cell(scene, Vector2i(0, 1))
	assert_true(context.visible)
	assert_eq(context.get_meta("context_kind"), "filter")
	assert_eq(context.text, tr("SG_ACTION_SWITCH_FILTER"))
	_press(scene, "ContextButton")
	assert_eq(scene.controller.board().get_tile(Vector2i(0, 1)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_eq(
		_sandbox_saved_tile(store.get_sandbox_tiles(), Vector2i(0, 1))["filter_channel"], "light"
	)
	# Clear removes all placed tiles immediately and is undoable.
	_press(scene, "ResetButton")
	assert_true(scene.controller.board().get_tile_cells().is_empty())
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_READY"))
	_press(scene, "UndoButton")
	assert_eq(scene.controller.board().get_tile_cells().size(), 3)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_eq(scene.controller.board().get_tile(Vector2i(0, 1)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(scene.controller.board().get_tile(Vector2i(0, 1)).rotation, 0)
	assert_eq(scene.controller.board().get_tile(Vector2i(0, 0)).rotation, 0)
	_press(scene, "ResetButton")
	assert_true(scene.controller.board().get_tile_cells().is_empty())
	# A second Clear on an empty garden is a gentle no-op with no save or undo entry.
	var undo_before: int = scene.controller.undo_depth()
	var saved_before: Dictionary = store.get_sandbox()
	var emissions: Array[int] = [0]
	var on_changed: Callable = func(_seed: String, _layout: Dictionary) -> void:
		emissions[0] = emissions[0] + 1
	scene.controller.sandbox_changed.connect(on_changed)
	_press(scene, "ResetButton")
	scene.controller.sandbox_changed.disconnect(on_changed)
	assert_eq(emissions[0], 0)
	assert_eq(scene.controller.undo_depth(), undo_before)
	assert_eq(store.get_sandbox(), saved_before)
	assert_true(scene.controller.board().get_tile_cells().is_empty())
	assert_eq(scene.controller.last_result().code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_RESULT_CLEAR_UNCHANGED"))
	assert_ne(tr("SG_RESULT_CLEAR_UNCHANGED"), tr("SG_RESULT_RESET_UNCHANGED"))


func test_sandbox_seed_buttons_cycle_wrap_fresh_layouts_clear_and_autosave() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	_press(scene, "SandboxTab")
	await wait_process_frame()
	var timer: Timer = _timer(scene)
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var title_label: Label = _label(scene, "TitleLabel")
	var goal_label: Label = _label(scene, "GoalLabel")
	var expected_order: Array[String] = ["two_brooks", "quiet_corner", "crossroads", "blank"]
	var preset_starter_counts: Dictionary = {
		"blank": 0, "two_brooks": 6, "quiet_corner": 6, "crossroads": 8
	}
	assert_eq(scene.controller.sandbox_seed(), "blank")
	assert_eq(title_label.text, tr("SG_SANDBOX_BLANK_TITLE"))
	assert_eq(goal_label.text, tr("SG_SANDBOX_BLANK_NOTE"))
	for expected_seed: String in expected_order:
		_press(scene, "NextSeedButton")
		assert_eq(scene.controller.sandbox_seed(), expected_seed)
		assert_eq(store.get_sandbox_seed(), expected_seed)
		assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
		assert_eq(title_label.text, tr("SG_SANDBOX_%s_TITLE" % expected_seed.to_upper()))
		assert_eq(goal_label.text, tr("SG_SANDBOX_%s_NOTE" % expected_seed.to_upper()))
		assert_eq(title_label.text, tr(scene.controller.sandbox_title_key()))
		assert_eq(goal_label.text, tr(scene.controller.sandbox_note_key()))
		assert_eq(_label(scene, "ProgressLabel").text, "")
		assert_false(_label(scene, "ProgressLabel").visible)
		assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_READY"))
		assert_eq(scene.controller.undo_depth(), 0)
		assert_eq(scene.controller.selected_cell(), Vector2i(-1, -1))
		assert_eq(scene.controller.selected_tray_tile(), Sg.NO_TILE_TYPE)
		assert_eq(
			scene.controller.board().get_tile_cells().size(),
			int(preset_starter_counts[expected_seed])
		)
		assert_true(timer.is_stopped())
		assert_false(scene.controller.is_playing())
		assert_eq(scene.controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	# Previous seed wraps from Blank to Crossroads.
	_press(scene, "PreviousSeedButton")
	assert_eq(scene.controller.sandbox_seed(), "crossroads")
	assert_eq(store.get_sandbox_seed(), "crossroads")
	assert_eq(title_label.text, tr("SG_SANDBOX_CROSSROADS_TITLE"))
	assert_eq(goal_label.text, tr("SG_SANDBOX_CROSSROADS_NOTE"))
	# Clear on a preset with starters removes placed tiles but keeps fixtures.
	var board: BoardState = scene.controller.board()
	assert_eq(board.get_tile_cells().size(), 8)
	var sources_before: int = board.get_sources().size()
	var flowers_before: int = board.get_flowers().size()
	assert_gte(sources_before, 1)
	assert_gte(flowers_before, 1)
	_press(scene, "ResetButton")
	assert_true(board.get_tile_cells().is_empty())
	assert_true(board.is_fixture(Vector2i(0, 3)))
	assert_eq(board.get_sources().size(), sources_before)
	assert_eq(board.get_flowers().size(), flowers_before)
	assert_eq(store.get_sandbox(), {"seed": "crossroads", "tiles": []})
	_press(scene, "UndoButton")
	assert_eq(scene.controller.board().get_tile_cells().size(), 8)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_true(scene.controller.board().has_tile(Vector2i(3, 3)))
	# A seed switch discards edits, undo history, selection and playback and saves fresh.
	(
		scene
		. controller
		. load_sandbox_layout(
			"blank",
			[
				{"x": 1, "y": 3, "type": "straight", "rotation": 1},
				{"x": 2, "y": 3, "type": "straight", "rotation": 1},
				{"x": 3, "y": 3, "type": "elbow", "rotation": 1},
			]
		)
	)
	scene.refresh_view()
	var tray_buttons: Dictionary = scene.get_tray_buttons()
	tray_buttons[Sg.TileType.BRIDGE].pressed.emit()
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	_press(scene, "NextSeedButton")
	assert_eq(scene.controller.sandbox_seed(), "two_brooks")
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())
	assert_true(view.has_transient() == false)
	assert_eq(scene.controller.undo_depth(), 0)
	assert_eq(scene.controller.selected_cell(), Vector2i(-1, -1))
	assert_eq(scene.controller.selected_tray_tile(), Sg.NO_TILE_TYPE)
	assert_eq(scene.controller.board().get_tile_cells().size(), 6)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_eq(store.get_sandbox_seed(), "two_brooks")
	assert_eq(title_label.text, tr("SG_SANDBOX_TWO_BROOKS_TITLE"))
	assert_eq(goal_label.text, tr("SG_SANDBOX_TWO_BROOKS_NOTE"))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_READY"))
	# All visible Sandbox interactive controls meet the 44x44 hit target and focus contract.
	for button: Button in scene.find_children("*", "Button", true, false):
		if not button.is_visible_in_tree():
			continue
		assert_gte(
			button.get_combined_minimum_size().x, 44.0, "sandbox target width: " + button.name
		)
		assert_gte(
			button.get_combined_minimum_size().y, 44.0, "sandbox target height: " + button.name
		)
		assert_eq(button.focus_mode, Control.FOCUS_ALL, "sandbox focus mode: " + button.name)


func test_sandbox_playback_grow_pause_resume_ticks_and_settled_without_completion() -> void:
	var store: Node = _store()
	store.record_card_complete("kept_card", "kept_postcard")
	var completed_before: Array = store.get_completed_cards().duplicate()
	var unlocked_before: Array = store.get_unlocked_postcards().duplicate()
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var timer: Timer = _timer(scene)
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	var completions: Array[int] = [0]
	var on_completed: Callable = func(_card_id: String, _postcard_id: String) -> void:
		completions[0] = completions[0] + 1
	scene.controller.card_completed.connect(on_completed)
	_press(scene, "SandboxTab")
	await wait_process_frame()
	(
		scene
		. controller
		. load_sandbox_layout(
			"blank",
			[
				{"x": 1, "y": 3, "type": "straight", "rotation": 1},
				{"x": 2, "y": 3, "type": "straight", "rotation": 1},
				{"x": 3, "y": 3, "type": "elbow", "rotation": 1},
			]
		)
	)
	scene.refresh_view()
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_eq(store.get_sandbox_tiles().size(), 3)
	var grow_button: Button = _button(scene, "GrowButton")
	assert_false(grow_button.disabled)
	assert_eq(grow_button.text, tr("SG_ACTION_GROW"))
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	assert_eq(grow_button.text, tr("SG_ACTION_PAUSE"))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_PLAYING"))
	assert_false((_node(scene, "CompletionPanel") as Control).visible)
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), 1)
	assert_eq(_label(scene, "TickLabel").text, tr("SG_LABEL_TICK") % 1)
	assert_false(view.get_pulses().is_empty())
	assert_false(timer.is_stopped())
	# Grow pauses Sandbox playback and grows again to resume.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	assert_eq(grow_button.text, tr("SG_ACTION_RESUME"))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_PAUSED"))
	assert_eq(scene.controller.status_key(), SgPlayController.KEY_STATUS_PAUSED)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	assert_eq(grow_button.text, tr("SG_ACTION_PAUSE"))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_PLAYING"))
	# Advance to the tick cap; the garden settles gently with no card completion or unlock.
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(scene.controller.is_completed())
	assert_true(timer.is_stopped())
	assert_eq(scene.controller.status_key(), SgPlayController.KEY_STATUS_SANDBOX_SETTLED)
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_SANDBOX_SETTLED"))
	assert_eq(grow_button.text, tr("SG_ACTION_GROW_AGAIN"))
	assert_false((_node(scene, "CompletionPanel") as Control).visible)
	assert_true((_node(scene, "HeaderPanel") as Control).visible)
	assert_false(scene.controller.completion_visible())
	assert_eq(completions[0], 0)
	assert_eq(store.get_completed_cards(), completed_before)
	assert_eq(store.get_unlocked_postcards(), unlocked_before)
	assert_false(scene.controller.hint_open())
	# A stale timer callback after settling changes nothing.
	var settled_tick: int = scene.controller.current_tick()
	var settled_status: String = _label(scene, "StatusLabel").text
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), settled_tick)
	assert_eq(_label(scene, "StatusLabel").text, settled_status)
	assert_false(scene.controller.is_playing())
	assert_false(scene.controller.completion_visible())
	# Grow again replays the settled layout, then Clear stops and resets to Ready.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_eq(scene.controller.current_tick(), 0)
	assert_false(timer.is_stopped())
	_press(scene, "ResetButton")
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())
	assert_false(scene.controller.is_paused())
	assert_true(view.has_transient() == false)
	assert_true(scene.controller.board().get_tile_cells().is_empty())
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_READY"))
	assert_eq(grow_button.text, tr("SG_ACTION_GROW"))
	scene.controller.card_completed.disconnect(on_completed)


func test_sandbox_playable_with_zero_cards_without_error_overlay_blocking() -> void:
	var scene: SgPlayScene = _new_scene([])
	await wait_process_frame()
	var overlay: Control = _node(scene, "ErrorOverlay") as Control
	assert_true(overlay.visible)
	assert_false(scene.controller.has_valid_cards())
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	assert_false(overlay.visible)
	assert_null(scene.controller.current_card())
	var grow_button: Button = _button(scene, "GrowButton")
	assert_false(grow_button.disabled)
	(
		scene
		. controller
		. load_sandbox_layout(
			"blank",
			[
				{"x": 1, "y": 3, "type": "straight", "rotation": 1},
				{"x": 2, "y": 3, "type": "straight", "rotation": 1},
				{"x": 3, "y": 3, "type": "elbow", "rotation": 1},
			]
		)
	)
	scene.refresh_view()
	assert_false(grow_button.disabled)
	_press(scene, "GrowButton")
	var timer: Timer = _timer(scene)
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	_press(scene, "ResetButton")
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())
	assert_false((_node(scene, "CompletionPanel") as Control).visible)
	# Cards still shows the gentle empty state with card-only controls disabled.
	_press(scene, "CardsTab")
	await wait_process_frame()
	assert_false(scene.controller.is_sandbox_tab())
	assert_true(overlay.visible)
	assert_true(grow_button.disabled)
	assert_false(scene.controller.hint_available())
	assert_null(scene.controller.current_card())


func test_sandbox_and_cards_tabs_isolate_boards_undo_and_playback() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var timer: Timer = _timer(scene)
	var tray_buttons: Dictionary = scene.get_tray_buttons()
	tray_buttons[Sg.TileType.ELBOW].pressed.emit()
	_click_cell(scene, Vector2i(0, 0))
	assert_true(scene.controller.board().has_tile(Vector2i(0, 0)))
	var cards_tiles_before: Array = scene.controller.board().get_tile_cells()
	assert_eq(scene.controller.undo_depth(), 1)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())
	assert_true(scene.controller.sandbox_board().get_tile_cells().is_empty())
	(
		scene
		. controller
		. load_sandbox_layout(
			"blank",
			[
				{"x": 1, "y": 3, "type": "straight", "rotation": 1},
				{"x": 2, "y": 3, "type": "straight", "rotation": 1},
				{"x": 3, "y": 3, "type": "elbow", "rotation": 1},
			]
		)
	)
	scene.refresh_view()
	var sandbox_tray: Dictionary = scene.get_tray_buttons()
	sandbox_tray[Sg.TileType.BRIDGE].pressed.emit()
	_click_cell(scene, Vector2i(1, 1))
	assert_true(scene.controller.board().has_tile(Vector2i(1, 1)))
	assert_eq(scene.controller.undo_depth(), 1)
	assert_eq(store.get_sandbox_tiles().size(), 4)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	# Switching to Cards stops Sandbox playback and restores the untouched card board.
	_press(scene, "CardsTab")
	await wait_process_frame()
	assert_false(scene.controller.is_sandbox_tab())
	assert_true(timer.is_stopped())
	assert_false(scene.controller.is_playing())
	assert_eq(scene.controller.board().get_tile_cells(), cards_tiles_before)
	assert_eq(scene.controller.undo_depth(), 1)
	assert_eq(store.get_sandbox(), scene.controller.sandbox_layout())
	assert_eq(store.get_sandbox_tiles().size(), 4)
	assert_true(scene.controller.sandbox_board().has_tile(Vector2i(1, 1)))
	# Returning to Sandbox restores its layout and undo history without resurrecting playback.
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	assert_true(scene.controller.board().has_tile(Vector2i(1, 1)))
	assert_eq(scene.controller.board().get_tile_cells().size(), 4)
	assert_eq(scene.controller.undo_depth(), 1)
	assert_false(scene.controller.is_playing())
	assert_true(timer.is_stopped())
	_press(scene, "UndoButton")
	assert_false(scene.controller.board().has_tile(Vector2i(1, 1)))
	assert_eq(scene.controller.board().get_tile_cells().size(), 3)
	assert_eq(store.get_sandbox_tiles().size(), 3)
	# Card state is still isolated after further Sandbox edits.
	_press(scene, "CardsTab")
	await wait_process_frame()
	assert_eq(scene.controller.board().get_tile_cells(), cards_tiles_before)
	assert_eq(scene.controller.undo_depth(), 1)
	assert_eq(scene.controller.sandbox_layout()["tiles"].size(), 3)


func test_sandbox_resume_layout_fallback_preserves_card_id_and_no_transient_writes() -> void:
	var store: Node = _store()
	var custom_tiles: Array = [
		{
			"x": 4,
			"y": 1,
			"type": "elbow",
			"rotation": 3,
			"valve_open": true,
			"filter_channel": "water"
		},
		{
			"x": 1,
			"y": 1,
			"type": "valve",
			"rotation": 1,
			"valve_open": true,
			"filter_channel": "water"
		},
		{
			"x": 3,
			"y": 2,
			"type": "filter",
			"rotation": 2,
			"valve_open": false,
			"filter_channel": "light"
		},
		{
			"x": 1,
			"y": 4,
			"type": "straight",
			"rotation": 1,
			"valve_open": true,
			"filter_channel": "water"
		}
	]
	store.set_sandbox_layout("quiet_corner", custom_tiles)
	store.set_last_active("sandbox", "fixture_03_gate")
	var saved_before: Dictionary = store.get_sandbox()
	var progress_signals: Array[int] = [0]
	var on_progress: Callable = func() -> void: progress_signals[0] = progress_signals[0] + 1
	store.progress_changed.connect(on_progress)
	var scene: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	store.progress_changed.disconnect(on_progress)
	assert_true(scene.controller.is_sandbox_tab())
	assert_eq(scene.controller.sandbox_seed(), "quiet_corner")
	assert_eq(scene.controller.current_card().id, "fixture_03_gate")
	assert_eq(store.get_last_mode(), "sandbox")
	assert_eq(store.get_last_card_id(), "fixture_03_gate")
	assert_eq(store.get_sandbox(), saved_before)
	assert_eq(store.get_sandbox_tiles().size(), 4)
	assert_eq(progress_signals[0], 0)
	assert_eq(scene.controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_false(scene.controller.is_playing())
	assert_true(_timer(scene).is_stopped())
	assert_eq(scene.controller.undo_depth(), 0)
	assert_true((_node(scene, "CardsContent") as Control).visible)
	assert_eq(_label(scene, "TitleLabel").text, tr("SG_SANDBOX_QUIET_CORNER_TITLE"))
	assert_eq(_label(scene, "GoalLabel").text, tr("SG_SANDBOX_QUIET_CORNER_NOTE"))
	assert_eq(_label(scene, "StatusLabel").text, tr("SG_STATUS_READY"))
	assert_true(_button(scene, "PreviousSeedButton").visible)
	assert_false(_button(scene, "PreviousCardButton").visible)
	assert_false(_button(scene, "HintButton").visible)
	var board: BoardState = scene.controller.board()
	assert_true(board.has_tile(Vector2i(1, 4)))
	assert_eq(board.get_tile(Vector2i(1, 4)).rotation, 1)
	assert_eq(board.get_tile(Vector2i(1, 1)).tile_type, Sg.TileType.VALVE)
	assert_eq(board.get_tile(Vector2i(1, 1)).rotation, 1)
	assert_true(board.get_tile(Vector2i(1, 1)).valve_open)
	assert_eq(board.get_tile(Vector2i(3, 2)).tile_type, Sg.TileType.FILTER)
	assert_eq(board.get_tile(Vector2i(3, 2)).rotation, 2)
	assert_eq(board.get_tile(Vector2i(3, 2)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(board.get_tile(Vector2i(4, 1)).rotation, 3)
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	assert_true((view.get_render_snapshot()["tiles"] as Dictionary).has(Vector2i(3, 2)))
	# Invalid saved profile data falls back to the Blank idle layout and keeps saved card.
	store.set_sandbox({"seed": "not_a_preset", "tiles": [{"x": 99, "y": 99, "type": "elbow"}]})
	store.set_last_active("sandbox", "fixture_02_channels")
	assert_eq(store.get_sandbox(), {"seed": "blank", "tiles": []})
	var fallback: SgPlayScene = _new_scene(ALL_CARD_FIXTURES)
	await wait_process_frame()
	assert_true(fallback.controller.is_sandbox_tab())
	assert_eq(fallback.controller.sandbox_seed(), "blank")
	assert_true(fallback.controller.board().get_tile_cells().is_empty())
	assert_eq(fallback.controller.current_card().id, "fixture_02_channels")
	assert_eq(store.get_last_mode(), "sandbox")
	assert_eq(store.get_last_card_id(), "fixture_02_channels")
	assert_eq(_label(fallback, "TitleLabel").text, tr("SG_SANDBOX_BLANK_TITLE"))
	assert_eq(_label(fallback, "GoalLabel").text, tr("SG_SANDBOX_BLANK_NOTE"))
	assert_eq(_label(fallback, "StatusLabel").text, tr("SG_STATUS_READY"))


func test_sandbox_garden_shed_pause_resume_escape_and_back_request() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var timer: Timer = _timer(scene)
	var shed: SgGardenShedPage = scene._garden_shed_page
	_press(scene, "SandboxTab")
	await wait_process_frame()
	(
		scene
		. controller
		. load_sandbox_layout(
			"blank",
			[
				{"x": 1, "y": 3, "type": "straight", "rotation": 1},
				{"x": 2, "y": 3, "type": "straight", "rotation": 1},
				{"x": 3, "y": 3, "type": "elbow", "rotation": 1},
			]
		)
	)
	scene.refresh_view()
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	# Space toggles pause and resume in Sandbox too (FR-9).
	scene._unhandled_key_input(_key_event(KEY_SPACE))
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	scene._dispatch_keyboard_shortcut_for_test(KEY_SPACE)
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	# Garden Shed pauses Sandbox playback; Resume continues it.
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	assert_true(shed.is_open())
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	_press(scene, "ResumeButton")
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_true(scene.controller.is_playing())
	assert_false(timer.is_stopped())
	scene._on_playback_timer_timeout()
	assert_eq(scene.controller.current_tick(), 1)
	# Grow pauses; Esc opens the shed keeping pause; Android Back closes it.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_paused())
	assert_true(timer.is_stopped())
	scene._unhandled_key_input(_key_event(KEY_ESCAPE))
	await wait_process_frame()
	assert_true(shed.is_open())
	assert_true(scene.controller.is_paused())
	scene._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_true(scene.controller.is_paused())
	# Finish the run; Sandbox Hint is hidden so Back opens the Garden Shed directly.
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(scene.controller.is_completed())
	assert_false(scene.controller.hint_open())
	assert_false(_button(scene, "HintButton").visible)
	scene.handle_back_request()
	await wait_process_frame()
	assert_true(shed.is_open())
	scene.handle_back_request()
	await wait_process_frame()
	assert_false(shed.is_open())
	scene._unhandled_key_input(_key_event(KEY_ESCAPE))
	await wait_process_frame()
	assert_true(shed.is_open())
	assert_true(scene.controller.is_sandbox_tab())
	_press(scene, "ResumeButton")
	await wait_process_frame()
	assert_false(shed.is_open())
	assert_true(scene.controller.is_sandbox_tab())
	assert_false(scene.controller.is_playing())


func test_sandbox_accessibility_settings_sync_live_to_board_view() -> void:
	var store: Node = _store()
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	_press(scene, "SandboxTab")
	await wait_process_frame()
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	var shed: SgGardenShedPage = scene._garden_shed_page
	assert_true(shed.is_open())
	(shed.find_child("ReducedMotionToggle", true, false) as Control).call("toggle")
	await wait_process_frame()
	assert_true(scene.controller.should_reduce_motion())
	(shed.find_child("SignalLabelsToggle", true, false) as Control).call("toggle")
	await wait_process_frame()
	assert_true(scene.controller.should_show_signal_labels())
	_press(scene, "BackButton")
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_true(bool(snapshot["reduced_motion"]))
	assert_true(bool(snapshot["signal_labels"]))
	# Direct store changes still refresh the Sandbox BoardView live.
	store.set_reduced_motion(false)
	store.set_signal_labels_enabled(false)
	await wait_process_frame()
	assert_false(scene.controller.should_reduce_motion())
	assert_false(scene.controller.should_show_signal_labels())
	snapshot = view.get_render_snapshot()
	assert_false(bool(snapshot["reduced_motion"]))
	assert_false(bool(snapshot["signal_labels"]))
	_press(scene, "CardsTab")
	await wait_process_frame()
	snapshot = view.get_render_snapshot()
	assert_false(bool(snapshot["reduced_motion"]))
	assert_false(bool(snapshot["signal_labels"]))


func test_sandbox_copy_keys_resolve_one_line_and_kid_friendly() -> void:
	var new_keys: Array[String] = [
		"SG_SANDBOX_BLANK_TITLE",
		"SG_SANDBOX_BLANK_NOTE",
		"SG_SANDBOX_TWO_BROOKS_TITLE",
		"SG_SANDBOX_TWO_BROOKS_NOTE",
		"SG_SANDBOX_QUIET_CORNER_TITLE",
		"SG_SANDBOX_QUIET_CORNER_NOTE",
		"SG_SANDBOX_CROSSROADS_TITLE",
		"SG_SANDBOX_CROSSROADS_NOTE",
		"SG_ACTION_CLEAR",
		"SG_ACTION_PREVIOUS_SEED",
		"SG_ACTION_NEXT_SEED",
		"SG_STATUS_SANDBOX_SETTLED",
		"SG_RESULT_CLEAR_UNCHANGED",
	]
	var banned_terms: Array[String] = [
		"wrong", "error", "fail", "boolean", "logic gate", "state machine", "tick rate"
	]
	for key: String in new_keys:
		var translated: String = TranslationServer.translate(key)
		assert_ne(translated, key, "sandbox string resolves: " + key)
		assert_true(translated.strip_edges() != "", "sandbox string non-empty: " + key)
		assert_false(translated.contains("\n"), "sandbox string one line: " + key)
		assert_false(translated.contains("!"), "sandbox string no exclamation: " + key)
		var value: String = translated.to_lower()
		for term: String in banned_terms:
			assert_false(value.contains(term), "sandbox string term %s: %s" % [term, key])
	assert_eq(TranslationServer.translate("SG_ACTION_CLEAR"), "Clear")
	assert_eq(TranslationServer.translate("SG_ACTION_PREVIOUS_SEED"), "Previous seed")
	assert_eq(TranslationServer.translate("SG_ACTION_NEXT_SEED"), "Next seed")
	assert_eq(TranslationServer.translate("SG_STATUS_SANDBOX_SETTLED"), "The garden is at rest.")
	assert_eq(
		TranslationServer.translate("SG_RESULT_CLEAR_UNCHANGED"), "There are no tiles to clear."
	)
	assert_ne(
		TranslationServer.translate("SG_RESULT_CLEAR_UNCHANGED"),
		TranslationServer.translate("SG_RESULT_RESET_UNCHANGED")
	)
	for seed: String in ["blank", "two_brooks", "quiet_corner", "crossroads"]:
		var title: String = TranslationServer.translate("SG_SANDBOX_%s_TITLE" % seed.to_upper())
		var note: String = TranslationServer.translate("SG_SANDBOX_%s_NOTE" % seed.to_upper())
		assert_true(title.length() <= 24, "short seed title: " + seed)
		assert_true(note.length() >= 12 and note.length() <= 100, "short seed note: " + seed)


func test_sandbox_header_clears_tray_for_all_seeds() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	_press(scene, "SandboxTab")
	await wait_process_frame()
	for seed: String in ["blank", "two_brooks", "quiet_corner", "crossroads"]:
		assert_true(scene.controller.set_sandbox_seed(seed).ok)
		scene.refresh_view()
		await wait_process_frame()
		var header: Control = _node(scene, "HeaderPanel") as Control
		var tray: Control = _node(scene, "TrayPanel") as Control
		assert_false(
			(_node(scene, "ConstraintRow") as Control).visible, "constraint row hidden: " + seed
		)
		assert_lte(
			header.get_global_rect().end.y,
			tray.get_global_rect().position.y,
			"sandbox header clears tray: " + seed
		)
		assert_lte(header.size.y, 76.0, "sandbox header height: " + seed)
		assert_false(_label(scene, "ConstraintKeepLabel").visible)
		assert_false(_label(scene, "ConstraintMaxLabel").visible)


func test_sandbox_feedback_shows_gentle_noops_without_cross_tab_stale_status() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var status: Label = _label(scene, "StatusLabel")
	_click_cell(scene, Vector2i(0, 1))
	assert_eq(scene.controller.last_result().code, SgPlayController.ResultCode.FIXTURE_CELL)
	assert_eq(status.text, tr("SG_RESULT_FIXTURE_CELL"))
	assert_eq(scene.status_text_full(), tr("SG_RESULT_FIXTURE_CELL"))
	_press(scene, "SandboxTab")
	await wait_process_frame()
	assert_eq(status.text, tr("SG_STATUS_READY"))
	assert_eq(scene.status_text_full(), tr("SG_STATUS_READY"))
	_click_cell(scene, Vector2i(0, 0))
	assert_eq(scene.controller.last_result().code, SgPlayController.ResultCode.NO_TRAY_SELECTION)
	assert_eq(status.text, tr("SG_RESULT_NO_TRAY_SELECTION"))
	assert_eq(scene.status_text_full(), tr("SG_RESULT_NO_TRAY_SELECTION"))
	# Empty Clear is a gentle Sandbox no-op with clear-specific feedback.
	_press(scene, "ResetButton")
	assert_eq(scene.controller.last_result().code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(status.text, tr("SG_RESULT_CLEAR_UNCHANGED"))
	assert_eq(scene.status_text_full(), tr("SG_RESULT_CLEAR_UNCHANGED"))
	# A seeded plot clears its tiles first, then empty Clear gives the same specific copy.
	assert_true(scene.controller.set_sandbox_seed("quiet_corner").ok)
	scene.refresh_view()
	await wait_process_frame()
	assert_false(scene.controller.board().get_tile_cells().is_empty())
	_press(scene, "ResetButton")
	assert_true(scene.controller.board().get_tile_cells().is_empty())
	assert_eq(status.text, tr("SG_STATUS_READY"))
	_press(scene, "ResetButton")
	assert_eq(scene.controller.last_result().code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(status.text, tr("SG_RESULT_CLEAR_UNCHANGED"))
	assert_eq(scene.status_text_full(), tr("SG_RESULT_CLEAR_UNCHANGED"))
	# Returning to Cards does not show the Sandbox message or stale Cards rejection.
	_press(scene, "CardsTab")
	await wait_process_frame()
	assert_eq(status.text, tr("SG_STATUS_READY"))
	assert_eq(scene.status_text_full(), tr("SG_STATUS_READY"))


func test_zero_card_sandbox_resume_preserves_last_card_id() -> void:
	var store: Node = _store()
	store.set_last_active("sandbox", "fixture_02_channels")
	var scene: SgPlayScene = _new_scene([])
	await wait_process_frame()
	assert_true(scene.controller.is_sandbox_tab())
	assert_null(scene.controller.current_card())
	assert_false(scene.controller.has_valid_cards())
	assert_eq(store.get_last_mode(), "sandbox")
	assert_eq(store.get_last_card_id(), "fixture_02_channels")


func _sandbox_saved_tile(tiles: Array, cell: Vector2i) -> Dictionary:
	for entry: Variant in tiles:
		if not (entry is Dictionary):
			continue
		var tile: Dictionary = entry
		if int(tile.get("x", -1)) == cell.x and int(tile.get("y", -1)) == cell.y:
			return tile
	assert_true(false, "saved sandbox tile missing at " + str(cell))
	return {}


func _assert_action_row_fits(scene: SgPlayScene) -> void:
	var row: Control = _node(scene, "ActionRow") as Control
	var row_rect: Rect2 = row.get_global_rect()
	assert_lte(row_rect.end.x, 624.0)
	var visible_count: int = 0
	var used_right: float = row_rect.position.x
	for child: Node in row.get_children():
		var button: Button = child as Button
		if button == null or not button.visible:
			continue
		visible_count += 1
		var rect: Rect2 = button.get_global_rect()
		assert_gte(rect.size.x, 44.0, button.name)
		assert_gte(rect.size.y, 44.0, button.name)
		assert_gte(rect.position.x, row_rect.position.x - 0.5, button.name)
		assert_lte(rect.end.x, row_rect.end.x + 0.5, button.name)
		assert_lte(rect.end.x, 624.0 + 0.5, button.name)
		used_right = maxf(used_right, rect.end.x)
	assert_eq(visible_count, 4)


func _assert_status_row_fits(scene: SgPlayScene) -> void:
	var row: Control = _node(scene, "StatusRow") as Control
	var row_rect: Rect2 = row.get_global_rect()
	assert_lte(row_rect.end.x, 328.0)
	assert_lte(row_rect.end.y, 344.0)
	assert_gte(row_rect.size.y, 20.0)
	var rects: Array[Rect2] = []
	for child: Node in row.get_children():
		var control: Control = child as Control
		if control == null or not control.visible:
			continue
		var rect: Rect2 = control.get_global_rect()
		rects.append(rect)
		assert_gte(rect.position.x, row_rect.position.x - 0.5, control.name)
		assert_lte(rect.end.x, row_rect.end.x + 0.5, control.name)
		assert_gte(rect.position.y, row_rect.position.y - 0.5, control.name)
		assert_lte(rect.end.y, row_rect.end.y + 0.5, control.name)
		assert_lte(rect.end.y, 344.0 + 0.5, control.name)
		var label: Label = control as Label
		if label != null:
			assert_lte(label.get_line_count(), 1, "StatusLabel max lines")
	for i: int in range(rects.size()):
		for j: int in range(i + 1, rects.size()):
			assert_false(
				rects[i].grow(-0.5).intersects(rects[j].grow(-0.5)), "StatusRow sibling overlap"
			)


func _assert_visible_buttons_hit_targets_and_gaps(scene: SgPlayScene) -> void:
	var visible_buttons: Array[Button] = []
	for button: Button in _all_scene_buttons(scene):
		if button.is_visible_in_tree():
			visible_buttons.append(button)
	assert_gte(visible_buttons.size(), 8)
	for index: int in range(visible_buttons.size()):
		var first: Button = visible_buttons[index]
		var first_rect: Rect2 = first.get_global_rect()
		assert_gte(first_rect.size.x, 44.0, "hit width: " + first.name)
		assert_gte(first_rect.size.y, 44.0, "hit height: " + first.name)
		assert_gte(first_rect.position.x, float(SceneScript.SAFE_MARGIN) - 0.5, first.name)
		assert_gte(first_rect.position.y, float(SceneScript.SAFE_MARGIN) - 0.5, first.name)
		assert_lte(first_rect.end.x, 640.0 - float(SceneScript.SAFE_MARGIN) + 0.5, first.name)
		assert_lte(first_rect.end.y, 360.0 - float(SceneScript.SAFE_MARGIN) + 0.5, first.name)
		for other_index: int in range(index + 1, visible_buttons.size()):
			var second: Button = visible_buttons[other_index]
			var second_rect: Rect2 = second.get_global_rect()
			assert_false(
				first_rect.grow(1.99).intersects(second_rect.grow(1.99)),
				(
					"gap >= 4px between %s (%s) and %s (%s)"
					% [first.name, str(first_rect), second.name, str(second_rect)]
				)
			)


func _all_scene_buttons(scene: SgPlayScene) -> Array[Button]:
	var buttons: Array[Button] = []
	for button: Button in scene.find_children("*", "Button", true, false):
		buttons.append(button)
	return buttons


func _assert_eight_tile_tray_fits(scene: SgPlayScene) -> void:
	var panel: Control = _node(scene, "TrayPanel") as Control
	var grid: GridContainer = _node(scene, "TrayRow") as GridContainer
	assert_not_null(grid)
	assert_eq(grid.columns, 4, "8 tiles arranged in 2x4 grid")
	assert_gte(grid.get_theme_constant("h_separation"), 4)
	assert_gte(grid.get_theme_constant("v_separation"), 4)
	var slots: Dictionary = scene.get_tray_buttons()
	assert_eq(slots.size(), 8)
	var panel_rect: Rect2 = panel.get_global_rect()
	assert_eq(panel_rect.position, Vector2(336, 144))
	assert_eq(panel_rect.size, Vector2(288, 104))
	assert_gte(panel_rect.position.x, float(SceneScript.SAFE_MARGIN))
	assert_gte(panel_rect.position.y, float(SceneScript.SAFE_MARGIN))
	assert_lte(panel_rect.end.x, 640.0 - float(SceneScript.SAFE_MARGIN))
	assert_lte(panel_rect.end.y, 360.0 - float(SceneScript.SAFE_MARGIN))
	var row_rect: Rect2 = grid.get_global_rect()
	assert_gte(row_rect.position.x, panel_rect.position.x)
	assert_lte(row_rect.end.x, panel_rect.end.x)
	assert_gte(row_rect.position.y, panel_rect.position.y)
	assert_lte(row_rect.end.y, panel_rect.end.y)
	var slot_rects: Array[Rect2] = []
	var ys: Dictionary = {}
	for slot: Button in slots.values():
		var slot_rect: Rect2 = slot.get_global_rect()
		ys[int(roundf(slot_rect.position.y))] = true
		assert_gte(slot_rect.size.x, 44.0, "slot width: " + slot.name)
		assert_gte(slot_rect.size.y, 44.0, "slot height: " + slot.name)
		assert_gte(slot_rect.position.x, panel_rect.position.x)
		assert_lte(slot_rect.end.x, panel_rect.end.x)
		assert_gte(slot_rect.position.x, float(SceneScript.SAFE_MARGIN))
		assert_lte(slot_rect.end.x, 640.0 - float(SceneScript.SAFE_MARGIN))
		assert_gte(slot_rect.position.y, float(SceneScript.SAFE_MARGIN))
		assert_lte(slot_rect.end.y, 360.0 - float(SceneScript.SAFE_MARGIN))
		slot_rects.append(slot_rect)
	assert_eq(ys.size(), 2, "8 tray slots form 2 rows")
	for first_index: int in range(slot_rects.size()):
		for second_index: int in range(first_index + 1, slot_rects.size()):
			assert_false(
				slot_rects[first_index].grow(1.99).intersects(slot_rects[second_index].grow(1.99))
			)


func _assert_focus_neighbors_visible(scene: SgPlayScene) -> void:
	var chain: Array[Control] = scene._focus_chain()
	assert_gte(chain.size(), 1)
	var chain_set: Dictionary = {}
	for control: Control in chain:
		chain_set[control] = true
		assert_true(control.is_visible_in_tree(), "chain visible: " + control.name)
		var button: BaseButton = control as BaseButton
		if button != null:
			assert_false(button.disabled, "chain enabled: " + control.name)
	var properties: Array[String] = [
		"focus_next",
		"focus_previous",
		"focus_neighbor_right",
		"focus_neighbor_left",
		"focus_neighbor_bottom",
		"focus_neighbor_top",
	]
	for button: Button in _all_scene_buttons(scene):
		for property: String in properties:
			var path: NodePath = button.get(property) as NodePath
			if path == NodePath(""):
				continue
			var target: Node = button.get_node_or_null(path)
			assert_not_null(target, property + " target exists: " + button.name)
			var target_control: Control = target as Control
			assert_not_null(target_control, property + " target is Control: " + button.name)
			assert_true(
				chain_set.has(target_control),
				property + " stays in active layer: " + button.name + " -> " + target_control.name
			)
			assert_true(target_control.is_visible_in_tree(), property + " target visible")
			var target_button: BaseButton = target_control as BaseButton
			if target_button != null:
				assert_false(target_button.disabled, property + " target enabled")


func _assert_focus_traversal_stays_visible(chain: Array[Control]) -> void:
	if chain.is_empty():
		return
	var chain_set: Dictionary = {}
	for control: Control in chain:
		chain_set[control] = true
	for start: Control in chain:
		var current: Control = start
		var visited: Dictionary = {}
		for step: int in range(chain.size()):
			assert_true(current.is_visible_in_tree(), "focus traversal visible: " + current.name)
			assert_true(chain_set.has(current), "focus traversal in layer: " + current.name)
			assert_false(visited.has(current), "focus traversal cycle unique: " + current.name)
			visited[current] = true
			var next_node: Node = current.get_node_or_null(current.focus_next)
			assert_not_null(next_node, "focus next target: " + current.name)
			current = next_node as Control
		assert_eq(current, start, "focus cycle returns to start")
		var right: Control = start
		for step: int in range(chain.size()):
			assert_true(right.is_visible_in_tree(), "right traversal visible: " + right.name)
			assert_true(chain_set.has(right), "right traversal in layer: " + right.name)
			var right_node: Node = right.get_node_or_null(right.focus_neighbor_right)
			assert_not_null(right_node, "right target: " + right.name)
			right = right_node as Control
		assert_eq(right, start, "right cycle returns to start")


func _new_audio_spy() -> AudioSpy:
	var spy: AudioSpy = AudioSpy.new()
	auto_free(spy)
	return spy


func test_audio_cues_map_place_rotate_invalid_valve_filter_and_ui_clicks() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var spy: AudioSpy = _new_audio_spy()
	scene.set_audio_director_for_test(spy)
	assert_empty(spy.cues)
	var tray_buttons: Dictionary = scene.get_tray_buttons()
	tray_buttons[Sg.TileType.ELBOW].pressed.emit()
	assert_eq(spy.cues, ["ui_click"])
	spy.clear_cues()
	_click_cell(scene, Vector2i(0, 0))
	assert_eq(spy.cues, ["place"])
	spy.clear_cues()
	_click_cell(scene, Vector2i(0, 0))
	assert_empty(spy.cues)
	_press(scene, "RotateButton")
	assert_eq(spy.cues, ["rotate"])
	spy.clear_cues()
	_press(scene, "RemoveButton")
	assert_eq(spy.cues, ["ui_click"])
	assert_eq(spy.cue_calls.size(), 1)
	assert_almost_eq(float(spy.cue_calls[0]["volume_db"]), -3.0, 0.001)
	assert_almost_eq(float(spy.cue_calls[0]["pitch_scale"]), 0.82, 0.001)
	spy.clear_cues()
	_press(scene, "RemoveButton")
	assert_eq(spy.cues, ["invalid"])
	spy.clear_cues()
	_click_cell(scene, Vector2i(1, 1))
	assert_eq(spy.cues, ["invalid"])
	spy.clear_cues()
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	assert_eq(spy.cues, ["valve_toggle"])
	spy.clear_cues()
	_press(scene, "ContextButton")
	assert_eq(spy.cues, ["valve_toggle"])
	spy.clear_cues()
	_press(scene, "UndoButton")
	assert_eq(spy.cues, ["ui_click"])
	spy.clear_cues()
	_press(scene, "ResetButton")
	assert_eq(spy.cues, ["ui_click"])
	spy.clear_cues()
	var fresh_scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var fresh_spy: AudioSpy = _new_audio_spy()
	fresh_scene.set_audio_director_for_test(fresh_spy)
	_press(fresh_scene, "UndoButton")
	assert_eq(fresh_spy.cues, ["invalid"])
	fresh_spy.clear_cues()
	_press(fresh_scene, "RotateButton")
	assert_eq(fresh_spy.cues, ["invalid"])
	spy.clear_cues()
	_press(scene, "HintButton")
	_press(scene, "SeedCloseButton")
	assert_eq(spy.cues, ["ui_click", "ui_click"])
	spy.clear_cues()
	_press(scene, "SandboxTab")
	_press(scene, "CardsTab")
	assert_eq(spy.cues, ["ui_click", "ui_click"])
	spy.clear_cues()
	_press(scene, "PostcardsButton")
	await wait_process_frame()
	_press(scene, "PostcardsBackButton")
	assert_eq(spy.cues, ["ui_click", "ui_click"])
	var filter_scene: SgPlayScene = _new_scene([FIXTURE_CHANNELS])
	await wait_process_frame()
	var filter_spy: AudioSpy = _new_audio_spy()
	filter_scene.set_audio_director_for_test(filter_spy)
	_click_cell(filter_scene, Vector2i(2, 0))
	filter_spy.clear_cues()
	_press(filter_scene, "ContextButton")
	assert_eq(filter_spy.cues, ["valve_toggle"])
	var empty_scene: SgPlayScene = _new_scene([])
	await wait_process_frame()
	var empty_spy: AudioSpy = _new_audio_spy()
	empty_scene.set_audio_director_for_test(empty_spy)
	_press(empty_scene, "ErrorContinueButton")
	assert_eq(empty_spy.cues, ["invalid"])
	empty_spy.clear_cues()
	_press(empty_scene, "GrowButton")
	assert_eq(empty_spy.cues, ["invalid"])
	var nav_scene: SgPlayScene = _new_scene([CARD_FIXTURE_01, FIXTURE_CHANNELS])
	await wait_process_frame()
	var nav_spy: AudioSpy = _new_audio_spy()
	nav_scene.set_audio_director_for_test(nav_spy)
	_press(nav_scene, "NextCardButton")
	assert_eq(nav_spy.cues, ["ui_click"])
	nav_spy.clear_cues()
	_press(nav_scene, "CompletionNextCardButton")
	assert_eq(nav_spy.cues, ["ui_click"])
	nav_spy.clear_cues()
	empty_spy.clear_cues()
	_press(empty_scene, "CompletionNextCardButton")
	assert_eq(empty_spy.cues, ["invalid"])
	_press(nav_scene, "PreviousCardButton")
	assert_eq(nav_spy.cues, ["ui_click"])
	nav_spy.clear_cues()
	_press(nav_scene, "SandboxTab")
	nav_spy.clear_cues()
	_press(nav_scene, "NextSeedButton")
	assert_eq(nav_spy.cues, ["ui_click"])
	nav_spy.clear_cues()
	_press(nav_scene, "PreviousSeedButton")
	assert_eq(nav_spy.cues, ["ui_click"])


func test_audio_playback_plays_bloom_and_card_complete_once_with_pulse_lifecycle() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var spy: AudioSpy = _new_audio_spy()
	scene.set_audio_director_for_test(spy)
	var bloom_ticks: int = 0
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	spy.cues.clear()
	_press(scene, "GrowButton")
	assert_eq(spy.cues, ["ui_click"])
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	assert_eq(spy.pulse_states, [true])
	scene.refresh_view()
	scene.refresh_view()
	assert_eq(spy.pulse_states, [true])
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		var events: Array[SgSimulation.TraceEvent] = scene.controller.current_tick_events()
		if scene._tick_has_bloom(events):
			bloom_ticks += 1
		assert_eq(spy.pulse_active, scene.controller.is_playing())
		guard += 1
	assert_true(scene.controller.is_completed())
	assert_gte(bloom_ticks, 1)
	assert_eq(spy.count("bloom"), bloom_ticks)
	assert_eq(spy.count("card_complete"), 1)
	assert_false(spy.pulse_active)
	assert_eq(spy.pulse_states.back(), false)
	var first_event: SgSimulation.TraceEvent = SgSimulation.TraceEvent.new()
	first_event.type = SgSimulation.EVENT_FLOWER_BLOOM
	var second_event: SgSimulation.TraceEvent = SgSimulation.TraceEvent.new()
	second_event.type = SgSimulation.EVENT_FLOWER_BLOOM
	var block_event: SgSimulation.TraceEvent = SgSimulation.TraceEvent.new()
	block_event.type = SgSimulation.EVENT_BLOCK
	var duplicate_events: Array[SgSimulation.TraceEvent] = [first_event, second_event]
	assert_true(scene._tick_has_bloom(duplicate_events))
	var block_events: Array[SgSimulation.TraceEvent] = [block_event]
	assert_false(scene._tick_has_bloom(block_events))
	spy.pulse_states.clear()
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	guard = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(scene.controller.is_completed())
	assert_false(spy.pulse_active)
	assert_eq(spy.count("card_complete"), 1)


func test_audio_same_tick_multi_bloom_plays_bloom_cue_once() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_05])
	await wait_process_frame()
	var spy: AudioSpy = _new_audio_spy()
	scene.set_audio_director_for_test(spy)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	var saw_multi_bloom_tick: bool = false
	var total_bloom_cues: int = 0
	var guard: int = 0
	while scene.controller.is_playing() and guard < 20:
		spy.cues.clear()
		scene._on_playback_timer_timeout()
		var events: Array[SgSimulation.TraceEvent] = scene.controller.current_tick_events()
		var bloom_events: int = 0
		for event: SgSimulation.TraceEvent in events:
			if event != null and event.type == SgSimulation.EVENT_FLOWER_BLOOM:
				bloom_events += 1
		if bloom_events >= 2:
			saw_multi_bloom_tick = true
			assert_eq(spy.count("bloom"), 1)
		total_bloom_cues += spy.count("bloom")
		guard += 1
	assert_true(saw_multi_bloom_tick)
	assert_true(scene.controller.is_completed())
	assert_true(scene.controller.validation_passed())
	assert_eq(total_bloom_cues, 1)


func test_audio_pulse_hum_stops_on_pause_stop_tab_page_and_exit() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var spy: AudioSpy = _new_audio_spy()
	scene.set_audio_director_for_test(spy)
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_paused())
	assert_false(spy.pulse_active)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	_press(scene, "HintButton")
	assert_true(scene.controller.hint_open())
	assert_false(spy.pulse_active)
	_press(scene, "SeedCloseButton")
	assert_false(spy.pulse_active)
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	_press(scene, "SandboxTab")
	assert_false(scene.controller.is_playing())
	assert_false(spy.pulse_active)
	_press(scene, "CardsTab")
	_press(scene, "GrowButton")
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	_press(scene, "ResetButton")
	assert_false(scene.controller.is_playing())
	assert_false(spy.pulse_active)
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	_press(scene, "GrowButton")
	assert_true(spy.pulse_active)
	_press(scene, "GardenShedButton")
	await wait_process_frame()
	assert_true(scene.controller.is_paused())
	assert_false(spy.pulse_active)
	_press(scene, "ResumeButton")
	await wait_process_frame()
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	_press(scene, "PostcardsButton")
	await wait_process_frame()
	assert_false(spy.pulse_active)
	_press(scene, "PostcardsBackButton")
	await wait_process_frame()
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	remove_child(scene)
	assert_false(spy.pulse_active)


func test_audio_reduced_motion_keeps_cues_and_pulse_active() -> void:
	var scene: SgPlayScene = _new_scene([CARD_FIXTURE_01])
	await wait_process_frame()
	var spy: AudioSpy = _new_audio_spy()
	scene.set_audio_director_for_test(spy)
	var view: SgBoardView = _node(scene, "BoardView") as SgBoardView
	scene.controller.set_reduced_motion(true)
	scene.refresh_view()
	assert_true(bool(view.get_render_snapshot()["reduced_motion"]))
	_click_cell(scene, Vector2i(2, 1))
	_press(scene, "ContextButton")
	spy.cues.clear()
	_press(scene, "GrowButton")
	assert_eq(spy.cues, ["ui_click"])
	assert_true(scene.controller.is_playing())
	assert_true(spy.pulse_active)
	var guard: int = 0
	while scene.controller.is_playing() and guard < 80:
		scene._on_playback_timer_timeout()
		guard += 1
	assert_true(scene.controller.is_completed())
	assert_gte(spy.count("bloom"), 1)
	assert_eq(spy.count("card_complete"), 1)
	assert_false(spy.pulse_active)
	var snapshot: Dictionary = view.get_render_snapshot()
	assert_true(bool(snapshot["reduced_motion"]))
	assert_true(bool(snapshot["flowers"][Vector2i(3, 1)]["bloomed"]))
	assert_false(view.has_flourish(Vector2i(3, 1)))


func test_audio_card_complete_not_fired_on_profile_restore_with_completed_cards() -> void:
	var store: Node = _store()
	store.record_card_complete("fixture_01_valve", "postcard_01_fixture")
	store.set_last_active("cards", "fixture_01_valve")
	var spy: AudioSpy = _new_audio_spy()
	_ensure_card_fixtures()
	var scene: SgPlayScene = SceneResource.instantiate()
	scene.set_audio_director_for_test(spy)
	scene.initialize_for_paths([CARD_FIXTURE_01])
	add_child_auto_free(scene)
	_remove_card_fixtures()
	await wait_process_frame()
	assert_eq(scene.controller.current_card().id, "fixture_01_valve")
	assert_true(store.get_completed_cards().has("fixture_01_valve"))
	assert_eq(spy.count("card_complete"), 0)
	assert_empty(spy.cues)


func test_r1_live_layout_labels_tabs_constraints_and_overlays() -> void:
	var scene: SgPlayScene = _new_scene(ControllerScript.discover_card_paths())
	await wait_process_frame()
	await wait_process_frame()

	# M2: StatusRow shares BoardView's exact horizontal inset.
	var board_rect: Rect2 = (_node(scene, "BoardView") as Control).get_global_rect()
	var status_rect: Rect2 = (_node(scene, "StatusRow") as Control).get_global_rect()
	assert_eq(status_rect.position.x, board_rect.position.x)
	assert_eq(status_rect.size.x, board_rect.size.x)

	# L4: Overlay dimmers aligned at 0.7 opacity.
	assert_almost_eq((_node(scene, "SeedDim") as ColorRect).color.a, 0.7, 0.01)
	assert_almost_eq((_node(scene, "ErrorDim") as ColorRect).color.a, 0.7, 0.01)

	# H4: CardsTab and SandboxTab fit icon + margins + full text.
	for tab_name: String in ["CardsTab", "SandboxTab"]:
		var tab: Button = _button(scene, tab_name)
		var style: StyleBox = tab.get_theme_stylebox("normal")
		var font: Font = tab.get_theme_font("font")
		var font_size: int = tab.get_theme_font_size("font_size")
		var text_w: float = (
			font.get_string_size(tab.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		)
		var icon_w: float = float(tab.get_theme_constant("icon_max_width"))
		var h_sep: float = float(tab.get_theme_constant("h_separation"))
		var needed: float = (
			style.content_margin_left + icon_w + h_sep + text_w + style.content_margin_right
		)
		assert_gte(
			tab.size.x,
			needed,
			"%s width %.1f fits needed %.1f for '%s'" % [tab_name, tab.size.x, needed, tab.text]
		)

	# H3: ConstraintKeepLabel (Card 20) and ConstraintMaxLabel (Card 14) render visibly.
	assert_true(scene.controller.select_card(19).ok)
	scene.refresh_view()
	await wait_process_frame()
	var keep_label: Label = _label(scene, "ConstraintKeepLabel")
	assert_true(keep_label.visible)
	assert_gt(keep_label.size.x, 0.0, "ConstraintKeepLabel width on Card 20")
	assert_gt(keep_label.size.x, 120.0, "ConstraintKeepLabel fits 'Sleepy stays closed'")

	assert_true(scene.controller.select_card(13).ok)
	scene.refresh_view()
	await wait_process_frame()
	var max_label: Label = _label(scene, "ConstraintMaxLabel")
	assert_true(max_label.visible)
	assert_gt(max_label.size.x, 0.0, "ConstraintMaxLabel width on Card 14")
	assert_gt(max_label.size.x, 70.0, "ConstraintMaxLabel fits 'Up to N tiles'")

	# M1: All 20 shipped CARD_*_GOAL strings fit untruncated in GoalLabel.
	var goal_label: Label = _label(scene, "GoalLabel")
	for card_index: int in range(scene.controller.card_count()):
		assert_true(scene.controller.select_card(card_index).ok)
		scene.refresh_view()
		await wait_process_frame()
		assert_eq(
			goal_label.get_visible_line_count(),
			goal_label.get_line_count(),
			"GoalLabel untruncated for card %d: '%s'" % [card_index + 1, goal_label.text]
		)

	# H2: All 20 shipped CARD_*_HINT strings fit untruncated in SeedNotePanel.
	var hint_label: Label = _label(scene, "HintTextLabel")
	for card_index: int in range(scene.controller.card_count()):
		assert_true(scene.controller.select_card(card_index).ok)
		if not scene.controller.hint_open():
			scene.controller.toggle_hint()
		scene.refresh_view()
		await wait_process_frame()
		assert_eq(
			hint_label.get_visible_line_count(),
			hint_label.get_line_count(),
			"HintTextLabel untruncated for card %d: '%s'" % [card_index + 1, hint_label.text]
		)
	if scene.controller.hint_open():
		scene.controller.toggle_hint()

	# M1: All 4 SG_SANDBOX_*_NOTE strings fit untruncated in GoalLabel.
	_press(scene, "SandboxTab")
	await wait_process_frame()
	for seed: String in ["blank", "two_brooks", "quiet_corner", "crossroads"]:
		assert_true(scene.controller.set_sandbox_seed(seed).ok)
		scene.refresh_view()
		await wait_process_frame()
		assert_eq(
			goal_label.get_visible_line_count(),
			goal_label.get_line_count(),
			"GoalLabel untruncated for sandbox seed %s: '%s'" % [seed, goal_label.text]
		)

	# H1: ErrorDetailLabel has visible height and renders at least 1 line.
	_store().set_last_active("cards", "")
	var err_scene: SgPlayScene = _new_scene(
		["res://project.godot", "res://missing_r1_card.json", CARD_FIXTURE_01]
	)
	await wait_process_frame()
	await wait_process_frame()
	var err_detail: Label = _label(err_scene, "ErrorDetailLabel")
	assert_true(err_detail.is_visible_in_tree())
	assert_gte(err_detail.size.y, 20.0, "ErrorDetailLabel height >= 20")
	assert_gte(err_detail.get_visible_line_count(), 1, "ErrorDetailLabel visible lines >= 1")
	assert_eq(
		err_detail.get_visible_line_count(),
		err_detail.get_line_count(),
		"ErrorDetailLabel shows full message"
	)


class AudioSpy:
	extends Node

	var cues: Array[String] = []
	var cue_calls: Array[Dictionary] = []
	var pulse_states: Array[bool] = []
	var pulse_active: bool = false

	func play_cue(cue: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> bool:
		cues.append(cue)
		cue_calls.append({"cue": cue, "volume_db": volume_db, "pitch_scale": pitch_scale})
		return true

	func clear_cues() -> void:
		cues.clear()
		cue_calls.clear()

	func set_pulse_hum(active: bool) -> void:
		pulse_active = active
		pulse_states.append(active)

	func count(cue: String) -> int:
		var total: int = 0
		for entry: String in cues:
			if entry == cue:
				total += 1
		return total
