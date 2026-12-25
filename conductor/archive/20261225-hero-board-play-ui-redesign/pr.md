## Summary

Redesigns Signal Garden's `640×360` play UI around a full-height left Hero Garden board (`312×328`) and a compact right Storybook workbench (`288×328`) with integer-only board scaling (`2×` `64×64` on 3×3–4×4 starter grids, `1×` `32×32` on 5×5–7×7), disables Pixelify Sans OpenType `liga`/`clig` ligatures so `"flowers"`, `"flat"`, and `"filter"` render cleanly, authors 18 missing `px` UI chrome assets to eliminate remaining stock/procedural widgets, upgrades Garden Shed and Postcards chrome, and folds in `RM-16` so runtime bloom flourish playback honors per-frame durations (`[120, 120, 140, 160, 200]` ms = `740 ms` total) synced to `sg_flower_bloom_flourish.sheet.json`.

## Track

- **ID:** `20261225-hero-board-play-ui-redesign` (`RM-10`, with `RM-16` folded in)
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261225-hero-board-play-ui-redesign/spec.md`](conductor/archive/20261225-hero-board-play-ui-redesign/spec.md)
- **Plan:** [`conductor/archive/20261225-hero-board-play-ui-redesign/plan.md`](conductor/archive/20261225-hero-board-play-ui-redesign/plan.md)
- **Review:** [`conductor/archive/20261225-hero-board-play-ui-redesign/review.md`](conductor/archive/20261225-hero-board-play-ui-redesign/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Author Missing `px` UI Chrome Assets & Storybook Theme Foundation | 18 new `px` UI chrome assets, `FontVariation` (`liga=0`, `clig=0`), `VScrollBar`/`HScrollBar`, `DestructiveButton`, `GrowButton` 9-slice margin fix | verified | `cd7ea78` | `ui_backdrop_desk` authored at `160×90` (exact 4× scale; `px` max canvas 256 px) |
| 2: Board Scaling, Integer Pixel Alignment & RM-16 Bloom Flourish Playback | `2×`/`1×` integer scaling in `296×264` hero plot, textured `ui_board_frame`/`ui_sandbox_frame`, per-frame flourish durations synced to sheet metadata | verified | `3e4c939` | `locked_marker_rect()` uses exact `1:2` (`16×16`) on `1×` tiles for conduit readability |
| 3: Hero-Board 640×360 Play Scene, Sandbox Shortcuts & Overlays | Option A layout, `ui_backdrop_desk`, `SandboxPanel`, `ui_icon_undo`/`ui_icon_reset`, unified `Prev`/`Next`, 2×4 tray, Sandbox `Space`/`Ctrl+Z`, compact `SeedNotePanel`, wrapped `ErrorDetailLabel` | verified | `fb1a60d` | `CompletionPanel` sized `288×128` (hiding tray on win) |
| 4: Garden Shed, Postcards Chrome, Visual Captures & Final Gates | Aligned slider labels, widened toggles with `○`/`✓` cues, `KEY_UP`/`KEY_DOWN` row nav, shortcuts legend, `DestructiveButton`, hidden empty Postcards error row, 2-line Big Idea wrap, `CHANGELOG.md` | verified | `da5b158` | Caught Phase 3 visual clipping items routed to Review Fixes |
| R1: Review Fixes | Fixed `H1`–`H4`, `M1`–`M3`, `L1`, `L2`, `L4`, `L5` across play scene, Garden Shed, Postcards, and tests; refreshed 9 live `640×360` captures | verified | `1ad5da7` | Added `test_r1_live_layout_labels_tabs_constraints_and_overlays` |

## Requirements

- [x] `FR-1` / `AC-1` — `FontVariation` disables `liga`/`clig`; `"flowers"`, `"filter"`, and `"flat"` verified visually (test: `tests/test_sg_theme_contract.gd`)
- [x] `FR-2` / `AC-2` — Hero Garden `(16, 16, 312, 328)` + Workbench `(336, 16, 288, 328)`, unified `Prev`/`Next`, 2×4 tray, aligned `StatusRow` (test: `tests/test_sg_play_scene.gd`)
- [x] `FR-3` / `AC-3` — Integer `2×` (`64×64`) on 3×3–4×4 and `1×` (`32×32`) on 5×5–7×7; native pulses & `64×64` hint pictogram (test: `tests/test_sg_board_view.gd`)
- [x] `FR-4` / `AC-4` — 18 new `px` UI chrome recipes/PNGs validated (20-color palette, binary alpha, deterministic renders, seam-free 9-slices) (test: `tests/test_sg_ui_9slice_contract.gd`)
- [x] `FR-5` / `AC-5` — Zero stock `VScrollBar` or raw `draw_rect`/`draw_arc` base widgets left in play scene, Garden Shed, or Postcards
- [x] `FR-6` / `AC-6` — `>= 44×44` targets, `>= 4 px` gaps, unclipped `"Cards"`/`"Sandbox"` tabs and all 20 card goals + 4 sandbox notes
- [x] `FR-7` / `AC-7` — Garden Shed `116 px` aligned slider labels, `96 px` `STATE_WIDTH`, `KEY_UP`/`KEY_DOWN` row traversal, shortcuts legend, `0.7` dimmer, `DestructiveButton` (test: `tests/test_garden_shed_page.gd`)
- [x] `FR-8` / `AC-8` — Empty `PostcardsErrorQueueRow` hidden, 3 full postcard rows fit, themed `VScrollBar`, `ui_postcard_row`/`ui_stamp_locked`, 2-line Big Idea wrap (test: `tests/test_sg_postcards_page.gd`)
- [x] `FR-9` / `AC-9` — `Space` (Grow) and `Ctrl+Z` (Undo) enabled in Sandbox mode (test: `tests/test_sg_play_scene.gd`)
- [x] `FR-10` / `AC-10` — `SeedNotePanel` `320×176` with `64×64` pictogram & all 20 hints untruncated; `ErrorDetailLabel` 2/2 lines visible
- [x] `FR-11` / `AC-11` — `RM-16` per-frame bloom flourish durations `[120, 120, 140, 160, 200]` ms synced to `sg_flower_bloom_flourish.sheet.json` (tests: `tests/test_sg_board_view.gd`, `tests/test_sg_art_contract.gd`)
- [x] `FR-12` / `AC-12` — Seam-free 9-slices and warp-free `GrowButton` (`texture_margin_top = 32.0`)
- [x] `NFR-1..NFR-5` / `AC-13` — All gates green; zero out-of-scope edits (`assets/audio/`, `tools/audio/`, `audio_director.gd`, existing `ui_icon_*`, brand/boot art, `postcard_illustration.gd`, `games/signal_garden/core/`)

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| Format & Lint | `gd-tools check --skip-test` | pass (`0` issues) | `conductor/archive/20261225-hero-board-play-ui-redesign/verification/integrated.md` |
| Unit + Contract + Coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (`462/462`, `92.4%` lines / `83.0%` branches) | `conductor/archive/20261225-hero-board-play-ui-redesign/verification/phase-R1.md` |
| Import / Typecheck | `C:\Godot\godot_console.exe --headless --path . --import` | pass | `conductor/archive/20261225-hero-board-play-ui-redesign/verification/phase-R1.md` |
| Smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | pass | `conductor/archive/20261225-hero-board-play-ui-redesign/verification/phase-R1.md` |
| Build / Windows | `C:\Godot\godot_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (`105,349,040` bytes) | `conductor/archive/20261225-hero-board-play-ui-redesign/verification/integrated.md` |
| Build / Android | `C:\Godot\godot_console.exe --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (`78,719,509` bytes) | `conductor/archive/20261225-hero-board-play-ui-redesign/verification/integrated.md` |

## Media

Captured on commit `1ad5da7` (`640×360` OpenGL3):

![Cards 7x7 Hero Garden (Card 20)](https://github.com/user-attachments/assets/087d0a3c-cde8-4d3c-b124-0a4cceb144d9)
![Starter Card 1 bloomed with CompletionPanel](https://github.com/user-attachments/assets/9f133392-cba2-4e18-ab8b-b32f78edd9a0)
![Sandbox Crossroads with SandboxPanel](https://github.com/user-attachments/assets/592ba76b-6747-4eb1-807c-dea30d3c928c)
![Garden Shed settings with aligned sliders, toggles, and shortcuts legend](https://github.com/user-attachments/assets/79dea64c-0948-4c68-82ab-169d76c239d9)
![Postcards scrapbook with themed VScrollBar and 3 full rows](https://github.com/user-attachments/assets/0ebbc49e-b919-4019-96f8-adf21ea798ec)
![Seed note overlay showing full hint including "flat"](https://github.com/user-attachments/assets/74f2d34b-a65b-46d1-b0fa-5db72090d072)

## Review

- **Verdict:** `PASS`
- **Rounds:** 2 (Round 1 `BLOCK` → Round 2 `PASS`)
- **Fixed:** 11 findings (`H1`–`H4`, `M1`–`M3`, `L1`, `L2`, `L4`, `L5`)
- **Accepted/deferred:** 1 (`L3` — exact `1:2` `16×16` lock marker on `1×` boards, accepted Phase 2 deviation)

## Deviations and risks

- `ui_backdrop_desk` is `160×90` (exact 4× scale to `640×360`) due to `px` CLI max canvas `256 px`.
- `locked_marker_rect()` renders `16×16` (exact `1:2`) on `1×` (`32×32`) tiles so conduits remain legible on dense cards; `32×32` native on `2×` starter tiles.
- `CompletionPanel` occupies `288×128` (hiding tray during win state); `SeedCloseButton` sits in `SeedHeaderRow` keeping `SeedNotePanel` at `320×176`.
- Compact stylebox `content_margin` overrides live in `play_scene_builder.gd` / `garden_shed_page.gd` to avoid altering shared theme tokens unnecessarily.

## Follow-ups

- `RM-11` (audio kit upgrade), `RM-12` (24×24 icon standardization & brand refresh), `RM-13` (deterministic postcard vignettes), `RM-14` (final validation & human signoffs), and optional native `16×16` lock-badge sprite (`L3`).

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>
```

Pure presentation, layout, theme, UI-contract test, and `RM-16` animation-timing changes; zero save-schema, card-data, or simulation-core changes.
