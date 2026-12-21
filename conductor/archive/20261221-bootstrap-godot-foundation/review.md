# Review: Bootstrap the Godot 4.8 project, gd-tools harness, export presets, and CI

- **Track:** `20261221-bootstrap-godot-foundation`
- **Type:** `chore`
- **Branch:** `chore/20261221-bootstrap-godot-foundation`
- **Range:** `4c58fc7276838508454800995fdb283cc986fdf0..fe2cdd2` (Round 2 delta; initial review range `3e38bf122b085a25a4a1dc234b50f76580eb84a1..e15a0a2e4e4119f1df5b6548fc31637b0516c789`)
- **Date:** `2026-12-21T16:38:15+11:00`
- **Verdict:** `PASS`

## Summary

The foundation track is ready. Round 1 found no Critical or High defects, one Medium packaging-hygiene finding, and three Low findings; all four were fixed in Phase R1 (`fe2cdd2`). The Round 2 delta re-review confirmed every original finding resolved with zero new findings and clean plan compliance. Local verification passes: 37/37 tests at 100% lines / 100% branches, clean format/lint/import, successful Windows release and Android debug exports, and package inspection confirms development-only assets are excluded while all runtime assets remain. Hosted GitHub Actions confirmation (FR-9/AC-9) is intentionally pending post-push and will be checked after the PR opens.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static | `gd-tools check --skip-test` | pass | `.conductor/evidence/review-r1/gate.log` at `fe2cdd2` (format passed, lint passed, 0 issues) |
| typecheck | `godot --headless --path . --import` | pass | `.conductor/evidence/review-r1/gate.log` at `fe2cdd2` (Godot `4.8.stable.official.6b1d9928d`) |
| unit | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | `.conductor/evidence/review-r1/gate.log` at `fe2cdd2` (37/37 passed, 100.0% lines / 100.0% branches) |
| contract | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | `tests/test_display_preferences.gd` (12), `tests/test_display_shortcuts.gd` (9), `tests/test_boot_presentation.gd` (8), `tests/test_export_presets.gd` (8) in the 37/37 suite |
| smoke | `godot --headless --path . --quit-after 2` | pass | `verification/phase-5.md` and `verification/integrated.md` (fresh-clone smoke exit 0 at `d0d2f4d`; headless import and both real export launches pass at `fe2cdd2`) |
| build | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass | `.conductor/evidence/review-r1/gate.log` at `fe2cdd2` (both exports exit 0; known non-fatal post-export Android shutdown message only) |
| package content | Windows embedded PCK and Android APK/sparse PCK audit | pass | `.conductor/evidence/phase-R1/package-inspection.txt`; zero forbidden dev paths, all required runtime assets present, 29/29 file checks OK |
| visual | Windows F11/Alt+Enter and exported-exe captures; Android emulator landscape boot; icon comparison | pass | `.conductor/evidence/phase-2/boot_card_640x360.png`, `interaction_log.json`, `.conductor/evidence/phase-3/android-boot-landscape.png`, `icon-source-vs-android-vs-exe.png` |
| CI (hosted) | `.github/workflows/ci.yml` (`checks`, `windows-export`, `android-export`) | pending | Locally validated via actionlint/shellcheck, bash/pwsh syntax checks, command parity, fresh-clone checks/exports, and isolated Android `editor_settings-4.8.tres` export (`verification/phase-5.md`); live hosted run and artifact download pending post-push |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1, P3.T1, P3.T2 | `project.godot`, Windows/Android runtime captures | covered |
| FR-2 | P2.T3.1, P2.T3.2 | `common/ui/foundation_boot.gd`, `boot_card_640x360.png` | covered |
| FR-3 | P2.T4.1, R1.T2 | `tests/test_display_shortcuts.gd` (including Alt+F11 negative case), real Windows captures, Android boot | covered |
| FR-4 | P1.T3.1, P1.T3.2 | `tests/test_display_preferences.gd` (12 tests, 100%/100%) | covered |
| FR-5 | P2.T1, P2.T2 | `CREDITS.md`, SHA-256 check, `px_validate`, committed PNG/import files | covered |
| FR-6 | P1.T2 | `gd-tools.toml`, managed addons, 37/37 tests under 80/70 gate | covered |
| FR-7 | P3.T1, P3.T2, R1.T1 | `export_presets.cfg`, `tests/test_export_presets.gd` (8 tests), exe/APK package inspection | covered |
| FR-8 | P4.T1, P4.T2, R1.T2 | `README.md` (fresh-clone build dirs for bash and PowerShell, test count 37), `CHANGELOG.md`, `CREDITS.md`, `LICENSE`, `LICENSE-ASSETS` | covered |
| FR-9 | P5.T1, P5.T2, P5.T3, P5.T4 | `.github/workflows/ci.yml`, local validation; hosted run pending | partial |
| NFR-1 | P1.T2, P4.T3, P5.T1–P5.T4 | fresh-clone `gd-tools doctor --fix` + gate; hygiene scan | covered |
| NFR-2 | P1.T1, P1.T3, P3.T3 | headless import and `--quit-after 2` smoke exit 0 | covered |
| NFR-3 | P1.T1, P4.T2, P5.T1–P5.T3 | offline runtime, `permissions: contents: read`, no `secrets.*`, empty keystore fields | covered |
| NFR-4 | P2.T3, P2.T4 | 44/24/16 px text, measured AA+ contrast (6.84:1 to 13.76:1), static card, README shortcuts | covered |
| NFR-5 | P1.T3, P1.T4, P3.T3, R1.T2 | typed GDScript, format/lint clean, deterministic tests, `.gitattributes` LF for `*.gd`/rc files | covered |
| NFR-6 | P3.T1, P3.T2, P5.T1–P5.T3 | x86_64 + arm64-v8a presets, case-sensitive `res://` audit | covered |
| AC-1 | P2.T2, P2.T3, P2.T4 | boot-card and Android screenshots inspected; no stock controls | covered |
| AC-2 | P1.T1, P1.T3 | `project.godot` and Phase 1 resolved-settings evidence | covered |
| AC-3 | P1.T3.3 | `tests/test_display_preferences.gd` (12 tests, 100%/100%) | covered |
| AC-4 | P2.T4.1, P2.T4.2, P3.T2.2 | Phase 2 Windows captures, Phase 3 Android landscape capture, unit guards | covered |
| AC-5 | P2.T1, P2.T2 | `OFL.txt`, font SHA-256, `CREDITS.md`, four px recipes/PNGs/imports, icon comparison | covered |
| AC-6 | P1.T4, P2.T4, P3.T3, P4.T3, P5.T4, R1 | local gates exit 0; Phase R1 primary gate exit 0 at `fe2cdd2` | covered |
| AC-7 | P3.T1, P3.T2, P3.T3, R1.T1 | documented build paths; preset identity/options tests; package content audit | covered |
| AC-8 | P4.T1, P4.T2, P4.T3, R1.T2 | docs exist, fresh-clone export note added, synced at `e15a0a2`; clean worktree | covered |
| AC-9 | P5.T1–P5.T4 | workflow committed and locally validated; live GitHub Actions run pending | partial |
| AC-10 | P4.T3, P5.T1–P5.T4 | fresh-clone doctor/gate/export simulation; no artifacts, secrets, or absolute paths | covered |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 — Export presets ship dev addons, tests, px recipes, and conductor metadata** — **Resolved in Phase R1 (`fe2cdd2`)**
  - **File:** `export_presets.cfg:11` and `export_presets.cfg:59`
  - **What:** Both presets previously used `export_filter="all_resources"` with empty `exclude_filter`, packing `addons/gd-tools-*` scripts, `tests/*.gd`, `art/recipes/**/*.px.json`, and `conductor/.../metadata.json` into shipped builds.
  - **Why:** Player-facing builds shipped development-only tooling, art recipes, and internal repository metadata.
  - **Fix:** Both presets now set `exclude_filter="addons/gd-tools-*,tests/*,art/recipes/*,conductor/*"`; `tests/test_export_presets.gd` asserts all four patterns on both presets; exported packages contain zero forbidden paths and all 13 required runtime assets.
  - **Requirement:** FR-7
  - **Test gap:** Closed — `test_export_presets_exclude_development_only_paths()` added.

### Low

- **F2 — README omits creating build output subdirectories before fresh-clone exports** — **Resolved in Phase R1 (`fe2cdd2`)**
  - **File:** `README.md:76`
  - **What:** The README listed export commands without creating `build/windows` or `build/android`.
  - **Why:** Fresh-clone exports aborted when those directories were missing.
  - **Fix:** Added bash and PowerShell directory-creation commands before the first local export, updated the layout description, and corrected the test count to 37.
  - **Requirement:** FR-8
  - **Test gap:** none

- **F3 — Alt+F11 triggers fullscreen toggle despite extra-modifier rejection** — **Resolved in Phase R1 (`fe2cdd2`)**
  - **File:** `autoload/display_adapter.gd:53`
  - **What:** `_matches_toggle_chord` matched F11 regardless of `alt_pressed`.
  - **Why:** An undocumented Alt+F11 chord was accepted.
  - **Fix:** When `alt_pressed` is true only Alt+Enter/Alt+Keypad Enter match; plain F11 matches only when Alt is not pressed. Negative Alt+F11 assertion added to `tests/test_display_shortcuts.gd`.
  - **Requirement:** FR-3
  - **Test gap:** Closed — `alt_f11` negative assertion added.

- **F4 — Mixed CRLF and LF line endings committed across GDScript and rc files** — **Resolved in Phase R1 (`fe2cdd2`)**
  - **File:** `.gitattributes:1`
  - **What:** Several tracked `.gd`/rc files were committed CRLF while others were LF, with no `.gitattributes`.
  - **Why:** Mixed index line endings caused noisy cross-platform diffs.
  - **Fix:** Added `.gitattributes` enforcing LF for `*.gd`, `gdformatrc`, and `gdlintrc`; all 24 tracked `*.gd` + rc files report `i/lf w/lf attr/text eol=lf`. Vendored addon version files and `OFL.txt` were left untouched.
  - **Requirement:** NFR-5
  - **Test gap:** none

## Round 2 Delta Re-Review

- **Reviewer:** Antigravity Gemini Neon (Round 2 was launched before `conductor/workflow.md` reviewer routing was changed to Gemini Helium in `a1827a3`).
- **Delta range:** `4c58fc7276838508454800995fdb283cc986fdf0..fe2cdd2` (code); state recorded at `4e7d7ed`.
- **Verdict:** `PASS` — F1, F2, F3, F4 all `fixed`; new findings: none; `needs`: none; plan compliance clean.
- **Evidence reviewed:** `export_presets.cfg`, `tests/test_export_presets.gd`, `README.md`, `autoload/display_adapter.gd`, `tests/test_display_shortcuts.gd`, `.gitattributes`, `git ls-files --eol`, Windows embedded PCK and Android APK/sparse PCK contents, Phase R1 evidence and gate log, plan/metadata state.

## Overrides

- none

## Plan compliance

All 5 phases (39/39 tasks) and Phase R1 (2/2 tasks) are accounted for and verified. Every phase checkpoint (`d4e4b3d`, `97a38f5`, `cc9d7fa`, `357c82f`, `d0d2f4d`, `fe2cdd2`) stayed within its planned Touches plus its verification report. The Phase 4 `.gitignore` deviation and Phase 5 export-directory steps in CI are accurate and justified. Post-Phase-5 commit `e15a0a2` touched documentation only; `a1827a3` changed Conductor reviewer routing to Gemini Helium only. P5.T4 live GitHub-hosted CI confirmation remains intentionally pending post-push and is recorded as partial above.

## Out of scope

- none

## Debt

- None deferred. F1–F4 were all resolved in Phase R1 (`fe2cdd2`) and confirmed fixed in Round 2.

## Doc sync

`updated` — post-review sync refreshed `README.md`, `CHANGELOG.md`, and `conductor/tech-stack.md` for the Round 1 fixes (export package hygiene, 37 tests, fresh-clone export directories, `Alt+F11` gating, LF line-ending rules). No product or product-guidelines changes were needed.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 1 | 3 | 0 |
| 2 | PASS | 0 | 0 | 0 | 0 | 4 |
