class_name ProfileSchema
extends RefCounted

## Pure Signal Garden profile schema v1 parsing, normalization, migration, and
## deterministic serialization (FR-1, FR-2, NFR-1, NFR-2).
## Pure data logic only: no scene tree, file access, network, or randomness.

enum ErrorCode {
	NONE,
	MALFORMED_JSON,
	NON_OBJECT_ROOT,
	MISSING_SCHEMA_VERSION,
	INVALID_SCHEMA_VERSION,
	FUTURE_SCHEMA_VERSION,
	INVALID_STRUCTURE,
}

const SgState := preload("res://games/signal_garden/core/sg_profile_state.gd")
const SCHEMA_VERSION: int = 1
const CURRENT_SCHEMA_VERSION: int = SCHEMA_VERSION
const DISPLAY_MODE_BORDERLESS: String = "borderless"
const DISPLAY_MODE_WINDOWED: String = "windowed"
const VALID_DISPLAY_MODES: Array[String] = [DISPLAY_MODE_BORDERLESS, DISPLAY_MODE_WINDOWED]
const DEFAULT_DISPLAY_MODE: String = DISPLAY_MODE_BORDERLESS
const DEFAULT_VOLUME: float = 1.0


class ProfileError:
	extends RefCounted
	var code: int = ErrorCode.NONE
	var path: String = ""
	var message: String = ""

	func _init(p_code: int = ErrorCode.NONE, p_path: String = "", p_message: String = "") -> void:
		code = p_code
		path = p_path
		message = p_message

	func is_error() -> bool:
		return code != ErrorCode.NONE


class ParseResult:
	extends RefCounted
	var profile: Variant = null
	var errors: Array[ProfileError] = []

	func is_ok() -> bool:
		return errors.is_empty() and profile != null

	func has_error_code(code: int) -> bool:
		for error: ProfileError in errors:
			if error.code == code:
				return true
		return false


static func defaults() -> Dictionary:
	return normalize({})


## Normalizes any profile-shaped dictionary to the canonical schema v1 shape.
##
## Unknown keys are dropped. Invalid leaf values fall back to documented defaults.
static func normalize(data: Dictionary) -> Dictionary:
	var settings: Dictionary = _as_dictionary(data.get("settings", {}))
	var games: Dictionary = _as_dictionary(data.get("games", {}))
	var signal_garden: Dictionary = _as_dictionary(games.get("signal_garden", {}))
	return {
		"schema_version": SCHEMA_VERSION,
		"settings": _normalize_settings(settings),
		"games": {"signal_garden": SgState.normalize(signal_garden)},
	}


static func is_valid_display_mode(mode: String) -> bool:
	return VALID_DISPLAY_MODES.has(mode)


static func normalize_display_mode(value: Variant) -> String:
	if typeof(value) == TYPE_STRING:
		var mode: String = (value as String).strip_edges()
		if is_valid_display_mode(mode):
			return mode
	return DEFAULT_DISPLAY_MODE


## Parses raw JSON text into a normalized schema v1 profile or structured errors.
static func parse_json(text: String) -> ParseResult:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return _single_error(
			ErrorCode.MALFORMED_JSON, "$", "malformed JSON: %s" % json.get_error_message()
		)
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return _single_error(ErrorCode.NON_OBJECT_ROOT, "$", "profile root must be a JSON object")
	return parse_dictionary(_normalize_json_numbers(parsed))


static func parse_dictionary(data: Dictionary) -> ParseResult:
	var errors: Array[ProfileError] = []
	_check_structure(data, errors)
	var result: ParseResult = ParseResult.new()
	if errors.is_empty():
		result.profile = normalize(data)
	result.errors = errors
	return result


## Normalizes a supported schema version to the current profile shape.
##
## Only schema version 1 exists today; missing, invalid, or future versions
## fall back to defaults. Future versions are reported by parse_json as
## FUTURE_SCHEMA_VERSION so callers can back up the original file.
static func migrate(data: Dictionary) -> Dictionary:
	var normalized_numbers: Variant = _normalize_json_numbers(data)
	if not (normalized_numbers is Dictionary):
		return defaults()
	var source: Dictionary = normalized_numbers
	var version: Variant = source.get("schema_version", null)
	if typeof(version) != TYPE_INT or version != SCHEMA_VERSION:
		return defaults()
	return normalize(source)


## Serializes a profile deterministically with sorted keys, tab indentation,
## and a trailing newline. Round-tripping the output is byte-stable.
static func serialize(profile: Dictionary) -> String:
	var normalized: Dictionary = normalize(profile)
	return JSON.stringify(normalized, "\t", true) + "\n"


static func _normalize_settings(settings: Dictionary) -> Dictionary:
	var audio: Dictionary = _as_dictionary(settings.get("audio", {}))
	var accessibility: Dictionary = _as_dictionary(settings.get("accessibility", {}))
	var display: Dictionary = _as_dictionary(settings.get("display", {}))
	return {
		"audio":
		{
			"master": _normalize_volume(audio.get("master", DEFAULT_VOLUME)),
			"sfx": _normalize_volume(audio.get("sfx", DEFAULT_VOLUME)),
			"ambient": _normalize_volume(audio.get("ambient", DEFAULT_VOLUME)),
			"muted": _normalize_bool(audio.get("muted", false), false),
		},
		"accessibility":
		{
			"reduced_motion": _normalize_bool(accessibility.get("reduced_motion", false), false),
			"signal_labels": _normalize_bool(accessibility.get("signal_labels", false), false),
		},
		"display": {"mode": normalize_display_mode(display.get("mode", DEFAULT_DISPLAY_MODE))},
	}


static func _normalize_volume(value: Variant) -> float:
	if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
		return DEFAULT_VOLUME
	var number: float = float(value)
	if not is_finite(number):
		return DEFAULT_VOLUME
	if number < 0.0 or number > 1.0:
		return DEFAULT_VOLUME
	return number


static func _normalize_bool(value: Variant, default_value: bool) -> bool:
	if typeof(value) == TYPE_BOOL:
		return value
	return default_value


static func _as_dictionary(value: Variant) -> Dictionary:
	if value is Dictionary:
		return value
	return {}


static func _check_structure(data: Dictionary, errors: Array[ProfileError]) -> void:
	_check_schema_version(data, errors)
	_check_section(data, "settings", errors)
	_check_section(data, "games", errors)
	var settings: Variant = data.get("settings", null)
	if settings is Dictionary:
		for section: String in ["audio", "accessibility", "display"]:
			_check_section(settings, section, errors, "settings")
	var games: Variant = data.get("games", null)
	if games is Dictionary:
		_check_section(games, "signal_garden", errors, "games")


static func _check_schema_version(data: Dictionary, errors: Array[ProfileError]) -> void:
	if not data.has("schema_version"):
		_err(
			errors,
			ErrorCode.MISSING_SCHEMA_VERSION,
			"schema_version",
			"missing key 'schema_version'"
		)
		return
	var version: Variant = data["schema_version"]
	if typeof(version) != TYPE_INT:
		_err(
			errors,
			ErrorCode.INVALID_SCHEMA_VERSION,
			"schema_version",
			"'schema_version' must be an integer"
		)
		return
	if version > SCHEMA_VERSION:
		_err(
			errors,
			ErrorCode.FUTURE_SCHEMA_VERSION,
			"schema_version",
			"schema_version %d is newer than supported version %d" % [version, SCHEMA_VERSION]
		)
		return
	if version != SCHEMA_VERSION:
		_err(
			errors,
			ErrorCode.INVALID_SCHEMA_VERSION,
			"schema_version",
			"'schema_version' must be %d" % SCHEMA_VERSION
		)


static func _check_section(
	data: Dictionary, key: String, errors: Array[ProfileError], prefix: String = ""
) -> void:
	if not data.has(key):
		return
	var value: Variant = data[key]
	if value is Dictionary:
		return
	var path: String = key if prefix.is_empty() else "%s.%s" % [prefix, key]
	_err(errors, ErrorCode.INVALID_STRUCTURE, path, "'%s' must be an object" % path)


static func _normalize_json_numbers(value: Variant) -> Variant:
	if value is Dictionary:
		var result: Dictionary = {}
		var source: Dictionary = value
		for key: Variant in source.keys():
			result[key] = _normalize_json_numbers(source[key])
		return result
	if value is Array:
		var result_array: Array = []
		var source_array: Array = value
		for item: Variant in source_array:
			result_array.append(_normalize_json_numbers(item))
		return result_array
	if typeof(value) == TYPE_FLOAT:
		var number: float = value
		if is_finite(number) and number == floor(number):
			if number >= -9007199254740992.0 and number <= 9007199254740992.0:
				return int(number)
	return value


static func _single_error(code: int, path: String, message: String) -> ParseResult:
	var result: ParseResult = ParseResult.new()
	result.errors.append(ProfileError.new(code, path, message))
	return result


static func _err(errors: Array[ProfileError], code: int, path: String, message: String) -> void:
	errors.append(ProfileError.new(code, path, message))
