# Phase 5 Verification — Card Validator and Integrated Core Scenario

- **Track:** 20261221-signal-garden-sim-core
- **Phase:** 5 — Card validator and integrated core scenario
- **Date:** 2026-12-21
- **Branch:** `feat/20261221-signal-garden-sim-core`
- **Base commit:** `1a0a07cafcfbf214f57413054df0475754cde0f4`
- **Head commit:** `de13625bf4b998c542e7ed36edc450577bb14a2c` (`de13625`)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format + lint | `gd-tools check --skip-test` | 0 | Format passed; lint passed with 0 warnings/errors across 22 files. |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 149 passed, 0 failed, 0 skipped, 0.91s; 98.6% line coverage (min 80%), 96.7% branch coverage (min 70%). |
| Import | `godot --headless --path . --import` | 0 | Godot Engine v4.8.stable headless import completed and generated `.uid` sidecars. |
| Full gate (exact) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All stages passed together; 149/149 tests green with coverage thresholds exceeded. |

Earlier TDD runs: `tests/test_sg_card_validator.gd` initially failed to load before `card_validator.gd` existed (exit 1); targeted tests then passed 18/18 after implementation (exit 0). One initial lint error (`class-definitions-order` in `card_validator.gd`) was fixed by ordering `FailureCode` before constants.

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-6 | Validator tests cover passing solutions, each failure type, locked-tile exclusion from `max_tiles`, mismatched-board rejection, and structured result contents. | `tests/test_sg_card_validator.gd` (18 tests) exercises passing loaded-fixture solutions, multiple distinct wirings, bloom target/keep-closed/max-tiles/disallowed-tile failures, all layout mismatches (dimensions, blocked, source, flower, locked type/rotation/state/flag/missing/extra), multi-failure deterministic order, null arguments, typed failure/result helpers, and repeated-run purity. | verified |
| AC-7 | The full gate exits 0; repeated simulations are byte-identical; core has no scene-tree, network, or persistence dependency. | Exact full gate exited 0; 149/149 tests passed at 98.6% lines / 96.7% branches; integrated scenario in `tests/test_sg_card_validator.gd` asserts byte-identical repeated validation/simulation dictionaries, board snapshot immutability, and standalone simulation equality; token scans cover all six core scripts for scene-tree/network/write/RNG tokens and `card_validator.gd` for `FileAccess`/`OS.`/`ProjectSettings`. | verified |

Related contract coverage: FR-6 (all validator steps), NFR-1 (determinism/purity/no mutation), NFR-2 (typed GDScript, format/lint, 5s timeout, coverage thresholds), NFR-3 (finite bounded simulation via `max_ticks` and structured handling), NFR-4 (validator has no I/O; loader reads only local fixture JSON for the integrated scenario).

## Integrated Scenario Evidence

`test_integrated_loader_board_simulation_validation_scenario` loads `tests/fixtures/cards/fixture_channels.json` via loader text/file → `create_board()` → removes a tile and resets to restore initial state → edits filter channel, toggles valve, places straights and an elbow, rotates the elbow → inspects `Simulation.run` trace (ticks_run 6, quiescent, two receptions, emissions > 0, flower_all bloom tick 6 with both channels, flower_closed unbloomed) → validates pass with 5 unlocked tiles under `max_tiles` 7 → repeats deterministically with unchanged board snapshot and standalone simulation equality → replays from JSON text identically → toggles valve closed and validates deterministic bloom-target failure with closed-valve block reason.

## Evidence Paths

- `games/signal_garden/core/card_validator.gd`
- `games/signal_garden/core/card_validator.gd.uid`
- `tests/test_sg_card_validator.gd`
- `tests/test_sg_card_validator.gd.uid`
- `tests/fixtures/cards/fixture_channels.json`
- `tests/fixtures/cards/fixture_locked.json`
- `tests/fixtures/cards/fixture_keep_closed.json`
- `.gd-tools/artifacts/ee480ec32a4f49c99879024216ec59de/artifacts.json`

## Deviations

| File | Reason |
| --- | --- |
| `games/signal_garden/core/card_validator.gd.uid` | Godot import-generated `.uid` sidecar for the new validator script; committed alongside as required. |
| `tests/test_sg_card_validator.gd.uid` | Godot import-generated `.uid` sidecar for the new test script; committed alongside as required. |

## Notes

- Commits: `7e756d6` (failing tests and new fixture cards) and `de13625` (validator implementation, test-wiring assertion refinement, and `.uid` sidecars).
- Implementation maps the brief's generic `CardDefinition`/`Simulation` names to existing `SgCardDefinition.CardDefinition` and `SgSimulation`.
- This evidence file is left uncommitted for the primary state commit, as allowed by the brief; no conductor state, product docs, or files outside Touches were modified.

## Primary verification

- Independently checked at head `de13625bf4b998c542e7ed36edc450577bb14a2c` from phase base `1a0a07cafcfbf214f57413054df0475754cde0f4`.
- Phase guard: working tree clean before evidence; no conductor state or secret violations; only Godot-generated `.uid` sidecars outside Touches (accepted); reported commits `7e756d6`, `de13625`; evidence present; squashable.
- Full gate rerun by primary: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` → exit 0; format/lint passed; 149/149 tests passed in 1.06s; coverage 98.6% lines / 96.7% branches; Godot 4.8 headless import exited 0.
- Accepted deviations: `games/signal_garden/core/card_validator.gd.uid`, `tests/test_sg_card_validator.gd.uid` (import-generated sidecars).
- Verified validator checks and deterministic ordering in `games/signal_garden/core/card_validator.gd` and AC-6/AC-7 coverage in `tests/test_sg_card_validator.gd`.
