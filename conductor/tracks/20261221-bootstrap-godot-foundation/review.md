# Review: Bootstrap the Godot 4.8 project, gd-tools harness, export presets, and CI

- **Track:** `20261221-bootstrap-godot-foundation`
- **Type:** `chore`
- **Branch:** `chore/20261221-bootstrap-godot-foundation`
- **Range:** `3e38bf122b085a25a4a1dc234b50f76580eb84a1..e15a0a2e4e4119f1df5b6548fc31637b0516c789`
- **Date:** `2026-12-21T16:26:58+11:00`
- **Verdict:** `PASS WITH FINDINGS`

## Summary

The foundation track is well-structured, stays within scope, and passes all local verification layers: 36/36 tests at 100% lines / 100% branches, clean format/lint/import/smoke, Windows release and Android debug exports, and real desktop and Android emulator boot evidence. The GitHub Actions workflow is locally validated and ready for post-push confirmation. The independent review found no Critical or High defects, one Medium packaging-hygiene finding (export presets include development addons, tests, art recipes, and Conductor metadata in shipped builds), and three Low findings (README fresh-clone build-directory note, Alt+F11 modifier gating, and mixed line endings in tracked source/config files). All four findings are objective and in scope, so they are assigned to a Review Fixes phase rather than deferred.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static | `gd-tools check --skip-test` | pass | `.conductor/evidence/review/review-checks.log` at `e15a0a2` (format passed, lint passed, 0 issues) |
| typecheck | `godot --headless --path . --import` | pass | `.conductor/evidence/review/review-checks.log` at `e15a0a2` (Godot `4.8.stable.official.6b1d9928d`) |
| unit | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | `.conductor/evidence/review/review-checks.log` at `e15a0a2` (36/36 passed, 100.0% lines / 100.0% branches) |
| contract | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | `tests/test_boot_presentation.gd` (8) and `tests/test_export_presets.gd` (7) in the 36/36 suite |
| smoke | `godot --headless --path . --quit-after 2` | pass | `verification/phase-5.md` and `verification/integrated.md` (fresh-clone smoke exit 0 at `d0d2f4d`; only docs changed afterwards) |
| build | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass | `.conductor/evidence/review/review-checks.log` at `e15a0a2` (both exports exit 0; known non-fatal post-export Android shutdown message only) |
| visual | Windows F11/Alt+Enter and exported-exe captures; Android emulator landscape boot; icon comparison | pass | `.conductor/evidence/phase-2/boot_card_640x360.png`, `interaction_log.json`, `.conductor/evidence/phase-3/android-boot-landscape.png`, `icon-source-vs-android-vs-exe.png` |
| CI (hosted) | `.github/workflows/ci.yml` (`checks`, `windows-export`, `android-export`) | pending | Locally validated via actionlint/shellcheck, bash/pwsh syntax checks, command parity, fresh-clone checks/exports, and isolated Android `editor_settings-4.8.tres` export (`verification/phase-5.md`); live hosted run and artifact download pending post-review push |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1, P3.T1, P3.T2 | `project.godot`, Windows/Android runtime captures | covered |
| FR-2 | P2.T3.1, P2.T3.2 | `common/ui/foundation_boot.gd`, `boot_card_640x360.png` | covered |
| FR-3 | P2.T4.1 | `tests/test_display_shortcuts.gd`, real Windows captures, Android boot | covered (F3 nit) |
| FR-4 | P1.T3.1, P1.T3.2 | `tests/test_display_preferences.gd` (12 tests, 100%/100%) | covered |
| FR-5 | P2.T1, P2.T2 | `CREDITS.md`, SHA-256 check, `px_validate`, committed PNG/import files | covered |
| FR-6 | P1.T2 | `gd-tools.toml`, managed addons, 36/36 tests under 80/70 gate | covered |
| FR-7 | P3.T1, P3.T2 | `export_presets.cfg`, `tests/test_export_presets.gd`, exe/APK inspection | covered (F1 packaging filter) |
| FR-8 | P4.T1, P4.T2 | `README.md`, `CHANGELOG.md`, `CREDITS.md`, `LICENSE`, `LICENSE-ASSETS` | covered (F2 note) |
| FR-9 | P5.T1, P5.T2, P5.T3, P5.T4 | `.github/workflows/ci.yml`, local validation; hosted run pending | partial |
| NFR-1 | P1.T2, P4.T3, P5.T1–P5.T4 | fresh-clone `gd-tools doctor --fix` + gate; hygiene scan | covered |
| NFR-2 | P1.T1, P1.T3, P3.T3 | headless import and `--quit-after 2` smoke exit 0 | covered |
| NFR-3 | P1.T1, P4.T2, P5.T1–P5.T3 | offline runtime, `permissions: contents: read`, no `secrets.*`, empty keystore fields | covered |
| NFR-4 | P2.T3, P2.T4 | 44/24/16 px text, measured AA+ contrast (6.84:1 to 13.76:1), static card, README shortcuts | covered |
| NFR-5 | P1.T3, P1.T4, P3.T3 | typed GDScript, format/lint clean, deterministic tests | covered (F4 line endings) |
| NFR-6 | P3.T1, P3.T2, P5.T1–P5.T3 | x86_64 + arm64-v8a presets, case-sensitive `res://` audit | covered |
| AC-1 | P2.T2, P2.T3, P2.T4 | boot-card and Android screenshots inspected; no stock controls | covered |
| AC-2 | P1.T1, P1.T3 | `project.godot` and Phase 1 resolved-settings evidence | covered |
| AC-3 | P1.T3.3 | `tests/test_display_preferences.gd` (12 tests, 100%/100%) | covered |
| AC-4 | P2.T4.1, P2.T4.2, P3.T2.2 | Phase 2 Windows captures, Phase 3 Android landscape capture, unit guards | covered |
| AC-5 | P2.T1, P2.T2 | `OFL.txt`, font SHA-256, `CREDITS.md`, four px recipes/PNGs/imports, icon comparison | covered |
| AC-6 | P1.T4, P2.T4, P3.T3, P4.T3, P5.T4 | local gates exit 0; fresh run at `e15a0a2` | covered |
| AC-7 | P3.T1, P3.T2, P3.T3 | documented build paths; preset identity/options contract tests | covered (F1 packaging filter) |
| AC-8 | P4.T1, P4.T2, P4.T3 | docs exist and were synced at `e15a0a2`; clean worktree | covered |
| AC-9 | P5.T1–P5.T4 | workflow committed and locally validated; live GitHub Actions run pending | partial |
| AC-10 | P4.T3, P5.T1–P5.T4 | fresh-clone doctor/gate/export simulation; no artifacts, secrets, or absolute paths | covered |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 — Export presets ship dev addons, tests, px recipes, and conductor metadata**
  - **File:** `export_presets.cfg:11` (also `export_presets.cfg:59`)
  - **What:** Both presets use `export_filter="all_resources"` with empty `exclude_filter`. Export logs confirm `addons/gd-tools-*` scripts, `tests/*.gd`, `art/recipes/**/*.px.json`, and `conductor/.../metadata.json` are packed into the exported Windows executable and Android APK.
  - **Why:** Player-facing builds ship development-only editor plugins, test harness code, art source recipes, and internal Conductor track metadata, bloating builds and exposing internal repository metadata.
  - **Fix:** Set an explicit exclude filter for both presets (`addons/gd-tools-*,tests/*,art/recipes/*,conductor/*`), re-export both targets, and confirm the excluded paths are absent from the packed PCK/APK.
  - **Requirement:** FR-7
  - **Test gap:** Add assertions in `tests/test_export_presets.gd` that both presets exclude those development paths.

### Low

- **F2 — README omits creating build output subdirectories before fresh-clone exports**
  - **File:** `README.md:73`
  - **What:** The README lists export commands without creating `build/windows` or `build/android`, and describes `build/` as "created on export" (`README.md:118`). Fresh-clone tests showed Godot aborts both exports when those directories are missing, which is why CI creates them first.
  - **Why:** Contributors running the documented commands on a fresh clone hit immediate export-path errors.
  - **Fix:** Add a fresh-clone note near the export commands showing `mkdir -p build/windows build/android` (with a PowerShell equivalent), and update the `build/` layout description.
  - **Requirement:** FR-8
  - **Test gap:** none

- **F3 — Alt+F11 triggers fullscreen toggle despite extra-modifier rejection**
  - **File:** `autoload/display_adapter.gd:53`
  - **What:** `_matches_toggle_chord` matches `TOGGLE_KEY` (F11) regardless of `alt_pressed`, while `_is_shortcut_press` rejects Ctrl/Shift/Meta. Alt+F11 therefore toggles even though only F11 and Alt+Enter are specified.
  - **Why:** Modifier gating is inconsistent and an undocumented chord is accepted.
  - **Fix:** Only match plain F11 when `not event.alt_pressed`, and only match `TOGGLE_ALT_KEYS` when `event.alt_pressed` is true.
  - **Requirement:** FR-3
  - **Test gap:** Add a negative Alt+F11 assertion to `tests/test_display_shortcuts.gd::test_extra_modifiers_block_shortcuts`.

- **F4 — Mixed CRLF and LF line endings committed across GDScript and rc files**
  - **File:** `autoload/display_adapter.gd:1` (also other tracked source/config files)
  - **What:** `common/core/display_preferences.gd` and its tests are committed LF, while `autoload/display_adapter.gd`, `common/ui/foundation_boot.gd`, `common/ui/warm_garden_palette.gd`, several tests, `gdformatrc`, and `gdlintrc` are committed CRLF, with no `.gitattributes`.
  - **Why:** Inconsistent index line endings cause noisy cross-platform diffs between Windows and Linux.
  - **Fix:** Normalize committed `.gd`, `gdformatrc`, and `gdlintrc` files to LF and add a `.gitattributes` rule for LF on text source/config files.
  - **Requirement:** NFR-5
  - **Test gap:** none

## Overrides

- none

## Plan compliance

All 5 phases and 39/39 tasks are accounted for and verified. Every phase checkpoint (`d4e4b3d`, `97a38f5`, `cc9d7fa`, `357c82f`, `d0d2f4d`) stayed within its planned Touches plus its verification report. The Phase 4 `.gitignore` deviation and Phase 5 export-directory steps in CI are accurate and justified. Post-Phase-5 commit `e15a0a2` touched only documentation (`README.md`, `CHANGELOG.md`, `conductor/tech-stack.md`, `conductor/workflow.md`). P5.T4 live GitHub-hosted CI confirmation remains intentionally pending post-push and is recorded as partial above.

## Out of scope

- none

## Debt

- None deferred at review time. F1–F4 are assigned to Phase R1.

## Doc sync

`pending` — post-review sync runs after the Review Fixes phase and delta re-review.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 1 | 3 | 0 |
