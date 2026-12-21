# Pocket Workshop

Pocket Workshop is a cozy, all-ages pixel-art anthology of open-ended
tinkering toys built in Godot 4.8. Its MVP bench is **Signal Garden**: a
tile-based logic garden where players route Water and Light channels to make
flowers bloom.

> **Status: headless core preview.** The project currently boots to a static
> Storybook boot title card and includes the pure headless Signal Garden
> gameplay core, card schema v1 loader, and card validator. There is still no
> playable board or game scenes/UI/HUD/input/animations, no save/profile, no
> audio, and no real challenge cards or postcards; see
> [Not yet implemented](#not-yet-implemented).

## What exists today

- A Godot 4.8 project with a 640×360 landscape viewport, Compatibility
  renderer, nearest-neighbour integer scaling, and aspect-preserving
  letterboxing.
- A static, custom-drawn Storybook-garden boot title card showing the
  Pixelify Sans title `Pocket Workshop`, the `Signal Garden` subtitle, and a
  small "Foundation preview" note, with all player-facing strings
  externalized through Godot translation keys.
- A small display-preferences core and runtime adapter: desktop starts in
  borderless fullscreen and `F11` / `Alt+Enter` toggles to a resizable
  1280×720 window on Windows; the shortcuts are safe no-ops on Android and
  headless runs.
- Bundled Pixelify Sans Regular (SIL OFL 1.1) and original `px` art: the
  seed/sprout boot motif, placeholder application icon, boot splash, and
  20-colour warm garden morning palette.
- A `gd-tools` 1.0.0 harness with 152 unit and contract tests and an 80% line
  / 70% branch coverage gate; the current suite passes at 98.7% lines and
  96.8% branches.
- Windows Desktop release and Android debug export presets, verified locally;
  exports exclude development-only addons, `tests/` (including
  `tests/fixtures/cards/`), art recipes, and Conductor files.
- A GitHub Actions CI workflow (`.github/workflows/ci.yml`) with `checks`,
  `windows-export`, and `android-export` jobs on pull requests and pushes to
  `main`; CI uploads the Windows executable and Android debug APK as build
  artifacts.

### Signal Garden headless core

Under `games/signal_garden/core/`, the project now includes a pure, typed
GDScript gameplay core with no scenes, autoloads, network, persistence, or
randomness:

- **Typed model and tile geometry:** Water/Light channel masks, N/E/S/W
  directions, all eight tile types (Straight, Elbow, Splitter, Bridge, Valve,
  Delay, Filter, Gate), 0–3 clockwise rotations, and 1–12 rectangular board
  dimensions with a default 7×7 board.
- **Board state (`BoardState`):** blocked cells, fixed sources and flowers,
  locked and editable tiles, allowed tile types, per-tile valve/filter state,
  edit operations (place, rotate, remove, toggle valve, set filter channel),
  reset and copy, and unlocked tile count.
- **Deterministic simulation (`SgSimulation`):** synchronous tick simulation
  with one pulse per source per configured side on tick 1, one-tick-per-edge
  propagation, channel masks, flower accumulation and bloom, all eight tile
  rules, structured block reasons (`empty`, `blocked cell`, `no port`,
  `closed valve`, `filtered`, `gate closed`), a tick cap of `max_ticks`
  (default 64, card-overridable), quiescent early stop, and no mutation of
  board state. Runs return a structured trace and summary of ticks, events,
  stop reason, and flower states.
- **Card schema v1 and loader (`SgCardDefinition`):** local JSON card files
  designed to live under `games/signal_garden/data/` use schema version 1
  with fields `schema_version`, `id`, `title_key`, `goal_key`, `hint`
  (`text_key`, `icon`), `postcard_id`, `board` (`width`, `height`, `blocked`,
  `sources`, `flowers`, `initial_tiles`), `allowed_tiles`, and
  `bloom_targets`, plus optional `keep_closed`, `max_tiles`, and `max_ticks`.
  Coordinates are 0-based `{ "x", "y" }` objects; channel, direction, and tile
  type values are lower-case strings. The loader parses JSON into typed
  definitions with strict typed structured errors and a board factory; no
  real cards exist yet (authoring them is deferred to RM-4).
- **Card validator (`CardValidator`):** runs a clean tick-1 simulation against
  the supplied card board without mutating or resetting it (preserving player
  edits) and returns structured failures for missing blooms, `keep_closed`
  flowers that bloomed, `max_tiles` exceeded (counting unlocked tiles only,
  excluding locked tiles), disallowed tile types, and board/card layout
  mismatches, together with the simulation result and unlocked tile count.
- **Test-only fixture cards:** `tests/fixtures/cards/` holds schema version 1
  fixture cards for development and tests only, including integrated
  loader → board → simulation → validation tests. They are excluded from
  Windows and Android exports by the `tests/*` export filter; no real
  challenge cards or postcards exist yet.

## Requirements

- **Godot 4.8 stable** (standard build, no .NET required) with `godot` on
  your `PATH`.
- **`gd-tools` 1.0.0** for tests, coverage, lint, and formatting, running on
  **Python 3.13**. Install the pinned dev harness from PyPI:

  ```bash
  python -m pip install gd-tools-cli==1.0.0
  ```

  The `gd-tools-cli` 1.0.0 distribution provides the `gd-tools` command and
  pulls in `gdtoolkit` 4.8.0 for `gdlint` and `gdformat`.
- **Windows export:** standard Godot 4.8 export templates installed under
  `%APPDATA%\Godot\export_templates\4.8.stable`.
- **Android export:** JDK 21, Android SDK with platform 36, build-tools
  36.1.0, NDK 29.0.14206865, and CMake 3.22.1 (as used by the Godot 4.8
  Gradle build), plus a local debug keystore configured in Godot's editor
  settings. No release signing keys are needed.

## Setup and commands

Run `gd-tools doctor --fix` after cloning to restore the committed gd-tools
scaffolding and managed addons. Run all commands from the repository root.

| Task | Command |
| --- | --- |
| Setup (fresh clone) | `gd-tools doctor --fix` |
| Run the game | `godot --path .` |
| Run tests | `gd-tools test` |
| Coverage gate | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` |
| Lint | `gd-tools lint` |
| Format | `gd-tools format` |
| Check formatting | `gd-tools format --check` |
| Typecheck / import | `godot --headless --path . --import` |
| Windows release build | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` |
| Android debug build | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` |

On a fresh clone, create the export output directories before the first local
export; Godot does not create them automatically:

```bash
mkdir -p build/windows build/android
```

```powershell
New-Item -ItemType Directory -Force build/windows, build/android
```

Open the editor with `godot -e --path .`. Before committing, run the combined
gate:

```bash
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

## Platform notes

- **Display:** the game renders to a 640×360 internal viewport with
  nearest-neighbour integer scaling and aspect-preserving letterboxing.
- **Windows:** starts in borderless fullscreen (`WINDOW_MODE_FULLSCREEN`,
  `display/window/size/mode=3`). `F11` or `Alt+Enter` toggles between
  borderless fullscreen and a resizable 1280×720 window. The chosen mode is
  not saved yet; preference persistence arrives with the profile and settings
  work (RM-5).
- **Android:** Android 10+ (API 29), `arm64-v8a`, landscape, immersive mode.
  The fullscreen shortcuts are not handled on Android (safe no-op), as on
  headless runs. Application ID: `com.mansyar.pocketworkshop`.
- **Build outputs:** exports are written under `build/`, which is gitignored.
  The Android debug APK is signed with the local debug keystore; keystore
  paths and passwords are never committed.
- **Runtime:** fully offline. The game makes no network calls and has no
  accounts, analytics, ads, or telemetry.

## Project layout

Top-level files and directories:

```
.gitattributes          # enforces LF line endings for GDScript and rc files
.github/workflows/ci.yml # GitHub Actions checks and platform export jobs
.gitignore              # ignores .conductor/, .godot/, build/, .gd-tools/
AGENTS.md               # agent instructions and Conductor entry point
CHANGELOG.md            # notable changes (Keep a Changelog style)
CREDITS.md              # asset, font, and tool attribution
LICENSE                 # MIT License (source code)
LICENSE-ASSETS          # CC BY 4.0 (original project assets)
README.md               # this file
addons/                 # managed gd-tools Godot addons
art/recipes/            # px source recipes (source of truth for art)
assets/                 # bundled font, OFL text, and rendered px art
autoload/               # runtime autoloads (DisplayAdapter)
build/                  # local export outputs (ignored; create before export)
common/                 # shared core logic, UI boot card, palette, i18n
conductor/              # project context, specs, plans, workflow, evidence
export_presets.cfg      # Windows Desktop release and Android debug presets
games/signal_garden/core/ # headless typed GDScript core
games/signal_garden/data/ # planned for RM-4; not yet created
gd-tools.toml           # gd-tools test, coverage, lint, and format config
gdformatrc, gdlintrc    # formatter and linter configuration
project.godot           # Godot 4.8 project settings and main scene
tests/                  # gd-tools native test suites
tests/fixtures/cards/   # test-only fixture cards (excluded from exports)
```

`build/` is never committed. On a fresh clone, create the `build/windows` and
`build/android` directories before the first local export as noted under
[Setup and commands](#setup-and-commands); GitHub Actions CI
(`.github/workflows/ci.yml`) creates them and runs the checks and both exports
from a clean checkout, uploading the Windows executable and Android debug APK
as workflow artifacts.

## Credits and licensing

- **Source code:** MIT License; see [LICENSE](LICENSE).
- **Original assets** (px recipes, rendered PNG art, translation strings, and
  original audio when added): Creative Commons Attribution 4.0 International
  (CC BY 4.0); see [LICENSE-ASSETS](LICENSE-ASSETS).
- **Pixelify Sans Regular:** third-party font under the SIL Open Font License
  1.1; license text at [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
- **Attribution and provenance:** see [CREDITS.md](CREDITS.md) and
  [CHANGELOG.md](CHANGELOG.md).

## Not yet implemented

The current preview is intentionally limited. The headless core exists, but
the following are planned for later tracks and are not present yet:

- Playable Signal Garden board and game scenes, UI/HUD, input handling, and
  animations (RM-3)
- Real 20 challenge cards with hint copy and postcard metadata (RM-4)
- Progression, hints, and the postcards collection screen (RM-4, RM-5)
- Saves, settings, and display-preference persistence (RM-5)
- Sandbox mode (RM-6)
- Final `px` gameplay art kit and Storybook UI/theme beyond the boot card
  (RM-7)
- Audio kit, SFX and ambient buses, and settings controls (RM-7)
- Workshop shell (bench registry, pause/settings page, shared shell)
- The `v*` tag release workflow and GitHub Release artifacts (RM-8)

Development process and quality gates are described in
[conductor/workflow.md](conductor/workflow.md); product scope is in
[conductor/product.md](conductor/product.md).
