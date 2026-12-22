# Review: Stabilize the MVP with cross-platform QA, playtest fixes, and the v0.1.0 release

- **Track:** `20261222-signal-garden-mvp-release`
- **Type:** `chore`
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Range:** `3d9c6d02bad2366154c77b73545fb6d58f80082b..974cda283c205ca0076d6552948ada837fbe4697`
- **Date:** `2026-12-22T18:15:00+11:00`
- **Verdict:** `PASS WITH FINDINGS`

## Summary

Round 1 review is ready to proceed: no Critical, High, or Medium issues were found. All requirements are implemented and verified except FR-14/AC-14, which are intentionally pending post-merge v0.1.0 publication. Five Low findings cover release-tag/version parity enforcement, license files in the Windows release zip, single-error queue button consistency between screens, a smoke-log wording nit in README, and the workflow YAML manual-exception list. They are objective and in scope for a Review Fixes phase.

## Verification

Freshness reuse applied: `verification/integrated.md` was committed at `3850cb4`, and non-conductor diff `3850cb4..HEAD` is empty (doc-sync `974cda2` touched only `conductor/tech-stack.md` and `conductor/workflow.md`). Reused results below were inspected from Phase 5 logs under `.conductor/evidence/phase-5/`.

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| lint / format | `gd-tools check --skip-test` | pass — 52 files, format and lint clean | `verification/phase-5.md`, `verification/integrated.md` |
| test + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass — 437/437 tests; 92.4% lines / 83.1% branches | `.conductor/evidence/phase-5/primary-gate.log` |
| import | `godot --headless --path . --import` | pass — exit 0 | `verification/phase-5.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass — exit 0; only forced-quit cleanup messages | `.conductor/evidence/phase-5/p5-smoke.log` |
| Windows export | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass — 105,324,672 bytes, SHA-256 `EB76F2F7...A401F7` | `.conductor/evidence/phase-5/p5-packaging.log` |
| Android export | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass — 78,695,893 bytes, SHA-256 `A7C196C8...001A2`; arm64-v8a only, 0 forbidden paths, 0 keystores | `.conductor/evidence/phase-5/p5-packaging.log` |
| release workflow YAML | PyYAML validation | pass — valid `v*` tag-only workflow; least-privilege publish | `.conductor/evidence/phase-5/p5-yaml-validate.log` |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1 | `tests/test_bench_registry.gd` | covered |
| FR-2 | P1.T2 | `tests/test_sg_play_controller.gd` | covered |
| FR-3 | P1.T3 | `tests/test_profile_store.gd` | covered |
| FR-4 | P2.T1 | `tests/test_sg_art_contract.gd`, `tests/test_sg_play_scene.gd` | covered (F3 minor queue consistency separate) |
| FR-5 | P3.T1–T2 | `tests/test_ui_lint_policy.gd`, full suite | covered |
| FR-6 | P2.T2 | `tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`, `tests/test_sg_postcards_page.gd` | covered (F3) |
| FR-7 | P2.T3 | `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, `.conductor/evidence/phase-2/` screenshots | covered |
| FR-8 | P4.T1 | `tests/test_mvp_qa_sweep.gd`, `verification/phase-4.md` QA matrix | covered |
| FR-9 | P4.T2 | `docs/PLAYTEST.md`, `docs/RELEASE.md` | covered |
| FR-10 | P5.T1 | `.github/workflows/release.yml`, `tests/test_release_workflow.gd` | covered (F1, F2) |
| FR-11 | P5.T2 | `project.godot`, `CHANGELOG.md`, `README.md`, `docs/releases/v0.1.0.md`, `conductor/{workflow,tech-stack}.md` | covered (F4, F5) |
| FR-12 | P5.T3 | `tools/audio/synth_audio.py`, `LICENSE-ASSETS`, `CREDITS.md`, `README.md` | covered |
| FR-13 | Primary setup + completion | `conductor/roadmap.md`, `.conductor/runs/` | covered |
| FR-14 | Post-merge primary | `verification/integrated.md` pending-manual notes | pending by design |
| NFR-1..NFR-5, NFR-7 | Phases 1–5 | `verification/integrated.md`, logs, tests | covered |
| NFR-6 | Phases 4–5 + doc sync | README, CHANGELOG, docs/releases, docs/RELEASE.md, PLAYTEST.md | covered |
| AC-1..AC-13, AC-15..AC-16 | Phases 1–5 / primary | `verification/phase-{1..5}.md`, `integrated.md` | covered |
| AC-14 | Post-merge primary | — | pending by design |

## Findings

### Critical

- none

### High

- none

### Medium

- none

### Low

- **F1 — Release workflow does not enforce tag-to-version parity**
  - **File:** `.github/workflows/release.yml:53-56` (also `:122-125`)
  - **What:** The workflow validates `docs/releases/${GITHUB_REF_NAME}.md` but never checks that `project.godot` `config/version` equals `${GITHUB_REF_NAME#v}`.
  - **Why:** A future tag such as `v0.1.1` with release notes but without a version bump would publish mismatched embedded metadata.
  - **Fix:** Add a checks and/or publish step parsing `config/version` from `project.godot` and failing unless it equals `${GITHUB_REF_NAME#v}`; cover it in `tests/test_release_workflow.gd`.
  - **Requirement:** FR-10, FR-11, NFR-5
  - **Test gap:** Workflow contract test does not assert release-time tag/version parity enforcement.

- **F2 — Windows release zip omits standalone license texts**
  - **File:** `.github/workflows/release.yml:157-158`
  - **What:** Windows zip staging includes `README.md`, `CHANGELOG.md`, `CREDITS.md`, `RELEASE_NOTES.md` but omits `LICENSE`, `LICENSE-ASSETS`, and `assets/fonts/OFL.txt`.
  - **Why:** The archive distributes MIT code, CC BY 4.0 original assets, and SIL OFL Pixelify Sans font; bundling the license texts improves redistribution hygiene alongside `CREDITS.md`.
  - **Fix:** Copy `LICENSE`, `LICENSE-ASSETS`, and `assets/fonts/OFL.txt` into `$stage`; update zip file lists in `docs/RELEASE.md`, `docs/releases/v0.1.0.md`, and workflow contract tests.
  - **Requirement:** FR-10, NFR-1
  - **Test gap:** Contract test checks only README/CHANGELOG/CREDITS/RELEASE_NOTES.

- **F3 — Single-error queue controls differ between Postcards and Play Scene**
  - **File:** `games/signal_garden/ui/postcards_page.gd:326-332` vs `games/signal_garden/ui/play_scene_refresh.gd:554-558`
  - **What:** With one error, `SgPostcardsPage` leaves Previous/Next visible and disabled; `SgPlayScene` hides them.
  - **Why:** Minor UX inconsistency between screens in the new ordered error queue.
  - **Fix:** Align `SgPostcardsPage._refresh_error_queue()` to hide Previous/Next when `count <= 1` (same as Play Scene); add a `count == 1` test in `tests/test_sg_postcards_page.gd`.
  - **Requirement:** FR-6
  - **Test gap:** Postcards page tests cover `count == 2` and `count == 0`, not `count == 1`.

- **F4 — README smoke claim omits forced-quit cleanup messages**
  - **File:** `README.md:460-461`
  - **What:** Says headless smoke exits 0 with no script/import/layout warnings, without noting the forced-quit cleanup messages present in the Phase 5 log.
  - **Why:** `docs/releases/v0.1.0.md` and `docs/RELEASE.md` accurately qualify those messages; README reads cleaner than the actual log.
  - **Fix:** Add a parenthetical noting only Godot's forced-quit cleanup messages appear.
  - **Requirement:** FR-11, FR-12
  - **Test gap:** None (prose accuracy).

- **F5 — Workflow YAML manual-exception list lags release policy prose**
  - **File:** `conductor/workflow.md:48`
  - **What:** YAML `verification.manual_exceptions` lists only audio listening and physical Android device check, whereas the prose/release docs enumerate all five pending human checks.
  - **Why:** Keeps automated review reporting aligned with the human-only policy.
  - **Fix:** Add external five-tester playtest, Android release signing, and release-owner tag approval to `verification.manual_exceptions`.
  - **Requirement:** FR-11, NFR-6
  - **Test gap:** None (workflow config consistency).

## Overrides

- none

## Plan compliance

All 5 phases are marked `verified` with checkpoints `83e8bc8`, `345148c`, `b20c24c`, `fbb72b7`, `3089a54`, evidence files, and 40/40 task checkboxes `[x]` matching metadata. Reported deviations are documented. Roadmap retired RM-4..RM-7 and linked RM-8; stale runs were removed. `metadata.doc_sync` remains pending until post-review sync. No planned work was silently dropped. Phase R1 is added for F1–F5.

## Out of scope

- `play_controller_load.gd:150-154` resets `_active_load_error_index = -1` unconditionally while only assigning `_active_load_error` when errors exist; not a live bug because `_load_cards` only runs in `_init` and no reload path exists. No action required unless card reloading is added later.

## Debt

- No Critical/High/Medium debt. Pending human-only checks remain: human audio listening/feel, five-tester external playtest, physical Android 10+ arm64 device QA, Android release signing, release-owner approval to tag/publish.

## Doc sync

`pending` — post-review sync will update the release docs and workflow config touched by Phase R1.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 0 | 5 | 0 |
