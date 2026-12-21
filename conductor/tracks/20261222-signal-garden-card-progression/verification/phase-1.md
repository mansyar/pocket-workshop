# Phase 1 Verification — Postcard Metadata Schema, Pure Loader, and Unit Tests

- **Track:** `20261222-signal-garden-card-progression` — Author the 20-card Signal Garden progression, final hints, and postcard metadata
- **Phase:** 1 — Postcard metadata schema, pure loader, and unit tests
- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-card-progression`
- **Base commit:** `93133f357b4bcb818f80a30fb77fcb408b016a42`
- **Implementation head:** `72846eb866eccd6b5ef27c11d51a898779c763a6` (evidence recorded in the following docs commit)
- **Result:** verified — format/lint clean, 264/264 tests passing (9 new), 96.6% line coverage, 91.5% branch coverage, Godot headless import clean.

## Summary

`SgPostcardDefinition` (`games/signal_garden/core/postcard_definition.gd`) is a pure, typed,
deterministic loader for schema-v1 postcard metadata mirroring `SgCardDefinition`:

- `ErrorCode` enum: `NONE`, `MALFORMED_JSON`, `NON_OBJECT_ROOT`, `FILE_ERROR`,
  `WRONG_SCHEMA_VERSION`, `MISSING_KEY`, `UNKNOWN_KEY`, `WRONG_TYPE`, `INVALID_VALUE`.
- `PostcardError { code, path, message, is_error() }` and `ParseResult { postcard, errors,
  is_ok(), has_error_code(code) }`.
- `PostcardDefinition` fields: `schema_version: int`, `id: String`, `title_key: String`,
  `big_idea_key: String`, `art_key: String`.
- Entry points: `parse_dictionary(data: Dictionary)`, `parse_json(text: String)`,
  `load_file(path: String)`.
- Rules: exactly `schema_version`, `id`, `title_key`, `big_idea_key`, `art_key` are allowed;
  `schema_version` must be integer `1` (JSON integer-valued floats normalized to ints before
  validation, fractional floats rejected); string fields reject non-strings (`WRONG_TYPE`) and
  empty/whitespace-only values (`INVALID_VALUE`); `art_key` must match `^[a-z0-9_]+$`.
  Non-empty string values are stored unmodified (`strip_edges()` is used only for the emptiness
  check); no trimming is applied. File-open and malformed-JSON/non-object-root failures return
  structured errors without crashing.

Fixtures live under `tests/fixtures/postcards/` in the `fixture_*.json` style of
`tests/fixtures/cards/`: valid (`fixture_basic.json`) plus one per error class (malformed JSON,
non-object root, wrong schema version, missing key, unknown key, wrong type, invalid/empty value,
invalid `art_key`). Missing-file/unreadable-path behavior is tested against non-existent and
directory paths without a fixture.

## Commands Executed

| Layer | Command | Exit | Summary |
|---|---|---|---|
| Format | `gd-tools format games/signal_garden/core/postcard_definition.gd tests/test_sg_postcard_definition.gd` | 0 | New scripts formatted |
| Lint | `gd-tools lint games/signal_garden/core/postcard_definition.gd tests/test_sg_postcard_definition.gd` | 0 | No lint issues |
| Targeted tests | `gd-tools test tests/test_sg_postcard_definition.gd --compact` | 0 | 9/9 passed |
| **Exact combined gate** | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Format/lint clean; 264/264 tests passed in 5.13s; 96.6% lines / 91.5% branches; Godot 4.8 headless import clean (`GATE_EXIT=0`) |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
|---|---|---|---|
| FR-5 (loader) | Pure typed `SgPostcardDefinition` parses schema-v1 postcard metadata from dictionary, JSON, and file with required keys only, integer `schema_version == 1`, non-empty strings, lowercase slug `art_key`, and structured errors for malformed JSON, non-object root, file error, wrong schema version, missing/unknown keys, wrong type, and invalid/empty value | `games/signal_garden/core/postcard_definition.gd`; `tests/test_sg_postcard_definition.gd` (9 tests) | Met |
| NFR-1 | Pure, deterministic, offline: `RefCounted`, no Node/scene tree/autoloads/RNG/network/writes; reads only via `FileAccess` inside `load_file` | Purity scan test `test_postcard_definition_script_has_no_scene_tree_network_or_writes`; `FORBIDDEN_TOKENS` scan | Met |
| NFR-2 | Typed GDScript, `gd-tools check --skip-test` clean, headless import clean, coverage ≥80% lines / ≥70% branches with loader measured and no new exclusions | Exact combined gate exit 0: 96.6% lines / 91.5% branches; `gd-tools.toml` unchanged | Met |
| NFR-4 | Safe parsing: malformed JSON, wrong types, missing/unknown keys, wrong schema version, invalid/empty values, and file errors return structured errors without crashing; JSON integer normalization matches card loader (`1.0` accepted, `1.5` rejected) | Fixtures under `tests/fixtures/postcards/`; tests assert code and path for every error class; `test_parse_json_rejects_fractional_floats_and_accepts_integer_valued_floats` | Met |
| AC-6 (loader unit tests) | Loader unit tests cover a valid file and every structured error class | 9 tests in `tests/test_sg_postcard_definition.gd` covering valid parse/load and every structured error path; fixtures for each error class | Met |

## Evidence Paths

- Loader: `games/signal_garden/core/postcard_definition.gd`, `postcard_definition.gd.uid`
- Tests: `tests/test_sg_postcard_definition.gd`, `test_sg_postcard_definition.gd.uid`
- Fixtures: `tests/fixtures/postcards/fixture_basic.json`,
  `fixture_malformed.json`, `fixture_non_object.json`,
  `fixture_wrong_schema_version.json`, `fixture_missing_key.json`,
  `fixture_unknown_key.json`, `fixture_wrong_type.json`,
  `fixture_invalid_value.json`, `fixture_invalid_art_key.json`
- Gate artifacts: `.gd-tools/artifacts/8b7ddcb266154bca9d1e4fa668b2278c/artifacts.json`
- Commits: `706b093` (P1.T1), `72846eb` (P1.T2), plus the docs commit recording this file

## Deviations

- `games/signal_garden/core/postcard_definition.gd.uid` and
  `tests/test_sg_postcard_definition.gd.uid` are Godot-generated script sidecars produced by
  `godot --headless --path . --import`; committed with their respective scripts as expected.
- No other deviations; all changes stay within Phase 1 Touches plus the generated `.uid` files.

## Notes

- Coverage of `postcard_definition.gd` is 100% of reachable lines; the only uncovered branches
  are the defensive `is_finite(number)`/range guards in `_normalize_json_numbers`, which JSON text
  cannot trigger. Project-wide coverage rose to 96.6% lines / 91.5% branches.
- No real postcard content, cards, i18n strings, UI, or docs were added; those belong to Phases 2–3.
- `gd-tools.toml`, existing card loader/simulation/UI/data, and Conductor state files were not modified.

## Primary verification

- Date: 2026-12-22
- Base: `93133f357b4bcb818f80a30fb77fcb408b016a42`; reported phase head `8eb6415cc0f1cc0ab58fa54eabf051eb298a0378`
- Guard check: working tree clean, no state or secret violations, changed files within Phase 1 Touches plus two Godot-generated `.gd.uid` sidecars (documented deviation), evidence exists, 3 reported commits, squash guard `can_squash: true`, no blockers.
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit code: 0
- Result: format/lint clean; 264/264 tests passed (9 new postcard loader tests); 96.6% lines / 91.5% branches; Godot 4.8 headless import clean. Reviewed loader, tests, and evidence; all Phase 1 contract points met.
