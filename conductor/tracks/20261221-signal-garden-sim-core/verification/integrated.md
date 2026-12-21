# Integrated Verification — 20261221-signal-garden-sim-core

- **Track:** 20261221-signal-garden-sim-core — Implement the deterministic Signal Garden simulation core and card validator
- **Date:** 2026-12-21
- **Branch:** `feat/20261221-signal-garden-sim-core`
- **Base:** `main` @ `2e8169e096e0bd3c192a20bb99369d0bb0eeb551`
- **Verified head:** `287d067bf88db8bbdab41b42943810d6d628cd2b` (`287d067`)
- **Result:** verified

## Phase Checkpoints

| Phase | Checkpoint | Evidence |
| --- | --- | --- |
| 1 — Core model, tile geometry, and board state | `1151fea` | `verification/phase-1.md` |
| 2 — Deterministic tick simulation and trace for core tiles | `ed34010` | `verification/phase-2.md` |
| 3 — Advanced tile rules and golden-trace determinism | `d3db6f5` | `verification/phase-3.md` |
| 4 — Card schema v1 and loader | `c3444a8` | `verification/phase-4.md` |
| 5 — Card validator and integrated core scenario | `c122b47` | `verification/phase-5.md` |
| 6 — Documentation sync | `6439756` | `verification/phase-6.md` |

All six phases are verified. Since the final phase checkpoint `6439756`, only conductor state (`plan.md`, `metadata.json`) changed; no non-conductor file changed. Integrated verification reran the full gate independently at `287d067`:
`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`

## Integrated Command Result

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format + lint | `gd-tools check --skip-test` | 0 | Format and lint passed. |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 149 passed, 0 failed, 0 skipped, 1.23s; 98.6% line coverage (min 80%), 96.7% branch coverage (min 70%). |
| Import | `godot --headless --path . --import` | 0 | Godot Engine v4.8.stable.official.6b1d9928d completed. |
| Full gate | exact command above | 0 | All stages passed together. |

## Acceptance Criteria

| ID | Criterion | Phase Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | Ports/rotations 0–3 for all eight tile types plus direction/opposite/rotation helpers. | Phase 1 (`tests/test_sg_tile_rules.gd`) | verified |
| AC-2 | Every board op, defaults, unlocked count, reset/copy, and invalid-edit cases leave state unchanged. | Phase 1 (`tests/test_sg_board_state.gd`) | verified |
| AC-3 | All eight tile rules, single/both channels, simultaneous arrivals, source sides, flower accumulation/bloom ticks, loss/blocking, delay/gate timing, loops/`max_ticks`, quiescent stop, golden traces on repeated runs. | Phases 2–3 (`tests/test_sg_simulation_basic.gd`, `test_sg_trace.gd`, `test_sg_simulation_advanced.gd`, `test_sg_simulation_golden.gd`) | verified |
| AC-4 | Trace events, block reasons, deterministic ordering, and summary fields on fixtures. | Phases 2–3 (`tests/test_sg_trace.gd`, `test_sg_simulation_golden.gd`) | verified |
| AC-5 | Loader accepts valid fixtures and rejects each invalid case with typed errors and no crash; fixtures under `tests/fixtures/` excluded from exports. | Phase 4 (`tests/test_sg_card_definition.gd`, `tests/fixtures/cards/*.json`) | verified |
| AC-6 | Passing solutions, each failure type, locked exclusion from `max_tiles`, mismatched board rejection, and structured result contents. | Phase 5 (`tests/test_sg_card_validator.gd`) | verified |
| AC-7 | Full gate exits 0; repeated simulations byte-identical; no scene-tree/network/persistence dependency in core. | Phase 5 (`tests/test_sg_card_validator.gd`) and this integrated run | verified |
| AC-8 | README/CHANGELOG accurately describe headless core/schema and state no playable board/real cards yet; fixture exclusions verified. | Phase 6 (`README.md`, `CHANGELOG.md`, `export_presets.cfg`, `tests/test_export_presets.gd`) | verified |

## Scope and Purity Confirmation

- Delivered files: six typed headless core scripts under `games/signal_garden/core/` (`sg_types.gd`, `tile_rules.gd`, `board_state.gd`, `simulation.gd`, `card_definition.gd`, `card_validator.gd`) with Godot `.uid` sidecars; test suites and schema v1 fixture cards under `tests/`; README/CHANGELOG documentation and Conductor track artifacts.
- No game scenes, UI/HUD, input, animations, save/profile persistence, sandbox mode, audio, real challenge card content, or postcard metadata were added.
- Core remains pure: no RNG, scene tree, autoloads, network, file writes in simulation/validation, or board mutation; card loading reads local JSON only. Fixture cards remain under `tests/fixtures/cards/` and both export presets exclude `tests/*`.
- No deviations remain open; accepted deviations were Godot import-generated `.uid` sidecars committed alongside new scripts/tests.

## Next Step

Pre-review documentation sync and `conductor-review`.
