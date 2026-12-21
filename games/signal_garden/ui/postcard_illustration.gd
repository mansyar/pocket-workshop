class_name SgPostcardIllustration
extends Control

## Deterministic miniature postcard art composed from existing Signal Garden sprites.
## The composition data is pure and testable; drawing is static and reduced-motion safe.

const ART_DIR: String = "res://assets/art/sg/"
const SPRITE_SUFFIX: String = ".png"
const FALLBACK_KEY: String = "first_sprout"
const FALLBACK_SPRITES: Array[String] = [
	"sg_tile_straight",
	"sg_flower_base",
	"sg_flower_bloomed",
	"sg_source_water",
]

const MOTIF_SPRITES: Dictionary = {
	"first_sprout":
	[
		"sg_tile_straight",
		"sg_source_water",
		"sg_pulse_water",
		"sg_flower_base",
		"sg_flower_bloomed",
	],
	"little_turn":
	[
		"sg_tile_elbow",
		"sg_source_water",
		"sg_pulse_water",
		"sg_flower_required",
	],
	"open_valve":
	[
		"sg_tile_valve",
		"sg_tile_straight",
		"sg_pulse_water",
		"sg_flower_base",
	],
	"sunbeam_path":
	[
		"sg_source_light",
		"sg_tile_straight",
		"sg_pulse_light",
		"sg_flower_bloomed",
	],
	"share_the_water":
	[
		"sg_source_water",
		"sg_tile_splitter",
		"sg_pulse_water",
		"sg_flower_base",
		"sg_flower_accumulated",
	],
	"sun_and_rain":
	[
		"sg_source_light",
		"sg_source_water",
		"sg_tile_filter",
		"sg_pulse_light",
		"sg_pulse_water",
		"sg_flower_required",
	],
	"pick_a_channel":
	[
		"sg_source_water",
		"sg_tile_filter",
		"sg_pulse_water",
		"sg_flower_accumulated",
	],
	"short_rest":
	[
		"sg_source_water",
		"sg_tile_delay",
		"sg_pulse_water",
		"sg_flower_base",
	],
	"overpass":
	[
		"sg_source_water",
		"sg_tile_bridge",
		"sg_pulse_water",
		"sg_flower_bloomed",
	],
	"gate_and_key":
	[
		"sg_source_light",
		"sg_tile_gate",
		"sg_pulse_light",
		"sg_flower_required",
	],
	"just_in_time":
	[
		"sg_source_water",
		"sg_tile_delay",
		"sg_tile_valve",
		"sg_pulse_water",
		"sg_flower_bloomed",
	],
	"quiet_companion":
	[
		"sg_flower_base",
		"sg_flower_required",
		"sg_tile_straight",
		"sg_pulse_water",
	],
	"sorted_stream":
	[
		"sg_source_water",
		"sg_tile_filter",
		"sg_tile_splitter",
		"sg_pulse_water",
		"sg_flower_accumulated",
	],
	"tidy_trail":
	[
		"sg_source_light",
		"sg_tile_straight",
		"sg_tile_elbow",
		"sg_pulse_light",
		"sg_flower_base",
	],
	"color_guard":
	[
		"sg_source_water",
		"sg_source_light",
		"sg_tile_filter",
		"sg_pulse_water",
		"sg_flower_bloomed",
	],
	"round_and_round":
	[
		"sg_source_water",
		"sg_tile_elbow",
		"sg_tile_elbow",
		"sg_tile_elbow",
		"sg_tile_elbow",
	],
	"double_duty":
	[
		"sg_source_water",
		"sg_tile_splitter",
		"sg_pulse_water",
		"sg_flower_bloomed",
		"sg_bloom_glow",
	],
	"crossed_wires":
	[
		"sg_source_light",
		"sg_source_water",
		"sg_tile_bridge",
		"sg_pulse_light",
		"sg_pulse_water",
	],
	"clockwork_garden":
	[
		"sg_source_water",
		"sg_tile_delay",
		"sg_tile_gate",
		"sg_tile_valve",
		"sg_flower_bloomed",
	],
	"grand_bloom":
	[
		"sg_flower_base",
		"sg_flower_accumulated",
		"sg_flower_bloomed",
		"sg_flower_bloom_flourish",
		"sg_bloom_glow",
		"sg_source_light",
		"sg_pulse_light",
	],
}

var _art_key: String = ""
var _composition: Dictionary = {}
var _textures: Dictionary = {}
var _reduced_motion: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(64, 64)
	_composition = composition_for("")


static func known_art_keys() -> Array[String]:
	var keys: Array[String] = []
	for key: String in MOTIF_SPRITES.keys():
		keys.append(key)
	keys.sort()
	return keys


static func composition_for(art_key: String) -> Dictionary:
	var clean_key: String = art_key.strip_edges()
	var is_known: bool = MOTIF_SPRITES.has(clean_key)
	var sprite_names: Array = []
	if is_known:
		sprite_names = MOTIF_SPRITES[clean_key]
	else:
		sprite_names = FALLBACK_SPRITES
	var signature: String = clean_key if is_known else "fallback"
	var layers: Array[Dictionary] = []
	for index: int in range(sprite_names.size()):
		var sprite_name: String = str(sprite_names[index])
		var seed_value: int = _stable_hash(signature + ":" + str(index))
		var x_ratio: float = float(seed_value % 1000) / 999.0
		var y_ratio: float = float((seed_value / 1000) % 1000) / 999.0
		var scale_ratio: float = float((seed_value / 1000000) % 40) / 100.0
		(
			layers
			. append(
				{
					"sprite": ART_DIR + sprite_name + SPRITE_SUFFIX,
					"position": Vector2(0.24 + x_ratio * 0.52, 0.26 + y_ratio * 0.48),
					"scale": 0.72 + scale_ratio,
					"flip_h": ((seed_value / 100000000) % 2) == 1,
				}
			)
		)
	return {
		"art_key": clean_key if is_known else FALLBACK_KEY,
		"requested_key": clean_key,
		"fallback": not is_known,
		"layers": layers,
	}


static func _stable_hash(text: String) -> int:
	var value: int = 2166136261
	for index: int in range(text.length()):
		value = value ^ text.unicode_at(index)
		value = (value * 16777619) & 0x7FFFFFFF
	return value


func set_art_key(art_key: String) -> void:
	_art_key = art_key
	_composition = composition_for(art_key)
	queue_redraw()


func current_art_key() -> String:
	return _art_key


func composition() -> Dictionary:
	return _composition


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	queue_redraw()


func is_reduced_motion() -> bool:
	return _reduced_motion


func _texture_for(path: String) -> Texture2D:
	if _textures.has(path):
		return _textures[path] as Texture2D
	var texture: Texture2D = null
	if ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			texture = loaded as Texture2D
	_textures[path] = texture
	return texture


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, WarmGardenPalette.CREAM, true)
	draw_rect(rect.grow(-1.0), WarmGardenPalette.CREAM_SHADOW, false, 1.0)
	var base_side: float = minf(size.x, size.y) / 64.0
	for layer: Dictionary in _composition.get("layers", []):
		var texture: Texture2D = _texture_for(str(layer["sprite"]))
		if texture == null:
			continue
		var pos: Vector2 = layer["position"]
		var layer_scale: float = float(layer["scale"])
		var draw_size: Vector2 = (
			Vector2(texture.get_width(), texture.get_height()) * base_side * layer_scale
		)
		var flip_x: float = -1.0 if bool(layer["flip_h"]) else 1.0
		draw_set_transform(pos * size, 0.0, Vector2(flip_x, 1.0))
		draw_texture_rect(texture, Rect2(-draw_size * 0.5, draw_size), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(rect.grow(-0.5), WarmGardenPalette.BARK, false, 1.0)
