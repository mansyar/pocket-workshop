# Phase R1 Verification - Signal Garden Pixel-Art Review Fixes

- Track: 20261222-signal-garden-pixel-art-rework
- Phase: R1 - Review fixes (RM-9, findings F1-F5)
- Date: 2026-12-23
- Branch: fix/20261222-signal-garden-pixel-art-rework
- Phase base commit: 5d22918
- Task commit: b3571ae5c5ae6c1393b214a35fa9d943c74f7a63 (`fix(review): resolve RM-9 review findings F1-F5`)
- Result: verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Full verification gate attempt 1 | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 1 | `gd-tools check --skip-test`: lint OK, format failed on newly edited `tests/test_sg_ui_9slice_contract.gd` (gdformat line wrapping). Fixed with `gd-tools format tests/test_sg_ui_9slice_contract.gd`; no test ran in this attempt. |
| Full verification gate attempt 2 (final) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | `gd-tools check --skip-test` OK (format passed, lint passed); 456 total, 456 passed, 0 failed, 0 skipped in 11.67s with 92.4% line coverage (threshold 80%) and 83.1% branch coverage (threshold 70%); `godot --headless --path . --import` exited 0; smoke `godot --headless --path . --quit-after 2` exited 0 (standard ObjectDB/resource leak warnings at headless quit only). |
| px recipe validation (F3) | `px_validate` on `art/recipes/ui/ui_btn_grow_disabled.px.json` | 0 (tool ok) | `ok=true`, canvas 64x48, bounds x=2 y=2 w=62 h=46, pixel_count=2816, warnings `[]`; only info-level BANDING/CLUSTER_THIN findings. |
| px render and deterministic repeat (F3) | `px_render` to `assets/art/ui/ui_btn_grow_disabled.png` and repeat to `C:/Users/Ansyar/AppData/Local/Temp/opencode/pR1_ui_btn_grow_disabled.png`, then SHA-256 compare | 0 (tool ok) | Both renders `ok=true`; identical SHA-256 `7e902755635a0e23941d14a3789cd9375ae27c864fc27c22616558bf2942bf97`; output 64x48, 352 bytes, binary alpha `{0,255}`, colors `6e4b33`, `8b5e3c`, `d8be92`, `f0dfbb` (muted palette indices 2, 3, 6, 5 only). |
| Visual inspection (F3) | Native rendered PNG and 8x nearest-neighbor zoom (`C:/Users/Ansyar/AppData/Local/Temp/opencode/pR1_grow_disabled_zoom8x.png`) | 0 | Top-right interior is flat muted surface with no stray `s`/`c` accent; outer rounded border/shadow and the disabled Grow medallion in the top-left remain intact. |
| Contract checks (F2, F3, F4, F5) | Included in final gate: `tests/test_sg_art_contract.gd`, `tests/test_sg_ui_9slice_contract.gd`, plus full suite | 0 | 456/456 tests passed; new/updated assertions described below. |

## Finding Resolution

| Finding | Resolution | Verification |
| --- | --- | --- |
| F1 (Medium) - CHANGELOG omits Phase 1/2 | Expanded RM-9 entry under `## [0.1.0] - 2026-12-22` (no `## [Unreleased]` added) and renamed heading to cover the whole track: Phase 1 gameplay readability (`sg_source_light`, `sg_tile_gate`, `sg_tile_filter`, flower set, 5-frame `sg_flower_bloom_flourish` with `[120,120,140,160,200]` ms timing and frame-0 `px 1.4` limitation), Phase 2 remaining tiles/VFX/markers (`sg_tile_straight`, `sg_tile_elbow`, `sg_tile_splitter`, `sg_tile_bridge`, `sg_tile_delay`, `sg_tile_valve`, `sg_pulse_light`, `sg_bloom_glow`, `sg_blocked_puff`, `sg_locked_marker`, `sg_blocked_cell`), and Phase 3 32 UI 9-slice surfaces plus 12px `ui_panel_storybook` theme margins. | Release workflow test (forbids `[Unreleased]`) and full gate passed. |
| F2 (Medium) - tautological bloom frame-0 assertion | Replaced self-equality seeded arrays in `test_flower_bloom_flourish_anticipation_sequence_settles_to_bloomed()` with explicit disk metadata assertions: `sheet_frames.size() == 5`; frame 0 omits `id` and `duration`; timeline has 5 frames with `timeline.frames[1].start_ms == 0` and `timeline.total_ms == 620`; recipe has 4 frames with IDs `crack`, `open_overshoot`, `settle`, `sparkle` and durations 120/140/160/200 ms, matched by `sheet_frames[1..4]` and timeline frame IDs/durations. Added comment that `px 1.4` cannot assign/retime frame 0 `id`/`duration`, so frame 0 is verified structurally while frames 1-4 and total_ms are asserted from disk. All existing frame pixel/palette/settle/sparkle checks kept unchanged. | Full gate passed; no frame-0 metadata or recipe changes needed. |
| F3 (Low) - leftover corner mark in `ui_btn_grow_disabled` | Flattened the stray top-right interior `s`/`c` pixels in recipe rows 5-8 (columns 56-58) to `C` while preserving the outer border/shadow and baked Grow medallion; re-rendered PNG via `px`. Added `test_disabled_ui_textures_stay_flat_and_ornament_free()` asserting all 5 disabled textures use only muted palette indices `{2,3,5,6}`, contain zero leaf/gold accent pixels, and keep interior corner regions flat center color outside border/shadow, skipping only Grow's top-left medallion footprint. | `px_validate` `ok=true`; deterministic repeat SHA-256 match; native + 8x visual check clean; full gate passed (the new flat-corner assertion catches the six pre-fix stray pixels at rows 5-8 and also caught the bottom-right border inset during development, hence the 3px right/bottom interior inset). |
| F4 (Low) - soft-corner contract checks only top-left | Extended `test_ui_textures_use_soft_storybook_rounded_corners()` to verify all four corners (top-left, top-right, bottom-left, bottom-right) row and column insets against `SOFT_CORNER_OFFSETS = [3,1,1,0,0]`. Added `_body_bounds` / `_body_pixel` helpers that exclude the 2px right/bottom drop shadow (`BARK` on enabled textures, `SOIL` on disabled textures) so silhouette scans use the body outline instead of shadow protrusion. Existing top-left assertions preserved. | All 32 in-scope textures pass; full gate passed. |
| F5 (Low) - ORNAMENT_ACCENTS checks one family per texture | Changed `ORNAMENT_ACCENTS` values to arrays of accent families and updated `test_ornaments_stay_inside_unstretched_corner_regions()` to loop every listed family, still requiring zero pixels outside the four corner rects and `>=4` corner pixels per family. Inspected all 32 textures: only `ui_panel_storybook` (leaf 24, gold 8) and `ui_btn_secondary_normal` (leaf 24, gold 8) have two families that are both fully corner-confined, so both now list `[LEAF_ACCENT, GOLD_ACCENT]`; textures where one family legitimately spans bands/content keep only their corner-only family. Existing stretch-band/flat-center tests unchanged. | All listed families pass; full gate passed. |

## Touches / Scope

Changed task files (commit `b3571ae`):
- `CHANGELOG.md`
- `art/recipes/ui/ui_btn_grow_disabled.px.json`
- `assets/art/ui/ui_btn_grow_disabled.png`
- `tests/test_sg_art_contract.gd`
- `tests/test_sg_ui_9slice_contract.gd`

Uncommitted evidence file for primary's state commit:
- `conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-R1.md` (this report)

No Conductor state files (`plan.md`, `metadata.json`, `tracks.md`, `review.md`, `roadmap.md`) were edited; no files outside the Phase R1 Touches union were touched.

## Primary verification

- Date: 2026-12-23
- Verified commit: `b3571ae5c5ae6c1393b214a35fa9d943c74f7a63`
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- Exit status: 0
- Output summary:
  - `gd-tools check --skip-test`: lint OK, format passed, lint passed, all checks passed.
  - `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`: 456 total, 456 passed, 0 failed, 0 skipped (11.06s); coverage 92.4% lines (threshold 80%) and 83.1% branches (threshold 70%).
  - `godot --headless --path . --import`: exited 0.
  - `godot --headless --path . --quit-after 2`: exited 0 (standard headless exit leak warnings only).
- `phase_guard.py --track 20261222-signal-garden-pixel-art-rework --phase R1 --reported-commits b3571ae5c5ae6c1393b214a35fa9d943c74f7a63`: `ok: true`, working tree clean, all changed files within Touches, no state/secret violations.
- Diff reviewed: CHANGELOG covers Phase 1, Phase 2, and Phase 3; bloom test asserts explicit committed `px 1.4` metadata (`5` frames, frame 0 omits `id`/`duration`, timeline frame 1 `start_ms == 0`, total `620` ms, recipe/sheet frames `crack`/`open_overshoot`/`settle`/`sparkle` with `120/140/160/200` ms); disabled Grow recipe removes stray corner pixels and re-rendered PNG is deterministic; UI contracts check all four soft corners and multiple accent families plus flat muted disabled textures.
