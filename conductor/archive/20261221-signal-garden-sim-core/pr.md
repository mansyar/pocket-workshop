## Summary

Implements the pure headless Signal Garden gameplay core under `games/signal_garden/core/`: typed tile/board models, deterministic two-channel tick simulation for all eight tile types with structured trace/summary, a strict schema v1 card JSON loader with board factory, and a card validator for blooms, keep-closed flowers, tile limits, allowed tiles, and board/card layout. Adds schema v1 test fixture cards, comprehensive unit/integration/golden tests, and README/CHANGELOG documentation; no playable UI, save system, or real cards are included.

## Track

- **ID:** `20261221-signal-garden-sim-core`
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261221-signal-garden-sim-core/spec.md`](conductor/archive/20261221-signal-garden-sim-core/spec.md)
- **Plan:** [`conductor/archive/20261221-signal-garden-sim-core/plan.md`](conductor/archive/20261221-signal-garden-sim-core/plan.md)
- **Review:** [`conductor/archive/20261221-signal-garden-sim-core/review.md`](conductor/archive/20261221-signal-garden-sim-core/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Core model, tile geometry, and board state | Typed channels/directions/tiles, rotation-aware ports, `BoardState` operations and validation | verified | `1151fea` | 73/73 tests; Godot `.uid` sidecars accepted as deviations |
| 2: Deterministic tick simulation and trace for core tiles | Pure tick loop with sources, Straight/Elbow/Splitter/Valve, flowers, blocking, trace, quiescent/max-tick stop | verified | `ed34010` | 97/97 tests |
| 3: Advanced tile rules and golden-trace determinism | Bridge, Delay, Filter, Gate rules plus combined golden determinism scenarios | verified | `d3db6f5` | 118/118 tests; all six block reasons and loop/max_ticks covered |
| 4: Card schema v1 and loader | Strict JSON/dictionary card parsing, typed definitions/errors, board factory, fixture cards | verified | `c3444a8` | 131/131 tests; fixtures remain test-only |
| 5: Card validator and integrated core scenario | Validator with typed deterministic failures and loader -> board -> simulation -> validation tests | verified | `c122b47` | 149/149 tests; board reset/mutation avoided |
| 6: Documentation sync | README/CHANGELOG describe headless core and remaining missing work; fixture export exclusion verified | verified | `6439756` | Docs-only phase |
| R1: Review Fixes | Resolve round 1 findings F1-F7 with tests and documentation corrections | verified | `18341ac` | 152/152 tests; 98.7% lines / 96.8% branches |
| Post-review doc sync | Refresh README/CHANGELOG counts, add changelog Fixed entries, clarify spec FR-6 wording | verified | `c1a7264` | Docs/state only; full gate rerun at `c1a7264` |

## Requirements

- [x] `FR-1` - typed Water/Light masks, N/E/S/W directions, eight tile types, rotations 0-3, and rotation-aware port geometry (tests: `tests/test_sg_tile_rules.gd`)
- [x] `FR-2` - BoardState dims 1-12, fixtures/blocked/locked/editable tiles, per-tile state, edit operations, reset/copy, allowed types, unlocked count (tests: `tests/test_sg_board_state.gd`)
- [x] `FR-3` - deterministic synchronous two-channel tick simulation for all eight tile types, sources, flowers, loss/blocking, delay/gate timing, quiescent/max_ticks stop, no board mutation (tests: `tests/test_sg_simulation_basic.gd`, `tests/test_sg_simulation_advanced.gd`, `tests/test_sg_simulation_golden.gd`)
- [x] `FR-4` - deterministic trace/summary with emissions, blocks/reasons, flower receptions/blooms, stable ordering (tests: `tests/test_sg_trace.gd`, `tests/test_sg_simulation_golden.gd`)
- [x] `FR-5` - schema v1 card JSON loader with strict typed structured errors, typed definitions, board factory, and test-only fixtures (tests: `tests/test_sg_card_definition.gd`, `tests/fixtures/cards/*.json`)
- [x] `FR-6` - validator checks bloom targets, keep-closed, `max_tiles` over unlocked tiles only, allowed types, and board/card layout without resetting/mutating the supplied board (tests: `tests/test_sg_card_validator.gd`)
- [x] `NFR-1` - deterministic and pure core: no RNG, scene tree, autoloads, network, or file writes in simulation/validation; no board mutation
- [x] `NFR-2` - typed GDScript, clean format/lint, tests within 5s timeout, coverage above 80% lines / 70% branches (152 tests; 98.7% / 96.8%)
- [x] `NFR-3` - bounded dimensions 1-12, `max_ticks` 1-256, malformed input reported without crashing
- [x] `NFR-4` - local card JSON only; no persistence/telemetry; fixture cards excluded from exports via `tests/*` exclusion
- [x] `NFR-5` - README/CHANGELOG accurately describe the headless core/schema and state that no playable board or real cards exist yet
- [x] `AC-1` - port geometry and rotation/direction helpers covered for all eight tile types
- [x] `AC-2` - board operations, defaults, reset/copy, unlocked count, and invalid-edit no-mutation covered
- [x] `AC-3` - all tile rules, channels, simultaneous arrivals, flower timing, blocking, delay/gate timing, loops/max_ticks, quiescence, and repeated-run golden traces covered
- [x] `AC-4` - trace events, block reasons, deterministic ordering, and summary fields covered
- [x] `AC-5` - loader valid fixtures and every invalid case with typed errors, no crash, fixtures excluded from exports
- [x] `AC-6` - passing solutions, every failure type, locked exclusion from `max_tiles`, mismatched boards, structured results covered
- [x] `AC-7` - full gate exits 0; repeated simulations byte-identical; no scene-tree/network/persistence dependency
- [x] `AC-8` - README/CHANGELOG accurate and fixture exclusion verified

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| lint + format | `gd-tools check --skip-test` | pass (exit 0) | `conductor/archive/20261221-signal-garden-sim-core/verification/integrated.md` at `c1a7264` |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (152/152; 98.7% lines / 96.8% branches) | `conductor/archive/20261221-signal-garden-sim-core/verification/integrated.md` at `c1a7264` |
| import | `godot --headless --path . --import` | pass (exit 0) | `conductor/archive/20261221-signal-garden-sim-core/verification/integrated.md` at `c1a7264` |
| full gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | pass (exit 0) | `conductor/archive/20261221-signal-garden-sim-core/verification/integrated.md` at `c1a7264` |

## Review

- **Verdict:** `PASS`
- **Rounds:** 2
- **Fixed:** 7 findings (F1-F7 resolved in Phase R1 `18341ac`)
- **Accepted/deferred:** 0 (see `review.md`; no open debt or issues)

## Deviations and risks

- Godot 4.8 generated `.uid` sidecars for new core scripts and test scripts were committed alongside their sources as accepted deviations; no open deviations remain.
- This track is headless only: there is no playable board, UI/HUD, input, save/profile, sandbox, audio, real challenge card content, or postcard metadata. RM-3 (UI) and RM-4 (real cards) are the next consumers.
- No runtime dependencies were added; `games/signal_garden/data/` does not exist yet and is marked planned for RM-4.

## Follow-ups

- none

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No migrations, feature flags, or persisted user data are involved; reverting removes the headless core, tests, fixtures, and documentation updates.
