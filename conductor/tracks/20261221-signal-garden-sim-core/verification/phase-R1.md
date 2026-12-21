# Phase R1 Verification — Review Fixes

- **Track:** 20261221-signal-garden-sim-core
- **Phase:** R1 — Review Fixes
- **Date:** 2026-12-21
- **Branch:** `feat/20261221-signal-garden-sim-core`
- **Base commit:** `6122a267c47c056d880bcadc2211e35a423826a4`
- **Head commit:** `584ed12489f674d74198bbfef5849cd0e46bcb3d` (`584ed12`)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format + lint | `gd-tools check --skip-test` | 0 | Format passed; lint passed with no issues (22 files checked). |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 152 passed, 0 failed, 0 skipped, 1.26s; 98.7% line coverage (min 80%), 96.8% branch coverage (min 70%). |
| Import | `godot --headless --path . --import` | 0 | Godot Engine v4.8.stable.official.6b1d9928d headless import completed. |
| Full gate (exact) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All stages passed together; 152/152 tests green with coverage thresholds exceeded. |

## Findings Resolution

| Finding | Fix summary | Files | Tests | Status |
| --- | --- | --- | --- | --- |
| F1 | `load_file(path)` now opens via `FileAccess.open(path, FileAccess.READ)`; a null handle returns structured `FILE_ERROR` at path `$` with a message containing the path and `FileAccess.get_open_error()`. Missing-file behavior remains `FILE_ERROR`. | `games/signal_garden/core/card_definition.gd` | `test_load_file_unreadable_path_returns_file_error` (directory path `res://tests/fixtures/cards` returns structured `FILE_ERROR`, no crash); existing missing-file assertions retained. | resolved |
| F2 | README validator bullet now states validation runs a clean tick-1 simulation against the supplied card board without mutating or resetting it (preserving player edits); reset claim removed. | `README.md` | Documentation review; 152/152 tests unaffected. | resolved |
| F3 | Documented on `parse_json` that Godot JSON numbers parse as floats and finite integer-valued floats in `[-2^53, 2^53]` are normalized to ints before dictionary validation (`1.0` accepted, fractional rejected with `WRONG_SCHEMA_VERSION` / `WRONG_TYPE`). Added direct `parse_json` tests for `schema_version: 1.5`, `board.width: 3.5`, and integer-valued `1.0`. | `games/signal_garden/core/card_definition.gd`, `tests/test_sg_card_definition.gd` | `test_parse_json_rejects_fractional_floats_and_accepts_integer_valued_floats` asserts null card, non-empty errors, `WRONG_SCHEMA_VERSION` / `WRONG_TYPE`, `board.width` error path, and acceptance of `1.0`. | resolved |
| F4 | Replaced `_event_sort_key` string-key comparison in `event_less_than` with ordered direct field comparisons (type order, `cell.y`, `cell.x`, `direction`, `fixture_id`, `channel`, `reason`, `from_cell.y`, `from_cell.x`, `target_cell.y`, `target_cell.x`, `tick`); removed `_event_sort_key`. Used a small `_compare_field` helper to stay within lint return limits with identical ordering. | `games/signal_garden/core/simulation.gd` | Existing simulation basic, advanced, trace, and golden suites all pass unchanged (46 targeted simulation/trace/golden tests; full gate 152/152). | resolved |
| F5 | README project layout line now reads `games/signal_garden/data/ # planned for RM-4; not yet created`. | `README.md` | Documentation review; layout alignment preserved. | resolved |
| F6 | Repurposed stale pending-`FILTER` test as a concrete Filter pass test: asserts board snapshot unchanged, 3 ticks to quiescent, water emission from `(1,0)` east to `(2,0)` at tick 2 with no blocks, and bloom tick 3 accumulating water. | `tests/test_sg_simulation_basic.gd` | `test_filter_tile_passes_selected_channel_without_board_mutation` | resolved |
| F7 | Added Delay-aligned Gate test: signal path uses two straights and control path uses one Delay so both arrive at the Gate on tick 4; asserts bloom on tick 5, Gate emits water east at tick 4, and no block events (`gate closed`) anywhere in the trace. Complements the late/closed Delay-to-Gate test. | `tests/test_sg_simulation_advanced.gd` | `test_gate_opens_when_delay_aligned_control_arrives_with_signal` | resolved |

## Evidence Paths

- `games/signal_garden/core/card_definition.gd`
- `games/signal_garden/core/simulation.gd`
- `README.md`
- `tests/test_sg_card_definition.gd`
- `tests/test_sg_simulation_basic.gd`
- `tests/test_sg_simulation_advanced.gd`
- `.gd-tools/artifacts/98e4f5bf454b4e6b9e074db5f97987e6/artifacts.json`

## Deviations

None. Only files under Touches and this evidence file were changed. No new `.uid` sidecars or other generated files appeared; working tree was clean after the exact verification command.

## Notes

- Task commits:
  - R1.T1: `ea2e465` — `fix(cards): classify unreadable card files as FILE_ERROR`
  - R1.T2: `06e906a` — `docs(readme): clarify validator simulation preserves supplied board`
  - R1.T3: `666d3d1` — `fix(cards)!: document and test JSON number normalization`
  - R1.T4: `3d8c3e1` — `fix(sim): compare trace events directly by field`, followed by `584ed12` — `fix(sim): keep event comparator within lint return limit`
  - R1.T5: `9c28716` — `docs(readme): mark signal garden data directory as future RM-4 work`
  - R1.T6: `575ad0f` — `test(sim): assert filter pass behavior and board immutability`
  - R1.T7: `3d4b223` — `test(sim): cover delay-aligned gate opening with signal`
- Test count increased from the 149 baseline to 152 (three new tests: F1 unreadable path, F3 fractional/1.0 normalization, F7 delay-aligned gate; F6 repurposed an existing test without changing count).
- Coverage improved from 98.6% lines / 96.7% branches to 98.7% lines / 96.8% branches, above the 80% / 70% thresholds; uncovered lines reported by `--show-uncovered` are pre-existing paths outside this phase's changes.
- The exact verification command was run synchronously in the foreground after all fixes; exit code 0.
- This evidence file is left uncommitted for the primary state commit, as allowed by the brief; no conductor state files or product docs were modified.

## Primary verification

- **Verified by:** primary orchestrator independently on 2026-12-21.
- **Reported task commits:** `ea2e465`, `06e906a`, `666d3d1`, `3d8c3e1`, `9c28716`, `575ad0f`, `3d4b223`, `584ed12` (squashable against base `6122a26`; no unreported commits, no state or secret violations, all changed application files within Phase R1 Touches, no deviations).
- **Diff reviewed:** `card_definition.gd` now opens files via `FileAccess.open` and classifies unreadable paths as `FILE_ERROR`; `simulation.gd` compares trace events directly by field in deterministic order; README wording now matches validator behavior and marks the future data directory; tests cover unreadable file, fractional JSON numbers, Filter pass immutability, and Delay-aligned Gate opening.
- **Exact verification command at head `584ed12`:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
  - Exit code: 0
  - Format/lint: passed with no lint issues
  - Tests: 152 passed, 0 failed, 0 skipped, 1.29s
  - Coverage: 98.7% lines (threshold 80%), 96.8% branches (threshold 70%)
  - Godot import: Godot Engine v4.8.stable.official.6b1d9928d completed
- **Findings status:** F1–F7 verified resolved; accepted for squash and delta re-review round 2.
