# Redesign the 640×360 Play UI Around a Hero Garden Board and Compact Storybook Workbench — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Redesign Signal Garden's 640×360 playfield around a full-height left Hero Garden board (`312×328`) and a compact right Storybook workbench (`288×328`), eliminating fractional tile scaling, broken font ligatures, Garden Shed text collisions, remaining stock/procedural Godot chrome, and cramped touch targets. Fold in `RM-16` so runtime bloom flourish playback honors per-frame durations from the committed `sg_flower_bloom_flourish` sheet metadata (`[120, 120, 140, 160, 200]` ms = `740 ms` total) while respecting Reduced Motion.

## Problem / Motivation

Following RM-9's pixel-art and 9-slice rework, the audited baseline in `docs/ART_SOUND_EVALUATION.md` shows the play UI still undermines visual clarity and cozy storybook feel:

- The `208×208` board occupies only 21.7% of the safe stage and downscales 7×7 tiles from `32×32` to `28×28`, shredding 1 px outlines.
- `PixelifySans-Regular.ttf`'s OpenType `liga`/`clig` ligatures render `"flowers"` as `"Aowers"`, `"flat"` as `"Aat"`, and `"filter"` as `"Aiter"`.
- `TrayRow` and `NavRow` jam `44×44` touch targets edge-to-edge with `0 px` spacing.
- `Grow` uses a stretched asymmetric 9-slice, `SandboxPanel` and `ui_icon_undo`/`ui_icon_reset` are unused, `Space`/`Ctrl+Z` fail in Sandbox, and a flat `#d8be92` backdrop + procedural board frame + duplicate `ActiveTabMarker` break storybook cohesion.
- Garden Shed overlaps `"Borderless"` into its toggle box, misaligns the `Sound effects` slider, uses raw `draw_rect` controls, traps `Up`/`Down` on sliders, omits the required keyboard shortcuts legend, and styles destructive `Reset progress` confirmation as happy gold.
- Postcards shows a stock grey Godot `VScrollBar`, leaks `"No load issues to review."`, uses flat `draw_rect`/anti-aliased `draw_arc` widgets, and clips `EntryBigIdea` to 1 line.
- `SeedNotePanel` is oversized with a `1.5×` non-integer pictogram, and `ErrorDetailLabel` truncates error copy mid-word.
- Runtime bloom flourish playback (`RM-16`) uses a flat `160 ms` per frame instead of the eased `[120, 120, 140, 160, 200]` ms cadence matching `sg_flower_bloom_flourish.sheet.json`.

## Goals & Success Metrics

- **Goal:** Make the garden board the unmistakable centerpiece of the 640×360 playfield with crisp integer-scaled pixel art everywhere.
- **Metric:** Left Hero Garden fills `312×328` (~51.3% of the `608×328` safe area); 5×5–7×7 render exact `1×` (`32×32`), 3×3–4×4 render exact `2×` (`64×64`); 0 fractional board/pictogram/marker scales in automated layout checks.
- **Goal:** Eliminate all stock Godot chrome, raw `draw_rect`/`draw_arc` UI widgets, font ligature defects, and text collisions.
- **Metric:** All 9 live 640×360 states pass contract tests and visual inspection with zero stock controls, legible `"flowers"`/`"flat"`/`"filter"`, `>= 4 px` spacing between adjacent touch targets, and clean +30% pseudo-localized layout.
- **Goal:** Smooth, responsive, accessible bloom playback matching the committed RM-9 flourish recipe (`RM-16`).
- **Metric:** Runtime flourish steps through `[120, 120, 140, 160, 200]` ms (`740 ms` total) synced by contract test to `sg_flower_bloom_flourish.sheet.json`, and collapses instantaneously under Reduced Motion.

## Scope

### In Scope

- **Typography & Theme (`common/ui/storybook_theme.tres`):**
  - Wrap `PixelifySans-Regular.ttf` in a `FontVariation` disabling OpenType `liga`/`clig` features.
  - Add themed `VScrollBar` (and `HScrollBar`) styles and `DestructiveButton` variation (warm terracotta palette with WCAG AA `>= 4.5:1` text contrast).
  - Add/wire missing `px` UI chrome recipes & rendered PNGs (`art/recipes/ui/` + `assets/art/ui/`) in the unchanged 20-color Warm Garden Morning palette with binary alpha:
    - `ui_scroll_track`, `ui_scroll_grabber` (and hover/pressed variants or palette reuse)
    - `ui_slider_track`, `ui_slider_fill`, `ui_slider_thumb`
    - `ui_toggle_off`, `ui_toggle_on`
    - `ui_btn_destructive_{normal,hover,pressed,focus,disabled}`
    - `ui_board_frame` (Hero Garden meadow/storybook frame)
    - `ui_backdrop_desk` (subtle warm wood-table/garden-mat backdrop framing the `608×328` safe stage)
    - `ui_postcard_row` (storybook row card) and `ui_stamp_locked` (pixel-crisp locked stamp replacing anti-aliased `draw_arc`)
  - Clean up `ui_btn_grow_*` 9-slice / medallion layout if needed for clean fixed `44–48 px` hero CTA height without warping.
- **640×360 Hero-Board & Workbench Redesign (`games/signal_garden/ui/play_scene*.gd`, `board_view*.gd`):**
  - Option A 8 px-grid layout inside exact `16 px` safe margins (`16 + 312 + 8 + 288 + 16 = 640`, `16 + 328 + 16 = 360`):
    - Left **Hero Garden** (`312×328`) with floating wooden sign header (`Prev`/`Next` unified for both Cards & Sandbox, title, progress/seed counter), centered playable plot, and calm bottom status strip (`status`, `Tick N`, selected tile name).
    - Right **Workbench** (`288×328`): Mode & shell nav row (`Cards`, `Sandbox`, `Postcards`, `GardenShed` with `>= 4 px` gap), Goal/Completion card (swapping to `SandboxPanel` in Sandbox mode), **2×4 wooden tile tray** (`48×48` slots, `8 px` gaps when room permits / `>= 4 px` minimum, collapsing to 1 centered row for `<= 4` tiles), Tile context row (`Turn`, `Remove`, contextual `Valve`/`Filter`), Primary action row (`Grow` + `Undo` with `ui_icon_undo.png` + `Reset`/`Clear` with `ui_icon_reset.png` + `Seed note` with `ui_icon_hint.png`, hidden in Sandbox).
  - Exact integer tile scaling: `2×` (`64×64`) for 3×3/4×4 grids and `1×` (`32×32`) for 5×5–7×7 grids.
  - Eliminate fractional scaling for pulses (`1×` native `32×32`), locked markers (integer size), tab/constraint icons, and `SeedNotePanel` hint pictogram (`32×32` or `64×64`).
  - Replace procedural `BoardView` frame drawing with `ui_board_frame` (`ui_sandbox_frame` in Sandbox) and replace flat `#d8be92` `Background` with `ui_backdrop_desk`.
  - Remove duplicate `ActiveTabMarker` `ColorRect` (rely solely on `ui_tab_active`).
  - Enable `Space` (Grow) and `Ctrl+Z` (Undo) shortcuts in Sandbox mode (`play_scene_focus.gd`).
  - Snug `SeedNotePanel` (`320×176` centered, integer `64×64` pictogram) and wrapped `ErrorDetailLabel` (`AUTOWRAP_WORD_SMART`, 2 lines, deemphasizing raw `.json` filenames).
  - Fix `Clear` / `Reset` button padding so labels never clip or crowd bevel borders.
- **Garden Shed Settings (`games/signal_garden/ui/garden_shed_*.gd`):**
  - Increase slider label column width to `116 px` (`clip_text = true` + tooltip) so all 3 audio sliders align on one vertical axis.
  - Increase `SgShedToggle.STATE_WIDTH` to `96 px` with `8 px` gap + `clip_text = true` so `"Borderless"` and +30% locales never collide.
  - Replace raw `draw_rect` visuals in `SgShedSlider` and `SgShedToggle` with the new `px`-authored storybook textures, mouse-hover states, and non-color `✓`/`○` indicator inside the toggle.
  - Fix `SgShedSlider._handle_key` so `KEY_UP`/`KEY_DOWN` traverse rows instead of adjusting volume.
  - Add the required keyboard shortcuts legend (`Space`, `Ctrl+Z`, `H`, `Esc`, `F11`/`Alt+Enter`).
  - Clean up the header hierarchy (`Wordmark` + `"Garden shed"` without crowded third line) and raise dimmer opacity (`>= 0.65`) so board corners do not bleed through.
  - Use `DestructiveButton` variation for `ResetConfirmButton`.
- **Postcards Scrapbook Chrome (`games/signal_garden/ui/postcards_page*.gd`):**
  - Hide `PostcardsErrorQueueRow` when error count is `0` (reclaiming 52 px so 3 full postcards fit).
  - Apply themed `VScrollBar`, `ui_postcard_row` card background, and `ui_stamp_locked` pixel stamp (replacing anti-aliased `draw_arc`).
  - Allow `EntryBigIdea` 2 wrapped lines (`AUTOWRAP_WORD_SMART`, `max_lines_visible = 2`, taller row height) so 12–16 word lines and longer locales never clip.
- **Bloom Flourish Per-Frame Playback (`RM-16`):**
  - Replace flat `FLOURISH_FRAME_DURATION = 0.16` playback in `board_view_art.gd` and `board_view.gd` with per-frame durations `[120, 120, 140, 160, 200]` ms (`740 ms` total: frame 0 `120 ms` fallback for `px 1.4` omission + frames 1–4 `120/140/160/200` ms from `sg_flower_bloom_flourish.sheet.json`).
  - Add a contract test asserting runtime per-frame durations match `assets/art/sg/sg_flower_bloom_flourish.sheet.json` (`frames[1..4].duration`) and frame 0 is `120 ms`, with unit tests verifying frame index progression and completion at exact cumulative boundaries.
- **Tests, Visual Captures & Documentation Sync:**
  - Update existing contract tests (`test_sg_theme_contract.gd`, `test_sg_ui_9slice_contract.gd`, `test_sg_board_view.gd`, `test_sg_play_scene.gd`, `test_garden_shed_page.gd`, `test_sg_postcards_page.gd`, `test_ui_lint_policy.gd`, `test_mvp_qa_sweep.gd`) and add coverage for new `px` UI textures, `FontVariation` ligature settings, `VScrollBar`, `DestructiveButton`, integer scaling, Sandbox shortcuts, slider navigation, and RM-16 flourish timing.
  - Capture and visually inspect fresh 640×360 screenshots of all live states (Cards 7×7, Cards 3×3/4×4 2× zoom, Mid-tick playback, Completion banner, Sandbox, Garden Shed, Reset confirm, Postcards, Seed note, Error queue, Reduced Motion, Signal Labels ON, and +30% pseudo-localized stress pass).
  - Update `CHANGELOG.md` (under `[0.1.0]` until version bump, respecting `tests/test_release_workflow.gd`) and `conductor/tech-stack.md` as needed.

### Out of Scope

- **RM-11 (Audio):** No changes to `tools/audio/synth_audio.py`, `assets/audio/*`, or `autoload/audio_director.gd` (including `ui_click` double-trigger suppression).
- **RM-12 (Icons & Brand):** No redraw of existing 15 24×24 icons, `ui_wordmark_pocket_workshop`, `app_icon`, or `boot_splash`.
- **RM-13 (Postcard Vignettes):** No replacement of `SgPostcardIllustration`'s sticker-composition logic.
- **RM-15 (Palette / Boot Art):** No palette expansion beyond the locked 20-color Warm Garden Morning palette, no retirement of `seed_sprout_motif`, and no redraw of 32×32 gameplay tiles to larger tile sizes.
- **RM-14 (Final Validation & Signoffs):** No human audio listening, 5-tester playtest, physical Android QA, release signing, or `v0.1.0` tagging.
- No changes to Signal Garden simulation rules, card JSONs, postcard metadata, or profile save schema.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Disable OpenType `liga` and `clig` features on `PixelifySans-Regular.ttf` via a `FontVariation` resource used as `default_font` in `common/ui/storybook_theme.tres` so `"flowers"`, `"flat"`, and `"filter"` render distinctly without the `"A"` ligature glyph. | must |
| FR-2 | Rearrange `SgPlayScene` into the 640×360 Option A 8 px-grid layout inside exact `16 px` safe margins: left Hero Garden (`312×328`) with unified floating wooden sign header (`Prev`/`Next`, title, card/seed counter), centered playable plot, and bottom status strip; right Workbench (`288×328`) with nav/mode row, Goal/Completion card, 2×4 tile tray (`<= 4` tiles centered on 1 row), tile context row (`Turn`, `Remove`, contextual `Valve`/`Filter`), and primary action row (`Grow`, `Undo` icon button, `Reset`/`Clear` icon button, `Seed note`). | must |
| FR-3 | Compute integer-only cell scaling in `SgBoardView` / `board_view_art.gd`: `2×` (`64×64`) when `grid_size` fits cleanly (3×3 and 4×4 in the hero plot), and `1×` (`32×32`) for 5×5–7×7 grids. Draw pulses at native `1×` (`32×32`, or matched integer factor) and avoid fractional downscaling of board tiles, locked markers, and hint pictograms. | must |
| FR-4 | Author missing `px` UI recipes and rendered PNGs (20-color palette, binary alpha, seam-free 9-slices where applicable) for `ui_scroll_track`, `ui_scroll_grabber`, `ui_slider_track`, `ui_slider_fill`, `ui_slider_thumb`, `ui_toggle_off`, `ui_toggle_on`, `ui_btn_destructive_*`, `ui_board_frame`, `ui_backdrop_desk`, `ui_postcard_row`, and `ui_stamp_locked`. | must |
| FR-5 | Replace all remaining stock Godot chrome and procedural widgets across play scene, Garden Shed, and Postcards: theme `VScrollBar`/`HScrollBar`, add `DestructiveButton` variation for `ResetConfirmButton`, wire `ui_board_frame`, `ui_backdrop_desk`, `SandboxPanel`, `ui_icon_undo`, `ui_icon_reset`, `ui_postcard_row`, `ui_stamp_locked`, and remove the duplicate `ActiveTabMarker` `ColorRect`. | must |
| FR-6 | Maintain minimum `44×44` logical hit targets with `>= 4 px` spacing between adjacent interactive buttons across `NavRow`, `TrayRow`/`TrayGrid`, tile context row, and primary action row; prevent text clipping on `"Clear"`/`"Reset"` and card/seed headers. | must |
| FR-7 | Fix Garden Shed layout and ergonomics: align all audio slider labels (`116 px` min width, `clip_text = true` + tooltip), widen `SgShedToggle.STATE_WIDTH` to `96 px` with `8 px` gap + `clip_text = true`, render custom storybook slider/toggle textures with hover states and non-color `✓`/`○` indicator, let `KEY_UP`/`KEY_DOWN` navigate rows instead of adjusting slider values, display the required keyboard shortcuts legend (`Space`, `Ctrl+Z`, `H`, `Esc`, `F11`/`Alt+Enter`), declutter the header row, and raise overlay dimmer opacity (`>= 0.65`). | must |
| FR-8 | Fix Postcards scrapbook chrome: hide `PostcardsErrorQueueRow` when error count is `0`, display 3 full unlocked/locked cards cleanly with themed `VScrollBar` and `ui_postcard_row`/`ui_stamp_locked`, and allow `EntryBigIdea` 2 wrapped lines (`AUTOWRAP_WORD_SMART`, `max_lines_visible = 2`). | must |
| FR-9 | Enable `Space` (Grow) and `Ctrl+Z` (Undo) shortcuts in Sandbox mode (`play_scene_focus.gd`) while preserving existing Cards shortcuts and focus-chain order. | must |
| FR-10 | Tighten `SeedNotePanel` (`320×176` centered) with an integer `64×64` (2×) tile pictogram, and wrap `ErrorDetailLabel` across 2 lines (`AUTOWRAP_WORD_SMART`) while deemphasizing raw `.json` filenames. | must |
| FR-11 | Honor per-frame bloom flourish durations in `SgBoardView` / `board_view_art.gd` (`RM-16`): `[120, 120, 140, 160, 200]` ms (`0.74 s` total), matching `assets/art/sg/sg_flower_bloom_flourish.sheet.json` frames `1..4` with `120 ms` for frame `0` (omitted by `px 1.4`); advance flourish frame index from cumulative elapsed time and settle cleanly to bloomed at `>= 0.74 s`. Reduced Motion continues to skip straight to settled bloom. | must |
| FR-12 | Keep all modified 9-slice UI textures seam-free in `test_sg_ui_9slice_contract.gd` and ensure `GrowButton` displays cleanly at its redesigned action-row height with zero bevel warping. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | **Palette & asset hygiene:** All new `px` recipes use only the locked 20-color Warm Garden Morning palette, binary alpha, deterministic repeat renders, and CC BY 4.0 provenance consistent with `CREDITS.md`. |
| NFR-2 | **Typed GDScript & no new deps:** Typed GDScript only, Godot 4.8 pinned, zero new addons/plugins/runtime dependencies, zero changes to simulation core or save schema. |
| NFR-3 | **Accessibility & I18N:** Maintain WCAG AA text contrast (`>= 4.5:1`, including `DestructiveButton` text), `>= 3:1` non-text boundary contrast, non-color state cues (`✓`/`○`, active tab icons, selection outlines), visible keyboard focus rings, Reduced Motion parity, externalized translation keys, and clean layout under +30% pseudo-localized strings. |
| NFR-4 | **Quality & verification gates:** Pass `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `godot --headless --path . --import`, `godot --headless --path . --quit-after 2`, Windows & Android exports, and 640×360 visual capture review. |
| NFR-5 | **Scope discipline:** Zero changes to audio assets/generator (`RM-11`), existing 24×24 icons or brand assets (`RM-12`), postcard vignette composition logic (`RM-13`), or `seed_sprout_motif` (`RM-15`). |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | `storybook_theme.tres` uses a `FontVariation` wrapping `res://assets/fonts/PixelifySans-Regular.ttf` with `liga=0` and `clig=0`; screenshots confirm `"flowers"`, `"flat"`, and `"filter"` render cleanly without `"A"`. | FR-1 |
| AC-2 | On 640×360, `HeroGarden` occupies `(16, 16, 312, 328)` and `Workbench` occupies `(336, 16, 288, 328)` within 16 px safe margins; both Cards and Sandbox use unified header `Prev`/`Next` navigation and a 2×4 tray (`<= 4` tiles centered on 1 row). | FR-2 |
| AC-3 | `compute_layout()` returns `cell_size == 64` for 3×3/4×4 grids and `cell_size == 32` for 5×5–7×7 grids inside the hero plot; pulses, locked markers, and hint pictograms render without fractional downscaling (`SeedNotePanel` pictogram `64×64`). | FR-3 |
| AC-4 | All new `px` recipes under `art/recipes/ui/` pass `px_validate`, render deterministically to `assets/art/ui/*.png` with 0 off-palette / 0 non-binary-alpha pixels, and new 9-slices pass uniform stretch-zone contract tests. | FR-4, NFR-1 |
| AC-5 | Zero stock Godot `VScrollBar` or raw `draw_rect`/`draw_arc` widgets remain in `GardenShedSlider`, `GardenShedToggle`, `BoardView`, or `PostcardsPage`; `SandboxPanel`, `ui_board_frame`, `ui_backdrop_desk`, `ui_icon_undo`, `ui_icon_reset`, `ui_postcard_row`, and `ui_stamp_locked` are wired; `ActiveTabMarker` `ColorRect` is removed. | FR-5 |
| AC-6 | Automated layout test verifies every interactive control in `SgPlayScene` has size `>= 44×44` and `>= 4 px` gap from siblings; `"Clear"`/`"Reset"` and headers show no clipping in screenshots or +30% pseudo-localized stress capture. | FR-6, NFR-3 |
| AC-7 | Garden Shed aligns all 3 slider track left edges, `"Borderless"` has clear spacing before the toggle, `SgShedSlider` leaves `KEY_UP`/`KEY_DOWN` for row focus traversal, shortcuts legend lists `Space`/`Ctrl+Z`/`H`/`Esc`/`F11`/`Alt+Enter`, `ResetConfirmButton` uses `DestructiveButton` (`>= 4.5:1` contrast), and dimmer opacity is `>= 0.65`. | FR-7, NFR-3 |
| AC-8 | With `0` load errors, `PostcardsErrorQueueRow` is hidden and 3 full postcard rows fit in view; `EntryBigIdea` wraps across up to 2 lines without truncating a 16-word sample. | FR-8 |
| AC-9 | Unit tests confirm `Space` triggers Grow and `Ctrl+Z` triggers Undo in Sandbox mode as well as Cards mode. | FR-9 |
| AC-10 | `SeedNotePanel` fits snugly at `320×176` with `64×64` pictogram, and `ErrorDetailLabel` wraps across 2 lines without mid-word truncation of fixture error copy. | FR-10 |
| AC-11 | Unit + contract tests verify `board_view_art.gd` flourish frame durations equal `[120, 120, 140, 160, 200]` ms synced to `sg_flower_bloom_flourish.sheet.json` (frame 0 = `120 ms`), advancing frames at exact cumulative boundaries `0/120/240/380/540/740 ms` and settling at `740 ms`. Reduced Motion skips directly to bloomed. | FR-11 |
| AC-12 | `test_sg_ui_9slice_contract.gd` passes across all existing and new UI 9-slice textures, and `GrowButton` shows zero bevel warping in live 640×360 captures. | FR-12 |
| AC-13 | Full verification gates pass (`gd-tools check --skip-test`, coverage `>= 80/70`, import, smoke, Windows + Android exports) and no out-of-scope audio, icon, brand, postcard-vignette, or core simulation files are modified. | NFR-2, NFR-4, NFR-5 |

## Edge Cases

- **Cards with `<= 4` available tiles** (e.g., Card 1–6) center cleanly in a single row inside the 2×4 tray container without leaving awkward empty grid cells misaligned.
- **Sandbox switching** preserves board state while swapping `ui_board_frame` ↔ `ui_sandbox_frame` and `HeaderPanel` ↔ `SandboxPanel`, hiding `Seed note`, and keeping `Prev`/`Next` seed controls inside the unified header.
- **Zero vs non-zero error queue:** `PostcardsErrorQueueRow` is hidden when empty and reappears cleanly with focus access when `>= 1` load error exists.
- **Long titles / +30% pseudo-localization:** Header titles, `"Borderless"`/`"Windowed"`, slider labels, `EntryBigIdea`, and `ErrorDetailLabel` wrap/clip gracefully with tooltips instead of colliding into neighboring controls.
- **Reduced Motion ON:** Bloom flourish skips straight to settled bloom, wobble/pulse motion stays discrete, and non-color indicators remain clear.
- **Small / empty `sg_flower_bloom_flourish` frame array:** Helper safely handles frame lookup bounds without negative/out-of-range indexing.
- **Keyboard focus traversal:** `Up`/`Down` moves between Garden Shed rows cleanly, `Left`/`Right`/`Home`/`End` adjusts sliders, `Tab`/`Shift+Tab` stays trapped inside active overlays (`SeedNotePanel`, `ErrorOverlay`, `GardenShedPage`, `PostcardsPage`).
- **Windows vs Android safe areas:** Essential interactive UI stays strictly within the `16 px` margin on `640×360`; `DisplayAdapter` / `F11` / `Alt+Enter` behavior remains unchanged.
- **CHANGELOG release guard:** Post-`v0.1.0` entries live under `[0.1.0]` until version bump (no `## [Unreleased]`, matching `tests/test_release_workflow.gd`).

## Dependencies

- **Tracks:** `20261222-signal-garden-pixel-art-rework` (RM-9, complete & archived at `afe055a`).
- **External:** Local Godot 4.8, `gd-tools 1.0.0`, `gdtoolkit 4.8.0`, and `px` MCP tools for authoring/rendering new UI chrome recipes.

## Open Questions & Assumptions

- **Assumption:** `sg_flower_bloom_flourish.sheet.json` is not a Godot resource exported automatically by `export_filter="all_resources"`, so runtime durations live as a typed constant array in `board_view_art.gd` (`[120, 120, 140, 160, 200]` ms) locked by a contract test reading the committed `.sheet.json` directly.
- **Assumption:** `RM-16` is folded into this track and moved to `Dropped` in `conductor/roadmap.md` with reason `folded into track 20261225-hero-board-play-ui-redesign (RM-10)` during roadmap linking.
- **Assumption:** Existing `tests/test_sg_theme_contract.gd` font assertion will be updated to inspect `FontVariation.base_font` and `opentype_features`, and `ui_btn_grow_*` margins/size will keep `test_sg_ui_9slice_contract.gd` strictly seam-free.
- **Assumption:** `CREDITS.md` requires no new third-party entries because all new UI textures are original `px` assets (CC BY 4.0).

## References

- `docs/ART_SOUND_EVALUATION.md` (Sections 5 & 6 — UI Evaluation & Hero-Board Redesign Proposal)
- `conductor/product-guidelines.md` (Storybook Garden identity, accessibility, shortcuts legend, No Generic Chrome rule)
- `conductor/archive/20261222-signal-garden-pixel-art-rework/review.md` (RM-16 origin and `px 1.4` frame-0 limitation)
- `conductor/roadmap.md` (RM-10, RM-16)
