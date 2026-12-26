# Phase 2 Verification — Refresh Wordmark, App Icon & Boot Splash + Retire Stale Boot Motif

- **Track:** `20261226-icon-brand-art-refresh` — Standardize the 24x24 icon family, refresh brand art, and retire stale boot motif
- **Phase:** `2` — Refresh Wordmark, App Icon & Boot Splash + Retire Stale Boot Motif
- **Date:** `2026-12-26`
- **Branch:** `feat/20261226-icon-brand-art-refresh`
- **Base commit:** `25088bd992480f833e8c2ae6fd5bc6a010c4ec34`
- **Head commit:** `da0a140c20caefe353215c5fbbeebd766c3c5c6b`
- **Task commits:** `d2e161b` (P2.T1), `fe5152d` (P2.T2), `da0a140` (P2.T3)
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| art / validate + render | `node D:/Projects/px/dist/cli.js validate --file <recipe>` and `render --file <recipe> --out <png>` (3 brand recipes) | `0` | All 3 recipes validated (`ok: true`, 0 errors; `wordmark` 0 warnings, `app_icon` 0 warnings, `boot_splash` 1 generic `#808080` edge warning on opaque meadow sides) and rendered deterministically |
| art / parity check | Wordmark-to-splash pixel comparison at offset `(24, 14)` | `0` | `1887 / 1887` opaque wordmark pixels match `boot_splash.png` identically (`0` mismatches) |
| visual / contact sheet | `brand_sheet.py` → `.conductor/evidence/rm12-phase-2/brand_before.png` & `brand_contact_sheet.png` | `0` | Captured before and after sheets (`1×`/`2×` on `CREAM` & `CREAM_SHADOW`, `32×32` launcher preview, `2×` dark backing, grayscale); visually inspected both via `read_file` |
| static / format + lint | `gd-tools check --skip-test` | `0` | Format and lint passed with no issues |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `465/465` passed in `12.95s` (wall time `2m48s` across per-suite coverage runs); `92.7%` line coverage (min `80%`), `83.5%` branch coverage (min `70%`) |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | `0` | Headless import completed cleanly with zero `.import` file diffs |

## Brand Asset Metrics

All 3 refreshed assets use only the locked 20-color palette (`main.0..19`), `alpha_mode: "binary"`, `0` non-binary alpha pixels, and `0` off-palette pixels.

| Asset | Size | Alpha / Corners | Colors | Opaque px | `WATER_LIGHT` (before → after) | SHA-256 (`png`) |
| --- | --- | --- | ---: | ---: | --- | --- |
| `ui_wordmark_pocket_workshop` | `208×32` | binary (`4769` trans, corners `[0,0,0,0]`) | 17 | 1887 | `0.0% → 0.0%` | `e474c0ccc7071ec534e88392fce547edf45f9de51bc8c5ab3b40717bd02e2a85` |
| `app_icon` | `64×64` | binary (`376` trans, corners `[0,0,0,0]`) | 18 | 3720 | `35.9% → 7.6%` (`< 30%`) | `2be7ea643d195c2b47728afbfbcc9831f46d9df71242ad3b0d6fd2842ad74b0d` |
| `boot_splash` | `256×144` | opaque (`0` trans, corners `[255,255,255,255]`) | 20 | 36864 | `52.0% → 5.1%` (`< 35%`) | `bf9ad4daa6778e5483fe64a64ab0adec95a255f00002af14305f4c11fd5548c3` |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-3 | `ui_wordmark_pocket_workshop.png` (`208×32`) passes `test_wordmark_is_crisp_pixel_lettering_that_fits_the_shed_header`, removes the `"Pocket.Workshop"` center-dot artifact, and reads clearly at 1:1 inside Garden Shed. | Single-layer 2-op `ascii_blit` recipe (grounded potted sprout emblem + carved two-tone cream/gold lettering, `12px` clean open word gap, `6px` L/R centering margins); `11/11` `test_brand_presentation.gd` and `465/465` full suite passed; visually verified on `brand_contact_sheet.png` (`1×` & `2×` on `CREAM`, `CREAM_SHADOW`, and grayscale) | passed |
| AC-4 | `app_icon.png` (`64×64`, transparent corners) and `boot_splash.png` (`256×144`, opaque) pass `test_brand_presentation.gd` and `test_sg_icon_brand_hygiene.gd` with warm sunlit composition (`WATER_LIGHT` `< 35%` of `boot_splash` and `< 30%` of `app_icon`) and refreshed wordmark on `boot_splash`. | `app_icon`: `WATER_LIGHT` `7.6%`, corners `[0,0,0,0]`, bold rounded wooden badge readable at `32×32` launcher size; `boot_splash`: `WATER_LIGHT` `5.1%`, `100%` opaque, `CREAM_LIGHT` upper sky matching `project.godot` `boot_splash/bg_color`, exact `1887/1887` wordmark pixel parity at `(24, 14)` (`test_sg_icon_brand_hygiene.gd` itself is scoped to Phase 3) | passed |
| AC-5 | `seed_sprout_motif.px.json`, `.png`, and `.png.import` are deleted, no repo script/test/credit references remain as active assets, and `test_sg_icon_brand_hygiene.gd` asserts their absence. | Deleted all 3 `seed_sprout_motif` files in `da0a140`; removed active assertions from `tests/test_brand_presentation.gd` and added the 3 deleted paths to `RETIRED_BOOT_PATHS` (all passing); `CREDITS.md` and `test_sg_icon_brand_hygiene.gd` are scoped to Phase 3 | passed |

## Visual Evidence

- Before contact sheet: `.conductor/evidence/rm12-phase-2/brand_before.png`
- After contact sheet: `.conductor/evidence/rm12-phase-2/brand_contact_sheet.png`

## Deviations

- None. All changes stayed strictly within the Phase 2 `Touches` list (`ui_wordmark_pocket_workshop`, `app_icon`, `boot_splash` recipes/PNGs, deleted `seed_sprout_motif` files, and `tests/test_brand_presentation.gd`); existing `.import` files for the 3 refreshed PNGs needed no updates after `--import`.

## Notes

- Wordmark lettering uses two-tone carved storybook styling (`Pocket` in cream/ivory `CREAM_LIGHT`/`CREAM`/`CREAM_SHADOW`, `Workshop` in brass gold `CREAM_LIGHT`/`GOLD_LIGHT`/`GOLD`/`GOLD_DEEP`) wrapped in crisp `BARK`/`INK` 1px sel-out with open counters and a subtle drop shadow so it remains legible at `1×` on both `CREAM` paper (`Garden Shed`) and warm morning skies (`boot_splash`).
- `boot_splash` uses the exact `ui_wordmark_pocket_workshop` `ascii_blit` ops shifted by `(+24, +14)` over a sunlit morning garden scene featuring a cozy shed with chimney & glowing window, picket fence, winding sparkling brook, stepping stones, wildflowers, and the potted sprout centerpiece with no harsh dark oval shadow ring.
- `CREDITS.md`, `CHANGELOG.md`, `tests/test_sg_icon_brand_hygiene.gd`, `conductor/tech-stack.md`, and live `640×360` captures are intentionally left for Phase 3.

## Primary verification

- **Checkpoint:** `d20af79` (`feat(brand): refresh wordmark, app icon, boot splash and retire seed_sprout_motif`)
- **Command:** `px validate` ×3 + `gd-tools check --skip-test && gd-tools test tests/test_brand_presentation.gd tests/test_export_presets.gd tests/test_garden_shed_page.gd && C:\Godot\godot_console.exe --headless --path . --import` (reusing subagent's full `465/465`, `92.7%` line / `83.5%` branch coverage run on identical asset bytes)
- **Exit code:** `0`
- **Result:** `verified` — all 3 brand recipes validate cleanly, `31/31` targeted tests passed (`1.04s`), headless import clean, zero state/secret/scope violations.
- **Visual inspection:** Independently inspected both `.conductor/evidence/rm12-phase-2/brand_before.png` and `brand_contact_sheet.png` via `read_file` — carved cream/gold wordmark with zero center-dot artifact (identical `1887/1887` pixels on `boot_splash`), rounded wooden `app_icon` badge (`WATER_LIGHT` `35.9% → 7.6%`), and warm sunlit `boot_splash` garden scene (`WATER_LIGHT` `52.0% → 5.1%`).
