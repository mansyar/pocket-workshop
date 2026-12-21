# Technology Stack

## Summary
Pocket Workshop is a small, dependency-light Godot 4.8 project using typed GDScript, pixel-art assets authored through the `px` MCP pipeline, original/CC0 audio, JSON data files, `gd-tools` for testing/linting/coverage, and GitHub Actions for PR verification.

## Languages & Runtimes
- **Language:** GDScript only, typed where practical.
- **Engine:** Godot `4.8.stable.official` standard build (local version string `4.8.stable.official.6b1d9928d`; C#/.NET is not used). **2026-12-21:** the project is GDScript-only, so the earlier `.mono` 4.8 install was retired for the standard build; no .NET runtime is required.
- **Renderer:** Compatibility renderer for broad Android support and simple 2D pixel rendering.
- **Targets:** Windows x86_64 desktop; Android 10+ (API 29), arm64-v8a, landscape phones and tablets.
- **No .NET runtime, Node.js, or native extensions** in the project.

## Engine & Project Settings
- **Resolution:** 640×360 base viewport, landscape 16:9, nearest-neighbor texture filtering, integer-friendly scaling, safe-area margins on Android.
- **Desktop presentation:** start in **borderless fullscreen** at the monitor's native resolution (`WINDOW_MODE_FULLSCREEN`, project setting `display/window/size/mode=3`). This is non-exclusive fullscreen: no border, alt-tab friendly, no display-mode switch.
- **Scaling:** preserve the 16:9 640×360 playfield with nearest-neighbor scaling; letterbox on non-16:9 displays instead of stretching. Integer scale where the display allows it.
- **Windowed toggle:** `F11` / `Alt+Enter` switches between borderless fullscreen and a resizable **1280×720** window; since RM-5 (2026-12-22) the chosen mode is persisted in the local profile (`settings.display.mode`) and applied on Windows startup, while headless/Android are safe no-ops.
- **Input:** mouse and keyboard on Windows; touch on Android; no gamepad requirement for the MVP.
- **Android export:** immersive landscape orientation, API 29 minimum, arm64-v8a, debug APK for MVP verification; release signing is a human-only local step. **2026-12-21:** the prebuilt Godot 4.8 Android template pins minSdk 24, so the Android preset uses Godot's Gradle build (`gradle_build/use_gradle_build=true`, `gradle_build/min_sdk="29"`, Gradle output under `res://build/android`).
- **Pin:** Godot `4.8-stable` for the MVP; no engine upgrades during tracks.

## Libraries, Addons & Tooling
- **Runtime dependencies:** none beyond Godot and first-party project code.
- **Test/coverage/lint/format:** `gd-tools` CLI `1.0.0` with its native test/coverage addon; `gdtoolkit` `4.8.0` (`gdlint`, `gdformat`) underneath.
- **Art:** `px` MCP tools exposed to the agent host. Recipes are committed; no `px` CLI is required.
- **Audio:** jsfxr/Bfxr for original synthesized SFX; Audacity for trimming/normalizing; optional CC0 or generated ambient loop.
- **Version control / GitHub:** Git, GitHub CLI `2.103.0`, GitHub Actions.
- **No GUT, GdUnit4, or other third-party Godot test/e2e addons.**

## Art & Audio Pipeline
- **Source of truth for art:** `px` recipes under `art/recipes/`; rendered PNGs/spritesheets under `assets/art/`.
- **Visual baseline:** 32×32 tiles, 640×360 composition, 16–24 color cozy palette, nearest-neighbor.
- **UI/HUD construction:** custom Godot `Theme` plus `px`-authored 9-slice panels, icons, and controls; open-licensed pixel font recorded in `CREDITS.md`. **No stock Godot controls or default theme in playable builds.** UI/HUD must feel like part of the garden world, not generic placeholder chrome.
- **Audio storage:** 16-bit mono WAV for short SFX; OGG Vorbis for ambient; separate SFX and Ambient buses. **2026-12-22 (RM-5):** `default_bus_layout.tres` provides Master/SFX/Ambient buses and `AudioDirector` applies profile volume/mute immediately, while actual audio files and cue playback/ambience remain deferred to RM-7.
- **Attribution:** `CREDITS.md` maintained from day one for every third-party asset and tool.

## Data & Schemas
- **Card and postcard definitions:** readable JSON under `games/signal_garden/data/cards/` (20 shipped cards) and `games/signal_garden/data/postcards/` (20 schema-v1 postcard metadata files authored in RM-4, 2026-12-22), validated by schema/consistency tests and the `SgCardDefinition` / `SgPostcardDefinition` loaders.
  - _2026-12-22 (RM-4):_ `data/postcards/` is now populated with 20 postcard metadata files linked one-to-one with the shipped cards; the earlier "when added in RM-4/RM-5" plan note is superseded.
- **Tile and simulation rules:** typed GDScript modules under `games/signal_garden/core/`.
- **Profile save:** versioned JSON at `user://profile.json`, with `schema_version`, profile/settings, and a namespaced `games.signal_garden` section; atomic writes and migration helpers. **2026-12-22 (RM-5):** implemented by pure `ProfileSchema` / `SgProfileState` helpers and the `ProfileStore` autoload (`settings`, completed cards, unlocked postcards, last active card/mode, reserved empty `sandbox`; deterministic sorted-key JSON, temp+rename writes, `.bak` backup on unreadable/future files). Mid-card board layouts and simulation ticks are not saved. **2026-12-22 (RM-6):** the `games.signal_garden.sandbox` section now persists one active seeded Sandbox garden as `{"seed": "<preset-id>", "tiles": [...]}` normalized by pure `SgSandboxState` / `SgSandboxPresets` helpers and autosaved through `ProfileStore`; legacy or invalid sandbox data falls back to the empty Blank layout, and profile `schema_version` remains 1.
- **Art metadata:** px-rendered `.sheet.meta.json` files kept beside exported spritesheets where useful.

## Repository Layout
```
project.godot
autoload/                     # runtime autoloads: ProfileStore, DisplayAdapter, AudioDirector (scene routing future)
common/                       # shared UI theme, helpers, tests
games/signal_garden/
  core/                       # simulation, tile rules, card validators, postcard loader, Signal Garden profile state, Sandbox presets and layout schema
  ui/                         # scenes, HUD, visual feedback, Garden Shed settings page, Postcards scrapbook and composed illustrations
  data/cards/                 # JSON card definitions
  data/postcards/             # JSON postcard metadata
art/recipes/                  # px source recipes
assets/art/                   # imported PNGs / spritesheets
assets/audio/                 # SFX and ambient files
tests/                        # gd-tools native test suites
.github/workflows/            # CI
conductor/                    # project context and standards
build/                        # local export artifacts (ignored)
```

## Verification, Testing & Coverage
- **Fast local loop:** `gd-tools test --changed`, `gd-tools format`, `gd-tools lint`.
- **Full verification gate:**
  1. `gd-tools check --skip-test` — format check + lint
  2. `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` — native tests + coverage gate
  3. `godot --headless --path . --import` — headless import/load check (plus `godot --headless --path . --quit-after 2` smoke boot when the main scene/boot path changes)
  4. Manual visual check on Windows and Android for layout, touch targets, UI/HUD quality, and audio
- **Coverage scope:** 80% line / 70% branch on core logic — signal simulation, tile rules, card validation, and save serialization. UI and scene glue are excluded via `gd-tools.toml` `coverage.exclude`.
- **Art checks:** `px_validate` on changed recipes; `px_render` review; `px_inspect`/`px_histogram` where useful. UI/HUD is checked against the custom-theme rule before a phase is accepted.
- **Retry policy:** one automatic retry for an environment/flake failure, then diagnose.

## CI, Hosting & Deployment
- **Repo:** public GitHub repo `mansyar/pocket-workshop` (`https://github.com/mansyar/pocket-workshop`).
- **PR flow:** feature/track branch → PR to `main`; required CI check; no direct pushes to `main`; `main` protected after the first push and first CI run.
- **CI:** `.github/workflows/ci.yml` on `pull_request` and `push` to `main`, with three independent jobs pinned to Python 3.13, `gd-tools-cli==1.0.0`, `gdtoolkit==4.8.0`, Godot `4.8-stable` / templates `4.8.stable`, and Temurin Java 21: `checks` on `ubuntu-latest` (`gd-tools doctor --fix`, format check, lint, coverage-gated tests, headless import and smoke); `windows-export` on `windows-latest` (Windows release export, artifact `pocket-workshop-windows-x86_64`); `android-export` on `ubuntu-latest` (Android SDK packages `platform-tools`, `platforms;android-36`, `build-tools;36.1.0`, `ndk;29.0.14206865`, `cmake;3.22.1`, generated debug keystore and `editor_settings-4.8.tres`, Gradle debug APK, artifact `pocket-workshop-android-debug`). **2026-12-21:** workflow implemented and validated locally; first hosted run is on the foundation PR.
- **Builds:** Windows release and Android debug APK are built both in GitHub Actions and locally; release Android signing stays local/human-only. **2026-12-21:** both export presets exclude development-only paths (`addons/gd-tools-*`, `tests/*`, `art/recipes/*`, `conductor/*`); package inspection confirms shipped builds contain only runtime assets.
- **Hosting:** no runtime server, database, or external service. Distribution artifacts are CI/local build files for now.
- **Secrets:** only standard `GITHUB_TOKEN` in CI; no runtime secrets.

## Local Development Environment
- **Host:** Windows, native (no containers).
- **Godot:** standard (non-.NET) `4.8.stable.official.6b1d9928d` at `C:\Godot\godot.exe` and `C:\Godot\godot_console.exe`; standard templates installed under `%APPDATA%\Godot\export_templates\4.8.stable`; `GODOT_BIN` set. Earlier installs backed up at `C:\Godot\backup-4.7.2.stable.mono` and `C:\Godot\backup-4.8.stable.mono`. **2026-12-21:** retired the 4.8 `.mono` build for standard 4.8 because the project is GDScript-only and the `.mono` editor required an external .NET 10 runtime on this host; no `DOTNET_ROOT` override is needed.
- **Android:** Android SDK at `C:\Users\Ansyar\AppData\Local\Android\Sdk` (platform 36, build-tools 36.1.0, NDK 29.0.14206865, CMake 3.22.1), JDK 21 at `JAVA_HOME`, debug keystore configured in Godot editor settings (`%APPDATA%\Godot\keystores\debug.keystore`). The Android export uses Godot's Gradle build (`res://build/android`) with minSdk 29; CI provisions the same packages plus JDK 21.
- **Python:** 3.13.5 with `gd-tools 1.0.0` and `gdtoolkit 4.8.0`.
- **Art:** `px` MCP tools available in the agent host.
- **Notable local detail:** `adb` is not on PATH; use the SDK's `platform-tools` path or add it to PATH for device testing.

## Licensing, Compliance & Cost
- **Source code:** MIT — `LICENSE`.
- **Original art/audio:** CC BY 4.0 — `LICENSE-ASSETS`.
- **Third-party assets/tools:** CC0/OFL/other licenses recorded in `CREDITS.md`; no unlicensed assets.
- **Cost:** $0 required spend; public GitHub repo and free GitHub Actions minutes.
- **Team skills:** solo developer; GDScript and Godot 2D focus; no dedicated artist.
- **Privacy:** fully offline at runtime; no data collection; no ads/analytics/accounts.

## Rejected Alternatives
- **Godot 4.7.2:** superseded by the installed 4.8 stable.
- **C#/.NET:** unnecessary for a small 2D game; adds export and iteration overhead.
- **GUT/GdUnit4/custom test harness:** replaced by the `gd-tools` native test and coverage workflow.
- **Godot Resources / ConfigFile for cards:** JSON chosen for readability, diffability, and headless validation.
- **Web or desktop-only focus:** both Windows and Android are required MVP targets.
- **Backend, accounts, analytics, ad SDKs:** unnecessary and conflict with the offline, all-ages scope.
- **Aseprite/LibreSprite/paid asset packs as primary pipeline:** `px` MCP is the primary art tool; CC0 fallback only with attribution.
- **Stock Godot UI:** conflicts with the requirement that the UI/HUD feel like part of the game.

## Upgrade & Maintenance Policy
- Pin Godot **4.8 stable** for the entire MVP. No engine upgrades mid-track; review upgrades only after MVP sign-off.
- Pin `gd-tools 1.0.0` and `gdtoolkit 4.8.0` in development/CI setup.
- Treat `px` recipes and JSON data schemas as versioned source artifacts.

## Open Questions & Assumptions
- **No unresolved stack questions.**
- Assumptions: CI verification runs on GitHub-hosted Ubuntu and Windows runners; UI look-and-feel metaphors and pixel font choice are settled in `product-guidelines.md`. **2026-12-21:** the foundation track implemented `gd-tools` initialization and export presets, and `.github/workflows/ci.yml` now contains the `checks`, `windows-export`, and `android-export` jobs; no stack assumptions remain open.
