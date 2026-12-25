# Redesign the 640×360 Play UI Around a Hero Garden Board and Compact Storybook Workbench — Implementation Plan

> **Branch:** `feat/20261225-hero-board-play-ui-redesign`
> **Base:** `main` @ `afe055a3ed7d4ad4887994543077be22f86bb397`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Author Missing `px` UI Chrome Assets & Storybook Theme Foundation

- **Goal:** Author and validate the missing `px` UI chrome recipes/PNGs (20-color palette, binary alpha, seam-free 9-slices), disable Pixelify Sans `liga`/`clig` ligatures via `FontVariation`, add themed `VScrollBar`/`HScrollBar` and `DestructiveButton` styles, verify `GrowButton` 9-slice integrity at its compact action-row height, and update theme/9-slice contracts.
- **Depends on:** none
- **Covers:** FR-1, FR-4, FR-12, NFR-1, NFR-3, AC-1, AC-4, AC-12
- **Touches:** `art/recipes/ui/*`, `assets/art/ui/*`, `common/ui/storybook_theme.tres`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_ui_9slice_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P1.T1: Author and render missing `px` UI chrome recipes** — covers: FR-4, NFR-1
  - [x] **P1.T1.1: Scrollbar, slider, and toggle assets** (`ui_scroll_track`, `ui_scroll_grabber`, `ui_slider_track`, `ui_slider_fill`, `ui_slider_thumb`, `ui_toggle_off`, `ui_toggle_on`)
  - [x] **P1.T1.2: Destructive button state set** (`ui_btn_destructive_{normal,hover,pressed,focus,disabled}` with warm terracotta ramp and WCAG AA `>= 4.5:1` text contrast)
  - [x] **P1.T1.3: Board frame, desk backdrop, postcard row, and locked stamp** (`ui_board_frame`, `ui_backdrop_desk`, `ui_postcard_row`, `ui_stamp_locked`)
  - [x] **P1.T1.4: Audit/adjust `ui_btn_grow_*` 9-slice geometry if needed** so fixed `44–48 px` hero CTA height never warps bevel rows; run `px_validate` and confirm deterministic repeat renders
- [x] **P1.T2: Update `common/ui/storybook_theme.tres` font and chrome styles** — covers: FR-1, FR-4, FR-12, NFR-3
  - [x] **P1.T2.1: Wrap `PixelifySans-Regular.ttf` in a `FontVariation` disabling `liga` and `clig`** as `default_font`
  - [x] **P1.T2.2: Add `VScrollBar`/`HScrollBar` and `DestructiveButton` theme entries** using the new textures
  - [x] **P1.T2.3: Verify `ui_btn_grow_*` margins and `GrowButton` layout tokens** keep `>= 44×44` targets and zero bevel warping
- [x] **P1.T3: Update theme and 9-slice contract tests** — covers: AC-1, AC-4, AC-12
  - [x] **P1.T3.1: Update `test_sg_theme_contract.gd`** for `FontVariation.base_font` + `opentype_features`, `VScrollBar`, `HScrollBar`, and `DestructiveButton` (including WCAG AA contrast assertion)
  - [x] **P1.T3.2: Extend `test_sg_ui_9slice_contract.gd`** to verify all new 9-slice UI textures for uniform stretch zones, soft corners, binary alpha, and 20-color palette compliance

**Result:** verified
**Checkpoint:** cd7ea78
**Evidence:** conductor/tracks/20261225-hero-board-play-ui-redesign/verification/phase-1.md

## Phase 2: Board Scaling, Integer Pixel Alignment & RM-16 Bloom Flourish Playback

- **Goal:** Upgrade `SgBoardView` to compute exact integer cell scales (`2×` `64×64` for 3×3/4×4, `1×` `32×32` for 5×5–7×7) inside the hero plot, render pulses/markers at crisp integer scales, replace procedural frame drawing with `ui_board_frame`/`ui_sandbox_frame`, and honor per-frame bloom flourish durations `[120, 120, 140, 160, 200]` ms synced to `sg_flower_bloom_flourish.sheet.json` (`RM-16`).
- **Depends on:** Phase 1
- **Covers:** FR-3, FR-11, NFR-2, AC-3, AC-11
- **Touches:** `games/signal_garden/ui/board_view_art.gd`, `games/signal_garden/ui/board_view_painter.gd`, `games/signal_garden/ui/board_view_snapshot.gd`, `games/signal_garden/ui/board_view.gd`, `tests/test_sg_board_view.gd`, `tests/test_sg_art_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P2.T1: Add failing tests for integer scaling and RM-16 per-frame flourish durations** — covers: FR-3, FR-11, AC-3, AC-11
  - [x] **P2.T1.1: Assert `compute_layout()` integer zoom** (`64×64` on 3×3/4×4, `32×32` on 5×5–7×7) and native/integer pulse and marker draw rects
  - [x] **P2.T1.2: Assert flourish durations `[120, 120, 140, 160, 200]` ms**, frame stepping at `0/120/240/380/540/740 ms`, settlement at `740 ms`, Reduced Motion skip, and metadata sync against `assets/art/sg/sg_flower_bloom_flourish.sheet.json`
- [x] **P2.T2: Implement integer scaling and textured board framing in `board_view*.gd`** — covers: FR-3, FR-5, NFR-2
  - [x] **P2.T2.1: Update `board_view_art.gd` and `board_view_snapshot.gd`** to support `2×` starter scaling inside the `296×260` hero plot and expose `is_sandbox` frame variant
  - [x] **P2.T2.2: Replace procedural `draw_rect`/`draw_circle` frame drawing in `board_view_painter.gd`** with 9-sliced `ui_board_frame.png` / `ui_sandbox_frame.png` and draw pulses/locked markers without fractional downscaling
- [x] **P2.T3: Implement per-frame bloom flourish timing (`RM-16`)** — covers: FR-11, AC-11
  - [x] **P2.T3.1: Add `FLOURISH_FRAME_DURATIONS_MS` and cumulative lookup helper** (`[120, 120, 140, 160, 200]` ms, total `740 ms`) with bounds safety in `board_view_art.gd`
  - [x] **P2.T3.2: Update `SgBoardView.FlourishVisual`, `advance_visual_time()`, and frame index selection** in `board_view.gd` / `board_view_painter.gd` to use cumulative per-frame durations while preserving Reduced Motion instant-bloom

**Result:** verified
**Checkpoint:** 3e4c939
**Evidence:** conductor/tracks/20261225-hero-board-play-ui-redesign/verification/phase-2.md

## Phase 3: Hero-Board 640×360 Play Scene, Sandbox Shortcuts & Overlays

- **Goal:** Rebuild `SgPlayScene` into the Option A 8 px-grid layout (left Hero Garden `312×328` + right Workbench `288×328`), wire `ui_backdrop_desk`, `SandboxPanel`, `ui_icon_undo`, `ui_icon_reset`, unified header `Prev`/`Next`, 2×4 tray (`<= 4` tiles centered on 1 row, `>= 4 px` gaps), remove duplicate `ActiveTabMarker`, enable Sandbox `Space`/`Ctrl+Z` shortcuts, tighten `SeedNotePanel`, and wrap `ErrorDetailLabel`.
- **Depends on:** Phase 2
- **Covers:** FR-2, FR-5, FR-6, FR-9, FR-10, NFR-2, NFR-3, AC-2, AC-5, AC-6, AC-9, AC-10
- **Touches:** `games/signal_garden/ui/play_scene*.gd`, `games/signal_garden/ui/play_scene.tscn`, `common/i18n/sg_strings.*`, `tests/test_sg_play_scene.gd`, `tests/test_ui_lint_policy.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified

- [x] **P3.T1: Rebuild playfield geometry to Option A Hero Garden + Workbench** — covers: FR-2, FR-5, FR-6, AC-2, AC-5, AC-6
  - [x] **P3.T1.1: Replace flat `Background` `ColorRect` with `ui_backdrop_desk.png`** and place Hero Garden at `(16, 16, 312, 328)` with floating wooden sign header (unified `Prev`/`Next`, title, counter), centered `SgBoardView` plot (`296×260`), and calm bottom status strip
  - [x] **P3.T1.2: Lay out right Workbench at `(336, 16, 288, 328)`** with mode/shell nav row (`>= 4 px` gap), Goal/Completion card (swapping `HeaderPanel` ↔ `SandboxPanel`), 2×4 `GridContainer` tray (`<= 4` tiles centered on 1 row, `>= 4 px` gaps), context row (`Turn`, `Remove`, `Valve`/`Filter`), and primary action row (`Grow` + icon `Undo` + icon `Reset`/`Clear` + `Seed note`, hidden in Sandbox)
  - [x] **P3.T1.3: Remove duplicate `ActiveTabMarker` `ColorRect`** and fix button padding so `"Clear"`/`"Reset"` and headers never clip
- [x] **P3.T2: Enable Sandbox shortcuts and tighten overlays** — covers: FR-9, FR-10, AC-9, AC-10
  - [x] **P3.T2.1: Enable `Space` (Grow) and `Ctrl+Z` (Undo) in Sandbox mode** inside `play_scene_focus.gd` and verify focus-chain order matches the redesigned layout
  - [x] **P3.T2.2: Resize `SeedNotePanel` to `320×176` centered** with integer `64×64` (2×) tile pictogram
  - [x] **P3.T2.3: Wrap `ErrorDetailLabel` across 2 lines** (`AUTOWRAP_WORD_SMART`) and deemphasize raw `.json` filenames
- [x] **P3.T3: Update play scene and UI lint contract tests** — covers: AC-2, AC-5, AC-6, AC-9, AC-10
  - [x] **P3.T3.1: Add/update assertions in `test_sg_play_scene.gd`** for Option A rects, safe margins, `>= 44×44` hit targets, `>= 4 px` gaps, 1-row centering for `<= 4` tray tiles, `SandboxPanel` switching, Sandbox `Space`/`Ctrl+Z`, `SeedNotePanel` `320×176` + `64×64`, and wrapped `ErrorDetailLabel`
  - [x] **P3.T3.2: Verify `test_ui_lint_policy.gd`** passes with no stock chrome or raw `ColorRect` markers

**Result:** verified
**Checkpoint:** fb1a60d
**Evidence:** conductor/tracks/20261225-hero-board-play-ui-redesign/verification/phase-3.md

## Phase 4: Garden Shed, Postcards Chrome, Visual Captures & Final Gates

- **Goal:** Upgrade Garden Shed layout, storybook slider/toggle textures, `KEY_UP`/`KEY_DOWN` row traversal, shortcuts legend, `DestructiveButton` styling, and dimmer opacity; fix Postcards chrome (hide empty error row, themed `VScrollBar`, `ui_postcard_row`, `ui_stamp_locked`, 2-line `EntryBigIdea`); update `CHANGELOG.md` under `[0.1.0]`; and capture/inspect all fresh 640×360 visual states including +30% pseudo-localized stress pass.
- **Depends on:** Phase 3
- **Covers:** FR-5, FR-7, FR-8, NFR-3, NFR-4, NFR-5, AC-5, AC-7, AC-8, AC-13
- **Touches:** `games/signal_garden/ui/garden_shed_*.gd`, `games/signal_garden/ui/postcards_page*.gd`, `common/i18n/sg_strings.*`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`, `tests/test_mvp_qa_sweep.gd`, `CHANGELOG.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified

- [x] **P4.T1: Upgrade Garden Shed layout, custom controls, and ergonomics** — covers: FR-5, FR-7, NFR-3, AC-5, AC-7
  - [x] **P4.T1.1: Align audio slider labels (`116 px` min width, `clip_text` + tooltip)** and widen `SgShedToggle.STATE_WIDTH` to `96 px` with `8 px` gap + `clip_text`
  - [x] **P4.T1.2: Replace raw `draw_rect` rendering in `SgShedSlider` and `SgShedToggle`** with the new `px` textures, mouse-hover states, and non-color `✓`/`○` toggle indicator
  - [x] **P4.T1.3: Free `KEY_UP`/`KEY_DOWN` in `SgShedSlider._handle_key`**, add the keyboard shortcuts legend (`Space`, `Ctrl+Z`, `H`, `Esc`, `F11`/`Alt+Enter`) using externalized keys in `common/i18n/sg_strings.csv`, declutter header row, raise dimmer opacity to `>= 0.65`, and style `ResetConfirmButton` as `DestructiveButton`
- [x] **P4.T2: Upgrade Postcards scrapbook chrome** — covers: FR-5, FR-8, NFR-3, AC-5, AC-8
  - [x] **P4.T2.1: Hide `PostcardsErrorQueueRow` when error count is `0`** (reclaiming 52 px so 3 full postcards fit cleanly) and ensure focus updates when errors appear
  - [x] **P4.T2.2: Replace wireframe `EntryRow` and anti-aliased `draw_arc` `LockedStamp`** with `ui_postcard_row.png` and `ui_stamp_locked.png`, relying on themed `VScrollBar`
  - [x] **P4.T2.3: Enable 2-line `EntryBigIdea` wrapping** (`AUTOWRAP_WORD_SMART`, `max_lines_visible = 2`) with adjusted row height
- [x] **P4.T3: Update Garden Shed, Postcards, and QA sweep tests + changelog** — covers: AC-7, AC-8, AC-13
  - [x] **P4.T3.1: Update `test_garden_shed_page.gd`, `test_sg_postcards_page.gd`, and `test_mvp_qa_sweep.gd`** covering slider alignment, toggle width, `KEY_UP`/`KEY_DOWN` traversal, shortcuts legend, `DestructiveButton`, hidden empty error row, 2-line Big Idea wrap, and scope discipline
  - [x] **P4.T3.2: Record RM-10 + RM-16 changes in `CHANGELOG.md` under `[0.1.0]`** (no `## [Unreleased]`, matching `test_release_workflow.gd`)
- [x] **P4.T4: Capture and visually inspect all 640×360 screenshots** — covers: NFR-3, NFR-4, AC-1, AC-2, AC-6, AC-7, AC-8, AC-10, AC-12
  - [x] **P4.T4.1: Save fresh 640×360 captures to `.conductor/evidence/phase-4/`** (Cards 7×7, Cards 3×3/4×4 2× zoom, mid-tick playback/bloom flourish, Completion banner, Sandbox, Garden Shed, Reset confirm, Postcards, Seed note, Error queue, Reduced Motion, Signal Labels ON, +30% pseudo-localized stress pass)
  - [x] **P4.T4.2: Verify zero clipped labels, zero ligature bugs, zero stock chrome, and zero out-of-scope file edits** (`RM-11`, `RM-12`, `RM-13`, `RM-15`, sim core, save schema)

**Result:** verified
**Checkpoint:** da5b158
**Evidence:** conductor/tracks/20261225-hero-board-play-ui-redesign/verification/phase-4.md

## Phase R1: Review Fixes

- **Goal:** Resolve review findings H1, H2, H3, H4, M1, M2, M3, L1, L2, L4, and L5, add regression tests for every live-layout label defect, and capture fresh 640×360 screenshots confirming every fix.
- **Depends on:** Phase 4
- **Covers:** H1, H2, H3, H4, M1, M2, M3, L1, L2, L4, L5
- **Touches:** `games/signal_garden/ui/play_scene_builder.gd`, `games/signal_garden/ui/play_scene_refresh.gd`, `games/signal_garden/ui/garden_shed_page.gd`, `games/signal_garden/ui/postcards_page.gd`, `tests/test_sg_play_scene.gd`, `tests/test_sg_ui_9slice_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && C:\Godot\godot_console.exe --headless --path . --import && C:\Godot\godot_console.exe --headless --path . --quit-after 2`
- **Status:** verified

- [x] **R1.T1: Fix High/Medium play scene layout regressions (H1–H4, M1, M2)** — covers: H1, H2, H3, H4, M1, M2
- [x] **R1.T2: Apply Low cleanups (L1, L2, L4) and add live-layout assertions (L5)** — covers: L1, L2, L4, L5
- [x] **R1.T3: Re-capture and visually inspect updated 640×360 screenshots (M3)** — covers: M3

**Result:** verified
**Checkpoint:** 1ad5da7
**Evidence:** conductor/tracks/20261225-hero-board-play-ui-redesign/verification/phase-R1.md
