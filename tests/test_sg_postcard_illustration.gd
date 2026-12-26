# gdlint: disable=max-public-methods
extends GdToolsTest

## Phase 3 postcard illustration tests (FR-8, NFR-4, NFR-7).

const IllustrationScript := preload("res://games/signal_garden/ui/postcard_illustration.gd")
const PostcardCore := preload("res://games/signal_garden/core/postcard_definition.gd")
const POSTCARDS_DIR: String = "res://games/signal_garden/data/postcards"
const ILLUSTRATION_SRC_PATH: String = "res://games/signal_garden/ui/postcard_illustration.gd"
const EXPECTED_CANVAS: Vector2 = Vector2(96, 64)
const VALID_TEMPLATES: Array[String] = [
	"single_flow",
	"split_garden",
	"crossroads",
	"grand_bloom",
]
const EXPECTED_TEMPLATES: Dictionary = {
	"first_sprout": "single_flow",
	"little_turn": "single_flow",
	"open_valve": "single_flow",
	"sunbeam_path": "single_flow",
	"pick_a_channel": "single_flow",
	"short_rest": "single_flow",
	"overpass": "single_flow",
	"gate_and_key": "single_flow",
	"tidy_trail": "single_flow",
	"share_the_water": "split_garden",
	"just_in_time": "split_garden",
	"quiet_companion": "split_garden",
	"sorted_stream": "split_garden",
	"round_and_round": "split_garden",
	"double_duty": "split_garden",
	"sun_and_rain": "crossroads",
	"color_guard": "crossroads",
	"crossed_wires": "crossroads",
	"clockwork_garden": "grand_bloom",
	"grand_bloom": "grand_bloom",
}
const FLOWER_BASE: String = "res://assets/art/sg/sg_flower_base.png"
const FLOWER_BLOOMED: String = "res://assets/art/sg/sg_flower_bloomed.png"
const FLOWER_FLOURISH: String = "res://assets/art/sg/sg_flower_bloom_flourish.png"
const FLOWER_REQUIRED: String = "res://assets/art/sg/sg_flower_required.png"
const FLOWER_ACCUMULATED: String = "res://assets/art/sg/sg_flower_accumulated.png"
const BLOOM_GLOW: String = "res://assets/art/sg/sg_bloom_glow.png"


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
	var texture: Texture2D = load(sprite) as Texture2D
	assert_not_null(texture, sprite)
	assert_eq(texture.get_width(), 32, sprite + " width")
	assert_eq(texture.get_height(), 32, sprite + " height")


func _layer_bucket(sprite: String) -> int:
	if sprite == BLOOM_GLOW:
		return 0
	if sprite.contains("/sg_source_") or sprite.contains("/sg_tile_"):
		return 1
	if sprite.ends_with("/sg_blocked_cell.png") or sprite.ends_with("/sg_locked_marker.png"):
		return 1
	if sprite.contains("/sg_pulse_") or sprite.ends_with("/sg_blocked_puff.png"):
		return 2
	if sprite == FLOWER_REQUIRED or sprite == FLOWER_ACCUMULATED:
		return 4
	return 3


func _assert_composition_invariants(composition: Dictionary, label: String) -> String:
	assert_true(composition.has("template"), label + " missing template")
	var template: String = str(composition["template"])
	assert_true(VALID_TEMPLATES.has(template), label + " invalid template: " + template)
	var layers: Array = composition["layers"]
	assert_gte(layers.size(), 3, label)
	var parts: Array[String] = []
	var last_bucket: int = -1
	for index: int in range(layers.size()):
		var layer: Dictionary = layers[index]
		var sprite: String = str(layer["sprite"])
		_assert_layer_sprite_exists(sprite)
		var pos: Vector2 = layer["position"]
		assert_true(
			is_equal_approx(pos.x, round(pos.x)), "%s %s non-int x=%s" % [label, sprite, pos.x]
		)
		assert_true(
			is_equal_approx(pos.y, round(pos.y)), "%s %s non-int y=%s" % [label, sprite, pos.y]
		)
		assert_gte(pos.x, 0.0, label + " " + sprite)
		assert_lte(pos.x, 64.0, label + " " + sprite)
		assert_gte(pos.y, 0.0, label + " " + sprite)
		assert_lte(pos.y, 32.0, label + " " + sprite)
		assert_eq(float(layer["scale"]), 1.0, label + " " + sprite)
		assert_true(layer.has("flip_h"), label + " " + sprite)
		assert_false(bool(layer["flip_h"]), label + " " + sprite)
		var bucket: int = _layer_bucket(sprite)
		assert_gte(bucket, last_bucket, "%s painter order broke at %s" % [label, sprite])
		last_bucket = bucket
		if sprite == FLOWER_REQUIRED or sprite == FLOWER_ACCUMULATED:
			var has_base: bool = false
			for prev_idx: int in range(index - 1, -1, -1):
				var prev: Dictionary = layers[prev_idx]
				var prev_sprite: String = str(prev["sprite"])
				if prev_sprite == FLOWER_BASE and prev["position"] == pos:
					has_base = true
					break
				if prev_sprite != FLOWER_REQUIRED and prev_sprite != FLOWER_ACCUMULATED:
					break
			assert_true(has_base, "%s orphaned overlay %s at %s" % [label, sprite, pos])
		if sprite == BLOOM_GLOW:
			var has_flower_over: bool = false
			for next_idx: int in range(index + 1, layers.size()):
				var next_layer: Dictionary = layers[next_idx]
				var next_sprite: String = str(next_layer["sprite"])
				if next_layer["position"] != pos:
					continue
				if (
					next_sprite == FLOWER_BASE
					or next_sprite == FLOWER_BLOOMED
					or next_sprite == FLOWER_FLOURISH
				):
					has_flower_over = true
					break
			assert_true(has_flower_over, "%s orphaned bloom glow at %s" % [label, pos])
		parts.append("%s@%d,%d" % [sprite.get_file().get_basename(), int(pos.x), int(pos.y)])
	if template == "grand_bloom":
		var ys_by_x: Dictionary = {}
		for layer: Dictionary in layers:
			var pos: Vector2 = layer["position"]
			var col_key: int = int(pos.x)
			if not ys_by_x.has(col_key):
				ys_by_x[col_key] = []
			var col_ys: Array = ys_by_x[col_key]
			if not col_ys.has(pos.y):
				col_ys.append(pos.y)
		for col_key: int in ys_by_x.keys():
			var col_ys: Array = ys_by_x[col_key]
			for i: int in range(col_ys.size()):
				for j: int in range(i + 1, col_ys.size()):
					var y1: float = float(col_ys[i])
					var y2: float = float(col_ys[j])
					assert_gte(
						absf(y1 - y2),
						32.0,
						"%s column x=%d overlaps vertically (%s vs %s)" % [label, col_key, y1, y2]
					)
	return template + "|" + ",".join(parts)


func test_canvas_size_and_no_random_scatter_helper() -> void:
	assert_eq(IllustrationScript.CANVAS_SIZE, EXPECTED_CANVAS)
	var src: String = FileAccess.get_file_as_string(ILLUSTRATION_SRC_PATH)
	assert_false(src.is_empty())
	assert_false(src.contains("_stable_hash"), "hash scatter must be removed")
	assert_true(src.contains("TEXTURE_FILTER_NEAREST"))
	assert_true(src.contains("WarmGardenPalette.CREAM"))
	assert_true(src.contains("WarmGardenPalette.CREAM_SHADOW"))
	assert_true(src.contains("WarmGardenPalette.BARK"))


func test_all_twenty_real_art_keys_have_deterministic_distinct_compositions() -> void:
	var art_keys: Array[String] = _real_postcard_art_keys()
	assert_eq(art_keys.size(), 20)
	var known: Array[String] = IllustrationScript.known_art_keys()
	assert_eq(known.size(), 20)
	assert_eq(known, IllustrationScript.known_art_keys())
	var signatures: Dictionary = {}
	var template_counts: Dictionary = {
		"single_flow": 0,
		"split_garden": 0,
		"crossroads": 0,
		"grand_bloom": 0,
	}
	for art_key: String in art_keys:
		assert_true(known.has(art_key), art_key)
		var composition: Dictionary = IllustrationScript.composition_for(art_key)
		assert_false(composition["fallback"], art_key)
		assert_eq(composition["art_key"], art_key)
		assert_eq(composition["requested_key"], art_key)
		assert_eq(composition["template"], EXPECTED_TEMPLATES[art_key], art_key)
		template_counts[composition["template"]] = (
			int(template_counts[composition["template"]]) + 1
		)
		var signature: String = _assert_composition_invariants(composition, art_key)
		signatures[signature] = true
		var repeat: Dictionary = IllustrationScript.composition_for(art_key)
		assert_eq(str(repeat), str(composition), "composition must be deterministic")
	assert_eq(signatures.size(), 20, "each art key needs a distinct vignette signature")
	assert_eq(int(template_counts["single_flow"]), 9)
	assert_eq(int(template_counts["split_garden"]), 6)
	assert_eq(int(template_counts["crossroads"]), 3)
	assert_eq(int(template_counts["grand_bloom"]), 2)
	var trimmed: Dictionary = IllustrationScript.composition_for("  grand_bloom  ")
	var direct: Dictionary = IllustrationScript.composition_for("grand_bloom")
	assert_eq(str(trimmed), str(direct))


func test_unknown_and_empty_keys_use_safe_existing_sprite_fallback() -> void:
	var empty: Dictionary = IllustrationScript.composition_for("")
	assert_eq(str(IllustrationScript.composition_for("")), str(empty))
	var whitespace: Dictionary = IllustrationScript.composition_for("   ")
	var unknown: Dictionary = IllustrationScript.composition_for("mystery_garden_key")
	assert_true(empty["fallback"])
	assert_true(whitespace["fallback"])
	assert_true(unknown["fallback"])
	assert_eq(empty["template"], "single_flow")
	assert_eq(whitespace["template"], "single_flow")
	assert_eq(unknown["template"], "single_flow")
	assert_eq(empty["art_key"], IllustrationScript.FALLBACK_KEY)
	assert_eq(whitespace["art_key"], IllustrationScript.FALLBACK_KEY)
	assert_eq(unknown["art_key"], IllustrationScript.FALLBACK_KEY)
	assert_eq(empty["requested_key"], "")
	assert_eq(whitespace["requested_key"], "")
	assert_eq(unknown["requested_key"], "mystery_garden_key")
	var fallback_sig: String = _assert_composition_invariants(empty, "fallback_empty")
	assert_eq(_assert_composition_invariants(whitespace, "fallback_ws"), fallback_sig)
	assert_eq(_assert_composition_invariants(unknown, "fallback_unknown"), fallback_sig)
	assert_eq(str(empty["layers"]), str(whitespace["layers"]))
	assert_eq(str(empty["layers"]), str(unknown["layers"]))


func test_illustration_control_keeps_composition_and_reduced_motion_state() -> void:
	var illustration: Control = IllustrationScript.new()
	add_child_auto_free(illustration)
	illustration.size = Vector2(112, 80)
	await wait_process_frame()
	assert_eq(illustration.custom_minimum_size, EXPECTED_CANVAS)
	assert_eq(illustration.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_eq(illustration.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_false(illustration.is_reduced_motion())
	var initial: Dictionary = illustration.composition()
	assert_true(initial["fallback"])
	assert_eq(initial["template"], "single_flow")
	illustration.set_art_key("sun_and_rain")
	assert_eq(illustration.current_art_key(), "sun_and_rain")
	var current: Dictionary = illustration.composition()
	assert_eq(current["art_key"], "sun_and_rain")
	assert_eq(current["template"], "crossroads")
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
