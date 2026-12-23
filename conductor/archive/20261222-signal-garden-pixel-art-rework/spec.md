# Rework Signal Garden Pixel-Art Recipes for Readability, Seam-Free 9-Slices, and Animation - Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Rework the Signal Garden gameplay and UI pixel-art recipes identified as P0/P1
in the v0.1.0 art evaluation, regenerate their PNG assets through the `px`
pipeline, and strengthen the art/theme contract tests so these defects cannot
return. The track stays inside the existing 20-color Warm Garden Morning
palette and excludes brand/icon work (RM-12), UI layout and behavior work
(RM-10), and palette/tile-scale exploration (RM-15).

## Problem / Motivation

The v0.1.0 audit grades Signal Garden pixel art **C+ (68/100)**. Several
gameplay sprites are hard to read or visually broken: `sg_source_light` has no
dark outline and only **1.39:1** contrast against `CREAM`; `sg_tile_gate`'s
active frame changes architecture and shifts its East port; `sg_tile_filter`
contains **352 isolated checkerboard pixels**; and `sg_flower_bloom_flourish`
pops back to a soil seed instead of continuing from the existing bud. UI
9-slice frames, buttons, tabs, and slots also smear ornaments or bevels across
stretched regions, and the current tests do not catch these defects.

Players feel this as muddy signal readability, noisy tiles, and warped panel
edges. If left unfixed, RM-10 would build a redesigned UI on top of broken
9-slice art.

## Goals & Success Metrics

- **Goal:** Every P0/P1 gameplay recipe and every UI 9-slice surface in scope is
  readable, contrast-compliant, seam-free, palette-disciplined, and covered by
  executable contracts.
- **Metric:** All changed recipes pass `px_validate`, binary-alpha/20-color
  checks, pixel-hygiene/contrast checks, and 9-slice stretch-zone checks; the
  full configured test/coverage gate passes.
- **Metric:** Visual review shows exact 1:1 pixel inspection of every changed
  sprite/sheet and seam-free rendering of every changed 9-slice texture at
  typical control sizes.

## Scope

### In Scope

- **P0/P1 gameplay recipes:** `sg_source_light`, `sg_tile_gate` (both frames),
  `sg_tile_filter`, `sg_tile_valve`, `sg_tile_straight`, `sg_tile_elbow`,
  `sg_tile_splitter`, `sg_tile_bridge`, `sg_tile_delay`, `sg_flower_base`,
  `sg_flower_accumulated`, `sg_flower_bloomed`, `sg_flower_bloom_flourish`,
  `sg_pulse_light`, `sg_bloom_glow`, `sg_blocked_puff`, `sg_locked_marker`,
  and `sg_blocked_cell`.
- **UI 9-slice surfaces:** `ui_panel_storybook`, `ui_tray_frame`,
  `ui_card_header`, `ui_seed_note`, `ui_frame_completion`, `ui_frame_error`,
  `ui_sandbox_frame`, `ui_btn_grow_*`, `ui_btn_primary_*`,
  `ui_btn_secondary_*`, `ui_tab_*`, and `ui_slot_*`.
- Soft rounded storybook corners, corner-only ornaments, uniform stretch zones,
  and flat center fills for every in-scope 9-slice texture.
- Coordinating `storybook_theme.tres` `texture_margin_*` values only where the
  revised art requires it, including updating the expected
  `ui_panel_storybook` margin contract.
- Regenerating PNGs and sheet metadata for changed recipes through `px`.
- Adding/updating automated pixel-hygiene, contrast, port-alignment, animation,
  and 9-slice stretch-zone contract tests.
- Updating affected docs (`CHANGELOG.md`, `CREDITS.md` only if attribution
  changes, and Conductor track artifacts).

### Out of Scope

- RM-10 UI redesign: hero-board layout, typography/ligature fixes, VScrollBar
  theme styles, DestructiveButton, Garden Shed/Postcards/overlay layout,
  keyboard/focus/shortcut behavior, and procedural-draw replacement.
- RM-12 brand/icon work: all `ui_icon_*` redesigns, wordmark, app icon, and
  boot splash.
- RM-15: stale boot motif retirement, optional 20→24 palette expansion, and
  larger-tile art direction.
- RM-11 audio, RM-13 postcard vignettes, RM-14 human validation/release gates.
- Gameplay, simulation, card, save, input, or UI behavior changes.
- New third-party art or runtime dependencies.

## Bug Details

- **Reproduction steps:**
  1. Inspect the v0.1.0 recipes/renders listed in the evaluation report at
     native resolution, including `sg_source_light.png`,
     `sg_tile_gate.sheet.png`, `sg_tile_filter.sheet.png`, and
     `sg_flower_bloom_flourish.sheet.png`.
  2. Place/observe those tiles in a 7×7 card or open the affected UI overlays.
  3. Run the existing art/theme contract suite against v0.1.0.
- **Expected behavior:** Light/source/VFX art has clear dark contrast anchors
  (`>=3:1` on `CREAM`); gate active/closed ports align; filter has no noisy
  pixel burst; bloom animation continues smoothly from the existing bud to a
  bloomed flower and sparkle; every UI 9-slice stretches without ornament or
  bevel smearing; contract tests fail on regressions.
- **Actual behavior:** Light source/VFX wash out; gate active frame shifts its
  East port (`y=9..12` vs `12..19`); filter has 352 isolated pixels; flourish
  restarts at a tiny soil seed with flat 160 ms pacing; multiple UI 9-slices
  smear ornaments/bevels; existing tests pass because they do not assert these
  properties.
- **Root-cause hypothesis:** Recipe geometry/noise/outline decisions and
  non-uniform 9-slice stretch bands; theme margins mismatched to recipe
  corners; bloom contract test encodes the old soil-start behavior; contract
  coverage lacks contrast, iso-pixel, port-band, and stretch-zone assertions.
- **Regression test:** New/updated contracts in `test_sg_art_contract.gd` and
  `test_sg_theme_contract.gd` must fail against v0.1.0 recipes and pass after
  the rework.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | `sg_source_light` matches the housing footprint/visual weight of `sg_source_water`, includes a dark `INK`/`BARK` outline, uses no Water-channel pixels, and achieves `>=3:1` contrast against `CREAM`. | must |
| FR-2 | `sg_tile_gate` active frame remains coherent with its closed frame and aligns all ports on the `12..19` band; `sg_tile_filter` has `<10` isolated pixels with distinct Water/Light emblems; `sg_tile_valve` shares a continuous mechanical housing across open/closed frames; passive tiles use recessed wood/stone-rimmed plates, clean silhouette noise, and remain pairwise distinct. | must |
| FR-3 | Flower art is readable and continuous: `sg_flower_base` gains sepal contrast while preserving its neutral fixture contract; `sg_flower_accumulated` uses crisp channel pips with no green inner ring; `sg_flower_bloomed` softens the glare; `sg_flower_bloom_flourish` uses 5 frames (`anticipation`, `crack`, `open_overshoot`, `settle`, `sparkle`) with durations `[120, 120, 140, 160, 200]` ms, starts from the existing bud, settles to an exact match of `sg_flower_bloomed`, and adds clean attached gold sparkles. | must |
| FR-4 | VFX/markers are readable: `sg_pulse_light`, `sg_bloom_glow`, and `sg_blocked_puff` gain dark contrast anchors (`>=3:1` against `CREAM` where applicable), `sg_locked_marker` aligns to the brass lock visual language, and `sg_blocked_cell` uses directional faceted shading; existing frame IDs/counts and durations `>=120` ms are preserved. | must |
| FR-5 | Every in-scope UI 9-slice texture uses soft storybook rounded corners, confines ornaments/details to unstretched corners, has pixel-identical horizontal and vertical stretch bands, and has a flat single-color center; all state counts and minimum `44×44` texture dimensions are preserved, and the baked Grow medallion remains present if kept in the recipe. | must |
| FR-6 | `common/ui/storybook_theme.tres` `texture_margin_*` values match the revised recipe margins for every changed stylebox; `ui_panel_storybook` adopts the clean `12 px` corner pattern; no unrelated theme styles, colors, font, or behavior change. | must |
| FR-7 | All changes originate in `.px.json` recipes and are rendered through `px`; outputs remain `32×32` gameplay frames, `24×24` untouched icons, binary alpha, palette-only `main.0..19` within the unchanged 20-color palette, and regenerated sheets match their `.sheet.json`/`.sheet.meta.json` metadata. | must |
| FR-8 | Automated tests cover pixel contrast, isolated-pixel noise, tile port alignment, bloom frame progression/timing, palette/alpha hygiene, and 9-slice stretch-zone uniformity; updated tests must fail against the v0.1.0 baseline and pass after implementation. | must |
| FR-9 | Visual evidence records native-resolution inspection of every changed recipe/sheet and each changed 9-slice texture in representative stretched sizes; any residual visual limitation is documented in the phase evidence. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Stay on Godot 4.8, typed GDScript tests, and the existing `px` MCP pipeline; no new runtime dependencies, paid tools, or third-party assets. |
| NFR-2 | Preserve existing public runtime expectations: 32×32 gameplay frames, frame IDs/counts (except the approved bloom sequence), `>=120 ms` animation frames, `>=44×44` interactive textures, and all gameplay/save/card behavior. |
| NFR-3 | Maintain the accessibility baseline: channel identity is color + shape/icon, essential boundaries and light/glow graphics meet `>=3:1` contrast, and no rapid flashing is introduced. |
| NFR-4 | The full configured verification gate must pass: `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `godot --headless --path . --import`, smoke check, and visual evidence. |
| NFR-5 | Keep the diff bounded to art recipes, rendered assets, contract tests, minimal theme-margin updates, and required documentation/track artifacts; no unrelated UI/audio code changes. |
| NFR-6 | All artwork remains original CC BY 4.0 project art; existing attribution records remain accurate. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Automated contrast check reports `>=3:1` against `CREAM` for `sg_source_light`, `sg_pulse_light`, `sg_bloom_glow`, and `sg_tile_gate[active]`; `sg_source_light` has a dark outline and no Water-channel pixels. | FR-1, FR-4 |
| AC-2 | Gate active East port is on `12..19` and matches the closed port band; filter isolated-pixel count is `<10`; all eight tile silhouettes remain distinct and pass palette/frame checks. | FR-2 |
| AC-3 | Flower contracts pass: base/accumulated silhouette and channel-shape checks; bloomed glare softened; flourish has the 5 approved IDs/durations, starts from the bud, frame `settle` matches `sg_flower_bloomed.png`, and sparkle has no stray green pixels. | FR-3 |
| AC-4 | VFX/marker frames preserve expected counts/IDs/durations, pass palette/alpha checks, and meet contrast/readability checks; `px_validate` passes for all changed recipes. | FR-4 |
| AC-5 | Every changed UI 9-slice texture passes the stretch-zone uniformity check against its declared margins, retains corner-only ornaments, preserves state counts and minimum sizes, and keeps the Grow medallion contract. | FR-5 |
| AC-6 | Theme margin tests pass with `ui_panel_storybook` at `12 px` margins and all changed stylebox margins matching recipes; no unrelated theme properties changed. | FR-6 |
| AC-7 | All changed renders are binary-alpha, off-palette-free, within the unchanged 20-color palette, and sheet metadata matches rendered dimensions; repeat render is deterministic. | FR-7 |
| AC-8 | New/updated regression tests fail on the v0.1.0 baseline and pass after the changes; full test/coverage gate passes at `>=80%` lines and `>=70%` branches. | FR-8, NFR-4 |
| AC-9 | Evidence file contains native-resolution render/contact-sheet inspection and 9-slice stretch examples for all changed assets. | FR-9 |
| AC-10 | Diff contains no changes to icons/brand, audio, palette colors, UI behavior/layout, postcard illustrations, or other out-of-scope files; full configured checks pass. | NFR-2, NFR-5 |

## Edge Cases

- Existing tests encode old behavior and must be deliberately updated, not
  weakened: bloom sequence/timing assertions, `ui_panel_storybook` `17 px`
  margin assertion, and any tests that assume soil-mound frame 0.
- 9-slice margins must remain positive and sum to less than texture width/height
  for every state and panel, including `ui_card_header` (64×32) and small tabs.
- `ui_btn_grow_*` must keep its 48×44+ dimensions and baked medallion contract
  while removing the vertical bevel stretch seam.
- Filter frames must retain distinct Water/Light color+shape identity while
  removing checkerboard noise; accumulated pips must remain compact top
  overlays; base flower must stay neutral and channel-free.
- `sg_source_light` must not introduce Water-channel colors or exceed the
  20-color palette.
- If `px` output differs across runs, deterministic recipe/rendering inputs must
  be fixed and documented rather than committing drifted artifacts.

## Dependencies

- **Tracks:** none (RM-9 is a root dependency for RM-10 and RM-12).
- **External:** `px` MCP tools for validate/render/inspect; no network,
  credentials, audio tools, or third-party assets.

## Open Questions & Assumptions

- **Question:** none.
- **Assumption:** Exact per-texture 9-slice margins are implementation details
  chosen to satisfy the uniform-stretch law and documented in recipe metadata
  and theme tests; `ui_panel_storybook` uses the report's encouraged `12 px`
  corner pattern.
- **Assumption:** Report section 4.8 snippets are reference guidance, not
  mandatory verbatim recipes; acceptance is by the contracts above.
- **Assumption:** `sg_source_water`, `sg_pulse_water`, and any recipe not in
  the in-scope list are untouched unless a documented, minimal consistency
  adjustment is required.
- **Assumption:** Visual evidence may use `px` renders/contact sheets and
  headless/display captures available on this host; no physical Android QA is
  required for this art-only track.

## References

- `docs/ART_SOUND_EVALUATION.md` (sections 1, 2.1, 3, 4.1–4.8, 6.1–6.2, 9.1–9.2)
- `conductor/roadmap.md` RM-9
- `conductor/product.md`
- `conductor/product-guidelines.md`
- `conductor/tech-stack.md`
- `conductor/workflow.md`
- Existing contracts: `tests/test_sg_art_contract.gd`,
  `tests/test_sg_theme_contract.gd`, `tests/test_brand_presentation.gd`
