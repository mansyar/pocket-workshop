class_name SgPostcardDefinition
extends RefCounted

## Signal Garden postcard metadata schema v1 parsing, validation, and JSON loading (FR-5).
## Pure data and local reads: no scene tree, globals, network, writes, or RNG.
##
## String fields are checked with strip_edges() for emptiness but stored unmodified;
## leading and trailing whitespace is not trimmed.

enum ErrorCode {
	NONE,
	MALFORMED_JSON,
	NON_OBJECT_ROOT,
	FILE_ERROR,
	WRONG_SCHEMA_VERSION,
	MISSING_KEY,
	UNKNOWN_KEY,
	WRONG_TYPE,
	INVALID_VALUE,
}

const SCHEMA_VERSION: int = 1
const ROOT_REQUIRED: Array[String] = [
	"schema_version",
	"id",
	"title_key",
	"big_idea_key",
	"art_key",
]


class PostcardError:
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
	var postcard: Variant = null
	var errors: Array[PostcardError] = []

	func is_ok() -> bool:
		return errors.is_empty() and postcard != null

	func has_error_code(code: int) -> bool:
		for error: PostcardError in errors:
			if error.code == code:
				return true
		return false


class PostcardDefinition:
	extends RefCounted
	var schema_version: int = SCHEMA_VERSION
	var id: String = ""
	var title_key: String = ""
	var big_idea_key: String = ""
	var art_key: String = ""


static func parse_dictionary(data: Dictionary) -> ParseResult:
	var errors: Array[PostcardError] = []
	var postcard: PostcardDefinition = _parse_root(data, errors)
	var result: ParseResult = ParseResult.new()
	if errors.is_empty() and postcard != null:
		result.postcard = postcard
	result.errors = errors
	return result


## Parses postcard metadata JSON text into typed schema v1 definitions.
##
## Godot's JSON parser yields floats for all JSON numbers. Before dictionary
## validation, finite integer-valued floats in [-2^53, 2^53] are normalized to
## ints, so `1.0` is accepted as an integer, while fractional floats (such as
## `1.5`) are rejected with `WRONG_SCHEMA_VERSION`.
static func parse_json(text: String) -> ParseResult:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return _single_error(
			ErrorCode.MALFORMED_JSON, "$", "malformed JSON: %s" % json.get_error_message()
		)
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return _single_error(ErrorCode.NON_OBJECT_ROOT, "$", "postcard root must be a JSON object")
	return parse_dictionary(_normalize_json_numbers(parsed))


static func load_file(path: String) -> ParseResult:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _single_error(
			ErrorCode.FILE_ERROR,
			"$",
			"cannot open postcard file '%s': open error %d" % [path, FileAccess.get_open_error()]
		)
	return parse_json(file.get_as_text())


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
	result.errors.append(PostcardError.new(code, path, message))
	return result


static func _parse_root(data: Dictionary, errors: Array[PostcardError]) -> PostcardDefinition:
	var postcard: PostcardDefinition = PostcardDefinition.new()
	_check_keys(data, ROOT_REQUIRED, errors)
	if data.has("schema_version"):
		var version_value: Variant = data["schema_version"]
		if typeof(version_value) != TYPE_INT or version_value != SCHEMA_VERSION:
			_err(errors, ErrorCode.WRONG_SCHEMA_VERSION, "schema_version", "must be integer 1")
		else:
			postcard.schema_version = version_value
	postcard.id = _require_string(data, "id", "id", errors)
	postcard.title_key = _require_string(data, "title_key", "title_key", errors)
	postcard.big_idea_key = _require_string(data, "big_idea_key", "big_idea_key", errors)
	postcard.art_key = _parse_art_key(data, errors)
	return postcard


static func _parse_art_key(data: Dictionary, errors: Array[PostcardError]) -> String:
	if not data.has("art_key"):
		return ""
	var value: Variant = data["art_key"]
	if typeof(value) != TYPE_STRING:
		_err(errors, ErrorCode.WRONG_TYPE, "art_key", "'art_key' must be a string")
		return ""
	var text: String = value
	if text.strip_edges().is_empty():
		_err(errors, ErrorCode.INVALID_VALUE, "art_key", "'art_key' must not be empty")
		return ""
	if not _is_lowercase_slug(text):
		_err(
			errors,
			ErrorCode.INVALID_VALUE,
			"art_key",
			"'art_key' must be a lowercase slug matching ^[a-z0-9_]+$"
		)
		return ""
	return text


## Accepts only lowercase ASCII letters, digits, and underscores: `^[a-z0-9_]+$`.
static func _is_lowercase_slug(text: String) -> bool:
	for index: int in range(text.length()):
		var code_point: int = text.unicode_at(index)
		var is_lowercase: bool = code_point >= 97 and code_point <= 122
		var is_digit: bool = code_point >= 48 and code_point <= 57
		if not is_lowercase and not is_digit and code_point != 95:
			return false
	return true


static func _require_string(
	data: Dictionary, key: String, path: String, errors: Array[PostcardError]
) -> String:
	if not data.has(key):
		return ""
	var value: Variant = data[key]
	if typeof(value) != TYPE_STRING:
		_err(errors, ErrorCode.WRONG_TYPE, path, "'%s' must be a string" % key)
		return ""
	var text: String = value
	if text.strip_edges().is_empty():
		_err(errors, ErrorCode.INVALID_VALUE, path, "'%s' must not be empty" % key)
		return ""
	return text


static func _check_keys(
	data: Dictionary, required: Array[String], errors: Array[PostcardError]
) -> void:
	for key: String in required:
		if not data.has(key):
			_err(errors, ErrorCode.MISSING_KEY, key, "missing key '%s'" % key)
	var allowed: Dictionary = {}
	for key: String in required:
		allowed[key] = true
	var keys: Array = data.keys()
	keys.sort_custom(_variant_key_less)
	for key: Variant in keys:
		if typeof(key) != TYPE_STRING or not allowed.has(key):
			_err(errors, ErrorCode.UNKNOWN_KEY, str(key), "unknown key")


static func _variant_key_less(a: Variant, b: Variant) -> bool:
	return str(a) < str(b)


static func _err(errors: Array[PostcardError], code: int, path: String, message: String) -> void:
	errors.append(PostcardError.new(code, path, message))
