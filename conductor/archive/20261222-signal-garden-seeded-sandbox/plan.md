# Add seeded free-play Sandbox gardens with profile persistence — Implementation Plan

> **Branch:** `feat/20261222-signal-garden-seeded-sandbox`
> **Base:** `main` @ `314e8ba959def2ae550e43c8ca8ff4097446787b`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Sandbox presets and profile sandbox schema

- **Goal:** Four built-in Sandbox presets and the persisted sandbox schema normalize deterministically in pure core and through `ProfileStore`, with pure unit tests and updated profile fixtures.
- **Depends on:** none
- **Covers:** FR-1, FR-5, FR-6, NFR-1, NFR-2, AC-1, AC-5, AC-6
- **Touches:** `games/signal_garden/core/sg_sandbox_presets.gd`, `games/signal_garden/core/sg_sandbox_state.gd`, `games/signal_garden/core/sg_profile_state.gd`, `autoload/profile_store.gd`, `tests/test_sg_sandbox_presets.gd`, `tests/test_sg_sandbox_state.gd`, `tests/test_sg_profile_state.gd`, `tests/test_profile_schema.gd`, `tests/test_profile_store.gd`, `tests/fixtures/profile/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 4f0795f
- **Evidence:** conductor/tracks/20261222-signal-garden-seeded-sandbox/verification/phase-1.md

- [x] **P1.T1: Built-in Sandbox presets module** — covers: FR-1, NFR-1
  - [x] **P1.T1.1: Implement pure typed `SgSandboxPresets` with `blank`, `two_brooks`, `quiet_corner`, and `crossroads` presets, copy keys, and lookup/order/next/previous helpers**
  - [x] **P1.T1.2: Add preset tests validating each preset through `BoardState.create`, 7×7 dimensions, all eight allowed tiles, fixed fixtures, starter tiles, and wrapped order helpers**
- [x] **P1.T2: Sandbox profile state and `ProfileStore` API** — covers: FR-5, FR-6
  - [x] **P1.T2.1: Implement pure `SgSandboxState` encode/decode/default/normalization for seed and tiles, integrate it into `SgProfileState` defaults/normalize (legacy `{}` and invalid data fall back to Blank), and keep profile `schema_version` 1**
  - [x] **P1.T2.2: Add typed `ProfileStore` sandbox accessors/autosave/reset coverage, update existing profile tests and fixtures for the normalized sandbox schema, and verify reset preserves settings**

## Phase 2: Sandbox session logic and playback in `SgPlayController`

- **Goal:** `SgPlayController` runs an isolated Sandbox session with all eight tiles, editing, Undo, Clear, seed switching, tick playback without card semantics, and snapshot export/restore, with controller tests.
- **Depends on:** Phase 1
- **Covers:** FR-2, FR-3, FR-4, FR-8, AC-2, AC-3, AC-4, AC-8
- **Touches:** `games/signal_garden/ui/play_controller.gd`, `tests/test_sg_play_controller.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** dcb79e8
- **Evidence:** conductor/tracks/20261222-signal-garden-seeded-sandbox/verification/phase-2.md

- [x] **P2.T1: Sandbox session, editing, and seed switching in the controller** — covers: FR-2, FR-3, FR-4
  - [x] **P2.T1.1: Add isolated Sandbox board/undo state, preset load and wrapped seed switching, all-eight tile tray support, editing/valve/filter operations, Undo, and Clear that removes all placed tiles while keeping fixtures and blocked cells**
  - [x] **P2.T1.2: Add controller tests for card/Sandbox tab isolation, tile editing, Clear and Undo, seed wrap/fresh layout, empty Clear no-op, and playback locking**
- [x] **P2.T2: Sandbox playback and snapshot round-trip** — covers: FR-8, FR-3
  - [x] **P2.T2.1: Implement Sandbox Grow/Pause/Resume tick playback without validator goals, completion panel, postcard events, or `card_completed`, with a fixed tick cap and gentle Sandbox status keys; expose deterministic sandbox snapshot export/restore**
  - [x] **P2.T2.2: Add controller tests for Sandbox playback ticks/pause/resume/max-ticks, absence of card completion/status semantics, and snapshot export/restore round-trip with invalid-tile normalization**

## Phase 3: Sandbox scene integration, persistence, resume, and copy

- **Goal:** The Sandbox tab is fully playable in `play_scene` with a seed header selector, tray/actions/Clear controls, autosave and resume, reset integration, accessibility/focus behavior, finalized localization, and headless scene tests.
- **Depends on:** Phase 2
- **Covers:** FR-2, FR-4, FR-6, FR-7, FR-8, FR-9, NFR-3, NFR-4, NFR-5, NFR-7, AC-2, AC-4, AC-6, AC-7, AC-8, AC-9
- **Touches:** `games/signal_garden/ui/play_scene.gd`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `tests/test_sg_play_scene.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** fd7bc93
- **Evidence:** conductor/tracks/20261222-signal-garden-seeded-sandbox/verification/phase-3.md

- [x] **P3.T1: Sandbox UI layout, header seed selector, controls, and copy** — covers: FR-2, FR-4, FR-9, NFR-3, NFR-7
  - [x] **P3.T1.1: Replace the Sandbox placeholder with the live board/tray/actions view, add the seed title/description header with Previous/Next seed buttons, hide card-only goal/hint/card navigation/completion UI, and wire Clear/status copy and focus/back flows**
  - [x] **P3.T1.2: Add Sandbox CSV keys and seed copy, regenerate `sg_strings.en.translation`, and extend scene tests for layout, focus chain, 44×44 targets, Esc/Android Back, accessibility toggles, and copy audit**
- [x] **P3.T2: Sandbox autosave, resume, reset, and integration coverage** — covers: FR-6, FR-7, FR-8, NFR-4, NFR-5
  - [x] **P3.T2.1: Connect Sandbox layout mutations and seed switching to `ProfileStore` autosave, restore saved seed/tiles on launch when `last_mode` is `sandbox` without clobbering `last_card_id` or transiently writing `cards`, and reset Sandbox to Blank when Reset Progress confirms while keeping overlays/settings intact**
  - [x] **P3.T2.2: Add headless scene tests for seed switching, edit/clear/undo persistence, exact resume layout and tile state, lack of card completion/postcard unlock during Sandbox playback, Reset Progress behavior, and run the full gate with smoke**

## Phase 4: Documentation sync and final verification

- **Goal:** User-facing docs accurately describe the seeded Sandbox, controls, persistence, and follow-ups; copy audit and full verification pass on the final tree.
- **Depends on:** Phase 3
- **Covers:** FR-9, NFR-5, AC-10
- **Touches:** `README.md`, `CHANGELOG.md`, `conductor/tracks/20261222-signal-garden-seeded-sandbox/verification/phase-4.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 3b53447
- **Evidence:** conductor/tracks/20261222-signal-garden-seeded-sandbox/verification/phase-4.md

- [x] **P4.T1: Documentation and final verification** - covers: FR-9
  - [x] **P4.T1.1: Update `README.md` and `CHANGELOG.md` for four Sandbox seeds, all-eight-tile free play, Clear/Undo/run controls, saved layout/resume, and deferred RM-7/RM-8 follow-ups**
  - [x] **P4.T1.2: Run the copy audit and full verification gate with smoke boot, record the final evidence summary, and leave `conductor/tech-stack.md` sync to the primary doc-sync step**

## Phase R1: Review Fixes

- **Goal:** Resolve review findings F1-F5.
- **Depends on:** Phase 4
- **Covers:** F1, F2, F3, F4, F5
- **Touches:** `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/play_controller.gd`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** b147b02
- **Evidence:** conductor/tracks/20261222-signal-garden-seeded-sandbox/verification/phase-R1.md

- [x] **R1.T1: Resolve Sandbox header overlap, empty Clear playback, status feedback, zero-card resume, and hint guard** - covers: F1, F2, F3, F4, F5
  - [x] **R1.T1.1: Hide ConstraintRow when no constraint applies, stop Sandbox playback on empty Clear, preserve saved last_card_id on zero-card Sandbox launch, and guard hint API in Sandbox**
  - [x] **R1.T1.2: Expose active-tab action results for Sandbox feedback, add focused regression tests for F1-F5, regenerate translation if any copy key is added, and run the full gate with smoke**
