## Summary

Turns the empty repository into a runnable, testable, and exportable Pocket Workshop foundation on Godot 4.8. It adds a static custom-drawn Storybook boot title card with bundled Pixelify Sans and original `px` art, a typed display-preferences core with Windows fullscreen shortcuts, verified Windows and Android export presets, repository docs and licensing, and a three-job GitHub Actions CI workflow.

This is a **foundation preview only**: there is no Signal Garden gameplay, simulation, cards, saving, or audio yet (see the README's "Not yet implemented" list).

## Track

- **ID:** `20261221-bootstrap-godot-foundation`
- **Type:** `chore`
- **Spec:** [`conductor/archive/20261221-bootstrap-godot-foundation/spec.md`](conductor/archive/20261221-bootstrap-godot-foundation/spec.md)
- **Plan:** [`conductor/archive/20261221-bootstrap-godot-foundation/plan.md`](conductor/archive/20261221-bootstrap-godot-foundation/plan.md)
- **Review:** [`conductor/archive/20261221-bootstrap-godot-foundation/review.md`](conductor/archive/20261221-bootstrap-godot-foundation/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Project scaffold, gd-tools harness, and display-preferences core | Bootable Godot 4.8 project, gd-tools harness, typed display core | verified | `d4e4b3d` | 12/12 tests, 100%/100%; standard (non-.NET) Godot 4.8 substituted for the `.mono` install on this GDScript-only project |
| 2: Foundation boot title card, Pixelify Sans, and px art | Custom Storybook boot card, OFL font, original px art, F11/Alt+Enter shortcuts | verified | `97a38f5` | 29/29 tests; Pixelify Sans SIL OFL 1.1 verified and bundled; four px recipes validated; real Windows fullscreen/windowed screenshots |
| 3: Export presets and local platform builds | Windows release and Android debug presets and builds | verified | `cc9d7fa` | 36/36 tests; Android uses Gradle build to satisfy minSdk 29; emulator landscape boot captured; 7 preset contract tests |
| 4: Repository documentation and licensing | README, CHANGELOG, CREDITS, MIT + CC BY 4.0 licenses | verified | `357c82f` | `.gitignore` already covered required paths; no secrets, absolute paths, or control characters |
| 5: GitHub Actions CI | `checks`, `windows-export`, `android-export` on PR + push to `main` | verified | `d0d2f4d` | Added explicit build-directory creation steps for fresh clones; actionlint/shellcheck clean |
| R1: Review Fixes | Resolve Round 1 findings F1–F4 | verified | `fe2cdd2` | Export presets exclude dev-only files, README fresh-clone dirs, `Alt+F11` no-op, LF line-ending rules |

## Requirements

- [x] `FR-1` — Godot 4.8 project boots at 640×360 landscape, Compatibility renderer, nearest filtering, aspect-preserving letterbox, borderless fullscreen default, resizable 1280×720 windowed fallback (tests: `tests/test_display_preferences.gd`, `tests/test_boot_presentation.gd`)
- [x] `FR-2` — Static custom-drawn Storybook boot title card with Pixelify Sans, externalized strings, original px motif, no stock controls or default icon (tests: `tests/test_boot_presentation.gd`)
- [x] `FR-3` — `F11` and `Alt+Enter` toggle fullscreen/windowed on Windows; safe no-op on Android and headless; `Alt+F11` ignored (tests: `tests/test_display_shortcuts.gd`)
- [x] `FR-4` — Typed display-preferences core and `DisplayServer` runtime adapter with no persistence in this track (tests: `tests/test_display_preferences.gd`)
- [x] `FR-5` — Pixelify Sans OFL verified and bundled; original px recipes and rendered PNGs for motif, icon, and splash; engine defaults replaced (`CREDITS.md`, `art/recipes/**`, `assets/fonts/OFL.txt`)
- [x] `FR-6` — gd-tools 1.0.0 initialized with commit-ready config/addons, native tests, and headless smoke; 80/70 coverage gate active
- [x] `FR-7` — Export presets for Windows release (`build/windows/PocketWorkshop.exe`) and Android debug (`build/android/PocketWorkshop-debug.apk`), app ID `com.mansyar.pocketworkshop`, minSdk 29, arm64-v8a, landscape, immersive, dev-only paths excluded (tests: `tests/test_export_presets.gd`)
- [x] `FR-8` — README, CHANGELOG, CREDITS, MIT `LICENSE` (`mansyar`, 2026), CC BY 4.0 `LICENSE-ASSETS`, `.gitignore`, `.gitattributes`
- [x] `FR-9` — `.github/workflows/ci.yml` with `checks`, `windows-export`, and `android-export` jobs on pull requests and pushes to `main` (locally validated with actionlint/shellcheck and command-parity checks; live hosted confirmation tracked under AC-9)
- [x] `NFR-1` — Reproducible setup via `gd-tools doctor --fix`; pinned Godot/gd-tools versions; no committed artifacts, absolute local paths, or secrets
- [x] `NFR-2` — Headless safety and prompt smoke (`godot --headless --path . --quit-after 2`)
- [x] `NFR-3` — Offline/private runtime; no telemetry, network, ads, or release signing secrets
- [x] `NFR-4` — Accessible boot text (44/24/16 px at 640×360, AA contrast), no rapid flashing, shortcuts documented
- [x] `NFR-5` — Typed GDScript only; gdformat/gdlint clean; LF line endings enforced; deterministic tests
- [x] `NFR-6` — Linux CI path-case safety; Windows and Ubuntu runners supported
- [x] `AC-1` — Boot card captured in real Windows runtime (Phase 2 evidence; Media below)
- [x] `AC-2` — Display settings verified against project settings dump
- [x] `AC-3` — Display unit tests cover defaults, both toggle directions, windowed size, platform guard, headless no-op
- [x] `AC-4` — Windows toggle evidenced visually; Android boot/landscape captured on emulator (Phase 3 evidence; Media below)
- [x] `AC-5` — OFL text, CREDITS, px recipes validate/render/import
- [x] `AC-6` — Full gate exits 0: 37/37 tests, 100% lines / 100% branches
- [x] `AC-7` — Exports at documented paths with verified preset identity/options and package hygiene
- [x] `AC-8` — Docs match current state and hygiene rules
- [ ] `AC-9` — Hosted CI: all three jobs green on this PR and both artifacts downloadable (pending the first GitHub-hosted run)
- [x] `AC-10` — Fresh-clone `gd-tools doctor --fix` and gate simulated locally; no artifacts/secrets/absolute paths committed

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static | `gd-tools check --skip-test` | pass | `conductor/archive/20261221-bootstrap-godot-foundation/verification/phase-R1.md` |
| unit + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 37/37 pass; 100.0% lines / 100.0% branches | `conductor/archive/20261221-bootstrap-godot-foundation/verification/phase-R1.md` |
| typecheck / import | `godot --headless --path . --import` | pass | `conductor/archive/20261221-bootstrap-godot-foundation/verification/phase-R1.md` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (104,484,264 bytes) | `conductor/archive/20261221-bootstrap-godot-foundation/verification/phase-R1.md` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (77,960,484 bytes) | `conductor/archive/20261221-bootstrap-godot-foundation/verification/phase-R1.md` |
| package hygiene | Inspect embedded Windows PCK and Android APK/sparse PCK | pass; 29 runtime files each, zero dev-only paths | `conductor/archive/20261221-bootstrap-godot-foundation/verification/phase-R1.md` |
| integrated | Full gate + local verification report | pass (hosted CI pending) | [`integrated.md`](conductor/archive/20261221-bootstrap-godot-foundation/verification/integrated.md) |
| hosted CI | `checks`, `windows-export`, `android-export` on this PR | pending | GitHub Actions on this PR |

## Media

Captured during Phases 2–3 on the branch; no visual changes were made in later commits.

Boot title card at 640×360 (clean capture, Phase 2 checkpoint `97a38f5`):

![Storybook boot title card: Pocket Workshop, Signal Garden, Foundation preview](https://github.com/user-attachments/assets/d9b14597-08a0-4b9a-b550-e82e95f085d6)

Windowed 1280×720 client after pressing `F11` on Windows (Phase 2 checkpoint `97a38f5`):

![Windowed Pocket Workshop client after F11](https://github.com/user-attachments/assets/fddedd43-72cd-497c-9bd2-fce82efad362)

Original seed/sprout app icon preview at 8× (Phase 2 checkpoint `97a38f5`):

![Seed and sprout app icon preview](https://github.com/user-attachments/assets/0288bd6b-b0ba-48d2-a6ec-7c5bc3d45b02)

Android debug build booting the foundation card in landscape, immersive fullscreen (Phase 3 checkpoint `cc9d7fa`):

![Android debug build booting the foundation card in landscape](https://github.com/user-attachments/assets/739cd58e-5a26-48a6-abff-67e66b8a6690)

## Review

- **Verdict:** `PASS`
- **Rounds:** 2 (Round 1 `PASS WITH FINDINGS`: 1 Medium, 3 Low; all fixed in Phase R1; Round 2 delta re-review: all four fixed, 0 new findings)
- **Fixed:** 4 findings
- **Accepted/deferred:** 0 (see [`review.md`](conductor/archive/20261221-bootstrap-godot-foundation/review.md))

## Deviations and risks

- **Android preset uses Godot's Gradle build** (`min_sdk="29"`) because the prebuilt Godot 4.8 Android template pins minSdk 24; CI provisions JDK 21, Android SDK packages (platform 36, build-tools 36.1.0, NDK 29.0.14206865, CMake 3.22.1), and a generated debug keystore. Gradle build is slower than the prebuilt template path.
- **Fresh-clone exports need output directories created first** because Godot aborts when the target folder is absent. CI creates `build/windows` and `build/android` explicitly, and README documents the same commands.
- **Foundation preview only:** gameplay, cards, saving, audio, and the future `v*` tag release workflow are intentionally out of scope.
- **Local `.mono` Godot was replaced with standard Godot 4.8** for this GDScript-only project; no `.NET` runtime is required.

## Follow-ups

- The remaining MVP roadmap items RM-2 through RM-8 are tracked in [`conductor/roadmap.md`](conductor/roadmap.md); the `v*` tag release workflow is planned for RM-8.

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No migrations or persistent data exist yet; reverting the merge restores the pre-foundation docs-only repository. Any local `build/` outputs are ignored and can be deleted.
