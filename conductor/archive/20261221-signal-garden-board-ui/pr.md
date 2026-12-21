## Summary

This track delivers the first playable Signal Garden preview at 640x360: a pure typed `SgPlayController`, a custom Storybook Garden `Theme` backed by initial original `px` art (including layered flower growth cues), four solvable schema-v1 dev cards, externalized English copy, and a custom-drawn play scene with card navigation, editing, Grow trace playback, Undo/Reset, Seed Note hint, inline completion, and Cards | Sandbox shell. The project now boots directly into the play scene; the temporary foundation boot title card and its strings are retired while branding assets remain. The RM-2 simulation core in `games/signal_garden/core/` is unchanged.

## Track

- **ID:** `20261221-signal-garden-board-ui`
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261221-signal-garden-board-ui/spec.md`](conductor/archive/20261221-signal-garden-board-ui/spec.md)
- **Plan:** [`conductor/archive/20261221-signal-garden-board-ui/plan.md`](conductor/archive/20261221-signal-garden-board-ui/plan.md)
- **Review:** [`conductor/archive/20261221-signal-garden-board-ui/review.md`](conductor/archive/20261221-signal-garden-board-ui/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Pure PlayController, dev cards, and externalized copy | Pure typed controller, 4 schema-v1 dev cards, externalized SG copy | verified | `080ebce` | 44 new controller/dev-card tests; all 8 tile types, both channels, keep_closed, max_tiles represented |
| 2: Initial px art and custom Storybook Theme | Original px gameplay/UI art and complete custom Theme | verified | `4738ff6` | 65 px recipes (20 SG + 45 UI), 10 framed sheets, all-palette renders, Theme contract tests |
| Pre-Phase 3 flower art rework | Ground-up growth and readable layered channel cues | verified | `9b96172` | Neutral base + required socket tag + accumulated pips + persistent bloom + 5-frame soil-to-sparkle flourish |
| 3: Playable scene, board view, HUD shell, and playback presentation | Custom 640x360 play scene, board view, input, playback presentation | verified | `1aef103` | 29 new board-view/play-scene tests; coverage excludes presentation glue only (`play_scene.gd`, `board_view.gd`) |
| 4: Main scene switch, boot retirement, and brand/preset cleanup | Boot directly into Signal Garden; retire boot card | verified | `3a03ad7` | Main scene `play_scene.tscn`; removed `foundation_boot.*` and `boot_strings.*`; brand/icon/splash/font/OFL kept |
| 5: Screen-level visual QA, accessibility polish, and runtime evidence | 640x360 runtime screenshots, accessibility audit, visual fixes | verified | `8b10e87` | 17 Windows screenshots; fixed layout/anchor/icon/tab/error/status issues; Android debug export + AVD launch/render |
| 6: Documentation sync and final local verification | README/CHANGELOG sync, final gate, smoke, local exports | verified | `3598662` | Windows release exe smoke exit 0; Android APK verified via aapt2/zip; dev files excluded |
| R1: Review Fixes | Resolve round 1 findings F1-F6 with tests and refreshed screenshots | verified | `e5247ed` | Modal input guards, per-tick Gate visuals, visible-layer focus scoping, StatusRow layout, settled bloom on completion, removed BoardBackdrop |

## Requirements

- [x] `FR-1` - Boot directly into the playable Signal Garden scene and preserve brand assets.
- [x] `FR-2` - Render a custom themed 640x360 screen with board, sources, flowers, tray, header, constraints, and actions.
- [x] `FR-3` - Support selection, placement, rotation, removal, Valve open/closed, Filter Water/Light, and gentle invalid-edit feedback with 44px targets.
- [x] `FR-4` - Grow uses `CardValidator` without reset/mutation and plays the deterministic trace tick-by-tick with pause/resume/replay and inline completion.
- [x] `FR-5` - Bounded Undo (including Reset), Seed Note hint, dev-card navigation, and non-crashing missing/malformed card error states.
- [x] `FR-6` - Custom Storybook theme and initial original `px` art for gameplay/UI, with no stock Godot controls.
- [x] `FR-7` - Cards | Sandbox shell with a designed future Sandbox page, externalized copy, keyboard focus/shortcuts, Reduced Motion and Signal Labels flags.
- [x] `NFR-1` - Pure controller separated from scene tree/autoloads/network/writes; simulation core unchanged.
- [x] `NFR-2` - Typed GDScript, format/lint clean, measured controller/core, only presentation glue excluded.
- [x] `NFR-3` - Bounded 640x360 layout, accessible targets/focus, non-colour cues, reduced-motion and signal-label presentation.
- [x] `NFR-4` - Offline, no persistence/telemetry, clean timer/lifecycle cleanup, modal error overlay blocks input.
- [x] `NFR-5` - Externalized copy via `sg_strings.csv` / compiled translation; gentle non-shaming wording.
- [x] `NFR-6` - Runtime cards/theme/art/translations packaged; tests, recipes, conductor, addons excluded from exports.
- [x] `NFR-7` - README and CHANGELOG accurately describe the playable dev-card preview and remaining work.
- [x] `AC-1` through `AC-9` - Verified by phase/R1 evidence and screenshots; `AC-9` carries the recorded manual exception for physical Android device QA and scripted emulator touch.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| unit/contract | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass - 255/255 tests in 2.36s, 96.4% lines / 91.2% branches | `conductor/archive/20261221-signal-garden-board-ui/verification/integrated.md` |
| lint/format | `gd-tools check --skip-test` | pass | `conductor/archive/20261221-signal-garden-board-ui/verification/integrated.md` |
| import | `godot --headless --path . --import` | pass | `conductor/archive/20261221-signal-garden-board-ui/verification/integrated.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass - exit 0, no warnings | `conductor/archive/20261221-signal-garden-board-ui/verification/phase-R1.md` |
| build | Windows release and Android debug exports | pass | `conductor/archive/20261221-signal-garden-board-ui/verification/phase-6.md` (local Phase 6 exports; PR CI rebuilds with R1 fixes) |
| visual | 17 Phase 5 + 19 refreshed Phase R1 runtime PNGs; Android AVD launch/render | pass with recorded manual exception | `conductor/archive/20261221-signal-garden-board-ui/verification/screenshots/phase-5/` and `phase-R1/` |

Final gate was rerun synchronously by the primary at post-review docs commit `db65cf9` on the same verified code tree (`e5247ed`): 255/255 tests passed, 96.4% lines / 91.2% branches, format/lint and Godot import exit 0.

## Media

Runtime captures at verified code checkpoint `e5247ed` (post-R1; non-`conductor/` code unchanged):

- Dev card 02 start screen: ![Dev card 02 start screen](https://github.com/user-attachments/assets/284725d7-83c6-44b1-a53f-de34cab4d172)
- Placed Filter selected with contextual Water/Light control: ![Placed Filter selected](https://github.com/user-attachments/assets/8edb54c8-967f-4cbd-bbc8-1f84d2ea3f59)
- Grow playback mid-tick with layered flower cues: ![Grow playback mid-tick](https://github.com/user-attachments/assets/73068984-af2c-40ae-9d91-eccf100d48b4)
- Completed card with settled bloomed flowers and inline completion banner: ![Completion banner](https://github.com/user-attachments/assets/61bbc47b-bdef-46bb-8bed-c4ffddc7c794)
- Designed future Sandbox page and Cards | Sandbox shell: ![Sandbox future page](https://github.com/user-attachments/assets/10f46b4e-1b83-4049-a12e-06f6bfb2aeaf)

## Review

- **Verdict:** `PASS WITH FINDINGS`
- **Rounds:** 2
- **Fixed:** 6 findings (F1-F6 in Phase R1)
- **Accepted/deferred:** 3 (F7 UI modularization; F8 optional modal focus hand-off; F9 optional StatusRow multi-locale spacing, all recorded for RM-5/RM-7)

## Deviations and risks

- **Presentation glue coverage exclusion:** only `games/signal_garden/ui/play_scene.gd` and `board_view.gd` are excluded from coverage as scene glue; `play_controller.gd` and the pure core remain measured (96.4% lines / 91.2% branches project-wide).
- **F4 layout relocation:** the contextual Valve/Filter button moved from `ActionRow` to a `StatusRow` contextual bar because three labeled controls exceed the column width; `ActionRow` now has about 36% worst-case slack. Accepted by round 2 review.
- **Android verification:** local Android debug export succeeded and the APK launched/rendered on an available AVD emulator; no physical device was attached and emulator touch was not scripted. This is recorded under the workflow manual exception, with touch/focus contracts covered by tests and runtime audit. PR CI export jobs rebuild the code with R1 fixes.
- **Temporary content:** the four dev cards under `games/signal_garden/data/cards/` are preview content only; real 20-card progression, saves/settings, Sandbox gameplay, final art/audio, and release work remain RM-4 through RM-8.
- **Evidence media:** runtime screenshots live under the archived track's `verification/screenshots/` (protected by `.gdignore`); PR demo copies are attached from `.conductor/media/` and are never committed.

## Follow-ups

- none auto-created (`issues.auto_create: false`); F7, F8, and F9 are recorded in `review.md` debt for RM-5/RM-7.

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No data migration or persisted state is involved. Reverting removes the playable scene/dev cards/theme/px art changes and restores the boot-card main scene at the base commit.
