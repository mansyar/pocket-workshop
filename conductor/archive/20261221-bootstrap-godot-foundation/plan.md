# Bootstrap the Godot 4.8 project, gd-tools harness, export presets, and CI — Implementation Plan

> **Branch:** `chore/20261221-bootstrap-godot-foundation`
> **Base:** `main` @ `3e38bf122b085a25a4a1dc234b50f76580eb84a1`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Project scaffold, gd-tools harness, and display-preferences core

- **Goal:** A bootable Godot 4.8 project with committed gd-tools configuration, a tested display-preferences core, and the full local gate passing.
- **Depends on:** none
- **Covers:** FR-1, FR-4, FR-6, NFR-1, NFR-2, NFR-5, AC-2, AC-3, AC-6
- **Touches:** `project.godot`, `.gitignore`, `gd-tools.toml`, `gdformatrc`, `gdlintrc`, `.gd-tools/**`, `addons/**`, `common/core/**`, `autoload/**`, `common/ui/foundation_boot.*`, `tests/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** Bootable Godot 4.8 project with 640×360 viewport, borderless fullscreen default, gd-tools 9/9, typed display-preferences core, and 12/12 tests at 100% lines / 100% branches; full gate exits 0.
- **Checkpoint:** `d4e4b3d` — `chore(foundation): scaffold Godot 4.8 project, gd-tools harness, and display-preferences core`
- **Evidence:** `verification/phase-1.md`

- [x] **P1.T1: Initialize Godot 4.8 project settings and ignore rules** — covers: FR-1
  - [x] **P1.T1.1: Create `project.godot`** with app name, 640×360 viewport, Compatibility renderer, nearest filtering, aspect-preserving scaling, borderless fullscreen default (`mode=3`), and main scene; add `.gitignore` entries for `.godot/` and `build/`.
  - [x] **P1.T1.2: Add the minimal `foundation_boot` main scene/script placeholder** so the project boots and passes headless smoke.
- [x] **P1.T2: Bootstrap gd-tools configuration and coverage scope** — covers: FR-6
  - [x] **P1.T2.1: Run `gd-tools init --non-interactive --no-agent-setup`**; commit generated config/addons; set test dirs and presentation-only coverage excludes.
  - [x] **P1.T2.2: Confirm `gd-tools doctor` passes** for the managed tooling.
- [x] **P1.T3: Implement display-preferences core and runtime adapter** — covers: FR-4, NFR-5
  - [x] **P1.T3.1: Add a typed display-preferences helper** with default borderless fullscreen, 1280×720 resizable windowed size, toggle behavior, and platform/headless guard.
  - [x] **P1.T3.2: Add the runtime `DisplayServer` adapter** and register it as an autoload.
  - [x] **P1.T3.3: Add unit tests** for defaults, both toggle directions, windowed size, and guard/headless no-op.
- [x] **P1.T4: Verify the phase gate** — covers: AC-3, AC-6
  - [x] **P1.T4.1: Run the Phase 1 verification command**, record evidence, and confirm no unignored build artifacts.

## Phase 2: Foundation boot title card, Pixelify Sans, and px art

- **Goal:** The boot preview renders the custom-drawn storybook card with verified Pixelify Sans and original px art; F11/Alt+Enter toggles desktop display modes safely.
- **Depends on:** Phase 1
- **Covers:** FR-2, FR-3, FR-5, NFR-4, NFR-5, AC-1, AC-4, AC-5
- **Touches:** `art/recipes/**`, `assets/art/**`, `assets/fonts/**`, `common/ui/**`, `common/i18n/**`, `autoload/**`, `project.godot`, `CREDITS.md`, `tests/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** Storybook boot title card renders with verified Pixelify Sans, four original px recipes, externalized translation strings, and real Windows F11/Alt+Enter fullscreen↔windowed captures; 29/29 tests at 100% lines / 100% branches and full gate green.
- **Checkpoint:** `97a38f5` — `chore(foundation): draw storybook boot card with Pixelify Sans, px art, and display shortcuts`
- **Evidence:** `verification/phase-2.md`

- [x] **P2.T1: Verify and bundle Pixelify Sans** — covers: FR-5
  - [x] **P2.T1.1: Verify the SIL OFL license** at the source, add the font and `OFL.txt` under `assets/fonts/`, and record the entry in `CREDITS.md`.
  - [x] **P2.T1.2: Wire Pixelify Sans as the UI font** in the boot presentation/theme stub.
- [x] **P2.T2: Author the px boot motif and placeholder icon** — covers: FR-5
  - [x] **P2.T2.1: Write and inspect px recipes** for the seed/sprout boot motif and placeholder app icon; pass `px_validate` and render.
  - [x] **P2.T2.2: Commit rendered PNGs**, configure project icon/boot splash so no engine-default branding appears, and record provenance.
- [x] **P2.T3: Build the custom-drawn boot title card** — covers: FR-2, FR-5, NFR-4
  - [x] **P2.T3.1: Implement the custom-drawn scene** with warm garden palette, motif, `Pocket Workshop`, `Signal Garden`, and “Foundation preview” note; 16px+ text, AA contrast, no stock controls or gameplay buttons.
  - [x] **P2.T3.2: Externalize player-facing boot strings** through Godot translation keys/resources from day one.
- [x] **P2.T4: Wire fullscreen shortcuts and capture visual evidence** — covers: FR-3, AC-4
  - [x] **P2.T4.1: Add F11 and Alt+Enter handling** to the runtime adapter; unit-test shortcut mapping and platform guard.
  - [x] **P2.T4.2: Capture Windows evidence** of the boot card and fullscreen↔windowed toggle; run the Phase 2 gate and smoke check.

## Phase 3: Export presets and local platform builds

- **Goal:** Windows release and Android debug exports build locally with the required platform settings and boot to the foundation card.
- **Depends on:** Phase 2
- **Covers:** FR-1, FR-3, FR-7, AC-4, AC-7
- **Touches:** `export_presets.cfg`, `project.godot`, `tests/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk`
- **Status:** verified
- **Result:** Windows release exe (`build/windows/PocketWorkshop.exe`, 104,724,648 B) and Android debug APK (`build/android/PocketWorkshop-debug.apk`, 78,181,797 B) export and boot the foundation card; package `com.mansyar.pocketworkshop`, minSdk 29, arm64-v8a, landscape immersive; 36/36 tests at 100% lines / 100% branches; primary gate and both exports exit 0.
- **Checkpoint:** `cc9d7fa` — `chore(foundation): add Windows release and Android debug export presets and builds`
- **Evidence:** `verification/phase-3.md`

- [x] **P3.T1: Configure and verify the Windows Desktop release preset** — covers: FR-7
  - [x] **P3.T1.1: Create the Windows preset** (x86_64, product name `Pocket Workshop`, original icon, output `build/windows/PocketWorkshop.exe`) and test export.
  - [x] **P3.T1.2: Launch the exported executable** and capture boot visual evidence.
- [x] **P3.T2: Configure and verify the Android debug preset** — covers: FR-1, FR-3, FR-7, AC-4
  - [x] **P3.T2.1: Create the Android preset** with ID `com.mansyar.pocketworkshop`, min SDK 29, arm64-v8a, landscape, immersive mode, original icon, and debug keystore handling; export `build/android/PocketWorkshop-debug.apk`.
  - [x] **P3.T2.2: Inspect APK configuration and boot the app** on an emulator or device if available; capture landscape screenshot evidence, or record a partial with the documented manual exception.
- [x] **P3.T3: Add export-preset contract tests and verify the gate** — covers: AC-7
  - [x] **P3.T3.1: Add tests that assert preset values and output paths**, run the Phase 3 gate and exports, and confirm build outputs remain ignored.

## Phase 4: Repository documentation and licensing

- **Goal:** Repository docs, licenses, credits, and ignore rules accurately describe the foundation build and its provenance.
- **Depends on:** Phase 3
- **Covers:** FR-8, NFR-1, NFR-3, AC-8
- **Touches:** `README.md`, `CHANGELOG.md`, `CREDITS.md`, `LICENSE`, `LICENSE-ASSETS`, `.gitignore`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** `README.md`, `CHANGELOG.md`, `CREDITS.md`, MIT `LICENSE` (2026 mansyar), and CC BY 4.0 `LICENSE-ASSETS` are committed and accurately describe the foundation preview; commands match `workflow.md`; 36/36 tests at 100% lines / 100% branches; gate exit 0; no absolute paths, secrets, or unignored artifacts.
- **Checkpoint:** `357c82f` — `docs(foundation): document foundation preview, licensing, credits, and changelog`
- **Evidence:** `verification/phase-4.md`

- [x] **P4.T1: Write the README** — overview, foundation preview status, requirements, run/test/build commands, Windows/Android notes, layout, and what is not yet implemented.
- [x] **P4.T2: Write licensing, credits, and changelog** — MIT `LICENSE` (`mansyar`, 2026), CC BY 4.0 `LICENSE-ASSETS`, complete `CREDITS.md` (Pixelify Sans OFL, px originals, tools), and `CHANGELOG.md`.
- [x] **P4.T3: Verify docs, commands, and repo hygiene** — cross-check commands against `workflow.md`; verify no ignored artifacts, secrets, or absolute local paths; confirm `.gitignore` coverage.

## Phase 5: GitHub Actions CI

- **Goal:** CI runs `checks`, `windows-export`, and `android-export` on every PR and push to `main`, matching local commands and passing on the foundation PR.
- **Depends on:** Phase 4
- **Covers:** FR-9, NFR-6, AC-9, AC-10
- **Touches:** `.github/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk`
- **Status:** verified
- **Result:** `.github/workflows/ci.yml` defines `checks` (ubuntu-latest), `windows-export` (windows-latest), and `android-export` (ubuntu-latest) on PR and `main` push, pinned to Godot 4.8-stable, `gd-tools-cli==1.0.0`, `gdtoolkit==4.8.0`, Python 3.13, Java 21, and verified Action majors. Local validation: actionlint/shellcheck clean, command parity with `workflow.md`, fresh-clone `gd-tools doctor --fix` + checks, fresh-clone Windows and Android exports, and primary full gate + both exports all exit 0 (36/36 tests, 100%/100%). Live hosted CI and artifact download confirmation are carried to integrated verification after push.
- **Checkpoint:** `d0d2f4d` — `ci(foundation): run checks and Windows/Android exports in GitHub Actions`
- **Evidence:** `verification/phase-5.md`

- [x] **P5.T1: Add the `checks` job** on `ubuntu-latest` — Python 3.13 + `gd-tools 1.0.0`, Godot 4.8 stable headless, `gd-tools doctor --fix`, format check, lint, tests + 80/70 coverage, headless import, and smoke.
- [x] **P5.T2: Add the `windows-export` job** on `windows-latest` — Godot 4.8 stable + templates, Windows release export, artifact upload.
- [x] **P5.T3: Add the `android-export` job** on `ubuntu-latest` — Java 21, Android SDK, Godot 4.8 stable + templates, debug keystore, Android debug APK export, artifact upload.
- [x] **P5.T4: Validate the workflow and local equivalents** — YAML validation, command parity with `workflow.md`, local full gate + both exports; after the branch is pushed, confirm all three checks are green and artifacts are downloadable (recorded in integrated verification).

## Phase R1: Review Fixes

- **Goal:** Resolve review findings F1, F2, F3, and F4.
- **Depends on:** Phase 5
- **Covers:** F1, F2, F3, F4
- **Touches:** `export_presets.cfg`, `tests/test_export_presets.gd`, `README.md`, `autoload/display_adapter.gd`, `common/ui/foundation_boot.gd`, `tests/test_boot_presentation.gd`, `tests/test_display_shortcuts.gd`, `gdformatrc`, `gdlintrc`, `.gitattributes`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk`
- **Status:** verified
- **Result:** F1–F4 resolved: both export presets exclude `addons/gd-tools-*,tests/*,art/recipes/*,conductor/*` and exported packages were inspected to confirm only runtime files remain; README documents fresh-clone build directories; `Alt+F11` is a no-op with a regression test; GDScript/rc line endings normalized to LF with `.gitattributes`. Gate exit 0 (37/37 tests, 100%/100%).
- **Checkpoint:** `fe2cdd2` — `fix(foundation): resolve review findings F1-F4`
- **Evidence:** `verification/phase-R1.md`

- [x] **R1.T1: Resolve F1** — exclude development-only paths from both export presets and add contract tests; verify exported packages omit them.
- [x] **R1.T2: Resolve F2, F3, F4** — document fresh-clone build directories, block Alt+F11 gating inconsistency with a test, and normalize committed GDScript/rc line endings with `.gitattributes`.
