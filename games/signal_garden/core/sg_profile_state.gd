class_name SgProfileState
extends RefCounted

## Pure validation and normalization for the `games.signal_garden` profile section.
## Pure data logic only: no scene tree, file access, network, or randomness (FR-1, FR-2).

const SgSandbox := preload("res://games/signal_garden/core/sg_sandbox_state.gd")

const VALID_LAST_MODES: Array[String] = ["cards", "sandbox"]
const DEFAULT_LAST_MODE: String = "cards"


static func defaults() -> Dictionary:
	return {
		"completed_cards": [],
		"unlocked_postcards": [],
		"last_mode": DEFAULT_LAST_MODE,
		"last_card_id": "",
		"sandbox": SgSandbox.defaults(),
	}


static func normalize(data: Variant) -> Dictionary:
	var source: Dictionary = {}
	if data is Dictionary:
		source = data
	return {
		"completed_cards": normalize_string_list(source.get("completed_cards", [])),
		"unlocked_postcards": normalize_string_list(source.get("unlocked_postcards", [])),
		"last_mode": normalize_last_mode(source.get("last_mode", DEFAULT_LAST_MODE)),
		"last_card_id": normalize_last_card_id(source.get("last_card_id", "")),
		"sandbox": normalize_sandbox(source.get("sandbox", {})),
	}


static func is_valid_last_mode(mode: String) -> bool:
	return VALID_LAST_MODES.has(mode)


static func normalize_last_mode(value: Variant) -> String:
	if typeof(value) == TYPE_STRING:
		var mode: String = (value as String).strip_edges()
		if is_valid_last_mode(mode):
			return mode
	return DEFAULT_LAST_MODE


static func normalize_last_card_id(value: Variant) -> String:
	if typeof(value) != TYPE_STRING:
		return ""
	return (value as String).strip_edges()


static func normalize_string_list(value: Variant) -> Array:
	var result: Array = []
	if not (value is Array):
		return result
	var seen: Dictionary = {}
	for item: Variant in value:
		if typeof(item) != TYPE_STRING:
			continue
		var text: String = (item as String).strip_edges()
		if text.is_empty() or seen.has(text):
			continue
		seen[text] = true
		result.append(text)
	return result


static func normalize_sandbox(value: Variant) -> Dictionary:
	return SgSandbox.normalize(value)
