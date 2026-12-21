# Phase 2 Verification Evidence — Deterministic tick simulation and trace for core tiles

- **Track:** 20261221-signal-garden-sim-core
- **Phase:** 2 — Deterministic tick simulation and trace for core tiles
- **Date:** 2026-12-21
- **Branch:** feat/20261221-signal-garden-sim-core
- **Base commit:** `d9af7adc501b74d835a768bf56142840efe82b72`
- **Head commit (verified):** `4753db02e209250ba5e96d25074806ffe54e5e38`
- **Task commits:** `4386a6d` (P2.T1), `693e3b2` (P2.T2), `4753db0` (P2.T3)
- **Result:** verified

## Verification command

Exact Phase 2 gate, run synchronously in the foreground:

`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`

## Commands

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format & lint | `gd-tools check --skip-test` | 0 | No lint issues; format and lint passed; 16 files checked. |
| Unit tests & coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 97/97 tests passed, 0 failed, 0 skipped; 99.1% line coverage (threshold 80%), 98.0% branch coverage (threshold 70%). |
| Godot import | `godot --headless --path . --import` | 0 | Godot 4.8 headless import completed cleanly. |
| Full gate (combined) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All three layers passed in the exact required chain. |

## Acceptance criteria

| ID | Criterion | Evidence | Status |
|---|---|---|---|
| AC-3 | Tile simulation tests cover all core tiles, rotations, channels, sources, flowers, and blocking. | `tests/test_sg_simulation_basic.gd` (17 tests: source emission on tick 1, synchronous tick-per-edge delivery, Straight all rotations and both channels, Elbow rotations 0–3, Splitter rotations 0–3 and simultaneous two-source channel merge, Valve open/closed plus wrong-side precedence and toggle between runs, flower accumulation across ticks and required-channel combinations, bloom-once behavior, block reasons `empty`/`blocked cell`/`no port`/`closed valve`, out-of-bounds border loss, pending tile fail-closed no-crash, purity); passed in 97/97 run. | pass |
| AC-4 | Trace and termination tests cover quiescent stop, `max_ticks`, deterministic event ordering, summary fields, loop behavior, and repeated-run determinism. | `tests/test_sg_trace.gd` (7 tests: stable `sort_events` independent of input order, all block reasons in deterministic tick order, summary and event dictionary fields, repeated-run JSON-identical traces across reversed input order, Splitter/Elbow loop running to default `max_ticks` 64 and clamped custom caps, purity token check with no scene-tree/network/persistence dependencies); passed in 97/97 run. | pass |

Additional phase contract coverage: FR-3, FR-4, NFR-1 and NFR-3 are exercised by the 97 passing tests and the clean format/lint/coverage gate.

## Evidence paths

- `games/signal_garden/core/simulation.gd`
- `tests/test_sg_simulation_basic.gd`
- `tests/test_sg_trace.gd`
- `.gd-tools/artifacts/0aacdaa826c442c2a247ea0c35508559/artifacts.json`
- `.gd-tools/coverage/coverage.json`

## Deviations

- `games/signal_garden/core/simulation.gd.uid`, `tests/test_sg_simulation_basic.gd.uid`, `tests/test_sg_trace.gd.uid`: Godot 4.8 generated script UID sidecars; committed alongside the new scripts/tests per the brief.

## Notes

- TDD was followed at the phase level: the simulation tests were added first and failed (`Unable to load suite script`) before `simulation.gd` existed, and trace tests were added and observed failing (untyped `sort_events` argument and forbidden token in a comment) before the fixes.
- The run stops at quiescence when no pulses remain in flight, or at `max_ticks` (default 64, clamped 1–256); returns `ticks_run = 0` and `quiescent` for a null board.
- Trace events are ordered by a deterministic string sort key (category emission < block < flower reception < flower bloom, then cell, direction, fixture id, channel, reason, origin, target, tick), never by dictionary insertion order.
- Bridge, Delay, Filter, and Gate remain Phase 3 work; Phase 2 accepts no pulses on those types (fail-closed `no port`) so they neither crash nor silently pass pulses.
- Pending-tile handling composes with Phase 3: replacing `_accepts_signal` / routing for those tile types is the only extension point needed.
- Uncovered lines (425–429, 435, 439) are only tie-break branches in pulse/cell ordering and negative bounds checks; overall coverage remains far above thresholds.
- The evidence file is committed with the phase deliverables; the exact gate was run on verified head `4753db0` before the evidence-only commit.
- No conductor state files (`plan.md`, `spec.md`, `metadata.json`, `tracks.md`, `conductor/index.md`, product docs, `review.md`, `pr.md`) were modified.

## Primary verification

Independently run by the primary agent on 2026-12-21 at head `fc23120cc69c4c5c358d82ebb633d232e6cccb41` (working tree clean).

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format & lint | `gd-tools check --skip-test` | 0 | No lint issues; format and lint passed. |
| Unit tests & coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 97/97 tests passed, 0 failed, 0 skipped; 99.1% lines, 98.0% branches. |
| Godot import | `godot --headless --path . --import` | 0 | `Godot Engine v4.8.stable.official.6b1d9928d`; headless import completed. |

Combined exact command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` — exit 0.

Accepted deviation: Godot-generated `.uid` sidecars alongside the new simulation and test scripts, consistent with existing baseline scripts; smallest necessary artifacts of headless import.
