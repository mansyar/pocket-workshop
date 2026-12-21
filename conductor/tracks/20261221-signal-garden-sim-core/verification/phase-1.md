# Phase 1 Verification Evidence — Core model, tile geometry, and board state

- **Track:** 20261221-signal-garden-sim-core
- **Phase:** 1 — Core model, tile geometry, and board state
- **Date:** 2026-12-21
- **Branch:** feat/20261221-signal-garden-sim-core
- **Base commit:** `81e7f12a5c8e0f4331024f0713ccc7ccdd621e46`
- **Head commit (verified):** `56d76fecd189b3fa76d5260486210aba547aed14`
- **Task commits:** `d6fc246` (P1.T1), `56d76fe` (P1.T2)
- **Result:** verified

## Verification command

Exact Phase 1 gate, run synchronously in the foreground:

`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`

## Commands

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format & lint | `gd-tools check --skip-test` | 0 | No lint issues; format and lint passed; 13 files checked. |
| Unit tests & coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 73/73 tests passed, 0 failed; 100.0% line coverage (threshold 80%), 100.0% branch coverage (threshold 70%). |
| Godot import | `godot --headless --path . --import` | 0 | Headless import completed cleanly. |
| Full gate (combined) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All three layers passed in the exact required chain. |

## Acceptance criteria

| ID | Criterion | Evidence | Status |
|---|---|---|---|
| AC-1 | Port geometry tests cover all eight tile types at rotations 0–3 plus direction, opposite, and rotation helpers. | `tests/test_sg_tile_rules.gd` (40 tests covering direction/channel/tile-type helpers, all eight tiles at rotations 0–3, Gate control-port rotation, invalid inputs, TileState equality/copy); passed in 73/73 test run. | pass |
| AC-2 | Board tests cover every board operation, defaults, unlocked tile count, reset/copy deep-copy behavior, and each invalid-edit case leaving state unchanged. | `tests/test_sg_board_state.gd` (20 tests covering default 7×7, dimensions 1–12, fixtures/blocked/initial tiles, allowed tile types, place/rotate/remove/toggle valve/set filter channel, reset, deep copy, unlocked count, order independence, typed BoardError, invalid edits leaving snapshots unchanged, no scene-tree/persistence tokens in core); passed in 73/73 test run. | pass |

Additional phase contract coverage: FR-1, FR-2, NFR-1 and NFR-2 are exercised by the 73 passing tests and the clean format/lint/coverage gate.

## Evidence paths

- `games/signal_garden/core/sg_types.gd`
- `games/signal_garden/core/tile_rules.gd`
- `games/signal_garden/core/board_state.gd`
- `tests/test_sg_tile_rules.gd`
- `tests/test_sg_board_state.gd`
- `.gd-tools/artifacts/92df7a52980747528abeeabf879400e4/artifacts.json`
- `.gd-tools/coverage/coverage.json`

## Deviations

- `games/signal_garden/core/sg_types.gd.uid`, `games/signal_garden/core/tile_rules.gd.uid`, `games/signal_garden/core/board_state.gd.uid`, `tests/test_sg_tile_rules.gd.uid`, `tests/test_sg_board_state.gd.uid`: Godot 4.8 generated script UID sidecars during headless import; committed alongside the new scripts, consistent with existing baseline scripts.

## Notes

- TDD was followed: failing test files were added before the corresponding implementation, then implementation and formatting were completed until the exact gate passed.
- The evidence file is committed with the phase deliverables; the exact gate was run on verified head `56d76fe` before the evidence-only commit(s).
- No conductor state files (`plan.md`, `spec.md`, `metadata.json`, `tracks.md`, `conductor/index.md`, product docs, `review.md`, `pr.md`) were modified.

## Primary verification

Independently run by the primary agent on 2026-12-21 at head `5afa1bbeed7b6385104b83df08d173749e5bec84` (working tree clean).

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format & lint | `gd-tools check --skip-test` | 0 | No lint issues; format and lint passed. |
| Unit tests & coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 73/73 tests passed, 0 failed, 0 skipped; 100.0% lines, 100.0% branches. |
| Godot import | `godot --headless --path . --import` | 0 | `Godot Engine v4.8.stable.official.6b1d9928d`; headless import completed. |

Combined exact command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` — exit 0.

Accepted deviation: Godot-generated `.uid` sidecars alongside the new scripts/tests, consistent with existing baseline scripts; smallest necessary artifacts of headless import.
