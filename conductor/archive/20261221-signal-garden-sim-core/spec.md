# Implement the deterministic Signal Garden simulation core and card validator — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Build the pure headless Signal Garden simulation core under
`games/signal_garden/core/`: typed GDScript models for tile geometry and board
state, a deterministic two-channel tick simulation covering all eight tile
types, a structured run trace, a versioned card schema and loader, and a
constraint validator that runs a clean tick-1 simulation against the supplied
card board without resetting or mutating it. No scenes, UI, save system, or
real cards are included.

## Problem / Motivation

The foundation project boots a preview card but contains no gameplay logic.
The UI track (RM-3) and card-content track (RM-4) both need one tested source
of truth for Signal Garden rules. Without it, each layer would reimplement or
misinterpret propagation, tile behavior, and win conditions, causing rework
and unfair puzzles. Ambiguity in rules would also make card validation and
hint behavior unreliable.

## Goals & Success Metrics

- **Goal:** Deliver a complete, deterministic Signal Garden core that RM-3 and
  RM-4 can drive without modifying rule internals, verified entirely headlessly.
- **Metric:** The full project gate exits 0 with all eight tile types, both
  channels, trace events, card constraints, and malformed-card cases covered by
  tests; repeated runs of the same board produce identical traces.

## Scope

### In Scope

- Typed core model for channels, directions, tile types, rotation, and
  rotation-aware ports.
- Board state: board dimensions, fixtures, blocked cells, locked and editable
  tiles, per-tile state, allowed tile types, editing operations, reset, copy,
  and unlocked tile count.
- Deterministic synchronous tick simulation for all eight tile types, sources,
  flowers, blocked/lost pulses, tick cap, quiescent stop, and structured trace.
- Card JSON schema v1, loader with structured typed errors, and test fixture
  cards.
- Card validator checking target blooms, keep-closed flowers, unlocked tile
  limit, allowed tile types, and board/card layout consistency.
- Golden-trace tests, schema and validator tests, README/CHANGELOG sync.

### Out of Scope

- Scenes, board UI, HUD, input handling, art, audio, animations, hint display,
  and the postcard screen (RM-3, RM-4, RM-7).
- Authoring the 20 real cards, hint copy, and postcard metadata (RM-4).
- Save/resume, settings persistence, undo history stack, and sandbox generation
  or persistence (RM-3, RM-5, RM-6).
- Mid-run state persistence or loading a partially completed run.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | The core exposes typed Water/Light channel masks, N/E/S/W directions, all eight tile types (Straight, Elbow, Splitter, Bridge, Valve, Delay, Filter, Gate), rotations 0–3 clockwise, and rotation-aware port geometry. Rotation 0 ports: Straight, Valve, Delay, and Filter N–S; Elbow N–E; Splitter N/E/W (T); Bridge N/E/S/W; Gate signal N–S plus control port E. | must |
| FR-2 | Board state supports rectangular dimensions 1–12 (MVP default 7×7), blocked cells, fixed sources and flowers, locked and editable tiles, per-tile state (valve open/closed default open, filter channel default Water), and allowed tile types (all eight when unspecified). Place, rotate, remove, toggle valve, set filter channel, reset, and copy operations work. Invalid edits (out of bounds, blocked/fixture cell, occupied cell, locked tile, disallowed type) fail with a typed error and mutate nothing. Unlocked tile count is exposed. | must |
| FR-3 | Simulation is deterministic and synchronous. Each source emits one pulse per configured output side on tick 1; pulses carry channel masks. Tiles process arrivals and emit to neighbours on the next tick: Straight/Elbow route to the other port; Splitter duplicates to all other open ports; Bridge routes straight through to the opposite side without mixing channels; Valve passes when open and blocks when closed; Delay emits one tick later; Filter passes only its chosen channel; Gate passes signal only in a tick when its control port receives any channel (control pulse consumed). Flowers accumulate channels and bloom at the tick their required mask is met. Pulses hitting an empty or blocked cell or a non-matching port are lost and recorded. Runs stop early when no pulses are in flight or at `max_ticks` (default 64, card-overridable), and never mutate board state. | must |
| FR-4 | The run trace records per-tick emissions, blocked/failed deliveries with reasons (`empty`, `blocked cell`, `no port`, `closed valve`, `filtered`, `gate closed`), flower receptions and blooms, and a summary containing `ticks_run`, `stop_reason`, and flower states with bloom tick. Ordering is stable across runs and platforms and sufficient for RM-3 animation and blocked-pulse feedback. | must |
| FR-5 | Card schema v1 requires `schema_version: 1`, `id`, `title_key`, `goal_key`, `hint` (`text_key`, `icon`), `postcard_id`, `board` (`width`, `height`, `blocked`, `sources` with channel and output sides, `flowers` with required channels, `initial_tiles` with type/rotation/locked/state), `allowed_tiles`, and `bloom_targets`, with optional `keep_closed`, `max_tiles`, and `max_ticks`. The loader parses JSON into typed definitions and returns structured errors for malformed JSON, missing/wrong/unknown keys, bad values, duplicate IDs, overlapping cells, out-of-bounds entries, source sides leaving the board, missing/overlapping constraint IDs, and initial tiles not in `allowed_tiles`; it never crashes. Real cards stay in RM-4; RM-2 adds test fixture cards only. | must |
| FR-6 | The validator runs a clean tick-1 simulation against the supplied card board without resetting or mutating it and returns passed/failed status, structured failures, the simulation result, and the unlocked tile count. It checks that every `bloom_targets` flower bloomed, every `keep_closed` flower did not bloom, the unlocked tile count does not exceed `max_tiles` when present (locked tiles excluded), every board tile type is in `allowed_tiles`, and the board matches the card's dimensions, fixtures, and locked layout. Passing requires all checks to pass. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Determinism and purity: no randomness, scene tree, autoloads, network, or file writes in simulation/validation; results do not depend on dictionary insertion order; repeated calls return identical results; simulation does not mutate `BoardState`. |
| NFR-2 | Typed GDScript, clean `gd-tools` formatting and lint, tests under the 5-second per-test timeout, and project coverage at or above 80% lines and 70% branches with the new core exercised. |
| NFR-3 | Bounded inputs and work: board dimensions 1–12, `max_ticks` 1–256, simulation work O(ticks × cells), malformed input reported and never fatal. |
| NFR-4 | Offline and data-safe: only local card JSON is read; no persistence, telemetry, or external services; test fixtures are not shipped in exports. |
| NFR-5 | Documentation sync at completion: README and CHANGELOG accurately describe the headless core and schema, and state that no playable board or real cards exist yet. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Tests cover port geometry for all eight tile types at rotations 0–3 plus direction, opposite, and rotation helper behavior. | FR-1 |
| AC-2 | Tests cover every board operation, defaults, unlocked tile count, reset/copy deep-copy behavior, and each invalid-edit case leaving state unchanged. | FR-2 |
| AC-3 | Tests cover all eight tile rules, single and both channels, simultaneous arrivals, multiple source sides, flower accumulation and bloom ticks, loss and block reasons, delay and gate timing, loops with `max_ticks`, quiescent stop, and identical golden traces across repeated runs. | FR-3 |
| AC-4 | Tests assert trace events, block reasons, deterministic event ordering, and all summary fields on fixture scenarios. | FR-4 |
| AC-5 | Loader tests accept valid fixture cards and reject every malformed-card case with typed errors and no crash; fixtures live under `tests/fixtures/` and are excluded from exports. | FR-5 |
| AC-6 | Validator tests cover passing solutions, each failure type, locked-tile exclusion from `max_tiles`, mismatched-board rejection, and structured result contents. | FR-6 |
| AC-7 | The full gate (`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`) exits 0; repeated simulations are byte-identical; core has no scene-tree, network, or persistence dependency. | NFR-1, NFR-2, NFR-3, NFR-4 |
| AC-8 | README and CHANGELOG accurately describe the headless core, schema, and remaining missing UI/cards; fixture export exclusion is verified. | NFR-4, NFR-5 |

## Edge Cases

- Empty board with no tiles or fixtures.
- Source with no connected path (pulses lost at empty or blocked cells).
- Tile on the board border emitting outside the board.
- Pulse arriving at an empty cell, blocked cell, missing port, closed valve,
  filtered channel, or closed gate.
- Multiple sources, channels, or pulses arriving at the same tile or side on the
  same tick.
- Splitter cycles and loops that only stop at `max_ticks`.
- Delay chains of multiple tiles and delay feeding a Gate.
- Gate signal and control pulses aligned on the same tick vs offset ticks, and
  control pulses on either channel.
- Filter receiving both channels simultaneously.
- Valve toggled between runs on the same board.
- Flower requiring both channels that receives them on different ticks.
- `keep_closed` flower that never blooms, and one that blooms early.
- `max_tiles: 0` valid only with no unlocked tiles.
- Card errors: bad `schema_version`, missing/unknown keys, wrong types, duplicate
  fixture IDs, overlapping cells, out-of-bounds positions, source sides leaving
  the board, empty `allowed_tiles` or `bloom_targets`, missing or overlapping
  constraint IDs, initial tile not in `allowed_tiles`, tile state on an
  incompatible tile type, `max_ticks` outside 1–256, dimensions outside 1–12,
  and malformed JSON text.

## Dependencies

- **Tracks:** none (RM-1 foundation is merged).
- **External:** none.

## Open Questions & Assumptions

- **Assumption:** Board dimensions are data-driven from 1 to 12 while MVP cards
  default to 7×7.
- **Assumption:** Real 20-card content, hint copy, and postcard metadata are
  authored in RM-4; RM-2 delivers schema v1, loader, validator, and test
  fixture cards only.
- **Assumption:** `max_tiles` counts unlocked, player-editable tiles and
  excludes locked/given tiles.
- **Assumption:** Default tile state is valve open, filter channel Water,
  rotation 0, and default `max_ticks` is 64.
- **Assumption:** The hint `icon` value is an opaque non-empty token mapped to
  art in a later UI track.
- **Assumption:** Undo history stack, UI, save/resume, and sandbox generation
  are deferred to RM-3, RM-5, and RM-6.

## References

- `conductor/product.md`
- `conductor/tech-stack.md`
- `conductor/product-guidelines.md`
- `conductor/roadmap.md` (RM-2)
