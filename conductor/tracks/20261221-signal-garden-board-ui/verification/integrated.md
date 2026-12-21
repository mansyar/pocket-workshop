# Integrated Verification - Build the playable Signal Garden board and custom Storybook Garden UI/HUD

**Track:** `20261221-signal-garden-board-ui`
**Branch:** `feat/20261221-signal-garden-board-ui`
**Base:** `36deeb0949a1b1b45004f25662605742a5fbede0`
**Verified head:** `45474a74922b0e4c48d64866810ff8b18b25363a` (state commit after Phase 6 acceptance; non-`conductor/` tree identical to Phase 6 checkpoint `3598662`)
**Date:** 2026-12-21

## Phase checkpoints

| Phase | Checkpoint | Evidence |
| --- | --- | --- |
| 1 - Pure PlayController, dev cards, and externalized copy | `080ebce` | `verification/phase-1.md` |
| 2 - Initial px art and custom Storybook Theme | `4738ff6` | `verification/phase-2.md` |
| Pre-Phase 3 flower art rework | `9b96172` | `verification/phase-3.md` / flower rework summary |
| 3 - Playable scene, board view, HUD shell, and playback presentation | `1aef103` | `verification/phase-3.md` |
| 4 - Main scene switch, boot retirement, and brand/preset cleanup | `3a03ad7` | `verification/phase-4.md` |
| 5 - Screen-level visual QA, accessibility polish, and runtime evidence | `8b10e87` | `verification/phase-5.md` + `verification/screenshots/phase-5/` |
| 6 - Documentation sync and final local verification | `3598662` | `verification/phase-6.md` |

## Integrated gate (primary, at verified head)

Command run synchronously from `D:\Projects\pocket-workshop`:

```text
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

| Step | Exit | Result |
| --- | --- | --- |
| `gd-tools check --skip-test` | 0 | Format and lint clean |
| `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 252/252 tests passed in 2.70s; 96.4% lines / 91.2% branches |
| `godot --headless --path . --import` | 0 | Godot 4.8.stable clean import |

- Presentation glue scripts `games/signal_garden/ui/play_scene.gd` and `board_view.gd` are the only new coverage exclusions; `play_controller.gd` and the pure core remain measured.
- Headless smoke (`godot --headless --path . --quit-after 2`) at Phase 6 checkpoint: exit 0, empty stderr, no script/import/layout warnings.
- Local exports verified in Phase 6: Windows `build/windows/PocketWorkshop.exe` 104,893,104 bytes (smoke exit 0); Android `build/android/PocketWorkshop-debug.apk` 78,244,459 bytes (package `com.mansyar.pocketworkshop`, minSdk 29, targetSdk 36, arm64-v8a). Runtime cards/theme/art/translations packaged; tests/recipes/conductor/addons excluded.
- Runtime visual evidence: 17 Windows 640×360 screenshots in `verification/screenshots/phase-5/`; Android debug APK installed/launched/rendered on the available AVD emulator with host GPU.

## Requirements coverage

| ID | Coverage | Evidence |
| --- | --- | --- |
| FR-1 - Boot directly into playable Signal Garden scene and preserve brand assets | Verified | Phase 4 brand/main-scene tests, `project.godot`, project layout |
| FR-2 - Custom themed playable screen at 640×360 with board/HUD/tray/actions | Verified | Phases 2-3, Phase 5 runtime screenshots + scene/art/theme tests |
| FR-3 - Board/tile editing, selection, contextual valve/filter, invalid nudges | Verified | Phases 1/3/5 tests + runtime capture/audit |
| FR-4 - Grow validation, tick playback, pause/resume/replay, completion | Verified | Phases 1/3/5 controller/scene/board tests + screenshots |
| FR-5 - Undo/reset, history, Seed Note hint, card navigation/load errors | Verified | Phase 1/3/5 tests + screenshots |
| FR-6 - Custom Storybook Theme and initial px art | Verified | Phase 2 contract tests, reworked flower growth/channel cues, Phase 5 polish |
| FR-7 - Cards \| Sandbox shell, localization, accessibility flags/input/shortcuts | Verified | Phases 1/3/5 tests + screenshots |
| NFR-1 - Pure controller separation | Verified | Controller tests, coverage measured |
| NFR-2 - Typed GDScript lint/format/tests/coverage | Verified | Integrated gate |
| NFR-3 - Bounded 640×360 screen, targets, accessibility | Verified | Scene/board/theme tests + audit |
| NFR-4 - Offline/no persistence; no stock chrome/hardcoded copy | Verified | Contract tests, localization, runtime review |
| NFR-5 - External copy/translations | Verified | `sg_strings.csv` + compiled resource + localized-copy tests |
| NFR-6 - Runtime assets/data packaged; dev files excluded | Verified | Preset tests + Windows savepack/APK inspection |
| NFR-7 - README/CHANGELOG sync | Verified | Phase 6 |
| AC-1..AC-9 | Verified (AC-9 with recorded manual Android device/scripted-touch exception) | Phase evidence and screenshots |

## Scope and purity confirmation

- No UI/simulation core changes outside the approved controller/UI/art/theme/tests/docs scope; core files remained untouched during RM-3 except pre-existing Phase 2 baseline.
- Dev cards are temporary preview content under `games/signal_garden/data/cards/`; real 20-card progression, saves/settings, Sandbox gameplay, audio, final art, and release work remain RM-4..RM-8.
- No network, save/profile persistence, telemetry, or external services added.
- Evidence screenshots live under `verification/` (`.gdignore` prevents Godot from importing evidence PNGs); temporary capture harness and logs remain outside version control.
- Known manual exception: physical Android device QA and scripted emulator touch input were not performed; AVD emulator launch/render was observed, and touch/focus contracts are covered by automated tests/audit.

## Next step

Pre-review documentation sync check, then `conductor-review` over base `36deeb0..HEAD`.
