# Phase 1 Verification — Rework All 15 `24×24` UI Icons

- **Track:** `20261226-icon-brand-art-refresh` — Standardize the 24x24 icon family, refresh brand art, and retire stale boot motif
- **Phase:** `1` — Rework All 15 `24×24` UI Icons
- **Date:** `2026-12-26`
- **Branch:** `feat/20261226-icon-brand-art-refresh`
- **Base commit:** `d7bb62e87153890ac30dcd733319f8e0e8e469ff`
- **Head commit:** `e7d94480b8409177378f194a99894bf0d1203df9`
- **Task commits:** `df629f3` (P1.T1), `e7d9448` (P1.T2)
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| art / validate + render | `node D:/Projects/px/dist/cli.js validate --file <recipe>` and `render --file <recipe> --out <png>` (all 15 `ui_icon_*.px.json`) | `0` | All 15 recipes validated cleanly and rendered deterministically to `24×24` PNGs |
| visual / contact sheet | `icons_tool.py` → `.conductor/evidence/rm12-phase-1/icons_contact_sheet.png` | `0` | Rendered `1×` CREAM, `4×` CREAM, `4×` CREAM_SHADOW, and `4×` grayscale sheet; inspected via `read_file` |
| static / format + lint | `gd-tools check --skip-test` | `0` | Format and lint passed with no issues |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `465/465` passed in `12.61s`; `92.7%` line coverage (min `80%`), `83.5%` branch coverage (min `70%`) |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | `0` | Headless import completed cleanly with zero `.import` file diffs |

## Per-Icon Hygiene Metrics

All icons are exact `24×24`, `alpha_mode: "binary"`, `0` off-palette pixels (`main.0..19` only), `0` non-binary alpha pixels, `0` contrast failures (`>= 3:1` on `CREAM` along every exterior silhouette pixel), and `0` non-`INK`/`BARK` exterior edge pixels. `iso4` is 4-connected same-color isolated-pixel count (matching `tests/test_sg_art_hygiene.gd`).

| Icon | Size | Colors | Opaque px | `iso4` (before → after) | `non_ink_edges` | Margins `(T,B,L,R)` | SHA-256 (`png`) |
| --- | --- | ---: | ---: | --- | ---: | --- | --- |
| `ui_icon_remove` | `24×24` | 5 | 210 | `3 → 4` | 0 | `(3, 3, 3, 3)` | `a232b0652f40b7843f91d7480f225812b14cc37b8a575e935e76bf00f8b09067` |
| `ui_icon_grow` | `24×24` | 8 | 236 | `35 → 5` | 0 | `(2, 3, 3, 2)` | `6dcc92ed17b34a76ca7ee3df7af9be432c295058067857d0922ad1494ac3d958` |
| `ui_icon_rotate` | `24×24` | 5 | 225 | `8 → 7` | 0 | `(2, 4, 3, 2)` | `9f9748f3b7fc39a9c44187df692d15d7d560ef77a9347bf2d4eff31ee03fb13c` |
| `ui_icon_undo` | `24×24` | 5 | 224 | `18 → 7` | 0 | `(3, 3, 2, 2)` | `e8bd6e776cde4548bc177b8f52a17215a89430608784e37e36e550b9e6e7c312` |
| `ui_icon_reset` | `24×24` | 5 | 234 | `14 → 4` | 0 | `(2, 3, 2, 1)` | `303a9fd2394ef443b05c56bc05212bbfccac76a65559f02b39232ef3e2d1ef6d` |
| `ui_icon_prev` | `24×24` | 5 | 183 | `5 → 1` | 0 | `(4, 4, 3, 2)` | `ac288f5d534683706aefc52bd2f79bac7e87fd894c18938b76ecbbeaed73ee02` |
| `ui_icon_next` | `24×24` | 5 | 183 | `4 → 1` | 0 | `(4, 4, 2, 3)` | `84aab9969bbff7f56c9fbd9b0e55ed7d25b6a07c282257f20f5e664851f79342` |
| `ui_icon_hint` | `24×24` | 11 | 287 | `26 → 5` | 0 | `(2, 3, 4, 4)` | `416c4be98433174e0957059d5ffbd6eb92aa29c303546574fe5170a7ad94bbfa` |
| `ui_icon_water` | `24×24` | 6 | 224 | `2 → 4` | 0 | `(2, 3, 4, 4)` | `b92f0e1df0bed41888a735a22f2648ec07274d41d36a6bfd831afcc2d4da9f34` |
| `ui_icon_light` | `24×24` | 6 | 290 | `19 → 5` | 0 | `(1, 1, 1, 1)` | `b80fbf6b29d87ac9aadd7d44956c4185d1e3f733b3899210066ce02a9faf7630` |
| `ui_icon_lock` | `24×24` | 6 | 276 | `6 → 0` | 0 | `(2, 2, 4, 4)` | `4ad7604306d25a96ca50edb2460a30593f870925aea890e8ed0f5b4c0992cf2f` |
| `ui_icon_cards` | `24×24` | 12 | 348 | `14 → 1` | 0 | `(2, 4, 1, 1)` | `02c9f560f47d5367b35ecbfdb2c0e56b0a05fd8be9e27a79ad2df56e317b890a` |
| `ui_icon_sandbox` | `24×24` | 9 | 286 | `17 → 6` | 0 | `(3, 4, 2, 2)` | `f69502f5cd9c1d2c10bc9deddf7eb4dbb109d514563dcb73920bdcba23d4e881` |
| `ui_icon_postcards` | `24×24` | 11 | 336 | `4 → 2` | 0 | `(3, 4, 2, 2)` | `c02ed650d10c53fe0eab995066dce83341f5ffae45476768e24e8f84f879c4a7` |
| `ui_icon_garden_shed` | `24×24` | 12 | 318 | `13 → 3` | 0 | `(2, 3, 2, 2)` | `3273aab77a8292c7eb8a246feb68004b14e4345f17c2d9b3207423fc4d87d65e` |

All 15 icons are pairwise distinct (0 duplicate SHA-256 hashes).

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | All 15 `ui_icon_*.px.json` pass `px validate`, re-render cleanly to `assets/art/ui/ui_icon_*.png` (`24×24`), and are pairwise distinct with isolated px `< 10` and consistent 1 px `INK`/`BARK` sel-out + 2-tone shading. | `px validate`/`render` exit 0 on all 15; table above (`iso4` `0..7`, `non_ink_edges=0`, `bad_edges=0`, 15 distinct hashes); `test_sg_art_contract.gd` passed inside 465/465 suite | passed |
| AC-2 | `ui_icon_remove` reads clearly as a terracotta `×`, `ui_icon_grow` reads cleanly without micro-emblem clutter, `ui_icon_rotate` keeps clear margin from `y=0`, `ui_icon_light` has readable `BARK`-outlined rays, and `reset`/`undo`/`prev`/`next` share shaded 2-tone craft. | Visual inspection of `.conductor/evidence/rm12-phase-1/icons_contact_sheet.png` (`1×`/`4×` on `CREAM` and `CREAM_SHADOW`, plus grayscale); `rotate` margins `(2,4,3,2)`; `grow` simplified from `14` colors / `35` iso-px to `8` colors / `5` iso-px; `light` `non_ink_edges` `35 → 0`; `prev`/`next` symmetrically mirrored with `iso4=1` | passed |

## Visual Evidence

- Before contact sheet: `.conductor/evidence/rm12-phase-1/icons_before.png`
- Final contact sheet: `.conductor/evidence/rm12-phase-1/icons_contact_sheet.png`

## Deviations

- None. All changes stayed strictly within `art/recipes/ui/ui_icon_*.px.json` and `assets/art/ui/ui_icon_*.png`; `.import` files needed no updates.

## Notes

- Snippet C (`ui_icon_remove`) was adapted to clean 2-px stepped rounded arms so the terracotta `×` keeps its exact bold storybook silhouette and `BARK`/`INK` sel-out while lowering 4-connected same-color isolated pixels to `4` (strictly `< 10` for the upcoming Phase 3 hygiene contract test).
- `ui_icon_rotate` uses a crisp bold single clockwise 270° golden arrow (removing the cramped `"1"` box) with safe `2–4 px` transparent margins on all four sides.
- `ui_icon_water` keeps the glossy teardrop core with a crisp 1 px `BARK`/`INK` sel-out (replacing the chunky 2 px halo).
- No brand assets, `seed_sprout_motif`, tests, or docs were touched in Phase 1 (scoped to Phases 2 & 3).

## Primary verification

- **Checkpoint:** `12a9880` (`feat(art): standardize all 15 24x24 storybook UI icons`)
- **Command:** `px validate` ×15 + `gd-tools check --skip-test && gd-tools test tests/test_sg_art_contract.gd tests/test_sg_art_hygiene.gd tests/test_sg_theme_contract.gd tests/test_sg_ui_9slice_contract.gd && C:\Godot\godot_console.exe --headless --path . --import` (reusing subagent's full `465/465`, `92.7%` line / `83.5%` branch coverage run on identical asset bytes)
- **Exit code:** `0`
- **Result:** `verified` — all 15 recipes pass `px validate`, `46/46` targeted art/theme/hygiene tests passed (`1.07s`), headless import clean, zero state/secret/scope violations.
- **Visual inspection:** Independently inspected both `.conductor/evidence/rm12-phase-1/icons_before.png` and `icons_contact_sheet.png` via `read_file` — clear improvement across `remove`, `grow`, `rotate`, `light`, `undo`, `reset`, `prev`, `next`, `water`, `lock`, `hint`, `cards`, `sandbox`, `postcards`, and `garden_shed` in both color and grayscale.
