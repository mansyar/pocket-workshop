extends GdToolsTest

## Phase 5 release workflow and metadata contract (FR-10, FR-11, NFR-1, NFR-5,
## NFR-6, AC-10, AC-11). v* tag-only GitHub Release workflow with least
## privilege, pinned CI-aligned tooling, rerun-safe gh CLI publishing, and
## honest pending-manual release notes.

const RELEASE_WORKFLOW_PATH := "res://.github/workflows/release.yml"
const CI_WORKFLOW_PATH := "res://.github/workflows/ci.yml"
const PROJECT_PATH := "res://project.godot"
const CHANGELOG_PATH := "res://CHANGELOG.md"
const RELEASE_NOTES_PATH := "res://docs/releases/v0.1.0.md"
const RELEASE_VERSION := "0.1.0"
const RELEASE_TAG := "v0.1.0"
const WINDOWS_ZIP_NAME := "PocketWorkshop-v0.1.0-windows-x86_64.zip"
const ANDROID_APK_NAME := "PocketWorkshop-v0.1.0-android-arm64-debug.apk"
const PINNED_ENV: Dictionary = {
	"GODOT_VERSION": "4.8-stable",
	"GODOT_TEMPLATE_VERSION": "4.8.stable",
	"GD_TOOLS_CLI_VERSION": "1.0.0",
	"GDTOOLKIT_VERSION": "4.8.0",
}
const SHARED_ACTIONS: Array[String] = [
	"actions/checkout@v7",
	"actions/setup-python@v7",
	"actions/setup-java@v6",
	"actions/upload-artifact@v7",
]
const PENDING_MANUAL_CHECKS: Array[String] = [
	"Human audio listening and feel",
	"Five-tester external playtest",
	"Physical Android 10 or newer arm64 device QA",
	"Android release signing",
	"Release owner approval",
]


func _read(path: String) -> String:
	assert_true(FileAccess.file_exists(path), "missing file: " + path)
	return FileAccess.get_file_as_string(path)


func _job_section(text: String, job_name: String) -> String:
	var lines: PackedStringArray = text.split("\n")
	var start := -1
	for index: int in range(lines.size()):
		if lines[index].begins_with("  " + job_name + ":"):
			start = index
			break
	assert_true(start >= 0, "missing job: " + job_name)
	var collected: PackedStringArray = PackedStringArray()
	for index: int in range(start, lines.size()):
		var line: String = lines[index]
		if index > start and not line.strip_edges().is_empty():
			var indent: int = line.length() - line.strip_edges().length()
			if indent <= 2:
				break
		collected.append(line)
	return "\n".join(collected)


func _header_before_jobs(text: String) -> String:
	var jobs_index: int = text.find("\njobs:\n")
	assert_gt(jobs_index, 0, "workflow should define jobs")
	return text.substr(0, jobs_index)


func _count_occurrences(text: String, needle: String) -> int:
	var count := 0
	var start := 0
	while true:
		var found: int = text.find(needle, start)
		if found < 0:
			break
		count += 1
		start = found + needle.length()
	return count


func test_release_workflow_exists_and_triggers_only_on_version_tags() -> void:
	var workflow: String = _read(RELEASE_WORKFLOW_PATH)
	assert_gt(workflow.strip_edges().length(), 0)
	var header: String = _header_before_jobs(workflow)
	assert_string_contains(header, "on:\n")
	assert_string_contains(header, "  push:\n")
	assert_string_contains(header, "    tags:\n")
	assert_true(header.contains("- 'v*'") or header.contains('- "v*"'))
	assert_false(workflow.contains("pull_request"), "release workflow must not trigger on PRs")
	assert_false(workflow.contains("workflow_dispatch"), "no manual publish trigger allowed")
	assert_false(header.contains("branches:"), "release workflow must not trigger on branches")
	assert_false(workflow.contains("branches:"), "release workflow must be tag-only")


func test_release_workflow_uses_least_privilege_permissions() -> void:
	var workflow: String = _read(RELEASE_WORKFLOW_PATH)
	var header: String = _header_before_jobs(workflow)
	assert_string_contains(header, "permissions:\n  contents: read\n")
	assert_eq(
		_count_occurrences(workflow, "contents: write"),
		1,
		"only one job may request contents: write"
	)
	var publish: String = _job_section(workflow, "publish")
	assert_string_contains(publish, "permissions:\n      contents: write\n")
	for job_name: String in ["checks", "windows-export", "android-export"]:
		var job: String = _job_section(workflow, job_name)
		assert_false(job.contains("contents: write"), job_name + " must stay read-only")
		assert_false(job.contains("permissions:"), job_name + " must inherit read-only")


func test_release_workflow_jobs_run_checks_before_export_and_publish() -> void:
	var workflow: String = _read(RELEASE_WORKFLOW_PATH)
	var checks: String = _job_section(workflow, "checks")
	var windows: String = _job_section(workflow, "windows-export")
	var android: String = _job_section(workflow, "android-export")
	var publish: String = _job_section(workflow, "publish")

	assert_false(checks.contains("needs:"), "checks job starts first")
	assert_string_contains(checks, "runs-on: ubuntu-latest")
	assert_string_contains(checks, "gd-tools format --check")
	assert_string_contains(checks, "gd-tools lint")
	assert_string_contains(
		checks, "gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered"
	)
	assert_string_contains(checks, "godot --headless --path . --import")
	assert_string_contains(checks, "godot --headless --path . --quit-after 2")

	assert_string_contains(checks, "Verify tag matches project version")
	assert_string_contains(checks, "project.godot")
	assert_string_contains(checks, "config/version")
	assert_string_contains(checks, "${GITHUB_REF_NAME#v}")
	assert_lt(
		checks.find("Verify tag matches project version"),
		checks.find("Run tests with coverage gate"),
		"tag parity check must run before tests"
	)

	assert_string_contains(windows, "needs: checks")
	assert_string_contains(windows, "runs-on: windows-latest")
	assert_string_contains(
		windows, '--export-release "Windows Desktop" build/windows/PocketWorkshop.exe'
	)
	assert_string_contains(android, "needs: checks")
	assert_string_contains(android, "runs-on: ubuntu-latest")
	assert_string_contains(
		android, '--export-debug "Android" build/android/PocketWorkshop-debug.apk'
	)
	assert_string_contains(publish, "needs: [checks, windows-export, android-export]")
	assert_string_contains(publish, "runs-on: ubuntu-latest")
	assert_false(publish.contains("if: always()"), "publish must not run after a failure")


func test_release_workflow_matches_ci_pinned_versions_and_actions() -> void:
	var workflow: String = _read(RELEASE_WORKFLOW_PATH)
	var ci: String = _read(CI_WORKFLOW_PATH)
	for key: String in PINNED_ENV:
		var line := "  %s: %s" % [key, PINNED_ENV[key]]
		assert_string_contains(workflow, line, "release env mismatch for " + key)
		assert_string_contains(ci, line, "CI env mismatch for " + key)

	for action: String in SHARED_ACTIONS:
		assert_string_contains(ci, action, "CI should use " + action)
		assert_string_contains(workflow, action, "release workflow should use " + action)
	assert_string_contains(workflow, "actions/download-artifact@v7")

	var uses_regex := RegEx.new()
	assert_eq(uses_regex.compile("uses:\\s+(\\S+)"), OK)
	var uses_count := 0
	for line: String in workflow.split("\n"):
		var match: RegExMatch = uses_regex.search(line)
		if match == null:
			continue
		uses_count += 1
		var ref: String = match.get_string(1)
		var pinned_regex := RegEx.new()
		assert_eq(pinned_regex.compile("^actions/[a-z-]+@v\\d+$"), OK)
		assert_true(
			pinned_regex.search(ref) != null, "action must be pinned to a version tag: " + ref
		)
	assert_gt(uses_count, 0, "workflow should declare actions")


func test_release_workflow_names_packages_and_publishes_both_assets() -> void:
	var workflow: String = _read(RELEASE_WORKFLOW_PATH)
	var windows: String = _job_section(workflow, "windows-export")
	var android: String = _job_section(workflow, "android-export")
	var publish: String = _job_section(workflow, "publish")

	assert_string_contains(windows, "PocketWorkshop-$tag-windows-x86_64.zip")
	assert_string_contains(windows, "PocketWorkshop.exe")
	assert_string_contains(
		windows, "'README.md', 'CHANGELOG.md', 'CREDITS.md', 'LICENSE', 'LICENSE-ASSETS'"
	)
	assert_string_contains(windows, "'assets/fonts/OFL.txt'")
	for license_path: String in [
		"res://LICENSE",
		"res://LICENSE-ASSETS",
		"res://assets/fonts/OFL.txt",
	]:
		assert_true(FileAccess.file_exists(license_path), "missing license file: " + license_path)
	assert_string_contains(windows, "docs/releases/$tag.md")
	assert_string_contains(windows, "RELEASE_NOTES.md")
	assert_string_contains(windows, "Compress-Archive")
	assert_string_contains(windows, "PocketWorkshop-${{ github.ref_name }}-windows-x86_64.zip")
	assert_string_contains(android, "PocketWorkshop-${GITHUB_REF_NAME}-android-arm64-debug.apk")
	assert_string_contains(android, "PocketWorkshop-${{ github.ref_name }}-android-arm64-debug.apk")
	assert_string_contains(android, "actions/upload-artifact@v7")
	assert_string_contains(android, "if-no-files-found: error")

	assert_string_contains(publish, "actions/download-artifact@v7")
	assert_string_contains(publish, "docs/releases/${tag}.md")
	assert_string_contains(publish, 'if [ ! -s "$notes" ]; then')
	assert_string_contains(publish, "exit 1")
	assert_string_contains(publish, "PocketWorkshop-${tag}-windows-x86_64.zip")
	assert_string_contains(publish, "PocketWorkshop-${tag}-android-arm64-debug.apk")
	assert_string_contains(publish, 'gh release view "$tag"')
	assert_string_contains(publish, "gh release edit")
	assert_string_contains(publish, "gh release create")
	assert_string_contains(publish, '--title "Pocket Workshop $tag"')
	assert_string_contains(publish, "--notes-file")
	assert_string_contains(publish, "gh release upload")
	assert_string_contains(publish, "--clobber")
	assert_string_contains(publish, "GH_TOKEN: ${{ github.token }}")


func test_release_workflow_contains_no_forbidden_secrets_or_signing_material() -> void:
	var workflow: String = _read(RELEASE_WORKFLOW_PATH).to_lower()
	for forbidden: String in [
		"secrets.",
		".jks",
		"release.keystore",
		"keystore/release",
		"release_password",
		"release_user",
		"android_release",
		"personal_access_token",
	]:
		assert_false(workflow.contains(forbidden), "release workflow must not use " + forbidden)
	assert_false(workflow.contains("keystore/release"))
	if workflow.contains("keystore"):
		assert_string_contains(workflow, "debug.keystore", "only ephemeral debug keystore")
		assert_string_contains(workflow, "androiddebugkey")

	for path: String in [
		"res://debug.keystore",
		"res://release.keystore",
		"res://keystore.jks",
		"res://android.keystore",
	]:
		assert_false(
			FileAccess.file_exists(path), "signing material must not be committed: " + path
		)


func test_release_version_metadata_and_notes_list_pending_manual_checks() -> void:
	var project_text: String = _read(PROJECT_PATH)
	assert_string_contains(project_text, 'config/version="0.1.0"')
	assert_string_contains(project_text, 'config/name="Pocket Workshop"')

	var changelog: String = _read(CHANGELOG_PATH)
	assert_string_contains(changelog, "## [0.1.0] - 2026-12-22")
	assert_false(changelog.contains("## [Unreleased]"))

	var notes: String = _read(RELEASE_NOTES_PATH)
	assert_string_contains(notes, RELEASE_TAG)
	assert_string_contains(notes, RELEASE_VERSION)
	assert_string_contains(notes, "2026-12-22")
	assert_string_contains(notes, "PocketWorkshop-v0.1.0-windows-x86_64.zip")
	assert_string_contains(notes, "PocketWorkshop-v0.1.0-android-arm64-debug.apk")
	assert_string_contains(notes, "schema_version")
	assert_string_contains(notes, ".bak")
	assert_string_contains(notes, "offline")
	assert_string_contains(notes, "English")
	assert_string_contains(notes, "Not performed")
	for check_name: String in PENDING_MANUAL_CHECKS:
		assert_string_contains(notes, check_name, "release notes should list " + check_name)
	assert_false(notes.to_lower().contains("manual checks passed"))
	assert_false(notes.to_lower().contains("all checks passed"))
	assert_false(notes.to_lower().contains("human checks complete"))
