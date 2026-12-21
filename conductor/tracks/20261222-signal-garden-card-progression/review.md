# Review: Author the 20-card Signal Garden progression, final hints, and postcard metadata

- **Track:** `20261222-signal-garden-card-progression`
- **Type:** `feature`
- **Branch:** `feat/20261222-signal-garden-card-progression`
- **Range:** `c1786476967c01521171f378de46c5cae0e6485f..531cf54` (reviewed head; fixes follow in the review-fix commit)
- **Date:** `2026-12-22`
- **Verdict:** `PASS WITH FINDINGS`

## Summary

Read-only review round 1 by `antigravity:gemini-helium` found no Critical or High findings. All 20 cards and 20 postcards match the approved baseline, schema, tile-introduction order, constraints, unions, `art_key` rules, and one-to-one links; dev-card identifiers are retired; out-of-Touches test adaptations are minimal and appropriate; README, CHANGELOG, and `conductor/tech-stack.md` are accurate while `product.md` and `product-guidelines.md` are unchanged.

One Medium defect (Card 20 hint misstated the delay orientation) and two Low test-hygiene findings were fixed in the review-fix pass and verified by the full gate. No findings remain open.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static (lint+format) | `gd-tools check --skip-test` | pass | `verification/integrated.md`; re-run post-fix |
| unit/contract/coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (266/266, 96.7%/91.7%) | `verification/integrated.md`; re-run post-fix |
| typecheck | `godot --headless --path . --import` | pass | `verification/integrated.md`; re-run post-fix |
| smoke | `godot --headless --path . --quit-after 2` | pass | `verification/phase-3.md`; re-run post-fix |
| build | Windows release export; Android debug export | pass | `verification/integrated.md` |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P2.T2 | `tests/test_sg_cards.gd`, `tests/test_sg_play_controller.gd` | covered |
| FR-2 | P2.T2 | `tests/test_sg_cards.gd` | covered |
| FR-3 | P2.T2 | `tests/test_sg_cards.gd` | covered |
| FR-4 | P2.T3 | `tests/test_sg_cards.gd`, `common/i18n/sg_strings.csv` | covered (F1 fixed) |
| FR-5 | P1.T1, P2.T2 | `tests/test_sg_postcard_definition.gd`, `tests/test_sg_cards.gd` | covered |
| FR-6 | P2.T3 | `tests/test_sg_cards.gd`, `tests/test_sg_play_controller.gd` | covered |
| FR-7 | P1.T2, P2.T1 | `tests/test_sg_cards.gd`, `tests/test_sg_postcard_definition.gd` | covered |
| FR-8 | P3.T1, doc sync | `README.md`, `CHANGELOG.md`, `conductor/tech-stack.md` | covered |
| NFR-1 | P1.T1 | purity scan in `tests/test_sg_postcard_definition.gd` | covered |
| NFR-2 | P1.T1, P2 | gate coverage 96.7% lines / 91.7% branches | covered |
| NFR-3 | P2.T3 | `tests/test_sg_cards.gd` copy audit | covered |
| NFR-4 | P1.T1 | `tests/test_sg_postcard_definition.gd` + 9 fixtures | covered |
| NFR-5 | P2.T2 | gate runtime, schema tests | covered |
| NFR-6 | P3.T1, doc sync | `git diff` product docs empty; docs synced | covered |
| AC-1 | P2.T2/T3 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| AC-2 | P2.T2 | `tests/test_sg_cards.gd` | covered |
| AC-3 | P2.T2 | `tests/test_sg_cards.gd` | covered |
| AC-4 | P2.T2 | `tests/test_sg_cards.gd` verified solutions | covered |
| AC-5 | P2.T3 | `tests/test_sg_cards.gd` + compiled translation | covered |
| AC-6 | P1, P2.T2 | `tests/test_sg_postcard_definition.gd`, `tests/test_sg_cards.gd` | covered |
| AC-7 | P2 | grep + negative assertions in `tests/test_sg_cards.gd` | covered |
| AC-8 | P3.T2 | `verification/phase-3.md`, `verification/integrated.md` | covered |
| AC-9 | P3.T1, doc sync | `README.md`, `CHANGELOG.md`, `conductor/tech-stack.md` | covered |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 — Card 20 hint misstates delay orientation** — **RESOLVED**
  - **File:** `common/i18n/sg_strings.csv:173`
  - **What:** `CARD_20_HINT` said to turn the delay upright, but the delay starts upright (rotation 0, N/S) and the solution turns it flat (rotation 1, E/W).
  - **Fix:** Copy changed to "Open the valve and switch the filter to light. Turn the splitter upright and lay the delay flat." Compiled `common/i18n/sg_strings.en.translation` regenerated via headless import.
  - **Requirement:** FR-4

### Low

- **F2 — Test fixtures persisted in `user://` and duplicated inline JSON** — **RESOLVED**
  - **File:** `tests/test_sg_play_controller.gd:417`, `tests/test_sg_play_scene.gd:496`
  - **What:** Temporary card fixtures were written to `user://` without cleanup.
  - **Fix:** Added post-load cleanup helpers removing the generated `user://` fixture files after each controller/scene load; inline fixture definitions retained as neutral test-local data.
  - **Requirement:** FR-7

- **F3 — Dead locals/unused parameter and redundant loops in card contract tests** — **RESOLVED**
  - **File:** `tests/test_sg_cards.gd:239`, `tests/test_sg_cards.gd:403`, `tests/test_sg_cards.gd:428`
  - **What:** Unused `flush_mask`, unused `_mask` parameter, redundant inner `_load_card` loop and repeated directory listing inside a loop.
  - **Fix:** Removed dead variables/parameter; reused unique `cards_by_postcard` map for one-to-one validation; hoisted `_json_files(CARD_DIR).size()` assertion out of the loop.
  - **Requirement:** FR-7

## Overrides

- none

## Plan compliance

All 3 phases are verified with checkpoints (`fb0e0a3`, `ce45e9f`, `f706fab`) and evidence files, `integrated.md` records integrated verification on `1e6164a`, doc sync is `531cf54`. All 21/21 tasks are checked and implemented. The only out-of-Touches files were documented Godot `.uid` sidecars and test adaptations.

## Out of scope

Postcard collection UI, profile/persistence, sandbox, final art/audio, workshop shell, and release workflow (RM-5..RM-8).

## Debt

- none

## Doc sync

`none` — docs were synced in `531cf54`; review fixes changed only copy/translation and tests.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 1 | 2 | 3 |
