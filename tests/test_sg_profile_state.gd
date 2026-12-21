extends GdToolsTest

## Tests for the pure Signal Garden profile state model (FR-1, FR-2, NFR-1, AC-1).

const SgState := preload("res://games/signal_garden/core/sg_profile_state.gd")
const STATE_SCRIPT_PATH: String = "res://games/signal_garden/core/sg_profile_state.gd"
const FORBIDDEN_TOKENS: Array[String] = [
	"SceneTree",
	"Node",
	"get_tree",
	"autoload",
	"FileAccess",
	"DirAccess",
	"HTTPRequest",
	"HTTPClient",
	"TCPServer",
	"StreamPeer",
	"RandomNumberGenerator",
	"randf",
	"randi",
	"store_string",
	"make_dir",
]


func test_defaults_shape_and_types() -> void:
	var state: Dictionary = SgState.defaults()
	assert_eq(state.size(), 5)
	assert_eq(state["completed_cards"], [])
	assert_eq(state["unlocked_postcards"], [])
	assert_eq(state["last_mode"], "cards")
	assert_eq(state["last_card_id"], "")
	assert_eq(state["sandbox"], {})
	assert_eq(typeof(state["completed_cards"]), TYPE_ARRAY)
	assert_eq(typeof(state["unlocked_postcards"]), TYPE_ARRAY)
	assert_eq(typeof(state["last_mode"]), TYPE_STRING)
	assert_eq(typeof(state["last_card_id"]), TYPE_STRING)
	assert_eq(typeof(state["sandbox"]), TYPE_DICTIONARY)


func test_normalize_non_dictionary_returns_defaults() -> void:
	var expected: Dictionary = SgState.defaults()
	for bad_value: Variant in [null, 3, 2.5, "text", [], [1, 2], true]:
		var normalized: Dictionary = SgState.normalize(bad_value)
		assert_eq(normalized, expected, "value %s should default" % str(bad_value))


func test_string_lists_trim_drop_invalid_and_dedupe_in_order() -> void:
	var raw: Dictionary = {
		"completed_cards":
		[" card_02 ", "card_01", "card_02", "", "   ", 7, null, true, "card_03", "card_01"],
		"unlocked_postcards": ["postcard_a", "postcard_a", 4.5, "postcard_b", "  "],
	}
	var state: Dictionary = SgState.normalize(raw)
	assert_eq(state["completed_cards"], ["card_02", "card_01", "card_03"])
	assert_eq(state["unlocked_postcards"], ["postcard_a", "postcard_b"])
	for bad_value: Variant in ["card_01", 5, {"a": 1}, true, null]:
		var reset: Dictionary = (
			SgState
			. normalize(
				{
					"completed_cards": bad_value,
					"unlocked_postcards": bad_value,
				}
			)
		)
		assert_eq(reset["completed_cards"], [])
		assert_eq(reset["unlocked_postcards"], [])


func test_last_mode_accepts_only_cards_and_sandbox() -> void:
	assert_true(SgState.is_valid_last_mode("cards"))
	assert_true(SgState.is_valid_last_mode("sandbox"))
	assert_false(SgState.is_valid_last_mode("Cards"))
	assert_false(SgState.is_valid_last_mode("cinema"))
	assert_eq(SgState.VALID_LAST_MODES, ["cards", "sandbox"])
	assert_eq(SgState.DEFAULT_LAST_MODE, "cards")
	assert_eq(SgState.normalize_last_mode("cards"), "cards")
	assert_eq(SgState.normalize_last_mode("sandbox"), "sandbox")
	assert_eq(SgState.normalize_last_mode("  sandbox  "), "sandbox")
	for bad_value: Variant in ["Cards", "SANDBOX", "cinema", "", "   ", null, 1, true, []]:
		assert_eq(SgState.normalize_last_mode(bad_value), "cards", str(bad_value))
	assert_eq(SgState.normalize({"last_mode": "sandbox"})["last_mode"], "sandbox")
	assert_eq(SgState.normalize({"last_mode": "nope"})["last_mode"], "cards")
	assert_eq(SgState.normalize({"last_mode": 5})["last_mode"], "cards")


func test_last_card_id_is_trimmed_string_or_empty() -> void:
	assert_eq(SgState.normalize_last_card_id("  card_03  "), "card_03")
	assert_eq(SgState.normalize_last_card_id("card_03"), "card_03")
	assert_eq(SgState.normalize_last_card_id("   "), "")
	assert_eq(SgState.normalize({"last_card_id": "  card_07  "})["last_card_id"], "card_07")
	for bad_value: Variant in [null, 7, 2.5, true, [], {}]:
		assert_eq(SgState.normalize_last_card_id(bad_value), "")
		assert_eq(SgState.normalize({"last_card_id": bad_value})["last_card_id"], "")


func test_sandbox_preserves_object_and_defaults_on_wrong_type() -> void:
	var raw_sandbox: Dictionary = {
		"seed": 7,
		"notes": {"draft": true, "tags": ["a", "b"]},
		"levels": [1, 2, 3],
	}
	var state: Dictionary = SgState.normalize({"sandbox": raw_sandbox})
	assert_eq(state["sandbox"], raw_sandbox)
	assert_eq(state["sandbox"]["notes"]["draft"], true)
	assert_eq(state["sandbox"]["levels"], [1, 2, 3])
	var copied_sandbox: Dictionary = state["sandbox"]
	copied_sandbox["seed"] = 99
	assert_eq(raw_sandbox["seed"], 7, "normalize should deep-copy sandbox")
	for bad_value: Variant in [null, "object", 5, [], [1, 2], true]:
		assert_eq(SgState.normalize({"sandbox": bad_value})["sandbox"], {})
	var direct_copy: Dictionary = SgState.normalize_sandbox(raw_sandbox)
	assert_eq(direct_copy, raw_sandbox)
	assert_eq(SgState.normalize_sandbox("nope"), {})


func test_state_script_is_pure_and_refcounted() -> void:
	var source_text: String = FileAccess.get_file_as_string(STATE_SCRIPT_PATH)
	assert_false(source_text.is_empty())
	for token: String in FORBIDDEN_TOKENS:
		assert_false(source_text.contains(token), "sg_profile_state.gd references %s" % token)
	var state_script: Variant = SgState.new()
	assert_eq(state_script.get_class(), "RefCounted")
	assert_false(state_script is Node)
