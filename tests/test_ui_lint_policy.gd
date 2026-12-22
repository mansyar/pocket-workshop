extends GdToolsTest

## Phase 3 Signal Garden UI lint-policy contract (FR-5, NFR-4, AC-5).
## Production UI scripts must not retain file-level max-file-lines or max-returns
## suppressions. The only remaining max-public-methods suppressions are explicit,
## documented public API facades.

const UI_DIR := "res://games/signal_garden/ui"
const PUBLIC_METHOD_FACADES: Array[String] = [
	"board_view.gd",
	"play_controller.gd",
	"postcards_page.gd",
]


func test_ui_sources_retire_file_and_return_suppressions() -> void:
	var files: PackedStringArray = DirAccess.get_files_at(UI_DIR)
	var script_count: int = 0
	for file_name: String in files:
		if not file_name.ends_with(".gd"):
			continue
		script_count += 1
		var lines: PackedStringArray = (
			FileAccess.get_file_as_string(UI_DIR.path_join(file_name)).split("\n")
		)
		for line_number: int in range(lines.size()):
			var line: String = lines[line_number]
			if not line.contains("gdlint: disable="):
				continue
			assert_false(
				line.contains("max-file-lines"),
				"%s:%d retains max-file-lines suppression" % [file_name, line_number + 1]
			)
			assert_false(
				line.contains("max-returns"),
				"%s:%d retains max-returns suppression" % [file_name, line_number + 1]
			)
			if not line.contains("max-public-methods"):
				continue
			assert_true(
				PUBLIC_METHOD_FACADES.has(file_name),
				"%s is not in the documented public facade allowlist" % file_name
			)
			assert_eq(
				line.strip_edges(),
				"# gdlint: disable=max-public-methods",
				"%s: facade suppression must only cover max-public-methods" % file_name
			)
			assert_true(
				line_number <= 1, "%s: facade suppression must stay at file scope" % file_name
			)
	assert_gt(script_count, 0, "UI sources were discovered")


func test_public_method_facade_allowlist_is_documented() -> void:
	for file_name: String in PUBLIC_METHOD_FACADES:
		var path: String = UI_DIR.path_join(file_name)
		assert_true(FileAccess.file_exists(path), file_name)
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		assert_eq(lines[0].strip_edges(), "# gdlint: disable=max-public-methods", file_name)
		var documented: bool = false
		for index: int in range(1, mini(lines.size(), 4)):
			var comment: String = lines[index].strip_edges()
			if comment.begins_with("#") and comment.to_lower().contains("facade"):
				documented = true
		assert_true(documented, "%s needs a facade justification comment" % file_name)
