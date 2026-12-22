## Summary

Stabilizes the Pocket Workshop MVP and prepares the v0.1.0 release. Adds the thin-shell bench registry and postcard-completion hook, skips unchanged profile disk writes, adds distinct Garden Shed/Postcards icons, ordered load-error queues, deterministic overlay focus, and safe StatusRow layout, extracts the large UI scripts into typed helpers with lint suppressions retired, adds an automated MVP QA sweep plus playtest/release checklists, and ships the tag-only release workflow with v0.1.0 metadata and docs.

Human-only checks (audio listening/feel, external five-tester playtest, physical Android device QA, Android release signing, release-owner tag approval) remain pending and are explicitly documented as not performed. The v0.1.0 tag and GitHub Release are published only after this PR is merged with explicit approval.

## Track

- **ID:** `20261222-signal-garden-mvp-release`
- **Type:** `chore`
- **Spec:** [`conductor/archive/20261222-signal-garden-mvp-release/spec.md`](conductor/archive/20261222-signal-garden-mvp-release/spec.md)
- **Plan:** [`conductor/archive/20261222-signal-garden-mvp-release/plan.md`](conductor/archive/20261222-signal-garden-mvp-release/plan.md)
- **Review:** [`conductor/archive/20261222-signal-garden-mvp-release/review.md`](conductor/archive/20261222-signal-garden-mvp-release/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Thin MVP shell and profile write optimization | Bench registry, postcard completion hook, skip unchanged profile disk writes | verified | `83e8bc8` | Pure typed registry entry (`Signal Garden`, main scene, profile section, package identity); hook fires once on newly completed cards; unchanged profile commits no longer write disk while explicit `save_profile()` still writes |
| 2: UI icon, error queue, focus, and StatusRow debt | Distinct nav icons, ordered load-error queues, focus handoff, StatusRow safe area | verified | `345148c` | New 24x24 palette-only `px` Garden Shed/Postcards icons; multi-error queue prev/next/dismiss plus empty state; deterministic overlay focus return; long-locale StatusRow keeps action inside 640x360 |
| 3: F7 UI modularization and lint-debt retirement | Extract typed UI helpers and retire file-line/return suppressions | verified | `b20c24c` | Scene/controller/board/page helpers extracted under `games/signal_garden/ui/`; only minimal documented `max-public-methods` facades remain; coverage exclusions unchanged; coverage 92.4% lines / 83.1% branches |
| 4: MVP QA sweep and playtest kit | Automated QA sweep and committed playtest/release checklists | verified | `fbb72b7` | QA sweep covers all 20 card solutions, 20 postcard unlocks, four Sandbox seeds, profile recovery, copy/accessibility, and export contract; `docs/PLAYTEST.md` and `docs/RELEASE.md`; 11 Windows 640x360 captures; no objective defects or speculative tuning |
| 5: v0.1.0 release automation, metadata, and docs | Tag-only release workflow, v0.1.0 metadata/docs, doc-drift fixes | verified | `3089a54` | `.github/workflows/release.yml` with checks-first Windows zip and Android debug APK and least-privilege rerun-safe publish; version `0.1.0`, CHANGELOG, release notes, README refresh, LICENSE-ASSETS/docstring drift fixes |
| R1: Review Fixes | Resolve Round 1 review findings F1-F4 | verified | `7254c57` | Release tag-to-version parity check; LICENSE, LICENSE-ASSETS, OFL.txt in Windows zip; Postcards single-error queue parity; README smoke wording; 438 tests |

## Requirements

- [x] `FR-1` — Pure typed bench registry entry for Signal Garden; no visible shell/hub/navigation change (test: `tests/test_bench_registry.gd`)
- [x] `FR-2` — Postcard-completion hook fires once per newly completed card with bench/card/postcard IDs; no duplicate on load/restore/replay (test: `tests/test_sg_play_controller.gd`)
- [x] `FR-3` — `ProfileStore._commit_candidate` skips disk writes when serialized profile is unchanged; explicit save, signals, atomic write, backup/recovery preserved (test: `tests/test_profile_store.gd`)
- [x] `FR-4` — Original 24x24 palette-only binary-alpha `px` Garden Shed/Postcards icons rendered and wired; old destination reuse removed (tests: `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-5` — Typed UI helper modules extracted; production UI `max-file-lines`/`max-returns` suppressions removed; only documented facade suppressions remain (test: `tests/test_ui_lint_policy.gd`)
- [x] `FR-6` — Multiple card/postcard load errors queued and inspectable in order with empty state; single-error navigation aligned (tests: `tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`, `tests/test_sg_postcards_page.gd`)
- [x] `FR-7` — Deterministic overlay focus handoff/return on open/close/Esc/Back; StatusRow contextual button inside 640x360 safe area for long locale text (tests: `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`)
- [x] `FR-8` — MVP QA sweep covers 20 cards, 20 postcards, four Sandbox seeds, profile persistence/recovery, settings/audio wiring, copy/accessibility, and exports; objective defects fixed; no speculative balance changes (test: `tests/test_mvp_qa_sweep.gd`; QA matrix in `verification/phase-4.md`)
- [x] `FR-9` — `docs/PLAYTEST.md` 15-minute five-tester protocol/prompts/criteria/privacy notes and `docs/RELEASE.md` checklist with automated gates, artifact checks, manual signoff fields, save compatibility, rollback
- [x] `FR-10` — Tag-only `v*` release workflow runs checks first, builds Windows release zip (exe + README, CHANGELOG, CREDITS, LICENSE, LICENSE-ASSETS, OFL.txt, release notes) and Android debug APK, publishes with least-privilege `GITHUB_TOKEN` and rerun-safe upload (test: `tests/test_release_workflow.gd`)
- [x] `FR-11` — Version `0.1.0`, dated CHANGELOG section, `docs/releases/v0.1.0.md`, README release/player/test-count/manual-check refresh, and `conductor/workflow.md`/`tech-stack.md` release-flow sync
- [x] `FR-12` — Stale gate-toggle docstring, README claims, LICENSE-ASSETS wording, and icon/art references corrected
- [x] `FR-13` — Completed RM-4..RM-7 roadmap rows retired, RM-8 linked to this track, stale completed-track run files removed locally, RM-8 row retired in completion commit
- [ ] `FR-14` — Post-merge v0.1.0 tag publication and GitHub Release artifact verification: pending merge and explicit release-owner approval
- [x] `NFR-1` — Offline, no new runtime dependencies/secrets, least-privilege `GITHUB_TOKEN`, no keystores committed
- [x] `NFR-2` — 640x360 Storybook Garden, 44x44 targets, contrast, non-color cues, palette-only nearest-neighbour art, Reduced Motion, keyboard/Back/Esc flows preserved
- [x] `NFR-3` — Tests/coverage/format/lint/import/smoke/exports/packaging contract preserved (438 tests, 92.4% lines / 83.1% branches)
- [x] `NFR-4` — Extracted UI modules typed and cohesive; coverage exclusions not expanded
- [x] `NFR-5` — Tag-only rerun-safe release workflow with pinned actions and clearly named artifacts
- [x] `NFR-6` — Release notes and docs distinguish completed automated verification from pending human-only checks; never claim manual checks performed
- [x] `NFR-7` — Schema-v1 profile compatibility, atomic writes and `.bak` recovery preserved while skipping unchanged writes
- [x] `AC-1` — Registry resolves entry; no new shell scene
- [x] `AC-2` — Completion hook fires once and not on load/restore/replay; unlock persistence passes
- [x] `AC-3` — No-op profile commit skips disk write; explicit save writes
- [x] `AC-4` — Both new icon recipes validate/rendered 24x24 palette-only binary-alpha; wired without old destination reuse; art/theme tests pass
- [x] `AC-5` — No production UI `max-file-lines`/`max-returns`; documented facades only; lint/tests/visuals pass
- [x] `AC-6` — Multi-error queue inspected in order, no error dropped, empty state clear
- [x] `AC-7` — Focus enters overlays and returns to invoking/default control on close/Esc/Back; StatusRow button stays inside safe area with long locale strings; Windows captures recorded
- [x] `AC-8` — QA sweep lists pass/evidence for all content, profile, settings/audio, copy/accessibility, exports; no speculative tuning
- [x] `AC-9` — Playtest kit and release checklist present with required sections and manual signoff fields
- [x] `AC-10` — Release workflow valid, tag-only, checks→exports→publish, least-privilege, rerun-safe
- [x] `AC-11` — Version/CHANGELOG/release notes/README/workflow/tech-stack accurate and consistent
- [x] `AC-12` — Stale docstring, README, LICENSE-ASSETS, and CREDITS/art references corrected
- [x] `AC-13` — Stale roadmap rows retired, RM-8 linked and retired on completion, stale runs removed
- [ ] `AC-14` — Post-merge v0.1.0 release verified with Windows zip + Android APK + pending manual notes: pending merge and explicit release-owner approval
- [x] `AC-15` — Full verification, smoke, exports, packaging, and secret scan pass; coverage above 80/70
- [x] `AC-16` — Accessibility/visual contract tests pass; manual checks explicitly pending

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| lint / format | `gd-tools check --skip-test` | pass — 52 files, clean | `conductor/archive/20261222-signal-garden-mvp-release/verification/integrated.md` |
| test + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass — 438/438 tests, 92.4% lines / 83.1% branches | `.conductor/evidence/post-review-sync/gate.log`; `verification/integrated.md` |
| import | `godot --headless --path . --import` | pass — exit 0 | `.conductor/evidence/post-review-sync/gate.log` |
| smoke | `godot --headless --path . --quit-after 2` | pass — exit 0; only forced-quit cleanup messages | `.conductor/evidence/post-review-sync/smoke.log` |
| Windows export | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass — 105,324,672 bytes | `.conductor/evidence/phase-5/p5-windows-export.log` |
| Android export | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass — 78,695,893 bytes; arm64-v8a only, 0 forbidden paths | `.conductor/evidence/phase-5/p5-android-export.log` |
| release workflow | PyYAML parse + contract tests | pass — tag-only, version parity, least privilege, license staging | `.conductor/evidence/phase-R1/yaml-validate.log`, `.conductor/evidence/phase-R1/staging-sim.log` |
| packaging / secrets | spot check + `tests/test_release_workflow.gd` | pass — no keystores/secrets; Windows zip includes license/OFL files | `.conductor/evidence/phase-5/p5-packaging.log`, `.conductor/evidence/phase-R1/staging-sim.log` |

## Media

Captured on Windows at 640x360 on the branch head `9d3f9c2` (code tree identical to Phase R1 checkpoint `7254c57`):

- Cards screen with the distinct Garden Shed and Postcards navigation icons, full 8-tile tray, and grow action:
  ![Cards screen with distinct nav icons and 8-tile tray](https://github.com/user-attachments/assets/92b74a83-dfa3-4700-9767-cd13bed7c40f)
- Seeded Sandbox (`two_brooks`) with 8-tile tray:
  ![Sandbox seeded garden](https://github.com/user-attachments/assets/a96bd514-c4d7-45de-abe4-16a7cb566fb1)
- Garden Shed page with header wordmark and audio settings:
  ![Garden Shed settings page](https://github.com/user-attachments/assets/538de831-e1d2-45ef-8093-815595c824a4)
- Reset-progress confirmation overlay focus handoff:
  ![Garden Shed reset confirmation overlay](https://github.com/user-attachments/assets/1df62b0e-ee31-4a80-bd85-891e6c9981b0)
- Postcards scrapbook rendered from composed Signal Garden illustrations:
  ![Postcards scrapbook](https://github.com/user-attachments/assets/cba179d8-1029-4353-bc4d-ba73fa2077de)
- Seed Note overlay focus handoff:
  ![Seed Note overlay](https://github.com/user-attachments/assets/c5d3825e-f340-43df-9fdb-93779d0b7bad)
- Ordered card load-error queue, first issue:
  ![Card load-error queue first issue](https://github.com/user-attachments/assets/41e2048f-33b8-4a86-8098-4acdfb153247)
- Ordered card load-error queue, second issue:
  ![Card load-error queue second issue](https://github.com/user-attachments/assets/3414a836-c753-4277-95a9-b79869db974e)

## Review

- **Verdict:** `PASS WITH FINDINGS`
- **Rounds:** 2
- **Fixed:** 6 findings (Round 1 F1–F5 plus Round 2 R2-F1; all Low)
- **Accepted/deferred:** 0 findings; 5 human-only checks pending by design (not findings)

## Deviations and risks

- Phase 5 subagent deferred `conductor/workflow.md` and `conductor/tech-stack.md` to primary state-owned doc sync (state-ownership guard); both were updated in doc sync `974cda2` and post-review sync `9d3f9c2`.
- `LICENSE-ASSETS` stale placeholder wording was corrected by the primary during Phase 5 verification (`3089a54`); `conductor/product.md` and `conductor/product-guidelines.md` were audited and left unchanged.
- Post-review sync applied F5 (all five human checks in workflow YAML `manual_exceptions`) and refreshed live test counts from 437 to 438.
- Risks: `v0.1.0` release publication is tag-triggered and creates a real GitHub Release; human-only checks remain pending and are listed in release notes/README; Android build is debug-signed only. Save schema v1 is unchanged; rollback guidance is in `docs/RELEASE.md`.

## Follow-ups

- Pending human-only checks, all explicitly not performed: human audio listening/feel, five-tester external 15-minute playtest, physical Android 10+ arm64 device QA, Android release signing, release-owner approval to tag/publish. After merge approval, primary pushes `v0.1.0`, verifies `release.yml` and the GitHub Release (Windows zip + Android debug APK + pending notes), and reports the release URL.
- No additional issues filed.

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No runtime feature flags. The release workflow only acts on `v*` tags; deleting or moving a published tag/release requires explicit release-owner approval (recovery guidance in `docs/RELEASE.md`). Save schema remains v1 with `.bak` recovery preserved.
