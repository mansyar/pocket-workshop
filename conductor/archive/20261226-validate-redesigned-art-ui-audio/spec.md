# Validate the redesigned art, UI, and audio with automated gates, human listening, and playtest — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Run a comprehensive post-redesign validation sweep on `main` after RM-10 (`20261225-hero-board-play-ui-redesign`), RM-11 (`20261226-audio-kit-runtime-upgrade`), RM-12 (`20261226-icon-brand-art-refresh`), and RM-13 (`20261226-postcard-storybook-vignettes`). Execute the full automated quality matrix (format, lint, tests + coverage, audio DSP `--verify`, synchronous console Godot import/smoke, Windows release & Android debug exports + package inspection), capture and visually inspect a fresh `640×360` OpenGL3 screenshot matrix across every redesigned screen and accessibility state, reconcile stale v0.1.0 stats/descriptions in repo docs, record any new findings as follow-up roadmap items (`RM-<n>`), and prepare a crisp pending human-only signoff packet (audio listening & feel, physical Android 10+ arm64 QA, and 5-tester external playtest) without modifying game code/assets or falsely claiming human checks passed.

## Problem / Motivation

RM-10 through RM-13 were each verified on their own branches, but several cross-cutting checks and user-facing docs have not been reconciled on the integrated `main` branch:

- `README.md` and `docs/releases/v0.1.0.md` still cite pre-redesign figures (`438` tests, `92.4%`/`83.1%` coverage, `16-second` ambient loop, retired `seed_sprout_motif`, old EXE/APK sizes, and `"no postcard illustration redesign in scope"`).
- `docs/ART_SOUND_EVALUATION.md` has no post-RM-10..RM-13 status addendum summarizing what landed versus what remains open/deferred.
- No single integrated `640×360` visual capture pass exists on `main` covering all redesigned screens together (Cards, Sandbox, Garden Shed, Postcards, Seed Note hint, Completion, Error Queue, `+30%` pseudo-l10n, Reduced Motion, Signal Labels) alongside current Windows/Android export package inspection and `synth_audio.py --verify`.
- Human-only signoffs (`docs/RELEASE.md`, `docs/PLAYTEST.md`) remain pending and need a clear, build-referenced verification packet tied to the exact post-redesign commit.

## Goals & Success Metrics

- **Goal:** Confirm that the integrated post-redesign `main` build passes every automated art, UI, audio, test, import, smoke, export, and packaging gate, with accurate documentation and a ready-to-execute human signoff packet.
- **Metric:** 100% of automated gates exit `0` on `main` with coverage `>= 80%` line / `>= 70%` branch; all `640×360` visual matrix captures are inspected with findings recorded; Windows and Android artifact contents & SHA-256 hashes are verified; zero game code or asset modifications; zero human-only checks falsely marked complete.

## Scope

### In Scope

- Run full automated quality gates on current `main` (`38ceb6d`): `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `python tools/audio/synth_audio.py --verify`, and synchronous `C:\Godot\godot_console.exe` import and `--quit-after 2` smoke boot.
- Export fresh Windows Desktop release (`build/windows/PocketWorkshop.exe`) and Android debug (`build/android/PocketWorkshop-debug.apk`) artifacts, record non-zero byte sizes and SHA-256 hashes, and inspect both packages for required runtime inclusions (cards, postcards, compiled translations, 9 audio assets, brand icon/splash/wordmark, theme, art) and forbidden exclusions (`tests/`, `conductor/`, `tools/`, `art/recipes/`, `addons/gd-tools-*`, keystores/secrets).
- Capture and directly visually inspect a fresh `640×360` OpenGL3 screenshot matrix on current `main` covering:
  - Cards main play (`4×3` / `2×` scale and `7×7` Card 20 / `1×` scale), active playback tick, and completion banner
  - Sandbox free play (4-seed / 8-tile tray)
  - Seed Note hint overlay
  - Garden Shed settings (audio sliders, toggles, wordmark, keyboard shortcuts legend) & destructive Reset Progress confirmation dialog
  - Postcards scrapbook (unlocked top, mixed locked/unlocked alignment, scrolled `crossroads` / `grand_bloom`)
  - Error Queue overlay
  - Accessibility & l10n states: `+30%` pseudo-l10n / 16-word wrap, Reduced Motion on, Signal Labels on
  - Staged curated media under `.conductor/media/20261226-validate-redesigned-art-ui-audio/` for PR attachment.
- Reconcile stale pre-redesign facts in `README.md`, `docs/releases/v0.1.0.md`, `docs/RELEASE.md`, and `CHANGELOG.md` (under `## [0.1.0] - 2026-12-22`, never adding `## [Unreleased]`), keeping `tests/test_release_workflow.gd` passing.
- Add a concise post-redesign status addendum to `docs/ART_SOUND_EVALUATION.md` grading RM-10..RM-13 closure against the original audit items and listing remaining open/deferred items (`RM-15`, RM-13 Low debt, etc.).
- Refresh the pending human-only signoff packet in `docs/RELEASE.md` (and verify `docs/PLAYTEST.md` slots remain blank/pending) referencing the exact validated build hashes, Android/Windows install commands, and structured listening/device/playtest checklists — keeping every human-only status explicitly `Not performed; pending`.
- Record any newly discovered art, UI, or audio defects (or confirmed cross-screen polish gaps) as `conductor-roadmap` follow-up items (`RM-<n>`) rather than modifying game code/assets.

### Out of Scope

- Modifying any `games/**`, `autoload/**`, `common/**`, `art/recipes/**`, `assets/**`, `tools/audio/synth_audio.py`, or `export_presets.cfg` files (validation + docs only).
- Performing, simulating, or marking complete any human-only check: human audio listening/feel, physical Android 10+ arm64 device QA, 5-tester external playtest, Android release signing, or release-owner tag approval.
- Pushing a `v*` release tag or publishing a GitHub Release.
- Changing save schema (`schema_version` stays `1`) or editing archived tracks.
- Running `RM-15` (palette expansion / larger-tile art direction evaluation).

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Execute and record the full automated verification suite (`gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `python tools/audio/synth_audio.py --verify`, `C:\Godot\godot_console.exe --headless --path . --import`, and `--quit-after 2`) on the integrated `main` baseline. | must |
| FR-2 | Export fresh Windows release and Android debug builds synchronously via `C:\Godot\godot_console.exe`, verify file sizes and SHA-256 hashes, and inspect both package contents for required runtime inclusions and forbidden dev/secret exclusions. | must |
| FR-3 | Capture and directly visually inspect a fresh `640×360` OpenGL3 screenshot matrix across all redesigned screens (Cards `2×` & `1×`, playback, completion, Sandbox, Seed Note, Garden Shed, Reset confirm, Postcards unlocked/mixed/scrolled, Error Queue, `+30%` pseudo-l10n, Reduced Motion, Signal Labels), staging curated PNGs under `.conductor/media/20261226-validate-redesigned-art-ui-audio/`. | must |
| FR-4 | Reconcile stale v0.1.0 documentation in `README.md` and `docs/releases/v0.1.0.md` (test count, coverage, 24.0 s ambience / 2.0 s pulse hum, refreshed icon/brand/wordmark, retired `seed_sprout_motif`, Hero Garden + Workbench layout, deterministic `96×64` postcard vignettes, and fresh artifact sizes) without breaking `tests/test_release_workflow.gd`. | must |
| FR-5 | Append a dated post-redesign status addendum to `docs/ART_SOUND_EVALUATION.md` mapping RM-10..RM-13 outcomes against the audit's top P0/P1 findings and explicitly listing remaining open/deferred items. | must |
| FR-6 | Update `docs/RELEASE.md` with the validated automated-gate results, artifact sizes/SHA-256 hashes, and a crisp human-only signoff packet (audio listening, physical Android 10+ QA, 5-tester playtest) while keeping all human-only statuses explicitly `Not performed; pending` and `docs/PLAYTEST.md` tester slots blank. | must |
| FR-7 | Add a dated `2026-12-26 (RM-14)` summary entry under `## [0.1.0] - 2026-12-22` in `CHANGELOG.md` (no `## [Unreleased]`) if docs/validation warrant noting, and capture any newly discovered defects or polish gaps as `conductor-roadmap` follow-up items (`RM-<n>`). | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | **Zero runtime mutation:** No code, scene, art, audio, shader, translation, or export-preset files may be modified by this track; `git diff --name-only <base_sha>..HEAD` touches only documentation (`README.md`, `CHANGELOG.md`, `docs/**`) and `conductor/**`. |
| NFR-2 | **Honesty of manual checks:** No human-only signoff (`audio listening`, `5-tester playtest`, `physical Android QA`, `release signing`, `tag approval`) may be marked passed, complete, or inferred from automated metrics. |
| NFR-3 | **Temporary capture hygiene:** All temporary Godot capture scripts must live outside `res://` (e.g., `$env:TEMP`) so `gd-tools test --coverage` never scans them, and use a temp profile path so `user://profile.json` is never modified. |
| NFR-4 | **Quality & CI gates:** `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (including `tests/test_release_workflow.gd` and `tests/test_export_presets.gd`), headless import, smoke boot, and Windows/Android exports all exit `0`. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Phase 1 evidence records exit `0` for format/lint, full `gd-tools` test + coverage (`>= 80%`/`>= 70%`), `python tools/audio/synth_audio.py --verify`, synchronous Godot console import, and smoke boot, with exact measured metrics. | FR-1, NFR-4 |
| AC-2 | Fresh `build/windows/PocketWorkshop.exe` and `build/android/PocketWorkshop-debug.apk` exports exist with recorded sizes, SHA-256 hashes, and verified inclusion/exclusion inspection logs (zero forbidden dev/secret files, all required runtime assets present). | FR-2, NFR-4 |
| AC-3 | Complete `640×360` OpenGL3 visual matrix PNGs are captured under `.conductor/evidence/rm14-phase-2/`, directly inspected with per-screen pass/defect notes, and curated shots are staged under `.conductor/media/20261226-validate-redesigned-art-ui-audio/` for PR attachment. | FR-3, NFR-3 |
| AC-4 | `README.md` and `docs/releases/v0.1.0.md` contain no stale `438` tests, `92.4%`/`83.1%`, `16-second` ambience, `seed_sprout_motif`, or `"no postcard illustration redesign in scope"` claims; `tests/test_release_workflow.gd` exits `0`. | FR-4, NFR-4 |
| AC-5 | `docs/ART_SOUND_EVALUATION.md` includes a dated post-RM-10..RM-13 status addendum covering pixel art, UI/UX, and audio closure plus remaining open/deferred items. | FR-5 |
| AC-6 | `docs/RELEASE.md` records the fresh automated gate table, artifact hashes, and pending human-only signoff table; all 5 human-only rows remain `Not performed; pending` and all 5 `docs/PLAYTEST.md` tester rows remain `Not yet performed`. | FR-6, NFR-2 |
| AC-7 | Any new visual/audio/doc defect found during inspection is logged cleanly as a `conductor-roadmap` follow-up (`RM-<n>`) with `origin`, and `git diff --name-only <base_sha>..HEAD` confirms zero changes outside docs & `conductor/`. | FR-7, NFR-1 |

## Edge Cases

- Windows `godot` GUI binary returns immediately without waiting for import/export completion; all headless Godot verification and export commands must invoke `C:\Godot\godot_console.exe` synchronously.
- `build/windows/package-check/` or prior APK/EXE artifacts may exist from earlier tracks; verify timestamps and regenerate both builds cleanly before recording sizes/SHA-256 hashes.
- Pre-existing `.conductor/evidence/art-polish/capture.gd` may appear in `gd-tools` uncovered output and Godot prints a pre-existing headless exit warning (`4 ObjectDB instances / 2 resources`); document honestly without altering runtime code.
- If a genuine Critical/High defect is discovered in game code during validation, halt and report it so it can be fixed on a dedicated bug track rather than silently editing runtime code inside RM-14.

## Dependencies

- **Tracks:** `20261225-hero-board-play-ui-redesign` (`RM-10`, merged), `20261226-audio-kit-runtime-upgrade` (`RM-11`, merged), `20261226-icon-brand-art-refresh` (`RM-12`, merged), `20261226-postcard-storybook-vignettes` (`RM-13`, merged).
- **External:** None required for automated phases (`python 3.13` with `numpy`/`scipy`, `ffmpeg`, `gd-tools`, Godot `4.8.stable`, Android SDK/JDK 21 are already installed). Physical Android 10+ device, human ears, and 5 external testers are explicitly out-of-band human-only signoffs.

## Open Questions & Assumptions

- **Assumption:** `v0.1.0` stays the current version (no version bump, no `## [Unreleased]` section, no tag push in this track).
- **Assumption:** Release-notes updates in `docs/releases/v0.1.0.md` reflect the validated pre-tag `v0.1.0` build state cleanly; exact release-tag commit SHA is filled only when the release owner tags.
- **Assumption:** `docs/PLAYTEST.md` already matches the 15-minute protocol cleanly and stays unchanged unless a stale reference (like pre-redesign UI wording) is spotted during Phase 2 doc reconciliation.

## References

- `docs/ART_SOUND_EVALUATION.md`
- `docs/PLAYTEST.md`
- `docs/RELEASE.md`
- `docs/releases/v0.1.0.md`
- `README.md`
- `CHANGELOG.md`
- `tools/audio/synth_audio.py`
- `tests/test_release_workflow.gd`
- `tests/test_export_presets.gd`
