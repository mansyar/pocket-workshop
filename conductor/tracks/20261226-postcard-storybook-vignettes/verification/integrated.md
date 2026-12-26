# Integrated Verification Report — `20261226-postcard-storybook-vignettes`

- **Track:** `20261226-postcard-storybook-vignettes` — Replace random postcard sticker scatter with deterministic storybook vignette compositions
- **Branch:** `feat/20261226-postcard-storybook-vignettes`
- **Base Commit:** `914a2b7314c59f92915608d3894f14e34bd8ce76`
- **Code Head (last phase checkpoint):** `7fab389` (`git diff --name-only 7fab389..HEAD -- . ':!conductor'` is empty)
- **Date:** `2026-12-26`
- **Result:** `PASS`

## Verification Matrix

| Layer | Command | Source / Execution | Exit | Summary |
| --- | --- | --- | --- | --- |
| static / format | `gd-tools check --skip-test` | Reused from Phase 2 Primary verification (`7fab389`, `verification/phase-2.md`) | `0` | `[OK] format: passed` |
| static / lint | `gd-tools check --skip-test` | Reused from Phase 2 Primary verification (`7fab389`, `verification/phase-2.md`) | `0` | `[OK] lint: passed`, zero lint issues |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | Fresh integrated run on `b021771` | `0` | Clean Godot `4.8.stable` synchronous console import |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | Reused from Phase 2 Primary verification (`7fab389`, `verification/phase-2.md`) | `0` | `473/473` tests passed; `92.7%` line (min `80%`), `83.5%` branch (min `70%`); artifacts `.gd-tools/artifacts/1fd7f8476a3b4e3f97422352c2ffbac4/artifacts.json` |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | Fresh integrated run on `b021771` | `0` | Clean synchronous main-scene boot (pre-existing Godot exit warning: 4 ObjectDB instances / 2 resources at shutdown) |
| visual | 20-card contact sheet + 4 live `640×360` OpenGL3 Postcards captures (`capture_rm13.gd`) | Reused from Phase 2 Primary verification (`7fab389`, `verification/phase-2.md`) | `0` | All 5 PNGs directly inspected (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`); zero vertical overlap after `grand_bloom` fix; aligned `96×64` unlocked/locked rows (`x=108.0`, `w=436.0`); clean `+30%` / 16-word wrap & ellipsis |
| build / Windows | `C:\Godot\godot_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | Fresh integrated run on `b021771` | `0` | Built `build/windows/PocketWorkshop.exe` (`105,474,424` bytes, `2026-12-26 19:42:05`) |
| build / Android | `C:\Godot\godot_console.exe --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | Fresh integrated run on `b021771` | `0` | Built `build/android/PocketWorkshop-debug.apk` (`78,893,192` bytes, `2026-12-26 19:43:17`, Gradle build complete) |

## Notes

- No non-`conductor/` file changed between Phase 2 checkpoint `7fab389` and integrated verification commit `b021771`, so static, typecheck, unit/contract/coverage, smoke, and visual layers were validly reused from Phase 2 Primary verification.
- Fresh Windows release and Android debug exports ran after Phase 2 completion and both exited `0`.
- Phase checkpoints:
  - Phase 1: `dcec8d6` (`verification/phase-1.md`)
  - Phase 2: `7fab389` (`verification/phase-2.md`, includes reworked `grand_bloom` recipes and `CHANGELOG.md` sync)
- Human-only checks from `conductor/workflow.md` remain outside agent scope and are unchanged by this track.
