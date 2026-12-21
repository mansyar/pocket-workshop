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
- `gd-tools` 1.0.0 harness (native test runner, coverage, lint, format) with
  37 tests and an 80% line / 70% branch coverage gate.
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

[Unreleased]: https://github.com/mansyar/pocket-workshop/commits/main
