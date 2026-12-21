# gdlint: disable=max-public-methods
extends GdToolsTest

## Phase 2 AudioDirector and bus layout tests (FR-5, NFR-4, AC-5).

const AudioDirectorScript := preload("res://autoload/audio_director.gd")
const ProfileStoreScript := preload("res://autoload/profile_store.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const PROJECT_PATH: String = "res://project.godot"
const BUS_LAYOUT_PATH: String = "res://default_bus_layout.tres"
const TEST_PATH: String = "user://audio_director_test.json"

var _saved_path: String = "user://profile.json"
var _saved_profile: Dictionary = {}


func before_each() -> void:
	var store: Node = get_node("/root/ProfileStore")
	_saved_path = str(store.call("get_profile_path"))
	_saved_profile = (store.call("get_profile") as Dictionary).duplicate(true)
	_cleanup_path(TEST_PATH)
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")


func after_each() -> void:
	var store: Node = get_node("/root/ProfileStore")
	_cleanup_path(TEST_PATH)
	var file: FileAccess = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(ProfileSchemaCore.serialize(_saved_profile))
		file.close()
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")
	_cleanup_path(TEST_PATH)
	store.call("set_profile_path", _saved_path)
	var director: Node = get_node_or_null("/root/AudioDirector")
	if director != null:
		director.call("apply_profile_audio")


func test_bus_layout_autoload_and_default_setting_are_wired() -> void:
	assert_true(FileAccess.file_exists(BUS_LAYOUT_PATH))
	var layout_text: String = FileAccess.get_file_as_string(BUS_LAYOUT_PATH)
	assert_string_contains(layout_text, 'type="AudioBusLayout"')
	for bus_name: String in AudioDirectorScript.BUS_NAMES:
		assert_gte(AudioServer.get_bus_index(bus_name), 0, "bus exists: " + bus_name)
	assert_eq(str(ProjectSettings.get_setting("audio/buses/default_bus_layout")), BUS_LAYOUT_PATH)
	assert_eq(
		str(ProjectSettings.get_setting("autoload/AudioDirector")),
		"*res://autoload/audio_director.gd"
	)
	var project_text: String = FileAccess.get_file_as_string(PROJECT_PATH)
	var profile_index: int = project_text.find("ProfileStore=")
	var display_index: int = project_text.find("DisplayAdapter=")
	var audio_index: int = project_text.find("AudioDirector=")
	assert_gte(profile_index, 0)
	assert_gte(display_index, 0)
	assert_gte(audio_index, 0)
	assert_lt(profile_index, display_index)
	assert_lt(profile_index, audio_index)


func test_apply_profile_audio_maps_volumes_and_mute_to_buses() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	store.call("set_master_volume", 0.5)
	store.call("set_sfx_volume", 0.25)
	store.call("set_ambient_volume", 0.75)
	store.call("set_muted", false)
	_assert_bus_db("Master", linear_to_db(0.5))
	_assert_bus_db("SFX", linear_to_db(0.25))
	_assert_bus_db("Ambient", linear_to_db(0.75))
	for bus_name: String in AudioDirectorScript.BUS_NAMES:
		assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index(bus_name)))
	director.call("apply_profile_audio")
	director.call("apply_profile_audio")
	_assert_bus_db("Master", linear_to_db(0.5))
	store.call("set_muted", true)
	for bus_name: String in AudioDirectorScript.BUS_NAMES:
		assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(bus_name)))
	store.call("set_muted", false)
	store.call("set_master_volume", 0.0)
	_assert_bus_db("Master", AudioDirectorScript.MIN_VOLUME_DB)
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")))


func test_apply_audio_clamps_and_handles_missing_buses() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	director.call("apply_audio", 0.0, 2.0, NAN, false)
	_assert_bus_db("Master", AudioDirectorScript.MIN_VOLUME_DB)
	_assert_bus_db("SFX", 0.0)
	_assert_bus_db("Ambient", 0.0)
	director.call("apply_audio", -1.0, INF, 0.5, true)
	_assert_bus_db("Master", AudioDirectorScript.MIN_VOLUME_DB)
	_assert_bus_db("SFX", 0.0)
	_assert_bus_db("Ambient", linear_to_db(0.5))
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambient")))
	assert_false(bool(director.call("apply_bus_volume", "MissingBus", 0.5, false)))
	assert_true(bool(director.call("apply_bus_volume", "Master", 0.5, false)))


func test_volume_helpers_are_safe_and_clamped() -> void:
	assert_almost_eq(AudioDirectorScript.clamp_volume(-0.5), 0.0, 0.0001)
	assert_almost_eq(AudioDirectorScript.clamp_volume(0.25), 0.25, 0.0001)
	assert_almost_eq(AudioDirectorScript.clamp_volume(1.5), 1.0, 0.0001)
	assert_almost_eq(AudioDirectorScript.clamp_volume(NAN), 1.0, 0.0001)
	assert_almost_eq(AudioDirectorScript.clamp_volume(INF), 1.0, 0.0001)
	assert_almost_eq(AudioDirectorScript.linear_to_db_safe(0.0), -80.0, 0.0001)
	assert_almost_eq(AudioDirectorScript.linear_to_db_safe(-4.0), -80.0, 0.0001)
	assert_almost_eq(AudioDirectorScript.linear_to_db_safe(1.0), 0.0, 0.0001)
	assert_almost_eq(AudioDirectorScript.linear_to_db_safe(0.5), linear_to_db(0.5), 0.001)


func test_bind_profile_store_rebinds_and_deduplicates_signal() -> void:
	var first: Node = _new_store()
	var second: Node = _new_store()
	var director: Node = audit_free_director()
	director.call("bind_profile_store", first)
	director.call("bind_profile_store", first)
	first.call("set_master_volume", 0.4)
	_assert_bus_db("Master", linear_to_db(0.4))
	director.call("bind_profile_store", second)
	first.call("set_master_volume", 0.9)
	_assert_bus_db("Master", linear_to_db(0.4))
	second.call("set_master_volume", 0.2)
	_assert_bus_db("Master", linear_to_db(0.2))


func audit_free_director() -> Node:
	var director: Node = auto_free(AudioDirectorScript.new())
	director.call("bind_profile_store", null)
	return director


func _new_store() -> Node:
	var store: Node = auto_free(ProfileStoreScript.new())
	store.call("set_profile_path", TEST_PATH)
	store.call("load_profile")
	return store


func _new_director(store: Node) -> Node:
	var director: Node = AudioDirectorScript.new()
	director.call("bind_profile_store", store)
	add_child_auto_free(director)
	return director


func _assert_bus_db(bus_name: String, expected_db: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	assert_gte(index, 0, "bus exists: " + bus_name)
	assert_almost_eq(AudioServer.get_bus_volume_db(index), expected_db, 0.01, bus_name)


func _cleanup_path(path: String) -> void:
	for candidate: String in [path, path + ".bak", path + ".tmp"]:
		var absolute_path: String = ProjectSettings.globalize_path(candidate)
		if FileAccess.file_exists(candidate) or DirAccess.dir_exists_absolute(absolute_path):
			DirAccess.remove_absolute(absolute_path)
