extends RefCounted

## Internal play-controller helper (FR-5, NFR-4). Stateless functions operate on SgPlayController.

const Sg := preload("res://games/signal_garden/core/sg_types.gd")


static func _run_validation(
	ctrl: SgPlayController, card: SgCardDefinition.CardDefinition
) -> CardValidator.ValidationResult:
	if ctrl._validator.is_valid():
		var custom: Variant = ctrl._validator.call(card, ctrl._board)
		if custom is CardValidator.ValidationResult:
			return custom as CardValidator.ValidationResult
	return CardValidator.validate(card, ctrl._board)


static func _validation_message_key(
	ctrl: SgPlayController, result: CardValidator.ValidationResult
) -> String:
	if result == null:
		return ctrl.KEY_STATUS_READY
	if result.passed:
		return ctrl.KEY_STATUS_COMPLETED
	if result.failures.is_empty():
		return ctrl.KEY_STATUS_NOT_READY
	return ctrl.failure_message_key(result.failures[0].code)


static func hint_available(ctrl: SgPlayController) -> bool:
	return not ctrl.is_sandbox_tab() and ctrl.current_card() != null and ctrl._board != null


static func hint_open(ctrl: SgPlayController) -> bool:
	return ctrl._hint_open


static func hint_text_key(ctrl: SgPlayController) -> String:
	var card: SgCardDefinition.CardDefinition = ctrl.current_card()
	if card == null:
		return ""
	return card.hint.text_key


static func hint_icon(ctrl: SgPlayController) -> String:
	var card: SgCardDefinition.CardDefinition = ctrl.current_card()
	if card == null:
		return ctrl.FALLBACK_HINT_ICON
	if ctrl.KNOWN_HINT_ICONS.has(card.hint.icon):
		return card.hint.icon
	return ctrl.FALLBACK_HINT_ICON


static func hint_title_key(ctrl: SgPlayController) -> String:
	return ctrl.KEY_HINT_TITLE


static func hint_icon_label_key(ctrl: SgPlayController) -> String:
	return ctrl.KEY_HINT_ICON_LABEL


static func toggle_hint(ctrl: SgPlayController) -> Variant:
	if ctrl.is_sandbox_tab():
		return ctrl._fail(ctrl.ResultCode.INVALID_TAB)
	if ctrl._entries.is_empty() or ctrl._board == null or ctrl.current_card() == null:
		return ctrl._fail(ctrl.ResultCode.NO_CARDS)
	ctrl._hint_open = not ctrl._hint_open
	if ctrl._hint_open and ctrl._playback_status == ctrl.PlaybackStatus.PLAYING:
		ctrl._playback_status = ctrl.PlaybackStatus.PAUSED
		ctrl._status_key = ctrl.KEY_STATUS_PAUSED
	return ctrl._ok()


static func map_shortcut(
	ctrl: SgPlayController,
	keycode: int,
	ctrl_pressed: bool = false,
	shift_pressed: bool = false,
	alt_pressed: bool = false
) -> int:
	if alt_pressed:
		return ctrl.ShortcutAction.NONE
	if keycode == KEY_SPACE:
		return ctrl.ShortcutAction.GROW
	if keycode == KEY_Z and ctrl_pressed and not shift_pressed:
		return ctrl.ShortcutAction.UNDO
	if keycode == KEY_H and not ctrl_pressed and not shift_pressed:
		return ctrl.ShortcutAction.HINT
	return ctrl.ShortcutAction.NONE


static func dispatch_shortcut_action(ctrl: SgPlayController, action: int) -> Variant:
	match action:
		ctrl.ShortcutAction.GROW:
			return ctrl.grow()
		ctrl.ShortcutAction.UNDO:
			return ctrl.undo()
		ctrl.ShortcutAction.HINT:
			return ctrl.toggle_hint()
		_:
			return ctrl._fail(ctrl.ResultCode.UNKNOWN_SHORTCUT)


static func dispatch_shortcut(
	ctrl: SgPlayController,
	keycode: int,
	ctrl_pressed: bool = false,
	shift_pressed: bool = false,
	alt_pressed: bool = false
) -> Variant:
	var action: int = ctrl.map_shortcut(keycode, ctrl_pressed, shift_pressed, alt_pressed)
	return ctrl.dispatch_shortcut_action(action)
