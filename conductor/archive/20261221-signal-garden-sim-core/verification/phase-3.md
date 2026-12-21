# Phase 3 Verification Evidence — Advanced tile rules and golden-trace determinism

- **Track:** 20261221-signal-garden-sim-core
- **Phase:** 3 — Advanced tile rules and golden-trace determinism
- **Date:** 2026-12-21
- **Branch:** feat/20261221-signal-garden-sim-core
- **Base commit:** `6bac6ee88268f1fcb4f39c423558cd2cee74418d`
- **Head commit (verified):** `83158196f0f81d5ef6c2f04568e5bb8db8c03938`
- **Task commits:** `3223d7a` (P3.T1), `6a7a04a` (P3.T2), `8315819` (P3.T3)
- **Result:** verified

## Verification command

Exact Phase 3 gate, run synchronously in the foreground:

`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`

## Commands

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format & lint | `gd-tools check --skip-test` | 0 | No lint issues; format and lint passed. |
| Unit tests & coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 118/118 tests passed, 0 failed, 0 skipped; 98.2% line coverage (threshold 80%), 96.9% branch coverage (threshold 70%). Uncovered lines reported only in `simulation.gd`: 226–228, 324–326, 472–473, 532–536. |
| Godot import | `godot --headless --path . --import` | 0 | `Godot Engine v4.8.stable.official.6b1d9928d`; headless import completed cleanly with no new generated files left uncommitted. |
| Full gate (combined) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All three layers passed in the exact required chain. |

## Acceptance criteria

| ID | Criterion | Evidence | Status |
|---|---|---|---|
| AC-3 | Tests cover all eight tile rules, single and both channels, simultaneous arrivals, multiple source sides, flower accumulation and bloom ticks, loss and block reasons, delay and gate timing, loops with `max_ticks`, quiescent stop, and identical golden traces across repeated runs. | `tests/test_sg_simulation_advanced.gd` (18 tests): Bridge opposite-side routing for all rotations, vertical channel preservation, simultaneous opposite/cross arrivals without channel mixing; Delay one-tick lag for all rotations, independent ports/channels, and chained latency; Filter selected channel pass/block (`filtered`) for both channels and all rotations, both channels together, and channel edit between runs without board mutation; Gate same-tick control pass in both signal directions, rotation-aware control port, closed blocks (`gate closed`), early and late control timing consumed, control-only consumption, and simultaneous two-side signal routing. `tests/test_sg_simulation_golden.gd` (3 tests): all-eight-tile combined board with quiescent stop at tick 8, two flower blooms and one non-bloom, per-tick event counts `[3, 3, 3, 3, 5, 2, 1, 2]`; all six block reasons in deterministic order (`blocked cell`, `no port`, `closed valve`, `empty`, `filtered`, `gate closed`); loop with `max_ticks` 12 and default 64, bridge/delay/filter emissions, no filtered blocks, source-cell `no port` blocks, and identical canonical JSON across repeated and reordered-config runs. Existing core/trace suites remain green; 118/118 tests passed. | pass |
| AC-4 | Tests assert trace events, block reasons, deterministic event ordering, and all summary fields on fixture scenarios. | Golden tests assert explicit emissions, receptions, blooms, block order/cells/channels, `ticks_run`, `stop_reason`, flower states (`bloomed`, `bloom_tick`, accumulated/required channels), and canonical `to_dictionary()` JSON equality across repeated runs and reversed fixture/tile declaration order. Advanced tests also assert summary and event fields for every new tile rule. Existing `tests/test_sg_trace.gd` (7 tests) continues to cover stable sorting, summary fields, and determinism. | pass |

Additional phase contract coverage: FR-3, FR-4, and NFR-1 are exercised by the 118 passing tests and the clean format/lint/coverage gate; simulation remains pure and does not mutate `BoardState` across runs.

## Evidence paths

- `games/signal_garden/core/simulation.gd`
- `tests/test_sg_simulation_advanced.gd`
- `tests/test_sg_simulation_golden.gd`
- `.gd-tools/artifacts/73b7048842e648e78f7b65efd247f3f4/artifacts.json`
- `.gd-tools/coverage/coverage.json`

## Deviations

- `tests/test_sg_simulation_advanced.gd.uid`, `tests/test_sg_simulation_golden.gd.uid`: Godot 4.8 generated script UID sidecars; committed alongside the new test scripts per the brief.

## Notes

- TDD was followed for P3.T1 and P3.T2: advanced Bridge/Delay/Filter tests were run first and failed 11/11 before implementation; Gate tests were then added and failed 8 new cases before Gate implementation. Golden tests (P3.T3) verify the now-complete core behavior without further simulation changes.
- Bridge and Filter use explicit opposite-side routing so arrivals never broadcast or merge channels; Bridge keeps each pulse's channel mask independently for simultaneous opposite and cross arrivals.
- Delay queues a `DelayedEmission` per arrival port (`due_tick = tick + 1`), preserving channel mask and rotation-aware exit direction; the run loop only stops quiescent once both in-flight pulses and pending delays are empty.
- Filter blocks unselected channel bits as `filtered` while passing selected bits; mixed-channel arrivals emit a `filtered` block for the rejected channel and continue only the selected channel.
- Gate pre-scans same-tick control-port arrivals into `open_gates`; control-port pulses are consumed silently (no emission and no block), signal pulses pass only through an open gate, and unopened signal arrivals record `gate closed`. Control-only and wrong-tick control pulses produce no output.
- Event ordering and pulse/cell processing remain explicitly sorted; golden runs produce byte-identical canonical JSON across repeated runs and reversed fixture/tile declaration order, and board snapshots are unchanged.
- The evidence file is committed with the phase deliverables; the exact gate was run on verified head `8315819` before the evidence-only commit.
- No conductor state files (`plan.md`, `spec.md`, `metadata.json`, `tracks.md`, `conductor/index.md`, product docs, `review.md`, `pr.md`) were modified.

## Primary verification

Verified independently by the primary agent on head `bda8f3f` (checkpoint; tree clean, no state or secret violations, only Godot-generated `.uid` sidecars outside `Touches`, evidence exists, squashable range `3223d7a..bda8f3f`):

- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit code: 0
- Result: format/lint passed; 118/118 tests passed; 98.2% line coverage and 96.9% branch coverage; Godot 4.8 headless import exited 0.
- Accepted deviations: `tests/test_sg_simulation_advanced.gd.uid` and `tests/test_sg_simulation_golden.gd.uid` are Godot 4.8 generated sidecars consistent with the repository baseline.
- Acceptance: AC-3 and AC-4 satisfied by the independent gate and the evidence above.
