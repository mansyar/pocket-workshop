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
- Static, custom-drawn Storybook-garden foundation boot title card showing
  `Pocket Workshop`, `Signal Garden`, and a small "Foundation preview" note,
  with no stock Godot controls and all player-facing strings externalized
  through Godot translation keys.
- Bundled Pixelify Sans Regular font under the SIL Open Font License 1.1 with
  its license text and credits entry.
- Original `px` art: seed/sprout boot motif, placeholder application icon,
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
  board mutation). This is headless only: there is still no playable board,
  UI, save system, or real cards.
- Card schema v1 JSON loader with strict typed structured errors, typed card
  definitions, and a board factory, plus schema v1 test-only fixture cards
  under `tests/fixtures/cards/` (excluded from exports; no real cards yet).
- Card validator with structured failures (bloom targets, `keep_closed`,
  `max_tiles` over unlocked tiles only, allowed tile types, and board/card
  layout match), simulation result and unlocked tile count, and integrated
  loader → board → simulation → validation tests.
- `gd-tools` 1.0.0 harness (native test runner, coverage, lint, format) with
  152 tests and an 80% line / 70% branch coverage gate; the current suite
  passes at 98.7% lines and 96.8% branches.
- Windows Desktop release and Android debug export presets and locally
  verified builds: `build/windows/PocketWorkshop.exe` and
  `build/android/PocketWorkshop-debug.apk`, with Android application ID
  `com.mansyar.pocketworkshop`, Android 10+ (API 29), `arm64-v8a`, landscape,
  and immersive mode. Both presets exclude development-only addons, tests, art
  recipes, and Conductor files from shipped builds.
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) with `checks`,
  `windows-export`, and `android-export` jobs on pull requests and pushes to
  `main`, uploading the Windows release executable and Android debug APK as
  workflow artifacts.
- Repository documentation and licensing: `README.md`, `CHANGELOG.md`,
  `CREDITS.md`, MIT `LICENSE`, CC BY 4.0 `LICENSE-ASSETS`, `.gitignore` rules
  for `.conductor/`, `.godot/`, `build/`, and `.gd-tools/`, and `.gitattributes`
  LF rules for GDScript and rc files.

### Fixed

- Unreadable card files are now reported as structured `FILE_ERROR` instead of
  `MALFORMED_JSON`, and JSON number normalization behavior is documented and
  covered by direct `parse_json` tests.
- Trace event ordering now compares fields directly instead of through a
  delimited string sort key, preserving deterministic ordering without
  delimiter or prefix edge cases.
- Validator documentation now clarifies that validation runs a clean tick-1
  simulation against the supplied board without resetting or mutating it, and
  the planned `games/signal_garden/data/` directory is marked as future RM-4
  work. Delay-aligned Gate opening and Filter pass immutability are covered by
  tests.

[Unreleased]: https://github.com/mansyar/pocket-workshop/commits/main
