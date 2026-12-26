class_name SgPostcardIllustration
extends Control

## Deterministic 96x64 storybook postcard vignettes composed from 1:1 Signal Garden sprites.
## The composition data is pure and testable; drawing is static and reduced-motion safe.

const CANVAS_SIZE: Vector2 = Vector2(96, 64)
const ART_DIR: String = "res://assets/art/sg/"
const SPRITE_SUFFIX: String = ".png"
const FALLBACK_KEY: String = "first_sprout"
const FALLBACK_TEMPLATE: String = "single_flow"

const FALLBACK_LAYERS: Array = [
	{"sprite": "sg_source_water", "x": 0, "y": 16},
	{"sprite": "sg_tile_straight", "x": 32, "y": 16},
	{"sprite": "sg_flower_base", "x": 64, "y": 16},
]

const VIGNETTE_RECIPES: Dictionary = {
	"first_sprout":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_straight", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 16},
		],
	},
	"little_turn":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_elbow", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 64, "y": 16},
			{"sprite": "sg_flower_required", "x": 64, "y": 16},
		],
	},
	"open_valve":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_valve", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 64, "y": 16},
		],
	},
	"sunbeam_path":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_light", "x": 0, "y": 16},
			{"sprite": "sg_tile_straight", "x": 32, "y": 16},
			{"sprite": "sg_pulse_light", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 16},
		],
	},
	"share_the_water":
	{
		"template": "split_garden",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_splitter", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 32},
			{"sprite": "sg_flower_base", "x": 64, "y": 0},
			{"sprite": "sg_flower_accumulated", "x": 64, "y": 0},
		],
	},
	"sun_and_rain":
	{
		"template": "crossroads",
		"layers":
		[
			{"sprite": "sg_source_light", "x": 0, "y": 0},
			{"sprite": "sg_source_water", "x": 0, "y": 32},
			{"sprite": "sg_tile_filter", "x": 32, "y": 16},
			{"sprite": "sg_pulse_light", "x": 32, "y": 0},
			{"sprite": "sg_pulse_water", "x": 32, "y": 32},
			{"sprite": "sg_flower_base", "x": 64, "y": 16},
			{"sprite": "sg_flower_required", "x": 64, "y": 16},
		],
	},
	"pick_a_channel":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_filter", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 64, "y": 16},
			{"sprite": "sg_flower_accumulated", "x": 64, "y": 16},
		],
	},
	"short_rest":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_delay", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 64, "y": 16},
		],
	},
	"overpass":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_bridge", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 16},
		],
	},
	"gate_and_key":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_light", "x": 0, "y": 16},
			{"sprite": "sg_tile_gate", "x": 32, "y": 16},
			{"sprite": "sg_pulse_light", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 64, "y": 16},
			{"sprite": "sg_flower_required", "x": 64, "y": 16},
		],
	},
	"just_in_time":
	{
		"template": "split_garden",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_delay", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 0},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 32},
		],
	},
	"quiet_companion":
	{
		"template": "split_garden",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_straight", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 0},
			{"sprite": "sg_flower_base", "x": 64, "y": 32},
			{"sprite": "sg_flower_required", "x": 64, "y": 32},
		],
	},
	"sorted_stream":
	{
		"template": "split_garden",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_filter", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 32},
			{"sprite": "sg_flower_base", "x": 64, "y": 0},
			{"sprite": "sg_flower_accumulated", "x": 64, "y": 0},
		],
	},
	"tidy_trail":
	{
		"template": "single_flow",
		"layers":
		[
			{"sprite": "sg_source_light", "x": 0, "y": 16},
			{"sprite": "sg_tile_elbow", "x": 32, "y": 16},
			{"sprite": "sg_pulse_light", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 64, "y": 16},
		],
	},
	"color_guard":
	{
		"template": "crossroads",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 0},
			{"sprite": "sg_source_light", "x": 0, "y": 32},
			{"sprite": "sg_tile_filter", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 0},
			{"sprite": "sg_pulse_light", "x": 32, "y": 32},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 16},
		],
	},
	"round_and_round":
	{
		"template": "split_garden",
		"layers":
		[
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_elbow", "x": 32, "y": 0},
			{"sprite": "sg_tile_elbow", "x": 32, "y": 32},
			{"sprite": "sg_tile_elbow", "x": 64, "y": 0},
			{"sprite": "sg_tile_elbow", "x": 64, "y": 32},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
		],
	},
	"double_duty":
	{
		"template": "split_garden",
		"layers":
		[
			{"sprite": "sg_bloom_glow", "x": 64, "y": 0},
			{"sprite": "sg_bloom_glow", "x": 64, "y": 32},
			{"sprite": "sg_source_water", "x": 0, "y": 16},
			{"sprite": "sg_tile_splitter", "x": 32, "y": 16},
			{"sprite": "sg_pulse_water", "x": 32, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 0},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 32},
		],
	},
	"crossed_wires":
	{
		"template": "crossroads",
		"layers":
		[
			{"sprite": "sg_source_light", "x": 0, "y": 0},
			{"sprite": "sg_source_water", "x": 0, "y": 32},
			{"sprite": "sg_tile_bridge", "x": 32, "y": 16},
			{"sprite": "sg_pulse_light", "x": 32, "y": 0},
			{"sprite": "sg_pulse_water", "x": 32, "y": 32},
			{"sprite": "sg_flower_bloomed", "x": 64, "y": 16},
		],
	},
	"clockwork_garden":
	{
		"template": "grand_bloom",
		"layers":
		[
			{"sprite": "sg_bloom_glow", "x": 32, "y": 16},
			{"sprite": "sg_source_water", "x": 0, "y": 0},
			{"sprite": "sg_tile_delay", "x": 0, "y": 16},
			{"sprite": "sg_tile_valve", "x": 64, "y": 0},
			{"sprite": "sg_tile_gate", "x": 64, "y": 16},
			{"sprite": "sg_pulse_water", "x": 0, "y": 32},
			{"sprite": "sg_flower_bloomed", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 64, "y": 32},
		],
	},
	"grand_bloom":
	{
		"template": "grand_bloom",
		"layers":
		[
			{"sprite": "sg_bloom_glow", "x": 32, "y": 16},
			{"sprite": "sg_source_light", "x": 0, "y": 0},
			{"sprite": "sg_source_water", "x": 0, "y": 32},
			{"sprite": "sg_pulse_light", "x": 64, "y": 0},
			{"sprite": "sg_pulse_water", "x": 64, "y": 32},
			{"sprite": "sg_flower_bloom_flourish", "x": 64, "y": 16},
			{"sprite": "sg_flower_bloomed", "x": 32, "y": 16},
			{"sprite": "sg_flower_base", "x": 0, "y": 16},
			{"sprite": "sg_flower_accumulated", "x": 0, "y": 16},
		],
	},
}

var _art_key: String = ""
var _composition: Dictionary = {}
var _textures: Dictionary = {}
var _reduced_motion: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = CANVAS_SIZE
	_composition = composition_for("")


static func known_art_keys() -> Array[String]:
	var keys: Array[String] = []
	for key: String in VIGNETTE_RECIPES.keys():
		keys.append(key)
	keys.sort()
	return keys


static func composition_for(art_key: String) -> Dictionary:
	var clean_key: String = art_key.strip_edges()
	var is_known: bool = VIGNETTE_RECIPES.has(clean_key)
	var template_name: String = FALLBACK_TEMPLATE
	var raw_layers: Array = FALLBACK_LAYERS
	if is_known:
		var recipe: Dictionary = VIGNETTE_RECIPES[clean_key]
		template_name = str(recipe["template"])
		raw_layers = recipe["layers"]
	var layers: Array[Dictionary] = []
	for raw: Dictionary in raw_layers:
		(
			layers
			. append(
				{
					"sprite": ART_DIR + str(raw["sprite"]) + SPRITE_SUFFIX,
					"position": Vector2(int(raw["x"]), int(raw["y"])),
					"scale": 1.0,
					"flip_h": false,
				}
			)
		)
	return {
		"art_key": clean_key if is_known else FALLBACK_KEY,
		"requested_key": clean_key,
		"template": template_name,
		"fallback": not is_known,
		"layers": layers,
	}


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
	var stage_offset := Vector2(
		floor((size.x - CANVAS_SIZE.x) * 0.5),
		floor((size.y - CANVAS_SIZE.y) * 0.5),
	)
	var stage_rect := Rect2(stage_offset, CANVAS_SIZE)
	draw_rect(stage_rect, WarmGardenPalette.CREAM, true)
	draw_rect(
		Rect2(stage_offset + Vector2(1.0, 44.0), Vector2(CANVAS_SIZE.x - 2.0, 19.0)),
		WarmGardenPalette.CREAM_SHADOW,
		true,
	)
	draw_rect(stage_rect.grow(-1.0), WarmGardenPalette.CREAM_SHADOW, false, 1.0)
	for layer: Dictionary in _composition.get("layers", []):
		var texture: Texture2D = _texture_for(str(layer["sprite"]))
		if texture == null:
			continue
		var pos: Vector2 = layer["position"]
		var draw_pos := stage_offset + Vector2(floor(pos.x), floor(pos.y))
		draw_texture(texture, draw_pos)
	draw_rect(stage_rect.grow(-0.5), WarmGardenPalette.BARK, false, 1.0)
