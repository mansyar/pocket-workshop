# Add versioned profile save, resume, settings, and Postcards collection — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

This track adds the local profile layer and player-facing surfaces that turn Signal Garden from a single-session playable board into a game that remembers you: a versioned JSON profile with autosave and recovery, a Garden Shed Pause/Settings page (audio, accessibility, display, reset progress, resume/back), cross-session resume to the last active card/mode, and a Postcards scrapbook collection that unlocks each of the 20 postcards when its card is solved. It also absorbs the focused UI debt deferred from RM-3 (modal focus handling, StatusRow multi-locale spacing, combined multi-card load error dismissal) and prepares the audio/display/profile foundations RM-6 and RM-7 will build on.

## Problem / Motivation

Today card completion, reduced-motion and signal-label toggles, and display mode live only in memory; closing the game loses everything. The 20 postcard metadata files authored in RM-4 are unused at runtime, there is no Pause/Settings page, no audio buses or controls, no Postcards list, and no way to reset progress. Players cannot resume where they left off, and accessibility toggles exist in code without controls. The RM-3 review also deferred modal focus bugs (F8), StatusRow spacing under longer locale text (F9), and multi-card load errors that only dismiss one at a time.

## Goals & Success Metrics

- **Goal:** A player's completed cards, unlocked postcards, last active card/mode, and settings survive closing and reopening the game on Windows and Android.
- **Metric:** Automated round-trip tests verify profile save/reload with 100% fidelity of supported fields, and corrupt/future profile files recover to defaults without crashing.
- **Goal:** Every one of the 20 postcards is viewable in the scrapbook, locked until its card is solved, with a composed illustration, title, and Big Idea.
- **Metric:** Headless UI tests cover all 20 entries, unlock transition, locked privacy behavior, and persistence.
- **Goal:** The Garden Shed page exposes every control listed in the product guidelines and opens from every screen via button, `Esc`, and Android Back.
- **Metric:** Tests verify every control changes state/persists, reset confirmation behaves correctly, and focus/keyboard navigation works.

## Scope

### In Scope

- Versioned local profile at `user://profile.json` with `schema_version: 1`, shell settings, and a namespaced `games.signal_garden` section; atomic writes, corrupt/future fallback, migration helper.
- A `ProfileStore` autoload owning load, autosave, typed accessors, card-completion and last-active updates, reset, and change signals; test-injectable file path.
- Garden Shed Pause/Settings page styled with the custom Storybook theme (no stock Godot controls), reachable from every gameplay screen via icon button and `Esc`/Android Back.
- Audio controls: Master, SFX, Ambient sliders and Mute, backed by real `SFX` and `Ambient` audio buses; no audio assets or cue playback (RM-7).
- Accessibility controls: Reduced Motion and Signal Labels toggles, applied live to the play controller/board view and persisted.
- Display control on Windows: Borderless fullscreen / Windowed toggle persisted in the profile, applied at startup, and updated by `F11` / `Alt+Enter`.
- Progress: Reset progress action with a custom confirmation dialog that clears card/postcard/sandbox state and last active position while keeping settings.
- Resume: first launch lands on Card 1; later launches resume the last valid active card/mode; switching cards updates the saved position. Partial card board layouts and simulation ticks are not saved.
- Card completion hook: solving a card marks it completed, unlocks its linked postcard by `postcard_id`, shows a "Postcard saved" note and a Postcards link, and saves immediately.
- Postcards scrapbook page: all 20 postcards in card order; unlocked entries show a runtime-composed mini illustration built from existing `assets/art/sg/` sprites keyed by `art_key`, title, and Big Idea; locked entries show a muted silhouette/blank stamp with title and Big Idea hidden. Reachable from an always-visible nav button and the completion panel. No grading or numeric progress pressure.
- Focused UI debt: modal overlays transfer focus in on open and restore previous focus on close (F8); StatusRow handles multi-locale text wrapping without clipping (F9); multiple card load errors dismiss together; new Settings and Postcards screens live in their own scripts.
- English copy externalized to `common/i18n/sg_strings.csv` with regenerated `sg_strings.en.translation`; README and CHANGELOG updated; product docs untouched. `conductor/tech-stack.md` sync is handled by the primary doc-sync step.

### Out of Scope

- Sandbox gameplay and sandbox persistence behavior (RM-6); only an empty reserved `sandbox` section is schema-checked and preserved.
- Audio files, audio cue playback, synthesized SFX/ambient loop, audio listening checks (RM-7).
- Final `px` art recipes/PNG assets, postcard final illustration polish, wordmark, and garden presentation (RM-7).
- Persisting in-progress card tile layouts or mid-simulation tick state.
- Full modularization of `board_view.gd` / `play_scene.gd` / `play_controller.gd` or removing their existing `gdlint` file-line suppressions.
- New cards, new postcard metadata, localization beyond English, accounts, cloud saves, analytics, or online features.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Persist a local profile at `user://profile.json` as JSON with `schema_version: 1`, top-level `settings` and `games` objects, and `games.signal_garden` containing `completed_cards` (string array), `unlocked_postcards` (string array), `last_mode` (`"cards"` or `"sandbox"`), `last_card_id` (string), and a reserved `sandbox` object. Serialization is deterministic. | must |
| FR-2 | Saves are atomic (temporary file then rename). Missing, malformed, non-object, unsupported future-version, or structurally invalid profiles load documented defaults without crashing; before overwriting a malformed or future-version file, preserve it as `user://profile.json.bak`. Out-of-range/invalid settings normalize to defaults; unknown keys are ignored. A migration helper normalizes supported schema versions to current. | must |
| FR-3 | Provide a `ProfileStore` autoload that loads on startup (headless-safe), exposes typed getters/setters for settings and progress, records card completion with its `postcard_id`, records last active mode/card, resets progress, emits change signals, autosaves on every mutation, and allows tests to inject a temporary `user://` profile path. | must |
| FR-4 | Provide a Garden Shed Pause/Settings page styled with the custom theme (no stock controls), reachable from every gameplay screen via a large icon button, `Esc`, and Android Back (Back opens pause/back instead of quitting). It includes Audio (Master/SFX/Ambient sliders + mute), Accessibility (Reduced Motion, Signal Labels), Display (Windowed/Borderless fullscreen on Windows), Progress (Reset progress with confirmation), Resume, and Back. Changes apply immediately and persist; Resume returns to the same board state. | must |
| FR-5 | Configure `SFX` and `Ambient` audio buses and apply profile master/SFX/Ambient linear volumes and mute to the buses at startup and on change; ensure missing buses/assets never crash and headless runs are safe no-ops. Persist display mode in the profile, apply the saved mode on Windows startup, and update the profile when `F11`/`Alt+Enter` toggles display; Android/headless display is a no-op. | must |
| FR-6 | When a card reaches the completed state, mark the card completed, unlock its linked postcard via the card's `postcard_id`, persist immediately, and show a "Postcard saved" note plus a Postcards control on the completion panel. Replaying an already solved card is idempotent. | must |
| FR-7 | On startup, resume the last valid active card/mode from the profile; invalid, missing, or unknown card IDs fall back to Card 1; first launch lands on Card 1. Switching cards updates and saves the last active position. Card boards always start from the card's initial layout; mid-session board edits and simulation ticks are not saved. | must |
| FR-8 | Provide a Postcards scrapbook page listing all 20 postcards in card order. Unlocked entries display a deterministic mini illustration composed at runtime from existing `assets/art/sg/` flower/pulse/tile/source sprites keyed by `art_key`, plus the title and Big Idea from `POSTCARD_*` keys. Locked entries display a muted page silhouette/blank stamp with title and Big Idea hidden. Include a Back control and custom theme styling; make the page reachable from an always-visible main nav button and the completion panel. Do not show percentages or grading. | must |
| FR-9 | Reset progress opens a custom confirmation dialog. Confirming calls profile reset (clears completed cards, unlocked postcards, sandbox state, last active card/mode; keeps all settings), closes overlays, and returns to a fresh Card 1. Cancelling leaves the profile unchanged. | must |
| FR-10 | Resolve focused RM-3 UI debt: all modal overlays move keyboard focus to their first interactive control on open and restore the prior focus on close; StatusRow supports wrapping/height for longer locale text without clipping or overlapping adjacent controls; multiple card load failures are collected and dismissed together; new Settings/Postcards UI is implemented in separate scripts rather than added into `play_scene.gd`. | should |
| FR-11 | Externalize all new player-facing strings in `common/i18n/sg_strings.csv`, regenerate `common/i18n/sg_strings.en.translation`, and follow copy rules (plain language, no "wrong"/"error"/"fail" substrings, no jargon, consistent glossary, sentence case for titles/labels). Update `README.md` and `CHANGELOG.md` to reflect profile/settings/postcards. Leave `conductor/product.md` and `conductor/product-guidelines.md` unchanged. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Profile schema/state parsing and serialization are pure typed GDScript (no scene/UI dependencies), deterministic, and headless-testable. |
| NFR-2 | Persistence is reliable: atomic write with cleanup, corrupt/future file backup, validated field normalization, and deterministic round-trip JSON. |
| NFR-3 | Settings apply live without restart; audio/display operations are safe in headless runs and on unsupported platforms; no audio assets are required for RM-5. |
| NFR-4 | Accessibility: custom storybook-themed controls only, visible focus ring and keyboard reachability, minimum 44×44 logical-pixel targets, state shown by more than color, Reduced Motion honored by new UI motion, Back/Esc always exits overlays safely. |
| NFR-5 | Verification: project coverage gate ≥80% lines / ≥70% branches; new core/schema/state/illustration logic has direct tests and UI integration is covered by headless tests. |
| NFR-6 | Privacy/offline: profile is local only; no network, accounts, telemetry, or secrets; reset keeps settings per FR-9 and confirmation guards the destructive action. |
| NFR-7 | Compatibility/performance: Windows and Android behavior, Android Back handling, all existing card/board features and tests remain green; tests stay within the configured 5s per-test timeout. |
| NFR-8 | All new UI strings are translation keys from `sg_strings.csv`; no hardcoded player-facing text in scripts. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Saving a profile with completed cards, unlocked postcards, last mode/card, and non-default settings then reloading restores every field exactly; JSON has `schema_version: 1`, the required top-level shape, and a reserved `sandbox` object; serialization is deterministic. | FR-1, FR-3 |
| AC-2 | Missing, malformed, non-object, future-version, and out-of-range/invalid-type profile cases each load defaults without crashing; malformed/future originals are backed up to `user://profile.json.bak`; migration and normalization helpers pass unit tests. | FR-2, NFR-2 |
| AC-3 | `ProfileStore` loads/saves through an injectable temporary path, autosaves each mutation, emits change signals, records completion idempotently, and `reset_progress()` clears progress/postcards/sandbox/last position while preserving all settings. | FR-3, FR-9 |
| AC-4 | The Garden Shed opens from gameplay via its button, `Esc`, and simulated Android Back; audio sliders/mute, accessibility toggles, display toggle, reset confirm/cancel, Resume, and Back behave correctly; settings persist across reload and reset confirm returns to Card 1 while cancel is a no-op. | FR-4, FR-5, FR-9 |
| AC-5 | `SFX` and `Ambient` buses exist; profile master/SFX/Ambient values and mute apply to `AudioServer`; display mode persists and is applied on startup on Windows with headless/Android safe no-ops; `F11`/`Alt+Enter` updates the profile. | FR-5, NFR-3 |
| AC-6 | Solving a card marks it complete, unlocks its postcard, saves immediately, and shows the "Postcard saved" note and Postcards control; reloading preserves the unlock; replaying the card does not duplicate data. | FR-6 |
| AC-7 | Launching resumes the last valid card and mode; unknown/removed card ID and first launch fall back to Card 1; switching cards updates the saved card; launching a card always uses its initial board layout. | FR-7 |
| AC-8 | The Postcards page lists all 20 entries in order; each unlocked entry shows its deterministic composed illustration, title, and Big Idea; each locked entry shows a muted silhouette/blank stamp with title and Big Idea hidden; the page is reachable from the always-visible nav button and completion panel; Back returns cleanly. | FR-8 |
| AC-9 | Headless scene tests confirm modal focus enters on open and restores on close, StatusRow multi-locale text wraps without clipping/overlap, multiple card load errors are dismissed together, and Settings/Postcard UI lives in dedicated scripts. | FR-10 |
| AC-10 | `sg_strings.csv` contains all new keys, compiled `sg_strings.en.translation` is regenerated, copy audit finds no banned substrings/jargon, README and CHANGELOG document the new features, and `product.md`/`product-guidelines.md` are unchanged. | FR-11, NFR-8 |
| AC-11 | Full verification passes: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`, plus Windows release and Android debug exports succeed. | NFR-5, NFR-7 |

## Edge Cases

- Profile file absent on first launch, present but empty, malformed JSON, valid JSON but not an object, unsupported future `schema_version`, missing sections, wrong field types, out-of-range audio values, unknown extra keys, duplicate IDs in progress arrays.
- Save write failure (e.g., unwritable temp path) must not crash; in-memory state remains usable and a warning is logged.
- Corrupt/future profile backup: preserve original as `.bak` before rewriting; do not delete unrelated user files.
- Card/postcard IDs removed from the current card set still in profile: ignored for resume and unlock display, preserved or pruned deterministically per schema rules.
- Completion while profile is already complete; solving card then resetting progress then replaying unlocks again.
- Settings changed while playing/paused; Resume returns to the same board/simulation state; closing and reopening during a run restores initial board and last card.
- Back/`Esc` with nested overlays (Garden Shed over Postcards over gameplay, reset confirmation over Garden Shed): closes only the topmost overlay and restores focus.
- Android Back vs Windows `Esc`; display toggle hidden/disabled on Android; headless audio/display no-op.
- Missing audio assets/buses; bus creation idempotent.
- Postcard illustration with unknown/missing art sprite falls back to a neutral locked/placeholder composition without crashing; locked entries must not reveal title or Big Idea.
- Multiple card load errors at startup; load error overlay coexists with other modals; focus restoration after error overlay.
- Empty completed set; all 20 completed; viewport scrolling through 20 postcards at 640×360; 44×44 touch targets; keyboard focus traversal order.

## Dependencies

- **Tracks:** `20261221-signal-garden-board-ui` (RM-3) and `20261222-signal-garden-card-progression` (RM-4) — both complete/merged; RM-6 and RM-7 depend on this track but are not prerequisites.
- **External:** none (offline; no services/credentials).

## Open Questions & Assumptions

- **Assumption:** Profile path is exactly `user://profile.json` per `conductor/tech-stack.md`; tests inject distinct `user://` temp paths and clean them up.
- **Assumption:** Sandbox is out of scope for gameplay in RM-5; the schema reserves an empty `sandbox` object so RM-6 can extend without a migration.
- **Assumption:** No audio assets/cues exist yet; RM-5 creates buses and applies volume/mute settings only, with audio cues arriving in RM-7.
- **Assumption:** Postcard illustrations are composed from existing `assets/art/sg/` sprites now using `art_key`; final bespoke px art/frames are RM-7.
- **Assumption:** Partial card board layouts and mid-simulation ticks are not persisted; resume restores the last active card in its initial layout.
- **Assumption:** Reset progress keeps all settings (audio, accessibility, display), matching the interview decision.
- **Assumption:** Existing `play_scene.gd` / `board_view.gd` large-file lint suppressions stay deferred; only focused F8/F9/multi-error/script-separation debt is addressed.

## References

- `conductor/product.md`
- `conductor/product-guidelines.md` (Pause/Settings, Postcards, accessibility, platform conventions)
- `conductor/tech-stack.md` (profile save schema, audio buses, autoloads, repo layout)
- `conductor/archive/20261221-signal-garden-board-ui/review.md` and `verification/phase-R1.md` (F7/F8/F9 debt)
- `games/signal_garden/data/postcards/` and `games/signal_garden/core/postcard_definition.gd` (RM-4)
- `conductor/roadmap.md` RM-5
