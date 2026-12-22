# Phase 1 Verification — Thin MVP shell and profile write optimization

- **Track:** 20261222-signal-garden-mvp-release
- **Phase:** 1
- **Date:** 2026-12-22
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Base commit:** `d41ecf12ba409933015ee4d5fa44173dc98c6574`
- **Head commit:** `fb5f86c71738e495b0d14ddce87d2bffee252e19`
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
|-------|---------|------|---------|
| Static format + lint | `gd-tools check --skip-test` | 0 | Format passed; lint passed (no issues). |
| Unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 418/418 tests passed; 93.9% line coverage (threshold 80%); 88.4% branch coverage (threshold 70%). |
| Typecheck + import | `godot --headless --path . --import` | 0 | Godot 4.8 headless import completed cleanly. |
| Full gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All verification layers passed synchronously in the foreground. |

Targeted regression runs also passed: `tests/test_bench_registry.gd` (5/5), `tests/test_sg_play_controller.gd` (57/57), `tests/test_profile_store.gd` (17/17).

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
|----|-----------|----------|--------|
| AC-1 | FR-1: Pure typed bench registry resolves the Signal Garden entry (bench id, localized title key, main scene path, profile section, package identity) without loading scenes or player data and without adding a visible shell screen or navigation. | `common/core/bench_registry.gd`; `common/i18n/sg_strings.csv`; `common/i18n/sg_strings.en.translation`; `tests/test_bench_registry.gd` (5 tests covering typed contract, resolution, localized title, scene/profile resolution, and no new scene/shell/navigation). | Verified |
| AC-2 | FR-2: Postcard-completion hook fires exactly once with bench id, card id, and postcard id for a newly completed card; does not fire on load/restore, replay, or duplicate completion; existing postcard unlock/profile behavior unchanged. | `common/core/postcard_completion_hook.gd`; `games/signal_garden/ui/play_controller.gd`; `tests/test_sg_play_controller.gd` (hook-once, replay, restore/load, and duplicate/invalid-id tests); existing completion tests remain green in the full suite. | Verified |
| AC-3 | FR-3/NFR-7: `ProfileStore._commit_candidate` skips the atomic disk write when serialized profile data is unchanged; explicit `save_profile()` still writes; signals, atomic saves, `.bak` recovery, malformed/future-profile recovery, and schema-v1 behavior are preserved. | `autoload/profile_store.gd`; `tests/test_profile_store.gd` (`test_noop_commits_skip_disk_writes_and_explicit_save_still_writes` plus existing signal, backup/recovery, clean-read, explicit-save, and failure-handling tests). | Verified |

## Evidence Paths

- `common/core/bench_registry.gd`
- `common/core/bench_registry.gd.uid`
- `common/core/postcard_completion_hook.gd`
- `common/core/postcard_completion_hook.gd.uid`
- `common/i18n/sg_strings.csv`
- `common/i18n/sg_strings.en.translation`
- `autoload/profile_store.gd`
- `games/signal_garden/ui/play_controller.gd`
- `tests/test_bench_registry.gd`
- `tests/test_bench_registry.gd.uid`
- `tests/test_profile_store.gd`
- `tests/test_sg_play_controller.gd`
- `.gd-tools/artifacts/ed6d8fe2fddb4a5bbf23a0325c9df8c1/artifacts.json` (final full-suite run artifact; ignored)
- `conductor/tracks/20261222-signal-garden-mvp-release/verification/phase-1.md` (this report)

## Deviations

| File | Reason |
|------|--------|
| `common/core/bench_registry.gd.uid` | Godot 4.8 headless import auto-generated `.uid` sibling; committed to match tracked repo convention. |
| `common/core/postcard_completion_hook.gd.uid` | Godot 4.8 headless import auto-generated `.uid` sibling; committed to match tracked repo convention. |
| `tests/test_bench_registry.gd.uid` | Godot 4.8 headless import auto-generated `.uid` sibling; committed to match tracked repo convention. |
| `.conductor/evidence/art-polish/capture.gd` | Pre-existing ignored workspace artifact outside Touches (under allowed `.conductor/evidence/`) renamed constant `ScenePath` to `SCENE_PATH` and updated its reference to satisfy repo-wide lint and coverage instrumentation; not committed (gitignored). |

## Notes

- Commits:
  - `829d910` — `feat(core): add Signal Garden bench registry entry`
  - `680fe2f` — `feat(core): add postcard completion hook to play controller`
  - `fb5f86c` — `fix(profile): skip unchanged profile disk writes`
- Bench registry package identity is `com.mansyar.pocketworkshop.signal_garden` and profile section is `games.signal_garden`, matching the nested schema path.
- No new shell scene, navigation entry, workshop room, shelf, or hub change was added; `play_scene.gd` was not modified.
- The hook is attached to `SgPlayController` via `set_completion_hook()` and invoked from the newly completed card transition; existing `card_completed` replay signal semantics are preserved.
- First full verification attempt failed only because the ignored capture harness referenced the renamed constant; after fixing that ignored artifact, the full gate passed on retry.
- Working tree is clean after task commits; evidence commit follows.

## Primary verification

- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Exit code:** 0
- **Result:** Format passed; lint passed (no issues); 418/418 tests passed; 93.9% line coverage (threshold 80%); 88.4% branch coverage (threshold 70%); Godot 4.8 headless import completed cleanly.
- **Guard:** working tree clean; no state or secret violations; only reported `.uid` companions outside Touches; all reported commits present; squash eligible.
- **Acceptance review:** AC-1 verified by typed registry/tests and absence of shell scene/navigation; AC-2 verified by hook once/no-fire restore/replay/duplicate tests; AC-3 verified by no-op disk-write regression plus existing save/signal/recovery tests.

