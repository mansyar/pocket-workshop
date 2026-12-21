# Author the 20-card Signal Garden progression, final hints, and postcard metadata — Implementation Plan

> **Branch:** `feat/20261222-signal-garden-card-progression`
> **Base:** `main` @ `c1786476967c01521171f378de46c5cae0e6485f`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Postcard metadata schema, pure loader, and unit tests

- **Goal:** `SgPostcardDefinition` strictly parses schema-v1 postcard metadata with structured errors, proven by unit tests for valid and invalid inputs.
- **Depends on:** none
- **Covers:** FR-5 (loader), NFR-1, NFR-2, NFR-4, AC-6 (loader unit tests)
- **Touches:** `games/signal_garden/core/postcard_definition.gd`, `tests/test_sg_postcard_definition.gd`, `tests/fixtures/postcards/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P1.T1: Define typed postcard metadata and strict parser** — covers: FR-5
  - [x] **P1.T1.1: Add `SgPostcardDefinition`** with required keys (`schema_version`, `id`, `title_key`, `big_idea_key`, `art_key`), typed fields, structured parse errors mirroring `SgCardDefinition`, JSON number normalization, and `parse_dictionary` / `parse_json` / `load_file` entry points.
  - [x] **P1.T1.2: Enforce schema rules** — integer `schema_version == 1`, non-empty strings, lowercase slug `art_key` (`a-z`, `0-9`, `_`), no unknown keys, strict types, file errors returned without crashing.
- [x] **P1.T2: Loader unit tests and fixtures** — covers: FR-5, NFR-4
  - [x] **P1.T2.1: Add postcard fixtures** under `tests/fixtures/postcards/` covering one valid file plus each error class (malformed JSON, non-object root, wrong schema version, missing key, unknown key, wrong type, invalid/empty value, missing file).
  - [x] **P1.T2.2: Add `tests/test_sg_postcard_definition.gd`** covering valid parse/load and every structured error path so the new core file is measured by coverage.

- **Result:** verified
- **Checkpoint:** fb0e0a3
- **Evidence:** conductor/tracks/20261222-signal-garden-card-progression/verification/phase-1.md

## Phase 2: 20-card progression, postcard metadata, final copy, and dev-card retirement

- **Goal:** The data directories hold 20 ordered real cards and 20 postcard files with final externalized copy; all dev-card files, strings, and identifiers are gone; content contract tests prove solvability, coverage, copy rules, and postcard links.
- **Depends on:** Phase 1
- **Covers:** FR-1, FR-2, FR-3, FR-4, FR-5 (content), FR-6, FR-7, NFR-1, NFR-2, NFR-3, NFR-4, NFR-5, AC-1, AC-2, AC-3, AC-4, AC-5, AC-7
- **Touches:** `games/signal_garden/data/cards/**`, `games/signal_garden/data/postcards/**`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `games/signal_garden/ui/play_controller.gd`, `games/signal_garden/ui/play_scene.gd`, `tests/test_sg_cards.gd`, `tests/test_sg_dev_cards.gd`, `tests/test_sg_play_controller.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P2.T1: Write content contract tests first** — covers: FR-7
  - [x] **P2.T1.1: Replace `tests/test_sg_dev_cards.gd` with `tests/test_sg_cards.gd`** covering the 20-card inventory/order, schema v1/board creation, progression baseline order/slugs/titles, tile/channel/constraint coverage, non-trivial starting boards, legal-edit solvability for every card, copy length/sentence/banned-word/jargon checks, translation keys and compiled translation, and postcard one-to-one links/uniqueness.
  - [x] **P2.T1.2: Update `tests/test_sg_play_controller.gd`** for the renamed discovery helper and real-card expectations while keeping controller behavior tests intact.
- [x] **P2.T2: Author the 20 cards and 20 postcard metadata files** — covers: FR-1, FR-2, FR-3, FR-5
  - [x] **P2.T2.1: Create `card_01_<slug>.json` … `card_20_<slug>.json`** following the baseline progression, within 7×7, each with a test-verified legal solution and unsolved start; delete all four `dev_*.json` files.
  - [x] **P2.T2.2: Create `postcard_01_<slug>.json` … `postcard_20_<slug>.json`** with matching IDs, unique `art_key` slugs, and one-to-one card links.
- [x] **P2.T3: Write final copy and retire dev naming** — covers: FR-4, FR-6
  - [x] **P2.T3.1: Replace `CARD_DEV_*` rows in `sg_strings.csv`** with `CARD_NN_TITLE`, `CARD_NN_GOAL`, `CARD_NN_HINT`, `POSTCARD_NN_TITLE`, `POSTCARD_NN_BIG_IDEA` following the approved baseline copy and NFR-3 rules; regenerate the compiled translation through headless import.
  - [x] **P2.T3.2: Rename `DEV_CARDS_DIR` → `CARDS_DIR` and `discover_dev_card_paths()` → `discover_card_paths()`** in `play_controller.gd`, `play_scene.gd`, and tests; confirm no `dev_` card identifiers remain and controller loads 20 cards in order.

- **Result:** verified
- **Checkpoint:** ce45e9f
- **Evidence:** conductor/tracks/20261222-signal-garden-card-progression/verification/phase-2.md

## Phase 3: Documentation sync and final verification

- **Goal:** README, CHANGELOG, and tech-stack describe the real 20-card content accurately, and the full verification gate plus smoke pass on the final tree.
- **Depends on:** Phase 2
- **Covers:** FR-8, NFR-6, AC-8, AC-9
- **Touches:** `README.md`, `CHANGELOG.md`, `conductor/tech-stack.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified

- [x] **P3.T1: Sync README** — covers: FR-8
  - [x] **P3.T1.1: Replace the dev-card preview status and inventory** with the shipped 20-card progression overview, hints, postcard metadata, updated test-count/coverage notes, and accurate remaining RM-5–RM-8 work.
  - [x] **P3.T1.2: Update layout/schema references** for `games/signal_garden/data/postcards/`, `SgPostcardDefinition`, renamed discovery helper, and content contract tests.
- [x] **P3.T2: Sync CHANGELOG and tech-stack** — covers: FR-8, NFR-6
  - [x] **P3.T2.1: Add `[Unreleased]` CHANGELOG entries** for the 20 real cards, final hints, postcard metadata/loader, and dev-card retirement.
  - [x] **P3.T2.2: Update `conductor/tech-stack.md`** so postcard metadata under `data/postcards/` is described as present (authored in RM-4) while leaving locked product docs unchanged. (Tech-stack line completed by primary doc-sync step after phase rework.)

- **Result:** verified
- **Checkpoint:** f706fab
- **Evidence:** conductor/tracks/20261222-signal-garden-card-progression/verification/phase-3.md
