# gdlint: disable=max-public-methods,max-file-lines
extends GdToolsTest

## Pure behavior tests for SgPlayController (Phase 1).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const ControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")
const PostcardCompletionHookCore := preload("res://common/core/postcard_completion_hook.gd")
const BenchRegistryCore := preload("res://common/core/bench_registry.gd")

const FIXTURE_BASIC: String = "res://tests/fixtures/cards/fixture_basic.json"
const FIXTURE_CHANNELS: String = "res://tests/fixtures/cards/fixture_channels.json"
const FIXTURE_KEEP_CLOSED: String = "res://tests/fixtures/cards/fixture_keep_closed.json"
const MISSING_CARD: String = "res://tests/fixtures/cards/does_not_exist.json"
const MALFORMED_CARD: String = "res://project.godot"
const CONTROLLER_SOURCE_PATH: String = "res://games/signal_garden/ui/play_controller.gd"

const FIXTURE_NAMES: Array[String] = [
	"fixture_01_valve",
	"fixture_02_channels",
	"fixture_03_gate",
	"fixture_04_loop",
]
const FIXTURE_JSON: Dictionary = {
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
}


func _controller(paths: Array = [], validator: Callable = Callable()) -> SgPlayController:
	var uses_fixtures: bool = paths.is_empty()
	if uses_fixtures:
		paths = _fixture_paths()
	var controller: SgPlayController = ControllerScript.new(paths, validator)
	if uses_fixtures:
		_remove_fixture_files()
	return controller


func _remove_fixture_files() -> void:
	for name: String in FIXTURE_NAMES:
		var path: String = "user://sg_controller_%s.json" % name
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fixture_paths() -> Array[String]:
	var paths: Array[String] = []
	for name: String in FIXTURE_NAMES:
		var path: String = "user://sg_controller_%s.json" % name
		var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		assert_not_null(file)
		file.store_string(String(FIXTURE_JSON[name]))
		file.close()
		paths.append(path)
	return paths


func _initial_valve_closed(board: BoardState) -> bool:
	var tile: Sg.TileState = board.get_tile(Vector2i(3, 1))
	return tile != null and not tile.valve_open


func test_default_load_discovers_cards_in_order() -> void:
	var controller: SgPlayController = ControllerScript.new()
	assert_eq(controller.card_count(), 20)
	assert_true(controller.has_valid_cards())
	assert_eq(controller.current_card_index(), 0)
	assert_not_null(controller.current_card())
	assert_not_null(controller.board())
	assert_eq(controller.current_card().id, "card_01_first_sprout")
	assert_eq(
		controller.current_card_path(),
		"res://games/signal_garden/data/cards/card_01_first_sprout.json"
	)
	assert_false(controller.has_load_errors())
	assert_null(controller.active_load_error())
	assert_eq(controller.empty_state_key(), "")
	assert_null(controller.card_at(-1))
	assert_null(controller.card_at(20))
	assert_eq(controller.card_path_at(20), "")
	var progress_text: String = TranslationServer.translate("SG_LABEL_CARD_PROGRESS")
	assert_eq(progress_text % [1, controller.card_count()], "Card 1 of 20")
	assert_true(controller.select_card(19).ok)
	assert_eq(controller.current_card().id, "card_20_grand_bloom")
	assert_eq(progress_text % [20, controller.card_count()], "Card 20 of 20")
	assert_false(controller.has_load_errors())


func test_explicit_paths_skip_missing_and_malformed_cards() -> void:
	var paths: Array = [MISSING_CARD, FIXTURE_BASIC, MALFORMED_CARD, FIXTURE_CHANNELS]
	var controller: SgPlayController = _controller(paths)
	assert_eq(controller.card_count(), 2)
	assert_eq(controller.card_path_at(0), FIXTURE_BASIC)
	assert_eq(controller.card_path_at(1), FIXTURE_CHANNELS)
	assert_eq(controller.current_card_index(), 0)
	assert_true(controller.has_load_errors())
	assert_eq(controller.load_errors().size(), 2)
	var first_error: SgPlayController.CardLoadError = controller.active_load_error()
	assert_not_null(first_error)
	assert_eq(first_error.path, MISSING_CARD)
	assert_eq(first_error.stage, SgPlayController.LoadStage.PARSE)
	assert_eq(first_error.error_key, SgPlayController.KEY_LOAD_ERROR_CARD)
	assert_eq(first_error.errors.size(), 1)
	assert_eq(first_error.errors[0]["code"], SgCardDefinition.ErrorCode.FILE_ERROR)
	var second_error: SgPlayController.CardLoadError = controller.load_errors()[1]
	assert_eq(second_error.path, MALFORMED_CARD)
	assert_eq(second_error.errors[0]["code"], SgCardDefinition.ErrorCode.MALFORMED_JSON)
	assert_string_contains(controller.active_load_error().error_key, "SG_LOAD_ERROR")
	controller.dismiss_load_error()
	assert_null(controller.active_load_error())
	assert_false(controller.has_load_errors())
	assert_eq(controller.load_errors().size(), 0)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.OK)


func test_multiple_load_errors_share_combined_message_and_dismiss_together() -> void:
	var paths: Array = [MISSING_CARD, FIXTURE_BASIC, MALFORMED_CARD, FIXTURE_CHANNELS]
	var controller: SgPlayController = _controller(paths)
	assert_true(controller.has_load_errors())
	assert_eq(controller.load_errors().size(), 2)
	assert_eq(controller.load_error_message_key(), "SG_LOAD_ERROR_MULTIPLE")
	var combined: String = tr("SG_LOAD_ERROR_MULTIPLE") % 2
	assert_true(combined.contains("2"))
	assert_false(combined.to_lower().contains("error"))
	controller.dismiss_load_error()
	assert_false(controller.has_load_errors())
	assert_eq(controller.load_errors().size(), 0)
	assert_null(controller.active_load_error())
	assert_eq(controller.load_error_message_key(), "")
	assert_eq(controller.card_count(), 2)
	var zero_cards: SgPlayController = _controller([MALFORMED_CARD, MISSING_CARD])
	assert_true(zero_cards.has_load_errors())
	assert_eq(zero_cards.load_error_message_key(), "SG_LOAD_ERROR_NO_CARDS")
	zero_cards.dismiss_load_error()
	assert_false(zero_cards.has_load_errors())


func test_load_error_queue_keeps_order_and_navigates_without_dropping_entries() -> void:
	var paths: Array = [
		MISSING_CARD,
		"res://project.godot",
		MALFORMED_CARD,
		FIXTURE_BASIC,
	]
	var controller: SgPlayController = _controller(paths)
	assert_eq(controller.load_error_count(), 3)
	assert_eq(controller.load_errors().size(), 3)
	assert_eq(controller.active_load_error_index(), 0)
	assert_eq(controller.active_load_error_position(), 1)
	assert_eq(controller.active_load_error().path, MISSING_CARD)
	assert_eq(controller.load_errors()[1].path, "res://project.godot")
	assert_eq(controller.load_errors()[2].path, MALFORMED_CARD)
	assert_true(controller.next_load_error())
	assert_eq(controller.active_load_error_position(), 2)
	assert_eq(controller.active_load_error().path, "res://project.godot")
	assert_true(controller.next_load_error())
	assert_eq(controller.active_load_error_position(), 3)
	assert_eq(controller.active_load_error().path, MALFORMED_CARD)
	assert_true(controller.next_load_error())
	assert_eq(controller.active_load_error_position(), 1)
	assert_eq(controller.active_load_error().path, MISSING_CARD)
	assert_true(controller.previous_load_error())
	assert_eq(controller.active_load_error_position(), 3)
	assert_true(controller.select_load_error(1))
	assert_eq(controller.active_load_error().path, "res://project.godot")
	assert_eq(controller.load_error_count(), 3)
	assert_eq(controller.load_error_queue_empty_key(), "SG_LOAD_ERROR_QUEUE_EMPTY")
	controller.dismiss_load_error()
	assert_eq(controller.load_error_count(), 0)
	assert_eq(controller.active_load_error_index(), -1)
	assert_eq(controller.active_load_error_position(), 0)
	assert_null(controller.active_load_error())
	assert_false(controller.next_load_error())
	assert_false(controller.previous_load_error())
	assert_false(controller.select_load_error(0))
	var reloaded: SgPlayController = _controller(paths)
	assert_eq(reloaded.load_error_count(), 3)
	assert_eq(reloaded.load_errors()[0].path, MISSING_CARD)
	assert_eq(reloaded.load_errors()[1].path, "res://project.godot")
	assert_eq(reloaded.load_errors()[2].path, MALFORMED_CARD)


func test_card_index_by_id_and_completion_signal_once_per_transition() -> void:
	var controller: SgPlayController = _controller([FIXTURE_BASIC, FIXTURE_CHANNELS])
	var completions: Array = []
	controller.card_completed.connect(
		func(card_id: String, postcard_id: String) -> void:
			completions.append([card_id, postcard_id])
	)
	assert_eq(controller.card_index_by_id("fixture_basic"), 0)
	assert_eq(controller.card_index_by_id(" fixture_channels "), 1)
	assert_eq(controller.card_index_by_id("missing_card"), -1)
	assert_eq(controller.card_index_by_id(""), -1)
	assert_eq(controller.completion_postcard_saved_key(), "SG_COMPLETION_POSTCARD_SAVED")
	_solve_fixture_basic(controller)
	assert_true(controller.grow().ok)
	_advance_until_completed(controller)
	assert_true(controller.completion_visible())
	assert_eq(completions.size(), 1)
	assert_eq(completions[0][0], "fixture_basic")
	assert_eq(completions[0][1], "postcard_fixture_basic")
	# Replaying the solved card emits again only when a new run completes.
	assert_true(controller.grow().ok)
	_advance_until_completed(controller)
	assert_eq(completions.size(), 2)
	assert_eq(completions[1][0], "fixture_basic")
	controller.stop_playback()
	assert_false(controller.completion_visible())
	# Zero-tick immediate completion emits once per transition too.
	var custom: CardValidator.ValidationResult = CardValidator.ValidationResult.new()
	custom.passed = true
	custom.simulation = SgSimulation.RunResult.new()
	var instant: SgPlayController = _controller(
		[FIXTURE_BASIC],
		func(
			_card: SgCardDefinition.CardDefinition, _board: BoardState
		) -> CardValidator.ValidationResult:
			return custom
	)
	var instant_events: Array = []
	instant.card_completed.connect(
		func(card_id: String, postcard_id: String) -> void:
			instant_events.append(card_id + ":" + postcard_id)
	)
	assert_true(instant.grow().ok)
	assert_true(instant.completion_visible())
	assert_eq(instant_events.size(), 1)
	assert_eq(instant_events[0], "fixture_basic:postcard_fixture_basic")
	assert_true(instant.grow().ok)
	assert_eq(instant_events.size(), 2)


func test_postcard_completion_hook_fires_once_for_new_solve_only() -> void:
	var hook: PostcardCompletionHook = PostcardCompletionHookCore.new()
	var events: Array = []
	hook.postcard_completed.connect(
		func(bench_id: String, card_id: String, postcard_id: String) -> void:
			events.append([bench_id, card_id, postcard_id])
	)
	var controller: SgPlayController = _controller([FIXTURE_BASIC, FIXTURE_CHANNELS])
	assert_null(controller.completion_hook())
	controller.set_completion_hook(hook)
	assert_eq(controller.completion_hook(), hook)
	# Loading cards and selecting the active card do not fire the hook.
	assert_eq(events.size(), 0)
	_solve_fixture_basic(controller)
	assert_true(controller.grow().ok)
	_advance_until_completed(controller)
	assert_eq(events.size(), 1)
	assert_eq(
		events[0], [BenchRegistryCore.SIGNAL_GARDEN_ID, "fixture_basic", "postcard_fixture_basic"]
	)
	# Replaying an already-completed card emits card_completed again, but not the hook.
	var card_signals: Array = []
	controller.card_completed.connect(
		func(card_id: String, postcard_id: String) -> void:
			card_signals.append([card_id, postcard_id])
	)
	assert_true(controller.grow().ok)
	_advance_until_completed(controller)
	assert_eq(card_signals.size(), 1)
	assert_eq(events.size(), 1)
	# Duplicate completion events for the same card cannot fire the hook again.
	assert_false(hook.complete("signal_garden", "fixture_basic", "postcard_fixture_basic"))
	assert_eq(events.size(), 1)


func test_postcard_completion_hook_does_not_fire_on_restore_or_load() -> void:
	var hook: PostcardCompletionHook = PostcardCompletionHookCore.new(["fixture_basic"])
	var events: Array = []
	hook.postcard_completed.connect(
		func(bench_id: String, card_id: String, postcard_id: String) -> void:
			events.append([bench_id, card_id, postcard_id])
	)
	assert_true(hook.is_completed(" fixture_basic "))
	var restored_controller: SgPlayController = _controller([FIXTURE_BASIC, FIXTURE_CHANNELS])
	restored_controller.set_completion_hook(hook)
	_solve_fixture_basic(restored_controller)
	assert_true(restored_controller.grow().ok)
	_advance_until_completed(restored_controller)
	assert_eq(events.size(), 0)
	var loaded_controller: SgPlayController = _controller([FIXTURE_BASIC, FIXTURE_CHANNELS])
	loaded_controller.set_completion_hook(hook)
	assert_true(loaded_controller.select_card(1).ok)
	assert_true(loaded_controller.select_card(0).ok)
	assert_eq(events.size(), 0)
	assert_eq(hook.completed_count(), 1)


func test_postcard_completion_hook_contract_ignores_invalid_ids() -> void:
	var hook: PostcardCompletionHook = PostcardCompletionHookCore.new()
	var events: Array = []
	hook.postcard_completed.connect(
		func(bench_id: String, card_id: String, postcard_id: String) -> void:
			events.append([bench_id, card_id, postcard_id])
	)
	hook.restore_completed(["", "   ", "card_restored"])
	assert_true(hook.is_completed("card_restored"))
	assert_eq(hook.completed_count(), 1)
	assert_false(hook.complete("", "card_x", "postcard_x"))
	assert_false(hook.complete("   ", "card_x", "postcard_x"))
	assert_false(hook.complete("signal_garden", "   ", "postcard_x"))
	assert_eq(events.size(), 0)
	assert_true(hook.complete(" signal_garden ", " card_x ", " postcard_x "))
	assert_eq(events.size(), 1)
	assert_eq(events[0], ["signal_garden", "card_x", "postcard_x"])
	assert_false(hook.complete("signal_garden", "card_x", "postcard_x"))
	assert_eq(events.size(), 1)
	assert_eq(hook.completed_count(), 2)


func test_select_first_and_next_valid_card_recover_from_load_issues() -> void:
	var paths: Array = [MISSING_CARD, FIXTURE_BASIC, MALFORMED_CARD, FIXTURE_CHANNELS]
	var controller: SgPlayController = _controller(paths)
	var first: SgPlayController.ActionResult = controller.select_first_valid_card()
	assert_true(first.ok)
	assert_eq(controller.current_card_index(), 0)
	assert_null(controller.active_load_error())
	assert_false(controller.has_load_errors())
	var next: SgPlayController.ActionResult = controller.select_next_valid_card()
	assert_true(next.ok)
	assert_eq(controller.current_card_index(), 1)
	assert_eq(controller.current_card().id, "fixture_channels")
	assert_null(controller.active_load_error())
	assert_false(controller.has_load_errors())
	var wrapped: SgPlayController.ActionResult = controller.select_next_valid_card()
	assert_true(wrapped.ok)
	assert_eq(controller.current_card_index(), 0)


func test_navigation_wraps_and_reports_gentle_card_errors() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.previous_card().ok)
	assert_eq(controller.current_card_index(), 3)
	assert_true(controller.next_card().ok)
	assert_eq(controller.current_card_index(), 0)
	assert_true(controller.select_card(2).ok)
	assert_eq(controller.current_card_index(), 2)
	var missing: SgPlayController.ActionResult = controller.select_card(99)
	assert_false(missing.ok)
	assert_eq(missing.code, SgPlayController.ResultCode.CARD_NOT_FOUND)
	assert_eq(missing.message_key, SgPlayController.KEY_RESULT_CARD_NOT_FOUND)
	assert_eq(controller.current_card_index(), 2)
	var negative: SgPlayController.ActionResult = controller.select_card(-1)
	assert_false(negative.ok)
	assert_eq(negative.code, SgPlayController.ResultCode.CARD_NOT_FOUND)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.CARD_NOT_FOUND)


func test_all_invalid_paths_report_empty_state_without_crashing() -> void:
	var controller: SgPlayController = _controller([MISSING_CARD, MALFORMED_CARD])
	assert_eq(controller.card_count(), 0)
	assert_false(controller.has_valid_cards())
	assert_null(controller.current_card())
	assert_null(controller.board())
	assert_eq(controller.current_card_index(), -1)
	assert_eq(controller.empty_state_key(), SgPlayController.KEY_LOAD_ERROR_NO_CARDS)
	assert_eq(controller.load_errors().size(), 2)
	assert_not_null(controller.active_load_error())
	for result: SgPlayController.ActionResult in [
		controller.next_card(),
		controller.previous_card(),
		controller.select_first_valid_card(),
		controller.select_next_valid_card(),
		controller.select_card(0),
	]:
		assert_false(result.ok)
		assert_eq(result.code, SgPlayController.ResultCode.NO_CARDS)
		assert_eq(result.message_key, SgPlayController.KEY_RESULT_NO_CARDS)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.NO_CARDS)


func test_discover_paths_handles_missing_directory_and_filters_json() -> void:
	assert_eq(ControllerScript.discover_card_paths("res://no/such/cards"), [])
	var discovered: Array[String] = ControllerScript.discover_card_paths()
	assert_eq(discovered.size(), 20)
	for index: int in range(discovered.size()):
		var path: String = discovered[index]
		assert_true(path.ends_with(".json"))
		assert_true(path.get_file().begins_with("card_%02d_" % (index + 1)), path)


func test_tab_state_switches_and_rejects_unknown_tabs() -> void:
	var controller: SgPlayController = _controller()
	assert_eq(controller.current_tab(), SgPlayController.Tab.CARDS)
	assert_false(controller.is_sandbox_tab())
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	var sandbox_result: SgPlayController.ActionResult = controller.select_tab(
		SgPlayController.Tab.SANDBOX
	)
	assert_true(sandbox_result.ok)
	assert_true(controller.is_sandbox_tab())
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_false(controller.is_sandbox_tab())
	var bad_tab: SgPlayController.ActionResult = controller.select_tab(42)
	assert_false(bad_tab.ok)
	assert_eq(bad_tab.code, SgPlayController.ResultCode.INVALID_TAB)
	assert_eq(bad_tab.message_key, SgPlayController.KEY_RESULT_INVALID_TAB)
	assert_eq(controller.current_tab(), SgPlayController.Tab.CARDS)


func test_result_and_failure_keys_are_mapped() -> void:
	assert_eq(ControllerScript.result_message_key(SgPlayController.ResultCode.OK), "")
	assert_eq(
		ControllerScript.result_message_key(SgPlayController.ResultCode.PLAYBACK_ACTIVE),
		SgPlayController.KEY_RESULT_PLAYBACK_ACTIVE
	)
	assert_eq(
		ControllerScript.result_message_key(SgPlayController.ResultCode.RESET_UNCHANGED),
		SgPlayController.KEY_RESULT_RESET_UNCHANGED
	)
	assert_eq(
		ControllerScript.result_message_key(SgPlayController.ResultCode.CLEAR_UNCHANGED),
		SgPlayController.KEY_RESULT_CLEAR_UNCHANGED
	)
	assert_ne(
		SgPlayController.KEY_RESULT_CLEAR_UNCHANGED, SgPlayController.KEY_RESULT_RESET_UNCHANGED
	)
	assert_eq(
		ControllerScript.result_message_key(SgPlayController.ResultCode.UNKNOWN_SHORTCUT),
		SgPlayController.KEY_RESULT_UNKNOWN_SHORTCUT
	)
	assert_eq(
		ControllerScript.failure_message_key(CardValidator.FailureCode.MAX_TILES_EXCEEDED),
		SgPlayController.KEY_STATUS_TOO_MANY_TILES
	)
	assert_eq(
		ControllerScript.failure_message_key(CardValidator.FailureCode.BLOOM_TARGET_NOT_BLOOMED),
		SgPlayController.KEY_STATUS_NEEDS_BLOOM
	)
	assert_eq(
		ControllerScript.failure_message_key(CardValidator.FailureCode.KEEP_CLOSED_BLOOMED),
		SgPlayController.KEY_STATUS_KEEP_CLOSED
	)
	assert_eq(
		ControllerScript.failure_message_key(CardValidator.FailureCode.DIMENSION_MISMATCH),
		SgPlayController.KEY_STATUS_LAYOUT_CHANGED
	)
	assert_eq(ControllerScript.failure_message_key(999), SgPlayController.KEY_STATUS_NOT_READY)


func test_controller_is_pure_and_has_no_scene_tree_dependency() -> void:
	var controller: SgPlayController = _controller()
	assert_eq(controller.get_class(), "RefCounted")
	var untyped: Variant = controller
	assert_false(untyped is Node)
	var source: String = FileAccess.get_file_as_string(CONTROLLER_SOURCE_PATH)
	for forbidden: String in [
		"extends Node",
		"get_tree(",
		"get_node(",
		"Input.",
		"InputEvent",
		"DisplayAdapter",
		"RandomNumberGenerator",
		"randi(",
		"randf(",
		"FileAccess.open",
		"FileAccess.WRITE",
		"FileAccess.store",
		"HTTPRequest",
		"HTTPClient",
		"OS.",
		"Engine.",
	]:
		assert_false(source.contains(forbidden), forbidden)


func _assert_same_tiles(expected: BoardState, actual: BoardState) -> void:
	assert_eq(actual.get_tile_cells(), expected.get_tile_cells())
	for cell: Vector2i in expected.get_tile_cells():
		assert_true(actual.get_tile(cell).equals(expected.get_tile(cell)), str(cell))


func test_tray_exposes_allowed_tiles_in_stable_order() -> void:
	var controller: SgPlayController = _controller()
	assert_eq(
		controller.tray_tiles(),
		[
			Sg.TileType.STRAIGHT,
			Sg.TileType.ELBOW,
			Sg.TileType.VALVE,
			Sg.TileType.BRIDGE,
		]
	)
	assert_true(controller.select_card(2).ok)
	assert_eq(
		controller.tray_tiles(),
		[
			Sg.TileType.STRAIGHT,
			Sg.TileType.ELBOW,
			Sg.TileType.SPLITTER,
			Sg.TileType.GATE,
		]
	)
	var empty: SgPlayController = _controller([MISSING_CARD])
	assert_eq(empty.tray_tiles(), [])


func test_tray_selection_validates_tiles_and_clears_board_selection() -> void:
	var controller: SgPlayController = _controller()
	assert_eq(controller.selection_kind(), SgPlayController.SelectionKind.NONE)
	assert_false(controller.has_selection())
	assert_eq(controller.selected_tray_tile(), Sg.NO_TILE_TYPE)
	assert_eq(controller.selected_cell(), Vector2i(-1, -1))
	assert_false(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	var disallowed: SgPlayController.ActionResult = controller.select_tray_tile(Sg.TileType.FILTER)
	assert_false(disallowed.ok)
	assert_eq(disallowed.code, SgPlayController.ResultCode.TRAY_TILE_NOT_ALLOWED)
	assert_eq(disallowed.message_key, SgPlayController.KEY_RESULT_TRAY_TILE_NOT_ALLOWED)
	assert_false(controller.has_selection())
	var invalid: SgPlayController.ActionResult = controller.select_tray_tile(999)
	assert_false(invalid.ok)
	assert_eq(invalid.code, SgPlayController.ResultCode.INVALID_TILE)
	assert_false(controller.has_selection())
	var selected: SgPlayController.ActionResult = controller.select_tray_tile(Sg.TileType.STRAIGHT)
	assert_true(selected.ok)
	assert_eq(controller.selection_kind(), SgPlayController.SelectionKind.TRAY)
	assert_true(controller.has_selection())
	assert_true(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	assert_eq(controller.selected_tray_tile(), Sg.TileType.STRAIGHT)
	assert_eq(controller.selected_cell(), Vector2i(-1, -1))
	# Tapping an occupied editable valve selects it and clears the tray selection.
	assert_true(controller.tap_cell(Vector2i(2, 1)).ok)
	assert_eq(controller.selection_kind(), SgPlayController.SelectionKind.BOARD)
	assert_true(controller.is_cell_selected(Vector2i(2, 1)))
	assert_eq(controller.selected_cell(), Vector2i(2, 1))
	assert_eq(controller.selected_tray_tile(), Sg.NO_TILE_TYPE)
	assert_false(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	assert_eq(controller.undo_depth(), 0)
	# Selecting a tray tile again clears the board cell selection.
	assert_true(controller.select_tray_tile(Sg.TileType.ELBOW).ok)
	assert_false(controller.is_cell_selected(Vector2i(2, 1)))
	controller.clear_selection()
	assert_false(controller.has_selection())
	# No valid cards: selection operations report NO_CARDS.
	var empty: SgPlayController = _controller([MISSING_CARD])
	var no_cards: SgPlayController.ActionResult = empty.select_tray_tile(Sg.TileType.STRAIGHT)
	assert_false(no_cards.ok)
	assert_eq(no_cards.code, SgPlayController.ResultCode.NO_CARDS)


func test_tapping_board_places_selects_and_rejects_gentle_cases() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(2).ok)
	var initial: BoardState = controller.board().copy()
	# Empty cell with no tray selection: gentle nudge, no mutation.
	var empty_tap: SgPlayController.ActionResult = controller.tap_cell(Vector2i(3, 2))
	assert_false(empty_tap.ok)
	assert_eq(empty_tap.code, SgPlayController.ResultCode.NO_TRAY_SELECTION)
	assert_eq(empty_tap.message_key, SgPlayController.KEY_RESULT_NO_TRAY_SELECTION)
	_assert_same_tiles(initial, controller.board())
	assert_eq(controller.undo_depth(), 0)
	# Tray tile plus empty editable cell places at rotation 0.
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	var placed: SgPlayController.ActionResult = controller.tap_cell(Vector2i(3, 2))
	assert_true(placed.ok)
	var tile: Sg.TileState = controller.board().get_tile(Vector2i(3, 2))
	assert_not_null(tile)
	assert_eq(tile.tile_type, Sg.TileType.STRAIGHT)
	assert_eq(tile.rotation, Sg.DEFAULT_ROTATION)
	assert_false(tile.locked)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	# Gentle refusals leave the board and selection untouched.
	var after_place: BoardState = controller.board().copy()
	var blocked: SgPlayController.ActionResult = controller.tap_cell(Vector2i(1, 2))
	assert_false(blocked.ok)
	assert_eq(blocked.code, SgPlayController.ResultCode.BLOCKED_CELL)
	assert_eq(blocked.message_key, SgPlayController.KEY_RESULT_BLOCKED_CELL)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	var fixture: SgPlayController.ActionResult = controller.tap_cell(Vector2i(4, 0))
	assert_false(fixture.ok)
	assert_eq(fixture.code, SgPlayController.ResultCode.FIXTURE_CELL)
	assert_eq(fixture.message_key, SgPlayController.KEY_RESULT_FIXTURE_CELL)
	var flower_fixture: SgPlayController.ActionResult = controller.tap_cell(Vector2i(3, 3))
	assert_false(flower_fixture.ok)
	assert_eq(flower_fixture.code, SgPlayController.ResultCode.FIXTURE_CELL)
	var locked: SgPlayController.ActionResult = controller.tap_cell(Vector2i(3, 0))
	assert_false(locked.ok)
	assert_eq(locked.code, SgPlayController.ResultCode.LOCKED_TILE)
	assert_eq(locked.message_key, SgPlayController.KEY_RESULT_LOCKED_TILE)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	var outside: SgPlayController.ActionResult = controller.tap_cell(Vector2i(-1, 0))
	assert_false(outside.ok)
	assert_eq(outside.code, SgPlayController.ResultCode.OUT_OF_BOUNDS)
	assert_eq(outside.message_key, SgPlayController.KEY_RESULT_OUT_OF_BOUNDS)
	assert_false(controller.tap_cell(Vector2i(5, 0)).ok)
	_assert_same_tiles(after_place, controller.board())
	assert_eq(controller.undo_depth(), 1)
	# Tapping the placed unlocked tile selects it and clears the tray selection.
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.is_cell_selected(Vector2i(3, 2)))
	assert_false(
		(
			controller.has_selection()
			and controller.selection_kind() == SgPlayController.SelectionKind.TRAY
		)
	)
	# No valid cards: board taps report NO_CARDS.
	var empty: SgPlayController = _controller([MISSING_CARD])
	var no_cards: SgPlayController.ActionResult = empty.tap_cell(Vector2i.ZERO)
	assert_false(no_cards.ok)
	assert_eq(no_cards.code, SgPlayController.ResultCode.NO_CARDS)


func test_selected_tile_capabilities_and_valve_toggle() -> void:
	var controller: SgPlayController = _controller()
	assert_false(controller.can_rotate_selected())
	assert_true(controller.tap_cell(Vector2i(2, 1)).ok)
	assert_true(controller.can_rotate_selected())
	assert_true(controller.can_remove_selected())
	assert_true(controller.can_toggle_valve_selected())
	assert_false(controller.can_switch_filter_selected())
	assert_eq(controller.valve_action_label_key(), SgPlayController.KEY_ACTION_OPEN_VALVE)
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_WATER)
	var toggled: SgPlayController.ActionResult = controller.toggle_selected_valve()
	assert_true(toggled.ok)
	assert_true(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.valve_action_label_key(), SgPlayController.KEY_ACTION_CLOSE_VALVE)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_cell_selected(Vector2i(2, 1)))
	assert_true(controller.toggle_selected_valve().ok)
	assert_false(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.undo_depth(), 2)
	assert_eq(controller.valve_action_label_key(), SgPlayController.KEY_ACTION_OPEN_VALVE)


func test_selected_filter_switch_toggles_channels() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(1).ok)
	assert_true(controller.tap_cell(Vector2i(2, 0)).ok)
	assert_true(controller.can_switch_filter_selected())
	assert_false(controller.can_toggle_valve_selected())
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_WATER)
	assert_eq(controller.valve_action_label_key(), SgPlayController.KEY_ACTION_OPEN_VALVE)
	var switched: SgPlayController.ActionResult = controller.switch_selected_filter()
	assert_true(switched.ok)
	assert_eq(controller.board().get_tile(Vector2i(2, 0)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_LIGHT)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.switch_selected_filter().ok)
	assert_eq(controller.board().get_tile(Vector2i(2, 0)).filter_channel, Sg.CHANNEL_WATER)
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_WATER)
	assert_eq(controller.undo_depth(), 2)


func test_selected_rotate_remove_and_mismatched_ops_keep_board_safe() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(2).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.is_cell_selected(Vector2i(3, 2)))
	assert_true(controller.can_rotate_selected())
	assert_false(controller.can_toggle_valve_selected())
	assert_false(controller.can_switch_filter_selected())
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_WATER)
	assert_true(controller.rotate_selected_tile().ok)
	assert_eq(controller.board().get_tile(Vector2i(3, 2)).rotation, 1)
	assert_true(controller.rotate_selected_tile().ok)
	assert_eq(controller.board().get_tile(Vector2i(3, 2)).rotation, 2)
	assert_eq(controller.undo_depth(), 3)
	assert_true(controller.is_cell_selected(Vector2i(3, 2)))
	var before_errors: BoardState = controller.board().copy()
	var valve_attempt: SgPlayController.ActionResult = controller.toggle_selected_valve()
	assert_false(valve_attempt.ok)
	assert_eq(valve_attempt.code, SgPlayController.ResultCode.NOT_A_VALVE)
	assert_eq(valve_attempt.message_key, SgPlayController.KEY_RESULT_NOT_A_VALVE)
	assert_true(controller.is_cell_selected(Vector2i(3, 2)))
	var filter_attempt: SgPlayController.ActionResult = controller.switch_selected_filter()
	assert_false(filter_attempt.ok)
	assert_eq(filter_attempt.code, SgPlayController.ResultCode.NOT_A_FILTER)
	assert_eq(filter_attempt.message_key, SgPlayController.KEY_RESULT_NOT_A_FILTER)
	_assert_same_tiles(before_errors, controller.board())
	assert_eq(controller.undo_depth(), 3)
	var removed: SgPlayController.ActionResult = controller.remove_selected_tile()
	assert_true(removed.ok)
	assert_false(controller.board().has_tile(Vector2i(3, 2)))
	assert_false(controller.has_selection())
	assert_eq(controller.undo_depth(), 4)
	assert_true(controller.undo().ok)
	assert_true(controller.board().has_tile(Vector2i(3, 2)))
	assert_eq(controller.board().get_tile(Vector2i(3, 2)).rotation, 2)
	assert_false(controller.has_selection())
	assert_eq(controller.undo_depth(), 3)


func test_selected_ops_require_board_selection_and_handle_stale_cells() -> void:
	var controller: SgPlayController = _controller()
	var initial: BoardState = controller.board().copy()
	for result: SgPlayController.ActionResult in [
		controller.rotate_selected_tile(),
		controller.remove_selected_tile(),
		controller.toggle_selected_valve(),
		controller.switch_selected_filter(),
	]:
		assert_false(result.ok)
		assert_eq(result.code, SgPlayController.ResultCode.NO_CELL_SELECTION)
		assert_eq(result.message_key, SgPlayController.KEY_RESULT_NO_CELL_SELECTION)
	_assert_same_tiles(initial, controller.board())
	assert_eq(controller.undo_depth(), 0)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	var tray_result: SgPlayController.ActionResult = controller.rotate_selected_tile()
	assert_false(tray_result.ok)
	assert_eq(tray_result.code, SgPlayController.ResultCode.NO_CELL_SELECTION)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	# Simulate a stale board selection whose cell no longer holds a tile.
	assert_true(controller.select_card(2).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	var before_stale: BoardState = controller.board().copy()
	controller._selected_cell = Vector2i(0, 0)
	var stale: SgPlayController.ActionResult = controller.rotate_selected_tile()
	assert_false(stale.ok)
	assert_eq(stale.code, SgPlayController.ResultCode.STALE_SELECTION)
	assert_eq(stale.message_key, SgPlayController.KEY_RESULT_STALE_SELECTION)
	assert_false(controller.has_selection())
	_assert_same_tiles(before_stale, controller.board())
	# Simulate a stale selection sitting on a locked tile.
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	controller._selected_cell = Vector2i(3, 0)
	var locked_stale: SgPlayController.ActionResult = controller.remove_selected_tile()
	assert_false(locked_stale.ok)
	assert_eq(locked_stale.code, SgPlayController.ResultCode.LOCKED_TILE)
	assert_false(controller.has_selection())
	_assert_same_tiles(before_stale, controller.board())
	var empty: SgPlayController = _controller([MISSING_CARD])
	var no_cards: SgPlayController.ActionResult = empty.rotate_selected_tile()
	assert_false(no_cards.ok)
	assert_eq(no_cards.code, SgPlayController.ResultCode.NO_CARDS)


func test_undo_restores_snapshots_in_reverse_order() -> void:
	var controller: SgPlayController = _controller()
	assert_false(controller.can_undo())
	assert_eq(controller.undo_depth(), 0)
	var empty_undo: SgPlayController.ActionResult = controller.undo()
	assert_false(empty_undo.ok)
	assert_eq(empty_undo.code, SgPlayController.ResultCode.UNDO_EMPTY)
	assert_eq(empty_undo.message_key, SgPlayController.KEY_RESULT_UNDO_EMPTY)
	assert_true(controller.select_card(2).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.rotate_selected_tile().ok)
	assert_true(controller.remove_selected_tile().ok)
	assert_eq(controller.undo_depth(), 3)
	assert_true(controller.can_undo())
	assert_true(controller.undo().ok)
	assert_eq(controller.board().get_tile(Vector2i(3, 2)).rotation, 1)
	assert_eq(controller.undo_depth(), 2)
	assert_true(controller.undo().ok)
	assert_eq(controller.board().get_tile(Vector2i(3, 2)).rotation, 0)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.undo().ok)
	assert_false(controller.board().has_tile(Vector2i(3, 2)))
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.can_undo())
	var extra: SgPlayController.ActionResult = controller.undo()
	assert_false(extra.ok)
	assert_eq(extra.code, SgPlayController.ResultCode.UNDO_EMPTY)
	# Valve and filter changes undo independently in order.
	assert_true(controller.select_card(1).ok)
	assert_true(controller.tap_cell(Vector2i(3, 1)).ok)
	assert_true(controller.toggle_selected_valve().ok)
	assert_true(controller.tap_cell(Vector2i(2, 0)).ok)
	assert_true(controller.switch_selected_filter().ok)
	assert_true(controller.undo().ok)
	assert_eq(controller.board().get_tile(Vector2i(2, 0)).filter_channel, Sg.CHANNEL_WATER)
	assert_true(controller.board().get_tile(Vector2i(3, 1)).valve_open)
	assert_true(controller.undo().ok)
	assert_false(controller.board().get_tile(Vector2i(3, 1)).valve_open)
	# Undo from an empty card set stays gentle.
	var empty: SgPlayController = _controller([MISSING_CARD])
	var no_cards: SgPlayController.ActionResult = empty.undo()
	assert_false(no_cards.ok)
	assert_eq(no_cards.code, SgPlayController.ResultCode.NO_CARDS)


func test_undo_history_is_bounded() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(3).ok)
	assert_true(controller.tap_cell(Vector2i(1, 1)).ok)
	assert_true(controller.is_cell_selected(Vector2i(1, 1)))
	for _turn: int in range(15):
		assert_true(controller.rotate_selected_tile().ok)
	assert_eq(controller.undo_depth(), ControllerScript.UNDO_HISTORY_LIMIT)
	assert_eq(controller.board().get_tile(Vector2i(1, 1)).rotation, 15 % 4)
	assert_true(controller.undo().ok)
	assert_eq(controller.board().get_tile(Vector2i(1, 1)).rotation, 14 % 4)
	for _step: int in range(ControllerScript.UNDO_HISTORY_LIMIT - 1):
		assert_true(controller.undo().ok)
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.can_undo())
	assert_eq(controller.board().get_tile(Vector2i(1, 1)).rotation, 3)
	var extra: SgPlayController.ActionResult = controller.undo()
	assert_false(extra.ok)
	assert_eq(extra.code, SgPlayController.ResultCode.UNDO_EMPTY)


func test_reset_restores_initial_layout_and_undoes_cleanly() -> void:
	var controller: SgPlayController = _controller()
	var initial: BoardState = controller.board().copy()
	var unchanged: SgPlayController.ActionResult = controller.reset_board()
	assert_true(unchanged.ok)
	assert_eq(unchanged.code, SgPlayController.ResultCode.RESET_UNCHANGED)
	assert_eq(unchanged.message_key, SgPlayController.KEY_RESULT_RESET_UNCHANGED)
	assert_eq(controller.undo_depth(), 0)
	_assert_same_tiles(initial, controller.board())
	# Modify valve and make edits on card 2, then reset.
	assert_true(controller.select_card(1).ok)
	var card_two_initial: BoardState = controller.board().copy()
	assert_true(controller.tap_cell(Vector2i(2, 0)).ok)
	assert_true(controller.switch_selected_filter().ok)
	assert_true(controller.tap_cell(Vector2i(4, 0)).ok)
	assert_true(controller.rotate_selected_tile().ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(0, 2)).ok)
	var modified: BoardState = controller.board().copy()
	assert_eq(controller.undo_depth(), 3)
	var reset_result: SgPlayController.ActionResult = controller.reset_board()
	assert_true(reset_result.ok)
	assert_eq(reset_result.code, SgPlayController.ResultCode.OK)
	_assert_same_tiles(card_two_initial, controller.board())
	assert_eq(controller.undo_depth(), 4)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	var redundant: SgPlayController.ActionResult = controller.reset_board()
	assert_true(redundant.ok)
	assert_eq(redundant.code, SgPlayController.ResultCode.RESET_UNCHANGED)
	assert_eq(controller.undo_depth(), 4)
	# Undoing the reset restores the modified board.
	assert_true(controller.undo().ok)
	_assert_same_tiles(modified, controller.board())
	assert_eq(controller.undo_depth(), 3)
	# Reset clears a board selection that is no longer valid at the initial layout.
	assert_true(controller.select_card(2).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.tap_cell(Vector2i(3, 2)).ok)
	assert_true(controller.is_cell_selected(Vector2i(3, 2)))
	assert_true(controller.reset_board().ok)
	assert_false(controller.has_selection())
	assert_false(controller.board().has_tile(Vector2i(3, 2)))
	# No valid cards: Reset is gentle.
	var empty: SgPlayController = _controller([MISSING_CARD])
	var no_cards: SgPlayController.ActionResult = empty.reset_board()
	assert_false(no_cards.ok)
	assert_eq(no_cards.code, SgPlayController.ResultCode.NO_CARDS)


func test_card_switch_resets_board_history_and_selection() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(1).ok)
	assert_true(controller.tap_cell(Vector2i(3, 1)).ok)
	assert_true(controller.toggle_selected_valve().ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(0, 2)).ok)
	assert_eq(controller.undo_depth(), 2)
	assert_true(controller.next_card().ok)
	assert_eq(controller.current_card_index(), 2)
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.can_undo())
	assert_false(controller.has_selection())
	assert_false(controller.board().has_tile(Vector2i(0, 2)))
	assert_eq(controller.board().get_tile(Vector2i(4, 1)).rotation, 1)
	assert_true(controller.previous_card().ok)
	assert_eq(controller.current_card_index(), 1)
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.board().get_tile(Vector2i(3, 1)).valve_open)
	assert_false(controller.has_selection())
	assert_true(controller.tap_cell(Vector2i(2, 0)).ok)
	assert_true(controller.select_card(0).ok)
	assert_false(controller.has_selection())
	assert_eq(controller.undo_depth(), 0)


func test_tab_round_trip_keeps_board_history_and_selection() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(1).ok)
	assert_true(controller.tap_cell(Vector2i(3, 1)).ok)
	assert_true(controller.toggle_selected_valve().ok)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	# Sandbox starts independent: it does not expose Cards board, history, or selection.
	assert_eq(controller.board(), controller.sandbox_board())
	assert_eq(controller.sandbox_seed(), "blank")
	assert_eq(controller.sandbox_layout(), SgSandboxState.defaults())
	assert_false(controller.board().has_tile(Vector2i(3, 1)))
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.can_undo())
	assert_false(controller.has_selection())
	# The selected Cards card is preserved while Sandbox is active.
	assert_eq(controller.current_card_index(), 1)
	assert_not_null(controller.current_card())
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_true(controller.board().get_tile(Vector2i(3, 1)).valve_open)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_cell_selected(Vector2i(3, 1)))
	assert_true(controller.undo().ok)
	assert_false(controller.board().get_tile(Vector2i(3, 1)).valve_open)


func _solve_card_one(controller: SgPlayController) -> void:
	assert_true(controller.select_card(0).ok)
	assert_true(controller.tap_cell(Vector2i(2, 1)).ok)
	assert_true(controller.toggle_selected_valve().ok)


func _solve_fixture_basic(controller: SgPlayController) -> void:
	assert_true(controller.tap_cell(Vector2i(3, 0)).ok)
	assert_true(controller.toggle_selected_valve().ok)


func _assert_events_equal(
	actual: Array[SgSimulation.TraceEvent], expected: Array[SgSimulation.TraceEvent]
) -> void:
	assert_eq(actual.size(), expected.size())
	for index: int in range(expected.size()):
		var got: SgSimulation.TraceEvent = actual[index]
		var want: SgSimulation.TraceEvent = expected[index]
		assert_eq(got.type, want.type)
		assert_eq(got.tick, want.tick)
		assert_eq(got.cell, want.cell)
		assert_eq(got.direction, want.direction)
		assert_eq(got.channel, want.channel)
		assert_eq(got.reason, want.reason)
		assert_eq(got.fixture_id, want.fixture_id)
		assert_eq(got.from_cell, want.from_cell)
		assert_eq(got.target_cell, want.target_cell)
		assert_eq(got.accumulated_channels, want.accumulated_channels)
		assert_eq(got.required_channels, want.required_channels)


func _advance_until_completed(controller: SgPlayController) -> void:
	var guard: int = 0
	while controller.is_playing() and guard < 200:
		assert_true(controller.advance_playback_tick().ok)
		guard += 1
	assert_true(controller.is_completed())


func test_grow_starts_idle_at_tick_zero_without_mutating_board_or_history() -> void:
	var controller: SgPlayController = _controller()
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_false(controller.is_playing())
	assert_false(controller.is_paused())
	assert_false(controller.is_completed())
	assert_false(controller.completion_visible())
	assert_null(controller.validation())
	assert_null(controller.run_result())
	assert_false(controller.validation_passed())
	assert_eq(controller.validation_failures().size(), 0)
	assert_eq(controller.failure_keys().size(), 0)
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	var board_before: BoardState = controller.board().copy()
	assert_true(controller.tap_cell(Vector2i(2, 1)).ok)
	assert_eq(controller.undo_depth(), 0)
	var grow: SgPlayController.ActionResult = controller.grow()
	assert_true(grow.ok)
	assert_true(controller.is_playing())
	assert_false(controller.is_paused())
	assert_false(controller.is_completed())
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_PAUSE)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_eq(controller.current_tick(), 0)
	assert_true(controller.total_ticks() > 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_not_null(controller.validation())
	assert_false(controller.validation_passed())
	assert_not_null(controller.run_result())
	assert_eq(controller.run_result(), controller.validation().simulation)
	_assert_same_tiles(board_before, controller.board())
	assert_eq(controller.undo_depth(), 0)
	# Grow never adds an undo entry or changes the selected valve.
	assert_eq(controller.selected_cell(), Vector2i(2, 1))
	var validated_board: Array[BoardState] = []
	var calls: Array[int] = [0]
	var counting: SgPlayController = _controller(
		[FIXTURE_BASIC],
		func(
			card: SgCardDefinition.CardDefinition, board: BoardState
		) -> CardValidator.ValidationResult:
			calls[0] += 1
			validated_board.append(board)
			return CardValidator.validate(card, board)
	)
	counting.tap_cell(Vector2i(3, 0))
	counting.toggle_selected_valve()
	assert_eq(counting.undo_depth(), 1)
	var depth_before: int = counting.undo_depth()
	assert_true(counting.grow().ok)
	assert_eq(calls[0], 1)
	assert_eq(validated_board[0], counting.board())
	assert_eq(counting.undo_depth(), depth_before)
	assert_true(counting.board().get_tile(Vector2i(3, 0)).valve_open)
	# Advancing ticks consumes the stored run without calling the validator again.
	while counting.is_playing():
		assert_true(counting.advance_playback_tick().ok)
	assert_eq(calls[0], 1)
	assert_true(counting.is_completed())
	assert_true(counting.completion_visible())
	assert_true(counting.validation_passed())
	assert_eq(counting.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW_AGAIN)
	assert_eq(counting.status_key(), SgPlayController.KEY_STATUS_COMPLETED)
	assert_eq(counting.validation_key(), SgPlayController.KEY_STATUS_COMPLETED)


func test_grow_passing_run_advances_one_tick_at_a_time_to_completion() -> void:
	var controller: SgPlayController = _controller()
	_solve_card_one(controller)
	assert_true(controller.grow().ok)
	var trace: SgSimulation.RunResult = controller.run_result()
	assert_not_null(trace)
	var expected_ticks: Array[SgSimulation.TickTrace] = trace.ticks
	assert_eq(controller.total_ticks(), expected_ticks.size())
	var visited_ticks: Array[int] = []
	for index: int in range(expected_ticks.size()):
		assert_true(controller.is_playing())
		assert_eq(controller.current_tick(), index)
		var result: SgPlayController.ActionResult = controller.advance_playback_tick()
		assert_true(result.ok)
		assert_eq(controller.current_tick(), index + 1)
		_assert_events_equal(controller.current_tick_events(), expected_ticks[index].events)
		visited_ticks.append(controller.current_tick_events()[0].tick)
	assert_eq(visited_ticks.size(), expected_ticks.size())
	for index: int in range(visited_ticks.size()):
		assert_eq(visited_ticks[index], expected_ticks[index].tick)
	assert_true(controller.is_completed())
	assert_false(controller.is_playing())
	assert_false(controller.is_paused())
	assert_true(controller.completion_visible())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_COMPLETED)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_COMPLETED)
	assert_eq(controller.completion_title_key(), SgPlayController.KEY_COMPLETION_TITLE)
	assert_eq(controller.completion_note_key(), SgPlayController.KEY_COMPLETION_NOTE)
	var final_events_size: int = controller.current_tick_events().size()
	assert_true(final_events_size > 0)
	assert_true(controller.run_result().get_flower_state("flower_bloom").bloomed)
	var extra: SgPlayController.ActionResult = controller.advance_playback_tick()
	assert_false(extra.ok)
	assert_eq(extra.code, SgPlayController.ResultCode.NOT_PLAYING)
	assert_eq(extra.message_key, SgPlayController.KEY_RESULT_NOT_PLAYING)
	assert_eq(controller.current_tick_events().size(), final_events_size)
	assert_eq(controller.current_tick(), controller.total_ticks())
	assert_eq(controller.selected_cell(), Vector2i(2, 1))


func test_grow_completed_replays_fresh_from_tick_zero_with_new_validation() -> void:
	var calls: Array[int] = [0]
	var controller: SgPlayController = _controller(
		[FIXTURE_BASIC],
		func(
			card: SgCardDefinition.CardDefinition, board: BoardState
		) -> CardValidator.ValidationResult:
			calls[0] += 1
			return CardValidator.validate(card, board)
	)
	_solve_fixture_basic(controller)
	assert_true(controller.grow().ok)
	assert_eq(calls[0], 1)
	var first_run: SgSimulation.RunResult = controller.run_result()
	_advance_until_completed(controller)
	assert_true(controller.completion_visible())
	assert_eq(controller.current_tick(), controller.total_ticks())
	var replay: SgPlayController.ActionResult = controller.grow()
	assert_true(replay.ok)
	assert_eq(calls[0], 2)
	assert_true(controller.is_playing())
	assert_false(controller.is_completed())
	assert_false(controller.completion_visible())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_not_null(controller.run_result())
	assert_eq(controller.run_result(), controller.validation().simulation)
	assert_eq(controller.run_result().to_dictionary(), first_run.to_dictionary())
	_advance_until_completed(controller)
	assert_eq(calls[0], 2)
	assert_true(controller.completion_visible())


func test_grow_pause_resume_preserves_tick_and_rejects_editing() -> void:
	var controller: SgPlayController = _controller()
	_solve_card_one(controller)
	var depth_before: int = controller.undo_depth()
	var board_before: BoardState = controller.board().copy()
	assert_true(controller.grow().ok)
	assert_true(controller.advance_playback_tick().ok)
	var tick_before: int = controller.current_tick()
	var event_count_before: int = controller.current_tick_events().size()
	var pause: SgPlayController.ActionResult = controller.grow()
	assert_true(pause.ok)
	assert_true(controller.is_paused())
	assert_false(controller.is_playing())
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_RESUME)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PAUSED)
	assert_false(controller.can_edit())
	assert_eq(controller.current_tick(), tick_before)
	assert_eq(controller.current_tick_events().size(), event_count_before)
	var blocked_advance: SgPlayController.ActionResult = controller.advance_playback_tick()
	assert_false(blocked_advance.ok)
	assert_eq(blocked_advance.code, SgPlayController.ResultCode.NOT_PLAYING)
	assert_eq(controller.current_tick(), tick_before)
	assert_eq(controller.current_tick_events().size(), event_count_before)
	assert_false(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	assert_true(controller.is_cell_selected(Vector2i(2, 1)))
	assert_false(controller.tap_cell(Vector2i(0, 0)).ok)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	assert_false(controller.rotate_selected_tile().ok)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	assert_false(controller.toggle_selected_valve().ok)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	assert_false(controller.can_rotate_selected())
	assert_false(controller.can_toggle_valve_selected())
	_assert_same_tiles(board_before, controller.board())
	assert_eq(controller.undo_depth(), depth_before)
	var resume: SgPlayController.ActionResult = controller.grow()
	assert_true(resume.ok)
	assert_true(controller.is_playing())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_PAUSE)
	assert_eq(controller.current_tick(), tick_before)
	assert_eq(controller.current_tick_events().size(), event_count_before)
	assert_false(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	assert_false(controller.tap_cell(Vector2i(0, 0)).ok)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	_assert_same_tiles(board_before, controller.board())
	_advance_until_completed(controller)
	assert_true(controller.completion_visible())


func test_stop_playback_returns_idle_and_clears_run_state() -> void:
	var controller: SgPlayController = _controller()
	_solve_card_one(controller)
	assert_true(controller.grow().ok)
	assert_true(controller.advance_playback_tick().ok)
	controller.stop_playback()
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_false(controller.is_playing())
	assert_false(controller.is_paused())
	assert_false(controller.is_completed())
	assert_null(controller.validation())
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_false(controller.completion_visible())
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW)
	# Stop is harmless when already idle and keeps board and history.
	controller.stop_playback()
	assert_true(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.undo_depth(), 1)
	# Stop after completion cancels completion visibility.
	assert_true(controller.grow().ok)
	_advance_until_completed(controller)
	assert_true(controller.completion_visible())
	controller.stop_playback()
	assert_false(controller.completion_visible())
	assert_null(controller.validation())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)


func _select_and_rotate(controller: SgPlayController, cell: Vector2i, steps: int) -> void:
	assert_true(controller.tap_cell(cell).ok)
	for _step: int in range(steps):
		assert_true(controller.rotate_selected_tile().ok)


func test_grow_failure_unmet_bloom_uses_gentle_keys_and_structured_failure() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.grow().ok)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_false(controller.completion_visible())
	assert_true(
		controller.validation().has_failure_code(CardValidator.FailureCode.BLOOM_TARGET_NOT_BLOOMED)
	)
	assert_false(
		controller.validation().has_failure_code(CardValidator.FailureCode.KEEP_CLOSED_BLOOMED)
	)
	assert_eq(controller.failure_keys().size(), 1)
	assert_eq(controller.failure_keys()[0], SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	var failures: Array[CardValidator.ValidationFailure] = controller.validation_failures()
	assert_eq(failures.size(), 1)
	assert_eq(failures[0].code, CardValidator.FailureCode.BLOOM_TARGET_NOT_BLOOMED)
	assert_eq(failures[0].fixture_id, "flower_bloom")
	assert_eq(failures[0].cell, Vector2i(3, 1))
	_advance_until_completed(controller)
	assert_false(controller.completion_visible())
	assert_false(controller.validation_passed())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW_AGAIN)
	assert_false(controller.run_result().get_flower_state("flower_bloom").bloomed)
	# Replay of a failing board validates fresh and can still complete without celebration.
	var replay: SgPlayController.ActionResult = controller.grow()
	assert_true(replay.ok)
	assert_true(controller.is_playing())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	_advance_until_completed(controller)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	assert_false(controller.completion_visible())


func test_grow_failure_keep_closed_bloom_uses_gentle_key() -> void:
	var controller: SgPlayController = _controller([FIXTURE_KEEP_CLOSED])
	assert_true(controller.select_tray_tile(Sg.TileType.SPLITTER).ok)
	assert_true(controller.tap_cell(Vector2i(1, 1)).ok)
	assert_true(controller.tap_cell(Vector2i(1, 1)).ok)
	assert_true(controller.rotate_selected_tile().ok)
	assert_true(controller.rotate_selected_tile().ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(2, 1)).ok)
	assert_true(controller.tap_cell(Vector2i(2, 1)).ok)
	assert_true(controller.rotate_selected_tile().ok)
	assert_true(controller.grow().ok)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_KEEP_CLOSED)
	assert_true(
		controller.validation().has_failure_code(CardValidator.FailureCode.KEEP_CLOSED_BLOOMED)
	)
	assert_true(controller.failure_keys().has(SgPlayController.KEY_STATUS_KEEP_CLOSED))
	var closed_failure: CardValidator.ValidationFailure = null
	for failure: CardValidator.ValidationFailure in controller.validation_failures():
		if failure.code == CardValidator.FailureCode.KEEP_CLOSED_BLOOMED:
			closed_failure = failure
	assert_not_null(closed_failure)
	if closed_failure != null:
		assert_eq(closed_failure.fixture_id, "flower_forbidden")
		assert_eq(closed_failure.cell, Vector2i(1, 2))
	_advance_until_completed(controller)
	assert_true(controller.is_completed())
	assert_false(controller.completion_visible())
	assert_false(controller.validation_passed())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_KEEP_CLOSED)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW_AGAIN)
	assert_true(controller.run_result().get_flower_state("flower_target").bloomed)
	assert_true(controller.run_result().get_flower_state("flower_forbidden").bloomed)


func test_grow_failure_max_tiles_excess_uses_gentle_key() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(2).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(0, 0)).ok)
	assert_true(controller.tap_cell(Vector2i(0, 1)).ok)
	assert_eq(controller.board().unlocked_tile_count(), 4)
	assert_true(controller.grow().ok)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_TOO_MANY_TILES)
	assert_true(
		controller.validation().has_failure_code(CardValidator.FailureCode.MAX_TILES_EXCEEDED)
	)
	assert_true(controller.failure_keys().has(SgPlayController.KEY_STATUS_TOO_MANY_TILES))
	assert_eq(controller.validation().unlocked_tile_count, 4)
	assert_eq(controller.validation().max_tiles, 3)
	assert_true(controller.validation().has_max_tiles)
	var first_failure: CardValidator.ValidationFailure = controller.validation_failures()[0]
	assert_eq(first_failure.code, CardValidator.FailureCode.MAX_TILES_EXCEEDED)
	_advance_until_completed(controller)
	assert_false(controller.completion_visible())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_TOO_MANY_TILES)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW_AGAIN)


func _solve_card_four(controller: SgPlayController) -> void:
	assert_true(controller.select_card(3).ok)
	_select_and_rotate(controller, Vector2i(1, 1), 1)
	_select_and_rotate(controller, Vector2i(2, 1), 1)
	_select_and_rotate(controller, Vector2i(3, 1), 2)
	_select_and_rotate(controller, Vector2i(3, 2), 3)


func test_grow_loop_card_plays_to_max_ticks_then_completes_and_next_wraps() -> void:
	var controller: SgPlayController = _controller()
	_solve_card_four(controller)
	assert_eq(controller.undo_depth(), 7)
	assert_true(controller.grow().ok)
	assert_not_null(controller.run_result())
	assert_eq(controller.run_result().stop_reason, SgSimulation.STOP_MAX_TICKS)
	assert_eq(controller.current_card().max_ticks, 12)
	assert_eq(controller.total_ticks(), 12)
	var previous_events: Array[SgSimulation.TraceEvent] = []
	var saw_new_events: bool = false
	for index: int in range(12):
		assert_true(controller.advance_playback_tick().ok)
		var events: Array[SgSimulation.TraceEvent] = controller.current_tick_events()
		assert_true(events.size() > 0)
		if index > 0 and events != previous_events:
			saw_new_events = true
		previous_events = events
	assert_true(saw_new_events)
	assert_true(controller.is_completed())
	assert_true(controller.completion_visible())
	assert_true(controller.validation_passed())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_COMPLETED)
	assert_eq(controller.current_tick(), 12)
	assert_true(controller.run_result().get_flower_state("flower_bloom").bloomed)
	# Next-card action wraps around through the same card switch.
	var next: SgPlayController.ActionResult = controller.next_card()
	assert_true(next.ok)
	assert_eq(controller.current_card_index(), 0)
	assert_eq(controller.current_card().id, "fixture_01_valve")
	assert_false(controller.completion_visible())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.validation())
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.has_selection())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)


func test_grow_zero_tick_run_completes_immediately() -> void:
	var calls: Array[int] = [0]
	var custom: CardValidator.ValidationResult = CardValidator.ValidationResult.new()
	custom.passed = true
	custom.simulation = SgSimulation.RunResult.new()
	custom.unlocked_tile_count = 0
	var controller: SgPlayController = _controller(
		[FIXTURE_BASIC],
		func(
			_card: SgCardDefinition.CardDefinition, _board: BoardState
		) -> CardValidator.ValidationResult:
			calls[0] += 1
			return custom
	)
	var grow: SgPlayController.ActionResult = controller.grow()
	assert_true(grow.ok)
	assert_eq(calls[0], 1)
	assert_true(controller.is_completed())
	assert_false(controller.is_playing())
	assert_false(controller.is_paused())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.validation(), custom)
	assert_eq(controller.run_result(), custom.simulation)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_COMPLETED)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_COMPLETED)
	assert_true(controller.completion_visible())
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW_AGAIN)
	var replay: SgPlayController.ActionResult = controller.grow()
	assert_true(replay.ok)
	assert_eq(calls[0], 2)
	assert_true(controller.is_completed())
	assert_eq(controller.current_tick(), 0)
	assert_true(controller.completion_visible())
	# A zero-tick failing result completes without a note and maps to the ready-gentle key.
	var failing: CardValidator.ValidationResult = CardValidator.ValidationResult.new()
	failing.passed = false
	failing.simulation = SgSimulation.RunResult.new()
	var fail_controller: SgPlayController = _controller(
		[FIXTURE_BASIC],
		func(
			_card: SgCardDefinition.CardDefinition, _board: BoardState
		) -> CardValidator.ValidationResult:
			return failing
	)
	assert_true(fail_controller.grow().ok)
	assert_true(fail_controller.is_completed())
	assert_eq(fail_controller.validation_key(), SgPlayController.KEY_STATUS_NOT_READY)
	assert_eq(fail_controller.status_key(), SgPlayController.KEY_STATUS_NOT_READY)
	assert_false(fail_controller.completion_visible())
	assert_eq(fail_controller.failure_keys().size(), 0)
	# Invalid custom validator output falls back to the real validator.
	var fallback: SgPlayController = _controller(
		[FIXTURE_BASIC],
		func(_card: SgCardDefinition.CardDefinition, _board: BoardState) -> Variant:
			return "not a result"
	)
	assert_true(fallback.grow().ok)
	assert_not_null(fallback.validation())
	assert_eq(fallback.validation_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)


func test_grow_empty_board_completes_failure_without_celebration() -> void:
	var controller: SgPlayController = _controller([FIXTURE_KEEP_CLOSED])
	assert_false(controller.board().has_tile(Vector2i(1, 1)))
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.total_ticks() >= 1)
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	assert_false(controller.board().get_tile_cells().size() > 0)
	_advance_until_completed(controller)
	assert_true(controller.is_completed())
	assert_false(controller.completion_visible())
	assert_false(controller.validation_passed())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_NEEDS_BLOOM)
	assert_false(controller.run_result().get_flower_state("flower_target").bloomed)


func test_repeated_identical_runs_are_deterministic() -> void:
	var first: SgPlayController = _controller()
	var second: SgPlayController = _controller()
	_solve_card_one(first)
	_solve_card_one(second)
	assert_true(first.grow().ok)
	assert_true(second.grow().ok)
	assert_eq(first.run_result().to_dictionary(), second.run_result().to_dictionary())
	assert_eq(first.total_ticks(), second.total_ticks())
	while first.is_playing() or second.is_playing():
		if first.is_playing():
			assert_true(first.advance_playback_tick().ok)
		if second.is_playing():
			assert_true(second.advance_playback_tick().ok)
		_assert_events_equal(first.current_tick_events(), second.current_tick_events())
	assert_eq(first.run_result().to_dictionary(), second.run_result().to_dictionary())
	var dict_events: Array[Dictionary] = []
	for event: SgSimulation.TraceEvent in first.current_tick_events():
		dict_events.append(event.to_dictionary())
	var replay: SgPlayController = _controller()
	_solve_card_one(replay)
	assert_true(replay.grow().ok)
	_advance_until_completed(replay)
	assert_eq(replay.run_result().to_dictionary(), first.run_result().to_dictionary())
	assert_true(replay.grow().ok)
	_advance_until_completed(replay)
	assert_eq(replay.run_result().to_dictionary(), first.run_result().to_dictionary())
	var replay_events: Array[Dictionary] = []
	for event: SgSimulation.TraceEvent in replay.current_tick_events():
		replay_events.append(event.to_dictionary())
	assert_eq(replay_events, dict_events)


func test_hint_opens_for_current_card_at_no_cost_and_pauses_playback() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.hint_available())
	assert_false(controller.hint_open())
	assert_eq(controller.hint_text_key(), controller.current_card().hint.text_key)
	assert_eq(controller.hint_icon(), controller.current_card().hint.icon)
	assert_eq(controller.hint_icon_label_key(), SgPlayController.KEY_HINT_ICON_LABEL)
	assert_eq(controller.hint_title_key(), SgPlayController.KEY_HINT_TITLE)
	var board_before: BoardState = controller.board().copy()
	assert_true(controller.toggle_hint().ok)
	assert_true(controller.hint_open())
	_assert_same_tiles(board_before, controller.board())
	assert_eq(controller.undo_depth(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_true(controller.toggle_hint().ok)
	assert_false(controller.hint_open())
	# Every card hint icon is a known token and the current text follows the card.
	for index: int in range(controller.card_count()):
		assert_true(controller.select_card(index).ok)
		var card: SgCardDefinition.CardDefinition = controller.current_card()
		assert_true(SgPlayController.KNOWN_HINT_ICONS.has(card.hint.icon))
		assert_eq(controller.hint_icon(), card.hint.icon)
		assert_eq(controller.hint_text_key(), card.hint.text_key)
	assert_true(controller.select_card(0).ok)
	# Card switch closes an open hint.
	assert_true(controller.toggle_hint().ok)
	assert_true(controller.next_card().ok)
	assert_false(controller.hint_open())
	assert_eq(controller.hint_text_key(), controller.current_card().hint.text_key)
	# Opening the hint during playback pauses without losing tick progress or board state.
	_solve_card_one(controller)
	assert_true(controller.grow().ok)
	assert_true(controller.advance_playback_tick().ok)
	var tick_before: int = controller.current_tick()
	var events_before: int = controller.current_tick_events().size()
	var depth_before: int = controller.undo_depth()
	var solved_board: BoardState = controller.board().copy()
	assert_true(controller.toggle_hint().ok)
	assert_true(controller.hint_open())
	assert_true(controller.is_paused())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PAUSED)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_RESUME)
	assert_eq(controller.current_tick(), tick_before)
	assert_eq(controller.current_tick_events().size(), events_before)
	assert_eq(controller.undo_depth(), depth_before)
	_assert_same_tiles(solved_board, controller.board())
	# Closing the hint keeps the pause and tick position; it never auto-resumes.
	assert_true(controller.toggle_hint().ok)
	assert_false(controller.hint_open())
	assert_true(controller.is_paused())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PAUSED)
	assert_eq(controller.current_tick(), tick_before)
	assert_eq(controller.current_tick_events().size(), events_before)
	assert_eq(controller.undo_depth(), depth_before)
	_assert_same_tiles(solved_board, controller.board())
	assert_false(controller.advance_playback_tick().ok)
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_eq(controller.current_tick(), tick_before)
	_advance_until_completed(controller)
	assert_true(controller.completion_visible())
	# Hint stays available after completion and does not hide the completion note.
	assert_true(controller.toggle_hint().ok)
	assert_true(controller.hint_open())
	assert_true(controller.is_completed())
	assert_true(controller.completion_visible())
	assert_true(controller.toggle_hint().ok)
	# No cards: hint is unavailable and toggling is gentle.
	var empty: SgPlayController = _controller([MISSING_CARD])
	assert_false(empty.hint_available())
	assert_eq(empty.hint_text_key(), "")
	assert_eq(empty.hint_icon(), SgPlayController.FALLBACK_HINT_ICON)
	var no_cards: SgPlayController.ActionResult = empty.toggle_hint()
	assert_false(no_cards.ok)
	assert_eq(no_cards.code, SgPlayController.ResultCode.NO_CARDS)


func test_hint_icon_unknown_token_falls_back_to_generic_token() -> void:
	var fixture_text: String = FileAccess.get_file_as_string(FIXTURE_BASIC)
	assert_true(fixture_text.contains('"hint.elbow"'))
	var custom_text: String = fixture_text.replace('"hint.elbow"', '"hint.mystery"')
	var temp_path: String = "user://sg_phase1_unknown_icon.json"
	var temp_file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	assert_not_null(temp_file)
	temp_file.store_string(custom_text)
	temp_file.close()
	var controller: SgPlayController = _controller([temp_path])
	assert_true(controller.has_valid_cards())
	assert_eq(controller.card_count(), 1)
	assert_eq(controller.current_card().hint.icon, "hint.mystery")
	assert_eq(controller.hint_icon(), SgPlayController.FALLBACK_HINT_ICON)
	assert_eq(controller.hint_icon(), "hint")
	assert_true(SgPlayController.KNOWN_HINT_ICONS.has(controller.hint_icon()))
	assert_eq(controller.hint_text_key(), controller.current_card().hint.text_key)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))


func test_accessibility_flags_default_off_and_toggle_purely() -> void:
	var controller: SgPlayController = _controller()
	assert_false(controller.reduced_motion())
	assert_false(controller.should_reduce_motion())
	assert_false(controller.signal_labels())
	assert_false(controller.should_show_signal_labels())
	controller.set_reduced_motion(true)
	assert_true(controller.reduced_motion())
	assert_true(controller.should_reduce_motion())
	assert_false(controller.signal_labels())
	controller.set_reduced_motion(false)
	assert_false(controller.reduced_motion())
	assert_false(controller.should_reduce_motion())
	assert_true(controller.toggle_reduced_motion())
	assert_true(controller.reduced_motion())
	assert_true(controller.should_reduce_motion())
	assert_false(controller.toggle_reduced_motion())
	assert_false(controller.reduced_motion())
	assert_false(controller.should_reduce_motion())
	controller.set_signal_labels(true)
	assert_true(controller.signal_labels())
	assert_true(controller.should_show_signal_labels())
	assert_false(controller.reduced_motion())
	controller.set_signal_labels(false)
	assert_false(controller.signal_labels())
	assert_false(controller.should_show_signal_labels())
	assert_true(controller.toggle_signal_labels())
	assert_true(controller.signal_labels())
	assert_true(controller.should_show_signal_labels())
	assert_false(controller.toggle_signal_labels())
	assert_false(controller.signal_labels())
	assert_false(controller.should_show_signal_labels())
	# Flags are presentation-only: no board, history, selection, or playback changes.
	var board_before: BoardState = controller.board().copy()
	controller.set_reduced_motion(true)
	controller.set_signal_labels(true)
	controller.toggle_reduced_motion()
	controller.toggle_signal_labels()
	_assert_same_tiles(board_before, controller.board())
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.has_selection())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	# Flags are in-memory only: a fresh controller starts from the defaults.
	var fresh: SgPlayController = _controller()
	assert_false(fresh.reduced_motion())
	assert_false(fresh.signal_labels())


func test_shortcut_mapping_and_dispatch_match_grow_undo_hint() -> void:
	var controller: SgPlayController = _controller()
	assert_eq(controller.map_shortcut(KEY_SPACE), SgPlayController.ShortcutAction.GROW)
	assert_eq(controller.map_shortcut(KEY_SPACE, true), SgPlayController.ShortcutAction.GROW)
	assert_eq(controller.map_shortcut(KEY_Z, true), SgPlayController.ShortcutAction.UNDO)
	assert_eq(controller.map_shortcut(KEY_Z), SgPlayController.ShortcutAction.NONE)
	assert_eq(controller.map_shortcut(KEY_Z, false, true), SgPlayController.ShortcutAction.NONE)
	assert_eq(controller.map_shortcut(KEY_Z, true, true), SgPlayController.ShortcutAction.NONE)
	assert_eq(controller.map_shortcut(KEY_H), SgPlayController.ShortcutAction.HINT)
	assert_eq(controller.map_shortcut(KEY_H, true), SgPlayController.ShortcutAction.NONE)
	assert_eq(controller.map_shortcut(KEY_H, false, true), SgPlayController.ShortcutAction.NONE)
	assert_eq(
		controller.map_shortcut(KEY_SPACE, false, false, true), SgPlayController.ShortcutAction.NONE
	)
	assert_eq(
		controller.map_shortcut(KEY_H, false, false, true), SgPlayController.ShortcutAction.NONE
	)
	assert_eq(controller.map_shortcut(KEY_X), SgPlayController.ShortcutAction.NONE)
	assert_eq(
		controller.map_shortcut(KEY_X, true, true, false), SgPlayController.ShortcutAction.NONE
	)
	var unknown_action: SgPlayController.ActionResult = controller.dispatch_shortcut_action(
		SgPlayController.ShortcutAction.NONE
	)
	assert_false(unknown_action.ok)
	assert_eq(unknown_action.code, SgPlayController.ResultCode.UNKNOWN_SHORTCUT)
	assert_eq(unknown_action.message_key, SgPlayController.KEY_RESULT_UNKNOWN_SHORTCUT)
	var unknown_shortcut: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_X)
	assert_false(unknown_shortcut.ok)
	assert_eq(unknown_shortcut.code, SgPlayController.ResultCode.UNKNOWN_SHORTCUT)
	assert_eq(unknown_shortcut.message_key, SgPlayController.KEY_RESULT_UNKNOWN_SHORTCUT)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	# Space mirrors Grow across idle, playing, and paused.
	_solve_card_one(controller)
	var space_start: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_SPACE)
	assert_true(space_start.ok)
	assert_true(controller.is_playing())
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_COMPLETED)
	var space_pause: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_SPACE)
	assert_true(space_pause.ok)
	assert_true(controller.is_paused())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PAUSED)
	var space_resume: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_SPACE)
	assert_true(space_resume.ok)
	assert_true(controller.is_playing())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_true(controller.advance_playback_tick().ok)
	# H opens the note and pauses; H again closes and stays paused.
	var h_open: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_H)
	assert_true(h_open.ok)
	assert_true(controller.hint_open())
	assert_true(controller.is_paused())
	var h_close: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_H)
	assert_true(h_close.ok)
	assert_false(controller.hint_open())
	assert_true(controller.is_paused())
	# Ctrl+Z stops playback and restores the previous layout.
	var undo_result: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_Z, true)
	assert_true(undo_result.ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.validation())
	assert_false(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.undo_depth(), 0)
	var undo_empty: SgPlayController.ActionResult = controller.dispatch_shortcut(KEY_Z, true)
	assert_false(undo_empty.ok)
	assert_eq(undo_empty.code, SgPlayController.ResultCode.UNDO_EMPTY)
	# Direct action dispatch reaches the same methods.
	var direct_grow: SgPlayController.ActionResult = controller.dispatch_shortcut_action(
		SgPlayController.ShortcutAction.GROW
	)
	assert_true(direct_grow.ok)
	assert_true(controller.is_playing())
	var direct_undo: SgPlayController.ActionResult = controller.dispatch_shortcut_action(
		SgPlayController.ShortcutAction.UNDO
	)
	assert_false(direct_undo.ok)
	assert_eq(direct_undo.code, SgPlayController.ResultCode.UNDO_EMPTY)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	var direct_hint: SgPlayController.ActionResult = controller.dispatch_shortcut_action(
		SgPlayController.ShortcutAction.HINT
	)
	assert_true(direct_hint.ok)
	assert_true(controller.hint_open())


func test_switching_to_sandbox_stops_playback_and_returning_keeps_state() -> void:
	var controller: SgPlayController = _controller()
	_solve_card_one(controller)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_cell_selected(Vector2i(2, 1)))
	assert_true(controller.grow().ok)
	assert_true(controller.advance_playback_tick().ok)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.is_sandbox_tab())
	assert_eq(controller.current_tab(), SgPlayController.Tab.SANDBOX)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.validation())
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW)
	assert_false(controller.completion_visible())
	assert_eq(controller.board(), controller.sandbox_board())
	assert_false(controller.board().has_tile(Vector2i(2, 1)))
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.can_undo())
	assert_false(controller.has_selection())
	assert_eq(controller.current_card_index(), 0)
	# Returning to Cards keeps the board, history, and selection with no auto playback.
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_false(controller.is_sandbox_tab())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.validation())
	assert_eq(controller.current_tick(), 0)
	assert_true(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_cell_selected(Vector2i(2, 1)))
	var not_started: SgPlayController.ActionResult = controller.advance_playback_tick()
	assert_false(not_started.ok)
	assert_eq(not_started.code, SgPlayController.ResultCode.NOT_PLAYING)
	# Paused playback is also stopped by moving to Sandbox.
	assert_true(controller.grow().ok)
	assert_true(controller.advance_playback_tick().ok)
	assert_true(controller.grow().ok)
	assert_true(controller.is_paused())
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	# A completed run is cleared by Sandbox and stays idle on return.
	assert_true(controller.grow().ok)
	_advance_until_completed(controller)
	assert_true(controller.completion_visible())
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_false(controller.completion_visible())
	assert_null(controller.validation())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_false(controller.completion_visible())
	assert_null(controller.validation())
	assert_true(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.undo_depth(), 1)
	# Selecting the same tab or an invalid tab is gentle and preserves state.
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	var invalid: SgPlayController.ActionResult = controller.select_tab(99)
	assert_false(invalid.ok)
	assert_eq(invalid.code, SgPlayController.ResultCode.INVALID_TAB)
	assert_eq(controller.current_tab(), SgPlayController.Tab.CARDS)
	assert_eq(controller.undo_depth(), 1)
	# Editing a completed run stops playback and clears completion before mutating.
	assert_true(controller.select_card(0).ok)
	_solve_card_one(controller)
	assert_true(controller.grow().ok)
	_advance_until_completed(controller)
	assert_true(controller.completion_visible())
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.COMPLETED)
	assert_true(controller.tap_cell(Vector2i(0, 0)).ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_false(controller.completion_visible())
	assert_null(controller.validation())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.undo_depth(), 2)


func test_palette_label_helpers_cover_all_tiles_and_channels() -> void:
	for tile_type: int in Sg.all_tile_types():
		var label_key: String = SgPlayController.tile_label_key(tile_type)
		assert_true(label_key.begins_with("SG_TILE_"))
	assert_eq(SgPlayController.tile_label_key(-1), "")
	assert_eq(SgPlayController.tile_label_key(999), "")
	assert_eq(
		SgPlayController.channel_label_key(Sg.CHANNEL_WATER), SgPlayController.KEY_CHANNEL_WATER
	)
	assert_eq(
		SgPlayController.channel_label_key(Sg.CHANNEL_LIGHT), SgPlayController.KEY_CHANNEL_LIGHT
	)
	assert_eq(SgPlayController.channel_label_key(Sg.CHANNEL_ALL), "")
	assert_eq(SgPlayController.channel_label_key(Sg.CHANNEL_NONE), "")
	assert_eq(SgPlayController.result_message_key(999), "")
	assert_eq(SgPlayController.failure_message_key(999), SgPlayController.KEY_STATUS_NOT_READY)


func _capture_sandbox_changed(controller: SgPlayController, emissions: Array) -> void:
	controller.sandbox_changed.connect(
		func(seed: String, layout: Dictionary) -> void:
			emissions.append({"seed": seed, "layout": layout.duplicate(true)})
	)


func _assert_tile_dict_shape(tiles: Array) -> void:
	for entry: Variant in tiles:
		assert_true(entry is Dictionary)
		var tile: Dictionary = entry
		assert_eq(tile.size(), 6)
		for field: String in ["x", "y", "type", "rotation", "valve_open", "filter_channel"]:
			assert_true(tile.has(field))


func test_sandbox_initial_blank_state_and_tab_switch_isolation() -> void:
	var controller: SgPlayController = _controller()
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_card(1).ok)
	assert_true(controller.tap_cell(Vector2i(3, 1)).ok)
	assert_true(controller.toggle_selected_valve().ok)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.board().get_tile(Vector2i(3, 1)).valve_open)
	# Before any Sandbox work the canonical Blank session is ready.
	assert_eq(controller.current_tab(), SgPlayController.Tab.CARDS)
	assert_eq(controller.sandbox_seed(), "blank")
	assert_eq(controller.sandbox_title_key(), "SG_SANDBOX_BLANK_TITLE")
	assert_eq(controller.sandbox_note_key(), "SG_SANDBOX_BLANK_NOTE")
	assert_eq(controller.sandbox_layout(), SgSandboxState.defaults())
	assert_not_null(controller.sandbox_board())
	assert_eq(controller.sandbox_board().get_tile_cells().size(), 0)
	assert_true(controller.board() != controller.sandbox_board())
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.is_sandbox_tab())
	assert_eq(controller.board(), controller.sandbox_board())
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.can_undo())
	assert_false(controller.has_selection())
	assert_eq(controller.selection_kind(), SgPlayController.SelectionKind.NONE)
	assert_eq(controller.selected_cell(), Vector2i(-1, -1))
	assert_eq(controller.selected_tray_tile(), Sg.NO_TILE_TYPE)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW)
	assert_true(controller.can_edit())
	assert_false(controller.is_playback_blocking_edits())
	assert_eq(controller.tray_tiles(), Sg.all_tile_types())
	assert_eq(controller.tray_tiles().size(), 8)
	assert_eq(controller.current_card_index(), 1)
	assert_not_null(controller.current_card())
	assert_eq(controller.card_count(), 4)
	assert_eq(emissions.size(), 0)
	var tabs: Array = []
	controller.tab_changed.connect(func(tab: int) -> void: tabs.append(tab))
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_eq(tabs.size(), 0)
	assert_eq(emissions.size(), 0)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_eq(tabs.size(), 1)
	assert_eq(tabs[0], SgPlayController.Tab.CARDS)
	assert_true(controller.board().get_tile(Vector2i(3, 1)).valve_open)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_cell_selected(Vector2i(3, 1)))
	assert_eq(controller.current_card_index(), 1)
	assert_eq(emissions.size(), 0)


func test_sandbox_works_without_loaded_cards() -> void:
	var controller: SgPlayController = ControllerScript.new([], Callable(), false)
	assert_eq(controller.card_count(), 0)
	assert_null(controller.current_card())
	assert_null(controller.board())
	assert_false(controller.can_edit())
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.is_sandbox_tab())
	assert_true(controller.can_edit())
	assert_null(controller.current_card())
	assert_eq(controller.tray_tiles(), Sg.all_tile_types())
	assert_true(controller.select_tray_tile(Sg.TileType.SPLITTER).ok)
	assert_true(controller.tap_cell(Vector2i(1, 1)).ok)
	assert_true(controller.board().has_tile(Vector2i(1, 1)))
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.advance_playback_tick().ok)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_false(controller.can_edit())
	var no_cards_tap: SgPlayController.ActionResult = controller.tap_cell(Vector2i(0, 0))
	assert_false(no_cards_tap.ok)
	assert_eq(no_cards_tap.code, SgPlayController.ResultCode.NO_CARDS)
	var no_cards_undo: SgPlayController.ActionResult = controller.undo()
	assert_false(no_cards_undo.ok)
	assert_eq(no_cards_undo.code, SgPlayController.ResultCode.NO_CARDS)
	var no_cards_tray: SgPlayController.ActionResult = controller.select_tray_tile(
		Sg.TileType.STRAIGHT
	)
	assert_false(no_cards_tray.ok)
	assert_eq(no_cards_tray.code, SgPlayController.ResultCode.NO_CARDS)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.is_sandbox_tab())
	assert_true(controller.board().has_tile(Vector2i(1, 1)))
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())


func test_sandbox_place_rotate_remove_undo_and_selection() -> void:
	var controller: SgPlayController = _controller()
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.ELBOW).ok)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.ELBOW))
	assert_eq(emissions.size(), 0)
	assert_true(controller.tap_cell(Vector2i(1, 4)).ok)
	assert_eq(emissions.size(), 1)
	assert_eq(emissions[0]["seed"], "blank")
	assert_eq(emissions[0]["layout"], controller.sandbox_layout())
	var layout: Dictionary = controller.sandbox_layout()
	assert_true(layout.has("seed") and layout.has("tiles"))
	assert_eq(layout["seed"], "blank")
	assert_eq(layout["tiles"].size(), 1)
	_assert_tile_dict_shape(layout["tiles"])
	assert_eq(
		layout["tiles"][0],
		{
			"x": 1,
			"y": 4,
			"type": "elbow",
			"rotation": 0,
			"valve_open": true,
			"filter_channel": "water",
		}
	)
	# Placing keeps a valid Sandbox tray selection and never selects the new cell.
	assert_true(controller.is_tray_tile_selected(Sg.TileType.ELBOW))
	assert_eq(controller.selected_cell(), Vector2i(-1, -1))
	assert_eq(controller.undo_depth(), 1)
	# Tapping an existing tile only selects it: no undo entry, no signal.
	assert_true(controller.tap_cell(Vector2i(1, 4)).ok)
	assert_true(controller.is_cell_selected(Vector2i(1, 4)))
	assert_eq(controller.selection_kind(), SgPlayController.SelectionKind.BOARD)
	assert_true(controller.can_rotate_selected())
	assert_true(controller.can_remove_selected())
	assert_false(controller.can_toggle_valve_selected())
	assert_false(controller.can_switch_filter_selected())
	assert_eq(controller.undo_depth(), 1)
	assert_eq(emissions.size(), 1)
	# Rotate keeps cell selection and emits exactly one canonical layout.
	assert_true(controller.rotate_selected_tile().ok)
	assert_eq(controller.sandbox_board().get_tile(Vector2i(1, 4)).rotation, 1)
	assert_eq(controller.sandbox_layout()["tiles"][0]["rotation"], 1)
	assert_true(controller.is_cell_selected(Vector2i(1, 4)))
	assert_eq(controller.undo_depth(), 2)
	assert_eq(emissions.size(), 2)
	assert_eq(emissions[1]["layout"], controller.sandbox_layout())
	# Failed edits are pure.
	var not_valve: SgPlayController.ActionResult = controller.toggle_selected_valve()
	assert_false(not_valve.ok)
	assert_eq(not_valve.code, SgPlayController.ResultCode.NOT_A_VALVE)
	var not_filter: SgPlayController.ActionResult = controller.switch_selected_filter()
	assert_false(not_filter.ok)
	assert_eq(not_filter.code, SgPlayController.ResultCode.NOT_A_FILTER)
	assert_eq(controller.undo_depth(), 2)
	assert_eq(emissions.size(), 2)
	# Undo restores the previous rotation and keeps the valid selection.
	assert_true(controller.undo().ok)
	assert_eq(controller.undo_depth(), 1)
	assert_eq(controller.sandbox_board().get_tile(Vector2i(1, 4)).rotation, 0)
	assert_true(controller.is_cell_selected(Vector2i(1, 4)))
	assert_eq(emissions.size(), 3)
	assert_eq(emissions[2]["layout"], controller.sandbox_layout())
	# Remove clears selection; undo restores the tile without restoring selection.
	assert_true(controller.remove_selected_tile().ok)
	assert_false(controller.board().has_tile(Vector2i(1, 4)))
	assert_false(controller.has_selection())
	assert_eq(controller.sandbox_layout(), SgSandboxState.defaults())
	assert_eq(controller.undo_depth(), 2)
	assert_eq(emissions.size(), 4)
	assert_true(controller.undo().ok)
	assert_true(controller.board().has_tile(Vector2i(1, 4)))
	assert_eq(controller.board().get_tile(Vector2i(1, 4)).rotation, 0)
	assert_false(controller.has_selection())
	assert_eq(emissions.size(), 5)
	assert_true(controller.undo().ok)
	assert_false(controller.board().has_tile(Vector2i(1, 4)))
	assert_false(controller.can_undo())
	assert_eq(emissions.size(), 6)
	var empty_undo: SgPlayController.ActionResult = controller.undo()
	assert_false(empty_undo.ok)
	assert_eq(empty_undo.code, SgPlayController.ResultCode.UNDO_EMPTY)
	assert_eq(emissions.size(), 6)


func test_sandbox_valve_and_filter_mutations_emit_and_undo() -> void:
	var controller: SgPlayController = _controller()
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.VALVE).ok)
	assert_true(controller.tap_cell(Vector2i(2, 4)).ok)
	assert_eq(emissions.size(), 1)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.tap_cell(Vector2i(2, 4)).ok)
	assert_true(controller.can_toggle_valve_selected())
	assert_false(controller.can_switch_filter_selected())
	assert_eq(controller.valve_action_label_key(), SgPlayController.KEY_ACTION_CLOSE_VALVE)
	assert_true(controller.toggle_selected_valve().ok)
	assert_false(controller.board().get_tile(Vector2i(2, 4)).valve_open)
	assert_eq(controller.sandbox_layout()["tiles"][0]["valve_open"], false)
	assert_eq(controller.valve_action_label_key(), SgPlayController.KEY_ACTION_OPEN_VALVE)
	assert_true(controller.is_cell_selected(Vector2i(2, 4)))
	assert_eq(controller.undo_depth(), 2)
	assert_eq(emissions.size(), 2)
	assert_true(controller.toggle_selected_valve().ok)
	assert_true(controller.board().get_tile(Vector2i(2, 4)).valve_open)
	assert_eq(controller.valve_action_label_key(), SgPlayController.KEY_ACTION_CLOSE_VALVE)
	assert_eq(controller.undo_depth(), 3)
	assert_eq(emissions.size(), 3)
	var not_filter: SgPlayController.ActionResult = controller.switch_selected_filter()
	assert_false(not_filter.ok)
	assert_eq(not_filter.code, SgPlayController.ResultCode.NOT_A_FILTER)
	assert_eq(controller.undo_depth(), 3)
	assert_eq(emissions.size(), 3)
	assert_true(controller.remove_selected_tile().ok)
	assert_false(controller.has_selection())
	assert_eq(controller.undo_depth(), 4)
	assert_eq(emissions.size(), 4)
	# Filter tile cycles its channel through water -> light -> water.
	assert_true(controller.select_tray_tile(Sg.TileType.FILTER).ok)
	assert_true(controller.tap_cell(Vector2i(2, 4)).ok)
	assert_eq(emissions.size(), 5)
	assert_true(controller.tap_cell(Vector2i(2, 4)).ok)
	assert_true(controller.can_switch_filter_selected())
	assert_false(controller.can_toggle_valve_selected())
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_WATER)
	assert_true(controller.switch_selected_filter().ok)
	assert_eq(controller.board().get_tile(Vector2i(2, 4)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_eq(controller.sandbox_layout()["tiles"][0]["filter_channel"], "light")
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_LIGHT)
	assert_true(controller.is_cell_selected(Vector2i(2, 4)))
	assert_eq(emissions.size(), 6)
	assert_eq(controller.undo_depth(), 6)
	assert_true(controller.switch_selected_filter().ok)
	assert_eq(controller.board().get_tile(Vector2i(2, 4)).filter_channel, Sg.CHANNEL_WATER)
	assert_eq(controller.filter_channel_label_key(), SgPlayController.KEY_CHANNEL_WATER)
	assert_eq(emissions.size(), 7)
	var not_valve: SgPlayController.ActionResult = controller.toggle_selected_valve()
	assert_false(not_valve.ok)
	assert_eq(not_valve.code, SgPlayController.ResultCode.NOT_A_VALVE)
	assert_eq(controller.undo_depth(), 7)
	assert_eq(emissions.size(), 7)
	assert_true(controller.undo().ok)
	assert_eq(controller.board().get_tile(Vector2i(2, 4)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_true(controller.is_cell_selected(Vector2i(2, 4)))
	assert_eq(controller.undo_depth(), 6)
	assert_eq(emissions.size(), 8)
	# Undo during Sandbox playback stops the run first, restores, and emits.
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.undo().ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.run_result())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.board().get_tile(Vector2i(2, 4)).filter_channel, Sg.CHANNEL_WATER)
	assert_eq(controller.undo_depth(), 5)
	assert_eq(emissions.size(), 9)


func test_sandbox_failed_actions_are_pure_and_undo_history_is_capped() -> void:
	var controller: SgPlayController = _controller()
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_false(controller.can_rotate_selected())
	assert_false(controller.can_remove_selected())
	assert_false(controller.can_toggle_valve_selected())
	assert_false(controller.can_switch_filter_selected())
	for result: SgPlayController.ActionResult in [
		controller.rotate_selected_tile(),
		controller.remove_selected_tile(),
		controller.toggle_selected_valve(),
		controller.switch_selected_filter(),
	]:
		assert_false(result.ok)
		assert_eq(result.code, SgPlayController.ResultCode.NO_CELL_SELECTION)
	var no_tray: SgPlayController.ActionResult = controller.tap_cell(Vector2i(1, 1))
	assert_false(no_tray.ok)
	assert_eq(no_tray.code, SgPlayController.ResultCode.NO_TRAY_SELECTION)
	var out_of_bounds: SgPlayController.ActionResult = controller.tap_cell(Vector2i(99, 99))
	assert_false(out_of_bounds.ok)
	assert_eq(out_of_bounds.code, SgPlayController.ResultCode.OUT_OF_BOUNDS)
	var fixture_cell: SgPlayController.ActionResult = controller.tap_cell(Vector2i(0, 3))
	assert_false(fixture_cell.ok)
	assert_eq(fixture_cell.code, SgPlayController.ResultCode.FIXTURE_CELL)
	var invalid_tile: SgPlayController.ActionResult = controller.select_tray_tile(999)
	assert_false(invalid_tile.ok)
	assert_eq(invalid_tile.code, SgPlayController.ResultCode.INVALID_TILE)
	assert_eq(emissions.size(), 0)
	assert_eq(controller.undo_depth(), 0)
	# Blocked cells reject placement on seeded boards without changing state.
	assert_true(controller.set_sandbox_seed("quiet_corner").ok)
	assert_eq(emissions.size(), 1)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	var blocked: SgPlayController.ActionResult = controller.tap_cell(Vector2i(2, 3))
	assert_false(blocked.ok)
	assert_eq(blocked.code, SgPlayController.ResultCode.BLOCKED_CELL)
	assert_eq(emissions.size(), 1)
	assert_eq(controller.undo_depth(), 0)
	# Non-valve and non-filter selection failures stay pure.
	assert_true(controller.tap_cell(Vector2i(0, 2)).ok)
	assert_true(controller.tap_cell(Vector2i(1, 4)).ok)
	assert_true(controller.is_cell_selected(Vector2i(1, 4)))
	var emissions_before: int = emissions.size()
	var depth_before: int = controller.undo_depth()
	var toggle_fail: SgPlayController.ActionResult = controller.toggle_selected_valve()
	assert_false(toggle_fail.ok)
	assert_eq(toggle_fail.code, SgPlayController.ResultCode.NOT_A_VALVE)
	var filter_fail: SgPlayController.ActionResult = controller.switch_selected_filter()
	assert_false(filter_fail.ok)
	assert_eq(filter_fail.code, SgPlayController.ResultCode.NOT_A_FILTER)
	assert_eq(emissions.size(), emissions_before)
	assert_eq(controller.undo_depth(), depth_before)
	# Reset to Blank and verify the undo history keeps only the latest 12 states.
	assert_true(controller.set_sandbox_seed("blank").ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(1, 3)).ok)
	assert_true(controller.tap_cell(Vector2i(1, 3)).ok)
	assert_false(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	for _step: int in range(15):
		assert_true(controller.rotate_selected_tile().ok)
	assert_eq(controller.undo_depth(), SgPlayController.UNDO_HISTORY_LIMIT)
	assert_eq(SgPlayController.UNDO_HISTORY_LIMIT, 12)
	assert_eq(controller.board().get_tile(Vector2i(1, 3)).rotation, 15 % 4)
	for _step: int in range(SgPlayController.UNDO_HISTORY_LIMIT):
		assert_true(controller.undo().ok)
	assert_false(controller.can_undo())
	assert_eq(controller.undo_depth(), 0)
	assert_true(controller.board().has_tile(Vector2i(1, 3)))
	assert_eq(controller.board().get_tile(Vector2i(1, 3)).rotation, 15 % 4)
	var capped_undo: SgPlayController.ActionResult = controller.undo()
	assert_false(capped_undo.ok)
	assert_eq(capped_undo.code, SgPlayController.ResultCode.UNDO_EMPTY)


func test_sandbox_clear_removes_all_tiles_keeps_fixtures_and_is_undoable() -> void:
	var controller: SgPlayController = _controller()
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	var empty_clear: SgPlayController.ActionResult = controller.clear_sandbox()
	assert_true(empty_clear.ok)
	assert_eq(empty_clear.code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(empty_clear.message_key, SgPlayController.KEY_RESULT_CLEAR_UNCHANGED)
	assert_eq(
		empty_clear.message_key,
		SgPlayController.result_message_key(SgPlayController.ResultCode.CLEAR_UNCHANGED)
	)
	assert_eq(emissions.size(), 0)
	assert_eq(controller.undo_depth(), 0)
	assert_true(controller.set_sandbox_seed("two_brooks").ok)
	assert_eq(emissions.size(), 1)
	assert_eq(controller.board().get_tile_cells().size(), 6)
	assert_eq(controller.board().get_blocked_cells().size(), 4)
	assert_true(controller.select_tray_tile(Sg.TileType.ELBOW).ok)
	assert_true(controller.tap_cell(Vector2i(1, 1)).ok)
	assert_eq(controller.sandbox_layout()["tiles"].size(), 7)
	assert_eq(controller.undo_depth(), 1)
	var before_clear_layout: Dictionary = controller.sandbox_layout()
	# Clear stops a running playback and pushes the pre-clear board onto undo.
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.advance_playback_tick().ok)
	assert_eq(controller.current_tick(), 1)
	var emissions_before: int = emissions.size()
	var cleared: SgPlayController.ActionResult = controller.clear_sandbox()
	assert_true(cleared.ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.undo_depth(), 2)
	assert_eq(emissions.size(), emissions_before + 1)
	assert_eq(emissions[emissions_before]["seed"], "two_brooks")
	assert_eq(emissions[emissions_before]["layout"], {"seed": "two_brooks", "tiles": []})
	assert_eq(controller.sandbox_layout(), {"seed": "two_brooks", "tiles": []})
	assert_eq(controller.board().get_tile_cells().size(), 0)
	assert_eq(controller.board().get_blocked_cells().size(), 4)
	assert_eq(controller.board().get_sources().size(), 2)
	assert_eq(controller.board().get_flowers().size(), 3)
	assert_false(controller.has_selection())
	# Clearing an already empty Sandbox is a gentle, clear-specific no-op.
	var clear_again: SgPlayController.ActionResult = controller.clear_sandbox()
	assert_true(clear_again.ok)
	assert_eq(clear_again.code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(clear_again.message_key, SgPlayController.KEY_RESULT_CLEAR_UNCHANGED)
	assert_ne(clear_again.message_key, SgPlayController.KEY_RESULT_RESET_UNCHANGED)
	assert_eq(controller.undo_depth(), 2)
	assert_eq(emissions.size(), emissions_before + 1)
	# Undo restores the pre-clear layout including starter and placed tiles.
	assert_true(controller.undo().ok)
	assert_eq(controller.undo_depth(), 1)
	assert_eq(controller.sandbox_layout(), before_clear_layout)
	assert_eq(controller.board().get_tile_cells().size(), 7)
	assert_eq(emissions.size(), emissions_before + 2)
	assert_eq(emissions[emissions_before + 1]["layout"], before_clear_layout)
	assert_true(controller.undo().ok)
	assert_eq(controller.sandbox_layout(), SgSandboxState.default_for_seed("two_brooks"))
	assert_eq(controller.board().get_tile_cells().size(), 6)
	assert_false(controller.can_undo())
	# Clear works without switching tabs and leaves Cards state untouched.
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	var cards_before: Array[Vector2i] = controller.board().get_tile_cells()
	var emissions_before_cards_clear: int = emissions.size()
	assert_true(controller.clear_sandbox().ok)
	assert_eq(controller.current_tab(), SgPlayController.Tab.CARDS)
	assert_eq(controller.sandbox_layout(), {"seed": "two_brooks", "tiles": []})
	assert_eq(controller.board().get_tile_cells(), cards_before)
	assert_eq(emissions.size(), emissions_before_cards_clear + 1)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_eq(controller.undo_depth(), 1)
	assert_eq(controller.board().get_tile_cells().size(), 0)


func test_sandbox_empty_clear_stops_active_and_paused_playback_gently() -> void:
	var controller: SgPlayController = _controller()
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.board().get_tile_cells().is_empty())
	# Active playback on the empty Blank Seed stops without undo or board emissions.
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.advance_playback_tick().ok)
	var active_clear: SgPlayController.ActionResult = controller.clear_sandbox()
	assert_true(active_clear.ok)
	assert_eq(active_clear.code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(active_clear.message_key, SgPlayController.KEY_RESULT_CLEAR_UNCHANGED)
	assert_eq(
		active_clear.message_key,
		SgPlayController.result_message_key(SgPlayController.ResultCode.CLEAR_UNCHANGED)
	)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_false(controller.is_playing())
	assert_false(controller.is_paused())
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.undo_depth(), 0)
	assert_eq(emissions.size(), 0)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	# Paused playback also returns to idle gently.
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.grow().ok)
	assert_true(controller.is_paused())
	var paused_clear: SgPlayController.ActionResult = controller.clear_sandbox()
	assert_true(paused_clear.ok)
	assert_eq(paused_clear.code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(paused_clear.message_key, SgPlayController.KEY_RESULT_CLEAR_UNCHANGED)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_false(controller.is_paused())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.undo_depth(), 0)
	assert_eq(emissions.size(), 0)


func test_last_result_routes_per_tab_without_stale_cross_tab_leakage() -> void:
	var controller: SgPlayController = _controller([FIXTURE_BASIC])
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	var cards_fixture: SgPlayController.ActionResult = controller.tap_cell(Vector2i(0, 0))
	assert_false(cards_fixture.ok)
	assert_eq(cards_fixture.code, SgPlayController.ResultCode.FIXTURE_CELL)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.FIXTURE_CELL)
	# Entering Sandbox starts from a clean Sandbox result, not the Cards rejection.
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.last_result().ok)
	assert_eq(controller.last_result().message_key, "")
	# Sandbox no-op records gentle Sandbox feedback.
	var sandbox_empty_clear: SgPlayController.ActionResult = controller.clear_sandbox()
	assert_true(sandbox_empty_clear.ok)
	assert_eq(sandbox_empty_clear.code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.CLEAR_UNCHANGED)
	assert_eq(
		controller.last_result().message_key,
		SgPlayController.result_message_key(SgPlayController.ResultCode.CLEAR_UNCHANGED)
	)
	assert_ne(
		controller.last_result().message_key,
		SgPlayController.result_message_key(SgPlayController.ResultCode.RESET_UNCHANGED)
	)
	# Returning to Cards does not expose Sandbox feedback.
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_true(controller.last_result().ok)
	assert_eq(controller.last_result().message_key, "")
	# A Sandbox rejection is isolated from Cards results on the next tab switch.
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	var sandbox_no_tray: SgPlayController.ActionResult = controller.tap_cell(Vector2i(0, 0))
	assert_false(sandbox_no_tray.ok)
	assert_eq(sandbox_no_tray.code, SgPlayController.ResultCode.NO_TRAY_SELECTION)
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.NO_TRAY_SELECTION)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_true(controller.last_result().ok)
	assert_eq(controller.last_result().message_key, "")


func test_hint_api_is_unavailable_and_gentle_in_sandbox() -> void:
	var controller: SgPlayController = _controller([FIXTURE_BASIC])
	assert_true(controller.hint_available())
	# Switching Cards -> Sandbox clears an open hint centrally in the controller.
	assert_true(controller.toggle_hint().ok)
	assert_true(controller.hint_open())
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_false(controller.hint_open())
	assert_true(controller.has_valid_cards())
	assert_false(controller.hint_available())
	var sandbox_hint: SgPlayController.ActionResult = controller.toggle_hint()
	assert_false(sandbox_hint.ok)
	assert_eq(sandbox_hint.code, SgPlayController.ResultCode.INVALID_TAB)
	assert_eq(sandbox_hint.message_key, SgPlayController.KEY_RESULT_INVALID_TAB)
	assert_false(controller.hint_open())
	assert_eq(controller.last_result().code, SgPlayController.ResultCode.INVALID_TAB)
	# Returning to Cards does not resurrect the hint; reopening then switching clears again.
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_false(controller.hint_open())
	assert_true(controller.hint_available())
	assert_true(controller.toggle_hint().ok)
	assert_true(controller.hint_open())
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_false(controller.hint_open())
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_false(controller.hint_open())
	assert_true(controller.toggle_hint().ok)
	assert_true(controller.hint_open())


func test_sandbox_seed_switching_wraps_and_resets_session() -> void:
	var controller: SgPlayController = _controller()
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(1, 1)).ok)
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.has_selection())
	assert_eq(emissions.size(), 1)
	var emissions_before: int = emissions.size()
	assert_true(controller.next_sandbox_seed().ok)
	assert_eq(controller.sandbox_seed(), "two_brooks")
	assert_eq(controller.current_tab(), SgPlayController.Tab.SANDBOX)
	assert_eq(controller.sandbox_layout(), SgSandboxState.default_for_seed("two_brooks"))
	assert_eq(controller.sandbox_title_key(), "SG_SANDBOX_TWO_BROOKS_TITLE")
	assert_eq(controller.sandbox_note_key(), "SG_SANDBOX_TWO_BROOKS_NOTE")
	assert_false(controller.has_selection())
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.can_undo())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(emissions.size(), emissions_before + 1)
	assert_eq(emissions[emissions_before]["seed"], "two_brooks")
	assert_eq(emissions[emissions_before]["layout"], controller.sandbox_layout())
	assert_true(controller.next_sandbox_seed().ok)
	assert_eq(controller.sandbox_seed(), "quiet_corner")
	assert_eq(controller.sandbox_layout(), SgSandboxState.default_for_seed("quiet_corner"))
	assert_true(controller.next_sandbox_seed().ok)
	assert_eq(controller.sandbox_seed(), "crossroads")
	assert_eq(controller.sandbox_layout(), SgSandboxState.default_for_seed("crossroads"))
	assert_true(controller.next_sandbox_seed().ok)
	assert_eq(controller.sandbox_seed(), "blank")
	assert_eq(controller.sandbox_layout(), SgSandboxState.defaults())
	assert_true(controller.previous_sandbox_seed().ok)
	assert_eq(controller.sandbox_seed(), "crossroads")
	assert_true(controller.previous_sandbox_seed().ok)
	assert_eq(controller.sandbox_seed(), "quiet_corner")
	for seed_name: String in SgSandboxPresets.ids():
		assert_true(controller.set_sandbox_seed(seed_name).ok)
		var preset: Dictionary = SgSandboxPresets.get_preset(seed_name)
		assert_eq(controller.sandbox_seed(), seed_name)
		assert_eq(controller.sandbox_title_key(), preset["title_key"])
		assert_eq(controller.sandbox_note_key(), preset["note_key"])
		assert_true(controller.sandbox_title_key().begins_with("SG_SANDBOX_"))
		assert_true(controller.sandbox_note_key().begins_with("SG_SANDBOX_"))
		assert_eq(controller.sandbox_layout(), SgSandboxState.default_for_seed(seed_name))
		assert_eq(controller.undo_depth(), 0)
		assert_false(controller.has_selection())
	# Unknown or padded whitespace seeds resolve to Blank through the presets.
	assert_true(controller.set_sandbox_seed("not_a_seed").ok)
	assert_eq(controller.sandbox_seed(), "blank")
	assert_eq(controller.sandbox_layout(), SgSandboxState.defaults())
	assert_eq(controller.sandbox_title_key(), "SG_SANDBOX_BLANK_TITLE")
	assert_eq(controller.sandbox_note_key(), "SG_SANDBOX_BLANK_NOTE")
	assert_true(controller.set_sandbox_seed("  two_brooks  ").ok)
	assert_eq(controller.sandbox_seed(), "two_brooks")


func test_sandbox_load_layout_normalizes_canonical_data_without_switching_tabs() -> void:
	var controller: SgPlayController = _controller()
	assert_true(controller.select_card(1).ok)
	assert_true(controller.tap_cell(Vector2i(3, 1)).ok)
	assert_true(controller.toggle_selected_valve().ok)
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	var raw_tiles: Array = [
		{"x": 4, "y": 4, "type": "filter", "rotation": 1, "filter_channel": "light"},
		{"x": 2, "y": 2, "type": "valve", "rotation": 2, "valve_open": false},
		{"x": 2, "y": 2, "type": "elbow", "rotation": 0},
		{"x": 3, "y": 3, "type": "bridge"},
		{"x": 0, "y": 0, "type": "straight"},
		{"x": 0, "y": 3, "type": "straight"},
		{"x": 9, "y": 9, "type": "straight"},
		{"x": 5, "y": 5, "type": "straight"},
		{"x": 3, "y": 1, "type": "straight", "rotation": 7},
		{"x": 1, "y": 4, "type": "gate", "rotation": 3},
		"junk",
	]
	var expected_layout: Dictionary = {
		"seed": "crossroads",
		"tiles":
		[
			{
				"x": 2,
				"y": 2,
				"type": "valve",
				"rotation": 2,
				"valve_open": false,
				"filter_channel": "water",
			},
			{
				"x": 3,
				"y": 3,
				"type": "bridge",
				"rotation": 0,
				"valve_open": true,
				"filter_channel": "water",
			},
			{
				"x": 1,
				"y": 4,
				"type": "gate",
				"rotation": 3,
				"valve_open": true,
				"filter_channel": "water",
			},
			{
				"x": 4,
				"y": 4,
				"type": "filter",
				"rotation": 1,
				"valve_open": true,
				"filter_channel": "light",
			},
		],
	}
	var loaded: SgPlayController.ActionResult = controller.load_sandbox_layout(
		"crossroads", raw_tiles
	)
	assert_true(loaded.ok)
	assert_eq(emissions.size(), 1)
	assert_eq(emissions[0]["seed"], "crossroads")
	assert_eq(emissions[0]["layout"], expected_layout)
	assert_eq(controller.sandbox_seed(), "crossroads")
	assert_eq(controller.sandbox_layout(), expected_layout)
	assert_eq(controller.current_tab(), SgPlayController.Tab.CARDS)
	assert_true(controller.board().get_tile(Vector2i(3, 1)).valve_open)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_cell_selected(Vector2i(3, 1)))
	assert_eq(controller.current_card_index(), 1)
	var sandbox_board: BoardState = controller.sandbox_board()
	assert_eq(
		sandbox_board.get_tile_cells(),
		[Vector2i(2, 2), Vector2i(3, 3), Vector2i(1, 4), Vector2i(4, 4)]
	)
	assert_eq(sandbox_board.get_blocked_cells().size(), 4)
	assert_eq(sandbox_board.get_sources().size(), 2)
	assert_eq(sandbox_board.get_flowers().size(), 4)
	assert_false(sandbox_board.get_tile(Vector2i(2, 2)).valve_open)
	assert_eq(sandbox_board.get_tile(Vector2i(2, 2)).tile_type, Sg.TileType.VALVE)
	assert_eq(sandbox_board.get_tile(Vector2i(2, 2)).rotation, 2)
	assert_eq(sandbox_board.get_tile(Vector2i(4, 4)).filter_channel, Sg.CHANNEL_LIGHT)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_eq(controller.sandbox_seed(), "crossroads")
	assert_eq(controller.board(), sandbox_board)
	assert_eq(controller.sandbox_layout(), expected_layout)
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.has_selection())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	# Loading while Sandbox playback is active resets undo, selection, and playback.
	assert_true(controller.select_tray_tile(Sg.TileType.DELAY).ok)
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.advance_playback_tick().ok)
	var emissions_before: int = emissions.size()
	assert_true(controller.load_sandbox_layout("quiet_corner", []).ok)
	assert_eq(controller.sandbox_seed(), "quiet_corner")
	assert_eq(controller.sandbox_layout(), {"seed": "quiet_corner", "tiles": []})
	assert_eq(
		controller.sandbox_title_key(), SgSandboxPresets.get_preset("quiet_corner")["title_key"]
	)
	assert_eq(controller.sandbox_board().get_tile_cells().size(), 0)
	assert_eq(controller.sandbox_board().get_blocked_cells().size(), 4)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.run_result())
	assert_eq(controller.undo_depth(), 0)
	assert_false(controller.has_selection())
	assert_eq(controller.current_tab(), SgPlayController.Tab.SANDBOX)
	assert_eq(emissions.size(), emissions_before + 1)
	assert_eq(emissions[emissions_before]["seed"], "quiet_corner")
	assert_eq(emissions[emissions_before]["layout"], {"seed": "quiet_corner", "tiles": []})
	# Unknown seeds fall back to canonical Blank ignoring supplied tiles.
	assert_true(
		(
			controller
			. load_sandbox_layout("mystery", [{"x": 1, "y": 3, "type": "straight", "rotation": 1}])
			. ok
		)
	)
	assert_eq(controller.sandbox_seed(), "blank")
	assert_eq(controller.sandbox_layout(), SgSandboxState.defaults())
	assert_eq(controller.sandbox_board().get_tile_cells().size(), 0)


func test_sandbox_playback_runs_deterministic_ticks_and_settles() -> void:
	var validator_calls: Array[int] = [0]
	var card_completions: Array = []
	var controller: SgPlayController = _controller(
		[FIXTURE_BASIC],
		func(
			card: SgCardDefinition.CardDefinition, board: BoardState
		) -> CardValidator.ValidationResult:
			validator_calls[0] += 1
			return CardValidator.validate(card, board)
	)
	controller.card_completed.connect(
		func(_card_id: String, _postcard_id: String) -> void: card_completions.append(true)
	)
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(
		(
			controller
			. load_sandbox_layout(
				"blank",
				[
					{"x": 1, "y": 3, "type": "straight", "rotation": 1},
					{"x": 2, "y": 3, "type": "straight", "rotation": 1},
					{"x": 3, "y": 3, "type": "elbow", "rotation": 1},
				]
			)
			. ok
		)
	)
	var emissions_before: int = emissions.size()
	var expected: SgSimulation.RunResult = SgSimulation.run(
		controller.sandbox_board().copy(), SgPlayController.SANDBOX_TICK_CAP
	)
	assert_eq(SgPlayController.SANDBOX_TICK_CAP, 64)
	assert_true(expected.ticks.size() >= 2)
	assert_true(expected.ticks.size() <= SgPlayController.SANDBOX_TICK_CAP)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW)
	var started: SgPlayController.ActionResult = controller.grow()
	assert_true(started.ok)
	assert_true(controller.is_playing())
	assert_false(controller.is_paused())
	assert_false(controller.is_completed())
	assert_false(controller.can_edit())
	assert_true(controller.is_playback_blocking_edits())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.PLAYING)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_PAUSE)
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), expected.ticks.size())
	assert_eq(controller.current_tick_events().size(), 0)
	assert_null(controller.validation())
	assert_false(controller.validation_passed())
	assert_eq(controller.validation_failures().size(), 0)
	assert_eq(controller.failure_keys().size(), 0)
	assert_false(controller.completion_visible())
	assert_not_null(controller.run_result())
	assert_eq(controller.run_result().ticks_run, expected.ticks_run)
	assert_eq(controller.run_result().stop_reason, expected.stop_reason)
	assert_eq(controller.run_result().ticks.size(), expected.ticks.size())
	assert_eq(controller.undo_depth(), 0)
	assert_eq(validator_calls[0], 0)
	assert_eq(card_completions.size(), 0)
	assert_eq(emissions.size(), emissions_before)
	# Blocked editing actions while Playing leave state and history untouched.
	var tray_blocked: SgPlayController.ActionResult = controller.select_tray_tile(Sg.TileType.ELBOW)
	assert_false(tray_blocked.ok)
	assert_eq(tray_blocked.code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	var tap_blocked: SgPlayController.ActionResult = controller.tap_cell(Vector2i(1, 4))
	assert_false(tap_blocked.ok)
	assert_eq(tap_blocked.code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	var rotate_blocked: SgPlayController.ActionResult = controller.rotate_selected_tile()
	assert_false(rotate_blocked.ok)
	assert_eq(rotate_blocked.code, SgPlayController.ResultCode.PLAYBACK_ACTIVE)
	# First tick consumes the first trace and its events.
	var first_trace: SgSimulation.TickTrace = expected.ticks[0]
	assert_true(controller.advance_playback_tick().ok)
	assert_eq(controller.current_tick(), 1)
	_assert_events_equal(controller.current_tick_events(), first_trace.events)
	assert_true(controller.current_tick_events().size() > 0)
	assert_eq(validator_calls[0], 0)
	# Grow pauses and resumes Sandbox playback without touching layout or undo.
	assert_true(controller.grow().ok)
	assert_true(controller.is_paused())
	assert_false(controller.is_playing())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PAUSED)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_PAUSED)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_RESUME)
	assert_false(controller.can_edit())
	var paused_tick: SgPlayController.ActionResult = controller.advance_playback_tick()
	assert_false(paused_tick.ok)
	assert_eq(paused_tick.code, SgPlayController.ResultCode.NOT_PLAYING)
	assert_eq(controller.current_tick(), 1)
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_PAUSE)
	assert_eq(controller.current_tick(), 1)
	# Advancing one tick at a time matches the deterministic simulation trace.
	var emissions_still: int = emissions.size()
	var advance_guard: int = 0
	while controller.is_playing() and advance_guard < 200:
		var tick_before: int = controller.current_tick()
		assert_true(controller.advance_playback_tick().ok)
		assert_eq(controller.current_tick(), tick_before + 1)
		var trace: SgSimulation.TickTrace = expected.ticks[tick_before]
		_assert_events_equal(controller.current_tick_events(), trace.events)
		advance_guard += 1
	assert_eq(advance_guard, expected.ticks.size() - 1)
	assert_true(controller.is_completed())
	assert_eq(controller.current_tick(), expected.ticks.size())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_SANDBOX_SETTLED)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_SANDBOX_SETTLED)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW_AGAIN)
	assert_false(controller.completion_visible())
	assert_null(controller.validation())
	assert_false(controller.validation_passed())
	assert_eq(controller.validation_failures().size(), 0)
	assert_eq(controller.failure_keys().size(), 0)
	assert_eq(controller.run_result().ticks_run, expected.ticks_run)
	assert_eq(controller.run_result().all_events().size(), expected.all_events().size())
	assert_eq(validator_calls[0], 0)
	assert_eq(card_completions.size(), 0)
	assert_eq(emissions.size(), emissions_still)
	var after_completed_tick: SgPlayController.ActionResult = controller.advance_playback_tick()
	assert_false(after_completed_tick.ok)
	assert_eq(after_completed_tick.code, SgPlayController.ResultCode.NOT_PLAYING)
	# Grow again starts a fresh deterministic run; a completed-run edit stops playback.
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_PLAYING)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_PLAYING)
	while controller.is_playing():
		assert_true(controller.advance_playback_tick().ok)
	assert_true(controller.is_completed())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_SANDBOX_SETTLED)
	assert_true(controller.select_tray_tile(Sg.TileType.ELBOW).ok)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.ELBOW))
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.COMPLETED)
	assert_true(controller.tap_cell(Vector2i(1, 4)).ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.grow_action_label_key(), SgPlayController.KEY_ACTION_GROW)
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.board().has_tile(Vector2i(1, 4)))
	assert_eq(emissions.size(), emissions_still + 1)
	assert_eq(validator_calls[0], 0)
	assert_eq(card_completions.size(), 0)


func test_sandbox_tab_switches_preserve_independent_state_and_stop_playback() -> void:
	var controller: SgPlayController = _controller()
	var card_completions: Array = []
	controller.card_completed.connect(
		func(_card_id: String, _postcard_id: String) -> void: card_completions.append(true)
	)
	var emissions: Array = []
	_capture_sandbox_changed(controller, emissions)
	# Cards: solved board with undo history, selection, and a running playback.
	assert_true(controller.select_card(0).ok)
	_solve_card_one(controller)
	assert_true(controller.undo_depth() == 1)
	assert_true(controller.is_cell_selected(Vector2i(2, 1)))
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_eq(card_completions.size(), 0)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.is_sandbox_tab())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_null(controller.validation())
	assert_null(controller.run_result())
	assert_false(controller.completion_visible())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.total_ticks(), 0)
	assert_eq(controller.current_tick_events().size(), 0)
	assert_eq(controller.current_card_index(), 0)
	assert_not_null(controller.current_card())
	# Sandbox: seeded layout, edit history, selection, and active playback.
	assert_true(controller.set_sandbox_seed("quiet_corner").ok)
	assert_eq(emissions.size(), 1)
	assert_true(controller.select_tray_tile(Sg.TileType.ELBOW).ok)
	assert_true(controller.tap_cell(Vector2i(0, 1)).ok)
	assert_eq(emissions.size(), 2)
	assert_true(controller.tap_cell(Vector2i(0, 1)).ok)
	assert_true(controller.is_cell_selected(Vector2i(0, 1)))
	assert_true(controller.rotate_selected_tile().ok)
	assert_eq(emissions.size(), 3)
	assert_true(controller.undo_depth() == 2)
	var sandbox_layout_before: Dictionary = controller.sandbox_layout()
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	assert_true(controller.advance_playback_tick().ok)
	assert_eq(controller.current_tick(), 1)
	assert_eq(card_completions.size(), 0)
	# Returning to Cards stops Sandbox playback and keeps both sessions intact.
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_false(controller.is_sandbox_tab())
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_null(controller.validation())
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_true(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.undo_depth(), 1)
	assert_true(controller.is_cell_selected(Vector2i(2, 1)))
	assert_eq(controller.current_card_index(), 0)
	var cards_emissions_before: int = emissions.size()
	# Cards mutations do not alter Sandbox layout/history or emit sandbox_changed.
	assert_true(controller.select_tray_tile(Sg.TileType.STRAIGHT).ok)
	assert_true(controller.tap_cell(Vector2i(0, 0)).ok)
	assert_eq(controller.undo_depth(), 2)
	assert_true(controller.board().has_tile(Vector2i(0, 0)))
	assert_eq(emissions.size(), cards_emissions_before)
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_null(controller.run_result())
	assert_eq(controller.current_tick(), 0)
	assert_eq(controller.sandbox_seed(), "quiet_corner")
	assert_eq(controller.sandbox_layout(), sandbox_layout_before)
	assert_eq(controller.board().get_tile(Vector2i(0, 1)).rotation, 1)
	assert_eq(controller.undo_depth(), 2)
	assert_true(controller.is_cell_selected(Vector2i(0, 1)))
	assert_eq(emissions.size(), cards_emissions_before)
	# Sandbox edits do not alter Cards state.
	assert_true(controller.rotate_selected_tile().ok)
	assert_eq(emissions.size(), cards_emissions_before + 1)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_true(controller.board().has_tile(Vector2i(0, 0)))
	assert_true(controller.board().get_tile(Vector2i(2, 1)).valve_open)
	assert_eq(controller.undo_depth(), 2)
	assert_eq(controller.current_card_index(), 0)
	# A Sandbox completion never fires card_completed or exposes card validation.
	assert_true(controller.select_tab(SgPlayController.Tab.SANDBOX).ok)
	assert_true(controller.grow().ok)
	assert_true(controller.is_playing())
	while controller.is_playing():
		assert_true(controller.advance_playback_tick().ok)
	assert_true(controller.is_completed())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_SANDBOX_SETTLED)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_SANDBOX_SETTLED)
	assert_false(controller.completion_visible())
	assert_null(controller.validation())
	assert_false(controller.validation_passed())
	assert_eq(card_completions.size(), 0)
	assert_true(controller.select_tab(SgPlayController.Tab.CARDS).ok)
	assert_eq(controller.playback_status(), SgPlayController.PlaybackStatus.IDLE)
	assert_false(controller.is_completed())
	assert_eq(controller.status_key(), SgPlayController.KEY_STATUS_READY)
	assert_eq(controller.validation_key(), SgPlayController.KEY_STATUS_READY)
	assert_false(controller.completion_visible())
	assert_true(controller.board().has_tile(Vector2i(0, 0)))
	assert_eq(controller.undo_depth(), 2)
	assert_true(controller.is_tray_tile_selected(Sg.TileType.STRAIGHT))
	assert_eq(card_completions.size(), 0)
