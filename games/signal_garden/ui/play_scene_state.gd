extends RefCounted

## Internal SgPlayScene helper (FR-5, NFR-4). Stateless functions operate on the owning scene node.

const SgPlayControllerScript := preload("res://games/signal_garden/ui/play_controller.gd")


static func _connect_controller_signals(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if not scene.controller.card_completed.is_connected(scene._on_controller_card_completed):
		scene.controller.card_completed.connect(scene._on_controller_card_completed)
	if not scene.controller.card_changed.is_connected(scene._on_controller_card_changed):
		scene.controller.card_changed.connect(scene._on_controller_card_changed)
	if not scene.controller.tab_changed.is_connected(scene._on_controller_tab_changed):
		scene.controller.tab_changed.connect(scene._on_controller_tab_changed)
	if not scene.controller.sandbox_changed.is_connected(scene._on_controller_sandbox_changed):
		scene.controller.sandbox_changed.connect(scene._on_controller_sandbox_changed)


static func _disconnect_controller_signals(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	if scene.controller.card_completed.is_connected(scene._on_controller_card_completed):
		scene.controller.card_completed.disconnect(scene._on_controller_card_completed)
	if scene.controller.card_changed.is_connected(scene._on_controller_card_changed):
		scene.controller.card_changed.disconnect(scene._on_controller_card_changed)
	if scene.controller.tab_changed.is_connected(scene._on_controller_tab_changed):
		scene.controller.tab_changed.disconnect(scene._on_controller_tab_changed)
	if scene.controller.sandbox_changed.is_connected(scene._on_controller_sandbox_changed):
		scene.controller.sandbox_changed.disconnect(scene._on_controller_sandbox_changed)


static func _on_controller_card_completed(
	scene: SgPlayScene, card_id: String, postcard_id: String
) -> void:
	var store: Node = scene._store_node()
	var newly_completed: bool = true
	if store != null:
		var completed: Array = store.get_completed_cards()
		newly_completed = not completed.has(card_id)
		store.record_card_complete(card_id, postcard_id)
	if newly_completed:
		scene.play_audio_cue("card_complete")


static func _on_controller_card_changed(scene: SgPlayScene, _card_id: String) -> void:
	scene._persist_last_active()


static func _on_controller_tab_changed(scene: SgPlayScene, _tab: int) -> void:
	scene._persist_last_active()


static func _on_controller_sandbox_changed(
	scene: SgPlayScene, seed: String, layout: Dictionary
) -> void:
	if scene._profile_restoring:
		return
	var store: Node = scene._store_node()
	if store == null:
		return
	store.set_sandbox_layout(seed, layout.get("tiles", []))


static func _restore_profile_position_once(scene: SgPlayScene) -> void:
	if scene.controller == null or scene._profile_restored:
		return
	var store: Node = scene._store_node()
	if store == null:
		return
	scene._profile_restored = true
	scene._profile_restoring = true
	var mode: String = str(store.get_last_mode())
	var card_id: String = str(store.get_last_card_id())
	scene.controller.load_sandbox_layout(str(store.get_sandbox_seed()), store.get_sandbox_tiles())
	var index: int = scene.controller.card_index_by_id(card_id)
	if index < 0 and scene.controller.has_valid_cards():
		index = 0
	if index >= 0:
		scene.controller.select_card(index)
	if mode == "sandbox":
		scene.controller.select_tab(SgPlayControllerScript.Tab.SANDBOX)
	scene._profile_restoring = false
	scene._persist_last_active()


static func _connect_store_settings(scene: SgPlayScene) -> void:
	if scene._store_settings_connected:
		return
	var store: Node = scene._store_node()
	if store == null or not store.has_signal(&"settings_changed"):
		return
	if not store.is_connected(&"settings_changed", scene._on_store_settings_changed):
		store.connect(&"settings_changed", scene._on_store_settings_changed)
	scene._store_settings_connected = true


static func _disconnect_store_settings(scene: SgPlayScene) -> void:
	if not scene._store_settings_connected:
		return
	var store: Node = scene._store_node()
	if store != null and store.has_signal(&"settings_changed"):
		if store.is_connected(&"settings_changed", scene._on_store_settings_changed):
			store.disconnect(&"settings_changed", scene._on_store_settings_changed)
	scene._store_settings_connected = false


static func _on_store_settings_changed(scene: SgPlayScene) -> void:
	scene._sync_accessibility_settings()
	if scene.controller != null:
		scene.refresh_view()


static func _sync_accessibility_settings(scene: SgPlayScene) -> void:
	if scene.controller == null:
		return
	var store: Node = scene._store_node()
	if store == null:
		return
	scene.controller.set_reduced_motion(bool(store.is_reduced_motion()))
	scene.controller.set_signal_labels(bool(store.is_signal_labels_enabled()))
	if scene._board_view != null:
		scene._board_view.set_reduced_motion(scene.controller.should_reduce_motion())
		scene._board_view.set_signal_labels(scene.controller.should_show_signal_labels())


static func _persist_last_active(scene: SgPlayScene) -> void:
	if scene._profile_restoring:
		return
	var store: Node = scene._store_node()
	if store == null or scene.controller == null:
		return
	var mode: String = "sandbox" if scene.controller.is_sandbox_tab() else "cards"
	var card: SgCardDefinition.CardDefinition = scene.controller.current_card()
	var card_id: String = card.id if card != null else ""
	if card_id == "" and scene.controller.is_sandbox_tab():
		card_id = str(store.get_last_card_id())
	store.set_last_active(mode, card_id)


static func _store_node(scene: SgPlayScene) -> Node:
	if not scene.is_inside_tree():
		return null
	return scene.get_node_or_null("/root/ProfileStore")
