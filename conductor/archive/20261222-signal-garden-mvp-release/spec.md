# Stabilize the MVP with cross-platform QA, playtest fixes, and the v0.1.0 release — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

This track closes out the Pocket Workshop MVP after Signal Garden's playable
foundation (RM-1 through RM-7). It adds the remaining thin-shell contract (a
pure bench registry entry and postcard-completion hook), clears the accumulated
UI, lint, save, documentation, art, and Conductor bookkeeping debt, runs a
focused MVP QA sweep with a committed playtest/release checklist, and prepares
and publishes v0.1.0 through a version-tag GitHub Release with Windows and
Android debug artifacts.

## Problem / Motivation

Signal Garden is playable end to end, but the MVP is not yet releasable. The
product promises a thin shell with a bench registry entry and a
postcard-completion hook, and neither exists in code. Large UI scripts suppress
file-size/return/public-method lint rules, multi-card load errors are shown one
at a time, modal focus/StatusRow layout debt remains, Garden Shed/Postcards
reuse unrelated icons, `ProfileStore` rewrites unchanged profiles, and player
docs cite stale test counts. There is no tag-triggered release workflow, no
v0.1.0 version/notes, and no committed playtest or release checklist. Without
this work, the MVP cannot be handed to testers or released with trustworthy
artifacts and documentation.

## Goals & Success Metrics

- **Goal:** Publish a verified v0.1.0 GitHub Release from `main` containing a
  Windows release zip and an Android debug APK, with all automated gates green
  and human-only checks transparently recorded as pending follow-ups.
- **Metric:** The `v0.1.0` tag workflow succeeds on the merged `main` commit and
  both release artifacts are downloadable from the GitHub Release.
- **Goal:** Deliver the thin MVP shell contract without building the deferred
  workshop room/shelf.
- **Metric:** A pure registry entry resolves Signal Garden, and a
  postcard-completion hook emits once per newly completed card, verified by
  tests and without any new rendered shell screen.
- **Goal:** Clear the selected broad debt without changing player-facing
  behavior or scope.
- **Metric:** `ProfileStore` avoids disk writes for unchanged commits; distinct
  Garden Shed/Postcards icons replace icon reuse; production UI scripts carry
  no `max-file-lines` or `max-returns` file-level lint suppressions; the
  multi-card error queue, modal focus handoff, and StatusRow layout checks are
  covered by tests; README/docstring/test-count drift is gone.
- **Goal:** Make QA and the human-only signoffs explicit and repeatable.
- **Metric:** A committed playtest kit (five testers × 15 minutes) and release
  checklist exist, the automated QA sweep records all 20 cards, postcards,
  Sandbox seeds, profile recovery, and both exports, and release notes state
  the pending human audio listening, external playtest, and physical Android
  device checks.

## Scope

### In Scope

- **Thin shell contract:** a pure typed bench registry entry for Signal Garden
  (bench id, localized title key, main scene path, profile section, package
  identity) and a postcard-completion hook invoked once when a card is newly
  completed. No workshop room, shelf, hub screen, navigation change, or new
  playable bench.
- **Profile debt:** skip the atomic disk write in `ProfileStore._commit_candidate`
  when the serialized profile is unchanged, while explicit `save_profile()`
  still writes and all backup/recovery/signal behavior is preserved.
- **Art/UI debt:** add original 24×24 `px` Garden Shed and Postcards nav icons
  (recipes + rendered PNGs), wire them to the affected buttons, and stop
  reusing `ui_icon_grow`/`ui_icon_cards` for those destinations while keeping
  `ui_icon_cards` for card/constraint use.
- **F7 UI modularization:** extract cohesive helper modules from the large
  production UI scripts (`play_scene.gd`, `play_controller.gd`,
  `board_view.gd`, `garden_shed_page.gd`, `postcards_page.gd`) so file-line
  and return-count lint suppressions are removed from production UI scripts;
  minimal `max-public-methods` suppressions may remain only on intentional
  public API facades and must be documented. Include the multi-card load-error
  queue so every load error can be viewed in order without dropping later
  errors.
- **F8/F9 polish:** verify and fix modal/overlay focus hand-off (Seed Note,
  completion, error/load-error, confirmation, Sandbox overlays) so focus moves
  into an opened overlay and returns to the invoking control or a logical
  default on close/Esc/Back; fix the StatusRow contextual button's right-edge
  and long-locale margins within the 640×360 safe area.
- **MVP QA sweep and objective fixes:** run the configured checks plus a
  cross-platform QA matrix covering all 20 cards, 20 postcards, four Sandbox
  seeds, profile save/recovery, settings/audio wiring, copy/accessibility, and
  Windows/Android exports; fix objective defects found. Do not make speculative
  card difficulty, hint, or progression tuning changes without external
  postcard/playtest data.
- **Playtest and release docs:** committed playtest kit with a 15-minute
  unaided tester script, five tester slots, observation prompts, MVP success
  criteria, and privacy-safe notes; committed release checklist covering
  automated gates, artifact verification, audio listening, external playtest,
  physical Android device check, save compatibility, and rollback guidance.
- **Release automation and v0.1.0 metadata:** add `.github/workflows/release.yml`
  triggered only by `v*` tag pushes (with tag/README-driven version notes) that
  runs checks, builds the Windows release zip and Android debug APK, and
  publishes a GitHub Release with both assets; bump project version to `0.1.0`;
  add final `CHANGELOG.md` v0.1.0 entry, release notes, README player/release
  instructions and accurate test count; update `conductor/workflow.md` and
  `conductor/tech-stack.md` to match the shipped release process.
- **Conductor cleanup:** drop stale completed RM-4 through RM-7 roadmap rows
  with a completion reason, link RM-8 to this track during promotion, and
  remove stale `.conductor/runs` files for already merged tracks locally (never
  deleting an active run).
- **Post-merge release execution:** after PR merge and cleanup, push `v0.1.0`
  on the merged `main` commit, watch the release workflow, verify the GitHub
  Release URL/artifacts, and record pending human-only checks in the release
  notes rather than claiming them performed.

### Out of Scope

- Workshop room, shelf, hub/menu screen, other playable benches, or cross-bench
  progression/currency.
- Speculative balance, difficulty, hint-text, or card-progression tuning.
- Performing the human audio listening/feel sign-off, recruiting/running the
  five external testers, or physical Android device touch QA (these are
  documented pending manual follow-ups).
- Android release signing, Play Store upload, storefront assets, pricing, or
  any distribution beyond the GitHub Release artifacts.
- Online features, accounts, ads, analytics, cloud saves, telemetry, or
  localization beyond externalized English strings.
- Framework/global OpenCode agent-pin repair outside the product repository;
  stale local process state cleanup only applies to completed `.conductor/runs`
  files and the roadmap rows named above.
- Changing `conductor/product.md` or `conductor/product-guidelines.md` without
  explicit approval.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Provide a pure typed bench registry with a Signal Garden entry containing bench id, localized title key, main scene path, profile section, and package identity; the entry resolves without loading scenes or player data and adds no visible shell screen. | must |
| FR-2 | Provide a postcard-completion hook invoked once when a card is newly completed, carrying the bench id, card id, and postcard id, with no duplicate invocation on load, restore, or replay; existing postcard unlock/profile behavior remains unchanged. | must |
| FR-3 | `ProfileStore._commit_candidate` skips writing to disk when the serialized profile equals the last saved content; explicit `save_profile()` still writes, and signals, backup, malformed-profile recovery, and atomic save behavior are preserved. | must |
| FR-4 | Add original 24×24 palette-only, binary-alpha `px` recipes/renders for Garden Shed and Postcards navigation icons and wire them to the Garden Shed and Postcards buttons; remove reuse of `ui_icon_grow`/`ui_icon_cards` for those destinations while keeping `ui_icon_cards` for Cards/constraint use. | must |
| FR-5 | Extract cohesive helper modules from the large production UI scripts so no production UI script retains a file-level `max-file-lines` or `max-returns` gdlint suppression; any remaining `max-public-methods` suppression must be limited to intentional public API facades and documented; public behavior, scenes, theme wiring, and tests remain intact. | must |
| FR-6 | Queue multiple card/postcard load errors so every error can be viewed in order (next/previous or list) instead of being lost or dismissed one at a time; show an unambiguous empty state when there are no errors. | must |
| FR-7 | Modal/overlay focus hand-off is deterministic: opening an overlay moves focus inside it, closing by confirm/cancel/Esc/Android Back returns focus to the invoking control or a logical default, and the StatusRow contextual button stays inside the 640×360 safe area for long localized labels and margins. | must |
| FR-8 | Run an MVP QA sweep covering all 20 cards, 20 postcards, four Sandbox seeds, profile persistence/recovery, settings/audio wiring, copy/accessibility rules, and Windows/Android exports; fix objective defects found and record the matrix without speculative balance changes. | must |
| FR-9 | Add committed playtest and release documentation: a 15-minute unaided tester script with five tester slots and observation prompts, and a release checklist including automated gates, artifact checks, human audio listening, external playtest, physical Android device QA, save compatibility, and rollback guidance. | must |
| FR-10 | Add `.github/workflows/release.yml` triggered by `v*` tags (no PR or non-tag `main` publish) that runs the project checks, builds a Windows release zip and Android debug APK, and creates a GitHub Release with release notes and both assets; permissions are least-privilege and reruns are safe/idempotent. | must |
| FR-11 | Bump project version to `0.1.0`, finalize `CHANGELOG.md` with a v0.1.0 entry, add committed v0.1.0 release notes, update README with current test count, player release/download instructions, and accurate remaining-manual notes, and update `conductor/workflow.md`/`tech-stack.md` for the shipped release process and pending-manual-check policy. | must |
| FR-12 | Correct remaining documentation drift: `tools/audio/synth_audio.py` no longer mentions a non-existent gate toggle, README no longer cites 407 tests or stale "not yet implemented" release items, and `CREDITS.md`/art contracts include the new nav icons when applicable. | must |
| FR-13 | Clean Conductor state during track setup/completion: drop completed RM-4 through RM-7 rows from `conductor/roadmap.md` with a completion reason, link RM-8 to this track, and remove stale `.conductor/runs` JSON files for completed tracks locally without deleting active runs. | should |
| FR-14 | After PR merge and branch cleanup, push `v0.1.0` on the merged `main` commit, verify the release workflow completes, and confirm the public GitHub Release contains the Windows zip, Android debug APK, and notes listing pending human-only checks; on failure, report and recover without force-moving the tag unless the user explicitly approves. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Fully offline product behavior; no new runtime dependencies, accounts, analytics, network calls, secrets, or signing keys committed; release workflow uses the repository `GITHUB_TOKEN` with least-privilege permissions. |
| NFR-2 | Preserve the 640×360 Storybook Garden presentation, 44×44 touch targets, accessible contrast, non-color-only cues, nearest-neighbour palette-only art, Reduced Motion behavior, and existing keyboard/Back/Esc flows. |
| NFR-3 | Keep all existing automated behavior: the complete test suite passes, coverage meets the 80% line / 70% branch gate, format/lint/import/smoke are clean, and Windows + Android export presets keep the same runtime inclusion/exclusion contract. |
| NFR-4 | Extracted UI modules are typed, cohesive, and behavior-preserving; no suppression may hide gameplay-core logic, and coverage exclusions are not expanded to mask extracted logic. |
| NFR-5 | Release workflow is tag-only and idempotent on rerun, uses the same pinned tool/action versions as CI, fails before publishing if checks or exports fail, and produces clearly named Windows zip and Android debug APK artifacts. |
| NFR-6 | Release notes and docs distinguish completed automated verification from pending human-only checks (audio listening/feel, five external testers, physical Android device, release signing); never claim a manual check was performed by an agent. |
| NFR-7 | Existing schema-v1 profiles remain readable and save-compatible; profile writes stay atomic with `.bak` recovery preserved; skipping unchanged writes does not delay or suppress required saves. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Automated tests resolve the Signal Garden bench registry entry, its localized title key, main scene path, profile section, and package identity, and confirm no new game scene/shell screen is added. | FR-1 |
| AC-2 | Automated tests confirm the postcard-completion hook fires exactly once on a newly solved card with the correct bench/card/postcard ids, does not fire on load/restore/replay, and existing postcard unlock/profile persistence still passes. | FR-2 |
| AC-3 | Automated tests prove an unchanged `ProfileStore` commit produces no disk write (byte-identical/mtime-safe), an explicit `save_profile()` still writes, and backup/recovery/signal tests remain green. | FR-3 |
| AC-4 | Both new icon recipes validate with `px`, rendered 24×24 palette-only binary-alpha PNGs exist, Garden Shed/Postcards buttons reference the new icons, old reuse is absent, and art/theme contract tests pass. | FR-4 |
| AC-5 | Production UI scripts no longer contain `# gdlint: disable=` for `max-file-lines` or `max-returns`; any remaining `max-public-methods` suppression is limited to documented facade files; format, lint, full tests, and visual capture smokes pass after extraction. | FR-5 |
| AC-6 | An automated scene/controller test with multiple invalid card/postcard files confirms every error can be inspected in order via the queue controls, no error is dropped, and the empty queue state is clear. | FR-6 |
| AC-7 | Automated focus tests plus Windows visual evidence confirm focus enters every overlay, returns to the invoking control/default on close/Esc/Back, and StatusRow's contextual button remains inside the 640×360 safe area with long locale strings. | FR-7 |
| AC-8 | The QA sweep record lists pass/evidence for all 20 card solutions, 20 postcard unlocks, four Sandbox seeds, profile save/recovery, settings/audio wiring, copy/accessibility audit, and both platform exports; any discovered objective defect is fixed with tests and no speculative tuning is made. | FR-8 |
| AC-9 | `docs/PLAYTEST.md` contains the 15-minute five-tester protocol, observation prompts, success criteria, and privacy-safe notes; the release checklist documents automated gates, artifact checks, manual signoff fields, and rollback guidance. | FR-9 |
| AC-10 | `.github/workflows/release.yml` is valid YAML, triggers only on `v*` tags, runs checks before export/publish, builds Windows zip and Android debug APK artifacts, uses least-privilege `contents: write` only where needed, and has rerun-safe release creation/upload logic. | FR-10 |
| AC-11 | `project.godot` reports version `0.1.0`, `CHANGELOG.md` has a dated `0.1.0` section, release notes exist, README has current test count/release instructions/accurate remaining-manual notes, and `workflow.md`/`tech-stack.md` reflect the shipped release flow and pending-manual policy. | FR-11 |
| AC-12 | `synth_audio.py` stale gate-toggle wording and README stale test count/not-yet-implemented claims are corrected; CREDITS/art contracts include the new nav icons if required, with no remaining stale references found by search. | FR-12 |
| AC-13 | `conductor/roadmap.md` contains no completed RM-4 through RM-7 rows, RM-8 links to this track during execution, stale run JSONs for archived tracks are removed from `.conductor/runs/`, and no active run is deleted. | FR-13 |
| AC-14 | After merge, tag `v0.1.0` is pushed on the merged `main` commit, the release workflow succeeds, and the GitHub Release contains the Windows zip, Android debug APK, and notes documenting pending human-only checks. | FR-14 |
| AC-15 | Full verification command (`gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`), smoke boot, both platform exports, and artifact packaging checks pass with coverage ≥80% lines / ≥70% branches; no secrets/keystores are committed. | NFR-1, NFR-3, NFR-7 |
| AC-16 | Accessibility/visual contract tests confirm palette-only binary-alpha art, 44×44 targets, safe-area layout, nearest-neighbour presentation, and keyboard/Esc/Back flows after UI changes; docs/release notes explicitly mark manual checks as pending rather than performed. | NFR-2, NFR-5, NFR-6 |

## Edge Cases

- Release workflow fails after `v0.1.0` is pushed (runner/tool/close failure):
  report the failure, rerun the workflow or fix via an explicit follow-up; do
  not force-move or delete the tag without user approval.
- Tag/release already exists or reruns upload duplicate assets: release publish
  path must be safe to rerun; stale/mismatched artifacts fail verification.
- `ProfileStore` unchanged data with malformed/partial existing files, or
  explicit reset/save calls: optimization skips only byte-identical no-op
  commits and never skips an explicit save or required recovery write.
- Multiple load errors, empty error queue, errors arriving across tab/scene
  changes, and overlay dismissal via button/Esc/Android Back: queue preserves
  order and focus returns safely.
- Long localized StatusRow labels/constraints and contextual buttons at the
  right edge: layout wraps/trims within the 640×360 safe area.
- UI module extraction risks: circular preloads, autoload order, theme path
  coupling, signal connection order, headless script loading, and export filter
  inclusion of new files; tests and both exports must still pass.
- `px` recipe edits: palette-only tokens, binary alpha, 24×24 dimensions,
  distinct state/icon hashes, and CREDITS/art contract updates.
- Cleaning `.conductor/runs` must only remove completed/merged tracks; never
  remove an active track run or `.conductor` gitignored evidence/media needed
  for the PR.
- Pending human-only checks: release must not imply they passed; if a tester or
  audio/device check is completed before release, update notes with the real
  result.

## Dependencies

- **Tracks:** RM-4 (`20261222-signal-garden-card-progression`), RM-5
  (`20261222-signal-garden-profile-postcards`), RM-6
  (`20261222-signal-garden-seeded-sandbox`), RM-7
  (`20261222-signal-garden-audio-presentation`) — all complete and archived.
- **External:** GitHub Actions with `GITHUB_TOKEN` write access for releases;
  existing Godot 4.8 export templates, Android SDK/JDK toolchain, `gd-tools`
  1.0.0, `px` MCP for icon recipes, and `gh` CLI for tag/release verification.
  No new paid/external services or credentials.

## Open Questions & Assumptions

- **Assumption:** Track id is `20261222-signal-garden-mvp-release`, type
  `chore`, priority `high`, branch
  `chore/20261222-signal-garden-mvp-release`, base `main` @ `3d9c6d0`.
- **Assumption:** v0.1.0 is a normal (non-prerelease) GitHub Release; human
  audio listening, five external testers, and physical Android device QA are
  documented as pending manual follow-ups in release notes/README rather than
  blocking the tag, and `workflow.md` is updated to permit that recorded
  pending state.
- **Assumption:** Release date uses the actual merge/release date; if it differs
  from 2026-12-22, `CHANGELOG.md` and release notes use the real date at release
  time without renumbering requirements.
- **Assumption:** No external playtest data exists for this track, so no
  card/balance tuning changes are made beyond objective defects found by QA.
- **Assumption:** `conductor/product.md` and `conductor/product-guidelines.md`
  remain unchanged; `conductor/workflow.md` and `conductor/tech-stack.md` are
  updated during normal doc sync for the shipped release process.
- **Question:** Whether any external issue/PRD exists to import — answered no
  by the user; product docs and prior reviews are authoritative.

## References

- `conductor/product.md`, `conductor/product-guidelines.md`,
  `conductor/workflow.md`, `conductor/tech-stack.md`, `conductor/roadmap.md`
- `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.github/workflows/ci.yml`
- `conductor/archive/20261222-signal-garden-audio-presentation/review.md`,
  `conductor/archive/20261222-signal-garden-profile-postcards/review.md`,
  `conductor/archive/20261221-signal-garden-board-ui/review.md`
- `autoload/profile_store.gd`, `tools/audio/synth_audio.py`,
  `games/signal_garden/ui/`, `art/recipes/ui/`, `tests/`
