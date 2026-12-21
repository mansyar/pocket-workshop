# Phase 2 Verification — Boot Presentation, Original Pixel Art, and Display Shortcuts

- **Track:** 20261221-bootstrap-godot-foundation
- **Phase:** 2
- **Date:** 2026-12-21
- **Branch:** chore/20261221-bootstrap-godot-foundation
- **Base commit:** 2e90a021eea2de2f9840b238cf227be3c8ca45e7
- **Head commit:** 4ccad2b220f918b86d14684582576a7c2d332305 (code head; this evidence report is committed immediately after)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| font license verification | Fetch `ofl/pixelifysans/OFL.txt`, `METADATA.pb`, `fonts/ttf/PixelifySans-Regular.ttf` from `google/fonts` and `googlefonts/Pixelify-Sans` commit `39df74a` | n/a (fetch ok) | Metadata declares `OFL`, designer Stefie Justprince; bundled `assets/fonts/OFL.txt` is byte-identical to Google Fonts `OFL.txt`; font name table declares SIL OFL 1.1 |
| pixel-art validation | `tools.px.px_validate` on `warm_garden_morning`, `seed_sprout_motif`, `app_icon`, `boot_splash` | 0 (tool `ok: true`) | All four recipes valid with 0 error findings; only non-blocking info findings plus two `LOW_CONTRAST` warnings (palette swatch 14/52 edge px, splash 10/796 edge px) |
| pixel-art render | `tools.px.px_render` on the four recipes | 0 (tool ok) | `seed_sprout_motif.png` 64×64 (770 B), `app_icon.png` 64×64 (737 B), `boot_splash.png` 256×144 (1836 B), `warm_garden_morning.png` 20×8 (160 B) |
| static (format + lint) | `gd-tools check --skip-test` | 0 | Format passed, lint passed, 7 files checked, test stage skipped as requested |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 29/29 tests passed (12 core + 9 shortcut + 8 boot presentation); 100.0% lines / 100.0% branches on `common/core/display_preferences.gd` (thresholds 80 / 70) |
| typecheck / import | `cmd /d /c "godot --headless --path . --import"` | 0 | Project imported, resources and global classes refreshed, no parse or loader errors |
| smoke | `cmd /d /c "godot --headless --path . --quit-after 2"` | 0 | Main storybook scene and `DisplayAdapter` autoload boot headlessly and quit cleanly (log contains only the Godot 4.8 banner) |
| phase gate (combined) | `cmd /d /c "gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2"` | 0 | All four layers passed in sequence; log saved in `.conductor/evidence/phase-2/phase-2-gate.log` |
| fresh-cache unit run | Moved `.godot/` aside, ran `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, restored `.godot/` | 0 | 29/29 tests passed with a regenerated class cache; 100.0% lines / 100.0% branches |
| Windows runtime interaction capture | `python capture_phase2.py` driving real `godot --path .` window with Win32 focus, key injection and screenshots | 0 | F11 and Alt+Enter each toggled fullscreen↔windowed; Godot stdout clean (see `interaction_log.json`) |
| visual QA | Inspected real screenshot crops and zoomed art previews | 0 | Card is fully custom-drawn with Pixelify Sans, seed/sprout motif, warm palette and no stock Godot controls or branding; titlebar icon is the project seed/sprout icon |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | Boot preview renders a custom-drawn storybook-garden title card at 640×360 with the seed/sprout motif, `Pocket Workshop` title, `Signal Garden` subtitle, and a `Foundation preview` note; Pixelify Sans, text ≥16 px, AA contrast, no stock Controls/buttons, and all strings externalized. | `common/ui/foundation_boot.gd` (Node2D `_draw()` only, design size 640×360, title 44 px, subtitle 24 px, note 16 px, pixel-rasterized panel/medallion/leaves/sun/clouds/hills), `common/ui/warm_garden_palette.gd` (20-color warm garden palette), `common/ui/storybook_theme.tres` (Pixelify Sans default font, 16 px), `common/i18n/boot_strings.csv` → `boot_strings.en.translation` with keys `BOOT_TITLE`, `BOOT_SUBTITLE`, `BOOT_NOTE` consumed via `tr()`. Contrast ratios measured: ink `#2b2119` on cream-light `#f9efd7` = 13.76:1; leaf-deep `#2f5b3d` on cream-light = 6.84:1; bark `#4a3324` on cream `#f0dfbb` = 8.93:1. `tests/test_boot_presentation.gd` (8 tests) checks palette/recipe consistency, rendered assets, translation messages, script keys/sizes/design size, theme wiring, OFL/CREDITS, and project settings. Real captures: `.conductor/evidence/phase-2/preview_03_fullscreen_after_f11_again.png` (clean fullscreen card), `boot_card_640x360.png` and `boot_card_windowed_1280x720.png` (windowed client crop). | verified |
| AC-4 | Display shortcuts: on Windows, F11 and Alt+Enter each toggle borderless fullscreen ↔ resizable 1280×720 window; safe no-op on Android and headless; unit tests cover shortcut mapping and platform/headless guards; no persistence. | `autoload/display_adapter.gd`: `TOGGLE_KEY = KEY_F11`, `TOGGLE_ALT_KEYS = [KEY_ENTER, KEY_KP_ENTER]`, `is_toggle_shortcut`, `shortcut_requests_toggle`, `_unhandled_input` → `toggle()` and `set_input_as_handled()`; pure mode/guard logic remains in `common/core/display_preferences.gd` (unchanged from Phase 1). `tests/test_display_shortcuts.gd` (9 tests) covers F11, Alt+Enter, keypad Enter, release/echo rejection, Enter without Alt and unrelated keys, extra-modifier blocking, physical keycode, non-key events, Windows/Android/headless guards, and constants. Real Windows capture `interaction_log.json` + screenshots 01–05: initial fullscreen rect logical `[0,0,1707,961]`, `resizable=false`; F11 → windowed rect `[427,216,1295,733]`, client `853×480` logical = `1280×720` physical at 150% DPI, `resizable=true`, maximize box enabled; F11 again → fullscreen; Alt+Enter → windowed; Alt+Enter again → fullscreen. | verified for desktop scope; Android runtime boot/no-op deferred to Phase 5 export (pure guard unit-tested for Android/headless) |
| AC-5 | Verified Pixelify Sans (SIL OFL), bundled font + license + credits; original px recipes/outputs (motif, placeholder app icon, boot splash, warm 16–24 color palette), with engine-default icon/splash replaced and provenance recorded. | `assets/fonts/PixelifySans-Regular.ttf` (from upstream `googlefonts/Pixelify-Sans` commit `39df74a80df8157546034b878e8be1eb565ced`, 93,780 B, SHA-256 `5436D485D1713AFA376E1744911CBBCC0849EAE1EB55EC9BC34C0753993FFEF9`), `assets/fonts/OFL.txt` (matches Google Fonts), `CREDITS.md` (font source/license/SHA-256 plus provenance for all four recipes, no third-party art). `art/recipes/warm_garden_morning.px.json` (20 colors), `art/recipes/boot/seed_sprout_motif.px.json` (64×64, 1871 px, bounds x4 y5 w56 h59), `art/recipes/brand/app_icon.px.json` (64×64, 4056 px, zero warnings), `art/recipes/brand/boot_splash.px.json` (256×144, 36864 px). `project.godot` sets `config/icon=res://assets/art/brand/app_icon.png`, `boot_splash/bg_color=#F9EFD7`, `boot_splash/image=res://assets/art/brand/boot_splash.png`, `boot_splash/fullsize=true`, `boot_splash/use_filter=false`, GUI theme and translation list. Titlebar icon zoom `qa_titlebar_icon_zoom.png` shows the project icon instead of the Godot logo. | verified |

## Evidence Paths

- `conductor/tracks/20261221-bootstrap-godot-foundation/verification/phase-2.md` (this report)
- `.conductor/evidence/phase-2/phase-2-gate.log` (combined phase gate output, ignored)
- `.conductor/evidence/phase-2/import.log` (standalone Godot import output, ignored)
- `.conductor/evidence/phase-2/smoke.log` (standalone headless smoke output, ignored)
- `.conductor/evidence/phase-2/interaction_log.json` (Win32 window state and key-step log for F11 and Alt+Enter, ignored)
- `.conductor/evidence/phase-2/godot_run.log` (Godot stdout/stderr from the captured runtime session, ignored)
- `.conductor/evidence/phase-2/01_boot_fullscreen.png` (raw 2560×1440 initial fullscreen desktop capture; OS taskbar overlays bottom of screen)
- `.conductor/evidence/phase-2/02_windowed_after_f11.png` (raw 2560×1440 desktop after F11 → windowed)
- `.conductor/evidence/phase-2/03_fullscreen_after_f11_again.png` (raw clean fullscreen card after F11 again; no taskbar overlay)
- `.conductor/evidence/phase-2/04_windowed_after_alt_enter.png` (raw desktop after Alt+Enter → windowed)
- `.conductor/evidence/phase-2/05_fullscreen_after_alt_enter_again.png` (raw clean fullscreen after Alt+Enter again)
- `.conductor/evidence/phase-2/preview_01_boot_fullscreen.png` … `preview_05_fullscreen_after_alt_enter_again.png` (1280×720 downscaled previews of the raw captures)
- `.conductor/evidence/phase-2/boot_card_windowed_1280x720.png` (exact 1280×720 physical client-area crop from `02_windowed_after_f11.png`)
- `.conductor/evidence/phase-2/boot_card_640x360.png` (nearest-neighbor 640×360 viewport view for visual QA)
- `.conductor/evidence/phase-2/motif_preview_x8.png`, `app_icon_preview_x8.png` (8× zoomed art previews)
- `.conductor/evidence/phase-2/qa_medallion_zoom.png`, `qa_bottom_zoom.png`, `qa_titlebar_icon_zoom.png` (visual QA zooms)
- Temporary capture driver (not committed): `C:\Users\Ansyar\AppData\Local\Temp\opencode\capture_phase2.py`

## Coverage Scope

- Measured: `common/core/display_preferences.gd` (100% lines / 100% branches). This file is unchanged from the Phase 1 base; Phase 2 shortcut mapping and its platform/headless guard live in `autoload/display_adapter.gd` and are unit-tested in `tests/test_display_shortcuts.gd`.
- Excluded in `gd-tools.toml` `coverage.exclude`: managed addon/tool directories (`addons`, `.godot`, `.gd-tools`, `.git`), presentation/runtime glue (`autoload`, `common/ui`), and test scaffolding (`tests`). No gameplay/core directory is excluded.
- Test totals: 12 core tests (`tests/test_display_preferences.gd`) + 9 shortcut tests (`tests/test_display_shortcuts.gd`) + 8 boot presentation tests (`tests/test_boot_presentation.gd`) = 29 tests, all passing.

## Deviations

- None. All repository changes are inside the phase `Touches` (`art/recipes/**`, `assets/art/**`, `assets/fonts/**`, `common/ui/**`, `common/i18n/**`, `autoload/**`, `project.godot`, `CREDITS.md`, `tests/**`) plus the required evidence report. `common/core/display_preferences.gd` and `tests/test_display_preferences.gd` have zero net diff against the phase base (shortcut mapping was placed in the runtime adapter instead of altering the Phase 1 core). Generated metadata (`.import`, `.uid`, `.translation`) was committed alongside its source assets so `--import` leaves a clean tree.

## Notes

- **Font license/source:** Pixelify Sans was verified as SIL OFL 1.1 through `google/fonts` (`ofl/pixelifysans/METADATA.pb`, `OFL.txt`, `DESCRIPTION.en_us.html`) and the upstream repository `googlefonts/Pixelify-Sans` at commit `39df74a80df8157546034b878e8be1eb565ced`; the bundled static `Regular` TTF, `OFL.txt`, and `CREDITS.md` entry record the designer, upstream commit, byte size, and SHA-256. No substitute font was used.
- **Pixel art pipeline:** All source art is authored as px recipes under `art/recipes/` and rendered into `assets/art/` with nearest filtering. The palette `warm_garden_morning.px.json` contains 20 colors anchored on moss/leaf greens, terracotta, warm cream, sky blue, brass gold/amber and dark bark. `px_validate` returned `ok: true` for every recipe with zero error findings; the two `LOW_CONTRAST` warnings are non-blocking (palette swatch border and 10/796 splash edge pixels), and remaining findings are info-level geometry notes. App icon and boot splash recipes are original; no engine-default branding remains in project settings, and the captured window titlebar shows the project icon.
- **Boot presentation:** `common/ui/foundation_boot.gd` is a pure `Node2D` custom rasterizer (rounded cream panel, bark outlines, medallion seed/sprout motif, leaf sprigs, divider, sun, clouds, hills and lawn, title shadow, note pill) with no `Control`, button, gameplay, or stock Godot widget. All player-facing strings come from the Godot CSV translation chain (`common/i18n/boot_strings.csv` → imported `boot_strings.en.translation`, registered in `project.godot` `[internationalization]`, fallback `en`). A `.tres` `Translation` resource was tried first but Godot 4.8 reported a missing loader at startup; the standard CSV import path works cleanly. Text is fully generated from the font (never baked into PNGs).
- **Contrast and pixel sizes:** Title uses ink on cream-light (13.76:1); subtitle uses leaf-deep on cream-light (6.84:1); note uses bark on cream (8.93:1); all are above WCAG AA 4.5:1 for body text. Font sizes are 44 px title, 24 px subtitle, 16 px note at the 640×360 design resolution.
- **Runtime shortcuts:** `autoload/display_adapter.gd` handles `_unhandled_input` and delegates to static pure helpers for chord detection (`is_toggle_shortcut`) and environment gating (`shortcut_requests_toggle`), so shortcut logic is unit-tested without instantiating the scene tree. Presses only (no releases/echo), no Ctrl/Meta/Shift, keycode or physical keycode match; `F11` works with or without Alt, `Alt+(Keypad)Enter` requires Alt. On non-Windows or headless runs the request is ignored and `apply_current_mode()`/`toggle()` are already no-ops from Phase 1. No state is persisted; `DisplayPreferences` still owns the default borderless-fullscreen mode and 1280×720 windowed size. A first implementation commit (`800d9e9`) extended `common/core/display_preferences.gd`; a follow-up commit (`4ccad2b`) moved shortcut mapping into the adapter so Phase 1 core and its tests remain byte-identical to base while keeping the 80/70 gate green.
- **Windows capture environment:** Host desktop is 2560×1440 physical at 150% DPI scaling, so the Win32 logical client size `853×480` for the windowed mode is exactly `1280×720` physical pixels, which matches the 640×360 viewport at 2× integer scale. Primary fullscreen captures `03` and `05` are clean full-screen card images without taskbar; the initial `01` capture happened while the OS taskbar was still composited over the bottom edge, so `03`/`05` are the cleaner fullscreen references. The capture driver waits for window focus, forces foreground, sends real key events, and records window rectangles/styles plus Godot output (`exit_code: 0`, no errors/warnings).
- **Boot splash:** The custom 256×144 garden splash and cream background color are configured in `project.godot` with `fullsize=true` and `use_filter=false`, replacing the engine default. Because the splash is transient before the main scene loads, it was validated by recipe/settings tests and render preview rather than a dedicated runtime screenshot.
- **Android / NFR-4 / NFR-5:** Runtime Android verification (boot in landscape immersive mode and ignored shortcuts) requires an Android export preset and build, which are out of Phase 2 scope and deferred to Phase 5 export as a documented manual exception; the pure platform/headless guards are unit-tested for `"Android"` and headless and return false. Shortcut documentation is recorded here and in the adapter docstring (player-facing README docs are planned in the docs phase). The project makes no runtime network calls; all Phase 2 assets are local and committed.
- **Repo hygiene:** Working tree is clean after committing this report; `.conductor/`, `.godot/`, `.gd-tools/`, and `build/` remain ignored. No Conductor state files, plan/spec/metadata, `.github/**`, or `export_presets.cfg` were modified.

## Primary verification

- **Date:** 2026-12-21
- **Code head checked:** `4ccad2b220f918b86d14684582576a7c2d332305` (before squash; evidence report committed separately as `59893da`)
- **Result:** verified

| Layer | Command | Exit | Result |
| --- | --- | --- | --- |
| guard | `python -X utf8 "C:\Users\Ansyar\.config\opencode\skills\conductor-implement\scripts\phase_guard.py" --track 20261221-bootstrap-godot-foundation --phase 2 --phase-base 2e90a021eea2de2f9840b238cf227be3c8ca45e7 --reported-commits 43032d49…,25590cb3…,800d9e9c…,4ccad2b2…,59893da9…` | 0 | `ok: true`; working tree clean; all changed files within phase `Touches`; no state/secret violations; `can_squash: true` |
| static (format + lint) | `gd-tools check --skip-test` | 0 | Format passed, lint passed |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 29/29 tests passed; 100.0% lines / 100.0% branches on `common/core/display_preferences.gd` |
| typecheck / import | `cmd /d /c "godot --headless --path . --import"` | 0 | Imported cleanly with standard Godot `4.8.stable.official.6b1d9928d` |
| smoke | `cmd /d /c "godot --headless --path . --quit-after 2"` | 0 | Main scene and `DisplayAdapter` boot and quit cleanly |
| tooling health | `gd-tools doctor` | 0 | 9/9 checks passed |
| px recipe validation | `tools.px.px_validate` on `warm_garden_morning`, `seed_sprout_motif`, `app_icon`, `boot_splash` | tools `ok: true` | All four valid with zero error findings; only two non-blocking `LOW_CONTRAST` warnings (palette swatch 14/52 edge px, splash 10/796 edge px) plus info-level findings |
| font/license audit | SHA-256 + `OFL.txt` header + `CREDITS.md` | 0 | Font hash `5436D485D1713AFA376E1744911CBBCC0849EAE1EB55EC9BC34C0753993FFEF9` matches `CREDITS.md`; bundled `OFL.txt` is SIL Open Font License 1.1; `CREDITS.md` records upstream commit and all four px recipes |
| visual audit | Viewed `preview_03_fullscreen_after_f11_again.png`, `preview_02_windowed_after_f11.png`, `boot_card_640x360.png`, and `interaction_log.json` | 0 | Clean storybook card with Pixelify Sans, seed/sprout motif, `Pocket Workshop`, `Signal Garden`, `Foundation preview`, warm palette; no stock Controls or Godot branding. Real Windows log shows F11 and Alt+Enter each toggling fullscreen ↔ resizable 1280×720-physical window (client `853×480` logical at 150% DPI); Godot runtime output clean, exit 0 |
| Android/headless scope | Unit tests for Android and headless guards; `common/core/display_preferences.gd` and `tests/test_display_preferences.gd` diff against base | 0 | Empty diff vs `2e90a02`; shortcut mapping lives in `autoload/display_adapter.gd`; Android/headless no-op paths are unit-tested |

- **Acceptance criteria checked independently:** AC-1, AC-5 and the Windows/desktop portion of AC-4 are verified. Android runtime boot/landscape/immersive verification belongs to **Phase 3 (P3.T2.2)** and is not claimed by Phase 2; the phase-2 note that mentions "Phase 5" for that deferred runtime check is superseded by this note.
- **Squash decision:** `can_squash: true`, so the subagent commits `43032d4..59893da` are squashed into one phase commit before this verification record is committed.
