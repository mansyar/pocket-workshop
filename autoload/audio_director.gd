# gdlint: disable=max-public-methods
extends Node

## Runtime audio bus owner registered as the `AudioDirector` autoload (FR-5, AC-5).
##
## Reads the linear master/SFX/Ambient volumes and mute flag from ProfileStore
## and applies them to the named audio buses whenever settings change. Missing
## buses warn and are skipped so the game stays safe on any bus layout.

const PROFILE_STORE_PATH: String = "/root/ProfileStore"
const MASTER_BUS: String = "Master"
const SFX_BUS: String = "SFX"
const AMBIENT_BUS: String = "Ambient"
const BUS_NAMES: Array[String] = [MASTER_BUS, SFX_BUS, AMBIENT_BUS]
const MIN_VOLUME_DB: float = -80.0
const DEFAULT_VOLUME: float = 1.0

var _store: Node = null


func _ready() -> void:
	if _store == null:
		bind_profile_store(get_node_or_null(PROFILE_STORE_PATH))
	else:
		_ensure_connected()
	apply_profile_audio()


func _exit_tree() -> void:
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


func _on_settings_changed() -> void:
	apply_profile_audio()
