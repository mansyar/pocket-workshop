# Add versioned profile save, resume, settings, and Postcards collection — Implementation Plan

> **Branch:** `feat/20261222-signal-garden-profile-postcards`
> **Base:** `main` @ `6ef9d5b9ea17c3b139930350b7e7f409d0332632`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Versioned profile schema, Signal Garden state, and runtime ProfileStore

- **Goal:** A pure, schema-versioned profile model plus a headless-safe `ProfileStore` autoload that reliably persists and restores shell settings and Signal Garden progress, with atomic writes, corrupt/future recovery, and reset semantics.
- **Depends on:** none
- **Covers:** FR-1, FR-2, FR-3, NFR-1, NFR-2, NFR-6, AC-1, AC-2, AC-3
- **Touches:** `common/core/profile_schema.gd`, `games/signal_garden/core/sg_profile_state.gd`, `autoload/profile_store.gd`, `project.godot`, `tests/test_profile_schema.gd`, `tests/test_sg_profile_state.gd`, `tests/test_profile_store.gd`, `tests/fixtures/profile/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 9a8c075
- **Evidence:** conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-1.md

- [x] **P1.T1: Profile schema and Signal Garden state model** — covers: FR-1, FR-2
  - [x] **P1.T1.1: Implement pure `ProfileSchema` v1 defaults, normalization, migration, parse, and deterministic JSON serialization**
  - [x] **P1.T1.2: Implement pure `SgProfileState` validation for completed cards, unlocked postcards, last mode/card, and reserved `sandbox` object, with unit tests and fixtures**
- [x] **P1.T2: Runtime `ProfileStore` autoload** — covers: FR-3
  - [x] **P1.T2.1: Implement load/atomic save/backup/recovery with injectable `user://` path, typed accessors, change signals, and autosave**
  - [x] **P1.T2.2: Implement `record_card_complete`, `set_last_active`, and `reset_progress` (keeps settings), with round-trip, corrupt/future, idempotency, and reset tests**

## Phase 2: Garden Shed settings page, audio buses, and display integration

- **Goal:** A custom-themed Garden Shed page component and supporting audio/display services that apply and persist all settings immediately, ready to be mounted into gameplay.
- **Depends on:** Phase 1
- **Covers:** FR-4, FR-5, NFR-3, NFR-4, AC-5
- **Touches:** `default_bus_layout.tres`, `autoload/audio_director.gd`, `autoload/display_adapter.gd`, `games/signal_garden/ui/garden_shed_page.gd`, `project.godot`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `tests/test_audio_director.gd`, `tests/test_display_shortcuts.gd`, `tests/test_garden_shed_page.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** d7a88c3
- **Evidence:** conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-2.md

- [x] **P2.T1: Audio buses and display persistence** — covers: FR-5
  - [x] **P2.T1.1: Create `SFX`/`Ambient` buses and `AudioDirector` autoload applying profile master/SFX/Ambient volume and mute safely**
  - [x] **P2.T1.2: Persist display mode through `DisplayAdapter` (startup apply and `F11`/`Alt+Enter` toggle writes profile), with headless/Android no-op tests**
- [x] **P2.T2: Garden Shed page component** — covers: FR-4, FR-5
  - [x] **P2.T2.1: Build custom storybook-themed page with audio sliders/mute, accessibility toggles, Windows display toggle, reset confirmation dialog, Resume/Back, focus traversal, and 44×44 targets**
  - [x] **P2.T2.2: Wire page changes to `ProfileStore`/services, define resume/back/reset signals, add copy keys, regenerate translation, and add headless tests**

## Phase 3: Gameplay integration, Postcards scrapbook, and focused UI debt

- **Goal:** The playable scene opens/resumes from the profile, records completion and unlocks postcards, exposes the Garden Shed from every screen, renders the 20-entry Postcards scrapbook with composed sprite illustrations, handles reset/back flows, and resolves F8/F9/multi-error debt.
- **Depends on:** Phase 2
- **Covers:** FR-6, FR-7, FR-8, FR-9, FR-10, NFR-4, NFR-7, AC-4, AC-6, AC-7, AC-8, AC-9
- **Touches:** `games/signal_garden/ui/play_controller.gd`, `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/garden_shed_page.gd`, `games/signal_garden/ui/postcards_page.gd`, `games/signal_garden/ui/postcard_illustration.gd`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`, `tests/test_sg_postcards_page.gd`, `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_art_contract.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 019d018
- **Evidence:** conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-3.md

- [x] **P3.T1: Resume, completion unlock, and reset integration** - covers: FR-6, FR-7, FR-9
  - [x] **P3.T1.1: Resume last valid card/mode on startup with fallback to Card 1; persist last active card on navigation; start boards from initial layout**
  - [x] **P3.T1.2: On card completion mark complete, unlock linked postcard, persist immediately, show "Postcard saved" note and Postcards link; wire Garden Shed open from button/`Esc`/Android Back and reset confirmation flow**
- [x] **P3.T2: Postcards scrapbook and composed illustrations** - covers: FR-8
  - [x] **P3.T2.1: Implement deterministic `postcard_illustration.gd` compositions keyed by `art_key` from existing `assets/art/sg/` sprites with safe fallback**
  - [x] **P3.T2.2: Implement `postcards_page.gd` listing all 20 postcards in order with unlocked/locked states, nav button and completion entry, Back handling, and tests**
- [x] **P3.T3: Focused UI debt and regression coverage** - covers: FR-10
  - [x] **P3.T3.1: Implement modal focus enter/restore, StatusRow multi-locale wrapping, and combined dismissal of multiple card load errors without expanding `play_scene.gd`**
  - [x] **P3.T3.2: Add/extend headless scene and controller tests for all RM-5 flows; audit strings and copy rules; run full gate with smoke**

## Phase 4: Documentation sync and final verification

- **Goal:** User-facing docs describe profile, Garden Shed, Postcards, and follow-ups; copy audit and full verification pass on the final tree.
- **Depends on:** Phase 3
- **Covers:** FR-11, NFR-8, AC-10
- **Touches:** `README.md`, `CHANGELOG.md`, `conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-4.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 7fbfc0b
- **Evidence:** conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-4.md

- [x] **P4.T1: Documentation and final verification** - covers: FR-11
  - [x] **P4.T1.1: Update `README.md` and `CHANGELOG.md` for versioned profile/save, Garden Shed settings, Postcards collection, and deferred RM-6/RM-7 follow-ups**
  - [x] **P4.T1.2: Run copy audit and full verification gate with smoke boot; record final evidence summary (leave `conductor/tech-stack.md` sync to primary doc-sync)**

## Phase R1: Review Fixes

- **Goal:** Resolve review findings F1, F2, F3, F4, F5, and F6 (defer F7 icon art to RM-7).
- **Depends on:** Phase 4
- **Covers:** F1, F2, F3, F4, F5, F6
- **Touches:** `games/signal_garden/ui/play_scene.gd`, `tests/test_sg_play_scene.gd`, `conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-R1.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** c7a3a0e
- **Evidence:** conductor/tracks/20261222-signal-garden-profile-postcards/verification/phase-R1.md

- [x] **R1.T1: Apply ProfileStore accessibility settings live and on startup, restore last card before Sandbox resume, and allow Esc/Back to open the Garden Shed from the unrecoverable error overlay** - covers: F1, F2, F3
  - [x] **R1.T1.1: Connect/resolve ProfileStore accessibility settings into `SgPlayController`/`SgBoardView` with live refresh and startup restore**
  - [x] **R1.T1.2: Restore saved card before Sandbox resume, open Garden Shed on Esc/Back from disabled error overlay, and add regression tests**
- [x] **R1.T2: Align test shortcut helper with runtime Esc precedence, fix Sandbox reset focus restoration, remove unused `_loaded_card_paths`, and cover with tests** - covers: F4, F5, F6
  - [x] **R1.T2.1: Move Esc handling above error overlay guard in test helper; add Esc-while-error test**
  - [x] **R1.T2.2: Ensure reset from Sandbox focuses visible Cards control, remove `_loaded_card_paths`, add Sandbox reset focus test, and run full gate with smoke**
