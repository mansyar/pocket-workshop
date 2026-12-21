# Phase 2 Verification — Signal Garden 20-Card Progression

- **Track:** `20261222-signal-garden-card-progression`
- **Phase:** Phase 2 — Author the 20-card progression, final copy, postcards, contract tests, dev-card retirement
- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-card-progression`
- **Base commit:** `e2c773065e74086192137ffea9e1740e82e96aac`
- **Head commit (task changes):** `daf658ed71e94594a5ea143c87d1d84d5299e209`
- **Result:** PASS

## Verification Commands

Command executed synchronously in the foreground from `D:\Projects\pocket-workshop`:

`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`

| Step | Command | Exit | Outcome |
| --- | --- | --- | --- |
| 1 | `gd-tools check --skip-test` | 0 | Format passed, lint passed, 0 issues |
| 2 | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 266 passed, 0 failed, 0 skipped (10.95s); 96.7% line coverage (min 80%), 91.7% branch coverage (min 70%) |
| 3 | `godot --headless --path . --import` | 0 | Clean headless import; `sg_strings.en.translation` regenerated and committed |

Compound command exit code: **0**.

Uncovered inventory was printed for `card_definition.gd`, `card_validator.gd`, `postcard_definition.gd`, `simulation.gd`, and `play_controller.gd`; `postcard_definition.gd` remains measured and no new exclusions were added.

## Acceptance Criteria

| AC | Status | Evidence |
| --- | --- | --- |
| AC-1 — Discovery and loading | PASS | `tests/test_sg_cards.gd` (`test_exactly_twenty_cards_exist_in_order_and_load`) and `tests/test_sg_play_controller.gd` (20 real cards in `card_01`..`card_20` order, zero load errors, first/last ids); `tests/test_sg_play_scene.gd` asserts progress labels for Card 1 of 20 and Card 20 of 20 |
| AC-2 — Schema, boards, ids, bounds | PASS | All 20 cards parse as schema v1 via `SgCardDefinition`, create boards, use filename stems as ids, unique ids/postcard ids, boards ≤7×7, `max_ticks` 1..64 |
| AC-3 — Progression baseline and coverage | PASS | `test_progression_baseline_and_tile_introductions` verifies 20 exact titles/slugs, tile introduction ordering, focus tiles, all 8 tile types in allowed/initial unions, Water+Light sources, Water/Light/both flower requirements, `keep_closed` on cards 12/15/17/20, and `max_tiles` on cards 14/19 |
| AC-4 — Solvability and non-trivial starts | PASS | `test_every_card_starts_unsolved_and_has_a_verified_solution` validates every start fails and every card passes after legal `BoardState` edits using card-allowed tiles/states; keep-closed flowers remain closed; max-tile limits respected; loop card terminates at max_ticks |
| AC-5 — Copy, keys, icons, readability | PASS | `test_copy_keys_translation_and_readability_rules` checks 20×5 keys in CSV and compiled translation, non-empty messages, `KNOWN_HINT_ICONS`, title/goal/hint/Big Idea rules, banned substrings, and jargon terms |
| AC-6 — Postcard metadata and one-to-one links | PASS | `tests/test_sg_postcard_definition.gd` remains intact; `test_postcards_link_one_to_one_with_cards` parses exactly 20 postcards via `SgPostcardDefinition`, verifies unique ids/titles/Big Ideas/`art_key` slugs and one-to-one card links; `test_copy_keys_translation_and_readability_rules` verifies `POSTCARD_NN_TITLE` mirrors card title |
| AC-7 — Dev-card retirement | PASS | Four `dev_*.json` cards, `CARD_DEV_*` strings, `tests/test_sg_dev_cards.gd` and `.uid` removed; `DEV_CARDS_DIR`/`discover_dev_card_paths` renamed to `CARDS_DIR`/`discover_card_paths` in controller, scene, and tests; no `dev_` identifiers in shipped data/UI/tests except negative assertions in `tests/test_sg_cards.gd` |
| AC-8 — Docs | DEFERRED | Phase 3 scope; README/CHANGELOG/product docs not edited in Phase 2 |
| AC-9 — Smoke | DEFERRED | Phase 3 scope |

## 20-Card Summary

All cards use schema v1 with no extra root keys. “Start fails” means `CardValidator.validate(card, card.create_board())` fails; “Solution passes” means validation passes after the test-executed legal edits, with constraints honored.

| # | Stem | Board | Allowed tiles / source channels | Constraints | Solution edits | Start fails / Solution passes |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `card_01_first_sprout` | 4x3 | straight / water | max_ticks=16 | 2 | yes / yes |
| 2 | `card_02_little_turn` | 3x2 | straight, elbow / water | max_ticks=12 | 1 | yes / yes |
| 3 | `card_03_open_valve` | 4x3 | straight, elbow, valve / water | max_ticks=24 | 1 | yes / yes |
| 4 | `card_04_sunbeam_path` | 3x3 | straight, elbow / light | max_ticks=16 | 1 | yes / yes |
| 5 | `card_05_share_the_water` | 4x2 | straight, elbow, valve, splitter / water | max_ticks=16; targets=2 | 1 | yes / yes |
| 6 | `card_06_sun_and_rain` | 5x2 | straight, elbow, valve, splitter / light+water | max_ticks=32 | 7 | yes / yes |
| 7 | `card_07_pick_a_channel` | 4x2 | straight, elbow, valve, splitter, filter / light | max_ticks=16 | 1 | yes / yes |
| 8 | `card_08_short_rest` | 4x2 | straight, elbow, valve, splitter, filter, delay / water | max_ticks=16 | 1 | yes / yes |
| 9 | `card_09_overpass` | 3x3 | straight, elbow, valve, splitter, filter, delay, bridge / light+water | max_ticks=24; targets=2 | 1 | yes / yes |
| 10 | `card_10_gate_and_key` | 4x3 | straight, elbow, valve, splitter, filter, delay, bridge, gate / light+water | max_ticks=24 | 1 | yes / yes |
| 11 | `card_11_just_in_time` | 6x4 | straight, elbow, valve, splitter, filter, delay, gate / light+water | max_ticks=24 | 4 | yes / yes |
| 12 | `card_12_quiet_companion` | 5x3 | straight, elbow, splitter / water | keep_closed=flower_sleepy; max_ticks=24 | 4 | yes / yes |
| 13 | `card_13_sorted_stream` | 5x2 | straight, elbow, valve, splitter, filter, delay, bridge / light+water | max_ticks=32; targets=2 | 4 | yes / yes |
| 14 | `card_14_tidy_trail` | 5x4 | straight, elbow, valve, splitter, bridge / water | max_tiles=4; max_ticks=32 | 5 | yes / yes |
| 15 | `card_15_color_guard` | 5x2 | straight, elbow, valve, splitter, filter / light+water | keep_closed=flower_sleepy; max_ticks=32 | 3 | yes / yes |
| 16 | `card_16_round_and_round` | 5x4 | elbow, splitter, bridge, delay / water | max_ticks=12 | 4 | yes / yes |
| 17 | `card_17_double_duty` | 5x4 | straight, elbow, splitter, delay, gate / light+water | keep_closed=flower_sleepy; max_ticks=32; targets=2 | 1 | yes / yes |
| 18 | `card_18_crossed_wires` | 6x5 | straight, elbow, valve, splitter, filter, delay, bridge, gate / light+water | max_ticks=32; targets=3 | 2 | yes / yes |
| 19 | `card_19_clockwork_garden` | 6x5 | straight, elbow, valve, splitter, filter, delay, bridge, gate / light+water | max_tiles=2; max_ticks=32; targets=2 | 3 | yes / yes |
| 20 | `card_20_grand_bloom` | 7x7 | straight, elbow, valve, splitter, filter, delay, bridge, gate / light+water | keep_closed=flower_sleepy; max_ticks=32; targets=3 | 4 | yes / yes |

## Evidence Paths

- Card data: `games/signal_garden/data/cards/card_01_first_sprout.json` … `card_20_grand_bloom.json`
- Postcard metadata: `games/signal_garden/data/postcards/postcard_01_first_sprout.json` … `postcard_20_grand_bloom.json`
- Externalized copy: `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`
- Content contract and controller tests: `tests/test_sg_cards.gd`, `tests/test_sg_play_controller.gd`, `tests/test_sg_postcard_definition.gd`
- UI discovery rename: `games/signal_garden/ui/play_controller.gd`, `games/signal_garden/ui/play_scene.gd`
- Test run artifact: `.gd-tools/artifacts/4511986342f74a7b962937f30e37bfa5/artifacts.json`

## Deviations

| File | Reason |
| --- | --- |
| `tests/test_brand_presentation.gd` | Translation key assertion updated from removed `CARD_DEV_01_TITLE` to `CARD_01_TITLE` (same value “First sprout”). |
| `tests/test_export_presets.gd` | Runtime export card path updated from `dev_01_first_sprout.json` to `card_01_first_sprout.json`. |
| `tests/test_sg_board_view.gd` | Dev-card sources replaced with real `card_01_first_sprout.json` and a neutral inline gate fixture preserving the prior gate geometry/inspected tile positions. |
| `tests/test_sg_play_scene.gd` | Dev-card paths and `CARD_DEV_*` keys replaced with neutral inline fixtures and real card keys; added default-scene 20-card discovery/progress assertions. |
| `tests/test_sg_cards.gd.uid` (added), `tests/test_sg_dev_cards.gd.uid` (deleted) | Godot `.uid` sidecars follow the test-file replacement. |

All other out-of-Touches edits were limited to the verification evidence file. `plan.md`, `spec.md`, `metadata.json`, `tracks.md`, `conductor/index.md`, product docs, `review.md`, `pr.md`, `README.md`, `CHANGELOG.md`, `conductor/product*.md`, core simulation/validator/card/postcard definition files, and `gd-tools.toml` were not modified.

## Notes

- CSV values containing commas (notably Big Ideas for cards 04 and 20) are standard double-quoted CSV fields so Godot’s translation importer preserves the full approved copy.
- Card 16 (`card_16_round_and_round`) is the loop/cap card; its verified solution terminates at `max_ticks == 12` with the target flower bloomed, as asserted in the contract test.
- `keep_closed` flowers stay closed in verified solutions for cards 12, 15, 17, and 20; `max_tiles` is respected for cards 14 and 19.
- Controller and scene behavior tests use deterministic neutral `user://` fixture copies for legacy geometry-specific interactions, while default discovery/load tests use the 20 real shipped cards.
- Phase 3 documentation and smoke checks (AC-8/AC-9) remain pending and were intentionally not started here.

## Primary verification

Independent verification by the primary agent on Phase 2 head `8d4b832ad8474ea6e30167b97b00b15792f1b8a0` (clean working tree):

- `python .../scripts/phase_guard.py --track 20261222-signal-garden-card-progression --phase 2 --reported-commits daf658ed71e94594a5ea143c87d1d84d5299e209,8d4b832` → exit 0, `ok: true`, no state/secret violations, `squash_guard.can_squash: true`. Out-of-Touches files were limited to documented test adaptations (`test_brand_presentation.gd`, `test_export_presets.gd`, `test_sg_board_view.gd`, `test_sg_play_scene.gd`, `test_sg_cards.gd.uid`, deleted `test_sg_dev_cards.gd.uid`) and this evidence file.
- `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` → exit 0. Format and lint passed; 266/266 tests passed (10.66s); 96.7% line coverage, 91.7% branch coverage; headless import clean.
- AC-1 through AC-7 confirmed covered by `tests/test_sg_cards.gd`, `tests/test_sg_postcard_definition.gd`, `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`; AC-8 and AC-9 correctly deferred to Phase 3.
- Result: PASS.
