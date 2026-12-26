extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")


static func _after_grow_action(
	scene: SgPlayScene, previous_status: int, result: SgPlayController.ActionResult
) -> void:
	if scene.controller == null:
		return
	if not result.ok:
		scene.play_audio_cue("invalid")
		scene.board_view_nudge(Vector2i(-1, -1))
		scene.refresh_view()
		return
	if previous_status == SgPlayControllerScript.PlaybackStatus.PLAYING:
		scene._board_view.set_animation_paused(true)
		if scene._playback_timer != null:
			scene._playback_timer.stop()
		scene.refresh_view()
		return
	if previous_status == SgPlayControllerScript.PlaybackStatus.PAUSED:
		scene._board_view.set_animation_paused(false)
		scene.refresh_view()
		return
	scene._board_view.clear_transient()
	scene._board_view.set_animation_paused(false)
	if scene.controller.is_completed():
		scene._board_view.apply_run_result(scene.controller.run_result())
	else:
		scene._board_view.set_board(scene.controller.board())
	scene.refresh_view()


static func _after_undo_action(scene: SgPlayScene, result: SgPlayController.ActionResult) -> void:
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	scene._board_view.clear_transient()
	scene._board_view.set_animation_paused(false)
	if scene.controller != null and not result.ok:
		scene.play_audio_cue("invalid")
		scene.board_view_nudge(Vector2i(-1, -1))
	scene.refresh_view()


static func _after_hint_action(scene: SgPlayScene, result: SgPlayController.ActionResult) -> void:
	if scene.controller == null or not result.ok:
		scene.refresh_view()
		return
	if scene.controller.hint_open() and not scene.controller.is_playing():
		if scene._playback_timer != null:
			scene._playback_timer.stop()
		scene._board_view.set_animation_paused(true)
	scene.refresh_view()


static func board_view_nudge(scene: SgPlayScene, cell: Vector2i) -> void:
	if scene._board_view != null:
		scene._board_view.play_invalid_nudge(cell)


static func _on_grow_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	var previous_status: int = scene.controller.playback_status()
	var result: SgPlayController.ActionResult = scene.controller.grow()
	if result.ok:
		scene.play_audio_cue("ui_click")
	scene._after_grow_action(previous_status, result)


static func _on_undo_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	var result: SgPlayController.ActionResult = scene.controller.undo()
	if result.ok:
		scene.play_audio_cue("ui_click")
	scene._after_undo_action(result)


static func _on_reset_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	var result: SgPlayController.ActionResult
	if scene.controller.is_sandbox_tab():
		result = scene.controller.clear_sandbox()
	else:
		result = scene.controller.reset_board()
	scene._board_view.clear_transient()
	scene._board_view.set_animation_paused(false)
	if result.ok:
		scene.play_audio_cue("ui_click")
	else:
		scene.play_audio_cue("invalid")
		scene.board_view_nudge(Vector2i(-1, -1))
	scene.refresh_view()


static func _on_hint_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	var result: SgPlayController.ActionResult = scene.controller.toggle_hint()
	scene._after_hint_action(result)


static func _on_previous_card_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	var result: SgPlayController.ActionResult = scene.controller.previous_card()
	scene._after_card_nav(result)


static func _on_next_card_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	var result: SgPlayController.ActionResult = scene.controller.next_card()
	scene._after_card_nav(result)


static func _after_card_nav(scene: SgPlayScene, result: SgPlayController.ActionResult) -> void:
	scene._board_view.clear_transient()
	scene._board_view.set_animation_paused(false)
	if result.ok:
		scene.play_audio_cue("ui_click")
	else:
		scene.play_audio_cue("invalid")
		scene.board_view_nudge(Vector2i(-1, -1))
	scene.refresh_view()


static func _on_previous_seed_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	scene._prepare_for_seed_switch()
	var result: SgPlayController.ActionResult = scene.controller.previous_sandbox_seed()
	if result.ok:
		scene.play_audio_cue("ui_click")
	else:
		scene.play_audio_cue("invalid")
		scene.board_view_nudge(Vector2i(-1, -1))
	scene.refresh_view()


static func _on_next_seed_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	scene._prepare_for_seed_switch()
	var result: SgPlayController.ActionResult = scene.controller.next_sandbox_seed()
	if result.ok:
		scene.play_audio_cue("ui_click")
	else:
		scene.play_audio_cue("invalid")
		scene.board_view_nudge(Vector2i(-1, -1))
	scene.refresh_view()


static func _prepare_for_seed_switch(scene: SgPlayScene) -> void:
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	scene._board_view.clear_transient()
	scene._board_view.set_animation_paused(false)


static func _on_cards_tab_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	var was_active_run: bool = scene.controller.is_playing() or scene.controller.is_paused()
	var was_sandbox: bool = scene.controller.is_sandbox_tab()
	scene.controller.select_tab(SgPlayControllerScript.Tab.CARDS)
	if scene.controller.is_playing() or scene.controller.is_paused():
		scene.controller.stop_playback()
	if was_active_run or was_sandbox:
		scene._board_view.clear_transient()
		scene._board_view.set_animation_paused(false)
	scene.refresh_view()


static func _on_sandbox_tab_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	scene.controller.select_tab(SgPlayControllerScript.Tab.SANDBOX)
	scene._board_view.clear_transient()
	scene._board_view.set_animation_paused(false)
	scene.refresh_view()


static func _on_tray_tile_pressed(scene: SgPlayScene, tile_type: int) -> void:
	if scene.controller == null:
		return
	var result: SgPlayController.ActionResult = scene.controller.select_tray_tile(tile_type)
	if result.ok:
		scene.play_audio_cue("ui_click")
	else:
		scene.play_audio_cue("invalid")
		scene.board_view_nudge(Vector2i(-1, -1))
	scene.refresh_view()


static func _on_board_cell_clicked(scene: SgPlayScene, cell: Vector2i) -> void:
	if scene.controller == null:
		return
	var board: BoardState = scene.controller.board()
	var placing_from_tray: bool = (
		scene.controller.selection_kind() == SgPlayControllerScript.SelectionKind.TRAY
	)
	var had_tile: bool = board != null and board.has_tile(cell)
	var result: SgPlayController.ActionResult = scene.controller.tap_cell(cell)
	if result.ok:
		if placing_from_tray and not had_tile and board != null and board.has_tile(cell):
			scene.play_audio_cue("place")
		scene._board_view.clear_nudge()
		if scene.controller.playback_status() == SgPlayControllerScript.PlaybackStatus.IDLE:
			scene._board_view.clear_transient()
	else:
		scene.play_audio_cue("invalid")
		scene._board_view.play_invalid_nudge(cell)
	scene.refresh_view()


static func _on_rotate_pressed(scene: SgPlayScene) -> void:
	scene._apply_board_action("rotate")


static func _on_remove_pressed(scene: SgPlayScene) -> void:
	scene._apply_board_action("remove")


static func _on_context_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene.controller.can_toggle_valve_selected():
		scene._apply_board_action("valve")
	elif scene.controller.can_switch_filter_selected():
		scene._apply_board_action("filter")


static func _apply_board_action(scene: SgPlayScene, kind: String) -> void:
	if scene.controller == null:
		return
	var cell: Vector2i = scene.controller.selected_cell()
	var result: SgPlayController.ActionResult
	match kind:
		"rotate":
			result = scene.controller.rotate_selected_tile()
		"remove":
			result = scene.controller.remove_selected_tile()
		"valve":
			result = scene.controller.toggle_selected_valve()
		"filter":
			result = scene.controller.switch_selected_filter()
		_:
			return
	if result.ok:
		if kind == "rotate":
			scene.play_audio_cue("rotate")
		elif kind == "remove":
			scene.play_audio_cue("ui_click", -3.0, 0.82)
		elif kind == "valve" or kind == "filter":
			scene.play_audio_cue("valve_toggle")
		scene._board_view.clear_transient()
		scene._board_view.clear_nudge()
	else:
		scene.play_audio_cue("invalid")
		scene._board_view.play_invalid_nudge(cell)
	scene.refresh_view()


static func _on_continue_pressed(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	var result: SgPlayController.ActionResult
	if scene.controller.current_card() == null:
		result = scene.controller.select_first_valid_card()
	else:
		result = scene.controller.select_next_valid_card()
	if result.ok:
		scene.play_audio_cue("ui_click")
		scene._board_view.clear_transient()
		scene._board_view.set_animation_paused(false)
	else:
		scene.play_audio_cue("invalid")
	scene.refresh_view()


static func _is_any_page_open(scene: SgPlayScene) -> bool:
	if scene._garden_shed_page != null and scene._garden_shed_page.is_open():
		return true
	if scene._postcards_page != null and scene._postcards_page.is_open():
		return true
	return false


static func _open_garden_shed(scene: SgPlayScene) -> void:
	if scene.controller == null or scene._garden_shed_page == null:
		return
	if scene._garden_shed_page.is_open() or scene._postcards_page.is_open():
		return
	scene._shed_resume_was_playing = scene.controller.is_playing()
	if scene._shed_resume_was_playing:
		scene.controller.grow()
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	scene._garden_shed_page.open_page()
	scene.refresh_view()


static func _on_garden_shed_pressed(scene: SgPlayScene) -> void:
	scene._open_garden_shed()


static func _on_postcards_pressed(scene: SgPlayScene) -> void:
	scene._open_postcards()


static func _on_completion_postcards_pressed(scene: SgPlayScene) -> void:
	scene._open_postcards()


static func _open_postcards(scene: SgPlayScene) -> void:
	if scene._postcards_page == null:
		return
	if scene._postcards_page.is_open() or scene._is_any_page_open():
		return
	scene._postcards_page.open_page()
	scene.refresh_view()


static func _on_shed_resume_requested(scene: SgPlayScene) -> void:
	var should_resume: bool = scene._shed_resume_was_playing
	scene._shed_resume_was_playing = false
	if scene._garden_shed_page != null:
		scene._garden_shed_page.close_page()
	if should_resume and scene.controller != null and scene.controller.is_paused():
		scene.controller.grow()
		if scene._board_view != null:
			scene._board_view.set_animation_paused(false)
	scene.refresh_view()
	scene._ensure_visible_focus_after_reset()


static func _on_shed_back_requested(scene: SgPlayScene) -> void:
	scene._shed_resume_was_playing = false
	if scene._garden_shed_page != null:
		scene._garden_shed_page.close_page()
	scene.refresh_view()
	scene._ensure_visible_focus_after_reset()


static func _on_postcards_back_requested(scene: SgPlayScene) -> void:
	scene.refresh_view()
	scene._ensure_visible_focus_after_reset()


static func _on_reset_confirmed(scene: SgPlayScene) -> void:
	scene._shed_resume_was_playing = false
	if scene._postcards_page != null and scene._postcards_page.is_open():
		scene._postcards_page.close_page()
	if scene._garden_shed_page != null and scene._garden_shed_page.is_open():
		scene._garden_shed_page.close_page()
	if scene.controller != null:
		if scene.controller.hint_open():
			scene.controller.toggle_hint()
		if scene.controller.is_playing() or scene.controller.is_paused():
			scene.controller.stop_playback()
		scene._profile_restoring = true
		scene.controller.load_sandbox_layout(SgSandboxPresets.DEFAULT_SEED, [])
		scene._profile_restoring = false
		scene.controller.select_tab(SgPlayControllerScript.Tab.CARDS)
		if scene.controller.has_valid_cards():
			scene.controller.select_card(0)
		else:
			scene.controller.stop_playback()
	if scene._playback_timer != null:
		scene._playback_timer.stop()
	scene._board_view.clear_transient()
	scene._board_view.set_animation_paused(false)
	scene.refresh_view()
	scene._ensure_visible_focus_after_reset()


static func _ensure_visible_focus_after_reset(scene: SgPlayScene) -> void:
	if not scene.is_inside_tree() or scene.get_viewport() == null:
		return
	var focused: Control = scene.get_viewport().gui_get_focus_owner()
	if focused != null and is_instance_valid(focused) and focused.is_visible_in_tree():
		return
	if scene._cards_tab != null and scene._cards_tab.is_visible_in_tree():
		scene._cards_tab.grab_focus()


static func handle_back_request(scene: SgPlayScene) -> void:
	if scene._postcards_page != null and scene._postcards_page.is_open():
		scene._postcards_page.request_back()
		return
	if scene._garden_shed_page != null and scene._garden_shed_page.is_open():
		if scene._garden_shed_page.is_reset_confirm_visible():
			scene._garden_shed_page.cancel_reset()
		else:
			scene._on_shed_back_requested()
		return
	if scene.controller != null and scene.controller.hint_open():
		scene._on_hint_pressed()
		return
	if scene._error_overlay != null and scene._error_overlay.visible:
		if not scene._error_continue_button.disabled:
			scene._on_continue_pressed()
			return
	scene._open_garden_shed()


static func _on_playback_timer_timeout(scene: SgPlayScene) -> void:
	if scene.controller == null:
		if scene._playback_timer != null:
			scene._playback_timer.stop()
		return
	if (
		scene.controller.hint_open()
		or not scene.controller.is_playing()
		or scene._is_any_page_open()
		or (scene._error_overlay != null and scene._error_overlay.visible)
	):
		if scene._playback_timer != null:
			scene._playback_timer.stop()
		scene.refresh_view()
		return
	var result: SgPlayController.ActionResult = scene.controller.advance_playback_tick()
	if not result.ok:
		if scene._playback_timer != null:
			scene._playback_timer.stop()
		scene.refresh_view()
		return
	var tick_events: Array[SgSimulation.TraceEvent] = scene.controller.current_tick_events()
	scene._board_view.apply_tick_events(tick_events)
	if scene._tick_has_bloom(tick_events):
		scene.play_audio_cue("bloom")
	if scene.controller.is_completed():
		scene._board_view.apply_run_result(scene.controller.run_result())
		if scene._playback_timer != null:
			scene._playback_timer.stop()
	scene.refresh_view()


static func _tick_has_bloom(events: Array[SgSimulation.TraceEvent]) -> bool:
	for event: SgSimulation.TraceEvent in events:
		if event != null and event.type == SgSimulation.EVENT_FLOWER_BLOOM:
			return true
	return false
