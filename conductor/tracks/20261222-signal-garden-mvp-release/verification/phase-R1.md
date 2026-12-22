# Phase R1 Verification - Review Fixes

- **Track:** `20261222-signal-garden-mvp-release`
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Base commit:** `c26515c3e30034860329060d9d64e59df62be9d5`
- **Status:** Verified; F1–F4 resolved, F5 deferred to primary post-review sync
- **Date:** 2026-12-22

## Task Commits

| Task | Commit | Summary |
| --- | --- | --- |
| R1.T1 | `4aef8a0` | Tag-to-`project.godot` version parity check in release workflow; `LICENSE`, `LICENSE-ASSETS`, and `OFL.txt` in Windows release zip; release docs/notes and workflow contract tests updated |
| R1.T2 | `718575f` | Postcards single-error queue hides/disables Previous/Next; single-error test added; README smoke wording qualified |
| Evidence | this commit | Phase R1 verification record |

## Findings Resolution

| Finding | Resolution | Files |
| --- | --- | --- |
| F1 — tag/version parity | `.github/workflows/release.yml` `checks` job adds `Verify tag matches project version` after release-notes check and before tests; parses `config/version` from `project.godot` and fails unless it equals `${GITHUB_REF_NAME#v}`. `checks` gates `publish`. Tag-only `v*` trigger, least-privilege permissions (`contents: read` top-level, `contents: write` only on `publish`), pinned actions/versions, and rerun-safe publish logic unchanged. `tests/test_release_workflow.gd` asserts the parity step, `project.godot` / `config/version` / `${GITHUB_REF_NAME#v}`, and that it precedes tests. | `.github/workflows/release.yml`, `tests/test_release_workflow.gd` |
| F2 — license texts in Windows zip | Windows packaging step copies `LICENSE`, `LICENSE-ASSETS`, and `assets/fonts/OFL.txt` (staged as `OFL.txt`) into `$stage` before `Compress-Archive`, keeping `PocketWorkshop.exe`, `README.md`, `CHANGELOG.md`, `CREDITS.md`, and `RELEASE_NOTES.md`. Source files verified present at those exact repo paths; contract test asserts the copy list and file existence. Windows zip contents updated in `docs/RELEASE.md` and `docs/releases/v0.1.0.md`. | `.github/workflows/release.yml`, `tests/test_release_workflow.gd`, `docs/RELEASE.md`, `docs/releases/v0.1.0.md` |
| F3 — single-error queue controls | `SgPostcardsPage._refresh_error_queue()` now sets Previous/Next `visible = has_multiple` (`count > 1`) and `disabled = not has_multiple`, matching `play_scene_refresh.gd`; 0-error and >=2-error behavior preserved. Added `test_postcard_single_load_error_hides_navigation_and_dismisses_to_empty_state` asserting hidden/disabled Previous/Next, single issue display, dismiss, and empty state. | `games/signal_garden/ui/postcards_page.gd`, `tests/test_sg_postcards_page.gd` |
| F4 — README smoke wording | README headless smoke bullet now notes only Godot's forced-quit cleanup messages appear, aligned with `docs/RELEASE.md` and `docs/releases/v0.1.0.md`. | `README.md` |
| F5 — workflow YAML manual exceptions | **Deferred to primary post-review sync** per brief; no `conductor/workflow.md`, `conductor/tech-stack.md`, `conductor/product*.md`, plan, or metadata edits were made by this subagent. | — |

## Automated Verification

Evidence logs are under `.conductor/evidence/phase-R1/` (gitignored).

| Command | Exit | Result | Evidence |
| --- | --- | --- | --- |
| Exact gate: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Format and lint clean; **438/438 tests passed**, 92.4% lines (threshold 80%), 83.1% branches (threshold 70%); headless import clean | `gate.log`, `gate-exit.log` |
| PyYAML validation of `.github/workflows/release.yml` | 0 | Valid YAML; jobs `checks`, `windows-export`, `android-export`, `publish`; `Verify tag matches project version` present in `checks` before `Run tests with coverage gate` | `yaml-validate.log` |
| Local Windows zip staging simulation (PowerShell `Copy-Item` of the packaging sources into a temp stage, then removed) | 0 | Staged names: `CHANGELOG.md`, `CREDITS.md`, `LICENSE`, `LICENSE-ASSETS`, `OFL.txt`, `README.md`, `RELEASE_NOTES.md` (plus `PocketWorkshop.exe` in workflow). No build artifacts committed. | `staging-sim.log` |

Exact gate command run:

```sh
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

PyYAML validation command run:

```sh
python -c "import yaml, json; d = yaml.safe_load(open('.github/workflows/release.yml', encoding='utf-8')); print('YAML OK; jobs:', list(d['jobs'].keys())); steps=[s['name'] for s in d['jobs']['checks']['steps']]; print('checks steps:', steps); assert 'Verify tag matches project version' in steps; print('parity step present before tests:', steps.index('Verify tag matches project version') < steps.index('Run tests with coverage gate'))"
```

## Notes

- Task commit `4aef8a0` is the R1.T1 conventional commit; `718575f` is the R1.T2 conventional commit.
- No Godot-generated `.uid` siblings or other files were added or modified; working tree is clean after evidence commit.
- Phase 5 release notes/README still cite the Phase 5 snapshot of 437 tests / 92.4% lines / 83.1% branches; Phase R1 full gate now reports 438 tests with unchanged coverage. Primary post-review doc sync may refresh those counts if desired.

## Primary verification

Independent primary verification on 2026-12-22 confirmed Phase R1:

- Phase guard: `phase_guard.py --track 20261222-signal-garden-mvp-release --phase R1 --reported-commits 4aef8a0,718575f,2fcec13` returned `ok: true`, clean tree, `can_squash: true`, zero state/secret/outside-touch violations.
- Exact gate run independently: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` exited 0; format/lint clean, 438/438 tests passed, 92.4% lines / 83.1% branches, headless import clean.
- PyYAML parse confirmed `.github/workflows/release.yml` remains valid YAML with jobs `checks`, `windows-export`, `android-export`, `publish`.
- Diff inspection confirmed F1 parity step in `checks` before tests, F2 license/OFL staging and doc/test updates, F3 Postcards single-error hide/disable alignment plus test, F4 README smoke wording, and no edits to forbidden conductor state files.
- F1–F4 accepted as resolved. F5 (`conductor/workflow.md` YAML manual exceptions) and stale 437-test count references in README/docs/release notes are recorded for the primary's post-review doc sync.
