# Stabilize the MVP with cross-platform QA, playtest fixes, and the v0.1.0 release — Implementation Plan

> **Branch:** `chore/20261222-signal-garden-mvp-release`
> **Base:** `main` @ `3d9c6d02bad2366154c77b73545fb6d58f80082b`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Thin MVP shell and profile write optimization

- **Goal:** Add a pure Signal Garden bench registry entry and postcard-completion hook, and stop `ProfileStore` from writing unchanged profiles to disk.
- **Depends on:** none
- **Covers:** FR-1, FR-2, FR-3, NFR-7, AC-1, AC-2, AC-3
- **Touches:** `common/core/bench_registry.gd`, `common/core/postcard_completion_hook.gd`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `autoload/profile_store.gd`, `games/signal_garden/ui/play_controller.gd`, `tests/test_bench_registry.gd`, `tests/test_profile_store.gd`, `tests/test_sg_play_controller.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P1.T1: Add pure Signal Garden bench registry contract** — covers: FR-1
  - [x] **P1.T1.1: Implement typed bench registry entry with id, title key, scene path, profile section, and package identity**
  - [x] **P1.T1.2: Add resolution tests and verify no new shell scene or navigation is added**
- [x] **P1.T2: Add postcard-completion hook wired to newly completed cards** — covers: FR-2
  - [x] **P1.T2.1: Implement pure completion hook contract and invoke once with bench/card/postcard ids on a new solve**
  - [x] **P1.T2.2: Test hook fires once and does not fire on load, restore, replay, or duplicate completion**
- [x] **P1.T3: Skip unchanged profile disk writes while preserving explicit saves** — covers: FR-3
  - [x] **P1.T3.1: Update `_commit_candidate` to skip atomic write when serialized data is unchanged**
  - [x] **P1.T3.2: Add regression tests for no-op commits, explicit `save_profile()`, signals, and backup/recovery behavior**

**Result:** verified
**Checkpoint:** 83e8bc8
**Evidence:** conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-1.md
**Note:** Godot 4.8 auto-generated `.uid` siblings for the three new scripts/tests were committed as reported smallest-necessary deviations; an ignored capture harness under `.conductor/evidence/art-polish/` was touched only to keep local repo-wide lint working and is not part of the commit.

## Phase 2: UI icon, error queue, focus, and StatusRow debt

- **Goal:** Ship distinct Garden Shed/Postcards icons, queue multi-card load errors, make modal focus handoff deterministic, and keep StatusRow controls inside the safe area.
- **Depends on:** Phase 1
- **Covers:** FR-4, FR-6, FR-7, NFR-2, AC-4, AC-6, AC-7
- **Touches:** `art/recipes/ui/ui_icon_garden_shed.px.json`, `art/recipes/ui/ui_icon_postcards.px.json`, `assets/art/ui/ui_icon_garden_shed.png`, `assets/art/ui/ui_icon_postcards.png`, `assets/art/ui/ui_icon_garden_shed.png.import`, `assets/art/ui/ui_icon_postcards.png.import`, `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/play_controller.gd`, `games/signal_garden/ui/garden_shed_page.gd`, `games/signal_garden/ui/postcards_page.gd`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `CREDITS.md`, `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P2.T1: Add distinct 24x24 px Garden Shed and Postcards nav icons** — covers: FR-4
  - [x] **P2.T1.1: Author, validate, and render palette-only binary-alpha icon recipes**
  - [x] **P2.T1.2: Wire the icons to Garden Shed/Postcards buttons, remove destination icon reuse, and update art/theme/CREDITS contracts**
- [x] **P2.T2: Queue multiple card and postcard load errors** — covers: FR-6
  - [x] **P2.T2.1: Add ordered error queue state/controls with next/previous navigation and clear empty state**
  - [x] **P2.T2.2: Add tests showing all errors are inspectable in order and none are dropped across reloads**
- [x] **P2.T3: Fix overlay focus handoff and StatusRow safe margins** — covers: FR-7
  - [x] **P2.T3.1: Move focus into opened overlays and return it to the invoking control or default on close/Esc/Back**
  - [x] **P2.T3.2: Keep StatusRow contextual button inside 640x360 safe area for long locale text and add focus/layout tests**

**Result:** verified
**Checkpoint:** 345148c
**Evidence:** conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-2.md
**Note:** Godot `.import` files for the two new icon PNGs were added within Touches; `tests/test_sg_theme_contract.gd` needed no change. Windows screenshots and scratch generator stayed uncommitted under `.conductor/evidence/phase-2/`.

## Phase 3: F7 UI modularization and lint-debt retirement

- **Goal:** Extract cohesive helper modules from large production UI scripts, remove file-line/return lint suppressions, and preserve behavior and presentation.
- **Depends on:** Phase 2
- **Covers:** FR-5, NFR-4, AC-5, AC-15, AC-16
- **Touches:** `games/signal_garden/ui/**`, `tests/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P3.T1: Extract playback, cue, and overlay helpers from `play_scene.gd`** — covers: FR-5
  - [x] **P3.T1.1: Extract cohesive scene helper modules while preserving public scene API, theme paths, and signal order**
  - [x] **P3.T1.2: Remove `max-file-lines`/`max-returns` suppressions from `play_scene.gd` and rerun targeted scene tests**
- [x] **P3.T2: Extract controller, board, and page helpers and retire remaining file/return suppressions** — covers: FR-5
  - [x] **P3.T2.1: Split responsibilities from `play_controller.gd`, `board_view.gd`, `garden_shed_page.gd`, and `postcards_page.gd`**
  - [x] **P3.T2.2: Add a static lint-policy contract test and document any remaining minimal `max-public-methods` facade suppressions**
- [x] **P3.T3: Lock in behavior-preservation regression coverage for extracted modules** — covers: FR-5
  - [x] **P3.T3.1: Add/update targeted tests and capture Windows visuals to confirm UI, focus, audio wiring, and layout parity**

**Result:** verified
**Checkpoint:** b20c24c
**Evidence:** conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-3.md
**Note:** Extracted typed scene, controller, board, and page helpers under `games/signal_garden/ui/`; no production UI script retains `max-file-lines`/`max-returns`, and only documented facades (`board_view.gd`, `play_controller.gd`, `postcards_page.gd`) retain `max-public-methods` (enforced by `tests/test_ui_lint_policy.gd`). `gd-tools.toml` exclusions were not expanded; coverage 92.4% lines / 83.1% branches. Windows captures and scratch harness stayed uncommitted under `.conductor/evidence/phase-3/f7/` and temp.

## Phase 4: MVP QA sweep and playtest kit

- **Goal:** Complete the automated MVP QA matrix across content/profile/settings/exports, fix objective defects, and commit the playtest and release checklists.
- **Depends on:** Phase 3
- **Covers:** FR-8, FR-9, NFR-2, NFR-6, AC-8, AC-9, AC-16
- **Touches:** `docs/PLAYTEST.md`, `docs/RELEASE.md`, `games/signal_garden/**`, `common/**`, `autoload/**`, `tests/**`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P4.T1: Complete MVP QA sweep and objective defect fixes** — covers: FR-8
  - [x] **P4.T1.1: Automate QA checks for all 20 card solutions, postcard unlocks, four Sandbox seeds, profile recovery, copy/accessibility, and export contract**
  - [x] **P4.T1.2: Run Windows/Android QA captures and record the matrix; fix objective bugs only without speculative balance tuning**
- [x] **P4.T2: Add committed playtest kit and release checklist** — covers: FR-9
  - [x] **P4.T2.1: Write `docs/PLAYTEST.md` with the 15-minute five-tester protocol, prompts, success criteria, and privacy-safe notes**
  - [x] **P4.T2.2: Write `docs/RELEASE.md` with automated gates, artifact checks, pending manual signoffs, save compatibility, and rollback guidance**

**Result:** verified
**Checkpoint:** fbb72b7
**Evidence:** conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-4.md
**Note:** Added `tests/test_mvp_qa_sweep.gd` (3 end-to-end QA tests) and committed `docs/PLAYTEST.md`/`docs/RELEASE.md`. No product defects were found and no speculative tuning was made; pending human-only checks remain clearly marked as not performed. Windows/Android export artifacts and QA captures stayed uncommitted under `.conductor/evidence/phase-4/qa/` and `build/`.

## Phase 5: v0.1.0 release automation, metadata, and docs

- **Goal:** Add the tag-triggered release workflow, finalize v0.1.0 metadata/release notes, and correct remaining documentation drift, with local platform exports verified.
- **Depends on:** Phase 4
- **Covers:** FR-10, FR-11, FR-12, NFR-1, NFR-3, NFR-5, NFR-6, AC-10, AC-11, AC-12, AC-15
- **Touches:** `.github/workflows/release.yml`, `project.godot`, `CHANGELOG.md`, `README.md`, `CREDITS.md`, `docs/releases/v0.1.0.md`, `conductor/workflow.md`, `conductor/tech-stack.md`, `tools/audio/synth_audio.py`, `tests/test_release_workflow.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2 && godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk`
- **Status:** verified

- [x] **P5.T1: Add tag-only v0.1.0 GitHub release workflow** — covers: FR-10
  - [x] **P5.T1.1: Create `.github/workflows/release.yml` with `v*` tag trigger, checks, Windows zip, Android debug APK, least-privilege publish, and rerun-safe asset upload**
  - [x] **P5.T1.2: Add workflow contract tests for trigger, permissions, job dependencies, artifact names, and release notes/version wiring**
- [x] **P5.T2: Finalize v0.1.0 version metadata and release documentation** — covers: FR-11
  - [x] **P5.T2.1: Set project version `0.1.0`, add dated CHANGELOG section, and commit `docs/releases/v0.1.0.md` with pending manual checks noted**
  - [x] **P5.T2.2: Update README player/release/test-count/remaining-manual content and update `conductor/workflow.md`/`tech-stack.md` release flow**
- [x] **P5.T3: Correct remaining documentation drift** — covers: FR-12
  - [x] **P5.T3.1: Fix stale gate-toggle wording in `tools/audio/synth_audio.py`, stale README claims, and CREDITS/art references for the new icons**

**Result:** verified
**Checkpoint:** 3089a54
**Evidence:** conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-5.md
**Note:** Added `.github/workflows/release.yml`, `tests/test_release_workflow.gd` (7 contracts), version `0.1.0`, dated CHANGELOG, release notes, README release/manual checks, and doc-drift fixes. Primary corrected stale `LICENSE-ASSETS` wording and re-ran the exact gate (437/437 tests, 92.4% lines / 83.1% branches). `conductor/workflow.md` and `conductor/tech-stack.md` sync is intentionally deferred to primary doc sync per state-ownership; Windows/Android export artifacts and logs remain ignored under `.conductor/evidence/phase-5/` and `build/`.

## Phase R1: Review Fixes

- **Goal:** Resolve review findings F1–F4 (release workflow tag/version parity and license files in Windows zip, single-error queue consistency, README smoke wording). F5 (`conductor/workflow.md` YAML manual-exception list) is applied by the primary in post-review doc sync per state-ownership.
- **Depends on:** Phase 5
- **Covers:** F1, F2, F3, F4 (F5 handled in primary post-review doc sync)
- **Touches:** `.github/workflows/release.yml`, `docs/RELEASE.md`, `docs/releases/v0.1.0.md`, `tests/test_release_workflow.gd`, `games/signal_garden/ui/postcards_page.gd`, `tests/test_sg_postcards_page.gd`, `README.md`, `conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-R1.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **R1.T1: Harden release workflow and archive packaging** — covers: F1, F2
  - [x] **R1.T1.1: Enforce tag-to-`project.godot` version parity in the release workflow and include `LICENSE`, `LICENSE-ASSETS`, and `assets/fonts/OFL.txt` in the Windows release zip; update release docs/notes and workflow contract tests**
- [x] **R1.T2: Align single-error queue controls and README smoke wording** — covers: F3, F4
  - [x] **R1.T2.1: Hide Postcards error Previous/Next for a single issue to match Play Scene, add a single-error test, and qualify the README headless smoke wording with forced-quit cleanup messages**

**Result:** verified
**Checkpoint:** 7254c57
**Evidence:** conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-R1.md
**Note:** F1–F4 resolved and independently verified (438/438 tests, 92.4% lines / 83.1% branches, YAML valid, guard clean). F5 and the 437→438 test-count refresh remain for primary post-review doc sync.

<!--
The primary appends after acceptance:
**Result:** verified
**Checkpoint:** <short-sha>
**Evidence:** conductor/tracks/<track-id>/verification/phase-<n>.md
-->

## Track-level primary obligations

These obligations are owned by the primary agent and are not delegated to phase
subagents:

- **Conductor cleanup (FR-13, AC-13):** during track setup/completion, drop
  shipped RM-4 through RM-7 rows from `conductor/roadmap.md`, link RM-8 to this
  track, and remove stale `.conductor/runs` files for completed tracks locally
  without deleting active runs.
- **Post-merge v0.1.0 publication (FR-14, AC-14):** after the PR is merged and
  the branch is cleaned up, push `v0.1.0` on the merged `main` commit, watch the
  release workflow, verify the GitHub Release contains the Windows zip and
  Android debug APK with pending manual checks noted, and report the release
  URL. On failure, report and recover without force-moving the tag unless the
  user explicitly approves.
