extends GdToolsTest

## Tests for the pure thin-shell bench registry contract (FR-1, AC-1).

const BenchRegistryCore := preload("res://common/core/bench_registry.gd")
const ProfileSchemaCore := preload("res://common/core/profile_schema.gd")
const REGISTRY_SOURCE_PATH: String = "res://common/core/bench_registry.gd"
const SIGNAL_GARDEN_DIR_PATH: String = "res://games/signal_garden"


func test_signal_garden_entry_resolves_with_complete_contract() -> void:
	var entry: BenchRegistryCore.BenchEntry = BenchRegistryCore.resolve("signal_garden")
	assert_not_null(entry)
	assert_eq(entry.id, BenchRegistryCore.SIGNAL_GARDEN_ID)
	assert_eq(entry.id, "signal_garden")
	assert_eq(entry.title_key, "SG_BENCH_SIGNAL_GARDEN_TITLE")
	assert_eq(entry.scene_path, "res://games/signal_garden/ui/play_scene.tscn")
	assert_eq(entry.profile_section, "games.signal_garden")
	assert_eq(entry.package_identity, "com.mansyar.pocketworkshop.signal_garden")
	assert_eq(entry.package_identity, BenchRegistryCore.SIGNAL_GARDEN_PACKAGE_IDENTITY)
	var trimmed: BenchRegistryCore.BenchEntry = BenchRegistryCore.resolve("  signal_garden  ")
	assert_not_null(trimmed)
	assert_eq(trimmed.id, entry.id)
	assert_null(BenchRegistryCore.resolve("unknown_bench"))
	assert_null(BenchRegistryCore.resolve(""))
	assert_null(BenchRegistryCore.resolve("   "))


func test_registry_contains_only_the_signal_garden_mvp_entry() -> void:
	var all_entries: Array = BenchRegistryCore.entries()
	assert_eq(all_entries.size(), 1)
	var entry: BenchRegistryCore.BenchEntry = all_entries[0]
	assert_eq(entry.id, BenchRegistryCore.SIGNAL_GARDEN_ID)
	var fresh: BenchRegistryCore.BenchEntry = BenchRegistryCore.signal_garden_entry()
	assert_eq(fresh.id, entry.id)
	assert_eq(fresh.title_key, entry.title_key)
	assert_eq(fresh.scene_path, entry.scene_path)
	assert_eq(fresh.profile_section, entry.profile_section)
	assert_eq(fresh.package_identity, entry.package_identity)


func test_signal_garden_title_key_is_localized() -> void:
	var entry: BenchRegistryCore.BenchEntry = BenchRegistryCore.entries()[0]
	var translated: String = TranslationServer.translate(StringName(entry.title_key))
	assert_eq(translated, "Signal Garden")
	var translation: Translation = (
		load("res://common/i18n/sg_strings.en.translation") as Translation
	)
	assert_not_null(translation)
	assert_eq(translation.get_message(StringName(entry.title_key)), "Signal Garden")
	var csv_text: String = FileAccess.get_file_as_string("res://common/i18n/sg_strings.csv")
	assert_string_contains(csv_text, "SG_BENCH_SIGNAL_GARDEN_TITLE,Signal Garden")


func test_entry_scene_path_and_profile_section_resolve_without_loading_player_data() -> void:
	var entry: BenchRegistryCore.BenchEntry = BenchRegistryCore.entries()[0]
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), entry.scene_path)
	assert_true(FileAccess.file_exists(entry.scene_path))
	var section_parts: PackedStringArray = entry.profile_section.split(".")
	assert_true(section_parts.size() >= 2)
	var profile: Dictionary = ProfileSchemaCore.defaults()
	var current: Variant = profile
	for part: String in section_parts:
		assert_true(current is Dictionary, entry.profile_section)
		assert_true((current as Dictionary).has(part), entry.profile_section)
		current = (current as Dictionary)[part]
	var source_text: String = FileAccess.get_file_as_string(REGISTRY_SOURCE_PATH)
	assert_false(source_text.contains("load("), "registry must not load resources or scenes")
	assert_false(source_text.contains("PackedScene"))
	assert_false(source_text.contains("get_node"))
	assert_false(source_text.contains("ProfileStore"))
	assert_false(source_text.contains("autoload"))


func test_no_new_shell_scene_or_navigation_is_added() -> void:
	var scene_paths: Array[String] = []
	_collect_scenes(SIGNAL_GARDEN_DIR_PATH, scene_paths)
	assert_eq(scene_paths.size(), 1, "Signal Garden must only have its main play scene")
	assert_eq(scene_paths[0], "res://games/signal_garden/ui/play_scene.tscn")
	var project_text: String = FileAccess.get_file_as_string("res://project.godot")
	assert_eq(project_text.count("run/main_scene="), 1)
	var main_scene_line: String = 'run/main_scene="res://games/signal_garden/ui/play_scene.tscn"'
	assert_string_contains(project_text, main_scene_line)
	var registry_source: String = FileAccess.get_file_as_string(REGISTRY_SOURCE_PATH)
	assert_false(registry_source.contains("hub"))
	assert_false(registry_source.contains("shelf"))
	assert_false(registry_source.contains("workshop_room"))
	var play_scene_source: String = FileAccess.get_file_as_string(
		"res://games/signal_garden/ui/play_scene.gd"
	)
	assert_false(play_scene_source.contains("bench_registry"))
	assert_false(play_scene_source.contains("BenchRegistry"))


func _collect_scenes(dir_path: String, result: Array[String]) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var file_names: PackedStringArray = DirAccess.get_files_at(dir_path)
	for file_name: String in file_names:
		if file_name.ends_with(".tscn"):
			result.append(dir_path.path_join(file_name))
	var subdirs: PackedStringArray = DirAccess.get_directories_at(dir_path)
	for subdir: String in subdirs:
		_collect_scenes(dir_path.path_join(subdir), result)
