# Add seeded free-play Sandbox gardens with profile persistence — Specification

## Overview

Replace the Signal Garden Sandbox placeholder with a playable, goal-free garden that uses the existing board, tile tray, deterministic simulation, and Storybook theme. The Sandbox offers four built-in seeds: a Blank plot plus three named seeded gardens. Players place and arrange any of the eight tile types, run and pause the simulation, clear placed tiles, and switch seeds. The active seed and placed-tile layout persist in the existing `games.signal_garden.sandbox` profile field and resume on launch.

## Problem / Motivation

The Sandbox tab currently shows a placeholder panel and disables the board, tray, and actions. The profile already reserves an empty `sandbox` object, but it stores arbitrary data rather than a validated seed and layout. Players who finish or pause the 20-card progression have no free-play garden, and the product promise of seeded Sandbox play with run, pause, clear, and rebuild controls is unmet.

## Goals & Success Metrics

- Deliver four valid, playable Sandbox seeds (Blank plus three named gardens) using all eight tile types.
- Let players edit, undo, clear, run, pause, and switch seeds without affecting card progress or card boards.
- Persist the active seed and exact placed-tile layout through the existing profile with deterministic normalization and autosave, and resume it on launch.
- Keep the existing custom Storybook UI, keyboard/Android Back behavior, accessibility options, copy rules, and test gate green.

## Scope

### In Scope

- Pure typed Sandbox preset definitions for four built-in seeds.
- Pure Sandbox profile schema helpers and integration with `SgProfileState` and `ProfileStore`.
- Playable Sandbox mode in `SgPlayController` (isolated board/undo, editing, clear, seed switching, playback, snapshot export/restore).
- Playable Sandbox tab in `SgPlayScene` with a header seed selector, all eight tray tiles, actions, Clear, status copy, autosave, resume, and reset integration.
- Localized strings, README/CHANGELOG updates, tests, and evidence.

### Out of Scope

- User-generated seeds, seed codes, seed sharing, or uploading/downloading gardens.
- Spawning or moving sources, flowers, or blocked cells in Sandbox.
- Saving mid-simulation tick state; boards always resume from their placed tiles and restart playback idle.
- Audio assets/cues, final px art polish, or app icon work (RM-7).
- Release playtest fixes and progression tuning (RM-8).
- Any change to the 20 cards, postcards, profile settings schemas, or product docs.
- Full modularization of existing large UI scripts; follow existing script organization and style.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Provide four built-in Sandbox presets identified as `blank`, `two_brooks`, `quiet_corner`, and `crossroads` in a pure typed module. Every preset is a 7×7 valid `BoardState` with fixed sources, flowers, and blocked cells, allows all eight tile types, and includes fixed-start placement of starter tiles where defined. `blank` is the default seed; it has fixed Water and Light sources, a few neutral flowers to demonstrate cause and effect, no blocked cells, and no starter tiles. The three named seeds vary blocked cells, source/flower placement, and starter tiles so they play differently. | Must |
| FR-2 | The Sandbox tab is playable in the existing play scene: the board, all-eight tile tray, selection/placement, rotate, remove, valve/filter context action, Grow/Pause/Resume, Undo, Clear, status row, and Garden Shed/Postcards navigation work. In Sandbox, the card header becomes a Sandbox header showing the current seed title and a one-line seed description with large Previous seed and Next seed buttons; card goal, hint, card navigation, completion panel, postcard note, and card validation messages are hidden or inactive. | Must |
| FR-3 | Sandbox editing supports tray selection and placement on any in-bounds non-blocked, non-fixture cell, selecting placed tiles to rotate or remove, valve open/close and filter channel switching, and Undo. Clear removes every placed tile (including preset starter tiles) while keeping fixed sources, flowers, and blocked cells, stops playback, and is Undoable when tiles were removed. Clear on an already empty tile set is a gentle no-op. | Must |
| FR-4 | Previous/Next seed buttons switch to the next/previous preset in fixed order with wrap-around, stop playback, clear selection/hint state, load that preset's fresh starting layout, reset the Sandbox undo history, and immediately save the new seed and layout. Cards and Sandbox keep independent boards, undo histories, and playback state; switching tabs stops active playback without discarding either layout, and Sandbox edits never modify card state or emit card completion. | Must |
| FR-5 | `games.signal_garden.sandbox` normalizes to `{ "seed": "<preset-id>", "tiles": [ ... ] }`. Each tile has integer `x`, `y`, string `type` in the eight tile names, integer `rotation` 0–3, boolean `valve_open`, and string `filter_channel` `"water"` or `"light"`; normalized output always contains all six fields and tiles are sorted deterministically row-major (`y`, then `x`). Missing/legacy `{}`, non-dictionary values, missing/unknown/non-string seeds normalize to `{"seed":"blank","tiles":[]}`. For a known seed with missing/non-array `tiles`, use that preset's starter layout; an explicit array (including `[]`) is authoritative after per-tile validation. Invalid tile entries are dropped; duplicate cell positions keep the first; out-of-bounds, fixture, or blocked cells are dropped; unknown keys are dropped. Profile `schema_version` stays 1. | Must |
| FR-6 | `SgProfileState` and `ProfileStore` expose typed Sandbox accessors and setters for the active seed and tiles/layout. Every Sandbox mutation that changes the persisted layout (place, rotate, remove, valve/filter toggle, undo, clear, seed switch) autosaves immediately through `ProfileStore` along with the active seed. Playback ticks and UI selection do not write layout changes. Reset Progress resets Sandbox to the default Blank seed with no placed tiles while preserving all audio, accessibility, and display settings. | Must |
| FR-7 | On launch with saved `last_mode: "sandbox"`, the scene restores the saved seed and exact saved tile layout (including tile type, rotation, valve, and filter state), then shows the Sandbox tab; invalid profile data falls back through FR-5 normalization to Blank. Restoring Sandbox must not clobber the saved `last_card_id` or emit a transient `last_mode: "cards"` write. If the Sandbox was the last active mode, switching back to Cards resumes the saved valid card (falling back to Card 1). First launch or reset still starts on Card 1. Boards resume idle from the saved placed tiles. | Must |
| FR-8 | Grow runs the same deterministic tick playback as cards in Sandbox with Pause/Resume, reduced-motion and signal-label support, and an end state when the simulation settles or reaches the Sandbox tick cap. Sandbox playback has no validator goal, hint, constraints, completion panel, postcard unlock, `card_completed` event, or completion status; blooming and pulses are visual feedback only. Status copy uses gentle Sandbox wording. | Must |
| FR-9 | All new Sandbox labels, seed titles/descriptions, Clear action, and status text live in `common/i18n/sg_strings.csv` with the compiled `sg_strings.en.translation` regenerated. Copy follows product rules: sentence case, plain language, no `wrong`/`error`/`fail` substrings, no banned jargon (at least `boolean`, `logic gate`, `state machine`, `tick rate`), and no exclamation marks. README and CHANGELOG describe the seeded Sandbox, controls, persistence, and deferred RM-7/RM-8 follow-ups. Product and product-guideline docs stay unchanged; `conductor/tech-stack.md` sync is handled by the primary doc-sync step. | Must |

## Non-Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| NFR-1 | Preset definitions and sandbox schema/normalization are pure typed GDScript with no scene tree, file access, timers, RNG, or engine side effects; controller sandbox logic remains deterministic and testable headlessly. | Must |
| NFR-2 | Persisted Sandbox data normalizes deterministically and safely: malformed, unknown, duplicate, or conflicting entries never crash startup and always produce a valid layout. Profile save remains atomic through `ProfileStore`. | Must |
| NFR-3 | Sandbox UI uses custom Storybook theme controls, 44×44 minimum touch targets, visible non-color-only focus/selection states, keyboard focus traversal, `Esc`/Android Back behavior consistent with existing overlays, and respects Reduced Motion and Signal Labels. | Must |
| NFR-4 | Existing 20-card progression, postcard collection, Garden Shed settings, display/audio behavior, and profile settings remain backward compatible; all existing tests stay green or are intentionally updated only where Sandbox normalization changes reserved-field expectations. | Must |
| NFR-5 | Full verification gate passes with at least 80% line and 70% branch coverage project-wide, clean `gd-tools` format/lint, headless import, and a clean 2-frame smoke boot on the final tree. | Must |
| NFR-6 | Sandbox and persistence are fully offline/local; no accounts, network, telemetry, or external files are introduced. | Must |
| NFR-7 | No hardcoded new user-facing text in scene/controller code; all strings resolve from the translation catalog. | Must |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Four presets exist in fixed order (`blank`, `two_brooks`, `quiet_corner`, `crossroads`), each builds a valid 7×7 `BoardState` with all eight tiles allowed, fixed fixtures, and defined starter tiles; lookup and next/previous wrap helpers work. | FR-1, NFR-1 |
| AC-2 | Switching to the Sandbox tab shows a playable board/tray/actions and seed header with Previous/Next seed buttons; card-only goal/hint/navigation/completion UI is absent or hidden, and all eight tile types are selectable. | FR-2, NFR-3 |
| AC-3 | In Sandbox a player can place, select, rotate, remove, toggle valve/filter, undo, and Clear; Clear removes starter and player tiles while keeping fixtures/blocked cells, and can be undone when tiles were removed. | FR-3 |
| AC-4 | Previous/Next seed switches preset in wrapped order with fresh layout, reset undo, and immediate save; card and Sandbox boards/undo/playback stay isolated across tab switches. | FR-4 |
| AC-5 | Profile `{}`/legacy/invalid sandbox data and invalid/duplicate/out-of-bounds/fixture/blocked tiles normalize to deterministic schema output; known seeds with explicit tile arrays, including `[]`, restore exactly; profile schema version remains 1. | FR-5, NFR-2 |
| AC-6 | Sandbox layout mutations autosave seed and tiles; playback/selection do not add layout writes; Reset Progress resets Sandbox to Blank with no tiles and preserves settings. | FR-6 |
| AC-7 | Launching with Sandbox as last active restores exact seed and tiles/tile state and shows Sandbox without clobbering `last_card_id`; Cards retains the saved valid card; first launch starts Card 1; boards resume idle. | FR-7 |
| AC-8 | Sandbox Grow/Pause/Resume uses deterministic tick playback with reduced-motion/signal-label support and no goal/completion/postcard/card-completion behavior; settled status copy is gentle Sandbox wording. | FR-8, NFR-3 |
| AC-9 | Scene tests cover seed selector layout/focus, tile editing, Clear/Undo, seed switching, autosave/resume/reset, Esc/Android Back, accessibility toggles, and 44×44 targets using the custom theme. | FR-2, NFR-3, NFR-4 |
| AC-10 | Copy audit confirms all Sandbox CSV values/keys resolve and obey banned-word/exclamation/jargon rules; README and CHANGELOG document Sandbox; product and product-guideline docs are unchanged. | FR-9, NFR-7 |
| AC-11 | Final tree passes the full verification gate with 80/70 coverage, import, and smoke; Windows release and Android debug exports succeed during integrated verification; PR media captures the Sandbox states. | NFR-5, FR-9 |

## Edge Cases

- Save contains legacy `{}` or wrong-typed sandbox value: normalize to Blank with no tiles and never crash or backup unless the overall profile is invalid/future.
- Save contains unknown seed: normalize to Blank with no tiles.
- Save contains known seed but invalid tile entries or duplicate positions: drop bad entries/keep first duplicate, preserve the rest in deterministic row-major order.
- Save contains known seed and `tiles: []`: restore an intentionally cleared garden, not preset starter tiles.
- Clear pressed with no placed tiles: gentle no-op status; no undo snapshot and no unnecessary layout write.
- Place/clear/seed switch attempted during playback: controls that mutate layout stop playback first where existing controller rules allow, or reject with the existing playback-active result; behavior matches card editing rules.
- Seed switching while selected tile/hint active: selection and transient panel state are cleared, and the fresh preset loads idle.
- Undo after Clear: restores the cleared tiles (including preset starter tiles) and persists the restored layout.
- Reset Progress from Garden Shed while in Sandbox: clears progress and sandbox to default Blank, returns to fresh Card 1, closes overlays, and keeps settings.
- Last active sandbox mode saved with an unknown `last_card_id`: still shows Sandbox on launch with the normalized garden; switching to Cards falls back to Card 1.
- Headless/no-GPU runs: Sandbox scene, profile saves, and tests run without rendering or device-specific assumptions.
- Missing translation key or long localized seed description: layout wraps without clipping or overlapping at 640×360.

## Dependencies

- `20261221-signal-garden-board-ui` (complete, PR #3) — board/controller/scene/theme/accessibility foundations.
- `20261222-signal-garden-profile-postcards` (complete, PR #5) — `ProfileStore`, reserved sandbox object, resume/reset flow, Garden Shed/Postcards overlays.

## Open Questions & Assumptions

- Assumption: built-in presets are fixed code-level definitions in a pure GDScript module, not external JSON content; seed sharing and user-authored layouts are deferred.
- Assumption: tile `type` and `filter_channel` persist as readable lowercase strings matching card data conventions, while lying on the canonical profile field names `x`, `y`, `type`, `rotation`, `valve_open`, and `filter_channel`.
- Assumption: one active Sandbox layout is persisted; switching seeds starts fresh and replaces the previous saved layout with no confirmation dialog. Clear is an explicit in-sandbox action and Undo can reverse it.
- Assumption: Sandbox has a fixed simulation tick cap (matching existing simulation limits) so runaway loops settle cleanly.
- No open product questions remain for this track.

## References

- [Product Definition](../product.md)
- [Product Guidelines](../product-guidelines.md)
- [Tech Stack](../tech-stack.md)
- [Workflow](../workflow.md)
- [Roadmap](../roadmap.md)
- [Play Scene UI](../../games/signal_garden/ui/play_scene.gd)
- [Play Controller](../../games/signal_garden/ui/play_controller.gd)
- [Profile State](../../games/signal_garden/core/sg_profile_state.gd)
- [Profile Store](../../autoload/profile_store.gd)
