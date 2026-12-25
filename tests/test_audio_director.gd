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


func test_cue_catalog_and_voice_pool_route_all_cues_to_sfx_bus() -> void:
	assert_eq(AudioDirectorScript.CUE_NAMES.size(), 8)
	for cue_name: String in AudioDirectorScript.CUE_NAMES:
		assert_true(AudioDirectorScript.CUE_CATALOG.has(cue_name), cue_name)
		assert_eq(
			str(AudioDirectorScript.CUE_CATALOG[cue_name]),
			"res://assets/audio/sfx/" + cue_name + ".wav",
			cue_name
		)
		assert_true(ResourceLoader.exists(str(AudioDirectorScript.CUE_CATALOG[cue_name])), cue_name)
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	assert_true(bool(director.call("has_cue", "place")))
	var voices: Array = director.call("voice_players")
	assert_eq(voices.size(), AudioDirectorScript.VOICE_POOL_SIZE)
	assert_eq(_count_children_matching(director, "SfxVoice"), AudioDirectorScript.VOICE_POOL_SIZE)
	for voice: AudioStreamPlayer in voices:
		assert_eq(voice.bus, AudioDirectorScript.SFX_BUS)
	assert_true(bool(director.call("play_cue", "pulse_hum")))
	var pulse_voice: AudioStreamPlayer = voices[0] as AudioStreamPlayer
	assert_not_null(pulse_voice.stream)
	if pulse_voice.stream is AudioStreamWAV:
		assert_eq((pulse_voice.stream as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_DISABLED)
	for cue_name: String in AudioDirectorScript.CUE_NAMES:
		assert_true(bool(director.call("play_cue", cue_name)), cue_name)
	for voice: AudioStreamPlayer in director.call("voice_players"):
		assert_eq(voice.bus, AudioDirectorScript.SFX_BUS)
		assert_not_null(voice.stream)
	# Overlapping cues beyond the pool size reuse the capped players without creating extras.
	for index: int in range(AudioDirectorScript.VOICE_POOL_SIZE * 3):
		var cue_name: String = AudioDirectorScript.CUE_NAMES[index % 8]
		assert_true(bool(director.call("play_cue", cue_name)), cue_name)
	assert_eq(_count_children_matching(director, "SfxVoice"), AudioDirectorScript.VOICE_POOL_SIZE)
	assert_eq((director.call("voice_players") as Array).size(), AudioDirectorScript.VOICE_POOL_SIZE)
	assert_eq(_count_children_matching(director, "AmbientPlayer"), 1)
	assert_eq(_count_children_matching(director, "PulseHumPlayer"), 1)


func test_play_cue_unknown_and_unloadable_streams_return_false() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	var voices_before: int = _count_children_matching(director, "SfxVoice")
	assert_false(bool(director.call("play_cue", "not_a_cue")))
	assert_false(bool(director.call("play_cue", "")))
	assert_false(bool(director.call("has_cue", "not_a_cue")))
	assert_false(bool(director.call("set_cue_path", "not_a_cue", "res://missing.wav")))
	assert_true(
		bool(director.call("set_cue_path", "place", "res://assets/audio/sfx/missing_test.wav"))
	)
	assert_false(bool(director.call("play_cue", "place")))
	assert_true(bool(director.call("set_cue_path", "place", "res://project.godot")))
	assert_false(bool(director.call("play_cue", "place")))
	assert_true(
		bool(director.call("set_cue_path", "place", str(AudioDirectorScript.CUE_CATALOG["place"])))
	)
	assert_true(bool(director.call("play_cue", "place")))
	assert_eq(_count_children_matching(director, "SfxVoice"), voices_before)


func test_ambient_starts_reduced_loops_and_respects_ambient_bus() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	var ambient: AudioStreamPlayer = director.call("ambient_player") as AudioStreamPlayer
	assert_not_null(ambient)
	assert_eq(ambient.bus, AudioDirectorScript.AMBIENT_BUS)
	assert_almost_eq(ambient.volume_db, AudioDirectorScript.AMBIENT_GAIN_DB, 0.001)
	assert_lt(ambient.volume_db, 0.0)
	assert_not_null(ambient.stream)
	if ambient.stream is AudioStreamOggVorbis:
		assert_true((ambient.stream as AudioStreamOggVorbis).loop)
	assert_true(ambient.playing)
	assert_true(bool(director.call("is_ambient_playing")))
	assert_true(bool(director.call("start_ambient")))
	assert_eq(_count_children_matching(director, "AmbientPlayer"), 1)
	assert_is(director.call("ambient_player"), ambient)
	store.call("set_ambient_volume", 0.5)
	store.call("set_sfx_volume", 0.75)
	store.call("set_master_volume", 0.9)
	store.call("set_muted", false)
	_assert_bus_db("Ambient", linear_to_db(0.5))
	_assert_bus_db("SFX", linear_to_db(0.75))
	_assert_bus_db("Master", linear_to_db(0.9))
	store.call("set_muted", true)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambient")))
	assert_true(ambient.playing)
	store.call("set_muted", false)
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambient")))
	director.call("stop_ambient")
	assert_false(ambient.playing)
	assert_false(bool(director.call("is_ambient_playing")))
	director.call("stop_ambient")
	assert_true(bool(director.call("start_ambient")))
	assert_true(ambient.playing)
	director.get_parent().remove_child(director)
	assert_false(ambient.playing)
	assert_false(bool(director.call("is_ambient_playing")))


func test_pulse_hum_single_instance_respects_sfx_bus_and_stops_on_exit() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	var pulse: AudioStreamPlayer = director.call("pulse_hum_player") as AudioStreamPlayer
	assert_not_null(pulse)
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_true(bool(director.call("start_pulse_hum")))
	assert_true(pulse.playing)
	assert_eq(pulse.bus, AudioDirectorScript.SFX_BUS)
	assert_not_null(pulse.stream)
	if pulse.stream is AudioStreamWAV:
		assert_ne((pulse.stream as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_DISABLED)
	assert_true(bool(director.call("is_pulse_hum_active")))
	assert_true(bool(director.call("start_pulse_hum")))
	director.call("set_pulse_hum", true)
	assert_eq(_count_children_matching(director, "PulseHumPlayer"), 1)
	assert_is(director.call("pulse_hum_player"), pulse)
	store.call("set_sfx_volume", 0.25)
	store.call("set_muted", false)
	_assert_bus_db("SFX", linear_to_db(0.25))
	store.call("set_muted", true)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	assert_true(pulse.playing)
	store.call("set_muted", false)
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	director.call("stop_pulse_hum", true)
	assert_false(pulse.playing)
	assert_false(bool(director.call("is_pulse_hum_active")))
	director.call("stop_pulse_hum", true)
	director.call("set_pulse_hum", false)
	assert_false(bool(director.call("is_pulse_hum_active")))
	# Missing pulse-hum stream warns and returns false via catalog path injection.
	assert_true(
		bool(director.call("set_cue_path", "pulse_hum", "res://assets/audio/sfx/missing.wav"))
	)
	assert_false(bool(director.call("start_pulse_hum")))
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_true(
		bool(
			director.call(
				"set_cue_path", "pulse_hum", str(AudioDirectorScript.CUE_CATALOG["pulse_hum"])
			)
		)
	)
	assert_true(bool(director.call("start_pulse_hum")))
	assert_true(pulse.playing)
	assert_true(bool(director.call("is_ambient_playing")))
	director.get_parent().remove_child(director)
	assert_false(pulse.playing)
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_false(bool(director.call("is_ambient_playing")))


func test_pulse_hum_fade_in_out_lifecycle() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	var pulse: AudioStreamPlayer = director.call("pulse_hum_player") as AudioStreamPlayer
	assert_true(bool(director.call("start_pulse_hum")))
	assert_true(bool(director.call("is_pulse_hum_active")))
	assert_true(pulse.playing)
	assert_lt(pulse.volume_db, 0.0)
	await _wait_ms(100)
	assert_true(pulse.playing)
	assert_true(bool(director.call("is_pulse_hum_active")))
	assert_almost_eq(pulse.volume_db, 0.0, 0.01)
	director.call("stop_pulse_hum")
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_true(pulse.playing)
	await _wait_ms(100)
	assert_false(pulse.playing)
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_almost_eq(pulse.volume_db, 0.0, 0.01)


func test_pulse_hum_rapid_toggle_and_exit_tree_cleanup() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	var pulse: AudioStreamPlayer = director.call("pulse_hum_player") as AudioStreamPlayer
	assert_true(bool(director.call("start_pulse_hum")))
	director.call("stop_pulse_hum")
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_true(bool(director.call("start_pulse_hum")))
	assert_true(bool(director.call("is_pulse_hum_active")))
	assert_true(pulse.playing)
	await _wait_ms(100)
	assert_true(pulse.playing)
	assert_true(bool(director.call("is_pulse_hum_active")))
	assert_almost_eq(pulse.volume_db, 0.0, 0.01)
	director.call("stop_pulse_hum")
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_true(pulse.playing)
	director.get_parent().remove_child(director)
	assert_false(pulse.playing)
	assert_false(bool(director.call("is_pulse_hum_active")))
	assert_almost_eq(pulse.volume_db, 0.0, 0.01)


func test_play_cue_overrides_gain_and_pitch_and_resets_reused_voices() -> void:
	var store: Node = _new_store()
	var director: Node = _new_director(store)
	var voices: Array = director.call("voice_players")
	assert_true(bool(director.call("play_cue", "ui_click", -3.0, 0.82)))
	assert_almost_eq((voices[0] as AudioStreamPlayer).volume_db, -3.0, 0.001)
	assert_almost_eq((voices[0] as AudioStreamPlayer).pitch_scale, 0.82, 0.001)
	assert_true(bool(director.call("play_cue", "ui_click", NAN, NAN)))
	assert_almost_eq((voices[1] as AudioStreamPlayer).volume_db, 0.0, 0.001)
	assert_almost_eq((voices[1] as AudioStreamPlayer).pitch_scale, 1.0, 0.001)
	assert_true(bool(director.call("play_cue", "ui_click", INF, -INF)))
	assert_almost_eq((voices[2] as AudioStreamPlayer).volume_db, 0.0, 0.001)
	assert_almost_eq((voices[2] as AudioStreamPlayer).pitch_scale, 1.0, 0.001)
	assert_true(bool(director.call("play_cue", "ui_click", 20.0, 10.0)))
	assert_almost_eq((voices[3] as AudioStreamPlayer).volume_db, 6.0, 0.001)
	assert_almost_eq((voices[3] as AudioStreamPlayer).pitch_scale, 4.0, 0.001)
	assert_true(bool(director.call("play_cue", "ui_click", -120.0, 0.0)))
	assert_almost_eq((voices[4] as AudioStreamPlayer).volume_db, -80.0, 0.001)
	assert_almost_eq((voices[4] as AudioStreamPlayer).pitch_scale, 1.0, 0.001)
	assert_true(bool(director.call("play_cue", "ui_click", -120.0, 0.1)))
	assert_almost_eq((voices[5] as AudioStreamPlayer).volume_db, -80.0, 0.001)
	assert_almost_eq((voices[5] as AudioStreamPlayer).pitch_scale, 0.25, 0.001)
	assert_true(bool(director.call("play_cue", "ui_click", -5.0, -2.0)))
	assert_almost_eq((voices[6] as AudioStreamPlayer).volume_db, -5.0, 0.001)
	assert_almost_eq((voices[6] as AudioStreamPlayer).pitch_scale, 1.0, 0.001)
	assert_true(bool(director.call("play_cue", "ui_click", -3.0, 0.82)))
	# Reusing every voice with single-arg defaults clears all prior gain/pitch overrides.
	for _i: int in range(AudioDirectorScript.VOICE_POOL_SIZE):
		assert_true(bool(director.call("play_cue", "place")))
	for voice: AudioStreamPlayer in voices:
		assert_almost_eq(voice.volume_db, 0.0, 0.001)
		assert_almost_eq(voice.pitch_scale, 1.0, 0.001)


func _wait_ms(duration_ms: int) -> void:
	var deadline: int = Time.get_ticks_msec() + duration_ms
	while Time.get_ticks_msec() < deadline:
		await wait_process_frame()


func _count_children_matching(root: Node, prefix: String) -> int:
	var total: int = 0
	for child: Node in root.get_children():
		if str(child.name).begins_with(prefix):
			total += 1
	return total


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
