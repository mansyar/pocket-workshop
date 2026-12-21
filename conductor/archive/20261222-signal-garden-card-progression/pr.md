## Summary

Replaces the four development cards in Signal Garden with the shipped 20-card progression and 20 matching postcard metadata files, backed by a pure `SgPostcardDefinition` schema loader and contract tests that prove every card is solvable, constrained as authored, and covered by final player-facing copy. Retires all `dev_*` card data and dev-only identifiers, and syncs README, CHANGELOG, and the tech-stack notes.

## Track

- **ID:** `20261222-signal-garden-card-progression`
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261222-signal-garden-card-progression/spec.md`](conductor/archive/20261222-signal-garden-card-progression/spec.md)
- **Plan:** [`conductor/archive/20261222-signal-garden-card-progression/plan.md`](conductor/archive/20261222-signal-garden-card-progression/plan.md)
- **Review:** [`conductor/archive/20261222-signal-garden-card-progression/review.md`](conductor/archive/20261222-signal-garden-card-progression/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Postcard metadata schema, pure loader, and unit tests | Add `SgPostcardDefinition` schema-v1 parser/loader and unit tests with fixtures | verified | `fb0e0a3` | Godot-generated `.uid` sidecars committed |
| 2: 20-card progression, postcard metadata, final copy, and dev-card retirement | Author `card_01`–`card_20`, `postcard_01`–`postcard_20`, 100 copy keys + compiled translation, contract tests, rename dev identifiers | verified | `ce45e9f` | Four out-of-Touches tests adapted to the retired dev-card paths/keys; documented in evidence |
| 3: Documentation sync and final verification | Sync README and CHANGELOG; run final gate + smoke | verified | `f706fab` | `conductor/tech-stack.md` sync deferred to primary doc sync (`531cf54`) per state ownership |
| Review round 1 | Read-only review by configured reviewer | PASS WITH FINDINGS | `74a0850` | F1–F3 fixed in `74a0850`; no findings remain |

## Requirements

- [x] `FR-1` — Exactly 20 card files `card_NN_<slug>.json`; dev cards removed; id = filename stem (test: `tests/test_sg_cards.gd`)
- [x] `FR-2` — Baseline progression (titles, focus, constraints, tile introduction order, unions, channels, sizes) (test: `tests/test_sg_cards.gd`)
- [x] `FR-3` — Every card solvable via legal edits; start never passes; constraints and tick caps respected (test: `tests/test_sg_cards.gd`)
- [x] `FR-4` — Final player-facing copy for all cards/postcards meets length, tone, banned-substring, and jargon rules (test: `tests/test_sg_cards.gd`)
- [x] `FR-5` — 20 schema-v1 postcard files with one-to-one links, unique titles/Big Ideas/art keys (test: `tests/test_sg_postcard_definition.gd`, `tests/test_sg_cards.gd`)
- [x] `FR-6` — `CARDS_DIR` / `discover_card_paths()` naming and compiled translation regeneration (test: `tests/test_sg_play_controller.gd`)
- [x] `FR-7` — Postcard loader mirrors card loader error handling (test: `tests/test_sg_postcard_definition.gd`)
- [x] `FR-8` — Documentation synced without changing `product.md` or `product-guidelines.md` (test: `git diff` audit; `README.md`, `CHANGELOG.md`, `conductor/tech-stack.md`)
- [x] `NFR-1` — `SgPostcardDefinition` is pure typed GDScript with no runtime side effects (test: `tests/test_sg_postcard_definition.gd`)
- [x] `NFR-2` — Test suite stays within runtime budget and coverage thresholds (96.7% lines / 91.7% branches)
- [x] `NFR-3` — Authorable JSON and single CSV copy source with copy audit tests (test: `tests/test_sg_cards.gd`)
- [x] `NFR-4` — Deterministic error reporting and fixture coverage of malformed/edge inputs (test: `tests/test_sg_postcard_definition.gd`)
- [x] `NFR-5` — Descriptions and copy externalized; no hardcoded player-facing strings (test: `tests/test_sg_cards.gd`)
- [x] `NFR-6` — Locked product docs untouched (audit)
- [x] `AC-1` — Scene loads all 20 cards in order and shows final titles/goals (test: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `AC-2` — Card contract checks pass for all 20 cards (test: `tests/test_sg_cards.gd`)
- [x] `AC-3` — Every card's authored constraints are enforced and verified (test: `tests/test_sg_cards.gd`)
- [x] `AC-4` — Verified solutions complete every card from the start board (test: `tests/test_sg_cards.gd`)
- [x] `AC-5` — 100 copy keys present in CSV and compiled translation, passing copy audit (test: `tests/test_sg_cards.gd`)
- [x] `AC-6` — 20 postcards validate, link one-to-one, and are unique (test: `tests/test_sg_cards.gd`)
- [x] `AC-7` — No `dev_*` cards, `CARD_DEV_*` keys, or `DEV_CARDS_DIR`/`discover_dev_card_paths` identifiers remain (test: `tests/test_sg_cards.gd`)
- [x] `AC-8` — Full verification gate, import, smoke, and exports pass (evidence: `verification/phase-3.md`, `verification/integrated.md`)
- [x] `AC-9` — README, CHANGELOG, and tech-stack describe the 20-card progression and postcard metadata; product docs unchanged

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static (lint+format) | `gd-tools check --skip-test` | pass | `conductor/archive/20261222-signal-garden-card-progression/verification/integrated.md` |
| unit/contract/coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (266/266, 96.7%/91.7%) | `conductor/archive/20261222-signal-garden-card-progression/verification/integrated.md` |
| typecheck | `godot --headless --path . --import` | pass | `conductor/archive/20261222-signal-garden-card-progression/verification/integrated.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass | `conductor/archive/20261222-signal-garden-card-progression/verification/integrated.md` |
| build (Windows) | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass | `conductor/archive/20261222-signal-garden-card-progression/verification/integrated.md` |
| build (Android) | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass | `conductor/archive/20261222-signal-garden-card-progression/verification/integrated.md` |

## Review

- **Verdict:** `PASS WITH FINDINGS`
- **Rounds:** 1
- **Fixed:** 3 findings (1 Medium, 2 Low)
- **Accepted/deferred:** 0 (see `review.md`)

## Deviations and risks

- Phase 1 added Godot-generated `.uid` sidecars for the new loader and tests.
- Phase 2 adapted four out-of-Touches tests (`test_brand_presentation.gd`, `test_export_presets.gd`, `test_sg_board_view.gd`, `test_sg_play_scene.gd`) that referenced retired dev-card paths/keys, plus `.uid` sidecars for the replacement contract test.
- Phase 3 accidentally edited `conductor/tech-stack.md`; the edit was reverted in the phase (`d7c3058`) and applied by the primary in the doc-sync commit `531cf54`, preserving state ownership. The squashed Phase 3 commit contains only README and CHANGELOG.
- Risk: card solutions and hints are verified mechanically; subjective difficulty tuning remains a playtest follow-up for RM-8.

## Follow-ups

- none

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No data migration or feature flag is involved. Reverting restores the four dev cards and removes the 20 shipped cards/postcards and postcard loader; any saved progress keyed to `card_*` ids would not exist yet because persistence lands in RM-5.
