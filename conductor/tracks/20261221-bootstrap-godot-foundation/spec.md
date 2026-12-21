# Bootstrap the Godot 4.8 project, gd-tools harness, export presets, and CI — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

RM-1 turns the empty Pocket Workshop repository into a runnable, tested,
exportable Godot **4.8 stable** project for Windows x86_64 and Android 10+
arm64. It establishes the 640×360 presentation baseline, a custom-drawn
foundation boot title card, original px placeholder art, Pixelify Sans, the
gd-tools test/coverage harness, Windows and Android export presets, repository
licensing/docs, and GitHub Actions CI for PRs and `main`. No Signal Garden
gameplay, simulation, cards, saving, or audio is built in this track.

## Problem / Motivation

The repository has project definitions and a workflow but no Godot project,
test harness, export presets, or CI. Every later track would otherwise invent
its own settings and checks, and Windows/Android export failures would surface
late. RM-1 makes the project bootable, verifiable, and exportable from the
first PR.

## Goals & Success Metrics

- **Goal:** A clean clone boots the foundation preview, passes the full
  local/CI quality gate, and exports Windows release and Android debug
  artifacts.
- **Metric:** `gd-tools check`, 80/70 coverage, headless import, and headless
  smoke pass locally; all three GitHub Actions jobs (`checks`,
  `windows-export`, `android-export`) pass on the foundation PR; the boot card
  shows correctly on Windows and Android, with F11/Alt+Enter toggling
  borderless fullscreen/windowed on Windows.
- **Metric:** No stock Godot controls, default project icon, or unlicensed
  assets appear in the foundation build; Pixelify Sans is bundled only with
  verified OFL text.

## Scope

### In Scope

- Godot 4.8 project scaffold and settings: app name, 640×360 landscape
  viewport, Compatibility renderer, nearest-neighbor scaling, 16:9 letterboxing
  with integer-friendly scaling, borderless fullscreen desktop default
  (`display/window/size/mode=3`), resizable 1280×720 windowed fallback, Android
  immersive landscape.
- A static, non-interactive, custom-drawn **foundation boot title card**: warm
  garden palette, original px seed/sprout motif, Pixelify Sans title text
  (`Pocket Workshop`, `Signal Garden`, small “Foundation preview” note), no
  stock controls. RM-3 replaces it with Card 1.
- A small typed **display-preferences core**: default borderless fullscreen,
  toggle to/from windowed 1280×720 resizable, safe no-op outside desktop; pure
  logic covered by unit tests. Runtime application via `DisplayServer`; `F11`
  and `Alt+Enter` toggle on Windows; no persistence in RM-1.
- Verify Pixelify Sans's SIL OFL license; bundle the font and its OFL text;
  record it in `CREDITS.md`. Author minimal original px recipe(s) for the
  seed/sprout boot motif and a temporary app icon; validate/render via `px`;
  commit recipes and rendered PNGs. Final wordmark, palette, icons, splash, and
  full Storybook theme remain for RM-3/RM-7.
- Initialize gd-tools (`gd-tools init --non-interactive --no-agent-setup`),
  commit its config and managed addons, configure coverage scope, and add
  initial unit tests plus the headless smoke path.
- Export presets in `export_presets.cfg`: **Windows Desktop** release →
  `build/windows/PocketWorkshop.exe`; **Android** debug →
  `build/android/PocketWorkshop-debug.apk`; application ID
  `com.mansyar.pocketworkshop`, min SDK 29, arm64-v8a, landscape, immersive,
  placeholder original icon.
- Repository docs and metadata: `README.md`, `CHANGELOG.md`, `CREDITS.md`,
  `LICENSE` (MIT, holder `mansyar`), `LICENSE-ASSETS` (CC BY 4.0), `.gitignore`
  entries for `.godot/` and `build/` (keeping `.conductor/`).
- CI: `.github/workflows/ci.yml` triggered on `pull_request` and pushes to
  `main`, with `checks`, `windows-export`, and `android-export` jobs using
  pinned Godot 4.8 stable and `gd-tools 1.0.0`, uploading build artifacts.

### Out of Scope

- Signal Garden simulation, tiles, cards, board interaction, HUD, tutorial,
  sandbox, postcards, or save/profile system.
- Audio/SFX/ambient and audio buses.
- Final Storybook theme, wordmark, palette, 9-slice UI, final icon/splash, or
  postcard illustrations (RM-3/RM-7).
- `v*` tag release workflow and GitHub Release publishing (RM-8); Play
  Store/release signing.
- Web/Linux/macOS exports, C#/.NET, GUT/GdUnit4, or third-party test
  frameworks.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | The project boots into a foundation main scene using Godot 4.8 with the 640×360 landscape baseline, Compatibility renderer, nearest-neighbor filtering, aspect-preserving letterboxed scaling, borderless fullscreen desktop default, and 1280×720 resizable windowed fallback. | must |
| FR-2 | The main scene is a static, non-interactive, custom-drawn boot title card showing the Pixelify Sans title, `Pocket Workshop`, `Signal Garden`, a small foundation preview note, and the original px seed/sprout motif, with no stock Godot controls, default icon, or gameplay buttons. | must |
| FR-3 | On Windows, `F11` and `Alt+Enter` toggle between borderless fullscreen and a resizable 1280×720 window without errors; on Android and headless runs, the toggle is a safe no-op and never crashes. | must |
| FR-4 | A typed, testable display-preferences core owns the default mode, windowed size, toggle behavior, and platform guard; its runtime adapter applies the mode through `DisplayServer`. Persistence is deferred to RM-5. | must |
| FR-5 | Pixelify Sans is bundled only after verifying its SIL OFL license, with OFL text and a `CREDITS.md` entry; minimal original px recipes for the boot motif and placeholder app icon validate and render, are committed with their output PNGs, and replace any engine-default icon/splash branding. | must |
| FR-6 | The gd-tools harness is initialized and committed with its addon, `gd-tools.toml`, coverage excludes limited to presentation glue, unit tests for the display core, and a headless smoke path; the 80% line / 70% branch gate is active. | must |
| FR-7 | Windows Desktop release and Android debug export presets are configured with application ID `com.mansyar.pocketworkshop`, min SDK 29, arm64-v8a, landscape, immersive mode, and produce the expected artifacts at the documented paths. | must |
| FR-8 | Repository docs and licensing files exist and accurately describe the foundation preview, dev/test/build commands, asset provenance, licenses, and what is not yet implemented; `.gitignore` excludes `.godot/` and `build/` while `.conductor/` stays ignored. | must |
| FR-9 | `.github/workflows/ci.yml` runs on every PR and push to `main` with `checks`, `windows-export`, and `android-export` jobs; all three pass on the foundation PR and upload Windows and Android artifacts. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Reproducible setup: fresh checkout can be restored with `gd-tools doctor --fix`; tool versions are pinned; no committed absolute local paths, build outputs, `.godot/`, or secrets. |
| NFR-2 | Headless safety: the boot scene and display adapter work under `--headless`; the smoke run exits 0 promptly and CI jobs finish within normal runner time. |
| NFR-3 | Offline, private runtime: no network calls, accounts, analytics, ads, or telemetry; CI uses only `GITHUB_TOKEN`; Android debug builds need no release signing keys. |
| NFR-4 | Accessibility baseline: boot text is at least 16px at 640×360 with AA contrast, no rapid flashing or essential motion; shortcuts are documented. |
| NFR-5 | Maintainability: typed GDScript where practical, snake_case, no C#/.NET; format/lint clean; tests isolated and deterministic. |
| NFR-6 | Portability: Windows x86_64 and Android 10+ (API 29) arm64-v8a; case-sensitive-safe paths for Linux CI. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Launching the project shows the custom-drawn foundation boot card with Pixelify Sans and the original px motif; no stock Godot controls, default icon, or gameplay buttons appear. | FR-1, FR-2, FR-5 |
| AC-2 | Project settings and boot behavior reflect 640×360, Compatibility, nearest filtering, 16:9 letterbox scaling, borderless fullscreen default, and 1280×720 resizable windowed fallback. | FR-1, FR-4 |
| AC-3 | Display-preferences unit tests cover default mode, both toggle directions, windowed size, platform guard, and headless no-op; they pass, and the coverage gate reports at least 80% lines / 70% branches. | FR-3, FR-4, FR-6 |
| AC-4 | On Windows, F11 and Alt+Enter each toggle fullscreen/windowed with visual evidence; the Android build boots in landscape immersive mode and ignores the shortcuts without error (or is recorded as partial with the documented manual exception). | FR-3, FR-7 |
| AC-5 | Pixelify Sans's OFL text and `CREDITS.md` entry are present; px recipes for the boot motif and placeholder icon pass `px_validate`, render successfully, and their outputs are imported. | FR-5 |
| AC-6 | `gd-tools check`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `godot --headless --path . --import`, and `godot --headless --path . --quit-after 2` all exit 0. | FR-6, NFR-2 |
| AC-7 | Windows release export produces `build/windows/PocketWorkshop.exe`; Android debug export produces `build/android/PocketWorkshop-debug.apk` with the required identity and Android options. | FR-7 |
| AC-8 | README, CHANGELOG, CREDITS, LICENSE, and LICENSE-ASSETS exist and match the shipped foundation state and provenance; git status remains clean of ignored artifacts. | FR-8, NFR-1, NFR-3 |
| AC-9 | GitHub Actions runs `checks`, `windows-export`, and `android-export` on the foundation PR and push to `main`; all pass and artifacts are downloadable; no tag release workflow is added. | FR-9, NFR-6 |
| AC-10 | A fresh-clone setup check (`gd-tools doctor --fix` then the local gate) passes with no committed build artifacts, secrets, or local absolute paths. | NFR-1, NFR-2, NFR-4, NFR-5 |

## Edge Cases

- Headless/CI runs have no display server: display toggle and boot must not fail;
  smoke exit code 0.
- Non-16:9 displays: letterbox the 16:9 viewport; never stretch. Scaling remains
  pixel-crisp and integer-friendly.
- Toggle on Android or while headless: safe no-op, no errors or warnings that
  fail checks.
- Pixelify Sans license cannot be verified: do not bundle it; stop and ask
  before choosing another verified OFL pixel font.
- Android emulator unavailable: follow the workflow manual exception — record a
  partial with export + build evidence and request a human device check.
- Missing gd-tools addon/config on a fresh clone: `gd-tools doctor --fix`
  restores the committed scaffolding.
- Linux CI path casing differs from Windows: all resource paths must match case
  exactly.

## Dependencies

- **Tracks:** none.
- **External:** Godot 4.8 stable editor/export templates; Java 21 and Android
  SDK; Python 3.13 + `gd-tools 1.0.0` + `gdtoolkit 4.8.0`; `px` MCP; Pixelify
  Sans OFL source; GitHub Actions. No runtime services.

## Open Questions & Assumptions

- **Open questions:** none.
- **Assumption:** Copyright holder is `mansyar`; Windows product name is
  `Pocket Workshop`; Android application ID is `com.mansyar.pocketworkshop`.
- **Assumption:** F11/Alt+Enter is handled by the runtime display adapter;
  persistence is wired into the versioned profile in RM-5.
- **Assumption:** The foundation boot card is a temporary preview replaced by
  Card 1 in RM-3; the placeholder icon/splash and boot motif are replaced by
  final art in RM-7.
- **Assumption:** Branch-protection enabling on GitHub is a repository setting
  applied once the three CI check names have run; the workflow is ready for it
  in RM-1.
- **Assumption:** An Android emulator or device is available for a boot check;
  otherwise the documented manual exception applies.

## References

- `conductor/product.md`, `conductor/product-guidelines.md`,
  `conductor/tech-stack.md`, `conductor/workflow.md`
- `conductor/roadmap.md` (RM-1)
- Pixelify Sans (Google Fonts, SIL Open Font License — verify during
  implementation)
