# gdlint: disable=max-public-methods
extends Node

## Runtime audio owner registered as the `AudioDirector` autoload (FR-5..FR-10, AC-4..AC-6).
##
## Reads the linear master/SFX/Ambient volumes and mute flag from ProfileStore
## and applies them to the named audio buses whenever settings change. Missing
## buses warn and are skipped so the game stays safe on any bus layout.
## Also owns the SFX cue catalog, a capped reusable voice pool, the looping
## ambient bed, and the single-instance pulse hum loop.

const PROFILE_STORE_PATH: String = "/root/ProfileStore"
const MASTER_BUS: String = "Master"
const SFX_BUS: String = "SFX"
const AMBIENT_BUS: String = "Ambient"
const BUS_NAMES: Array[String] = [MASTER_BUS, SFX_BUS, AMBIENT_BUS]
const MIN_VOLUME_DB: float = -80.0
const DEFAULT_VOLUME: float = 1.0

const SFX_DIR: String = "res://assets/audio/sfx/"
const AMBIENT_PATH: String = "res://assets/audio/ambient/garden_ambience.ogg"
const CUE_NAMES: Array[String] = [
	"place",
	"rotate",
	"invalid",
	"valve_toggle",
	"pulse_hum",
	"bloom",
	"card_complete",
	"ui_click",
]
const CUE_CATALOG: Dictionary = {
	"place": SFX_DIR + "place.wav",
	"rotate": SFX_DIR + "rotate.wav",
	"invalid": SFX_DIR + "invalid.wav",
	"valve_toggle": SFX_DIR + "valve_toggle.wav",
	"pulse_hum": SFX_DIR + "pulse_hum.wav",
	"bloom": SFX_DIR + "bloom.wav",
	"card_complete": SFX_DIR + "card_complete.wav",
	"ui_click": SFX_DIR + "ui_click.wav",
}
const PULSE_HUM_CUE: String = "pulse_hum"
const PULSE_HUM_FADE_SECONDS: float = 0.03
const MAX_CUE_VOLUME_DB: float = 6.0
const MIN_PITCH_SCALE: float = 0.25
const MAX_PITCH_SCALE: float = 4.0
const VOICE_POOL_SIZE: int = 8
## Ambient asset is mastered at -10 dBFS peak ceiling (-23.5 dBFS RMS); trim 6 dB further.
const AMBIENT_GAIN_DB: float = -6.0

var _store: Node = null
var _cue_catalog: Dictionary = CUE_CATALOG.duplicate()
var _cue_streams: Dictionary = {}
var _pulse_hum_stream: AudioStream = null
var _ambient_stream: AudioStream = null
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _ambient_player: AudioStreamPlayer = null
var _pulse_hum_player: AudioStreamPlayer = null
var _ambient_started: bool = false
var _pulse_hum_active: bool = false
var _pulse_hum_tween: Tween = null


func _ready() -> void:
	if _store == null:
		bind_profile_store(get_node_or_null(PROFILE_STORE_PATH))
	else:
		_ensure_connected()
	apply_profile_audio()
	start_ambient()


func _exit_tree() -> void:
	stop_ambient()
	stop_pulse_hum(true)
	for voice: AudioStreamPlayer in _voices:
		if voice != null and voice.playing:
			voice.stop()
	_disconnect_store()
	_store = null


## Binds a ProfileStore-compatible node for settings-driven updates (tests and startup).
func bind_profile_store(store: Node) -> void:
	if _store == store:
		_ensure_connected()
		return
	_disconnect_store()
	_store = store
	_ensure_connected()


## Applies the current ProfileStore audio settings to all three buses.
func apply_profile_audio() -> void:
	var store: Node = _resolve_store()
	if store == null or not store.has_method("get_master_volume"):
		apply_audio(DEFAULT_VOLUME, DEFAULT_VOLUME, DEFAULT_VOLUME, false)
		return
	apply_audio(
		float(store.call("get_master_volume")),
		float(store.call("get_sfx_volume")),
		float(store.call("get_ambient_volume")),
		bool(store.call("is_muted"))
	)


## Applies linear volumes (0..1) and one mute flag to Master, SFX, and Ambient.
func apply_audio(master: float, sfx: float, ambient: float, muted: bool) -> void:
	apply_bus_volume(MASTER_BUS, master, muted)
	apply_bus_volume(SFX_BUS, sfx, muted)
	apply_bus_volume(AMBIENT_BUS, ambient, muted)


## Applies one bus by name. Returns false and warns when the bus is not present.
func apply_bus_volume(bus_name: String, volume: float, muted: bool) -> bool:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index < 0:
		push_warning("AudioDirector: missing audio bus '%s'; skipping" % bus_name)
		return false
	AudioServer.set_bus_volume_db(index, linear_to_db_safe(volume))
	AudioServer.set_bus_mute(index, muted)
	return true


## Returns whether a cue name is present in the catalog.
func has_cue(cue: String) -> bool:
	return _cue_catalog.has(cue)


## Overrides a catalog path (tests use this to simulate missing streams).
func set_cue_path(cue: String, path: String) -> bool:
	if not _cue_catalog.has(cue):
		return false
	_cue_catalog[cue] = path
	_cue_streams.erase(cue)
	if cue == PULSE_HUM_CUE:
		_pulse_hum_stream = null
	return true


## Plays a one-shot cue on the SFX bus from the capped voice pool.
## Optional gain/pitch overrides are sanitized and applied on every call so reused voices
## never leak settings from a previous cue. Unknown cues or missing streams return false.
func play_cue(cue: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> bool:
	if not _cue_catalog.has(cue):
		push_warning("AudioDirector: unknown cue '%s'; skipping" % cue)
		return false
	var stream: AudioStream = _stream_for_cue(cue)
	if stream == null:
		push_warning("AudioDirector: missing stream for cue '%s'; skipping" % cue)
		return false
	_ensure_players()
	if _voices.is_empty():
		return false
	var safe_volume_db: float = 0.0
	if is_finite(volume_db):
		safe_volume_db = clampf(volume_db, MIN_VOLUME_DB, MAX_CUE_VOLUME_DB)
	var safe_pitch_scale: float = 1.0
	if is_finite(pitch_scale) and pitch_scale > 0.0:
		safe_pitch_scale = clampf(pitch_scale, MIN_PITCH_SCALE, MAX_PITCH_SCALE)
	var voice: AudioStreamPlayer = _pick_voice()
	voice.stream = stream
	voice.bus = SFX_BUS
	voice.volume_db = safe_volume_db
	voice.pitch_scale = safe_pitch_scale
	voice.play()
	return true


## Starts the looping ambient bed once (idempotent) at reduced gain.
func start_ambient() -> bool:
	_ensure_players()
	if _ambient_player == null:
		return false
	if _ambient_player.playing:
		return true
	var stream: AudioStream = _ambient_stream
	if stream == null:
		if not ResourceLoader.exists(AMBIENT_PATH):
			push_warning("AudioDirector: missing ambient stream '%s'; skipping" % AMBIENT_PATH)
			return false
		var resource: Resource = load(AMBIENT_PATH)
		if resource == null or not (resource is AudioStream):
			push_warning("AudioDirector: missing ambient stream '%s'; skipping" % AMBIENT_PATH)
			return false
		stream = resource as AudioStream
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		_ambient_stream = stream
	_ambient_player.stream = stream
	_ambient_player.bus = AMBIENT_BUS
	_ambient_player.volume_db = AMBIENT_GAIN_DB
	_ambient_player.play()
	_ambient_started = true
	return true


## Stops the ambient bed cleanly (idempotent).
func stop_ambient() -> void:
	if _ambient_player != null and _ambient_player.playing:
		_ambient_player.stop()
	_ambient_started = false


## Starts the single looping pulse-hum player on the SFX bus with a 30 ms fade-in (idempotent).
func start_pulse_hum() -> bool:
	_ensure_players()
	if _pulse_hum_player == null:
		return false
	if _pulse_hum_active and _pulse_hum_player.playing:
		_kill_pulse_hum_tween()
		if is_inside_tree():
			if not is_equal_approx(_pulse_hum_player.volume_db, 0.0):
				_pulse_hum_tween = create_tween()
				_pulse_hum_tween.tween_property(
					_pulse_hum_player, "volume_db", 0.0, PULSE_HUM_FADE_SECONDS
				)
		else:
			_pulse_hum_player.volume_db = 0.0
		return true
	var stream: AudioStream = _pulse_hum_stream_for()
	if stream == null:
		push_warning(
			(
				"AudioDirector: missing pulse hum stream '%s'; skipping"
				% str(_cue_catalog.get(PULSE_HUM_CUE, ""))
			)
		)
		return false
	_kill_pulse_hum_tween()
	if _pulse_hum_player.stream != stream:
		_pulse_hum_player.stream = stream
	_pulse_hum_player.bus = SFX_BUS
	if is_inside_tree():
		if not _pulse_hum_player.playing:
			_pulse_hum_player.volume_db = MIN_VOLUME_DB
			_pulse_hum_player.play()
		_pulse_hum_tween = create_tween()
		_pulse_hum_tween.tween_property(_pulse_hum_player, "volume_db", 0.0, PULSE_HUM_FADE_SECONDS)
	else:
		_pulse_hum_player.volume_db = 0.0
		if not _pulse_hum_player.playing:
			_pulse_hum_player.play()
	_pulse_hum_active = true
	return true


## Stops the pulse-hum loop with a 30 ms fade-out by default, or immediately when requested.
func stop_pulse_hum(immediate: bool = false) -> void:
	_kill_pulse_hum_tween()
	_pulse_hum_active = false
	if _pulse_hum_player == null:
		return
	if immediate or not is_inside_tree() or not _pulse_hum_player.playing:
		if _pulse_hum_player.playing:
			_pulse_hum_player.stop()
		_pulse_hum_player.volume_db = 0.0
		return
	_pulse_hum_tween = create_tween()
	_pulse_hum_tween.tween_property(
		_pulse_hum_player, "volume_db", MIN_VOLUME_DB, PULSE_HUM_FADE_SECONDS
	)
	_pulse_hum_tween.tween_callback(_finish_pulse_hum_stop)


## Single-instance pulse-hum API used by gameplay screens.
func set_pulse_hum(active: bool) -> void:
	if active:
		start_pulse_hum()
	else:
		stop_pulse_hum()


## Returns whether the pulse-hum loop is currently active.
func is_pulse_hum_active() -> bool:
	return _pulse_hum_active and _pulse_hum_player != null and _pulse_hum_player.playing


## Returns whether the ambient bed is currently playing.
func is_ambient_playing() -> bool:
	return _ambient_started and _ambient_player != null and _ambient_player.playing


## Returns the looping ambient player for inspection.
func ambient_player() -> AudioStreamPlayer:
	return _ambient_player


## Returns the single pulse-hum player for inspection.
func pulse_hum_player() -> AudioStreamPlayer:
	return _pulse_hum_player


## Returns the reusable SFX voice pool players for inspection.
func voice_players() -> Array[AudioStreamPlayer]:
	return _voices.duplicate()


## Clamps a linear volume into 0..1; non-finite input falls back to the default volume.
static func clamp_volume(linear: float) -> float:
	if not is_finite(linear):
		return DEFAULT_VOLUME
	return clampf(linear, 0.0, 1.0)


## Converts a linear volume to decibels, flooring silence at MIN_VOLUME_DB.
static func linear_to_db_safe(linear: float) -> float:
	var clamped: float = clamp_volume(linear)
	if clamped <= 0.0:
		return MIN_VOLUME_DB
	return linear_to_db(clamped)


func _ensure_players() -> void:
	if _ambient_player == null:
		_ambient_player = AudioStreamPlayer.new()
		_ambient_player.name = "AmbientPlayer"
		_ambient_player.bus = AMBIENT_BUS
		_ambient_player.volume_db = AMBIENT_GAIN_DB
		add_child(_ambient_player)
	if _pulse_hum_player == null:
		_pulse_hum_player = AudioStreamPlayer.new()
		_pulse_hum_player.name = "PulseHumPlayer"
		_pulse_hum_player.bus = SFX_BUS
		add_child(_pulse_hum_player)
	if _voices.is_empty():
		for index: int in range(VOICE_POOL_SIZE):
			var voice: AudioStreamPlayer = AudioStreamPlayer.new()
			voice.name = "SfxVoice%d" % index
			voice.bus = SFX_BUS
			add_child(voice)
			_voices.append(voice)


func _pick_voice() -> AudioStreamPlayer:
	var count: int = _voices.size()
	for offset: int in range(count):
		var index: int = (_next_voice + offset) % count
		if not _voices[index].playing:
			_next_voice = (index + 1) % count
			return _voices[index]
	var oldest: int = _next_voice
	_next_voice = (_next_voice + 1) % count
	return _voices[oldest]


func _stream_for_cue(cue: String) -> AudioStream:
	if _cue_streams.has(cue):
		return _cue_streams[cue] as AudioStream
	var path: String = str(_cue_catalog.get(cue, ""))
	if path == "" or not ResourceLoader.exists(path):
		return null
	var resource: Resource = load(path)
	if resource == null or not (resource is AudioStream):
		return null
	var stream: AudioStream = resource as AudioStream
	if cue == PULSE_HUM_CUE and stream is AudioStreamWAV:
		var one_shot: AudioStreamWAV = (stream as AudioStreamWAV).duplicate() as AudioStreamWAV
		one_shot.loop_mode = AudioStreamWAV.LOOP_DISABLED
		stream = one_shot
	_cue_streams[cue] = stream
	return stream


func _pulse_hum_stream_for() -> AudioStream:
	if _pulse_hum_stream != null:
		return _pulse_hum_stream
	var path: String = str(_cue_catalog.get(PULSE_HUM_CUE, ""))
	if path == "" or not ResourceLoader.exists(path):
		return null
	var resource: Resource = load(path)
	if resource == null or not (resource is AudioStream):
		return null
	var stream: AudioStream = resource as AudioStream
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_pulse_hum_stream = stream
	return stream


func _resolve_store() -> Node:
	if _store != null and is_instance_valid(_store):
		return _store
	var fallback: Node = get_node_or_null(PROFILE_STORE_PATH)
	if fallback != null:
		_store = fallback
		_ensure_connected()
	return _store


func _ensure_connected() -> void:
	if _store == null or not is_instance_valid(_store):
		return
	if not _store.has_signal(&"settings_changed"):
		return
	if not _store.is_connected(&"settings_changed", _on_settings_changed):
		_store.connect(&"settings_changed", _on_settings_changed)


func _disconnect_store() -> void:
	if _store == null or not is_instance_valid(_store):
		return
	if not _store.has_signal(&"settings_changed"):
		return
	if _store.is_connected(&"settings_changed", _on_settings_changed):
		_store.disconnect(&"settings_changed", _on_settings_changed)


func _kill_pulse_hum_tween() -> void:
	if _pulse_hum_tween != null and _pulse_hum_tween.is_valid():
		_pulse_hum_tween.kill()
	_pulse_hum_tween = null


func _finish_pulse_hum_stop() -> void:
	_pulse_hum_tween = null
	if not _pulse_hum_active and _pulse_hum_player != null:
		if _pulse_hum_player.playing:
			_pulse_hum_player.stop()
		_pulse_hum_player.volume_db = 0.0


func _on_settings_changed() -> void:
	apply_profile_audio()
