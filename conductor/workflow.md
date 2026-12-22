# Project Workflow

This document defines how Pocket Workshop is built, verified, reviewed, and
released. It is the operational source of truth for every track.

## Guiding Principles

1. **The plan is the source of truth.** Every phase, task, result, checkpoint,
   and evidence link lives in `plan.md`.
2. **The tech stack is deliberate.** A change to the stack is recorded in
   `tech-stack.md` before the implementation depends on it.
3. **Verification is agent-executed.** The phase subagent runs the configured
   checks and writes evidence. The user is not asked to manually verify routine
   work.
4. **Evidence over assertion.** A phase is complete only when the configured
   checks pass and the evidence file exists.
5. **No silent debt.** A finding is fixed, explicitly accepted with a reason, or
   tracked as an issue. It is never quietly ignored.
6. **Stay inside the phase contract.** `Touches` defines the expected blast
   radius. A required deviation is allowed, recorded, and reviewed.
7. **Non-interactive and CI-aware.** Prefer commands that terminate. Use
   `CI=true` for watch-mode tools where the ecosystem supports it.

## Workflow Config

```yaml
project:
  type: "Godot 2D game (Windows + Android)"
  languages: ["GDScript"]
commands:
  setup: "gd-tools doctor --fix"
  dev: "godot --path ."
  test: "gd-tools test"
  coverage: "gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered"
  lint: "gd-tools lint"
  format: "gd-tools format"
  typecheck: "godot --headless --path . --import"
  build: "godot --headless --path . --export-release \"Windows Desktop\" build/windows/PocketWorkshop.exe"
  verify_phase: "gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import"
coverage:
  gate:
    line: 80
    branch: 70
  scope: "project"
verification:
  layers: ["static", "typecheck", "unit", "contract", "smoke", "build", "visual"]
  retry: 2
  manual_exceptions: ["Audio listening and feel", "Physical Android device check when emulator is unavailable", "External five-tester playtest", "Android release signing", "Release-owner approval to tag and publish"]
git:
  base_branch: "main"
  fetch: true
  commit_style: "conventional"
  task_commits: true
  phase_squash: true
review:
  strict: false
  issues:
    enabled: true
    auto_create: false
    min_severity: "medium"
    group_low: true
    labels: ["tech-debt", "conductor"]
pr:
  enabled: true
  tool: "gh"
  base: "main"
  media: "always"
  watch_ci: true
  watch_timeout_minutes: 20
  merge_method: "merge"
agents:
  phase: "inherit"
  reviewer: "antigravity:gemini-helium"
tower:
  enabled: false
  max_parallel: 3
  report_mode: "queue"
  impl_model: "inherit"
```

## Development Commands

### Setup

```bash
gd-tools doctor --fix
```

`doctor --fix` is idempotent and restores the committed gd-tools scaffolding and
managed addons on a fresh clone. In the first implementation track, bootstrap the
project once with `gd-tools init --non-interactive --no-agent-setup` and commit
the generated `gd-tools.toml` and managed addons before relying on this command.

### Daily Development

```bash
# Start the game
godot --path .

# Open the editor
godot -e --path .

# Run tests
gd-tools test

# Run coverage
gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered

# Lint
gd-tools lint

# Format
gd-tools format

# Parse/import validation (typecheck)
godot --headless --path . --import

# Build Windows release
godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe

# Build Android debug APK
godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk
```

The export preset names `Windows Desktop` and `Android` are created in the first
implementation track and committed in `export_presets.cfg`. Until `project.godot`
exists, only the gd-tools formatting and lint commands apply.

### Before Committing

```bash
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

## Phase & Task Workflow

Implementation is executed one phase at a time by a phase subagent. The primary
agent owns `plan.md`, `metadata.json`, the registry, and review artifacts.

### Task Lifecycle

1. Read the phase contract in `plan.md`, the relevant requirements in `spec.md`,
   and the applicable style guides.
2. Work through the phase's tasks in order.
3. For core simulation and data logic, write or update the failing test before
   the implementation. UI, scene, and presentation work gets tests where
   practical and visual evidence where behavior is not headlessly testable.
4. Implement the smallest change that satisfies the task.
5. Run the targeted checks for the task.
6. Commit the task with a conventional commit message.
7. Report the task's status and commit SHA to the primary agent.

The subagent does **not** edit `plan.md`. The primary marks tasks complete after
it accepts the phase.

### Deviations

- If the phase goal requires a file outside `Touches`, make the smallest
  necessary change and record it in the report under `deviations`.
- If the work requires a product or design decision, stop and report `blocked`.
- Do not silently expand scope, add a dependency, or migrate unrelated code.

### Phase Completion

1. Run the phase's `Verification` command exactly as written in `plan.md`.
2. Run `verify_phase` when it is configured and different from the phase command.
3. Write the evidence file using the configured evidence path.
4. Return the structured report to the primary agent.
5. Do not merge, rebase, reset, push, open a PR, or edit Conductor state files.

## Verification Strategy

### Layers

- **Static:** formatting and lint via `gdformat` and `gdlint` through gd-tools.
- **Typecheck / parse:** Godot headless import validates script parsing, typed
  GDScript annotations, and resource loading. GDScript has no separate compiler.
- **Unit:** isolated simulation, rules, card parsing, save, input-mapping, and
  UI-state logic via gd-tools native tests.
- **Contract:** JSON schema and fixture validation for cards, save files, and
  postcard metadata, included in the gd-tools test suite.
- **Smoke:** headless boot of the main scene once it exists.
- **Build:** Windows release export and Android debug APK export.
- **Visual / manual:** `px` render critique for sprites and UI art, plus
  Windows and Android screenshots or recordings for changed visible behavior.

Integration, database, and E2E layers do not apply: Signal Garden is an offline
single-player game with no server, database, or network boundary.

### Commands

| Layer | Command | Required |
| --- | --- | --- |
| static / format | `gd-tools format --check` | every phase |
| static / lint | `gd-tools lint` | every phase |
| typecheck / parse | `godot --headless --path . --import` | every phase once `project.godot` exists |
| unit + contract | `gd-tools test` | every phase |
| coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | every phase |
| smoke | `godot --headless --path . --quit-after 2` | phases changing the main scene or boot path, and before opening a PR |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | export-related phases and before opening a PR |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | export-related phases and before opening a PR |
| visual | `px` render and critique for changed art; Windows and Android screenshots/recordings for changed UI/HUD/touch/audio feedback | UI/HUD/art/audio phases and on visual tracks before opening a PR |

Coverage is measured with `gd-tools` and applies project-wide to measured core
logic (simulation, rules, card/save/input logic). UI scenes and presentation glue
are excluded through the gd-tools coverage configuration, and the exclusion list
is reviewed so gameplay rules cannot be excluded to pass the gate.

### CI and Fixtures

- **Services:** none. No ports, containers, database, or backend.
- **Database:** none. Saves are local JSON under `user://`; cards are read-only
  JSON data files.
- **Fixtures/seed data:** deterministic card JSON fixtures, save fixtures, and
  fixed sandbox seeds stored with the tests and data.
- **Environment variables:** none required at runtime. Locally, `GODOT_BIN`
  points at `C:\Godot\godot.exe`; CI installs the Godot 4.8 editor and templates
  and runs the same commands. No signing credentials are needed for MVP builds.
- **Start/stop commands:** launch with `godot --path .`; quit from the game or
  close the window. Headless verification commands terminate on their own.
- **CI trigger and jobs:** GitHub Actions runs on every pull request and every
  push to `main`. Jobs: `checks` (format check, lint, tests, 80/70 coverage,
  headless import on `ubuntu-latest`), `windows-export` (Windows release export
  on `windows-latest`), and `android-export` (Android debug APK on
  `ubuntu-latest`). Build outputs are uploaded as workflow artifacts.
- **Required checks:** the three CI jobs are required gates before merging.
  Enable GitHub branch protection on `main` requiring them once the workflow is
  live; until then this policy is enforced by the workflow.
- **Release trigger:** the tag-only release workflow in
  `.github/workflows/release.yml` triggers on pushed `v*` tags. It runs `checks`
  first, builds the Windows release zip and Android debug APK, and a
  least-privilege `publish` job attaches both to a GitHub Release using
  `docs/releases/<tag>.md` as release notes. Uploads are rerun-safe; no signing
  keys are committed. Local verification and the human-only checklist live in
  `docs/RELEASE.md`.

### Pass Criteria

- Every required command exits `0`.
- The coverage gate is met: **80% lines and 70% branches** for project-wide
  measured core logic.
- Every acceptance criterion has a test or a documented evidence artifact.
- No new Critical or High review findings remain.
- Visual evidence exists for UI/HUD/art/audio phases.
- CI checks and both platform exports pass before opening the PR.

### Evidence

Write a report to:

```text
conductor/tracks/<track-id>/verification/phase-<n>.md
```

Include: title; track, phase, date, branch, base and head commits; result
(`verified`, `failed`, `blocked`, or `partial`); a commands table (layer,
command, exit, summary); an acceptance-criteria table (ID, criterion, evidence,
status); evidence paths; deviations; and notes. Put binaries, screenshots, and
large reports under `.conductor/evidence/`; that directory is gitignored. The
report itself is committed with the track.

PR visual media is stored under `.conductor/media/<track-id>/` and attached to
the PR body with `gh --attach`; it is never committed. Visual tracks always
include screenshots or a GIF/short video of the new behavior.

### Fallback Ladder

1. Run the full configured layer.
2. If a service is missing, start it with the documented command.
3. If it still cannot run, run the narrowest reliable subset and mark the phase
   `partial` with the reason.
4. Stop and ask the user (via the question tool) only for credentials, hardware,
   or an external approval.

### Retry Policy

- A failed check may be fixed and re-run at most **2** times.
- If it still fails, report `failed` with the command and output.
- Never mark a phase `verified` when a required check did not run.

### Manual Exceptions / Human-Only Exceptions

- **Audio listening and feel:** the agent can measure loudness and duration but
  cannot hear. A human listens to the original synthesized cues and ambient loop
  before MVP sign-off and confirms the gentle tactile acoustic direction.
- **Physical Android device check when needed:** the agent uses emulators,
  screenshots, and recordings where available. If emulator hardware acceleration
  or a physical device is unavailable for touch sanity checks, record the phase
  as `partial` and ask the user to run the device check.
- **Release signing credentials (post-MVP):** any Play Store upload keystore or
  store credentials are human-only, never committed, and not needed for the
  MVP's debug APK.
- **External playtest:** the five-tester, 15-minute unaided playtest in
  `docs/PLAYTEST.md` is human-only and must be recorded as pending until
  performed.
- **Pending manual checks:** release notes, README, and release checklists must
  explicitly list every unperformed human-only check and must never claim an
  agent completed it. Pushing a release tag and publishing the GitHub Release
  require explicit release-owner approval.

## Quality Gates

Before a phase is accepted:

- [ ] Required tests pass
- [ ] Coverage gate is met for the configured scope
- [ ] Lint and format checks pass
- [ ] Typecheck passes
- [ ] Build passes for export-related phases
- [ ] Smoke check passes once the main scene exists
- [ ] Code follows the applicable `conductor/code_styleguides/`
- [ ] No secrets, credentials, or PII are introduced
- [ ] Public behavior is documented when it changed
- [ ] Evidence is written and linked in `plan.md`

## Git & PR Policy

- **Base branch:** `main`; fetch before branching.
- **Push timing:** push the track branch once, after all phases verify and before
  opening the PR. Do not push after every phase.
- **PR tool and base:** GitHub CLI (`gh`), PR base `main`, merge method
  **merge commit**.
- **PR media:** always for visual tracks — screenshots or GIF/short video
  attached to the PR body.
- **CI watch:** after opening the PR, watch CI via T3 Code's event-driven
  `watch_pull_request` until checks finish, capped at **20 minutes**. On failure,
  inspect logs with `ci_logs` and report. Always call `unwatch_pull_request`
  before handing back.
- **Merge confirmation:** never merge a PR automatically without explicit user
  confirmation.
- **Review standard:** Standard mode (`strict: false`). Critical/High findings
  must be fixed before the PR; Medium/Low findings may be fixed, recorded, or
  filed as issues. Deferred Medium+ findings are proposed as a batch with a
  Create/Edit/Skip gate; Low findings are grouped by area. Labels:
  `tech-debt`, `conductor`.
- **Subagent routing:** implementation phases inherit the active session's
  provider/model (`agents.phase: "inherit"`). Code reviews use Antigravity's
  Gemini Helium (`agents.reviewer: "antigravity:gemini-helium"`), validated against
  T3 Code capabilities. Per-run user overrides always win.
- **Control tower:** disabled (`tower.enabled: false`).

## Commit Guidelines

### Message Format

```text
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Types

- `feat`: new feature
- `fix`: bug fix
- `docs`: documentation only
- `style`: formatting
- `refactor`: behavior-preserving change
- `test`: tests only
- `chore`: maintenance

### Examples

```bash
git commit -m "feat(sim): add one-tick delay tile"
git commit -m "fix(tiles): rotate splitter outputs with the tile"
git commit -m "test(cards): cover bloom target parsing for card 01"
```

Task-level commits are made by the phase subagent. The primary squashes them
into one phase commit on acceptance, unless a foreign commit landed in the range.
The plan update is a separate state commit.

## Documentation Sync

At track completion, update every document affected by the change:

- `conductor/` docs: `product.md`, `tech-stack.md`, `product-guidelines.md`,
  `roadmap.md`, `tracks.md`, `index.md`, and the track's `spec.md`/`plan.md` as
  applicable.
- `README.md`: player-facing overview, controls, how to run, and build notes.
- `CHANGELOG.md`: add an entry for user-facing changes.
- In-game help text: update when controls, cards, or the HUD change.

## Definition of Done

A track is complete when:

1. Every phase is `verified` with a checkpoint and evidence.
2. The integrated verification on the track branch passes.
3. Review is `PASS`, or every finding is fixed, accepted with a reason, or
   tracked as an issue. No Critical or High finding remains unresolved without an
   explicit user override recorded in `review.md`.
4. Post-review documentation sync is complete.
5. The registry and `metadata.json` show the track as complete.
6. The track branch is pushed once all phases verify and before the PR is opened.
   When `pr.enabled` is true, a PR is open (`pr_url` is set); if PR creation could
   not run, `pr_url` is null and the failure is reported in the completion
   message. When `pr.enabled` is false, no PR is expected.

## Emergency Procedures

### Critical Bug in a Released Build

1. Create a hotfix branch from `main`.
2. Write a failing regression test.
3. Implement the minimal fix.
4. Run the full verification strategy.
5. Open a PR immediately; do not batch unrelated work.

### Data Loss

1. Stop all write operations.
2. Preserve the corrupted save and any backup (never silently overwrite saves).
3. Restore from the latest backup or reset to a valid save; add or update a
   regression test.
4. Document the incident and update the recovery procedure.

### Security Breach

1. Rotate any exposed credential or token immediately.
2. Review workflow changes and logs.
3. Patch the vulnerability.
4. Notify affected users when required.
5. Document the incident and update the security procedure.

## Release Flow

MVP releases are manual and tag-driven; there is no store publishing or
auto-deploy during the MVP. Pushing an approved version tag `vX.Y.Z` on `main`
triggers `.github/workflows/release.yml` to run checks, build the Windows release
zip and Android debug APK, and publish them to a GitHub Release with
`docs/releases/<tag>.md` as the release notes. Use `docs/RELEASE.md` for the
detailed checklist and rollback guidance.

### Pre-Release Checklist

- [ ] All required checks pass on `main`
- [ ] Coverage gate met
- [ ] Windows and Android exports built and launched once
- [ ] Player instructions, `CHANGELOG.md`, `project.godot` version, and
      `docs/releases/<tag>.md` updated
- [ ] Human audio listening check recorded
- [ ] External five-tester playtest status recorded
- [ ] Physical Android device QA status recorded
- [ ] Save compatibility checked for the version
- [ ] Pending human-only checks explicitly listed in release notes; never marked
      as performed by an agent

### Release Steps

1. Merge the approved track PRs into `main`.
2. Confirm `CHANGELOG.md`, release notes, and version metadata on the tagged
   commit, and confirm automated checks are green.
3. Push the approved version tag.
4. Wait for the release workflow and verify the attached Windows zip and Android
   debug APK plus the pending-manual-check notes.
5. Announce the GitHub Release with player notes.

### Post-Release

1. Gather tester feedback against the MVP success criteria.
2. Record follow-ups as issues or roadmap items.

## Continuous Improvement

- Review this workflow after each track.
- Update commands and verification layers when the tooling changes.
- Record recurring review findings as process improvements.
- Keep the process as small as the project allows.
