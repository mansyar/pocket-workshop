# Phase 5 Verification — Release Workflow, v0.1.0 Metadata, and Doc Drift

- **Track:** `20261222-signal-garden-mvp-release`
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Base commit:** `f43b15e25a4a985933efdb46eea2bc08199b4c5a`
- **Status:** Verified; ready for primary review and doc sync
- **Date:** 2026-12-22

## Task Commits

| Task | Commit | Summary |
| --- | --- | --- |
| P5.T1 | `49a1591` | Tag-only release workflow, release-workflow contract tests |
| P5.T2 | `0851107` | `project.godot` version `0.1.0`, dated CHANGELOG, v0.1.0 release notes, README release/docs refresh |
| P5.T3 | `3d9bc87` | `synth_audio.py` gate-toggle wording, `docs/RELEASE.md` concrete artifact-name fix |
| Evidence | this commit | Phase 5 verification record |

## Automated Verification

Evidence logs are under `.conductor/evidence/phase-5/` (fresh `p5-*.log` files;
older logs in that directory predate this phase and were not used).

| Command | Exit | Result | Evidence |
| --- | --- | --- | --- |
| `gd-tools check --skip-test` (part of exact gate) | 0 | Format and lint clean | `p5-gate.log` |
| `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (part of exact gate) | 0 | **437/437 tests passed**, 92.4% lines, 83.1% branches | `p5-gate.log` |
| `godot --headless --path . --import` (part of exact gate) | 0 | Headless import completed cleanly | `p5-gate.log` |
| `godot --headless --path . --quit-after 2` | 0 | Smoke boot clean; only known forced-quit cleanup warnings/errors at exit | `p5-smoke.log` |
| `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | 105,324,672 bytes | `p5-windows-export.log` |
| `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | 78,695,893 bytes; only benign headless EditorSettings warning at exit | `p5-android-export.log` |
| `python -c "import yaml; yaml.safe_load(open('.github/workflows/release.yml', encoding='utf-8'))"` | 0 | Valid YAML; top-level keys include `name`, `on`, `permissions`, `env`, `jobs`; jobs `checks`, `windows-export`, `android-export`, `publish` | `p5-yaml-validate.log` |
| Packaging spot check (local Windows zip simulation + Python artifact inspection) | 0 | Zip contains `PocketWorkshop.exe`, `README.md`, `CHANGELOG.md`, `CREDITS.md`, `RELEASE_NOTES.md`; exe has `MZ` header and embedded `GDPC` PCK magic; APK has 468 entries, `arm64-v8a` only, manifest and assets, no forbidden test/tool/art/conductor paths, no keystore entries | `p5-packaging.log` |
| `git ls-files` keystore/signing scan | 0 | No tracked keystore, `.jks`, or signing material | command output |

Exact gate command run:

```sh
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

Smoke and export commands run:

```sh
godot --headless --path . --quit-after 2
godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe
godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk
```

Artifact spot-check hashes (SHA-256):

- Windows exe: `EB76F2F77458F4831FB8A8916496F905C3FA62DDB92710F150813C769CA401F7`
- Android debug APK: `A7C196C82048092D0EE26401FAF1A64796A5D85C69021BCED57AA490999001A2`
- Local Windows release zip simulation: `B9342D58040082C0B0EA4998721D9A70C5A4FF61ACEE7E1599B7A0C26079A310` (39,340,259 bytes)

## Acceptance Criteria

| Criterion | Result | Evidence |
| --- | --- | --- |
| AC-10: release workflow valid YAML, tag-only `v*`, checks before exports and publish, Windows zip + Android debug APK, least privilege, rerun-safe release create/upload | Pass | `tests/test_release_workflow.gd` (7 tests), YAML parse exit 0, workflow review |
| AC-11: version `0.1.0`, dated CHANGELOG section, committed release notes, README current test count/release instructions/remaining-manual notes | Pass | `project.godot`, `CHANGELOG.md`, `docs/releases/v0.1.0.md`, `README.md`, contract tests |
| AC-11 partial: sync `conductor/workflow.md` and `conductor/tech-stack.md` for shipped release flow and pending-manual policy | Deferred | Intentionally not edited in Phase 5; owned by primary doc sync |
| AC-12: doc drift fixes (`synth_audio.py`, README stale counts/claims, CREDITS/art contracts for nav icons) and stale-reference search | Pass | See Doc Drift Search below |
| AC-15: exact gate, smoke, both exports, packaging checks, coverage >= 80/70, no secrets tracked | Pass | Table above |

## Release Workflow Contract Summary

- Trigger: `on: push: tags: ['v*']` only; no `pull_request`, branch push, or `workflow_dispatch`.
- Permissions: top-level `contents: read`; `contents: write` only on the `publish` job.
- Pinned tool/action versions match CI: `GODOT_VERSION=4.8-stable`, `GODOT_TEMPLATE_VERSION=4.8.stable`, `GD_TOOLS_CLI_VERSION=1.0.0`, `GDTOOLKIT_VERSION=4.8.0`, `actions/checkout@v7`, `actions/setup-python@v7`, `actions/setup-java@v6`, `actions/upload-artifact@v7`, `actions/download-artifact@v7`.
- Jobs: `checks`; `windows-export` (`needs: checks`); `android-export` (`needs: checks`); `publish` (`needs: [checks, windows-export, android-export]`).
- Assets: `PocketWorkshop-${tag}-windows-x86_64.zip` and `PocketWorkshop-${tag}-android-arm64-debug.apk`.
- Publish verifies `docs/releases/${GITHUB_REF_NAME}.md` before publishing, uses `gh release view` with rerun-safe `gh release create`/`edit` plus `gh release upload --clobber`, and uses only `github.token`. No release signing keys or keystores are committed; the APK is debug-only with an ephemeral debug keystore.

## Doc Drift Search

Searched repository excluding `.git`, `build`, `.conductor`, `conductor/archive`, `.godot`, `.gd-tools` for `407`, `gate toggle`, `ProfileStore._commit_candidate`, `Not yet implemented`, `not yet implemented`, `remain RM-8`, and `deferred debt` (`p5-stale-refs.log`).

- Fixed: `README.md` stale `407` count, stale coverage numbers, `Not yet implemented` release/audio/ProfileStore debt claims; `tools/audio/synth_audio.py` gate-toggle docstring; `CHANGELOG.md` future-tense RM-7/RM-6 follow-up bullets.
- Audited, no change needed: `CREDITS.md` already lists `ui_icon_garden_shed` and `ui_icon_postcards`; `tests/test_sg_art_contract.gd` already includes both icons in `UI_ICONS`; no art contract churn needed.
- Remaining expected matches: `conductor/tracks/.../spec.md` and `verification/phase-1.md` historical task wording; `CHANGELOG.md` fixed-behavior mentions of `ProfileStore._commit_candidate`; `.import` file hash coincidence containing `407`; old `conductor/archive/**` excluded.
- Out-of-scope stale wording left untouched: `LICENSE-ASSETS` line 17 still says "placeholder application icon" (not in Phase 5 allowed touch list; flagged for primary).

## Pending Human-Only Checks

Not performed by this agent and not claimed as passed. Recorded in `docs/releases/v0.1.0.md` and `README.md`:

1. Human audio listening and feel.
2. Five-tester external 15-minute playtest (`docs/PLAYTEST.md`).
3. Physical Android 10 or newer arm64 device QA.
4. Android release signing (debug APK only in v0.1.0).
5. Release owner approval to tag and publish.

## Deviations and Notes

- `conductor/workflow.md` and `conductor/tech-stack.md` were not edited (state-ownership guard); Phase 5 records FR-11/AC-11 partial pending primary doc sync for shipped release flow and pending-manual policy.
- `docs/RELEASE.md` received one concrete FR-12 stale-line correction: its example artifact names and zip contents were updated to the actual workflow names (`PocketWorkshop-v0.1.0-windows-x86_64.zip`, `PocketWorkshop-v0.1.0-android-arm64-debug.apk`; zip includes `README.md`, `CHANGELOG.md`, `CREDITS.md`, `RELEASE_NOTES.md`).
- P5.T3 README drift fixes were folded into the P5.T2 README refresh commit (`0851107`) because both touched the same sections; P5.T3 commit (`3d9bc87`) holds the remaining drift edits.
- `tests/test_release_workflow.gd.uid` was generated by Godot and committed alongside the test.
- No push, PR, tag, or GitHub Release publication was performed; GitHub Actions workflow execution awaits the post-merge tag flow.

## Primary verification

- Date: 2026-12-22
- Reported commits: `49a1591`, `0851107`, `3d9bc87`, `0674c25`
- Guard: `phase_guard.py --track 20261222-signal-garden-mvp-release --phase 5 --reported-commits 49a1591,0851107,3d9bc87,0674c25` returned `ok: true` with no state/secret violations, clean tree, and `can_squash: true`. The two reported outside-touches (`docs/RELEASE.md` concrete artifact-name correction; Godot-generated `tests/test_release_workflow.gd.uid`) were accepted as smallest-necessary changes.
- Exact verification: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` exited 0. Format/lint clean; 437/437 tests passed; coverage 92.4% lines / 83.1% branches; headless import clean.
- YAML: `python -c "import yaml; yaml.safe_load(open('.github/workflows/release.yml', encoding='utf-8'))"` passed; top-level `permissions` is `contents: read`, `contents: write` appears only on `publish`, jobs are `checks`, `windows-export` (`needs: checks`), `android-export` (`needs: checks`), `publish` (`needs: [checks, windows-export, android-export]`), trigger is only pushed `v*` tags.
- Exports and smoke verified by subagent logs under `.conductor/evidence/phase-5/`: smoke exit 0; Windows release export exit 0 (105,324,672 bytes); Android debug export exit 0 (78,695,893 bytes); packaging spot check found the expected zip contents and arm64-v8a-only APK with no forbidden paths or keystores.
- Primary doc-drift correction: `LICENSE-ASSETS` still said "placeholder application icon" and "original audio assets when they are added"; corrected to the final icon/wordmark/icon set and the existing synthesized audio assets as part of FR-12/AC-12. The exact gate was re-run on the final Phase 5 tree after this docs-only correction and passed (437/437 tests).
- Deferral recorded: FR-11/AC-11 conductor-doc sync for `conductor/workflow.md` and `conductor/tech-stack.md` is intentionally deferred to primary doc sync per the state-ownership guard.
- Accepted: FR-10, FR-12, NFR-1, NFR-3, NFR-5, NFR-6, AC-10, AC-12, AC-15 verified; FR-11/AC-11 verified for app/release docs with conductor workflow/tech-stack sync completed in primary doc sync. No tag, release, push, or PR was created by this phase.
