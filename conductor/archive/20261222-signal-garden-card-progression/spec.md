# Author the 20-card Signal Garden progression, final hints, and postcard metadata — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Replace the four temporary `dev_*` preview cards with the shipped 20-card Signal Garden progression: ordered schema-v1 card JSON files, final externalized titles/goals/hints, 20 matching postcard metadata files with externalized titles and Big Idea lines, a small pure typed postcard metadata loader, content contract tests proving every card is solvable and the set covers all rules, and full retirement of the temporary dev-card naming. No UI, save, settings, postcard collection screen, audio, Sandbox, or gameplay-rule changes.

## Problem / Motivation

The playable preview boots with four temporary `dev_*` cards and placeholder strings. The product requires 20 curated challenge cards, one always-available hint per card, and 20 postcards, and RM-5 (save/progression/Postcards collection) depends on this content. Without RM-4, exports ship preview content and progress/save work has nothing real to load.

## Goals & Success Metrics

- **Goal:** 20 ordered schema-v1 cards plus 20 postcard metadata files with final externalized copy and verified solutions.
  - **Metric:** exactly 20 card files and 20 postcard files discovered in deterministic order; every card parses, starts unsolved, and has a test-proven legal solution; all content contract tests pass under the full configured gate.
- **Goal:** Temporary dev preview content is fully retired.
  - **Metric:** no `dev_*` card files, `CARD_DEV_*` strings, `DEV_CARDS_DIR`, or `discover_dev_card_paths` remain in shipped data/code/tests; README/CHANGELOG no longer describe dev cards as current content.

## Scope

### In Scope

- 20 schema-v1 card JSON files in `games/signal_garden/data/cards/` named `card_01_<slug>.json` … `card_20_<slug>.json`; card IDs equal filename stems.
- 20 postcard metadata JSON files in `games/signal_garden/data/postcards/` named `postcard_01_<slug>.json` … `postcard_20_<slug>.json`; postcard IDs equal filename stems and match each card's `postcard_id`.
- Final externalized card and postcard copy in `common/i18n/sg_strings.csv` and the regenerated compiled translation.
- A pure, typed `SgPostcardDefinition` loader with structured parse errors and unit tests, mirroring `SgCardDefinition` conventions.
- Content contract tests (replacing `tests/test_sg_dev_cards.gd`) covering inventory/order, schema, progression coverage, solvability, copy rules, and postcard metadata.
- Retiring `dev_*` naming: rename `DEV_CARDS_DIR` → `CARDS_DIR` and `discover_dev_card_paths()` → `discover_card_paths()` in controller/scene/tests; delete dev cards and `CARD_DEV_*` strings.
- Documentation sync: `README.md`, `CHANGELOG.md`, `conductor/tech-stack.md`.

### Out of Scope

- Postcard collection UI, unlocking, sprites/illustration rendering, or postcard completion hooks (RM-5/RM-7).
- Profile save, resume, settings, pause screen, progression persistence, or Postcards list (RM-5).
- Sandbox gameplay/presets/persistence (RM-6).
- Final px art, audio kit, tutorial prompts beyond card copy, or visual redesign of the play scene (RM-7).
- Changes to simulation, validator, board-state rules, card schema v1 fields, tile semantics, or channel rules.
- Changes to `conductor/product.md` or `conductor/product-guidelines.md` (rules stay locked).
- New dependencies, network/telemetry, or localization beyond English.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Ship exactly 20 curated schema-v1 card files `card_01_<slug>.json` … `card_20_<slug>.json` in `games/signal_garden/data/cards/`; card `id` equals the filename stem; zero-padded numbering makes filename order the progression order; all four `dev_*` cards are removed. | must |
| FR-2 | The card set follows the 20-card progression baseline below: tile/idea introduction order, per-card focus, constraints, all eight tile types represented in `allowed_tiles` and in `initial_tiles` across the set, both channels in sources, flowers requiring Water, Light, and both, `keep_closed` on at least two cards, `max_tiles` on at least two cards, every board ≤7×7, `max_ticks` within 1–64, and no card requires new schema fields. | must |
| FR-3 | Every card is solvable: starting from `card.create_board()` and applying only legal `BoardState` edits using tiles/states allowed by the card, a solution exists that passes `CardValidator.validate(card, board)`; the starting board never already passes; constraint cards prove `keep_closed` flowers stay closed and `max_tiles` counts are respected; loop/cap cards reach a terminal stop state within `max_ticks`. | must |
| FR-4 | Each card has final externalized `title_key`, `goal_key`, and exactly one `hint` (`text_key`, `icon`); hint icons are members of `SgPlayController.KNOWN_HINT_ICONS`; all copy follows the copy rules (NFR-3), is action-oriented, never affects completion, and never shames the player. | must |
| FR-5 | Ship exactly 20 postcard metadata files under `games/signal_garden/data/postcards/` with required schema keys `schema_version: 1`, `id`, `title_key`, `big_idea_key`, `art_key` (no other keys); postcard `id` matches its filename stem and exactly one card's `postcard_id`; no orphan metadata; postcard titles and Big Ideas are unique within the set; `art_key` is a unique non-empty lowercase slug (`a-z`, `0-9`, `_`) reserved for later illustration composition. Provide a pure typed `SgPostcardDefinition` loader (parse dictionary/JSON/file) returning structured errors for malformed JSON, non-object root, file error, wrong schema version, missing/unknown keys, wrong type, and invalid/empty value, without crashing. | must |
| FR-6 | Retire dev-card naming and content: delete `games/signal_garden/data/cards/dev_*.json` and `CARD_DEV_*` strings; rename `DEV_CARDS_DIR` → `CARDS_DIR` and `discover_dev_card_paths()` → `discover_card_paths()` in `play_controller.gd`, `play_scene.gd`, and tests; no `dev_` card identifiers remain in shipped data, UI scripts, or card tests; `SgPlayController` discovers and loads all 20 real cards in order with no load errors using existing code paths. | must |
| FR-7 | Replace `tests/test_sg_dev_cards.gd` with a content contract suite (`tests/test_sg_cards.gd`) plus `tests/test_sg_postcard_definition.gd`; update play-controller tests that assumed dev cards; tests cover inventory/order, schema/board creation, progression coverage, solvability/non-trivial start, translation keys + compiled translation, copy rules/banned words/jargon, postcard loader errors, and postcard-card one-to-one links. | must |
| FR-8 | Sync documentation: `README.md` documents the 20-card inventory, hints, and postcard metadata (and removes "dev cards" as current content); `CHANGELOG.md` records the real content; `conductor/tech-stack.md` reflects that postcard metadata now exists under `data/postcards/`; remaining RM-5–RM-8 work stays accurately listed. | must |

### 20-card progression baseline (FR-2)

Postcard title mirrors the card title via its own `title_key` (20 unique postcard titles). Exact board layouts and solution edits are implementation details proven by solvability tests; sizes ramp from small (≤4×4, cards 1–4) through medium (≤6×5, cards 5–17) to large (≤7×7, cards 18–20).

| # | File/id stem | Card title | Focus / tiles | Constraints | Postcard Big Idea |
| --- | --- | --- | --- | --- | --- |
| 1 | `card_01_first_sprout` | First sprout | Straight; Water; place and turn one tile | — | A signal needs a clear path to reach its flower. |
| 2 | `card_02_little_turn` | Little turn | Elbow; Water; one corner | — | A turn can point a signal in a new direction. |
| 3 | `card_03_open_valve` | Open valve | Valve; open a closed valve | — | A valve holds a signal back until you open it. |
| 4 | `card_04_sunbeam_path` | Sunbeam path | Light channel; Straight/Elbow | — | Light travels its own path, just like water. |
| 5 | `card_05_share_the_water` | Share the water | Splitter; Water to two flowers | — | A splitter shares one signal between two paths. |
| 6 | `card_06_sun_and_rain` | Sun and rain | Water + Light into one flower | — | Some flowers need both water and light to bloom. |
| 7 | `card_07_pick_a_channel` | Pick a channel | Filter; pass one channel | — | A filter lets one kind of signal through. |
| 8 | `card_08_short_rest` | Short rest | Delay; pulse waits one tick | — | A delay gives a pulse a short rest before it moves on. |
| 9 | `card_09_overpass` | Overpass | Bridge; Water and Light paths cross | — | A bridge lets two paths cross without mixing. |
| 10 | `card_10_gate_and_key` | Gate and key | Gate; control pulse opens the way | — | A gate opens only while a pulse reaches its side. |
| 11 | `card_11_just_in_time` | Just in time | Delay + Gate timing | — | Timing matters: a delay can line up two pulses. |
| 12 | `card_12_quiet_companion` | Quiet companion | keep_closed flower | `keep_closed` | A gentle path can leave a sleepy flower undisturbed. |
| 13 | `card_13_sorted_stream` | Sorted stream | Filter + Bridge/Splitter; channels to different flowers | — | Filters sort signals so each flower gets what it needs. |
| 14 | `card_14_tidy_trail` | Tidy trail | Compact routing | `max_tiles` | A short path can be just as clever as a long one. |
| 15 | `card_15_color_guard` | Color guard | Filter protects a sleepy flower | `keep_closed` | Holding a signal back can protect a sleeping flower. |
| 16 | `card_16_round_and_round` | Round and round | Splitter + Delay + Bridge loop | — | A loop keeps a pulse moving round and round. |
| 17 | `card_17_double_duty` | Double duty | Splitter + Gate + sleepy flower | `keep_closed` | One signal can do two jobs on the way. |
| 18 | `card_18_crossed_wires` | Crossed wires | Bridge + Filter + Splitter; both channels crossing | — | Clean crossings keep two channels from mixing. |
| 19 | `card_19_clockwork_garden` | Clockwork garden | Delay + Gate + Splitter timed puzzle | `max_tiles` | Careful timing can open the way for a whole garden. |
| 20 | `card_20_grand_bloom` | Grand bloom | Capstone using all eight tile types | `keep_closed` | Small pieces, well arranged, can make a whole garden bloom. |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Pure, deterministic, offline: content is static read-only JSON; `SgPostcardDefinition` is typed pure GDScript with no scene tree, globals, RNG, network, or writes, matching `SgCardDefinition`; simulation/validator rules are untouched. |
| NFR-2 | Typed GDScript, `gd-tools check --skip-test` clean, headless import clean; project coverage stays ≥80% lines and ≥70% branches with no new coverage exclusions (the postcard loader is measured). |
| NFR-3 | Copy rules: sentence-case titles (no trailing period, ≤24 chars); goals are one short imperative sentence (≤90 chars, ends with a period); hints are 1–2 short action-oriented sentences (≤140 chars); Big Ideas are one short sentence ≤16 words (≤100 chars); all-ages plain English, no jargon (at least: boolean, logic gate, state machine, tick rate), no shame words or substrings "wrong", "error", "fail" anywhere in `sg_strings.csv`; all player-facing copy externalized as translation keys (`CARD_NN_TITLE`, `CARD_NN_GOAL`, `CARD_NN_HINT`, `POSTCARD_NN_TITLE`, `POSTCARD_NN_BIG_IDEA`), never hardcoded in data/code/scenes/images. |
| NFR-4 | Safe parsing: malformed JSON, wrong types, missing/unknown keys, wrong schema version, invalid/empty values, and file errors return structured errors without crashing; loader accepts JSON integer normalization consistently with the card loader. |
| NFR-5 | Bounds and speed: all boards ≤7×7, `max_ticks` 1–64, no new schema fields, tests remain deterministic and fast within the existing gd-tools suite. |
| NFR-6 | Documentation accuracy: README/CHANGELOG/tech-stack describe the shipped 20-card content and keep RM-5–RM-8 work explicit; `product.md` and `product-guidelines.md` are unchanged. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Card discovery returns exactly 20 paths in `card_01`…`card_20` order; no `dev_*` card files exist; `SgPlayController` loads 20 cards with zero load errors and card progress labels read "Card N of 20". | FR-1, FR-6 |
| AC-2 | All 20 cards parse as schema v1, create valid boards, stay within 7×7, have IDs matching filename stems, unique card IDs and `postcard_id`s, and `max_ticks` within 1–64. | FR-1, FR-2 |
| AC-3 | Progression matches the baseline table order/slugs/titles; `allowed_tiles` and `initial_tiles` unions cover all eight tile types; sources include Water and Light; flower requirements cover Water, Light, and both; `keep_closed` appears on ≥2 cards and `max_tiles` on ≥2 cards; each tile is introduced no earlier than its baseline card. | FR-2 |
| AC-4 | Every card fails validation on its starting board and passes after a test-executed sequence of legal board edits; `keep_closed` solutions keep those flowers closed; `max_tiles` solutions stay within the limit; loop/cap solutions terminate at the expected stop state. | FR-3 |
| AC-5 | Every card and postcard translation key exists in `sg_strings.csv` and the compiled translation with non-empty text; every hint icon is in `KNOWN_HINT_ICONS`; copy length/sentence/uppercase checks, banned substrings, and jargon checks pass. | FR-4, NFR-3 |
| AC-6 | Exactly 20 postcard files parse through `SgPostcardDefinition`, map one-to-one to card `postcard_id`s with no orphans, have unique IDs/titles/Big Ideas and unique valid `art_key` slugs; loader unit tests cover a valid file and every structured error class. | FR-5, NFR-4 |
| AC-7 | No `dev_*` card files, `CARD_DEV_*` strings, `DEV_CARDS_DIR`, or `discover_dev_card_paths` remain in data, UI scripts, or tests; `tests/test_sg_dev_cards.gd` is replaced by `tests/test_sg_cards.gd` and controller tests reflect real cards. | FR-6, FR-7 |
| AC-8 | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` exits 0 with coverage gates met, and `godot --headless --path . --quit-after 2` smoke exits 0. | FR-7, NFR-2 |
| AC-9 | README, CHANGELOG, and `conductor/tech-stack.md` accurately describe the 20-card content, hints, and postcard metadata; `product.md`/`product-guidelines.md` are unchanged. | FR-8, NFR-6 |

## Edge Cases

- Filename ordering must keep card 10 after card 9 and card 20 after card 19 (two-digit zero padding).
- Duplicate or mismatched IDs between card filenames, card `id`, `postcard_id`, and postcard files; orphan postcard metadata or missing postcard for a card.
- Starting board already satisfies validation (free win) or cannot be solved with the card's allowed tiles/states.
- Locked initial tiles with non-default `valve_open` / `filter_channel` states; solutions must respect lock state.
- `max_ticks` too low for Delay/Gate paths; loop cards must terminate at `max_ticks`; quiescent cards stop early.
- Copy containing banned substrings ("wrong", "error", "fail" as parts of other words too), jargon, exclamation marks/shame language, commas that could confuse simple CSV parsing, or lengths beyond NFR-3 limits.
- Malformed/empty postcard JSON, missing keys, unknown keys, wrong types, non-integer or wrong schema version, empty strings, invalid `art_key` characters, and missing files.
- Compiled translation drift after editing `sg_strings.csv` (must regenerate via Godot import and keep keys in sync).

## Dependencies

- **Tracks:** RM-2 `20261221-signal-garden-sim-core` (schema v1, `BoardState`, `CardValidator`) and RM-3 `20261221-signal-garden-board-ui` (play controller/scene discovery) — both complete and merged; no unmerged dependency.
- **External:** none (no services, credentials, or new assets; postcard `art_key` values are placeholders for RM-5/RM-7).

## Open Questions & Assumptions

- **Assumption:** `art_key` is a stable motif slug reserved for RM-5/RM-7 illustration composition; RM-4 validates uniqueness/slug format only and renders no postcard art.
- **Assumption:** Postcard titles mirror card titles (separate `title_key`/`POSTCARD_NN_TITLE` keys) so players recognize the pair; uniqueness is enforced among postcards and among cards.
- **Assumption:** Titles and Big Ideas in the baseline table are the approved copy baseline; final goals and hints are authored during implementation following NFR-3 and validated by tests.
- **Assumption:** Exact board layouts, initial tiles, and solutions are worked out during implementation and proven by solvability tests, as the product definition leaves card tuning to implementation.
- **Assumption:** The postcard loader lives in `games/signal_garden/core/postcard_definition.gd` with `class_name SgPostcardDefinition`, following `SgCardDefinition` error/loader conventions so RM-5 can reuse it.
- **Question:** none unresolved.

## References

- `conductor/product.md` (locked Signal Garden rules, 20 cards/20 postcards, hints), `conductor/product-guidelines.md` (copy rules, postcard content, all-strings-externalized, one idea per card).
- `conductor/roadmap.md` (RM-4 row and RM-5 dependency), `conductor/tech-stack.md` (paths and contract-testing scope), `conductor/workflow.md` (verification layers and commands).
- `games/signal_garden/core/card_definition.gd`, `card_validator.gd`, `board_state.gd`, `tile_rules.gd`; `games/signal_garden/ui/play_controller.gd`; `common/i18n/sg_strings.csv`; `tests/test_sg_dev_cards.gd`; `tests/test_sg_play_controller.gd`.
