# Phase 1 Verification — Project scaffold, gd-tools harness, and display-preferences core

- **Track:** 20261221-bootstrap-godot-foundation
- **Phase:** 1
- **Date:** 2026-12-21
- **Branch:** chore/20261221-bootstrap-godot-foundation
- **Base commit:** 3e1b98a8a3200c74ee34fe114630a6b464ad0514
- **Head commit:** ff9e2ca6a5095d3d6aa0b4863efa4b345741a1e8 (code head; this evidence report is committed immediately after)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| static (format + lint) | `gd-tools check --skip-test` | 0 | Format passed, lint passed, test stage skipped as requested |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 12/12 tests passed; 100.0% lines / 100.0% branches on `common/core/display_preferences.gd` (thresholds 80 / 70) |
| typecheck / import | `godot --headless --path . --import` | 0 | Project imported, global script classes updated, no parse errors |
| smoke | `godot --headless --path . --quit-after 2` | 0 | Main scene and `DisplayAdapter` autoload boot headlessly and quit cleanly |
| phase gate (combined) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | All four layers passed in sequence |
| tooling health | `gd-tools doctor` | 0 | 9/9 checks passed (Godot 4.8.0, native test addon, coverage addon, editor plugin, config, gdlint/gdformat) |
| project settings inspection | `godot --headless --path . --script <temp dump script>` | 0 | Resolved project settings match the Phase 1 targets (see AC-2) |
| fresh-cache unit run | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` after removing `.godot/` and `.gd-tools/` | 0 | 12/12 tests passed and class cache regenerated from a clean state |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-2 | Project settings and boot behavior reflect 640×360, Compatibility, nearest filtering, 16:9 letterbox scaling, borderless fullscreen default, and 1280×720 resizable windowed fallback. | `project.godot` + resolved settings dump: `viewport_width=640`, `viewport_height=360`, `window_width_override=1280`, `window_height_override=720`, `mode=3` (Fullscreen / borderless), `resizable=true`, `stretch/mode="viewport"`, `stretch/aspect="keep"`, `stretch/scale_mode="integer"`, `rendering_method="gl_compatibility"`, `default_texture_filter=0` (Nearest), `run/main_scene="res://common/ui/foundation_boot.tscn"`, autoload `DisplayAdapter="*res://autoload/display_adapter.gd"`. Headless boot of the main scene and autoload exits 0. | verified |
| AC-3 | Display-preferences unit tests cover default mode, both toggle directions, windowed size, platform guard, and headless no-op; they pass, and the coverage gate reports at least 80% lines / 70% branches. | `tests/test_display_preferences.gd` (12 tests): default borderless fullscreen, 1280×720 windowed size, explicit initial mode, fullscreen→windowed, windowed→fullscreen, round trip, `toggled_mode` both directions, platform guard (Windows allowed, Android/Linux/macOS rejected), headless guard rejected on every platform, headless no-op, Android no-op, Windows desktop toggle both directions. `gd-tools test --coverage ...`: 12/12 passed, 100.0% lines / 100.0% branches. | verified |
| AC-6 | `gd-tools check`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `godot --headless --path . --import`, and `godot --headless --path . --quit-after 2` all exit 0. | Combined phase gate exited 0; individual runs also exited 0. | verified |

## Evidence Paths

- `conductor/tracks/20261221-bootstrap-godot-foundation/verification/phase-1.md` (this report)
- `.conductor/evidence/phase-1-verification.log` (combined phase gate output, ignored)
- `.conductor/evidence/phase-1-doctor.log` (`gd-tools doctor` output, ignored)
- `.conductor/evidence/phase-1-project-settings.log` (resolved Godot project settings dump, ignored)

## Coverage Scope

- Measured: `common/core/display_preferences.gd` (100% lines / 100% branches).
- Excluded in `gd-tools.toml` `coverage.exclude`: managed addon/tool directories (`addons`, `.godot`, `.gd-tools`, `.git`), presentation/runtime glue (`autoload`, `common/ui`), and test scaffolding (`tests`). No gameplay/core directory is excluded.
- `gd-tools.toml`: `test.test_dirs = ["tests"]`, `coverage.test_dirs = ["tests"]`, `coverage.enabled = true`, `coverage.min_percent = 80`. Branch gate is enforced by the CLI flag `--min-branch 70`.

## Deviations

- None. All repository changes are inside the phase `Touches` (`project.godot`, `.gitignore`, `gd-tools.toml`, `gdformatrc`, `gdlintrc`, `addons/**`, `common/core/**`, `autoload/**`, `common/ui/foundation_boot.*`, `tests/**`) plus the required evidence report. `.gitignore` also contains `.gd-tools/`, appended by `gd-tools init`, so generated caches/coverage stay untracked.

## Notes

- Host runtime detail: `C:\Godot\godot.exe` is the Godot 4.8 stable .NET build and requires the .NET 10 runtime to start; the machine-wide `C:\Program Files\dotnet` only has .NET 6/8 runtimes. Every shell invocation was given a process-scoped `DOTNET_ROOT=C:\Program Files\Microsoft Visual Studio\2022\Community\dotnet\net10.0\runtime` (Visual Studio-bundled .NET 10.0.15 runtime). No repository files or machine settings were changed for this; the verification command itself was run exactly as written (through `cmd /d /c` so PowerShell waits for the GUI-subsystem `godot.exe` and reports its real exit code). The headless import log prints a harmless "No .NET SDKs were found" line because the project does not use C#.
- `foundation_boot` is intentionally a minimal custom-drawn `Node2D` placeholder (background, frame, seed/sprout rectangles) with no Controls, gameplay, buttons, or stock Godot branding; Phase 2 replaces it with the styled storybook title card.
- `DisplayPreferences` owns the default mode (`BORDERLESS_FULLSCREEN`), windowed size (`1280×720`), both toggle directions, and the pure platform/headless guard and no-op toggle path. `autoload/display_adapter.gd` (`DisplayAdapter` autoload) applies the mode through `DisplayServer.WINDOW_MODE_FULLSCREEN` / `WINDOW_MODE_WINDOWED` and `window_set_size(1280, 720)`, and is a no-op on non-Windows and headless runs. No shortcuts or persistence are wired in Phase 1.
- Managed addons were generated by `gd-tools init --non-interactive --no-agent-setup`; Godot 4.8 `.uid` files generated by `--import` were committed alongside them so the tree stays clean after import.
- Repo hygiene: `git status` is clean; `.godot/`, `.conductor/`, `.gd-tools/`, and `build/` are ignored; `build/` does not exist yet and no build artifacts, binaries, or absolute local paths are tracked.

## Primary verification

- **Date:** 2026-12-21
- **Code head checked:** `37185a90e9c5f36c6de73bf60d51e7646c4dab8c` (before squash)
- **Environment change by primary:** the local default `C:\Godot\godot.exe` was switched from the 4.8 `.NET` build to the standard Godot 4.8 build (`4.8.stable.official.6b1d9928d`), with the `.NET` build backed up at `C:\Godot\backup-4.8.stable.mono`. This removes the process-scoped `DOTNET_ROOT` workaround noted by the phase subagent. No repository files were changed by the swap.
- **Result:** verified

| Layer | Command | Exit | Result |
| --- | --- | --- | --- |
| guard | `python -X utf8 "C:\Users\Ansyar\.config\opencode\skills\conductor-implement\scripts\phase_guard.py" --track 20261221-bootstrap-godot-foundation --phase 1 --phase-base 3e1b98a8a3200c74ee34fe114630a6b464ad0514 --reported-commits 56a4e7247fe41cad433c0c5e69b141fc8936d390,5cd6c950fab436d3b9393b2c573751f08f82c365,ff9e2ca6a5095d3d6aa0b4863efa4b345741a1e8,37185a90e9c5f36c6de73bf60d51e7646c4dab8c` | 0 | `ok: true`; working tree clean; all changed files within phase `Touches`; no Conductor-state or secret violations; `can_squash: true` |
| static (format + lint) | `gd-tools check --skip-test` | 0 | Format passed, lint passed, test stage skipped as requested |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 12/12 tests passed; 100.0% lines / 100.0% branches on `common/core/display_preferences.gd` |
| typecheck / import | `cmd /d /c "godot --headless --path . --import"` | 0 | Passed, including after deleting `.godot/` to force a fresh-cache import |
| smoke | `cmd /d /c "godot --headless --path . --quit-after 2"` | 0 | Main scene and `DisplayAdapter` boot and quit cleanly |
| tooling health | `gd-tools doctor` | 0 | 9/9 checks passed with standard Godot 4.8.0 |

- **Acceptance criteria checked independently:** AC-2 (resolved settings and boot smoke), AC-3 (12 unit tests, 100% / 100% coverage), AC-6 (all gate commands exit 0). The subagent's project-settings dump and phase evidence were inspected; Phase 2–5 criteria are outside this phase.
- **Evidence note:** the first cold import immediately after swapping editor builds exited once with `-1073741819`; a fresh-cache import with `.godot/` removed and every subsequent gate run exited 0 without project changes.
- **Squash decision:** `can_squash: true`, so the four task commits `56a4e72..37185a9` are squashed into one phase commit before this verification record is committed.
