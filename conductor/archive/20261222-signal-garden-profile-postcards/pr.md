## Summary

Adds a versioned local profile (`user://profile.json`) with atomic saves, recovery, and a headless-safe `ProfileStore` autoload; a custom Storybook Garden Shed settings page with Master/SFX/Ambient audio buses, accessibility toggles, Windows display persistence, and reset confirmation; and a 20-entry Postcards scrapbook with deterministic composed sprite illustrations. Gameplay now resumes the last active card/mode, records card completion and postcard unlocks, exposes Garden Shed and Postcards from every screen, and resolves focused UI debt (modal focus restore, StatusRow wrapping, combined load-error dismissal).

## Track

- **ID:** `20261222-signal-garden-profile-postcards`
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261222-signal-garden-profile-postcards/spec.md`](conductor/archive/20261222-signal-garden-profile-postcards/spec.md)
- **Plan:** [`conductor/archive/20261222-signal-garden-profile-postcards/plan.md`](conductor/archive/20261222-signal-garden-profile-postcards/plan.md)
- **Review:** [`conductor/archive/20261222-signal-garden-profile-postcards/review.md`](conductor/archive/20261222-signal-garden-profile-postcards/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Versioned profile schema, Signal Garden state, and runtime ProfileStore | Pure profile model plus headless-safe persistence autoload | verified | `9a8c075` | 35 new tests; atomic `.tmp`+rename, `.bak` recovery, injectable path, signals/autosave |
| 2: Garden Shed settings page, audio buses, and display integration | Custom settings page and audio/display services | verified | `d7a88c3` | Master/SFX/Ambient bus layout, `AudioDirector`, persisted display mode, 21 `SG_SHED_*` keys |
| 3: Gameplay integration, Postcards scrapbook, and focused UI debt | Resume/completion/reset hooks, 20-entry Postcards page, UI debt | verified | `65ad942` | Composed illustrations from existing sprites; focus/scrolling/multi-error fixes; 17 new tests |
| 4: Documentation sync and final verification | README/CHANGELOG and copy audit | verified | `7fbfc0b` | 211 CSV values audited, 0 banned copy; full gate + smoke clean |
| R1/R2: Review fixes | Resolve review findings | verified | `c7a3a0e`, `8186d06` | F1-F6 + F8 fixed with tests; F7 deferred debt |

## Requirements

- [x] `FR-1` — Versioned deterministic local profile at `user://profile.json` with `schema_version: 1`, settings, and `games.signal_garden` including reserved `sandbox` (tests: `tests/test_profile_schema.gd`, `tests/test_profile_store.gd`)
- [x] `FR-2` — Atomic saves, corrupt/future/invalid recovery with `.bak` backup, normalization, unknown-key drop, migration helper (tests: `tests/test_profile_schema.gd`, `tests/test_profile_store.gd`)
- [x] `FR-3` — `ProfileStore` autoload with headless-safe load, typed accessors, completion/last-active/reset mutations, signals, autosave, injectable path (tests: `tests/test_profile_store.gd`)
- [x] `FR-4` — Custom Garden Shed page with audio, accessibility, display, reset confirmation, Resume, Back; reachable via button/Esc/Android Back; changes apply live (tests: `tests/test_garden_shed_page.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-5` — SFX/Ambient buses, AudioDirector volume/mute application, persisted display mode and F11/Alt+Enter writes, headless/Android no-ops (tests: `tests/test_audio_director.gd`, `tests/test_display_shortcuts.gd`)
- [x] `FR-6` — Card completion marks card complete, unlocks linked postcard, saves immediately, shows Postcard saved note and Postcards control; replay idempotent (tests: `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-7` — Startup resumes last valid card/mode with Card 1 fallback; navigation persists; card boards always start from initial layouts (tests: `tests/test_sg_play_scene.gd`)
- [x] `FR-8` — Postcards scrapbook lists all 20 in order with deterministic composed illustrations/title/Big Idea when unlocked and muted locked entries; Back and nav/completion entry (tests: `tests/test_sg_postcards_page.gd`, `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-9` — Reset confirmation clears progress, preserves settings, closes overlays, returns to fresh Card 1; cancel is no-op (tests: `tests/test_garden_shed_page.gd`, `tests/test_sg_play_scene.gd`)
- [x] `FR-10` — Focused UI debt: modal focus enter/restore, StatusRow wrapping, combined multi-error dismissal, separate Shed/Postcards scripts (tests: `tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`)
- [x] `FR-11` — Externalized copy keys, regenerated translation, copy audit clean, README/CHANGELOG updated, product docs untouched (evidence: `verification/phase-4.md`)
- [x] `NFR-1` — Pure deterministic schema/state helpers (tests: `tests/test_profile_schema.gd`, `tests/test_sg_profile_state.gd`)
- [x] `NFR-2` — Reliable atomic persistence, backup, normalization, deterministic round-trip (tests: `tests/test_profile_store.gd`)
- [x] `NFR-3` — Live settings application; headless/unsupported-platform audio/display safe (tests: `tests/test_audio_director.gd`, `tests/test_display_shortcuts.gd`, `tests/test_sg_play_scene.gd`)
- [x] `NFR-4` — Custom themed controls, focus rings, 44x44 targets, non-color states, Reduced Motion, safe Back/Esc (tests: `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`, `tests/test_sg_play_scene.gd`)
- [x] `NFR-5` — Coverage gate and direct logic/UI tests pass (339/339 tests; 96.1% lines / 89.0% branches)
- [x] `NFR-6` — Local-only profile, no network/secrets, reset keeps settings behind confirmation
- [x] `NFR-7` — Windows/Android behavior and exports verified; all tests within timeout
- [x] `NFR-8` — All new UI strings externalized to `sg_strings.csv` (29 new RM-5 keys)
- [x] `AC-1` — Profile round-trip preserves all fields, schema shape, reserved sandbox, deterministic JSON (`tests/test_profile_schema.gd`, `tests/test_profile_store.gd`)
- [x] `AC-2` — Missing/malformed/non-object/future/invalid profiles recover with backups; migration/normalization tests pass (`tests/test_profile_schema.gd`, `tests/test_profile_store.gd`)
- [x] `AC-3` — Injectable store path, autosave, signals, idempotent completion, reset preserves settings (`tests/test_profile_store.gd`)
- [x] `AC-4` — Garden Shed entry/controls/persistence/reset/Resume/Back behavior; accessibility applies live and on reload (`tests/test_garden_shed_page.gd`, `tests/test_sg_play_scene.gd`)
- [x] `AC-5` — Buses exist, audio volumes/mute apply, display persists/applies with safe no-ops (`tests/test_audio_director.gd`, `tests/test_display_shortcuts.gd`)
- [x] `AC-6` — Completion unlock persists across reload and replay does not duplicate (`tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`)
- [x] `AC-7` — Resume/fallback/initial-layout behavior covered, including Sandbox resume without transient writes (`tests/test_sg_play_scene.gd`)
- [x] `AC-8` — Postcards page entries, locked/unlocked states, illustration determinism, navigation and Back (`tests/test_sg_postcards_page.gd`, `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_play_scene.gd`)
- [x] `AC-9` — Modal focus, StatusRow wrapping, combined load errors, dedicated scripts (`tests/test_sg_play_scene.gd`)
- [x] `AC-10` — CSV/translation/copy audit and docs sync; `product.md`/`product-guidelines.md` unchanged (`verification/phase-4.md`)
- [x] `AC-11` — Full gate with smoke plus Windows release and Android debug exports exit 0 (`verification/integrated.md`)

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static | `gd-tools check --skip-test` | pass | `verification/phase-R2.md` |
| typecheck | `godot --headless --path . --import` | pass | `verification/phase-R2.md` |
| unit / contract / coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass — 339/339 tests, 96.1% lines / 89.0% branches | `verification/phase-1.md`–`phase-4.md`, `verification/phase-R1.md`, `phase-R2.md`, `verification/integrated.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass | `verification/integrated.md` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0) | `verification/integrated.md` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0) | `verification/integrated.md` |
| visual | Godot rendered screenshots (Windows GPU, 640x360) | pass — captured at code tree `8186d06` / commit `25e9229` | `.conductor/media/20261222-signal-garden-profile-postcards/` |
| visual / manual | Android physical-device check | manual exception | Emulator/device unavailable; documented workflow exception covers this check |

## Media

Captured on the fixed review tree (`8186d06` code, commit `25e9229`) at 640x360 native viewport:

- Gameplay resume view: ![Gameplay resume view](https://github.com/user-attachments/assets/1cc4e805-a0cf-46c3-a434-beccba3eeb93)
- Garden Shed settings page: ![Garden Shed settings page](https://github.com/user-attachments/assets/8b910008-4e23-4771-a7e9-bd021ac68e03)
- Reset progress confirmation: ![Reset progress confirmation](https://github.com/user-attachments/assets/fd064720-2ac8-49e8-ad43-2567825dbb07)
- Postcards scrapbook with unlocked entries: ![Postcards scrapbook](https://github.com/user-attachments/assets/b2c157e5-7357-45f0-abda-3b9261e15702)

## Review

- **Verdict:** `PASS WITH FINDINGS`
- **Rounds:** 2
- **Fixed:** 7 findings (F1-F6, F8)
- **Accepted/deferred:** 1 (F7 distinct Garden Shed/Postcards px icons — deferred to RM-7; see `review.md`)

## Deviations and risks

- Godot 4.8 generated `.uid` sidecars were committed alongside new scripts and tests as documented deviations in phase evidence.
- F1-F3 were High/Medium runtime defects found in round 1 and fixed at root cause in `c7a3a0e` with regression tests; delta re-review confirmed fixes.
- RM-5 configures audio buses and settings but ships no audio files or cue playback (deferred to RM-7 per scope).
- F7 icon-only Garden Shed/Postcards buttons reuse adjacent button icons until RM-7 final art polish.
- Android physical-device visual check remains a documented manual exception when no emulator/device is available; headless Android exports and tests pass.
- Pre-existing large-file lint suppressions on `board_view.gd`, `play_scene.gd`, and `play_controller.gd` remain deferred (out of scope for RM-5); Settings/Postcards live in dedicated scripts.

## Follow-ups

- none

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

Rollback removes the `ProfileStore`/`AudioDirector` autoloads and profile persistence; existing local `user://profile.json` files are harmless and can be deleted manually. No schema migration or server-side state is involved.
