# Integrated Verification — `20261222-signal-garden-mvp-release`

- **Track:** Stabilize the MVP with cross-platform QA, playtest fixes, and the v0.1.0 release
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Base:** `3d9c6d02bad2366154c77b73545fb6d58f80082b` (`main`)
- **Verification head:** `76ff0e49a59e833f74bbbe9cf53ce982cc452821`
- **Final phase checkpoint:** `3089a54` (`chore(release): add v0.1.0 release workflow, metadata, and docs`)
- **Date:** 2026-12-22
- **Result:** PASS

## Checkpoints

| Phase | Checkpoint | Summary |
| --- | --- | --- |
| Phase 1 — Thin MVP shell and profile write optimization | `83e8bc8` | Bench registry, postcard completion hook, skip unchanged profile disk writes |
| Phase 2 — UI icon, error queue, focus, and StatusRow debt | `345148c` | Distinct Garden Shed/Postcards icons, ordered load-error queues, deterministic focus handoff, safe StatusRow layout |
| Phase 3 — F7 UI modularization and lint-debt retirement | `b20c24c` | Cohesive typed UI helper modules; file-line/returns suppressions removed; minimal documented facade suppressions |
| Phase 4 — MVP QA sweep and playtest kit | `fbb72b7` | 20-card/20-postcard/Sandbox/profile/copy/accessibility QA sweep; `docs/PLAYTEST.md` and `docs/RELEASE.md` |
| Phase 5 — v0.1.0 release automation, metadata, and docs | `3089a54` | Tag-only release workflow and contract tests, version `0.1.0`, CHANGELOG/release notes/README, drift fixes |

Phase state commits follow each checkpoint; the final state commit is `76ff0e4` (`conductor(plan): Mark phase 'v0.1.0 release automation, metadata, and docs' as complete`).

## Reuse Decision

Fresh full verification was independently run by the primary on the final Phase 5 tree (`3089a54`, including the primary's `LICENSE-ASSETS` doc-drift correction) and is recorded in `conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-5.md`.

Between checkpoint `3089a54` and verification head `76ff0e4`, only `conductor/tracks/20261222-signal-garden-mvp-release/{plan.md,metadata.json}` changed under `conductor/**`; no non-conductor files changed. The Phase 5 primary verification is therefore reused as the integrated verification for the final code tree.

## Verification Summary

| Check | Result | Evidence |
| --- | --- | --- |
| `gd-tools check --skip-test` | PASS — format and lint clean | `verification/phase-5.md`; `.conductor/evidence/phase-5/primary-gate.log` |
| `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | PASS — 437/437 tests, 92.4% lines (min 80%), 83.1% branches (min 70%) | `verification/phase-5.md`; `.conductor/evidence/phase-5/primary-gate.log` |
| `godot --headless --path . --import` | PASS — exit 0, clean import | `verification/phase-5.md` |
| `godot --headless --path . --quit-after 2` | PASS — exit 0; only forced-quit cleanup messages | `.conductor/evidence/phase-5/p5-smoke.log` |
| Windows release export | PASS — exit 0; `build/windows/PocketWorkshop.exe` 105,324,672 bytes; SHA-256 `EB76F2F77458F4831FB8A8916496F905C3FA62DDB92710F150813C769CA401F7` | `.conductor/evidence/phase-5/p5-windows-export.log` |
| Android debug export | PASS — exit 0; `build/android/PocketWorkshop-debug.apk` 78,695,893 bytes; SHA-256 `A7C196C82048092D0EE26401FAF1A64796A5D85C69021BCED57AA490999001A2` | `.conductor/evidence/phase-5/p5-android-export.log` |
| Release workflow YAML | PASS — valid YAML; tag-only `v*` trigger; top-level `contents: read`; `contents: write` only on `publish`; jobs checks → exports → publish | `verification/phase-5.md`; `.conductor/evidence/phase-5/p5-yaml-validate.log` |
| Packaging spot check | PASS — Windows zip simulation contains exe, README, CHANGELOG, CREDITS, release notes; APK arm64-v8a only, 468 entries, 0 forbidden dev paths, 0 keystore entries | `.conductor/evidence/phase-5/p5-packaging.log` |
| Secrets/signing scan | PASS — no committed keystores or signing material | `tests/test_release_workflow.gd`; `verification/phase-5.md` |

## Requirements / Acceptance Coverage

- **FR-1, FR-2, FR-3 / AC-1, AC-2, AC-3:** verified in Phase 1 (`verification/phase-1.md`).
- **FR-4, FR-6, FR-7 / NFR-2 / AC-4, AC-6, AC-7:** verified in Phase 2 with Windows 640×360 captures under `.conductor/evidence/phase-2/`.
- **FR-5 / NFR-4 / AC-5:** verified in Phase 3; `tests/test_ui_lint_policy.gd` enforces no production UI `max-file-lines`/`max-returns` and only documented facade `max-public-methods` suppressions; coverage exclusions unchanged.
- **FR-8, FR-9 / NFR-2, NFR-6 / AC-8, AC-9, AC-16:** verified in Phase 4 (`verification/phase-4.md`), with 11 Windows QA captures and QA matrix under `.conductor/evidence/phase-4/qa/`.
- **FR-10, FR-11, FR-12 / NFR-1, NFR-3, NFR-5, NFR-6 / AC-10, AC-11, AC-12, AC-15:** verified in Phase 5 (`verification/phase-5.md`); conductor workflow/tech-stack release-flow and pending-manual sync remain for primary doc sync before review.
- **FR-13 / AC-13:** roadmap cleanup and stale run-file removal were completed by the primary during track setup; final archive retirement occurs in the completion commit per Conductor rules.
- **FR-14 / AC-14:** post-merge v0.1.0 tag push and GitHub Release verification will be performed by the primary after explicit user merge approval; not yet performed.

## Manual-Only Pending Checks

The following are explicitly **pending and not performed**; they must remain marked pending in `README.md`, `docs/releases/v0.1.0.md`, `docs/PLAYTEST.md`, and `docs/RELEASE.md`:

1. Human audio listening and feel review of SFX, ambient loop, and pulse hum.
2. Five-tester external 15-minute unaided playtest.
3. Physical Android 10+ arm64 device QA (Windows screenshots and local exports only).
4. Android release signing (debug APK only in v0.1.0).
5. Release-owner approval to push the `v0.1.0` tag and publish the GitHub Release.

## Deferred / Follow-Up

- `ProfileStore._commit_candidate` unchanged-write optimization is now implemented and covered in Phase 1; no longer deferred.
- Primary doc sync before review must update `conductor/workflow.md` and `conductor/tech-stack.md` for the shipped tag-driven release workflow and pending-manual-check policy (deferred from Phase 5 per state-ownership).
- No release tag, release, push, or PR was created during implementation.
