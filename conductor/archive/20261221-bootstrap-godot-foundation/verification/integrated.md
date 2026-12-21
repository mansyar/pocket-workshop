# Integrated Verification — 20261221-bootstrap-godot-foundation

- **Track:** 20261221-bootstrap-godot-foundation — Bootstrap the Godot 4.8 project, gd-tools harness, export presets, and CI
- **Date:** 2026-12-21 (updated after Phase R1 and post-review doc sync)
- **Branch:** chore/20261221-bootstrap-godot-foundation
- **Base:** `main @ 3e38bf122b085a25a4a1dc234b50f76580eb84a1`
- **Final phase checkpoint:** `fe2cdd2` (`fix(foundation): resolve review findings F1-F4`)
- **State at verification:** all 5 phases verified (39/39 plan tasks) plus Phase R1 Review Fixes verified (R1.T1, R1.T2); HEAD `430dd54` (post-checkpoint commits changed only `README.md`, `CHANGELOG.md`, and `conductor/` docs/review state)

## Freshness check and reuse decision

```
git diff --name-only fe2cdd2..HEAD -- . ':!conductor'
```

Output: `CHANGELOG.md`, `README.md` (documentation only). Excluding those docs, no runtime, test, config, preset, or workflow file changed after `fe2cdd2`. The full Phase R1 gate at `fe2cdd2` (rerun by the primary and re-inspected in Round 2 delta review) is therefore current for the shipped code and is the primary integrated evidence below; Phase 5's fresh-clone and CI-configuration simulations remain valid because `.github/workflows/ci.yml` and the project build setup are unchanged since `d0d2f4d`.

## Commands and results

| Layer | Command | Exit | Summary | Source |
| --- | --- | --- | --- | --- |
| static (format + lint) | `gd-tools check --skip-test` | 0 | `[OK] No lint issues found.`, `format: passed`, `lint: passed` | Phase R1 primary verification, `phase-R1.md` @ `fe2cdd2` |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 37/37 tests passed; 100.0% lines / 100.0% branches (thresholds 80 / 70) | Phase R1 primary verification, `phase-R1.md` @ `fe2cdd2` |
| typecheck / import | `godot --headless --path . --import` | 0 | Clean import with standard Godot `4.8.stable.official.6b1d9928d` | Phase R1 primary verification, `phase-R1.md` @ `fe2cdd2` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | Release x86_64 export with embedded PCK; `build/windows/PocketWorkshop.exe` 104,484,264 bytes | Phase R1 primary verification, `phase-R1.md` @ `fe2cdd2` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | Gradle debug build complete; APK 77,960,484 bytes; only the known non-fatal post-export `EditorSettings not instantiated yet` message | Phase R1 primary verification, `phase-R1.md` @ `fe2cdd2` |
| full gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe && godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | All layers passed in one sequence; tree clean afterwards; log `.conductor/evidence/review-r1/gate.log` | Phase R1 primary verification, `phase-R1.md` @ `fe2cdd2` |
| export package hygiene | Primary package inspection of the Windows embedded PCK and the Android APK/sparse PCK | 0 | 29 runtime files in each package; `addons/gd-tools-*`, `tests/*`, `art/recipes/*`, and `conductor/*` absent; all required runtime assets present | Phase R1 primary verification, `.conductor/evidence/phase-R1/package-inspection.txt`; Round 2 reviewer independently confirmed |
| fresh-clone setup + checks simulation | Temp clone: `gd-tools doctor --fix` → format check → lint → coverage gate → `--import` → `--quit-after 2` smoke | 0 | `doctor --fix` 9/9, tests and coverage gate passed (36/36 at that checkpoint), import + smoke exit 0, tracked tree clean | Phase 5 report/evidence @ `d0d2f4d` (`.conductor/evidence/phase-5/fresh-clone-*.log`, ignored) |
| fresh-clone exports simulation | Temp clone with no `build/`: create `build/windows` + `build/android`, then both exports | 0 | Both exports succeed after creating target directories; README now documents this step | Phase 5 report/evidence @ `d0d2f4d`; README updated in Phase R1 |
| docs, licensing, hygiene | Docs review + Phase R1 doc sync; README command parity with `workflow.md`; docs links; `.gitignore` and `.gitattributes` checks | 0 | README, CHANGELOG, CREDITS, MIT `LICENSE`, CC BY 4.0 `LICENSE-ASSETS`, `.gitattributes` accurate for the foundation preview; no secrets/absolute paths tracked | Phase 4 primary verification @ `357c82f`; Phase R1 and post-review sync @ `430dd54` |
| Android CI configuration simulation | Isolated `APPDATA` with the workflow's minimal `editor_settings-4.8.tres` + templates; `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | `Build complete.`, `[ DONE ] export`; confirms the CI editor-settings resource format works with Godot 4.8 | Primary extra check recorded in `phase-5.md` @ `d0d2f4d` |
| independent review | Round 1 full review + Round 2 delta re-review | PASS | Round 1: 1 Medium + 3 Low; all fixed in Phase R1 (`fe2cdd2`). Round 2: all four fixed, 0 new findings, plan compliance clean | `review.md` @ `e8b34e6`; Phase R1 evidence |
| visual | Boot title card screenshots (Windows fullscreen/windowed, desktop, Android emulator landscape) and exported exe/APK launch | n/a | Phase 2/3 evidence reviewed in chat and by primary; Android emulator boot captured landscape fullscreen card; no visual changes in Phase R1 | Phases 2–3 evidence (`verification/phase-2.md`, `verification/phase-3.md`) |
| hosted GitHub Actions (`checks`, `windows-export`, `android-export`) + artifact download | Push branch once after review, open PR, watch the three jobs, download `pocket-workshop-windows-x86_64` and `pocket-workshop-android-debug` | pending | Cannot run before push; P5.T4/AC-9 live portion is verified after push and recorded with the PR/CI watch | Pending — post-push |

## Acceptance criteria status

- **AC-1 boot card:** verified (Phase 2 primary verification; screenshots).
- **AC-2 settings:** verified (Phase 1 primary verification).
- **AC-3 display unit tests:** verified (Phase 1; defaults, toggle directions, windowed size, platform guard, headless no-op; coverage gate active).
- **AC-4 Windows toggle + Android boot/landscape:** verified (Phase 2 desktop shortcuts, including `Alt+F11` no-op after Phase R1; Phase 3 Android emulator landscape boot).
- **AC-5 OFL/CREDITS/px recipes/icon/splash:** verified (Phase 2 primary verification; font SHA-256, OFL text, px_validate, rendered PNGs and imports).
- **AC-6 gate commands exit 0:** verified locally (Phases 1–5 and Phase R1; 37/37 tests, 100%/100%).
- **AC-7 exports at documented paths/presets:** verified (Phase 3/5/R1; exe 104,484,264 bytes, APK 77,960,484 bytes, preset contracts tested, package inspection confirms development-only paths are excluded).
- **AC-8 docs match state/hygiene:** verified (Phase 4 plus Phase R1 and post-review sync at `430dd54`; docs reflect CI, fresh-clone export directories, package exclusions, 37 tests, and LF rules).
- **AC-9 CI three jobs green on foundation PR + artifacts downloadable:** workflow committed and locally validated; live GitHub-hosted confirmation pending push after review.
- **AC-10 fresh-clone `gd-tools doctor --fix` + gate, no artifacts/secrets/absolute paths:** verified locally via fresh-clone simulation (Phase 5); the GitHub-hosted `checks` job repeats it on PR.

## Integrated summary

The five phases plus the Phase R1 review fixes compose cleanly: the Godot 4.8 project boots a custom Storybook foundation card with bundled Pixelify Sans and original px art; the typed display-preferences core and adapter provide borderless fullscreen and the Windows shortcuts (with modified chords such as `Alt+F11` ignored); Windows release and Android debug exports work from the documented presets, exclude development-only files from shipped packages, and satisfy minSdk 29 through the Gradle build; docs and licensing are complete and synchronized; and the GitHub Actions workflow encodes the same commands with three parallel jobs and artifact uploads. All local integrated layers pass with the coverage gate active at 100% line / 100% branch coverage (37/37 tests), and independent review returned PASS in Round 2 with all findings resolved. The single remaining verification item is live execution of the three GitHub-hosted CI jobs and artifact download checks, which requires the post-review push and is tracked for the PR/completion stage; no local failure or blocking defect was found.

**Result: PASS (local integrated verification and independent review). Hosted CI confirmation pending post-review push.**
