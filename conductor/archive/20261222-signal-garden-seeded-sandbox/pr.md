## Summary

Adds a fully playable Seed & Sandbox mode to Signal Garden. Players can pick Blank or three titled starter gardens, edit with all eight tile types, Clear/Undo, switch seeds, run Grow/Pause/Resume without card goals, and resume their saved layout across launches. Sandbox layouts persist through the existing versioned local profile and Reset Progress resets them cleanly.

## Track

- **ID:** `20261222-signal-garden-seeded-sandbox`
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261222-signal-garden-seeded-sandbox/spec.md`](conductor/archive/20261222-signal-garden-seeded-sandbox/spec.md)
- **Plan:** [`conductor/archive/20261222-signal-garden-seeded-sandbox/plan.md`](conductor/archive/20261222-signal-garden-seeded-sandbox/plan.md)
- **Review:** [`conductor/archive/20261222-signal-garden-seeded-sandbox/review.md`](conductor/archive/20261222-signal-garden-seeded-sandbox/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Sandbox presets and profile sandbox schema | Add pure typed presets and canonical profile layout normalization | verified | `4f0795f` | Minimal fixture updates in `tests/test_garden_shed_page.gd` and `tests/test_sg_play_scene.gd` for canonical blank default; Godot `.uid` sidecars added |
| 2: Sandbox session logic and playback in SgPlayController | Independent Sandbox board/undo/editing/playback/seed switching | verified | `dcb79e8` | Reuses Grow/Pause/Resume with Sandbox tick cap and no card validation/completion |
| 3: Sandbox scene integration, persistence, resume, and copy | Playable Sandbox tab, seed header, autosave/resume/reset, localized copy | verified | `fd7bc93` | 12 new copy keys; placeholder panel removed; full focus/44x44/Esc/Back coverage |
| 4: Documentation sync and final verification | Document Sandbox behavior and run copy audit/full gate | verified | `3b53447` | README and CHANGELOG updated; copy audit clean; tech-stack sync committed separately as `a33645a` |
| R1: Review Fixes | Resolve review findings F1-F5 at root cause | verified | `b147b02` | Sandbox header/tray overlap, empty Clear playback stop, Sandbox status feedback, zero-card `last_card_id`, hint API guard |

## Requirements

- [x] `FR-1` — Four fixed presets (`blank`, `two_brooks`, `quiet_corner`, `crossroads`) in pure typed GDScript with 7x7 valid boards and all eight tiles allowed (test: `tests/test_sg_sandbox_presets.gd`)
- [x] `FR-2` — Playable Sandbox tab with seed title/description header, Previous/Next seed buttons, shared board/tray/actions, and card-only UI hidden (test: `tests/test_sg_play_scene.gd`)
- [x] `FR-3` — Sandbox place/select/rotate/remove/valve/filter/undo and Clear including starter tiles with fixtures kept (test: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-4` — Wrapped seed switching stops playback, resets Sandbox undo/selection, saves immediately, and keeps Cards/Sandbox boards isolated (test: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-5` — Canonical `games.signal_garden.sandbox` `{seed, tiles}` normalization with six fields, row-major order, legacy/invalid fallbacks, and schema version 1 (test: `tests/test_sg_sandbox_state.gd`, `tests/test_profile_schema.gd`)
- [x] `FR-6` — Typed ProfileStore sandbox accessors, autosave on layout mutations, no writes on playback/selection, and Reset Progress resets to Blank while keeping settings (test: `tests/test_profile_store.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-7` — Launch resumes saved Sandbox seed/tiles and shows Sandbox without clobbering `last_card_id` or transient cards writes; Cards falls back correctly to Card 1 (test: `tests/test_sg_play_scene.gd`)
- [x] `FR-8` — Sandbox Grow/Pause/Resume deterministic playback with gentle status and no completion/postcards/validator/card_completed behavior (test: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-9` — Localized Sandbox keys, regenerated translation, copy audit, README/CHANGELOG docs; product docs unchanged and tech-stack synced (test: `tests/test_sg_play_scene.gd`, `verification/phase-4.md`)
- [x] `NFR-1` — Pure typed deterministic presets/schema/controller logic (test: `tests/test_sg_sandbox_presets.gd`, `tests/test_sg_sandbox_state.gd`)
- [x] `NFR-2` — Safe deterministic normalization and atomic profile save (test: `tests/test_sg_sandbox_state.gd`, `tests/test_profile_store.gd`)
- [x] `NFR-3` — Custom theme controls, 44x44 targets, focus traversal, reduced motion/signal labels, Esc/Android Back (test: `tests/test_sg_play_scene.gd`)
- [x] `NFR-4` — Existing cards/postcards/settings behavior preserved; full suite green (test: `tests/` 385/385)
- [x] `NFR-5` — Gate with >=80% lines/>=70% branches, lint/format, import, smoke, and platform builds (test: `verification/phase-R1.md`, `verification/integrated.md`)
- [x] `NFR-6` — Offline/local profile only, no network/accounts/external files (test: `tests/test_profile_store.gd`)
- [x] `NFR-7` — No hardcoded user-facing Sandbox text; keys resolve from translation (test: `verification/phase-4.md`)
- [x] `AC-1` — Presets, lookup, and wrap helpers verified (test: `tests/test_sg_sandbox_presets.gd`)
- [x] `AC-2` — Playable Sandbox header/controls and all-eight tray verified (test: `tests/test_sg_play_scene.gd`)
- [x] `AC-3` — Editing, Clear/Undo, and fixture retention verified (test: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `AC-4` — Seed switching, immediate save, and board/undo/playback isolation verified (test: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `AC-5` — Legacy/invalid normalization, exact explicit layouts, schema version 1 verified (test: `tests/test_sg_sandbox_state.gd`, `tests/test_profile_schema.gd`)
- [x] `AC-6` — Autosave, no playback/selection writes, Reset Progress resetting Sandbox verified (test: `tests/test_profile_store.gd`, `tests/test_sg_play_scene.gd`)
- [x] `AC-7` — Resume seed/tiles/state, `last_card_id` preservation, Card fallback verified (test: `tests/test_sg_play_scene.gd`)
- [x] `AC-8` — Sandbox playback and gentle settled copy without card semantics verified (test: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `AC-9` — Scene tests cover seed selector layout/focus, editing, Clear/Undo, switching, autosave/resume/reset, Esc/Back, accessibility, 44x44 (test: `tests/test_sg_play_scene.gd`)
- [x] `AC-10` — Copy audit and README/CHANGELOG documentation verified; product docs unchanged (test: `verification/phase-4.md`)
- [x] `AC-11` — Final gate, Windows/Android builds, and PR Sandbox media verified (test: `verification/integrated.md`)

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | pass | `conductor/archive/20261222-signal-garden-seeded-sandbox/verification/phase-R1.md` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (385/385; 95.8% lines / 88.9% branches) | `conductor/archive/20261222-signal-garden-seeded-sandbox/verification/phase-R1.md` |
| typecheck / import | `godot --headless --path . --import` | pass | `conductor/archive/20261222-signal-garden-seeded-sandbox/verification/phase-R1.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass | `conductor/archive/20261222-signal-garden-seeded-sandbox/verification/phase-R1.md` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0) | `conductor/archive/20261222-signal-garden-seeded-sandbox/verification/integrated.md` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0) | `conductor/archive/20261222-signal-garden-seeded-sandbox/verification/integrated.md` |
| visual | Windows 640x360 Sandbox screenshots; Android physical-device check manual exception | pass | `.conductor/media/20261222-signal-garden-seeded-sandbox/`; `verification/integrated.md` |

## Media

- Sandbox Blank with seed header, all-eight tile tray, and Grow/Clear/Undo controls (captured at `b147b02`)
  ![Sandbox Blank](https://github.com/user-attachments/assets/3d83212c-cd7c-4a2b-8236-a362456548bb)
- Sandbox Two brooks with starter layout and seed description (captured at `b147b02`)
  ![Sandbox Two brooks](https://github.com/user-attachments/assets/d57d9a34-60a8-4212-b95b-b669bfdcf26c)
- Sandbox Crossroads starter bridge, filter, and valve layout (captured at `b147b02`)
  ![Sandbox Crossroads](https://github.com/user-attachments/assets/39508d3a-7a88-4d74-9c98-c9359e63242b)
- Sandbox Grow playback with Pause and gentle status (captured at `b147b02`)
  ![Sandbox Grow playback](https://github.com/user-attachments/assets/f36ae92e-0e66-482c-8bbc-aa88d62d2b1c)

## Review

- **Verdict:** `PASS`
- **Rounds:** 2
- **Fixed:** 5 findings
- **Accepted/deferred:** 5 (see `review.md` Debt)

## Deviations and risks

- Minimal out-of-Touches Phase 1 test fixture updates in `tests/test_garden_shed_page.gd` and `tests/test_sg_play_scene.gd` were required because sandbox reset default changed from `{}` to canonical `{"seed":"blank","tiles":[]}`; both were documented and reviewed.
- Godot `.uid` sidecars were committed for new scripts/tests, matching project convention.
- Android physical-device visual check remains covered by the documented manual exception when an emulator/device is unavailable.
- Pre-existing 8-tile tray 4px viewport overflow and other Debt items were not introduced by this track and remain follow-ups.

## Follow-ups

- none

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

Profile rollback note: existing profiles are schema version 1; older builds that treat `games.signal_garden.sandbox` as an arbitrary reserved object tolerate the new canonical `{seed, tiles}` object, so no profile migration or manual cleanup is required. Reset Progress restores the Blank default.
