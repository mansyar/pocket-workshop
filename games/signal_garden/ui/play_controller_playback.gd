extends RefCounted

## Internal play-controller helper (FR-5, NFR-4). Stateless functions operate on SgPlayController.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")


static func grow_action_label_key(ctrl: SgPlayController) -> String:
	var status: int = ctrl._active_playback_status()
	if status == ctrl.PlaybackStatus.PLAYING:
		return ctrl.KEY_ACTION_PAUSE
	if status == ctrl.PlaybackStatus.PAUSED:
		return ctrl.KEY_ACTION_RESUME
	if status == ctrl.PlaybackStatus.COMPLETED:
		return ctrl.KEY_ACTION_GROW_AGAIN
	return ctrl.KEY_ACTION_GROW


static func grow(ctrl: SgPlayController) -> Variant:
	if ctrl.is_sandbox_tab():
		return ctrl._grow_sandbox()
	if ctrl._entries.is_empty() or ctrl._board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._playback_status == ctrl.PlaybackStatus.PLAYING:
		ctrl._playback_status = ctrl.PlaybackStatus.PAUSED
		ctrl._status_key = ctrl.KEY_STATUS_PAUSED
		return ctrl._ok("paused")
	if ctrl._playback_status == ctrl.PlaybackStatus.PAUSED:
		ctrl._playback_status = ctrl.PlaybackStatus.PLAYING
		ctrl._status_key = ctrl.KEY_STATUS_PLAYING
		return ctrl._ok("resumed")
	return ctrl._start_fresh_run()


static func _grow_sandbox(ctrl: SgPlayController) -> Variant:
	if ctrl._sandbox_board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._sandbox_playback_status == ctrl.PlaybackStatus.PLAYING:
		ctrl._sandbox_playback_status = ctrl.PlaybackStatus.PAUSED
		ctrl._sandbox_status_key = ctrl.KEY_STATUS_PAUSED
		return ctrl._ok("paused")
	if ctrl._sandbox_playback_status == ctrl.PlaybackStatus.PAUSED:
		ctrl._sandbox_playback_status = ctrl.PlaybackStatus.PLAYING
		ctrl._sandbox_status_key = ctrl.KEY_STATUS_PLAYING
		return ctrl._ok("resumed")
	return ctrl._start_sandbox_run()


static func _start_sandbox_run(ctrl: SgPlayController) -> Variant:
	ctrl._sandbox_playback_status = ctrl.PlaybackStatus.IDLE
	ctrl._sandbox_playback_ticks.clear()
	ctrl._sandbox_playback_tick_index = 0
	ctrl._sandbox_playback_events.clear()
	ctrl._sandbox_run_result = SgSimulation.run(ctrl._sandbox_board, ctrl.SANDBOX_TICK_CAP)
	if ctrl._sandbox_run_result != null:
		for trace: SgSimulation.TickTrace in ctrl._sandbox_run_result.ticks:
			ctrl._sandbox_playback_ticks.append(trace)
	if ctrl._sandbox_playback_ticks.is_empty():
		ctrl._sandbox_playback_status = ctrl.PlaybackStatus.COMPLETED
		ctrl._sandbox_status_key = ctrl.KEY_STATUS_SANDBOX_SETTLED
	else:
		ctrl._sandbox_playback_status = ctrl.PlaybackStatus.PLAYING
		ctrl._sandbox_status_key = ctrl.KEY_STATUS_PLAYING
	return ctrl._ok()


static func _start_fresh_run(ctrl: SgPlayController) -> Variant:
	var card: SgCardDefinition.CardDefinition = ctrl.current_card()
	if card == null or ctrl._board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	ctrl._playback_status = ctrl.PlaybackStatus.IDLE
	ctrl._playback_ticks.clear()
	ctrl._playback_tick_index = 0
	ctrl._playback_events.clear()
	ctrl._completion_emitted = false
	ctrl._validation = ctrl._run_validation(card)
	ctrl._run_result = ctrl._validation.simulation
	ctrl._validation_key = ctrl._validation_message_key(ctrl._validation)
	if ctrl._run_result != null:
		for trace: SgSimulation.TickTrace in ctrl._run_result.ticks:
			ctrl._playback_ticks.append(trace)
	if ctrl._playback_ticks.is_empty():
		ctrl._playback_status = ctrl.PlaybackStatus.COMPLETED
		ctrl._status_key = ctrl._validation_key
		ctrl._maybe_emit_card_completed()
	else:
		ctrl._playback_status = ctrl.PlaybackStatus.PLAYING
		ctrl._status_key = ctrl.KEY_STATUS_PLAYING
	return ctrl._ok()


static func advance_playback_tick(ctrl: SgPlayController) -> Variant:
	if ctrl.is_sandbox_tab():
		return ctrl._advance_sandbox_tick()
	if ctrl._entries.is_empty() or ctrl._board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._playback_status != ctrl.PlaybackStatus.PLAYING:
		return ctrl._fail(ctrl.ResultCode.NOT_PLAYING)
	if ctrl._playback_tick_index >= ctrl._playback_ticks.size():
		ctrl._playback_events.clear()
		ctrl._playback_status = ctrl.PlaybackStatus.COMPLETED
		ctrl._status_key = ctrl._validation_key
		ctrl._maybe_emit_card_completed()
		return ctrl._ok()
	var trace: SgSimulation.TickTrace = ctrl._playback_ticks[ctrl._playback_tick_index]
	ctrl._playback_events.clear()
	for event: SgSimulation.TraceEvent in trace.events:
		ctrl._playback_events.append(event)
	ctrl._playback_tick_index += 1
	if ctrl._playback_tick_index >= ctrl._playback_ticks.size():
		ctrl._playback_status = ctrl.PlaybackStatus.COMPLETED
		ctrl._status_key = ctrl._validation_key
		ctrl._maybe_emit_card_completed()
	return ctrl._ok()


static func _advance_sandbox_tick(ctrl: SgPlayController) -> Variant:
	if ctrl._sandbox_board == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	if ctrl._sandbox_playback_status != ctrl.PlaybackStatus.PLAYING:
		return ctrl._fail(ctrl.ResultCode.NOT_PLAYING)
	if ctrl._sandbox_playback_tick_index >= ctrl._sandbox_playback_ticks.size():
		ctrl._sandbox_playback_events.clear()
		ctrl._sandbox_playback_status = ctrl.PlaybackStatus.COMPLETED
		ctrl._sandbox_status_key = ctrl.KEY_STATUS_SANDBOX_SETTLED
		return ctrl._ok()
	var trace: SgSimulation.TickTrace = ctrl._sandbox_playback_ticks[
		ctrl._sandbox_playback_tick_index
	]
	ctrl._sandbox_playback_events.clear()
	for event: SgSimulation.TraceEvent in trace.events:
		ctrl._sandbox_playback_events.append(event)
	ctrl._sandbox_playback_tick_index += 1
	if ctrl._sandbox_playback_tick_index >= ctrl._sandbox_playback_ticks.size():
		ctrl._sandbox_playback_status = ctrl.PlaybackStatus.COMPLETED
		ctrl._sandbox_status_key = ctrl.KEY_STATUS_SANDBOX_SETTLED
	return ctrl._ok()


static func _maybe_emit_card_completed(ctrl: SgPlayController) -> void:
	if ctrl.is_sandbox_tab():
		return
	if ctrl._completion_emitted:
		return
	if not ctrl.completion_visible():
		return
	var card: SgCardDefinition.CardDefinition = ctrl.current_card()
	if card == null:
		return
	ctrl._completion_emitted = true
	ctrl.card_completed.emit(card.id, card.postcard_id)
	if ctrl._completion_hook != null:
		ctrl._completion_hook.complete(
			ctrl.BenchRegistryCore.SIGNAL_GARDEN_ID, card.id, card.postcard_id
		)


static func set_completion_hook(ctrl: SgPlayController, hook: PostcardCompletionHook) -> void:
	ctrl._completion_hook = hook


static func completion_hook(ctrl: SgPlayController) -> PostcardCompletionHook:
	return ctrl._completion_hook
