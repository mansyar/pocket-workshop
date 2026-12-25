# Phase 2 Verification — Board Scaling, Integer Pixel Alignment & RM-16 Bloom Flourish Playback

- **Track:** `20261225-hero-board-play-ui-redesign`
- **Phase:** 2 — Board Scaling, Integer Pixel Alignment & RM-16 Bloom Flourish Playback
- **Date:** 2026-12-25
- **Branch:** `feat/20261225-hero-board-play-ui-redesign`
- **Base commit:** `27270dc8a9a5f39c254c36e2b8c0f83902dfa473`
- **Head commit:** `234ee627eb29bd7d67b3296249140cced51fa66f` (`234ee62`)
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format & Lint | `gd-tools check --skip-test` | `0` | `format: passed`, `lint: passed` (`0` issues across `78` files) |
| Test & Coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `461` passed, `0` failed, `0` skipped; `92.4%` lines, `83.1%` branches |
| Engine Import | `godot --headless --path . --import` | `0` | Clean headless import with no errors |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-3 | `compute_layout()` returns `cell_size == 64` (`cell_scale == 2`) for 3×3/4×4 grids and `cell_size == 32` (`cell_scale == 1`) for 5×5–7×7 grids inside the `296×264` hero plot; pulses render at native integer scale (`64×64` on 2×, `32×32` on 1×, no `0.8×`); locked markers render at native `32×32` on 2× tiles and exact `1:2` (`16×16`) on 1× tiles to preserve conduit readability (see Deviations). | `tests/test_sg_board_view.gd` (`test_hero_plot_integer_scaling_pulse_rects_locked_markers_and_frame_variants`), `games/signal_garden/ui/board_view_art.gd`, `games/signal_garden/ui/board_view_painter.gd`, `games/signal_garden/ui/board_view_snapshot.gd` | `pass` |
| AC-11 | `board_view_art.gd` defines `FLOURISH_FRAME_DURATIONS_MS = [120, 120, 140, 160, 200]` (`0.74 s` total) synced by contract test to `assets/art/sg/sg_flower_bloom_flourish.sheet.json` (`frames[1..4].duration`, frame `0` = `120 ms`). Runtime steps cleanly across `0 / 120 / 240 / 380 / 540 / 740 ms` boundaries and settles to bloomed at `>= 0.74 s`. Reduced Motion continues to skip directly to settled bloom. | `tests/test_sg_board_view.gd` (`test_flourish_per_frame_boundaries_and_bounds_safety`, `test_trace_events_pulses_blocks_receptions_flourish_and_final_settle`, `test_reduced_motion_uses_discrete_static_markers_without_flourish_or_glow`), `tests/test_sg_art_contract.gd` (`test_runtime_flourish_durations_sync_to_sheet_metadata`) | `pass` |
| FR-5 (board frame slice) | Procedural `draw_rect`/`draw_circle` frame drawing in `board_view_painter.gd` is replaced with cached 9-sliced `StyleBoxTexture` using `ui_board_frame.png` (Cards) and `ui_sandbox_frame.png` (Sandbox), margins `[18, 18, 18, 18]`. `SgBoardView.is_sandbox` property/setter defaults to `false` and is exposed in `get_render_snapshot()`. | `games/signal_garden/ui/board_view_painter.gd`, `games/signal_garden/ui/board_view.gd`, `games/signal_garden/ui/board_view_snapshot.gd`, `tests/test_sg_board_view.gd` | `pass` |

## Evidence Paths

- `conductor/tracks/20261225-hero-board-play-ui-redesign/verification/phase-2.md`
- `.gd-tools/artifacts/def3082dbedf432a8ef3419d7fab903a/artifacts.json`

## Deviations

1. **`games/signal_garden/ui/board_view_painter.gd` (`locked_marker_rect` on `1×` `32×32` tiles):**
   On `2×` (`64×64`) boards, the `32×32` `sg_locked_marker.png` draws at native `1×` (`32×32`) in the top-right quadrant. On `1×` (`32×32`) boards (5×* through 7×7, including 12 cards with locked tiles and 9 locked tiles on `card_20_grand_bloom.json`), drawing an opaque `32×32` padlock would completely hide the conduit underneath. Rather than introducing a new asset outside Touches or breaking gameplay readability, `locked_marker_rect()` uses an exact power-of-two `1:2` divisor (`16×16`) on `32×32` cells with integer-snapped positioning. A future dedicated native `12×12` / `16×16` lock-badge sprite would eliminate even the `1:2` reduction.
2. **`games/signal_garden/ui/board_view.gd` (`custom_minimum_size`):**
   Setting `VIEW_SIZE = Vector2(296.0, 264.0)` while keeping `custom_minimum_size = VIEW_SIZE` caused Godot's `Control.set_size()` to clamp callers that explicitly request `Vector2(208.0, 208.0)` (`play_scene_builder.gd` prior to Phase 3 and legacy `_view()` tests) up to `296×264`. Setting `custom_minimum_size = Vector2.ZERO` while keeping default `size = VIEW_SIZE` preserves `296×264` for default hero views and keeps `tests/test_sg_play_scene.gd` green without editing Phase 3 files.
3. **`games/signal_garden/ui/board_view_painter.gd` & `board_view_art.gd` (public method placement):**
   `tests/test_ui_lint_policy.gd` forbids `max-public-methods` suppressions outside `board_view.gd`, `play_controller.gd`, and `postcards_page.gd`. `board_frame_path()`, `pulse_draw_rect()`, and `locked_marker_rect()` were placed on `board_view_painter.gd` (forwarded on `SgBoardView`), and internal-only `_flower_required_frame()` / `_flower_accumulated_frame()` were prefixed on `board_view_art.gd` (still forwarded publicly on `SgBoardView`) so `board_view_art.gd` stays cleanly at 20 public methods with zero lint suppressions.

## Notes

- All `play_scene*.gd` files remain untouched for Phase 3. When Phase 3 places `SgBoardView` into the `(16, 16, 312, 328)` Hero Garden at `296×264`, it should also wire `scene._board_view.set_sandbox(sandbox)` (or `scene._board_view.is_sandbox = sandbox`) inside `play_scene_refresh.gd`.
- `FLOURISH_TIME_EPSILON_MS = 0.0001` (`0.0000001 s`) guards IEEE-754 cumulative float rounding at exact `120 / 240 / 380 / 540 / 740 ms` step boundaries without shifting frame cadence.
- Existing `test_geometry_layouts_cover_1x1_4x3_7x7_and_12x12_without_clipping` in `tests/test_sg_board_view.gd` was updated to pass the explicit legacy `208×208` view size and accept `64×64` (`2×`) integer zoom for `1×1` grids.

## Primary verification

- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Exit code:** `0`
- **Result:** `verified` — format and lint passed (`0` issues); `461/461` tests passed (`92.4%` line coverage, `83.1%` branch coverage); Godot headless import exited `0`.
- **Guard check:** Deterministic guard clean (`0` state violations, `0` secret violations, `0` files outside `Touches`).
- **Accepted deviations:** (1) `locked_marker_rect()` uses exact `1:2` (`16×16`) on `1×` (`32×32`) tiles so conduits remain legible and native `32×32` on `2×` (`64×64`) tiles; (2) `custom_minimum_size = Vector2.ZERO` until Phase 3 resizes `play_scene_builder.gd`; (3) helper method placement to respect `max-public-methods` lint policy with zero suppressions.
- **Checkpoint:** `3e4c939`
