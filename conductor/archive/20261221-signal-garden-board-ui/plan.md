# Build the playable Signal Garden board and custom Storybook Garden UI/HUD — Implementation Plan

> **Branch:** `feat/20261221-signal-garden-board-ui`
> **Base:** `main` @ `36deeb0949a1b1b45004f25662605742a5fbede0`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Pure PlayController, dev cards, and externalized copy

- **Goal:** A pure typed controller owns dev-card loading/error handling, navigation, tile editing, undo/reset, Grow validation/playback, completion, hint, and accessibility flags; four schema-v1 dev cards and externalized Signal Garden copy are committed and fully tested.
- **Depends on:** none
- **Covers:** FR-1, FR-3, FR-4, FR-5, FR-7, NFR-1, NFR-5, AC-1, AC-3, AC-4, AC-5, AC-8
- **Touches:** `games/signal_garden/ui/play_controller.gd`, `games/signal_garden/data/cards/**`, `common/i18n/sg_strings.*`, `project.godot`, `tests/test_sg_play_controller.gd`, `tests/test_sg_dev_cards.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 080ebce
- **Evidence:** `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-1.md`

- [x] **P1.T1: Load dev cards and model navigation/error state** — covers: FR-1, FR-7, AC-1
  - [x] **P1.T1.1: Define the typed controller API and state model** for current dev card, board, card/tab navigation, selection, playback, hint, completion, validation failures, error state, and in-memory accessibility flags; load dev cards in deterministic filename order through `SgCardDefinition.load_file` and construct boards via the existing factory.
  - [x] **P1.T1.2: Author four schema-v1 dev cards** under `games/signal_garden/data/cards/` covering all eight tile types, both channels, `keep_closed`, and `max_tiles` within 7×7, plus tests that every card loads, has a verified solution through `CardValidator`, and that missing/malformed injected card paths produce a non-crashing custom error state with a valid return/next path.
- [x] **P1.T2: Implement editing, selection, undo, and reset logic** — covers: FR-3, FR-5, AC-3, AC-5
  - [x] **P1.T2.1: Implement tray/tile selection and edit operations** — allowed-tile tray filtering, tray/board selection, place, clockwise rotate, remove, Valve open/closed toggle, Filter Water/Light switch, selection clearing, locked/fixture/blocked rejection, gentle invalid-edit results with no mutation, and disabled editing while playback is active or paused.
  - [x] **P1.T2.2: Implement bounded undo/reset and card-switch cleanup** — record all board mutations including Reset, reverse in order, disable when empty, restore initial layout on Reset, clear playback/history on card switch, and verify Grow/playback never mutates the board or undo history.
- [x] **P1.T3: Implement Grow playback, completion, hint, and accessibility flags** — covers: FR-4, FR-5, FR-7, NFR-1, AC-4, AC-5
  - [x] **P1.T3.1: Implement Grow and playback state machine** — run `CardValidator.validate` against the current board without reset/mutation, advance ticks deterministically from the single `RunResult` trace, pause/resume/replay/stop cleanly, finish loop and max-tick traces, surface gentle validation status and inline completion with wrap-around Next, and test passing, failing, keep-closed, max-tiles, and looping cases.
  - [x] **P1.T3.2: Implement Seed Note, flags, shortcuts, and externalized strings** — hint open/close pauses playback and restores state, unknown icon token falls back to a generic icon, Reduced Motion/Signal Labels flags dispatch presentation modes, `Space`/`Ctrl+Z`/`H` action dispatch exists, all controller-facing text is key-based, and `sg_strings.csv` plus project translation registration cover every key used by controller, dev cards, and future scene.
- [x] **P1.T4: Verify the Phase 1 gate** — covers: AC-8
  - [x] **P1.T4.1: Run the Phase 1 verification command**, confirm controller has no scene-tree dependency, review test/coverage results, and record evidence.

## Phase 2: Initial px art and custom Storybook Theme

- **Goal:** Original px recipes and rendered PNGs exist for all initial gameplay/UI pieces, and a complete custom Storybook Garden Theme with all required control states passes art/theme contract tests and px render critique.
- **Depends on:** Phase 1
- **Covers:** FR-6, NFR-2, NFR-3, AC-6
- **Touches:** `art/recipes/sg/**`, `art/recipes/ui/**`, `assets/art/sg/**`, `assets/art/ui/**`, `common/ui/storybook_theme.tres`, `common/ui/warm_garden_palette.gd`, `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 4738ff6
- **Evidence:** `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-2.md`

- [x] **P2.T1: Author initial gameplay px art and recipes** — covers: FR-6, AC-6
  - [x] **P2.T1.1: Create recipes and renders** for all eight tile types with distinct grayscale-readable silhouettes, Valve open/closed, Filter Water/Light, Gate active/passive cues, locked marker, blocked cell, Water/Light sources, flowers with required/accumulated/bloomed cues, Water/Light pulses, block puff/wobble, and bloom flourish, using the central warm-garden-morning palette.
  - [x] **P2.T1.2: Validate and critique the gameplay art** with px validation/render/inspect/histogram tools; iterate until channel cues use colour + icon + shape, edges/outlines match Storybook Garden, and silhouettes stay distinct at 32×32; record the critique in phase evidence.
- [x] **P2.T2: Author UI px art and build the custom Theme** — covers: FR-6, NFR-2, AC-6
  - [x] **P2.T2.1: Create recipes and renders for UI pieces** — rounded storybook 9-slice panels/frames, buttons in all states, tabs, tray/slot frames, Seed Note, completion/error frames, and the icon set (Water, Light, Grow, Undo, Reset, Rotate, Remove, Hint, lock, previous/next, Cards/Sandbox) with palette and touch-padding guidance.
  - [x] **P2.T2.2: Build `storybook_theme.tres`** with default/hover/pressed/focus/disabled styles, tabs, panels, labels, and textures for every Control used in play; keep Pixelify Sans, custom font sizes, 9-slice margins, and no stock default chrome; add contract tests for required styles, textures, palette consistency, and recipe/PNG presence.
- [x] **P2.T3: Verify the Phase 2 gate** — covers: AC-6, NFR-2
  - [x] **P2.T3.1: Run the Phase 2 verification command**, confirm art/theme contracts and import pass, and record px critique and evidence.

## Phase 3: Playable scene, board view, HUD shell, and playback presentation

- **Goal:** A 640×360 play scene renders the controller/board with custom art and Theme, handles tap/mouse/keyboard editing, Grow playback, hint, completion, error state, and Cards | Sandbox navigation, and passes headless scene/contract tests.
- **Depends on:** Phase 2
- **Covers:** FR-2, FR-3, FR-4, FR-5, FR-6, FR-7, NFR-1, NFR-2, NFR-3, NFR-4, AC-2, AC-3, AC-4, AC-5, AC-7
- **Touches:** `games/signal_garden/ui/board_view.gd`, `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/play_scene.tscn`, `games/signal_garden/ui/play_controller.gd`, `tests/test_sg_board_view.gd`, `tests/test_sg_play_scene.gd`, `gd-tools.toml`, `art/recipes/sg/sg_flower_*`, `assets/art/sg/sg_flower_*`, `tests/test_sg_art_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 1aef103
- **Evidence:** `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-3.md`

- [x] **P3.T1: Implement custom board view and trace playback visuals** — covers: FR-2, FR-4, FR-6, NFR-3, AC-2, AC-4
  - [x] **P3.T1.1: Implement `board_view.gd`** to draw/render the board frame cells, blocked cells, source sides/channels, layered flower states (neutral base, compact required socket badge, accumulated-channel progress overlay, bloomed flower), tile type/rotation/valve/filter/gate state, locked markers, selection, allowed/disabled states, and gentle invalid nudges; compute cell geometry for schema-valid dev boards up to 7×7 without clipping and expose testable geometry/hit helpers.
  - [x] **P3.T1.2: Render trace playback states** — emission pulses travel from `from_cell` toward `target_cell` with channel identity, block events show soft puff/reason cue at targets, flower receptions/blooms animate, final frames settle bloomed flowers; Reduced Motion removes tweens/wobble/flourish while preserving discrete step readability, Signal Labels adds icon+label cues, and cancel/replay clears transient visuals.
- [x] **P3.T2: Implement HUD, shell, input, and playback wiring** — covers: FR-3, FR-4, FR-5, FR-7, NFR-2, NFR-3, NFR-4, AC-3, AC-5, AC-7
  - [x] **P3.T2.1: Build `play_scene.tscn` and `play_scene.gd`** at 640×360 with custom storybook frame, card header title/goal/constraint cues, prev/next dev-card control, board, tray with ≥44px slots and selected label, Grow (icon+text Grow/Growing/Paused), Undo, Reset, Seed Note, completion banner + Next, custom error state, Cards | Sandbox tabs with non-colour active marker, and designed Sandbox future-track page with large return control; wire `PlayController`, timer-driven tick cadence with clean lifecycle cancellation, disabled edit controls during playback, and playback stop before Undo/Reset/Hint/navigation actions.
  - [x] **P3.T2.2: Wire mouse/touch and keyboard input** — hit-test tray/board/selection controls, contextual Rotate/Remove/Valve/Filter controls, visible focus ring, focus order/navigation, and Space/Ctrl+Z/H accelerators with visible button equivalents; no hover-only/right-click-only paths; update `gd-tools.toml` coverage exclusions only for scene/presentation scripts (`play_scene`, `board_view`) while `play_controller.gd` and core remain measured.
- [x] **P3.T3: Add scene/contract tests and verify the Phase 3 gate** — covers: AC-2, AC-3, AC-4, AC-5, AC-7, NFR-1, NFR-4
  - [x] **P3.T3.1: Add headless scene/contract tests** instantiating the play scene to verify required nodes/theme hooks, 44px control rects, translation-key-backed labels, external icon mapping, selection/playback/hint/completion/error/Sandbox binding, and input-action mapping; capture a runtime screenshot if the environment supports it; run the full gate and record evidence.

## Phase 4: Main scene switch, boot retirement, and brand/preset cleanup

- **Goal:** Launching the project boots directly into the Signal Garden play scene; the foundation boot scene/strings and boot-only tests are retired while branding assets remain, and settings, translation, export, and smoke contracts pass.
- **Depends on:** Phase 3
- **Covers:** FR-1, FR-6, FR-7, NFR-5, NFR-6, NFR-7, AC-1, AC-7, AC-8
- **Touches:** `project.godot`, `common/ui/foundation_boot.gd`, `common/ui/foundation_boot.gd.uid`, `common/ui/foundation_boot.tscn`, `common/i18n/boot_strings.*`, `CREDITS.md`, `LICENSE-ASSETS`, `tests/test_boot_presentation.gd`, `tests/test_brand_presentation.gd`, `tests/test_export_presets.gd`, `games/signal_garden/ui/play_scene.tscn`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 3a03ad7
- **Evidence:** `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-4.md`

- [x] **P4.T1: Switch the main scene and retire the boot title card** — covers: FR-1, FR-6, FR-7, NFR-5, NFR-6, AC-1
  - [x] **P4.T1.1: Re-point and clean project wiring** — set `application/run/main_scene` to `res://games/signal_garden/ui/play_scene.tscn`, register the Signal Garden compiled translation resource, remove the foundation boot scene/script/uid and boot-only translation files, and update `CREDITS.md`/`LICENSE-ASSETS` translation references while keeping app icon, boot splash, palette, Pixelify Sans/OFL, and reusable brand motif assets.
  - [x] **P4.T1.2: Update brand, theme, and export contract tests** — replace boot-only tests with brand/presentation tests for palette recipes, rendered PNGs, font/OFL, icon/splash, custom Theme wiring, translation resource, and new main scene existence; update `test_export_presets.gd` main-scene expectations and keep export exclusion coverage.
- [x] **P4.T2: Verify smoke boot and the Phase 4 gate** — covers: AC-1, AC-7, AC-8
  - [x] **P4.T2.1: Run headless smoke (`godot --headless --path . --quit-after 2`) plus the exact Phase 4 verification command**, confirm clean boot with no script/import errors, and record evidence.

## Phase 5: Screen-level visual QA, accessibility polish, and runtime evidence

- **Goal:** Runtime screenshots/recordings and tests confirm the screen fits 640×360 with custom Storybook visuals, accessible targets/focus, and complete state coverage, and every visual/interaction issue found is fixed.
- **Depends on:** Phase 4
- **Covers:** FR-2, FR-3, FR-4, FR-5, FR-6, FR-7, NFR-2, NFR-3, NFR-4, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-9
- **Touches:** `games/signal_garden/ui/**`, `common/ui/storybook_theme.tres`, `assets/art/sg/**`, `assets/art/ui/**`, `art/recipes/sg/**`, `art/recipes/ui/**`, `tests/test_sg_play_scene.gd`, `tests/test_sg_board_view.gd`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_art_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 8b10e87
- **Evidence:** `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-5.md`

- [x] **P5.T1: Capture and review Windows runtime visual evidence** — covers: FR-2, FR-6, FR-7, NFR-2, NFR-3, AC-2, AC-6, AC-7, AC-9
  - [x] **P5.T1.1: Capture runtime screenshots** of all four card starts, selection/tray state, invalid nudge, Grow playback mid-tick, pause, completion, Seed Note, error state, and Sandbox future page using an automated Godot capture path; save images under the track verification evidence folder.
  - [x] **P5.T1.2: Review and fix visual issues** against product guidelines — 640×360 frame, 8px-aligned layout, 16px body text, contrast, grayscale tile/source/state readability, no stock chrome, clear focus/hover/pressed/disabled states, and touch spacing; rerun capture after fixes.
- [x] **P5.T2: Verify Android layout and touch/accessibility behavior** — covers: FR-3, FR-4, FR-5, NFR-3, NFR-4, AC-3, AC-4, AC-5, AC-9
  - [x] **P5.T2.1: Export the Android debug APK locally** (`build/android` prepared first) and inspect or run it on an available emulator/device; if no emulator/device is available, record the result under the workflow manual exception and rely on export + Android input/layout tests without claiming device QA.
  - [x] **P5.T2.2: Audit and fix touch/focus/lifecycle behavior** — hit areas ≥44px for discrete controls, board snapping, no hover-only paths, visible keyboard focus, playback timer cleanup on navigation/exit, and reduced-motion/signal-label flag presentation; expand headless tests for these contracts where practical.
- [x] **P5.T3: Expand visual/contract tests and verify the Phase 5 gate** — covers: AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-9
  - [x] **P5.T3.1: Strengthen automated visual/theme/scene contract tests** for state coverage, translation keys, icons, target sizes, and Sandbox/error/completion layouts; run the exact Phase 5 verification command and record visual evidence and findings.

## Phase 6: Documentation sync and final local verification

- **Goal:** README and CHANGELOG accurately describe the playable dev-card preview and remaining work, and the full gate, smoke boot, and both local exports pass.
- **Depends on:** Phase 5
- **Covers:** NFR-5, NFR-6, NFR-7, AC-8, AC-9
- **Touches:** `README.md`, `CHANGELOG.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 3598662
- **Evidence:** `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-6.md`

- [x] **P6.T1: Update README and CHANGELOG for the playable dev preview** — covers: NFR-5, NFR-7, AC-9
  - [x] **P6.T1.1: Update README** status, features, controls, dev cards, Storybook Theme/px art, layout, accessibility hooks, verification commands/test/coverage counts, fixture/export exclusions, and the remaining missing real 20 cards, save/settings, Sandbox, final art/audio, and release work; remove stale boot-preview wording.
  - [x] **P6.T1.2: Update CHANGELOG Unreleased** Added/Changed/Fixed entries for the playable screen, controller, dev cards, Theme/px art, translations, boot retirement, and test/coverage updates, clearly marking dev cards as temporary.
- [x] **P6.T2: Run final local verification** — covers: AC-8, AC-9
  - [x] **P6.T2.1: Run the exact full gate, headless smoke, and local Windows and Android exports** (creating `build/windows` and `build/android` first), inspect that runtime cards/assets/translations are present and tests/recipes/conductor files are excluded, and record evidence.

## Phase R1: Review Fixes

- **Goal:** Resolve round 1 review findings F1–F6 with targeted regression tests and refreshed runtime visual evidence, while keeping F7 (UI script size/lint suppressions and multi-error dismissal) as planned RM-5 maintainability debt.
- **Depends on:** Phase 6
- **Covers:** FR-1, FR-2, FR-4, FR-6, FR-7, NFR-2, NFR-3, NFR-4, NFR-5, AC-1, AC-2, AC-3, AC-4, AC-7
- **Touches:** `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/board_view.gd`, `common/ui/storybook_theme.tres`, `tests/test_sg_play_scene.gd`, `tests/test_sg_board_view.gd`, `tests/test_sg_theme_contract.gd`, `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-R1.md`, `conductor/tracks/20261221-signal-garden-board-ui/verification/screenshots/phase-R1/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`; `godot --headless --path . --quit-after 2` smoke
- **Status:** verified
- **Result:** verified — F1–F6 fixed with regression tests and refreshed runtime screenshots; F7 intentionally deferred as RM-5/RM-7 UI maintainability debt.
- **Checkpoint:** `e5247ed`
- **Evidence:** `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-R1.md`

- [x] **R1.T1: Block keyboard shortcuts and playback when the modal error overlay is visible (F1)** — covers: FR-1, FR-7, NFR-4, AC-1, AC-7
  - [x] **R1.T1.1: Guard `_unhandled_key_input`, `_dispatch_keyboard_shortcut_for_test`, and `_on_playback_timer_timeout` against a visible `_error_overlay`, and add a scene test proving `Space`, `Ctrl+Z`, and `H` cause no playback, undo, or hint mutation while `ErrorOverlay` is open.**
- [x] **R1.T2: Fix Gate active-state visuals per tick (F2)** — covers: FR-2, FR-4, AC-2, AC-4
  - [x] **R1.T2.1: Clear `_active_gates` at the start of `apply_tick_events` and make `_update_gate_from_emission` only set active on a control-side arrival; add board-view tests for same-tick control-then-signal ordering staying active and a following tick resetting inactive.**
- [x] **R1.T3: Scope keyboard focus to the visible active layer (F3)** — covers: FR-7, NFR-3, AC-3, AC-7
  - [x] **R1.T3.1: Build `_focus_chain()` dynamically from visible, enabled controls in the active top layer (error overlay, seed-note overlay, sandbox, or cards content + tabs/nav), and add scene tests asserting no focus neighbor points to a hidden control in Cards, Sandbox, Seed Note, and Error states.**
- [x] **R1.T4: Give ActionRow localization slack (F4)** — covers: NFR-2, NFR-5, AC-7
  - [x] **R1.T4.1: Relocate the contextual Valve/Filter control out of the Grow/Undo `ActionRow` into the board action area (keeping ≥44×44 targets and clear grouping), restore comfortable `GrowButton` right padding, update layout/scene tests, and verify worst-case labels do not clip or crowd the border.**
- [x] **R1.T5: Settle bloomed flowers on the terminal completion frame (F5)** — covers: FR-4, AC-4
  - [x] **R1.T5.1: Keep the ground-up bloom flourish during active playback but render terminal completed flowers in their settled bloomed state, add/update tests, and recapture the completion screenshot so `"In full bloom"` is never paired with a sprout.**
- [x] **R1.T6: Remove the occluded BoardBackdrop (F6)** — covers: FR-4, FR-6, NFR-2
  - [x] **R1.T6.1: Remove the redundant `BoardBackdrop` panel from `play_scene.gd`, update `REQUIRED_NODES` and any affected scene tests, and leave unused future icons/keys documented for upcoming tracks; primary will update FR-4 Grow button/status wording during post-review doc sync.**
- [x] **R1.T7: Verify review fixes and record evidence** — covers: AC-8
  - [x] **R1.T7.1: Run the exact full gate and headless smoke, refresh affected Windows runtime screenshots under `verification/screenshots/phase-R1/` (completion settled, paused/action row, error overlay, focus, sandbox), and write `verification/phase-R1.md`.**
