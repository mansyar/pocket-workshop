extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")


static func _all_focus_controls(scene: SgPlayScene) -> Array[Control]:
	var controls: Array[Control] = [
		scene._cards_tab,
		scene._sandbox_tab,
		scene._prev_button,
		scene._next_button,
		scene._prev_seed_button,
		scene._next_seed_button,
		scene._rotate_button,
		scene._remove_button,
		scene._hint_button,
		scene._reset_button,
		scene._grow_button,
		scene._undo_button,
		scene._context_button,
		scene._next_card_button,
		scene._completion_postcards_button,
		scene._garden_shed_button,
		scene._postcards_button,
		scene._seed_close_button,
		scene._error_previous_button,
		scene._error_next_button,
		scene._error_continue_button,
	]
	for tile_type: int in scene._tray_buttons.keys():
		var button: Button = scene._tray_buttons[tile_type]
		if is_instance_valid(button):
			controls.append(button)
	return controls


static func _is_focusable(control: Control) -> bool:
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


static func _focus_chain(scene: SgPlayScene) -> Array[Control]:
	if scene._is_any_page_open():
		return []
	var candidates: Array[Control] = []
	if scene._error_overlay != null and scene._error_overlay.visible:
		candidates = [
			scene._error_previous_button,
			scene._error_next_button,
			scene._error_continue_button,
		]
	elif scene._seed_overlay != null and scene._seed_overlay.visible:
		candidates = [scene._seed_close_button]
	elif scene.controller != null and scene.controller.is_sandbox_tab():
		candidates = [
			scene._prev_seed_button,
			scene._next_seed_button,
			scene._cards_tab,
			scene._sandbox_tab,
			scene._postcards_button,
			scene._garden_shed_button,
		]
		for tile_type: int in scene._tray_buttons.keys():
			var button: Button = scene._tray_buttons[tile_type]
			if is_instance_valid(button):
				candidates.append(button)
		(
			candidates
			. append_array(
				[
					scene._rotate_button,
					scene._remove_button,
					scene._context_button,
					scene._grow_button,
					scene._undo_button,
					scene._reset_button,
				]
			)
		)
	else:
		candidates = [
			scene._prev_button,
			scene._next_button,
			scene._cards_tab,
			scene._sandbox_tab,
			scene._postcards_button,
			scene._garden_shed_button,
			scene._completion_postcards_button,
			scene._next_card_button,
		]
		for tile_type: int in scene._tray_buttons.keys():
			var button: Button = scene._tray_buttons[tile_type]
			if is_instance_valid(button):
				candidates.append(button)
		(
			candidates
			. append_array(
				[
					scene._rotate_button,
					scene._remove_button,
					scene._context_button,
					scene._grow_button,
					scene._undo_button,
					scene._reset_button,
					scene._hint_button,
				]
			)
		)
	var chain: Array[Control] = []
	for control: Control in candidates:
		if scene._is_focusable(control):
			chain.append(control)
	if (
		chain.is_empty()
		and scene._error_overlay != null
		and scene._error_overlay.visible
		and scene._error_panel != null
		and scene._is_focusable(scene._error_panel)
	):
		chain.append(scene._error_panel)
	return chain


static func _wire_focus_neighbors(scene: SgPlayScene) -> void:
	if not scene.is_inside_tree():
		return
	for control: Control in scene._all_focus_controls():
		if not is_instance_valid(control):
			continue
		control.focus_next = NodePath("")
		control.focus_previous = NodePath("")
		control.focus_neighbor_right = NodePath("")
		control.focus_neighbor_left = NodePath("")
		control.focus_neighbor_bottom = NodePath("")
		control.focus_neighbor_top = NodePath("")
	var chain: Array[Control] = scene._focus_chain()
	var count: int = chain.size()
	if count == 0:
		return
	for index: int in range(count):
		var node: Control = chain[index]
		if not is_instance_valid(node):
			continue
		var next_node: Control = chain[(index + 1) % count]
		var prev_node: Control = chain[(index - 1 + count) % count]
		node.focus_next = node.get_path_to(next_node)
		node.focus_previous = node.get_path_to(prev_node)
		node.focus_neighbor_right = node.get_path_to(next_node)
		node.focus_neighbor_left = node.get_path_to(prev_node)
		node.focus_neighbor_bottom = node.get_path_to(next_node)
		node.focus_neighbor_top = node.get_path_to(prev_node)


static func _shortcut_action_for_key(
	scene: SgPlayScene, keycode: int, ctrl_pressed: bool, shift_pressed: bool, alt_pressed: bool
) -> int:
	if scene._error_overlay != null and scene._error_overlay.visible:
		return SgPlayControllerScript.ShortcutAction.NONE
	var action: int = scene.controller.map_shortcut(
		keycode, ctrl_pressed, shift_pressed, alt_pressed
	)
	if action == SgPlayControllerScript.ShortcutAction.NONE:
		return action
	if scene.controller.is_sandbox_tab() and action == SgPlayControllerScript.ShortcutAction.HINT:
		return SgPlayControllerScript.ShortcutAction.NONE
	if scene.controller.hint_open() and action != SgPlayControllerScript.ShortcutAction.HINT:
		return SgPlayControllerScript.ShortcutAction.NONE
	return action


static func _unhandled_key_input(scene: SgPlayScene, event: InputEvent) -> void:
	if scene.controller == null:
		return
	if scene._is_any_page_open():
		return
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_ESCAPE:
		scene.handle_back_request()
		if scene.get_viewport() != null:
			scene.get_viewport().set_input_as_handled()
		return
	var action: int = _shortcut_action_for_key(
		scene, key.keycode, key.ctrl_pressed, key.shift_pressed, key.alt_pressed
	)
	if action == SgPlayControllerScript.ShortcutAction.NONE:
		return
	if scene.get_viewport() != null:
		scene.get_viewport().set_input_as_handled()
	scene._handle_shortcut_action(
		action, key.keycode, key.ctrl_pressed, key.shift_pressed, key.alt_pressed
	)


static func _handle_shortcut_action(
	scene: SgPlayScene,
	action: int,
	keycode: int = 0,
	ctrl_pressed: bool = false,
	shift_pressed: bool = false,
	alt_pressed: bool = false
) -> void:
	var was_status: int = scene.controller.playback_status()
	var result: SgPlayController.ActionResult
	if keycode != 0:
		result = scene.controller.dispatch_shortcut(
			keycode, ctrl_pressed, shift_pressed, alt_pressed
		)
	else:
		result = scene.controller.dispatch_shortcut_action(action)
	if action == SgPlayControllerScript.ShortcutAction.GROW:
		scene._after_grow_action(was_status, result)
	elif action == SgPlayControllerScript.ShortcutAction.UNDO:
		scene._after_undo_action(result)
	elif action == SgPlayControllerScript.ShortcutAction.HINT:
		scene._after_hint_action(result)
	else:
		scene.refresh_view()


static func _dispatch_keyboard_shortcut_for_test(
	scene: SgPlayScene,
	keycode: int,
	ctrl_pressed: bool = false,
	shift_pressed: bool = false,
	alt_pressed: bool = false
) -> void:
	if scene.controller == null:
		return
	if scene._is_any_page_open():
		return
	if keycode == KEY_ESCAPE:
		scene.handle_back_request()
		return
	var action: int = _shortcut_action_for_key(
		scene, keycode, ctrl_pressed, shift_pressed, alt_pressed
	)
	if action == SgPlayControllerScript.ShortcutAction.NONE:
		return
	scene._handle_shortcut_action(action, keycode, ctrl_pressed, shift_pressed, alt_pressed)
