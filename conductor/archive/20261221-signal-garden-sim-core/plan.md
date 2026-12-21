# Implement the deterministic Signal Garden simulation core and card validator — Implementation Plan

> **Branch:** `feat/20261221-signal-garden-sim-core`
> **Base:** `main` @ `2e8169e096e0bd3c192a20bb99369d0bb0eeb551`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Core model, tile geometry, and board state

- **Goal:** The typed Signal Garden core model, rotation-aware geometry for all eight tiles, and editable board state with validation errors pass their tests and the full gate.
- **Depends on:** none
- **Covers:** FR-1, FR-2, NFR-1, NFR-2, AC-1, AC-2
- **Touches:** `games/signal_garden/core/sg_types.gd`, `games/signal_garden/core/tile_rules.gd`, `games/signal_garden/core/board_state.gd`, `tests/test_sg_tile_rules.gd`, `tests/test_sg_board_state.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

**Result:** verified
**Checkpoint:** 1151fea
**Evidence:** conductor/tracks/20261221-signal-garden-sim-core/verification/phase-1.md

- [x] **P1.T1: Implement core types and tile geometry** — covers: FR-1
  - [x] **P1.T1.1: Define typed constants and helpers** for Water/Light channel masks, N/E/S/W directions, opposites, clockwise rotation, tile types, and default tile state (valve open, filter Water, rotation 0).
  - [x] **P1.T1.2: Implement rotation-aware port geometry** for Straight, Elbow, Splitter, Bridge, Valve, Delay, Filter, and Gate (including Gate control port); add tests covering rotations 0–3.
- [x] **P1.T2: Implement editable board state** — covers: FR-2, NFR-1
  - [x] **P1.T2.1: Implement board construction** with dimensions 1–12, blocked cells, source/flower fixtures, locked/editable tiles, per-tile state, and allowed tile types (all eight by default); reject invalid setup.
  - [x] **P1.T2.2: Implement board operations** — place, rotate, remove, toggle valve, set filter channel, reset, copy, unlocked tile count — with typed errors and no mutation on invalid edits.
  - [x] **P1.T2.3: Add board-state tests** for defaults, every operation, reset/copy, and every invalid-edit case; confirm core has no scene-tree dependency.
- [x] **P1.T3: Verify the phase gate** — covers: AC-1, AC-2, NFR-2
  - [x] **P1.T3.1: Run the Phase 1 verification command**, record evidence, and confirm coverage and formatting.

## Phase 2: Deterministic tick simulation and trace for core tiles

- **Goal:** A deterministic simulation loop handles sources, Straight, Elbow, Splitter, Valve, flowers, loss/blocking, quiescent/max-tick termination, and deterministic trace events.
- **Depends on:** Phase 1
- **Covers:** FR-3, FR-4, NFR-1, NFR-3, AC-3, AC-4
- **Touches:** `games/signal_garden/core/simulation.gd`, `tests/test_sg_simulation_basic.gd`, `tests/test_sg_trace.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

**Result:** verified
**Checkpoint:** ed34010
**Evidence:** conductor/tracks/20261221-signal-garden-sim-core/verification/phase-2.md

- [x] **P2.T1: Implement simulation skeleton, result, and tick loop** — covers: FR-3, FR-4
  - [x] **P2.T1.1: Define run result and trace types** (`ticks_run`, `stop_reason`, flower states, per-tick events) with deterministic ordering helpers.
  - [x] **P2.T1.2: Implement the tick loop** — source emission on tick 1, synchronous edge delivery, quiescence detection, `max_ticks` default 64, and purity (no `BoardState` mutation).
- [x] **P2.T2: Implement core tile rules and fixtures** — covers: FR-3
  - [x] **P2.T2.1: Implement Straight, Elbow, Splitter, and Valve semantics**, source routing, loss at empty/blocked/non-matching cells, and flower channel accumulation with bloom ticks.
  - [x] **P2.T2.2: Add per-tile tests** for rotations, single and both channels, simultaneous arrivals, multiple source sides, splitter duplication, closed valves, and flower required-channel combinations.
- [x] **P2.T3: Trace and termination tests** — covers: FR-4, AC-4
  - [x] **P2.T3.1: Emit deterministic per-tick emission, block, and flower events** with block reasons (empty, blocked cell, no port, closed valve); test ordering and summary fields.
  - [x] **P2.T3.2: Test quiescent stop, `max_ticks` cap, loop behavior, and repeated-run determinism**; run the gate and write evidence.

## Phase 3: Advanced tile rules and golden-trace determinism

- **Goal:** Bridge, Delay, Filter, and Gate rules are implemented and verified, and combined golden scenarios prove deterministic traces end to end.
- **Depends on:** Phase 2
- **Covers:** FR-3, FR-4, NFR-1, AC-3, AC-4
- **Touches:** `games/signal_garden/core/simulation.gd`, `tests/test_sg_simulation_advanced.gd`, `tests/test_sg_simulation_golden.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

**Result:** verified
**Checkpoint:** d3db6f5
**Evidence:** conductor/tracks/20261221-signal-garden-sim-core/verification/phase-3.md

- [x] **P3.T1: Implement Bridge, Delay, and Filter** — covers: FR-3
  - [x] **P3.T1.1: Implement Bridge opposite-side straight routing** without mixing channels; add orientation-invariance and simultaneous two-channel tests.
  - [x] **P3.T1.2: Implement Delay per-port one-tick lag and Filter selected-channel masking**; test timing, both channels, and rotations.
- [x] **P3.T2: Implement Gate semantics** — covers: FR-3
  - [x] **P3.T2.1: Implement Gate signal path and control port** — same-tick enable by any control channel, control pulse consumed, rotation-aware control side; test aligned/offset control timing, both signal directions, and closed blocks.
- [x] **P3.T3: Add golden trace and determinism suite** — covers: FR-4, NFR-1, AC-3, AC-4
  - [x] **P3.T3.1: Add combined golden scenarios** using all eight tiles, loops/`max_ticks`, filters, delays, gates, and blocked reasons; assert repeated runs produce identical traces and summary.
  - [x] **P3.T3.2: Run the phase gate**, record evidence, and confirm project coverage passes.

## Phase 4: Card schema v1 and loader

- **Goal:** Card JSON schema v1 parses into typed definitions, builds matching boards, and rejects every malformed or inconsistent card with structured errors and no crash.
- **Depends on:** Phase 1
- **Covers:** FR-5, NFR-2, NFR-3, AC-5
- **Touches:** `games/signal_garden/core/card_definition.gd`, `tests/test_sg_card_definition.gd`, `tests/fixtures/cards/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

**Result:** verified
**Checkpoint:** c3444a8
**Evidence:** conductor/tracks/20261221-signal-garden-sim-core/verification/phase-4.md

- [x] **P4.T1: Implement card definition and schema validation** — covers: FR-5
  - [x] **P4.T1.1: Parse schema v1 from Dictionary/JSON** into typed definitions covering all FR-5 fields; reject missing/unknown keys and wrong types.
  - [x] **P4.T1.2: Validate values and consistency** — ranges, channels/sides/tile types/rotations, unique fixture IDs, non-overlapping/in-bounds cells, in-bounds source sides, allowed tile coverage, constraint ID existence/overlap, tile-state compatibility, and defaults.
- [x] **P4.T2: Add JSON loader, board factory, and fixture cards** — covers: FR-5
  - [x] **P4.T2.1: Implement JSON loading with parse-error handling** and `create_board()` returning fixtures, blocked cells, initial/locked tiles, and allowed tiles with structured errors.
  - [x] **P4.T2.2: Commit valid fixture cards under `tests/fixtures/cards/`** and tests for every FR-5 rejection case; confirm fixtures stay under the excluded `tests/*` path.
- [x] **P4.T3: Verify the phase gate** — covers: AC-5
  - [x] **P4.T3.1: Run the Phase 4 verification command**, record evidence, and confirm no crashes or unignored artifacts.

## Phase 5: Card validator and integrated core scenario

- **Goal:** The validator evaluates all card constraints with structured results, and an end-to-end loader → board → simulation → validation scenario passes the full gate.
- **Depends on:** Phase 4
- **Covers:** FR-6, NFR-1, NFR-2, NFR-3, NFR-4, AC-6, AC-7
- **Touches:** `games/signal_garden/core/card_validator.gd`, `tests/test_sg_card_validator.gd`, `tests/fixtures/cards/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** c122b47
- **Evidence:** `conductor/tracks/20261221-signal-garden-sim-core/verification/phase-5.md`

- [x] **P5.T1: Implement card validator** - covers: FR-6
  - [x] **P5.T1.1: Implement validation** - simulate from the card board, check bloom targets, keep-closed flowers, `max_tiles` over unlocked tiles, allowed tile types, and board/card layout match; return structured failures, simulation result, and tile count in deterministic order.
  - [x] **P5.T1.2: Add validator tests** for passing solutions (including alternative wirings), every failure type, locked-tile exclusion, mismatched boards, and repeated-run determinism.
- [x] **P5.T2: Add integrated scenario tests and verify the phase gate** - covers: AC-6, AC-7
  - [x] **P5.T2.1: Add end-to-end scenario tests** across loader, board editing, simulation trace, and validation; run the full gate, confirm determinism and no scene-tree/network/persistence dependency, and write evidence.

## Phase 6: Documentation sync

- **Goal:** README and CHANGELOG accurately describe the headless core and schema while clearly stating no playable board or real cards exist yet.
- **Depends on:** Phase 5
- **Covers:** NFR-4, NFR-5, AC-8
- **Touches:** `README.md`, `CHANGELOG.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 6439756
- **Evidence:** `conductor/tracks/20261221-signal-garden-sim-core/verification/phase-6.md`

- [x] **P6.T1: Update documentation and verify the phase gate** — covers: AC-8
  - [x] **P6.T1.1: Update README.md and CHANGELOG.md** for the simulation core, card schema/loader, validator, and remaining missing UI/cards; verify fixture exclusion and run the gate.

## Phase R1: Review Fixes

- **Goal:** Resolve review findings F1, F2, F3, F4, F5, F6, and F7.
- **Depends on:** Phase 6
- **Covers:** F1, F2, F3, F4, F5, F6, F7
- **Touches:** `games/signal_garden/core/card_definition.gd`, `games/signal_garden/core/simulation.gd`, `README.md`, `tests/test_sg_card_definition.gd`, `tests/test_sg_simulation_basic.gd`, `tests/test_sg_simulation_advanced.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 18341ac
- **Evidence:** `conductor/tracks/20261221-signal-garden-sim-core/verification/phase-R1.md`

- [x] **R1.T1: Resolve F1 (load_file open-error classification)** - covers: F1
- [x] **R1.T2: Resolve F2 (README validator reset wording)** - covers: F2
- [x] **R1.T3: Resolve F3 (JSON number normalization docs/tests)** - covers: F3
- [x] **R1.T4: Resolve F4 (event sort key direct field comparison)** - covers: F4
- [x] **R1.T5: Resolve F5 (README planned data directory)** - covers: F5
- [x] **R1.T6: Resolve F6 (stale FILTER pending test)** - covers: F6
- [x] **R1.T7: Resolve F7 (Delay-aligned Gate opening test)** - covers: F7
- [x] **R1.T8: Verify full gate and record phase-R1 evidence** - covers: F1, F2, F3, F4, F5, F6, F7
