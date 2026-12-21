# Pocket Workshop

Pocket Workshop is a cozy, all-ages pixel-art anthology of open-ended
tinkering toys built in Godot 4.8. Its MVP bench is **Signal Garden**: a
tile-based logic garden where players route Water and Light channels to make
flowers bloom.

> **Status: playable Signal Garden dev-card preview.** The project boots
> directly into `res://games/signal_garden/ui/play_scene.tscn` with four
> temporary development cards, and the foundation boot title card is retired.
> Real 20-card progression, saves/settings, Sandbox gameplay, audio, and final
> art are not implemented yet; see [Not yet implemented](#not-yet-implemented).

## What exists today

- A Godot 4.8 project with a 640×360 landscape viewport, Compatibility
  renderer, nearest-neighbour integer scaling, aspect-preserving letterboxing,
  a custom Storybook Garden Theme, and initial `px` gameplay/UI art.
- A playable Signal Garden screen with a custom-drawn board, tile tray, HUD
  shell, tick-by-tick Grow playback, Seed Note hint overlay, Cards | Sandbox
  tabs, and a pure typed `SgPlayController` that owns the gameplay UI logic.
- Four temporary schema-v1 development cards under
  `games/signal_garden/data/cards/`, plus the pure Signal Garden core, card
  loader, and validator from RM-2.
- A small display-preferences core and runtime adapter: desktop starts in
  borderless fullscreen and `F11` / `Alt+Enter` toggles to a resizable
  1280×720 window on Windows; the shortcuts are safe no-ops on Android and
  headless runs.
- Bundled Pixelify Sans Regular (SIL OFL 1.1) and original `px` art: brand
  seed/sprout motif, application icon, boot splash, 20-colour warm garden
  morning palette, and the initial Signal Garden gameplay/UI art set.
- A `gd-tools` 1.0.0 harness with 252 unit, scene, and contract tests and an
  80% line / 70% branch coverage gate; the current suite passes at 96.4% lines
  and 91.2% branches.
- Windows Desktop release and Android debug export presets, verified locally;
  exports exclude development-only addons, `tests/` (including
  `tests/fixtures/cards/`), art recipes, and Conductor files.
- A GitHub Actions CI workflow (`.github/workflows/ci.yml`) with `checks`,
  `windows-export`, and `android-export` jobs on pull requests and pushes to
  `main`; CI uploads the Windows executable and Android debug APK as build
  artifacts.

### Signal Garden playable preview

The play scene at `games/signal_garden/ui/play_scene.tscn` is the project's
main scene and boots directly into the first dev card:

- **Board and HUD:** a 640×360 single-screen Storybook layout with a card
  header (title, one-line goal, constraints, progress, previous/next card), a
  32×32-cell board frame, tile tray, action row, and inline status feedback.
  The board renders blocked cells, sources, flowers, locked tiles, placed
  tiles with rotation/state, selection highlights, and gentle invalid nudges.
- **Tile editing:** tap/click a tray tile and then a valid empty cell to
  place it; tap a placed tile to select it, then use the contextual Turn,
  Remove, valve Open/Close, and Filter Water/Light controls. Locked tiles and
  fixtures cannot be edited, and edits are disabled during playback.
- **Undo, Reset, and Seed Note:** Undo reverses recorded board mutations
  (bounded history), Reset restores the card's starting layout, and the Seed
  Note control opens the card's hint overlay (pausing active playback) with no
  cost or board mutation.
- **Grow and playback:** Grow validates the current board through
  `CardValidator` without resetting or mutating it, then plays the stored
  trace tick by tick with emissions, blocks, receptions, and blooms. Grow
  toggles Pause/Resume; after completion it replays from tick 1. Passing
  validation shows an inline completion note with a Next card action that
  wraps through the dev cards; unmet targets, `keep_closed`, and `max_tiles`
  use gentle non-shaming copy.
- **Shell:** always-visible Cards | Sandbox tabs stop playback when switching;
  Sandbox opens a designed future-track page with a large return control and
  preserves the current in-memory board when returning to Cards.
- **Accessibility and input:** visible control equivalents plus keyboard
  accelerators (`Space` Grow/Pause/Resume, `Ctrl+Z` Undo, `H` Hint), visible
  keyboard focus, at least 44×44 logical-pixel discrete targets, generous
  board cell snap, and in-memory Reduced Motion and Signal Labels flags
  (both default off; no settings UI or persistence yet). All feedback is
  visual; there is no audio or save/settings data yet.

### Dev cards

`games/signal_garden/data/cards/` holds four temporary development cards with
draft copy, loaded in deterministic filename order through
`SgCardDefinition.load_file`:

| File | ID | Board | Focus |
| --- | --- | --- | --- |
| `dev_01_first_sprout.json` | `dev_01_first_sprout` | 4×3 | Water and opening a closed valve |
| `dev_02_rainbow_mix.json` | `dev_02_rainbow_mix` | 5×3 | Water + Light, filter switch, delay, rotation |
| `dev_03_quiet_companion.json` | `dev_03_quiet_companion` | 5×4 | `keep_closed`, splitter/gate, `max_tiles` |
| `dev_04_endless_loop.json` | `dev_04_endless_loop` | 5×4 | Loop ending at `max_ticks` with splitter, delay, bridge |

Together they temporarily exercise all eight tile types, both channels,
`keep_closed`, and `max_tiles`. They are preview content for RM-3 only; the
real 20-card progression, final hint copy, and postcard metadata remain RM-4.

### Custom Theme and initial px art

`common/ui/storybook_theme.tres` is the single custom Theme styling every
Control used in play (panels, buttons, tabs, slots, labels, Seed Note,
completion, error, and Sandbox frames) with default/hover/pressed/focus/
disabled states, Pixelify Sans typography, and 9-slice textures. Original `px`
recipes and rendered PNGs live under `art/recipes/{sg,ui}/` and
`assets/art/{sg,ui}/`:

- Gameplay art covers all eight tile types, Valve/Filter/Gate state variants,
  locked marker, blocked cell, Water/Light sources, Water/Light pulses,
  blocked puff, bloom glow, and layered flower cues (base stem, required
  channel badge, accumulated progress pips, bloomed flower, and bloom
  flourish).
- UI art covers storybook panels/frames, primary/secondary/Grow button states,
  tabs, tray slots, Seed Note, completion/error frames, and the icon set
  (Water, Light, Grow, Undo, Reset, Rotate, Remove, Hint, lock, previous/next,
  Cards, Sandbox).

The initial art set is temporary preview content for this track and will be
polished and expanded with the full art kit in RM-7. All art uses the central
warm-garden-morning palette and is rendered nearest-neighbour; essential text
is never baked into art.

### Localization and copy

All player-facing text — UI labels, status/completion copy, error/result
copy, block reasons, constraint labels, and dev-card title/goal/hint copy —
resolves from Godot translation keys in `common/i18n/sg_strings.csv`
compiled to `common/i18n/sg_strings.en.translation` (the only registered
translation resource). No visible string is hardcoded in scenes or scripts.

### Signal Garden headless core

Under `games/signal_garden/core/`, the project includes a pure, typed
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
  definitions with strict typed structured errors and a board factory.
- **Card validator (`CardValidator`):** runs a clean tick-1 simulation against
  the supplied card board without mutating or resetting it (preserving player
  edits) and returns structured failures for missing blooms, `keep_closed`
  flowers that bloomed, `max_tiles` exceeded (counting unlocked tiles only,
  excluding locked tiles), disallowed tile types, and board/card layout
  mismatches, together with the simulation result and unlocked tile count.
- **Test-only fixture cards:** `tests/fixtures/cards/` holds schema version 1
  fixture cards for development and tests only, including integrated
  loader → board → simulation → validation tests. They are excluded from
  Windows and Android exports by the `tests/*` export filter.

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
| Headless smoke boot | `godot --headless --path . --quit-after 2` |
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

## Verification

- **Automated gate:** the combined command above passes with format and lint
  clean, 252 tests passing, and 96.4% line coverage / 91.2% branch coverage
  against the 80% / 70% gate. The presentation glue scripts
  `games/signal_garden/ui/play_scene.gd` and `board_view.gd` are excluded
  from coverage, while `games/signal_garden/ui/play_controller.gd` and the
  pure `games/signal_garden/core/` rules remain measured.
- **Headless smoke:** `godot --headless --path . --quit-after 2` boots the
  main play scene and exits 0 with no script, import, or layout warnings.
- **Exports:** both the Windows Desktop release and Android debug presets
  include runtime cards, theme, art, and translations, and exclude
  `addons/gd-tools-*`, `tests/*` (including fixtures), `art/recipes/*`, and
  `conductor/*`. Local exports produce
  `build/windows/PocketWorkshop.exe` and
  `build/android/PocketWorkshop-debug.apk`.
- **CI:** `.github/workflows/ci.yml` runs `checks` (format, lint, tests with
  coverage gate, headless import, smoke boot), `windows-export`, and
  `android-export` jobs on pull requests and pushes to `main`.
- **Manual spot-checks:** Windows visual/layout states were reviewed at
  640×360, and the Android debug APK launched and rendered on an available
  AVD emulator (host GPU). Scripted emulator touch input and physical Android
  device QA were not performed; physical-device QA remains covered by the
  workflow manual exception recorded in the track evidence.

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
- **Runtime:** fully offline. The game makes no network calls, writes no
  save/profile/settings data, and has no accounts, analytics, ads, or
  telemetry. There is no audio yet.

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
art/recipes/sg/         # gameplay px source recipes (tiles, flowers, effects)
art/recipes/ui/         # Storybook UI px source recipes (panels, buttons, tabs, icons)
assets/art/sg/          # rendered gameplay art, sheets, and metadata
assets/art/ui/          # rendered Storybook UI art
assets/                 # bundled font, OFL text, brand/palette art, and px renders
autoload/               # runtime autoloads (DisplayAdapter)
build/                  # local export outputs (ignored; create before export)
common/i18n/            # sg_strings.csv and compiled translation resource
common/ui/              # storybook_theme.tres and warm garden palette
common/core/            # shared display-preferences logic
conductor/              # project context, specs, plans, workflow, evidence
export_presets.cfg      # Windows Desktop release and Android debug presets
games/signal_garden/core/ # pure headless typed GDScript core
games/signal_garden/ui/ # play controller, board view, and play scene
games/signal_garden/data/cards/ # 4 temporary dev cards (replaced in RM-4)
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

The current preview is intentionally limited to four temporary dev cards and
a single playable screen:

- The real 20 challenge cards with final titles, goals, hints, difficulty
  curve, and postcard metadata/progression (RM-4)
- Saves and resume, settings UI, display-preference persistence, and
  in-game controls/persistence for Reduced Motion and Signal Labels (RM-5)
- Postcards collection screen and unlocking (RM-5)
- Sandbox gameplay, seeded presets, and free-play persistence (RM-6)
- The final full `px` art kit, audio/SFX/ambient kit, audio buses, and final
  garden presentation polish (RM-7)
- Workshop shell (bench registry, pause/settings page, shared shell) (RM-8)
- Cross-platform playtest QA, the `v*` tag release workflow, and GitHub
  Release artifacts for v0.1.0 (RM-8)

Development process and quality gates are described in
[conductor/workflow.md](conductor/workflow.md); product scope is in
[conductor/product.md](conductor/product.md).
