# gdlint: disable=max-public-methods
extends Node

## Runtime profile owner registered as the `ProfileStore` autoload (FR-3).
##
## Loads on startup, persists shell settings and Signal Garden progress with
## atomic writes, recovers from malformed/future files via a `.bak` backup,
## exposes typed accessors, emits change signals, and autosaves every mutation.

signal profile_changed
signal settings_changed
signal progress_changed

const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const SgState := preload("res://games/signal_garden/core/sg_profile_state.gd")
const SgSandbox := preload("res://games/signal_garden/core/sg_sandbox_state.gd")

const DEFAULT_PROFILE_PATH: String = "user://profile.json"
const BACKUP_SUFFIX: String = ".bak"
const TEMP_SUFFIX: String = ".tmp"

var _profile_path: String = DEFAULT_PROFILE_PATH
var _profile: Dictionary = {}


func _init() -> void:
	_profile = ProfileSchemaCore.defaults()


func _ready() -> void:
	load_profile()


func set_profile_path(path: String) -> void:
	_profile_path = path if not path.is_empty() else DEFAULT_PROFILE_PATH


func get_profile_path() -> String:
	return _profile_path


func get_profile() -> Dictionary:
	return _profile.duplicate(true)


## Loads the profile from disk. Returns true on a clean read of a valid profile
## and false when the file is missing or was recovered to defaults. A clean read
## never rewrites the file; an invalid file is backed up to `<path>.bak` before
## defaults are written back.
func load_profile() -> bool:
	_profile = ProfileSchemaCore.defaults()
	if not FileAccess.file_exists(_profile_path):
		return false
	var file: FileAccess = FileAccess.open(_profile_path, FileAccess.READ)
	if file == null:
		push_warning(
			(
				"ProfileStore: cannot read profile '%s' (error %d); using defaults"
				% [_profile_path, FileAccess.get_open_error()]
			)
		)
		_recover_invalid_profile()
		return false
	var text: String = file.get_as_text()
	file.close()
	var result: Variant = ProfileSchemaCore.parse_json(text)
	if result.is_ok():
		_profile = result.profile
		return true
	push_warning(
		(
			"ProfileStore: profile '%s' is invalid (%s); using defaults"
			% [_profile_path, _error_summary(result)]
		)
	)
	_recover_invalid_profile()
	return false


## Atomically writes the current in-memory profile (temp file then rename).
## Returns false and logs a warning on failure while keeping in-memory state usable.
func save_profile() -> bool:
	return _save_profile_to_disk(ProfileSchemaCore.serialize(_profile))


func get_master_volume() -> float:
	return float(_profile["settings"]["audio"]["master"])


func set_master_volume(volume: float) -> void:
	_set_audio_volume("master", volume)


func get_sfx_volume() -> float:
	return float(_profile["settings"]["audio"]["sfx"])


func set_sfx_volume(volume: float) -> void:
	_set_audio_volume("sfx", volume)


func get_ambient_volume() -> float:
	return float(_profile["settings"]["audio"]["ambient"])


func set_ambient_volume(volume: float) -> void:
	_set_audio_volume("ambient", volume)


func is_muted() -> bool:
	return bool(_profile["settings"]["audio"]["muted"])


func set_muted(muted: bool) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["settings"]["audio"]["muted"] = muted
	_commit_candidate(candidate, true, false)


func is_reduced_motion() -> bool:
	return bool(_profile["settings"]["accessibility"]["reduced_motion"])


func set_reduced_motion(enabled: bool) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["settings"]["accessibility"]["reduced_motion"] = enabled
	_commit_candidate(candidate, true, false)


func is_signal_labels_enabled() -> bool:
	return bool(_profile["settings"]["accessibility"]["signal_labels"])


func set_signal_labels_enabled(enabled: bool) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["settings"]["accessibility"]["signal_labels"] = enabled
	_commit_candidate(candidate, true, false)


func get_display_mode() -> String:
	return str(_profile["settings"]["display"]["mode"])


func set_display_mode(mode: String) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["settings"]["display"]["mode"] = mode
	_commit_candidate(candidate, true, false)


func get_completed_cards() -> Array[String]:
	return _to_string_array(_profile["games"]["signal_garden"]["completed_cards"])


func get_unlocked_postcards() -> Array[String]:
	return _to_string_array(_profile["games"]["signal_garden"]["unlocked_postcards"])


func get_last_mode() -> String:
	return str(_profile["games"]["signal_garden"]["last_mode"])


func get_last_card_id() -> String:
	return str(_profile["games"]["signal_garden"]["last_card_id"])


func get_sandbox() -> Dictionary:
	var sandbox: Variant = _profile["games"]["signal_garden"]["sandbox"]
	if sandbox is Dictionary:
		return (sandbox as Dictionary).duplicate(true)
	return SgSandbox.defaults()


func set_sandbox(sandbox: Dictionary) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["games"]["signal_garden"]["sandbox"] = SgSandbox.normalize(sandbox)
	_commit_candidate(candidate, false, true)


func get_sandbox_seed() -> String:
	return str(_profile["games"]["signal_garden"]["sandbox"]["seed"])


func get_sandbox_tiles() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var sandbox: Dictionary = _profile["games"]["signal_garden"]["sandbox"]
	for tile: Variant in sandbox["tiles"]:
		if tile is Dictionary:
			result.append((tile as Dictionary).duplicate(true))
	return result


## Normalizes and persists an explicit Sandbox layout (an empty array is authoritative).
func set_sandbox_layout(seed: String, tiles: Array) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["games"]["signal_garden"]["sandbox"] = SgSandbox.normalize(
		{"seed": seed, "tiles": tiles}
	)
	_commit_candidate(candidate, false, true)


## Marks a card completed and unlocks its linked postcard idempotently, appending
## new ids in order without duplicates, then saves.
func record_card_complete(card_id: String, postcard_id: String) -> void:
	var clean_card: String = card_id.strip_edges()
	if clean_card.is_empty():
		return
	var clean_postcard: String = postcard_id.strip_edges()
	var candidate: Dictionary = _profile.duplicate(true)
	var state: Dictionary = candidate["games"]["signal_garden"]
	var completed: Array = state["completed_cards"]
	if not completed.has(clean_card):
		completed.append(clean_card)
	var unlocked: Array = state["unlocked_postcards"]
	if not clean_postcard.is_empty() and not unlocked.has(clean_postcard):
		unlocked.append(clean_postcard)
	_commit_candidate(candidate, false, true)


## Records the last active mode/card. Modes other than "cards" or "sandbox"
## normalize to "cards"; the card id is trimmed, then saved.
func set_last_active(mode: String, card_id: String) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["games"]["signal_garden"]["last_mode"] = SgState.normalize_last_mode(mode)
	candidate["games"]["signal_garden"]["last_card_id"] = card_id.strip_edges()
	_commit_candidate(candidate, false, true)


## Clears all Signal Garden progress while preserving every settings value, then saves.
func reset_progress() -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["games"]["signal_garden"] = SgState.defaults()
	_commit_candidate(candidate, false, true)


func _set_audio_volume(key: String, volume: float) -> void:
	var candidate: Dictionary = _profile.duplicate(true)
	candidate["settings"]["audio"][key] = volume
	_commit_candidate(candidate, true, false)


func _commit_candidate(
	candidate: Dictionary, settings_mutated: bool, progress_mutated: bool
) -> bool:
	var normalized: Dictionary = ProfileSchemaCore.normalize(candidate)
	var serialized: String = ProfileSchemaCore.serialize(normalized)
	var changed: bool = serialized != ProfileSchemaCore.serialize(_profile)
	_profile = normalized
	if changed:
		if settings_mutated:
			settings_changed.emit()
		if progress_mutated:
			progress_changed.emit()
		profile_changed.emit()
		_save_profile_to_disk(serialized)
	return changed


func _save_profile_to_disk(serialized: String) -> bool:
	var temp_path: String = _profile_path + TEMP_SUFFIX
	var file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning(
			(
				"ProfileStore: cannot open temp profile '%s' (error %d)"
				% [temp_path, FileAccess.get_open_error()]
			)
		)
		return false
	file.store_string(serialized)
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK:
		push_warning(
			"ProfileStore: cannot write temp profile '%s' (error %d)" % [temp_path, write_error]
		)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return false
	var rename_error: int = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(_profile_path)
	)
	if rename_error != OK:
		push_warning(
			"ProfileStore: cannot replace profile '%s' (error %d)" % [_profile_path, rename_error]
		)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return false
	return true


func _recover_invalid_profile() -> void:
	if not _backup_current_profile():
		return
	_save_profile_to_disk(ProfileSchemaCore.serialize(_profile))


func _backup_current_profile() -> bool:
	var backup_path: String = _profile_path + BACKUP_SUFFIX
	var source_file: FileAccess = FileAccess.open(_profile_path, FileAccess.READ)
	if source_file == null:
		push_warning(
			(
				"ProfileStore: cannot read '%s' for backup (error %d)"
				% [_profile_path, FileAccess.get_open_error()]
			)
		)
		return false
	var original_bytes: PackedByteArray = source_file.get_buffer(source_file.get_length())
	source_file.close()
	var backup_file: FileAccess = FileAccess.open(backup_path, FileAccess.WRITE)
	if backup_file == null:
		push_warning(
			(
				"ProfileStore: cannot write backup '%s' (error %d)"
				% [backup_path, FileAccess.get_open_error()]
			)
		)
		return false
	backup_file.store_buffer(original_bytes)
	var write_error: Error = backup_file.get_error()
	backup_file.close()
	if write_error != OK:
		push_warning(
			"ProfileStore: cannot write backup '%s' (error %d)" % [backup_path, write_error]
		)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(backup_path))
		return false
	return true


func _to_string_array(value: Variant) -> Array[String]:
	var result: Array[String] = []
	if value is Array:
		for item: Variant in value:
			result.append(str(item))
	return result


func _error_summary(result: Variant) -> String:
	var parts: Array[String] = []
	for error: Variant in result.errors:
		parts.append("%d@%s:%s" % [error.code, error.path, error.message])
	return ", ".join(parts)
