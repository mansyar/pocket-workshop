# Review: Implement the deterministic Signal Garden simulation core and card validator

- **Track:** `20261221-signal-garden-sim-core`
- **Type:** `feature`
- **Branch:** `feat/20261221-signal-garden-sim-core`
- **Range:** `2e8169e096e0bd3c192a20bb99369d0bb0eeb551..414ff0f6523cc751e6b381bb846afde6b8e2bec0`
- **Date:** `2026-12-21T18:18:00+11:00`
- **Verdict:** `PASS`

## Summary

The headless Signal Garden simulation core cleanly satisfies FR-1 through FR-6,
NFR-1 through NFR-5, and AC-1 through AC-8 with no Critical or High defects.
All eight tile rules, rotation-aware geometry, channel masks, synchronous tick
timing, block reasons, golden-trace determinism, card schema v1 validation,
validator constraints, purity boundaries, and export exclusions match the
specification. Review identified two Medium findings (`load_file` open-error
misclassification and misleading README wording about validator reset
semantics) and five Low hygiene, edge-case, and test-gap findings, all accepted
for a Review Fixes phase.

Round 2 delta re-review: all seven findings (F1–F7) were fixed at their root
causes in Phase R1 (`18341ac`); the fix delta (`6122a26..18341ac`) was reviewed
with no new findings, no regressions, and no contract drift. Final verdict:
`PASS` (0 Critical, 0 High, 0 Medium, 0 Low).

Volume strategy: the non-`conductor/` diff is large (35 files, 8,296
insertions, 19 deletions). Reviewed each phase checkpoint diff
(`81e7f12..1151fea`, `1151fea..ed34010`, `ed34010..d3db6f5`,
`d3db6f5..c3444a8`, `c3444a8..c122b47`, `c122b47..6439756`) plus the
cross-phase integration diff; duplicate observations were merged.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| lint + format | `gd-tools check --skip-test` | pass (exit 0) | `verification/phase-R1.md` at `18341ac` |
| test + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (152/152, 98.7% lines / 96.8% branches) | `verification/phase-R1.md` at `18341ac` |
| typecheck / import | `godot --headless --path . --import` | pass (exit 0) | `verification/phase-R1.md` at `18341ac` |

Freshness: `git diff --name-only 584ed12..18341ac -- . ':!conductor'` and
`git diff --name-only 18341ac..HEAD -- . ':!conductor'` are empty (the squashed
tree at `18341ac` matches verified head `584ed12` outside `conductor/`, and
`414ff0f` updates only conductor state files). Round 1 reused
`verification/integrated.md` at `287d067` (149/149, 98.6%/96.7%).

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1 `sg_types.gd`, `tile_rules.gd` | `tests/test_sg_tile_rules.gd` | covered |
| FR-2 | P1 `board_state.gd` | `tests/test_sg_board_state.gd` | covered |
| FR-3 | P2/P3 `simulation.gd` | `tests/test_sg_simulation_basic.gd`, `test_sg_simulation_advanced.gd`, `test_sg_simulation_golden.gd` | covered (F7 resolved in R1) |
| FR-4 | P2/P3 `simulation.gd` trace/summary/sort | `tests/test_sg_trace.gd`, `test_sg_simulation_golden.gd` | covered (F4 resolved in R1) |
| FR-5 | P4 `card_definition.gd`, 5 fixtures | `tests/test_sg_card_definition.gd` | covered (F1/F3 resolved in R1) |
| FR-6 | P5 `card_validator.gd` | `tests/test_sg_card_validator.gd` | covered (F2 resolved in R1) |
| NFR-1 | Pure `RefCounted` core; board copy; sorted keys/pulses/events | Determinism, snapshot, and purity-token tests | covered |
| NFR-2 | Typed GDScript across 6 core scripts | Full gate in `integrated.md` | covered |
| NFR-3 | Bounds 1–12, `max_ticks` 1–256, non-fatal malformed input | Bounds and malformed-input tests | covered |
| NFR-4 | Local JSON read only; fixtures excluded by `tests/*` | `export_presets.cfg`, `tests/test_export_presets.gd` | covered |
| NFR-5 | P6 `README.md`, `CHANGELOG.md` | `verification/phase-6.md` | covered (F2/F5 resolved in R1) |
| AC-1..AC-8 | P1–P6 | `verification/phase-1.md`..`phase-6.md`, `integrated.md` | covered |

## Findings

All findings below were resolved in Phase R1 (`18341ac`) and verified resolved
by the round 2 re-review; they are retained for history.

### Critical

- none

### High

- none

### Medium

- **F1 — Unreadable files in `load_file` are misclassified as `MALFORMED_JSON`**
  - **File:** `games/signal_garden/core/card_definition.gd:235-238`
  - **What:** `load_file(path)` checks `FileAccess.file_exists(path)` then passes `FileAccess.get_file_as_string(path)` to `parse_json(...)` without checking whether opening/reading succeeded.
  - **Why:** If the file exists but cannot be opened, the empty string is parsed and yields `MALFORMED_JSON` instead of `FILE_ERROR`.
  - **Fix:** Open with `FileAccess.open(path, FileAccess.READ)`, return `FILE_ERROR` when null (including `FileAccess.get_open_error()`), then parse `file.get_as_text()`.
  - **Requirement:** FR-5, NFR-3
  - **Test gap:** Missing test for existing-but-unreadable path (e.g. directory path) mapping to `FILE_ERROR`.

- **F2 — `README.md` describes `CardValidator` as simulating "from reset"**
  - **File:** `README.md:74`
  - **What:** States the validator simulates a card board from reset.
  - **Why:** `card_validator.gd:116` runs `SgSimulation.run(board, card.max_ticks)` from tick 1 on the supplied board without calling `board.reset()`, preserving player edits. This wording can mislead RM-3 UI callers.
  - **Fix:** Reword `README.md:74` to state that validation runs a clean tick-1 simulation against the supplied board without mutating or resetting it.
  - **Requirement:** NFR-5, FR-6
  - **Test gap:** none (behavior is tested by `tests/test_sg_card_validator.gd:52-73`).

### Low

- **F3 — JSON number normalization accepts integer-valued floats and lacks fractional-float test**
  - **File:** `games/signal_garden/core/card_definition.gd:241-259`
  - **What:** `_normalize_json_numbers` converts finite integer-valued floats in `[-2^53, 2^53]` to `int`, so `parse_json` cannot distinguish `1` from `1.0`; huge integer-like floats report `WRONG_TYPE` rather than `INVALID_RANGE`.
  - **Why:** `JSON.parse()` yields floats for all JSON numbers; this limitation should be documented.
  - **Fix:** Document the normalization behavior on `parse_json` and add direct `parse_json` tests confirming fractional floats (`1.5`, `3.5`) are rejected with `WRONG_SCHEMA_VERSION`/`WRONG_TYPE`.
  - **Requirement:** FR-5
  - **Test gap:** `tests/test_sg_card_definition.gd:126-154` does not test fractional floats through `parse_json`.

- **F4 — `_event_sort_key` uses `|` delimiter around unescaped `fixture_id`**
  - **File:** `games/signal_garden/core/simulation.gd:498-515`
  - **What:** Sort key joins raw `fixture_id` and `reason` with `|`.
  - **Why:** Prefix IDs sort differently than direct lexicographic comparison, and a `|` in an ID can cross field boundaries. Output is still deterministic.
  - **Fix:** Compare fields directly in `event_less_than`, matching `_pulse_less_than`.
  - **Requirement:** FR-4, NFR-1
  - **Test gap:** none required; add coverage via existing trace/golden tests.

- **F5 — `README.md` project layout lists non-existent `games/signal_garden/data/`**
  - **File:** `README.md:182`
  - **What:** Layout lists `games/signal_garden/data/` even though only `games/signal_garden/core/` exists.
  - **Why:** Documentation implies a directory that is not created yet.
  - **Fix:** Mark it as planned for RM-4 and not yet created, or omit it from the current layout until RM-4.
  - **Requirement:** NFR-5
  - **Test gap:** none.

- **F6 — Stale Phase 2 test name/assertions for `FILTER`**
  - **File:** `tests/test_sg_simulation_basic.gd:483-498`
  - **What:** `test_pending_tile_types_are_handled_without_crashing_or_mutation` still calls `FILTER` a pending tile type and asserts only minimal properties.
  - **Why:** `FILTER` was fully implemented in Phase 3; the stale test weakens clarity.
  - **Fix:** Repurpose it as a generic advanced-tile immutability check with concrete assertions, or remove the stale "pending" wording and strengthen assertions.
  - **Requirement:** AC-3
  - **Test gap:** test hygiene only.

- **F7 — `Delay` feeding `Gate` is tested only for late/closed arrival**
  - **File:** `tests/test_sg_simulation_advanced.gd:554-591`
  - **What:** Existing test covers a `Delay` feeding the `Gate` control port out of sync (closed).
  - **Why:** Spec edge cases call out aligned vs offset control timing; the aligned-opening case is untested.
  - **Fix:** Add a test where a signal path and a one-`Delay` control path arrive at the `Gate` on the same tick and assert the flower blooms on the expected tick.
  - **Requirement:** AC-3, FR-3
  - **Test gap:** Delay-aligned Gate opening case.

## Overrides

- none

## Plan compliance

All six phases (`P1`–`P6`) are marked verified in `plan.md` with matching
checkpoints (`1151fea`, `ed34010`, `d3db6f5`, `c3444a8`, `c122b47`, `6439756`)
and committed evidence (`verification/phase-1.md`..`phase-6.md` plus
`integrated.md`). Phase R1 (`Review Fixes`) is verified at checkpoint `18341ac`
with evidence `verification/phase-R1.md`; its delta stayed within the Phase R1
Touches plus evidence, and the round 2 re-review confirmed F1–F7 resolved with
no new findings. Every non-`conductor/` file in the range is within the union
of phase `Touches` except the expected Godot-generated `.uid` sidecars recorded
as accepted deviations. No out-of-scope features were introduced. Working tree
was clean after review.

## Out of scope

- `card_validator.gd:21` mixes the `Sg` preload alias with the global
  `SgTypes` class name; parses cleanly, no functional impact.
- `card_validator.gd:106-108` invokes `SgSimulation.run(board)` with default
  ticks when `card == null` and `board != null`; bounded and not recommended as
  a breaking tweak.
- `card_definition.gd:480,614` checks trimmed-empty fixture IDs without
  trimming; leading/trailing whitespace yields distinct IDs; harmless here.

## Debt

- none; all findings F1–F7 were resolved in Phase R1 (`18341ac`) and verified in round 2.

## Doc sync

`updated` — post-review sync refreshed README/CHANGELOG test counts and
coverage to 152 tests / 98.7% lines / 96.8% branches, added CHANGELOG `Fixed`
entries for the review fixes, and clarified the spec overview and FR-6 wording
to match the validator's non-reset, non-mutating tick-1 simulation behavior.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 2 | 5 | 0 |
| 2 | PASS | 0 | 0 | 0 | 0 | F1-F7 verified resolved (7) |
