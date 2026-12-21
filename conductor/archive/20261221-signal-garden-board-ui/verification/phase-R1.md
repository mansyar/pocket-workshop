# Phase R1 Verification — Review Fixes

- **Track:** `20261221-signal-garden-board-ui`
- **Base:** `873d9c4ef9085af534ae0510b1eb518caec01c0c`
- **Scope:** Resolve review findings F1–F6 with regression tests and refreshed Windows runtime screenshots. F7 is intentionally deferred to RM-5/RM-7 maintainability work.

## Finding-by-finding resolution

### F1 — Keyboard shortcuts bypass modal `ErrorOverlay` (R1.T1)
- `games/signal_garden/ui/play_scene.gd`: `_unhandled_key_input` and
  `_dispatch_keyboard_shortcut_for_test` now return early while
  `_error_overlay != null and _error_overlay.visible`.
  `_on_playback_timer_timeout` also guards the error overlay in its early-return
  condition and stops the timer.
- Regression test: `tests/test_sg_play_scene.gd::test_error_overlay_blocks_shortcuts_and_timer_advance`
  loads `["res://project.godot", DEV_01]`, selects/opens the valve, then asserts
  `Space`, `Ctrl+Z`, and `H` are no-ops through both keyboard dispatch paths
  (no playback, no undo/board mutation, no Seed Note) and that a stale timer
  callback neither advances the tick nor restarts the timer while the modal is
  visible.

### F2 — Gate activation overwritten within a tick and never cleared (R1.T2)
- `games/signal_garden/ui/board_view.gd`: `apply_tick_events` clears
  `_active_gates` at the start of every tick (including empty ticks and
  redrawing); `_update_gate_from_emission` only sets `true` when
  `arrival_side == control_side`, never writing `false` over an active gate.
- Regression test: `tests/test_sg_board_view.gd::test_gate_activation_from_control_side_emission`
  now covers control-side + signal-side emissions in the same tick (stays
  `gate_active == true`, frame 1), a later tick with only signal-side emission
  (resets to `false`, frame 0), re-activation, and an empty tick reset.

### F3 — Static global focus chain includes hidden/overlay controls (R1.T3)
- `games/signal_garden/ui/play_scene.gd`: replaced the static `_focus_chain`
  with dynamic scoping to the topmost active, visible, enabled layer:
  `ErrorOverlay` → `SeedNoteOverlay` → `SandboxPanel` + tabs → Cards content +
  tabs/navigation/tray. `_wire_focus_neighbors` clears every focus link before
  wiring the active chain, and `refresh_view()` continues to re-wire after
  visibility changes.
- Regression test: `tests/test_sg_play_scene.gd::test_focus_neighbors_are_scoped_to_visible_active_layer`
  asserts no focus neighbor points outside the active layer or to hidden/
  disabled controls in Cards, Sandbox, Seed Note, and Error states, and verifies
  `focus_next`/`focus_neighbor_right` traversal cycles stay within the visible
  layer. Existing keyboard/focus test now checks visible, enabled controls and
  the Sandbox/scoped behavior.

### F4 — `ActionRow` localization slack and GrowButton right padding (R1.T4)
- `common/ui/storybook_theme.tres`: `GrowButton` right content margin raised
  from `8.0` to `16.0` across all six state styleboxes; `TrayPanel` vertical
  content margin compacted from `8.0` to `6.0` to support the vertical reflow.
- `games/signal_garden/ui/play_scene.gd`:
  - `ContextButton` moved out of `ActionRow` into the `StatusRow` contextual
    bar (between the status message and tick/selection info), keeping the
    `ContextButton` name, labels/keys, contextual behavior, and ≥44×44 target.
  - `ActionRow` now contains only `GrowButton` + `UndoButton`, leaving ~135px
    (36%) slack at worst case `"Grow again"` + `"Undo"` instead of ~6px.
  - Right column reflowed on the 8px grid: `TrayPanel` `(248,184)` 376×56,
    `ActionRow` `(248,240)` 376×54, `StatusRow` `(248,296)` 376×44; status
    label min width 120 with 2-line wrap, preserving all status copy.
  - Board action rows (`Turn`/`Remove`, `Seed note`/`Reset`) are unchanged.
- Tests:
  - `tests/test_sg_theme_contract.gd::test_action_row_chrome_is_compact_while_targets_and_panels_keep_padding`
    asserts `GrowButton` left margin ≥35, right margin 14–16 across all states,
    compact `IconButton` margins, and panel padding.
  - `tests/test_sg_play_scene.gd::test_scene_loads_headlessly_with_required_nodes_theme_variations_sizes_and_layout`
    asserts parentage, 8px grid positions, safe margins, and 44px targets.
  - `tests/test_sg_play_scene.gd::test_action_row_fits_longest_labels_and_tabs_mark_active_without_colour`
    checks worst-case `"Grow again"` + `"Undo"` + `"Switch filter"` via
    `_assert_action_row_fits` (≥100px slack, all children inside row/safe rect)
    and `_assert_status_row_fits` (visible status lines unclipped, button ≥44px,
    all children inside row/safe rect).
- **Deviation:** The brief's example of putting `Hint`/`Reset`/`Context` in
  `BoardActionRow2` is not geometrically possible in the 224px board column
  (measured min widths: `Seed note` 119 + `Reset` 61 + `Switch filter` 139 +
  separations ≈ 327px). `ContextButton` was therefore relocated to the
  adjacent `StatusRow` contextual bar next to the selected-tile label, achieving
  the F4 goals (generous ActionRow slack, GrowButton 16px right padding,
  visible worst-case labels without clipping/crowding, preserved labels/keys/
  behavior/targets).

### F5 — Bloom flourish frame on completion screen (R1.T5)
- `games/signal_garden/ui/board_view.gd`: `apply_run_result` now clears active
  bloom flourishes unconditionally so terminal completed presentation settles
  to persistent `TX_FLOWER_BLOOMED` art. Non-terminal bloom events during active
  playback keep the ground-up flourish, and Reduced Motion remains flourish-free.
- Regression tests:
  - `tests/test_sg_board_view.gd::test_terminal_completion_clears_bloom_flourish_to_settled_bloomed_sprite`
    asserts the flourish persists across a later non-terminal tick, then clears
    on `apply_run_result` (`bloomed == true`, `flourish_frame == -1`,
    `glow_frame == -1`, empty `flourishes`), and proves Reduced Motion never
    starts a flourish.
  - `tests/test_sg_play_scene.gd::test_completion_banner_next_card_replay_and_gentle_validation_copy`
    asserts the completed scene snapshot is bloomed with no flourish/glow, in
    addition to the existing flourish frame progression test.

### F6 — Occluded `BoardBackdrop` hygiene (R1.T6)
- `games/signal_garden/ui/play_scene.gd`: removed the occluded `BoardBackdrop`
  panel from `_build_board_area`; `BoardView` draws its own frame.
- `tests/test_sg_play_scene.gd`: removed `BoardBackdrop` from `REQUIRED_NODES`,
  panel variation loop, and grid nodes; added assertion that no `BoardBackdrop`
  node exists. Unused future icons/keys left untouched for RM-5/RM-7;
  `sg_strings.csv`, art assets, core rules, and `play_controller.gd` untouched.

### F7 — Deferred (intentionally not implemented)
- UI script size/lint suppressions and multi-error dismissal remain planned
  RM-5/RM-7 maintainability debt. No changes made in R1.

## Verification

- **Format/lint:** `gd-tools check --skip-test` → exit 0 (`format: passed`,
  `lint: passed`, `[OK] All checks passed.`)
- **Tests + coverage:** `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`
  → exit 0, **255/255 passed**, **96.4% lines**, **91.2% branches** (thresholds:
  80% lines / 70% branches). Baseline before fixes: 252/252 tests, same coverage.
- **Import:** `godot --headless --path . --import` → exit 0.
- **Smoke:** `godot --headless --path . --quit-after 2` → exit 0.
- **Runtime layout audit (temporary harness, removed before gate):** audited
  all four card starts, selection/context states, playing, paused, worst-case
  completed DEV_02, Sandbox, Seed Note, and both error states at 640×360:
  `VIOLATIONS=0` (all visible buttons ≥44×44 and inside safe margins; ActionRow
  and StatusRow children fit rows; completion note 2/2 visible lines; no
  completed bloomed flower with an active flourish).

## Refreshed screenshots (`verification/screenshots/phase-R1/`)

Captured on Windows with `godot --path . --rendering-driver opengl3 --resolution 640x360`
(640×360 PNGs):

- `completion_banner.png` — settled completion, bloomed sprite, no flourish,
  `"Grow again"` + `"Undo"` with `"Close valve"` in StatusRow.
- `action_row_worst_case_switch_filter.png` — completed DEV_02 with
  `"Grow again"`, `"Undo"`, and `"Switch filter"` visible; 2-line status copy;
  all targets within safe bounds.
- `playback_paused.png` — paused state with `"Resume"` + `"Undo"`.
- `playback_mid_tick.png` — active playback mid-tick.
- `playback_reduced_motion_signal_labels.png` — Reduced Motion + signal labels.
- `error_missing_card.png` — modal error with a valid fallback card.
- `error_no_valid_cards.png` — modal error with zero valid cards.
- `keyboard_focus_cards.png` — focus ring in Cards active layer.
- `keyboard_focus_sandbox.png` — focus ring on Sandbox panel `Cards` return
  control with tabs in the active layer.
- `sandbox_future_page.png` — Sandbox future-track page.
- `seed_note_overlay.png` — Seed Note overlay.
- `selection_placed_filter.png` / `selection_placed_valve.png` — placed tile
  selection with StatusRow contextual control.
- `selection_tray_tile.png` — tray tile selection.
- `invalid_nudge_blocked_cell.png` — gentle invalid-cell nudge.
- `card_01_start.png` – `card_04_start.png` — all four card starts.

Screenshots and this evidence file are left uncommitted for the primary state
commit.

## Primary verification

- **Guard:** Phase R1 reported commits `421208d5bbe42cd71938ebd86818e4be0c62719e` in one commit; guard at HEAD `421208d` reported clean tracked tree, no state/secret violations, no files outside Touches, evidence present, squashable. Only dirty path was the expected untracked `verification/screenshots/phase-R1/`, which is in Phase R1 Touches. Baseline before fixes: 252/252 tests, 96.4% lines / 91.2% branches, import exit 0.
- **Independent full gate (primary):** `gd-tools check --skip-test` → exit 0 (`format: passed`, `lint: passed`); `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` → exit 0, **255/255 tests passed in 2.74s**, **96.4% lines / 91.2% branches** (thresholds 80% / 70%); `godot --headless --path . --import` (Godot 4.8 stable) → exit 0. Uncovered lines remain existing core plus `play_controller.gd`; both newly excluded files are only `play_scene.gd` and `board_view.gd`.
- **Independent headless smoke (primary):** `godot --headless --path . --quit-after 2` → exit 0 with no script/import warnings or errors.
- **Findings re-check:** F1 shortcut/timer guards and regression test present; F2 `_active_gates` cleared per tick and control arrival only sets true with same-tick/later-tick tests; F3 dynamic visible-layer focus chain and scoping tests; F4 `ContextButton` moved to `StatusRow`, `ActionRow` now Grow/Undo with ~135px (36%) slack and `GrowButton` 16px right margin across states; F5 terminal `apply_run_result` clears bloom flourishes so completion settles to persistent bloomed sprite while non-terminal playback keeps ground-up flourish and reduced motion remains flourish-free; F6 `BoardBackdrop` removed with test updated. F7 intentionally deferred to RM-5/RM-7 debt.
- **Primary visual inspection:** inspected refreshed 640×360 screenshots `completion_banner.png` (flower rendered as persistent bloomed flower, no sprout; Grow again/Undo comfortably padded), `action_row_worst_case_switch_filter.png` (Grow again + Undo + ContextButton in status bar, no clipping/crowding), and `keyboard_focus_sandbox.png` (focus ring within Sandbox active layer). Screenshot directory contains 19 PNGs and no generated `.import` files.
- **Accepted deviation:** ContextButton was relocated to the `StatusRow` contextual bar rather than `BoardActionRow2` because three labeled controls cannot fit the 224px board column; this meets F4's goals and preserves labels/keys/behavior/44px targets. The change is documented in the subagent report and in this evidence.
- **State:** Phase R1 tasks R1.T1–R1.T7 accepted; checkpoint after squash recorded in plan/metadata.
