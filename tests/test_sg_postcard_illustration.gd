# gdlint: disable=max-public-methods
extends GdToolsTest

## Phase 3 postcard illustration tests (FR-8, NFR-4, NFR-7).

const IllustrationScript := preload("res://games/signal_garden/ui/postcard_illustration.gd")
const PostcardCore := preload("res://games/signal_garden/core/postcard_definition.gd")
const POSTCARDS_DIR: String = "res://games/signal_garden/data/postcards"


func _real_postcard_art_keys() -> Array[String]:
	var keys: Array[String] = []
	var names: PackedStringArray = DirAccess.get_files_at(POSTCARDS_DIR)
	var files: Array[String] = []
	for file_name: String in names:
		if file_name.ends_with(".json"):
			files.append(file_name)
	files.sort()
	for file_name: String in files:
		var result: Variant = PostcardCore.load_file(POSTCARDS_DIR.path_join(file_name))
		assert_not_null(result)
		assert_true(result.is_ok(), file_name)
		var postcard: Variant = result.postcard
		assert_not_null(postcard)
		keys.append(str(postcard.art_key))
	return keys


func _assert_layer_sprite_exists(sprite: String) -> void:
	assert_true(sprite.begins_with("res://assets/art/sg/"), sprite)
	assert_true(sprite.ends_with(".png"), sprite)
	assert_false(sprite.contains(".."), sprite)
	assert_true(ResourceLoader.exists(sprite), sprite)


func test_all_twenty_real_art_keys_have_deterministic_distinct_compositions() -> void:
	var art_keys: Array[String] = _real_postcard_art_keys()
	assert_eq(art_keys.size(), 20)
	var known: Array[String] = IllustrationScript.known_art_keys()
	assert_eq(known.size(), 20)
	assert_eq(known, IllustrationScript.known_art_keys())
	var signatures: Dictionary = {}
	for art_key: String in art_keys:
		assert_true(known.has(art_key), art_key)
		var composition: Dictionary = IllustrationScript.composition_for(art_key)
		assert_false(composition["fallback"], art_key)
		assert_eq(composition["art_key"], art_key)
		assert_eq(composition["requested_key"], art_key)
		var layers: Array = composition["layers"]
		assert_gte(layers.size(), 4, art_key)
		var parts: Array[String] = []
		for layer: Dictionary in layers:
			var sprite: String = str(layer["sprite"])
			_assert_layer_sprite_exists(sprite)
			var pos: Vector2 = layer["position"]
			assert_gte(pos.x, 0.0, sprite)
			assert_lte(pos.x, 1.0, sprite)
			assert_gte(pos.y, 0.0, sprite)
			assert_lte(pos.y, 1.0, sprite)
			assert_gte(float(layer["scale"]), 0.6, sprite)
			assert_lte(float(layer["scale"]), 1.2, sprite)
			assert_true(layer.has("flip_h"))
			parts.append(sprite)
		signatures[",".join(parts)] = true
		var repeat: Dictionary = IllustrationScript.composition_for(art_key)
		assert_eq(str(repeat), str(composition), "composition must be deterministic")
	assert_eq(signatures.size(), 20, "each art key needs a distinct sprite recipe")
	var trimmed: Dictionary = IllustrationScript.composition_for("  grand_bloom  ")
	var direct: Dictionary = IllustrationScript.composition_for("grand_bloom")
	assert_eq(str(trimmed), str(direct))


func test_unknown_and_empty_keys_use_safe_existing_sprite_fallback() -> void:
	var empty: Dictionary = IllustrationScript.composition_for("")
	assert_eq(str(IllustrationScript.composition_for("")), str(empty))
	var unknown: Dictionary = IllustrationScript.composition_for("mystery_garden_key")
	assert_true(empty["fallback"])
	assert_true(unknown["fallback"])
	assert_eq(empty["art_key"], IllustrationScript.FALLBACK_KEY)
	assert_eq(unknown["art_key"], IllustrationScript.FALLBACK_KEY)
	assert_eq(empty["requested_key"], "")
	assert_eq(unknown["requested_key"], "mystery_garden_key")
	var fallback_layers: Array = empty["layers"]
	var unknown_layers: Array = unknown["layers"]
	assert_false(fallback_layers.is_empty())
	assert_eq(fallback_layers.size(), unknown_layers.size())
	for index: int in range(fallback_layers.size()):
		var first: Dictionary = fallback_layers[index]
		var second: Dictionary = unknown_layers[index]
		assert_eq(first["sprite"], second["sprite"])
		assert_eq(first["position"], second["position"])
		assert_eq(first["scale"], second["scale"])
		assert_eq(first["flip_h"], second["flip_h"])
	for layer: Dictionary in fallback_layers:
		_assert_layer_sprite_exists(str(layer["sprite"]))


func test_illustration_control_keeps_composition_and_reduced_motion_state() -> void:
	var illustration: Control = IllustrationScript.new()
	add_child_auto_free(illustration)
	illustration.size = Vector2(72, 72)
	await wait_process_frame()
	assert_eq(illustration.custom_minimum_size, Vector2(64, 64))
	assert_eq(illustration.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_false(illustration.is_reduced_motion())
	var initial: Dictionary = illustration.composition()
	assert_true(initial["fallback"])
	illustration.set_art_key("sun_and_rain")
	assert_eq(illustration.current_art_key(), "sun_and_rain")
	var current: Dictionary = illustration.composition()
	assert_eq(current["art_key"], "sun_and_rain")
	assert_false(current["fallback"])
	assert_eq(
		current["layers"].size(),
		IllustrationScript.composition_for("sun_and_rain")["layers"].size()
	)
	illustration.set_reduced_motion(true)
	assert_true(illustration.is_reduced_motion())
	illustration.queue_redraw()
	await wait_process_frame()
	illustration.set_art_key("")
	assert_eq(illustration.current_art_key(), "")
	assert_true(illustration.composition()["fallback"])
	var sprite_path: String = str(
		IllustrationScript.composition_for("grand_bloom")["layers"][0]["sprite"]
	)
	var texture: Variant = illustration.call("_texture_for", sprite_path)
	assert_not_null(texture)
	assert_true(texture is Texture2D)
	assert_eq(illustration.call("_texture_for", sprite_path), texture)
	assert_null(illustration.call("_texture_for", "res://assets/art/sg/does_not_exist.png"))
	illustration.set_art_key("grand_bloom")
	illustration.queue_redraw()
	await wait_process_frame()
