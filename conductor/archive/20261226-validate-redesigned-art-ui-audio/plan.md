# Validate the redesigned art, UI, and audio with automated gates, human listening, and playtest — Implementation Plan

> **Branch:** `chore/20261226-validate-redesigned-art-ui-audio`
> **Base:** `main` @ `38ceb6df37d8004872e9688464e2a2fe38251112`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Full Automated Matrix, Package Audit & `docs/RELEASE.md` Gate Packet

- **Goal:** Execute every automated static, test/coverage, audio DSP, import, smoke, export, and package-content gate on `main` (`38ceb6d`), and update `docs/RELEASE.md` with the measured results, artifact sizes/SHA-256 hashes, and pending human-only signoff packet.
- **Depends on:** none
- **Covers:** FR-1, FR-2, FR-6, NFR-1, NFR-2, NFR-4, AC-1, AC-2, AC-6
- **Touches:** `docs/RELEASE.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && python tools/audio/synth_audio.py --verify && C:\Godot\godot_console.exe --headless --path . --import && C:\Godot\godot_console.exe --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** ea9adca
- **Evidence:** conductor/tracks/20261226-validate-redesigned-art-ui-audio/verification/phase-1.md

- [x] **P1.T1: Run full automated quality and audio DSP gates** — covers: FR-1, NFR-4, AC-1
  - [x] **P1.T1.1: Run `gd-tools check --skip-test`, `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`, `C:\Godot\godot_console.exe --headless --path . --import`, and `--quit-after 2`, recording exact test/coverage metrics**
  - [x] **P1.T1.2: Run `python tools/audio/synth_audio.py --verify` and record all per-asset DSP measurements and exit status**
- [x] **P1.T2: Export fresh Windows & Android builds and audit packages** — covers: FR-2, NFR-4, AC-2
  - [x] **P1.T2.1: Run synchronous `C:\Godot\godot_console.exe` Windows Desktop release and Android debug APK exports; verify fresh timestamps, non-zero sizes, and SHA-256 hashes**
  - [x] **P1.T2.2: Inspect both exported packages (EXE/PCK contents & APK zip contents) to confirm required runtime assets are present and dev/secret paths (`tests/`, `conductor/`, `tools/`, `art/recipes/`, `addons/gd-tools-*`, keystores) are absent**
- [x] **P1.T3: Update `docs/RELEASE.md` gate table and pending human-only signoff packet** — covers: FR-6, NFR-1, NFR-2, AC-6
  - [x] **P1.T3.1: Record validated gate metrics, artifact sizes/SHA-256 hashes, and crisp audio/Android/playtest signoff checklists while keeping all 5 human-only rows explicitly `Not performed; pending` and confirming `docs/PLAYTEST.md` remains blank**

## Phase 2: Cross-Screen `640×360` Visual Matrix, Doc Reconciliation & Evaluation Addendum

- **Goal:** Capture and visually inspect a fresh `640×360` OpenGL3 screenshot matrix across every redesigned screen and accessibility/l10n state, stage curated PR media, reconcile stale v0.1.0 docs, append the post-RM-10..RM-13 addendum to `docs/ART_SOUND_EVALUATION.md`, and flag any newly discovered findings as follow-ups.
- **Depends on:** Phase 1
- **Covers:** FR-3, FR-4, FR-5, FR-7, NFR-1, NFR-2, NFR-3, NFR-4, AC-3, AC-4, AC-5, AC-7
- **Touches:** `README.md`, `docs/releases/v0.1.0.md`, `docs/ART_SOUND_EVALUATION.md`, `CHANGELOG.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && C:\Godot\godot_console.exe --headless --path . --import && C:\Godot\godot_console.exe --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 8bb9265
- **Evidence:** conductor/tracks/20261226-validate-redesigned-art-ui-audio/verification/phase-2.md

- [x] **P2.T1: Capture and inspect the full `640×360` OpenGL3 visual matrix** — covers: FR-3, NFR-3, AC-3
  - [x] **P2.T1.1: Using a temporary script outside `res://` and a temp profile path, render fresh `640×360` OpenGL3 captures under `.conductor/evidence/rm14-phase-2/` covering Cards (`2×` starter & `1×` Card 20 `7×7`), playback, completion banner, Sandbox, Seed Note hint, Garden Shed, Reset confirm, Postcards (unlocked, mixed locked/unlocked, scrolled `grand_bloom`), Error Queue, `+30%` pseudo-l10n, Reduced Motion, and Signal Labels**
  - [x] **P2.T1.2: Directly inspect every rendered PNG for pixel crispness, ligature-free text, zero overlap/clipping, custom chrome, and accessibility cues; record findings (without mutating runtime code) and copy curated PNGs into `.conductor/media/20261226-validate-redesigned-art-ui-audio/`**
- [x] **P2.T2: Append post-redesign status addendum to `docs/ART_SOUND_EVALUATION.md`** — covers: FR-5, NFR-1, AC-5
  - [x] **P2.T2.1: Add a dated `2026-12-26` RM-10..RM-13 closure addendum summarizing resolved P0/P1 pixel-art, UI/UX, and audio findings plus remaining open/deferred items (`RM-15`, RM-13 Low debt, any new RM-14 observations)**
- [x] **P2.T3: Reconcile stale v0.1.0 docs and log `RM-14` in `CHANGELOG.md`** — covers: FR-4, FR-7, NFR-1, NFR-2, NFR-4, AC-4, AC-7
  - [x] **P2.T3.1: Update stale test counts, coverage, 24.0 s ambience / 2.0 s pulse hum, Hero Garden + Workbench layout, deterministic `96×64` postcards, refreshed icon/brand/wordmark, retired `seed_sprout_motif`, and fresh artifact sizes in `README.md` and `docs/releases/v0.1.0.md` (keeping human-only checks `pending`)**
  - [x] **P2.T3.2: Add the `RM-14` bullet under `## [0.1.0] - 2026-12-22` in `CHANGELOG.md` (no `## [Unreleased]`), verify `tests/test_release_workflow.gd` passes, and report any newly discovered out-of-scope defects for `conductor-roadmap` follow-up capture**
