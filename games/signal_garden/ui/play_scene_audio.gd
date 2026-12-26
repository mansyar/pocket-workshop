extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")


static func set_audio_director_for_test(scene: SgPlayScene, director: Node) -> void:
	scene._audio_override = director
	if scene._garden_shed_page != null:
		scene._garden_shed_page.set_audio_director_for_test(director)
	if scene._postcards_page != null:
		scene._postcards_page.set_audio_director_for_test(director)


static func _audio_director_node(scene: SgPlayScene) -> Node:
	if scene._audio_override != null and is_instance_valid(scene._audio_override):
		return scene._audio_override
	if not scene.is_inside_tree():
		return null
	return scene.get_node_or_null("/root/AudioDirector")


static func play_audio_cue(
	scene: SgPlayScene, cue: String, volume_db: float = 0.0, pitch_scale: float = 1.0
) -> void:
	var director: Node = scene._audio_director_node()
	if director == null or not director.has_method("play_cue"):
		return
	if is_equal_approx(volume_db, 0.0) and is_equal_approx(pitch_scale, 1.0):
		director.call("play_cue", cue)
	else:
		director.call("play_cue", cue, volume_db, pitch_scale)


static func _on_ui_button_pressed(scene: SgPlayScene) -> void:
	scene.play_audio_cue("ui_click")


static func _set_pulse_hum_state(scene: SgPlayScene, active: bool, force: bool = false) -> void:
	if not force and active == scene._pulse_hum_active:
		return
	scene._pulse_hum_active = active
	var director: Node = scene._audio_director_node()
	if director == null:
		return
	if director.has_method("set_pulse_hum"):
		director.call("set_pulse_hum", active)
	elif active and director.has_method("start_pulse_hum"):
		director.call("start_pulse_hum")
	elif not active and director.has_method("stop_pulse_hum"):
		director.call("stop_pulse_hum")


static func _apply_static_copy(scene: SgPlayScene) -> void:
	scene._cards_tab.text = scene.tr(SgPlayControllerScript.KEY_TAB_CARDS)
	scene._sandbox_tab.text = scene.tr(SgPlayControllerScript.KEY_TAB_SANDBOX)
	scene._garden_shed_button.tooltip_text = scene.tr(scene.KEY_NAV_GARDEN_SHED)
	scene._postcards_button.tooltip_text = scene.tr(scene.KEY_NAV_POSTCARDS)
	scene._completion_postcards_button.tooltip_text = scene.tr(scene.KEY_ACTION_POSTCARDS)
	scene._rotate_button.text = ""
	scene._rotate_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_ROTATE)
	scene._remove_button.text = ""
	scene._remove_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_REMOVE)
	scene._hint_button.text = ""
	scene._hint_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_HINT)
	scene._reset_button.text = ""
	scene._reset_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_RESET)
	scene._undo_button.text = ""
	scene._undo_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_UNDO)
	scene._grow_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_GROW)
	scene._grow_button.tooltip_text = scene._grow_button.text
	scene._next_card_button.text = ""
	scene._next_card_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_NEXT_CARD)
	scene._prev_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_PREVIOUS_CARD)
	scene._next_button.tooltip_text = scene.tr(SgPlayControllerScript.KEY_ACTION_NEXT_CARD)
	scene._prev_seed_button.tooltip_text = scene.tr(scene.KEY_ACTION_PREVIOUS_SEED)
	scene._next_seed_button.tooltip_text = scene.tr(scene.KEY_ACTION_NEXT_SEED)
	scene._seed_close_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_CLOSE)
	scene._seed_close_button.tooltip_text = scene._seed_close_button.text
	scene._error_continue_button.text = scene.tr(SgPlayControllerScript.KEY_ACTION_CONTINUE)
	scene._error_continue_button.tooltip_text = scene._error_continue_button.text
	scene._error_previous_button.tooltip_text = scene.tr(
		SgPlayControllerScript.KEY_ACTION_PREVIOUS_LOAD_ISSUE
	)
	scene._error_next_button.tooltip_text = scene.tr(
		SgPlayControllerScript.KEY_ACTION_NEXT_LOAD_ISSUE
	)
	scene._error_queue_status_label.text = scene.tr(
		SgPlayControllerScript.KEY_LOAD_ERROR_QUEUE_EMPTY
	)
	scene._error_queue_status_label.tooltip_text = scene._error_queue_status_label.text
	scene._error_detail_label.text = ""
	scene._constraint_keep_label.text = scene.tr(scene.KEY_CONSTRAINT_KEEP_CLOSED)
	scene._constraint_max_label.text = scene.tr(scene.KEY_CONSTRAINT_MAX_TILES) % 0


static func _wire_button_signals(scene: SgPlayScene) -> void:
	scene._cards_tab.pressed.connect(scene._on_cards_tab_pressed)
	scene._sandbox_tab.pressed.connect(scene._on_sandbox_tab_pressed)
	scene._prev_button.pressed.connect(scene._on_previous_card_pressed)
	scene._next_button.pressed.connect(scene._on_next_card_pressed)
	scene._prev_seed_button.pressed.connect(scene._on_previous_seed_pressed)
	scene._next_seed_button.pressed.connect(scene._on_next_seed_pressed)
	scene._rotate_button.pressed.connect(scene._on_rotate_pressed)
	scene._remove_button.pressed.connect(scene._on_remove_pressed)
	scene._hint_button.pressed.connect(scene._on_hint_pressed)
	scene._reset_button.pressed.connect(scene._on_reset_pressed)
	scene._grow_button.pressed.connect(scene._on_grow_pressed)
	scene._undo_button.pressed.connect(scene._on_undo_pressed)
	scene._context_button.pressed.connect(scene._on_context_pressed)
	scene._next_card_button.pressed.connect(scene._on_next_card_pressed)
	scene._seed_close_button.pressed.connect(scene._on_hint_pressed)
	scene._error_previous_button.pressed.connect(scene._on_previous_load_error_pressed)
	scene._error_next_button.pressed.connect(scene._on_next_load_error_pressed)
	scene._error_continue_button.pressed.connect(scene._on_continue_pressed)
	scene._garden_shed_button.pressed.connect(scene._on_garden_shed_pressed)
	scene._postcards_button.pressed.connect(scene._on_postcards_pressed)
	scene._completion_postcards_button.pressed.connect(scene._on_completion_postcards_pressed)
