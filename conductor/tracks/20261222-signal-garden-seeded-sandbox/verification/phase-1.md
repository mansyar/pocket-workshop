# Phase 1 Verification — Sandbox presets and profile sandbox schema

- Track: `20261222-signal-garden-seeded-sandbox` — Add seeded free-play Sandbox gardens with profile persistence
- Phase: 1 — Sandbox presets and profile sandbox schema
- Date: 2026-12-22
- Branch: `feat/20261222-signal-garden-seeded-sandbox`
- Base commit: `409149e81e2529806f85359ba7a18a0ab09837b9`
- Head commit: `3b0ba11c6286ccd721d9a6030129a61b192ebc89`
- Result: **verified**

## Tasks and commits

| Task | Commit | Summary |
|------|--------|---------|
| P1.T1 | `fe631a7` | `feat(signal-garden): add sandbox preset definitions` — `SgSandboxPresets` and preset tests |
| P1.T2 | `3b0ba11` | `feat(signal-garden): normalize and persist sandbox layouts` — `SgSandboxState`, profile integration, `ProfileStore` accessors, tests, fixtures |

The phase evidence file is left uncommitted for the primary state commit (head above is the last Phase 1 code commit).

## Verification commands

| Layer | Command | Exit | Summary |
|-------|---------|------|---------|
| Format + lint | `gd-tools check --skip-test` | 0 | 50 files checked; format passed; lint passed; test skipped |
| Tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 360 tests total, 360 passed, 0 failed, 0 skipped; 96.3% line coverage (min 80%), 89.5% branch coverage (min 70%) |
| Import | `godot --headless --path . --import` | 0 | Clean headless import |
| Full gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All layers passed |

Supplemental targeted runs before the final gate:

- `gd-tools test tests/test_sg_sandbox_presets.gd tests/test_sg_sandbox_state.gd tests/test_sg_profile_state.gd tests/test_profile_schema.gd tests/test_profile_store.gd --compact` — 56 passed.
- `gd-tools test tests/test_garden_shed_page.gd tests/test_sg_play_scene.gd --compact` — 40 passed.

Coverage note: new `sg_sandbox_state.gd` reports only two uncovered branch short-circuits (lines 185 `or_short`, 218 `and_short`); line coverage is complete. `sg_sandbox_presets.gd` is fully covered.

## Acceptance criteria

| ID | Criterion | Evidence | Status |
|----|-----------|----------|--------|
| AC-1 | Four presets exist in fixed order (`blank`, `two_brooks`, `quiet_corner`, `crossroads`), each builds a valid 7×7 `BoardState` with all eight tiles allowed, fixed fixtures, and defined starter tiles; lookup and next/previous wrap helpers work. | `games/signal_garden/core/sg_sandbox_presets.gd`; `tests/test_sg_sandbox_presets.gd` (order, copy keys, fresh copies, valid 7×7 boards, all eight placeable, fixture and starter snapshots, distinctness, next/previous wrap, purity) | verified |
| AC-5 | Profile `{}`/legacy/invalid sandbox data and invalid/duplicate/out-of-bounds/fixture/blocked tiles normalize to deterministic schema output; known seeds with explicit tile arrays, including `[]`, restore exactly; profile schema version remains 1. | `games/signal_garden/core/sg_sandbox_state.gd`; `games/signal_garden/core/sg_profile_state.gd`; `tests/test_sg_sandbox_state.gd`; `tests/test_sg_profile_state.gd`; `tests/test_profile_schema.gd`; `tests/test_profile_store.gd`; fixtures `fixture_default.json`, `fixture_valid_full.json`; `ProfileSchema.schema_version` unchanged at 1 | verified |
| AC-6 | Sandbox layout mutations autosave seed and tiles; playback/selection do not add layout writes; Reset Progress resets Sandbox to Blank with no tiles and preserves settings. | Phase 1 scope verified: `autoload/profile_store.gd` normalizes and autosaves via existing commit path, emits signals only on actual serialized change, and `reset_progress()` resets `games.signal_garden` to `{"seed":"blank","tiles":[]}` while preserving settings (`test_sandbox_accessors_normalize_autosave_and_emit_signals`, `test_reset_progress_clears_progress_and_preserves_settings`, fixture reset tests). Playback/selection non-write paths are wired in Phase 2/3. | verified (Phase 1 scope) |

## Evidence paths

- Implementation:
  - `games/signal_garden/core/sg_sandbox_presets.gd` (+ `.uid`)
  - `games/signal_garden/core/sg_sandbox_state.gd` (+ `.uid`)
  - `games/signal_garden/core/sg_profile_state.gd`
  - `autoload/profile_store.gd`
- Tests:
  - `tests/test_sg_sandbox_presets.gd` (+ `.uid`)
  - `tests/test_sg_sandbox_state.gd` (+ `.uid`)
  - `tests/test_sg_profile_state.gd`
  - `tests/test_profile_schema.gd`
  - `tests/test_profile_store.gd`
  - `tests/test_garden_shed_page.gd` (outside Touches, see deviations)
  - `tests/test_sg_play_scene.gd` (outside Touches, see deviations)
- Fixtures:
  - `tests/fixtures/profile/fixture_default.json`
  - `tests/fixtures/profile/fixture_valid_full.json`
  - `tests/fixtures/profile/fixture_invalid_values.json` (unchanged; still exercises wrong-typed sandbox normalizing to default)
- Run artifact: `.gd-tools/artifacts/60e1508bbd47498080af6fbc58e80161/artifacts.json`

## Deviations

| File | Reason |
|------|--------|
| `tests/test_garden_shed_page.gd` | Outside Touches. One assertion after Reset Progress expected `get_sandbox() == {}`; updated to canonical blank default `{"seed":"blank","tiles":[]}`. Smallest necessary change; all other assertions preserved. |
| `tests/test_sg_play_scene.gd` | Outside Touches. One assertion after Reset Progress expected `get_sandbox().is_empty()`; updated to canonical blank default `{"seed":"blank","tiles":[]}`. Smallest necessary change; all other assertions preserved. |
| `games/signal_garden/core/sg_sandbox_presets.gd.uid` | Godot `.uid` sidecar generated by import for the new preset script; committed with P1.T1. |
| `games/signal_garden/core/sg_sandbox_state.gd.uid` | Godot `.uid` sidecar generated by import for the new state script; committed with P1.T2. |
| `tests/test_sg_sandbox_presets.gd.uid` | Godot `.uid` sidecar generated by import for the new preset test; committed with P1.T1. |
| `tests/test_sg_sandbox_state.gd.uid` | Godot `.uid` sidecar generated by import for the new state test; committed with P1.T2. |

## Notes for later phases

### Preset layouts (7×7, all eight tile types allowed, all starter tiles unlocked)

Directions use `Sg.Direction` (`N/E/S/W`). Blocked cells are `Vector2i(x, y)` in board coordinates (x right, y down). Source fixtures are `Sg.SourceFixture(id, cell, channel, sides)`; flowers are `Sg.FlowerFixture(id, cell, required_channels)`. Starter tiles use `Sg.TileState.new(tile_type, rotation, false, valve_open, filter_channel)`, so `locked = false` and Clear can remove them.

- **`blank`** — `SG_SANDBOX_BLANK_TITLE` / `SG_SANDBOX_BLANK_NOTE`
  - Blocked: none
  - Sources: `src_water` (0,3) Water `[E]`; `src_light` (3,0) Light `[S]`
  - Flowers: `flower_water` (6,3) Water; `flower_light` (3,6) Light; `flower_garden` (6,6) Both
  - Starter tiles: none
- **`two_brooks`** — `SG_SANDBOX_TWO_BROOKS_TITLE` / `SG_SANDBOX_TWO_BROOKS_NOTE`
  - Blocked: (3,1), (3,2), (3,4), (3,5)
  - Sources: `src_water` (0,2) Water `[E,S]`; `src_light` (4,0) Light `[S,W]`
  - Flowers: `flower_water` (6,2) Water; `flower_light` (1,5) Light; `flower_bridge` (5,5) Both
  - Starter tiles: (1,2) straight r1; (2,2) elbow r1; (4,1) straight r0; (5,4) filter r0 channel light; (2,4) delay r0; (5,1) bridge r0
- **`quiet_corner`** — `SG_SANDBOX_QUIET_CORNER_TITLE` / `SG_SANDBOX_QUIET_CORNER_NOTE`
  - Blocked: (2,3), (5,5), (6,5), (5,6)
  - Sources: `src_water` (0,4) Water `[E,N]`; `src_light` (2,0) Light `[S,E]`
  - Flowers: `flower_water` (6,2) Water; `flower_light` (4,6) Light; `flower_both` (0,0) Both
  - Starter tiles: (1,4) straight r1; (2,1) splitter r2; (3,2) elbow r1; (4,4) gate r0; (4,5) delay r3; (1,1) valve r1 `valve_open = false`
- **`crossroads`** — `SG_SANDBOX_CROSSROADS_TITLE` / `SG_SANDBOX_CROSSROADS_NOTE`
  - Blocked: (0,0), (6,0), (0,6), (6,6)
  - Sources: `src_water` (0,3) Water `[E,N,S]`; `src_light` (3,0) Light `[S,W,E]`
  - Flowers: `flower_water` (6,3) Water; `flower_light` (3,6) Light; `flower_corner_a` (1,1) Water; `flower_corner_b` (5,5) Light
  - Starter tiles: (2,3) straight r1; (4,3) straight r1; (3,2) straight r0; (3,4) straight r0; (3,3) bridge r0; (2,2) filter r0 channel light; (4,4) valve r2 `valve_open = false`; (5,2) gate r1

### Public API — `SgSandboxPresets` (`class_name SgSandboxPresets extends RefCounted`)

- Constants: `PRESET_IDS` = `["blank", "two_brooks", "quiet_corner", "crossroads"]`, `DEFAULT_SEED` = `"blank"`, `BOARD_WIDTH` / `BOARD_HEIGHT` = 7.
- `ids() -> Array[String]` — fresh copy of preset IDs in fixed order.
- `has_preset(seed: String) -> bool` — exact ID presence check.
- `default_seed() -> String` — `"blank"`.
- `get_preset(seed: String) -> Dictionary` — fresh deep copy for a known seed, safe fallback to `blank` for unknown seeds. Keys: `id`, `title_key`, `note_key`, `width`, `height`, `allowed_tiles` (all eight `Sg.TileType` values), `blocked` (`Array[Vector2i]`), `sources` (`Array[Sg.SourceFixture]`), `flowers` (`Array[Sg.FlowerFixture]`), `tiles` (`Array[Sg.TileSetup]`). The dictionary is accepted directly by `BoardState.create(...)` (it ignores the copy/id metadata keys).
- `next_seed(seed: String) -> String` / `previous_seed(seed: String) -> String` — move through `PRESET_IDS` with wrap-around; unknown seeds resolve through `blank` first.

### Public API — `SgSandboxState` (`class_name SgSandboxState extends RefCounted`)

- Constants: `TILE_TYPE_NAMES` (lowercase name → `Sg.TileType`), `CHANNEL_NAMES` (`water`/`light` → `Sg.CHANNEL_*`), `DEFAULT_VALVE_OPEN` (`true`), `DEFAULT_FILTER_CHANNEL` (`"water"`), `SAFE_INT_LIMIT`.
- `defaults() -> Dictionary` — fresh `{"seed": "blank", "tiles": []}`.
- `default_for_seed(seed: String) -> Dictionary` — canonical starter layout for a known seed, sorted row-major; unknown seed → `defaults()`.
- `normalize_seed(value: Variant) -> String` — trims and accepts known IDs; anything else → `"blank"`.
- `normalize(value: Variant) -> Dictionary` — canonical `{"seed": ..., "tiles": [...]}`:
  - Non-dictionary, missing/invalid/unknown/non-string seed, or legacy `{}` → `defaults()` (tiles discarded). Whitespace-padded known seeds are accepted.
  - Known seed with missing or non-array `tiles` → `default_for_seed(seed)` starter layout.
  - Explicit array (including `[]`) is authoritative.
  - Tile fields: `x`, `y`, `type`, `rotation`, `valve_open`, `filter_channel`. Outputs exact `int` / `bool` / `String` values; integer-valued JSON floats for `x`/`y`/`rotation` within ±2^53 are accepted and converted to `int`.
  - Drops non-dict entries, missing/invalid coordinates, out-of-bounds cells, blocked/fixture cells, unknown/missing/wrong-typed `type`, and present-but-invalid `rotation` (absent defaults to 0; `0..3` accepted).
  - `valve_open` defaults to `true` and `filter_channel` to `"water"` when absent or invalid.
  - Duplicate cells keep the first accepted entry; output tiles are sorted row-major (y then x) and detached from caller input (input never mutated).
- `tile_to_dict(cell: Vector2i, tile: Sg.TileState) -> Dictionary` — six-field canonical tile dict; `null` tile → `{}`; unknown type/channel map safely.
- `encode_board(seed: String, board: Variant) -> Dictionary` — serializes every placed tile from a `BoardState` (including preset starters) through `normalize` in canonical order. Invalid/null board → `default_for_seed(resolved_seed)`. Tiles occupying cells blocked/fixture for the target seed are dropped.
- `to_board_config(layout: Variant) -> Dictionary` — normalized layout plus target preset's width/height, allowed tiles, blocked cells, sources, flowers, and exact normalized tile setups as `Array[Sg.TileSetup]`.
- `create_board(layout: Variant) -> BoardState.CreationResult` — `BoardState.create(to_board_config(layout))`.

### Profile integration

- `SgProfileState.defaults()["sandbox"]` → `{"seed": "blank", "tiles": []}`.
- `SgProfileState.normalize(...)` and `normalize_sandbox(...)` delegate to `SgSandboxState.normalize(...)`; wrong-typed/legacy sandbox values become the normalized blank default.
- `ProfileSchema` was not modified; `schema_version` remains `1`.

### Public API — `ProfileStore` sandbox accessors (`autoload/profile_store.gd`)

- `get_sandbox() -> Dictionary` — deep copy of the normalized sandbox; non-dictionary defensive fallback → `SgSandboxState.defaults()`.
- `set_sandbox(sandbox: Dictionary) -> void` — normalizes through `SgSandboxState.normalize` and autosaves through the existing `_commit_candidate(candidate, false, true)` path; emits `progress_changed` and `profile_changed` only when the serialized profile actually changes. Legacy/invalid input normalizes to blank default; known seed with missing `tiles` loads starters.
- `get_sandbox_seed() -> String` — active normalized seed.
- `get_sandbox_tiles() -> Array[Dictionary]` — deep copy of the normalized tile array.
- `set_sandbox_layout(seed: String, tiles: Array) -> void` — normalizes `{"seed": seed, "tiles": tiles}` and autosaves/emits signals on actual mutation. An explicit `[]` is authoritative; unknown seed normalizes to blank with no tiles.
- `reset_progress()` — resets `games.signal_garden` to `SgProfileState.defaults()` (sandbox back to Blank with no tiles) while preserving all settings.

### Fixture updates

- `fixture_default.json` — sandbox is now `{"seed": "blank", "tiles": []}` in canonical serialized order.
- `fixture_valid_full.json` — sandbox is now a canonical `crossroads` layout with two sorted tiles: (2,2) filter rotation 1 channel light, and (4,4) valve rotation 2 `valve_open = false` channel water.
- Existing legacy `{}` and wrong-typed (`null`, string, number, arrays, bool) sandbox normalization is covered in `test_sg_profile_state.gd` and `test_profile_schema.gd`; `fixture_invalid_values.json` remains an invalid-input fixture.

## Primary verification

- Date: 2026-12-22
- Phase base: `409149e81e2529806f85359ba7a18a0ab09837b9`
- Head verified: `3b0ba11c6286ccd721d9a6030129a61b192ebc89`
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit code: `0`
- Result: format/lint clean; `360/360` tests passed in `6.93s`; `96.3%` line coverage / `89.5%` branch coverage; headless import clean.
- Accepted deviations: `.uid` sidecars for the two new core scripts and two new test scripts; minimal updates outside Touches in `tests/test_garden_shed_page.gd` and `tests/test_sg_play_scene.gd` changing the post-reset sandbox expectation to the canonical blank layout.
- Verdict: accepted as verified.
