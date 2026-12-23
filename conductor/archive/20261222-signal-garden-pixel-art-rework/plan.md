# Rework Signal Garden Pixel-Art Recipes for Readability, Seam-Free 9-Slices, and Animation - Implementation Plan

> **Branch:** `fix/20261222-signal-garden-pixel-art-rework`
> **Base:** `main` @ `b694bfd08c704461bc61cd45c3f9dd47d0fa12ef`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: P0 gameplay readability and bloom animation

- **Goal:** P0 gameplay recipes (`sg_source_light`, `sg_tile_gate`,
  `sg_tile_filter`, `sg_flower_base`, `sg_flower_accumulated`,
  `sg_flower_bloomed`, `sg_flower_bloom_flourish`) are reworked and rendered
  with passing contrast, port-alignment, noise, and bloom-animation contracts.
- **Depends on:** none
- **Covers:** FR-1, FR-2, FR-3, FR-7, FR-8, FR-9, NFR-1, NFR-2, NFR-3, NFR-4, NFR-6, AC-1, AC-2, AC-3, AC-7, AC-8, AC-9
- **Touches:** `art/recipes/sg/sg_source_light.px.json`, `art/recipes/sg/sg_tile_gate.px.json`, `art/recipes/sg/sg_tile_filter.px.json`, `art/recipes/sg/sg_flower_base.px.json`, `art/recipes/sg/sg_flower_accumulated.px.json`, `art/recipes/sg/sg_flower_bloomed.px.json`, `art/recipes/sg/sg_flower_bloom_flourish.px.json`, `assets/art/sg/sg_source_light.png`, `assets/art/sg/sg_tile_gate.*`, `assets/art/sg/sg_tile_filter.*`, `assets/art/sg/sg_flower_base.png`, `assets/art/sg/sg_flower_accumulated.*`, `assets/art/sg/sg_flower_bloomed.png`, `assets/art/sg/sg_flower_bloom_flourish.*`, `tests/test_sg_art_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** bbeb20e
- **Evidence:** conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-1.md

- [x] **P1.T1: Add failing baseline contracts for light contrast, gate port alignment, filter noise, and bloom progression/timing** - covers: FR-8, AC-8
- [x] **P1.T2: Redesign `sg_source_light`, `sg_tile_gate`, and `sg_tile_filter` recipes and render/inspect updated PNG/sheets** - covers: FR-1, FR-2, FR-7, FR-9, AC-1, AC-2, AC-7, AC-9
- [x] **P1.T3: Rework the flower set and 5-frame bud-anticipation bloom sequence, update exact bloom contracts, and render/inspect updated PNG/sheets** - covers: FR-3, FR-7, FR-8, FR-9, AC-3, AC-7, AC-8, AC-9

## Phase 2: Remaining tile, VFX, and marker polish

- **Goal:** The remaining P1 tile recipes and VFX/marker recipes are reworked
  and validated for distinct silhouettes, aligned ports, contrast anchors, and
  pixel hygiene without changing frame IDs or counts.
- **Depends on:** none
- **Covers:** FR-2, FR-4, FR-7, FR-8, FR-9, NFR-1, NFR-2, NFR-3, NFR-4, NFR-6, AC-2, AC-4, AC-7, AC-8, AC-9
- **Touches:** `art/recipes/sg/sg_tile_straight.px.json`, `art/recipes/sg/sg_tile_elbow.px.json`, `art/recipes/sg/sg_tile_splitter.px.json`, `art/recipes/sg/sg_tile_bridge.px.json`, `art/recipes/sg/sg_tile_delay.px.json`, `art/recipes/sg/sg_tile_valve.px.json`, `art/recipes/sg/sg_pulse_light.px.json`, `art/recipes/sg/sg_bloom_glow.px.json`, `art/recipes/sg/sg_blocked_puff.px.json`, `art/recipes/sg/sg_locked_marker.px.json`, `art/recipes/sg/sg_blocked_cell.px.json`, `assets/art/sg/sg_tile_straight.*`, `assets/art/sg/sg_tile_elbow.*`, `assets/art/sg/sg_tile_splitter.*`, `assets/art/sg/sg_tile_bridge.*`, `assets/art/sg/sg_tile_delay.*`, `assets/art/sg/sg_tile_valve.*`, `assets/art/sg/sg_pulse_light.*`, `assets/art/sg/sg_bloom_glow.*`, `assets/art/sg/sg_blocked_puff.*`, `assets/art/sg/sg_locked_marker.png`, `assets/art/sg/sg_blocked_cell.png`, `tests/test_sg_art_hygiene.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** e9468ec
- **Evidence:** conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-2.md

- [x] **P2.T1: Add `tests/test_sg_art_hygiene.gd` baseline contracts for tile port bands/distinctness, VFX contrast, frame counts, and isolated-pixel noise** - covers: FR-8, AC-8
- [x] **P2.T2: Rework passive/stateful tile recipes onto wood/stone-rimmed plates with aligned ports and render/inspect updated PNG/sheets** - covers: FR-2, FR-7, FR-9, AC-2, AC-7, AC-9
- [x] **P2.T3: Rework VFX/marker recipes with dark contrast anchors and faceted marker shading, complete hygiene contracts, and render/inspect updated PNG/sheets** - covers: FR-4, FR-7, FR-8, FR-9, AC-4, AC-7, AC-8, AC-9

## Phase 3: UI 9-slice surfaces, theme margins, and docs

- **Goal:** Every in-scope UI 9-slice texture has soft storybook corners and
  seam-free uniform stretch zones, `storybook_theme.tres` margins match the new
  recipes, and contracts/docs/visual evidence are complete with no unrelated
  theme or UI behavior changes.
- **Depends on:** none
- **Covers:** FR-5, FR-6, FR-7, FR-8, FR-9, NFR-1, NFR-2, NFR-3, NFR-4, NFR-5, NFR-6, AC-5, AC-6, AC-7, AC-8, AC-9, AC-10
- **Touches:** `art/recipes/ui/ui_panel_storybook.px.json`, `art/recipes/ui/ui_tray_frame.px.json`, `art/recipes/ui/ui_card_header.px.json`, `art/recipes/ui/ui_seed_note.px.json`, `art/recipes/ui/ui_frame_completion.px.json`, `art/recipes/ui/ui_frame_error.px.json`, `art/recipes/ui/ui_sandbox_frame.px.json`, `art/recipes/ui/ui_btn_*.px.json`, `art/recipes/ui/ui_tab_*.px.json`, `art/recipes/ui/ui_slot_*.px.json`, `assets/art/ui/ui_panel_storybook.png`, `assets/art/ui/ui_tray_frame.png`, `assets/art/ui/ui_card_header.png`, `assets/art/ui/ui_seed_note.png`, `assets/art/ui/ui_frame_completion.png`, `assets/art/ui/ui_frame_error.png`, `assets/art/ui/ui_sandbox_frame.png`, `assets/art/ui/ui_btn_*.png`, `assets/art/ui/ui_tab_*.png`, `assets/art/ui/ui_slot_*.png`, `common/ui/storybook_theme.tres`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_ui_9slice_contract.gd`, `CHANGELOG.md`, `CREDITS.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** d3cd844
- **Evidence:** conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-3.md

- [x] **P3.T1: Add failing `tests/test_sg_ui_9slice_contract.gd` baseline checks for stretch-zone uniformity, corner-only ornaments, and preserved state counts/sizes** - covers: FR-8, AC-8
- [x] **P3.T2: Rework all in-scope UI 9-slice recipes to soft storybook corners with uniform stretch bands, render PNGs, and inspect stretched seam examples** - covers: FR-5, FR-7, FR-9, AC-5, AC-7, AC-9
- [x] **P3.T3: Align `storybook_theme.tres` `texture_margin_*` values (including 12px `ui_panel_storybook` margins), update theme/9-slice contracts, and keep all other theme properties unchanged** - covers: FR-6, FR-8, AC-6, AC-8
- [x] **P3.T4: Update `CHANGELOG.md`/`CREDITS.md` if affected and record final visual evidence plus scope/diff audit for the complete track** - covers: FR-9, NFR-5, NFR-6, AC-9, AC-10

## Phase R1: Review Fixes

- **Goal:** Resolve review findings F1–F5 (document all Phase 1/2/3 changes in `CHANGELOG.md`; replace the tautological bloom frame-0 assertion with explicit committed `px 1.4` metadata assertions; remove the stray disabled-Grow corner mark and re-render; strengthen 9-slice contracts to check all four soft corners and multiple ornament accent families).
- **Depends on:** Phase 3
- **Covers:** F1, F2, F3, F4, F5
- **Touches:** `CHANGELOG.md`, `tests/test_sg_art_contract.gd`, `art/recipes/ui/ui_btn_grow_disabled.px.json`, `assets/art/ui/ui_btn_grow_disabled.png`, `tests/test_sg_ui_9slice_contract.gd`, `conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-R1.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** b3571ae
- **Evidence:** conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-R1.md

- [x] **R1.T1: Resolve review findings F1–F5** - covers: F1, F2, F3, F4, F5
