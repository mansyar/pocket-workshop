# Phase 4 Verification Evidence — Card schema v1 and loader

- **Track:** 20261221-signal-garden-sim-core
- **Phase:** 4 — Card schema v1 and loader
- **Date:** 2026-12-21
- **Branch:** feat/20261221-signal-garden-sim-core
- **Base commit:** `c828f106d115feaf087a04e0a648bdbc8018331c`
- **Head commit (verified):** `9832a1e681c5c5100bb49d8f9fb1d7621f45e0d3`
- **Task commits:** `71f6a30` (P4.T2 tests and fixtures), `9832a1e` (P4.T1/P4.T2 implementation, loader, board factory, UID sidecars)
- **Result:** verified

## Verification command

Exact Phase 4 gate, run synchronously in the foreground:

`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`

## Commands

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format & lint | `gd-tools check --skip-test` | 0 | No lint issues; format and lint passed. |
| Unit tests & coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 131/131 tests passed, 0 failed, 0 skipped; 98.5% line coverage (threshold 80%), 97.0% branch coverage (threshold 70%). `card_definition.gd` uncovered lines 776–778, 784–785 and branches 256/257/776/784/970; `simulation.gd` uncovered lines 226–228, 324–326, 472–473, 532–536. |
| Godot import | `godot --headless --path . --import` | 0 | `Godot Engine v4.8.stable.official.6b1d9928d`; headless import completed cleanly. |
| Full gate (combined) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All three layers passed in the exact required chain. |

## Acceptance criteria

| ID | Criterion | Evidence | Status |
|---|---|---|---|
| AC-5 | Card schema v1 loads from Dictionary/JSON into typed definitions, maps into `BoardState` via `create_board()`, and rejects every malformed/inconsistent card with structured typed errors and no crash. | `games/signal_garden/core/card_definition.gd`: `parse_dictionary`, `parse_json`, `load_file`, typed `CardError(code, path, message)`, `ParseResult` (`card`/`errors`, `is_ok`, `has_error_code`), enum error codes distinguishing malformed JSON, non-object root, file error, wrong schema version, missing/unknown key, wrong type, invalid value/range, duplicate ID, overlapping cell, out-of-bounds, source side leaving board, invalid allowed_tiles, invalid bloom_targets, unknown/overlapping constraint ID, disallowed initial tile type, and incompatible tile state. `create_board()` returns `BoardState.CreationResult` preserving locked tiles, fixture channels/sides, blocked cells, initial valve/filter state, and allowed tile types. `tests/test_sg_card_definition.gd` (13 test methods, 131 total tests green) covers valid fixture loading from disk, JSON/dictionary parity, malformed JSON and non-object roots, missing file, all root/hint/board/fixture/tile/state key/type/value/range checks, defaults, unique fixture ID namespace, cell overlaps and bounds, source sides leaving the board, tile-state compatibility, disallowed initial tile types, empty/duplicate/unknown allowed_tiles and bloom_targets, keep_closed existence/overlap, `max_tiles: 0`, `max_ticks` 1–256, multiple collected errors, typed result/error objects, independent boards from `create_board()`, and purity token checks. Fixture cards `tests/fixtures/cards/fixture_basic.json` and `fixture_defaults.json` load from disk. Fixtures remain under `tests/fixtures/`, covered by `exclude_filter="addons/gd-tools-*,tests/*,art/recipes/*,conductor/*"` in `export_presets.cfg`. | pass |

Additional phase contract coverage: FR-5, NFR-2, and NFR-3 are exercised by the 13 card tests (131/131 total passing) and the clean format/lint/coverage/import gate; card parsing has no scene-tree, autoload, network, persistence/write, or RNG dependencies.

## Evidence paths

- `games/signal_garden/core/card_definition.gd`
- `tests/test_sg_card_definition.gd`
- `tests/fixtures/cards/fixture_basic.json`
- `tests/fixtures/cards/fixture_defaults.json`
- `.gd-tools/artifacts/814a8ea225704d38908911dcd626bd75/artifacts.json`
- `.gd-tools/coverage/coverage.json`

## Deviations

- `games/signal_garden/core/card_definition.gd.uid`, `tests/test_sg_card_definition.gd.uid`: Godot 4.8 generated script UID sidecars; committed alongside the new script and test per the brief.

## Notes

- TDD was followed: `tests/test_sg_card_definition.gd` and both fixture cards were committed first in `71f6a30` and failed before `card_definition.gd` existed; implementation then passed the 13 card tests and the full gate.
- JSON parsing normalizes finite integral JSON numbers (Godot's `JSON.parse_string` yields floats) to ints before `parse_dictionary`; `parse_dictionary` itself remains strict and rejects floats as `WRONG_TYPE`, preserving no silent coercion from callers.
- `cards` parsing collects multiple errors in deterministic key order (`MISSING_KEY`, `UNKNOWN_KEY`, then per-field errors) and reports dotted paths such as `board.sources[0].id` and `board.initial_tiles[0].state.valve_open`; root JSON errors use path `$`.
- `to_board_config()` returns fresh nested config dictionaries and `create_board()` creates independent `BoardState` instances via `BoardState.create`, preserving blocked cells, fixtures, initial tile state/locks, and allowed tile types.
- The exact gate was run on verified head `9832a1e` and the evidence-only commit follows it.
- No conductor state files (`plan.md`, `spec.md`, `metadata.json`, `tracks.md`, `conductor/index.md`, product docs, `review.md`, `pr.md`) were modified.

## Primary verification

Verified independently by the primary agent on head `2704565` (checkpoint; tree clean, no state or secret violations, only Godot-generated `.uid` sidecars outside `Touches`, evidence exists, squashable range `71f6a30..2704565`):

- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit code: 0
- Result: format/lint passed; 131/131 tests passed; 98.5% line coverage and 97.0% branch coverage; Godot 4.8 headless import exited 0.
- Accepted deviations: `games/signal_garden/core/card_definition.gd.uid` and `tests/test_sg_card_definition.gd.uid` are Godot 4.8 generated sidecars consistent with the repository baseline.
- Acceptance: AC-5 satisfied by the independent gate and the evidence above; fixture cards remain under `tests/fixtures/cards/` (covered by the existing `tests/*` export exclusion).
