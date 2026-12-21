# Pocket Workshop

Pocket Workshop is a cozy, all-ages pixel-art anthology of open-ended
tinkering toys built in Godot 4.8. Its MVP bench is **Signal Garden**: a
tile-based logic garden where players route Water and Light channels to make
flowers bloom.

> **Status: playable Signal Garden with the 20-card progression.** The project
> boots directly into `res://games/signal_garden/ui/play_scene.tscn` with the
> shipped 20-card progression, final hints, and postcard metadata; the
> foundation boot title card is retired. Saves/settings, the Postcards
> collection UI, Sandbox gameplay, audio, and final art are not implemented
> yet; see [Not yet implemented](#not-yet-implemented).

## What exists today

- A Godot 4.8 project with a 640×360 landscape viewport, Compatibility
  renderer, nearest-neighbour integer scaling, aspect-preserving letterboxing,
  a custom Storybook Garden Theme, and initial `px` gameplay/UI art.
- A playable Signal Garden screen with a custom-drawn board, tile tray, HUD
  shell, tick-by-tick Grow playback, Seed Note hint overlay, Cards | Sandbox
  tabs, and a pure typed `SgPlayController` that owns the gameplay UI logic.
- The shipped 20-card schema-v1 progression under
  `games/signal_garden/data/cards/` with final externalized titles, goals, and
  one Seed Note hint per card, plus 20 matching postcard metadata files under
  `games/signal_garden/data/postcards/`, the pure Signal Garden core,
  card loader/validator, and the `SgPostcardDefinition` metadata loader.
- A small display-preferences core and runtime adapter: desktop starts in
  borderless fullscreen and `F11` / `Alt+Enter` toggles to a resizable
  1280×720 window on Windows; the shortcuts are safe no-ops on Android and
  headless runs.
- Bundled Pixelify Sans Regular (SIL OFL 1.1) and original `px` art: brand
  seed/sprout motif, application icon, boot splash, 20-colour warm garden
  morning palette, and the initial Signal Garden gameplay/UI art set.
- A `gd-tools` 1.0.0 harness with 266 unit, scene, and contract tests and an
  80% line / 70% branch coverage gate; the current suite passes at 96.7% lines
  and 91.7% branches.
- Windows Desktop release and Android debug export presets, verified locally;
  exports exclude development-only addons, `tests/` (including card and
  postcard fixtures), art recipes, and Conductor files.
- A GitHub Actions CI workflow (`.github/workflows/ci.yml`) with `checks`,
  `windows-export`, and `android-export` jobs on pull requests and pushes to
  `main`; CI uploads the Windows executable and Android debug APK as build
  artifacts.

### Signal Garden playable preview

The play scene at `games/signal_garden/ui/play_scene.tscn` is the project's
main scene and boots directly into the first card, First sprout
(`card_01_first_sprout`):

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
  wraps through the 20 cards; unmet targets, `keep_closed`, and `max_tiles`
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

### 20-card progression

`games/signal_garden/data/cards/` holds the shipped 20-card progression as
schema-v1 JSON files `card_01_first_sprout.json` … `card_20_grand_bloom.json`.
The play scene loads them through `SgPlayController.CARDS_DIR` and the
`discover_card_paths()` helper, which orders the zero-padded filenames
deterministically from card 1 to card 20 with zero load errors. Every card
starts unsolved and has a test-verified legal solution.

| # | Card file/id stem and title | Board | Focus / tiles | Constraints | Postcard Big Idea |
| --- | --- | --- | --- | --- | --- |
| 1 | `card_01_first_sprout` — First sprout | 4×3 | Straight; Water; place and turn one tile | — | A signal needs a clear path to reach its flower. |
| 2 | `card_02_little_turn` — Little turn | 3×2 | Elbow; Water; one corner | — | A turn can point a signal in a new direction. |
| 3 | `card_03_open_valve` — Open valve | 4×3 | Valve; open a closed valve | — | A valve holds a signal back until you open it. |
| 4 | `card_04_sunbeam_path` — Sunbeam path | 3×3 | Light channel; Straight/Elbow | — | Light travels its own path, just like water. |
| 5 | `card_05_share_the_water` — Share the water | 4×2 | Splitter; Water to two flowers | — | A splitter shares one signal between two paths. |
| 6 | `card_06_sun_and_rain` — Sun and rain | 5×2 | Water + Light into one flower | — | Some flowers need both water and light to bloom. |
| 7 | `card_07_pick_a_channel` — Pick a channel | 4×2 | Filter; pass one channel | — | A filter lets one kind of signal through. |
| 8 | `card_08_short_rest` — Short rest | 4×2 | Delay; pulse waits one tick | — | A delay gives a pulse a short rest before it moves on. |
| 9 | `card_09_overpass` — Overpass | 3×3 | Bridge; Water and Light paths cross | — | A bridge lets two paths cross without mixing. |
| 10 | `card_10_gate_and_key` — Gate and key | 4×3 | Gate; control pulse opens the way | — | A gate opens only while a pulse reaches its side. |
| 11 | `card_11_just_in_time` — Just in time | 6×4 | Delay + Gate timing | — | Timing matters: a delay can line up two pulses. |
| 12 | `card_12_quiet_companion` — Quiet companion | 5×3 | `keep_closed` flower | `keep_closed` | A gentle path can leave a sleepy flower undisturbed. |
| 13 | `card_13_sorted_stream` — Sorted stream | 5×2 | Filter + Bridge/Splitter; channels to different flowers | — | Filters sort signals so each flower gets what it needs. |
| 14 | `card_14_tidy_trail` — Tidy trail | 5×4 | Compact routing | `max_tiles` | A short path can be just as clever as a long one. |
| 15 | `card_15_color_guard` — Color guard | 5×2 | Filter protects a sleepy flower | `keep_closed` | Holding a signal back can protect a sleeping flower. |
| 16 | `card_16_round_and_round` — Round and round | 5×4 | Splitter + Delay + Bridge loop | — | A loop keeps a pulse moving round and round. |
| 17 | `card_17_double_duty` — Double duty | 5×4 | Splitter + Gate + sleepy flower | `keep_closed` | One signal can do two jobs on the way. |
| 18 | `card_18_crossed_wires` — Crossed wires | 6×5 | Bridge + Filter + Splitter; both channels crossing | — | Clean crossings keep two channels from mixing. |
| 19 | `card_19_clockwork_garden` — Clockwork garden | 6×5 | Delay + Gate + Splitter timed puzzle | `max_tiles` | Careful timing can open the way for a whole garden. |
| 20 | `card_20_grand_bloom` — Grand bloom | 7×7 | Capstone using all eight tile types | `keep_closed` | Small pieces, well arranged, can make a whole garden bloom. |

Together the set covers all eight tile types in both allowed and starting
tiles, both Water and Light channels, flowers needing Water, Light, or both,
`keep_closed` on cards 12, 15, 17, and 20, and `max_tiles` on cards 14 and 19.
Every card also has a `max_ticks` bound within 1–64.

Each card carries exactly one final, action-oriented Seed Note hint (`hint` in
the card JSON with a `text_key` such as `CARD_NN_HINT` and a valid
`SgPlayController.KNOWN_HINT_ICONS` icon). Hints are always available at no
cost, never affect completion, and pause active playback while the overlay is
open.

`games/signal_garden/data/postcards/` holds 20 matching schema-v1 postcard
metadata files (`postcard_01_first_sprout.json` …
`postcard_20_grand_bloom.json`). Each contains only `schema_version: 1`, `id`,
`title_key` (`POSTCARD_NN_TITLE`), `big_idea_key` (`POSTCARD_NN_BIG_IDEA`), and
`art_key` (a unique lowercase slug reserved for later illustration
composition). Postcard IDs map one-to-one to card `postcard_id`s, with unique
titles and Big Ideas externalized in `common/i18n/sg_strings.csv`. The pure
typed `SgPostcardDefinition` loader parses dictionary, JSON, and file input
with structured errors. Postcard collection UI, unlocking, and illustration
rendering are not implemented yet (RM-5/RM-7).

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

The initial art set is preview content and will be polished and expanded with
the full art kit in RM-7. All art uses the central warm-garden-morning palette
and is rendered nearest-neighbour; essential text is never baked into art.

### Localization and copy

All player-facing text — UI labels, status/completion copy, error/result
copy, block reasons, constraint labels, and the 20 cards' title/goal/hint copy
plus postcard title/Big Idea copy (`CARD_NN_TITLE`, `CARD_NN_GOAL`,
`CARD_NN_HINT`, `POSTCARD_NN_TITLE`, `POSTCARD_NN_BIG_IDEA`) — resolves from
Godot translation keys in `common/i18n/sg_strings.csv` compiled to
`common/i18n/sg_strings.en.translation` (the only registered translation
resource). No visible string is hardcoded in scenes, scripts, or data files.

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
- **Card schema v1 and loader (`SgCardDefinition`):** JSON card files live
  under `games/signal_garden/data/cards/` and use schema version 1 with fields
  `schema_version`, `id`, `title_key`, `goal_key`, `hint` (`text_key`, `icon`),
  `postcard_id`, `board` (`width`, `height`, `blocked`, `sources`, `flowers`,
  `initial_tiles`), `allowed_tiles`, and `bloom_targets`, plus optional
  `keep_closed`, `max_tiles`, and `max_ticks`. Coordinates are 0-based
  `{ "x", "y" }` objects; channel, direction, and tile type values are
  lower-case strings. The loader parses JSON into typed definitions with strict
  typed structured errors and a board factory.
- **Card validator (`CardValidator`):** runs a clean tick-1 simulation against
  the supplied card board without mutating or resetting it (preserving player
  edits) and returns structured failures for missing blooms, `keep_closed`
  flowers that bloomed, `max_tiles` exceeded (counting unlocked tiles only,
  excluding locked tiles), disallowed tile types, and board/card layout
  mismatches, together with the simulation result and unlocked tile count.
- **Postcard metadata schema v1 and loader (`SgPostcardDefinition`):** JSON
  postcard files under `games/signal_garden/data/postcards/` use
  `schema_version` 1 with exactly `id`, `title_key`, `big_idea_key`, and
  `art_key` (a lowercase slug matching `^[a-z0-9_]+$`). The pure typed loader
  provides `parse_dictionary`, `parse_json`, and `load_file` entry points and
  returns structured errors (`MALFORMED_JSON`, `NON_OBJECT_ROOT`, `FILE_ERROR`,
  `WRONG_SCHEMA_VERSION`, `MISSING_KEY`, `UNKNOWN_KEY`, `WRONG_TYPE`,
  `INVALID_VALUE`) without crashing; JSON integer-valued numbers are normalized
  like the card loader.
- **Test-only fixture cards and postcards:** `tests/fixtures/cards/` and
  `tests/fixtures/postcards/` hold schema version 1 fixtures for development
  and tests only, including integrated loader → board → simulation → validation
  tests and one postcard fixture per loader error class. They are excluded
  from Windows and Android exports by the `tests/*` export filter.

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
  clean, 266 tests passing, and 96.7% line coverage / 91.7% branch coverage
  against the 80% / 70% gate. `tests/test_sg_cards.gd` is the content contract
  suite for the 20-card inventory/order, schema, progression coverage,
  legal-edit solvability, copy rules, and postcard links, while
  `tests/test_sg_postcard_definition.gd` covers the postcard loader and its
  fixtures. The presentation glue scripts `games/signal_garden/ui/play_scene.gd`
  and `board_view.gd` are excluded from coverage, while
  `games/signal_garden/ui/play_controller.gd` and the pure
  `games/signal_garden/core/` rules remain measured.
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
games/signal_garden/core/ # pure headless GDScript core, card + postcard loaders
games/signal_garden/ui/ # play controller, board view, and play scene
games/signal_garden/data/cards/ # 20 schema-v1 card definitions
games/signal_garden/data/postcards/ # 20 schema-v1 postcard metadata files
gd-tools.toml           # gd-tools test, coverage, lint, and format config
gdformatrc, gdlintrc    # formatter and linter configuration
project.godot           # Godot 4.8 project settings and main scene
tests/                  # gd-tools native test suites
tests/fixtures/cards/   # test-only card fixtures (excluded from exports)
tests/fixtures/postcards/ # test-only postcard loader fixtures (excluded from exports)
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

The current build ships the 20-card progression, its final hints, and
postcard metadata, but remains limited to a single playable screen. Remaining
roadmap work (RM-5 through RM-8):

- Versioned profile save and resume, settings UI, display-preference
  persistence, and in-game controls/persistence for Reduced Motion and Signal
  Labels (RM-5)
- Postcards collection screen, unlocking, and illustration rendering for the
  reserved `art_key` motifs (RM-5/RM-7)
- Seeded free-play Sandbox with presets and persistence (RM-6)
- The final full `px` art kit, synthesized audio/SFX/ambient kit, audio buses,
  and final garden presentation polish (RM-7)
- Workshop shell (bench registry, pause/settings page, shared shell) (RM-8)
- Cross-platform QA, playtest fixes, the `v*` tag release workflow, and GitHub
  Release artifacts for v0.1.0 (RM-8)

Development process and quality gates are described in
[conductor/workflow.md](conductor/workflow.md); product scope is in
[conductor/product.md](conductor/product.md).
