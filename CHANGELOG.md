# Changelog

All notable changes to Pocket Workshop are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
No versioned release has been tagged yet; the first release flow is planned
for a later track.

## [Unreleased]

### Added

- Godot 4.8 project scaffold with a 640×360 landscape viewport, Compatibility
  renderer, nearest-neighbour integer-friendly scaling, aspect-preserving
  letterboxing, borderless fullscreen desktop default
  (`WINDOW_MODE_FULLSCREEN`), and a resizable 1280×720 windowed fallback.
- `F11` and `Alt+Enter` fullscreen/windowed toggle on Windows through a typed
  display-preferences core and runtime adapter; both shortcuts are safe no-ops
  on Android and headless runs. `Alt+F11` and other modified chords are ignored.
  Preference persistence is not implemented yet.
- Bundled Pixelify Sans Regular font under the SIL Open Font License 1.1 with
  its license text and credits entry.
- Original `px` art: seed/sprout brand motif, placeholder application icon,
  boot splash, and 20-colour warm garden morning palette, committed as source
  recipes with rendered PNGs.
- Headless Signal Garden simulation core under `games/signal_garden/core/`:
  typed model and rotation-aware tile geometry (Water/Light channels, N/E/S/W
  directions, all eight tile types, 0–3 clockwise rotations, 1–12 rectangular
  boards with default 7×7), editable `BoardState` (blocked cells, fixed
  sources/flowers, locked and editable tiles, allowed tile types, valve/filter
  state, edit operations, reset/copy, unlocked tile count), and deterministic
  pure tick simulation (one pulse per source side on tick 1, one-tick-per-edge
  propagation, flower accumulation/bloom, all eight tile rules, structured
  block reasons and trace, `max_ticks` default 64, quiescent early stop, no
  board mutation). The core remains scene-independent; the playable screen is
  wired on top of it.
- Card schema v1 JSON loader with strict typed structured errors, typed card
  definitions, and a board factory, plus schema v1 test-only fixture cards
  under `tests/fixtures/cards/` (excluded from exports; the shipped 20-card
  progression lives under `games/signal_garden/data/cards/`).
- Card validator with structured failures (bloom targets, `keep_closed`,
  `max_tiles` over unlocked tiles only, allowed tile types, and board/card
  layout match), simulation result and unlocked tile count, and integrated
  loader → board → simulation → validation tests.
- Pure typed `SgPlayController` under `games/signal_garden/ui/` (no scene-tree
  dependency) owning card discovery and loading from
  `games/signal_garden/data/cards/` through `CARDS_DIR` and
  `discover_card_paths()` (20 shipped cards in order) with a custom load-error
  state and recovery path, card/tab navigation, tray/board selection, tile
  placement/rotation/removal and valve/filter configuration, bounded
  undo/reset, Grow validation and single-trace tick-by-tick playback with
  pause/resume/replay, gentle validation/completion copy, Seed Note hints,
  in-memory Reduced Motion and Signal Labels flags, and `Space`/`Ctrl+Z`/`H`
  shortcut dispatch.
- Shipped the 20-card Signal Garden progression under
  `games/signal_garden/data/cards/` (`card_01_first_sprout` …
  `card_20_grand_bloom`), loaded in deterministic zero-padded filename order.
  The set covers all eight tile types in allowed and starting tiles, both
  Water and Light channels, flowers needing Water, Light, or both,
  `keep_closed` on cards 12, 15, 17, and 20, and `max_tiles` on cards 14 and
  19; every card starts unsolved and has a test-verified legal solution.
- Twenty schema-v1 postcard metadata files under
  `games/signal_garden/data/postcards/` (`postcard_01_first_sprout` …
  `postcard_20_grand_bloom`) linked one-to-one with card `postcard_id`s, with
  unique titles and Big Ideas and unique lowercase `art_key` slugs reserved
  for later illustration composition.
- Pure typed `SgPostcardDefinition` postcard metadata loader under
  `games/signal_garden/core/` with `parse_dictionary`, `parse_json`, and
  `load_file` entry points and strict structured errors for malformed JSON,
  non-object roots, file errors, wrong schema version, missing/unknown keys,
  wrong types, and invalid or empty values; covered by unit tests and
  `tests/fixtures/postcards/` fixtures.
- Content contract suite `tests/test_sg_cards.gd` covering 20-card
  inventory/order, schema and board creation, progression and tile coverage,
  legal-edit solvability, copy rules and translations, and postcard
  one-to-one links.
- Externalized Signal Garden copy in `common/i18n/sg_strings.csv` and the
  compiled `sg_strings.en.translation` resource, registered as the project's
  translation; all player-facing labels, status/completion/error/block copy,
  constraint labels, 20 cards' final title/goal/hint copy, and 20 postcards'
  title/Big Idea copy resolve from translation keys (`CARD_NN_TITLE`,
  `CARD_NN_GOAL`, `CARD_NN_HINT`, `POSTCARD_NN_TITLE`,
  `POSTCARD_NN_BIG_IDEA`). Each card has one final action-oriented Seed Note
  hint with a valid `KNOWN_HINT_ICONS` icon, available at no cost and never
  affecting completion.
- Custom Storybook Garden `Theme` at `common/ui/storybook_theme.tres`
  styling every Control used in play (panels, tray, Seed Note, header,
  completion, error, Sandbox frames, primary/secondary/Grow buttons, tabs,
  slots, and labels) with default/hover/pressed/focus/disabled states,
  Pixelify Sans typography, 9-slice textures, and palette-based colors.
- Initial `px` gameplay and UI art as recipes under `art/recipes/{sg,ui}/` and
  rendered PNGs/sheets under `assets/art/{sg,ui}/`: all eight tile types and
  Valve/Filter/Gate state variants, locked marker, blocked cell, Water/Light
  sources, Water/Light pulses, blocked puff, bloom glow, reworked layered
  flower cues (base stem, required channel badge, accumulated progress pips,
  bloomed flower, and bloom flourish), storybook panels/frames, button/tab/
  slot states, and the icon set (Water, Light, Grow, Undo, Reset, Rotate,
  Remove, Hint, lock, previous/next, Cards, Sandbox). This art set is
  temporary RM-3 preview content to be expanded and polished in RM-7.
- Playable Signal Garden screen (`games/signal_garden/ui/play_scene.tscn` and
  `play_scene.gd`) with custom `board_view.gd` rendering: board/HUD shell,
  card header with goal/constraints/progress/prev-next, tile tray, contextual
  Turn/Remove/valve/Filter controls, Undo/Reset, Grow playback visuals with
  emissions/blocks/receptions/blooms, inline completion and Next card
  wrapping, Seed Note overlay, custom error overlay, Cards | Sandbox tabs
  with a designed future-track Sandbox page and return control, visible
  keyboard focus, keyboard accelerators, ≥44×44 discrete hit targets, board
  cell snap, and in-memory Reduced Motion/Signal Labels presentation hooks.
- `gd-tools` 1.0.0 harness (native test runner, coverage, lint, format) with
  266 tests (including controller, card content contract, postcard loader,
  art/theme contract, board-view, play-scene, brand, and export-preset suites)
  and an 80% line / 70% branch coverage gate; the current suite passes at 96.7%
  lines and 91.7% branches. Presentation glue
  `play_scene.gd`/`board_view.gd` is excluded from coverage while
  `play_controller.gd` and core rules remain measured.
- Windows Desktop release and Android debug export presets and locally
  verified builds: `build/windows/PocketWorkshop.exe` and
  `build/android/PocketWorkshop-debug.apk`, with Android application ID
  `com.mansyar.pocketworkshop`, Android 10+ (API 29), `arm64-v8a`, landscape,
  and immersive mode. Both presets include runtime cards, theme, art, and
  translations and exclude development-only addons, tests (including
  fixtures), art recipes, and Conductor files from shipped builds.
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) with `checks`,
  `windows-export`, and `android-export` jobs on pull requests and pushes to
  `main`, uploading the Windows release executable and Android debug APK as
  workflow artifacts.
- Repository documentation and licensing: `README.md`, `CHANGELOG.md`,
  `CREDITS.md`, MIT `LICENSE`, CC BY 4.0 `LICENSE-ASSETS`, `.gitignore` rules
  for `.conductor/`, `.godot/`, `build/`, and `.gd-tools/`, and `.gitattributes`
  LF rules for GDScript and rc files.

### Changed

- The main scene now boots directly into
  `res://games/signal_garden/ui/play_scene.tscn`. The temporary foundation
  boot title card scene/script, boot-only translation strings, and the
  obsolete boot presentation test were retired; reusable brand assets
  (seed/sprout motif, app icon, boot splash, palette, font) remain.
- Android and Windows export presets now ship the runtime Signal Garden
  cards, theme, art, and translation resources while continuing to exclude
  development-only paths.
- The temporary four-card `dev_*` preview set, its `CARD_DEV_*` translation
  strings, the `DEV_CARDS_DIR` / `discover_dev_card_paths()` naming, and
  `tests/test_sg_dev_cards.gd` were retired; `SgPlayController` now discovers
  and loads the 20 shipped cards through `CARDS_DIR` and `discover_card_paths()`
  with zero load errors.

### Fixed

- Unreadable card files are now reported as structured `FILE_ERROR` instead of
  `MALFORMED_JSON`, and JSON number normalization behavior is documented and
  covered by direct `parse_json` tests.
- Trace event ordering now compares fields directly instead of through a
  delimited string sort key, preserving deterministic ordering without
  delimiter or prefix edge cases.
- Validator documentation now clarifies that validation runs a clean tick-1
  simulation against the supplied board without resetting or mutating it.
  Delay-aligned Gate opening and Filter pass immutability are covered by
  tests.
- Play-scene layout warning and quadrant offset fixed by removing the
  conflicting explicit root size, so the 640×360 screen renders centered.
- Button icon tinting fixed so authored full-colour icons keep their palette
  colours, with a distinct faded alpha when disabled.
- Action-row overflow/truncation and completion-note clipping fixed with
  compact button chrome, text-only Undo, adjusted spacing, and a wider
  completion note; all ActionRow controls stay inside the safe rect at
  ≥44×44 targets.
- Error overlay is now modal (no click-through), and zero-valid-card states
  show the dedicated gentle "no cards" copy instead of the fallback-card
  message.
- Tab icons are now always semantic Cards/Sandbox icons, with the active tab
  marked by raised art, a gold marker bar, and a sprout corner shape rather
  than colour alone.
- Signal Labels cue badges were enlarged to 16px text/icons with collision-
  avoiding placement clamped inside the board, with bounds and non-overlap
  tests.
- Review fixes for the playable preview: the modal error overlay now blocks
  keyboard shortcuts and stale playback timer callbacks; keyboard focus
  neighbors are scoped to the visible active layer; Gate active visuals reset
  each tick and are no longer overwritten by same-tick signal arrivals;
  completed flowers settle to the persistent bloomed sprite instead of a
  sprout frame; the redundant `BoardBackdrop` node was removed; and the
  contextual Valve/Filter control moved to `StatusRow`, giving `ActionRow` about
  36% horizontal slack and restoring comfortable `GrowButton` right padding.

[Unreleased]: https://github.com/mansyar/pocket-workshop/commits/main
