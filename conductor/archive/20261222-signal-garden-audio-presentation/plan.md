# Apply the final garden presentation and synthesized audio kit — Implementation Plan

> **Branch:** `feat/20261222-signal-garden-audio-presentation`
> **Base:** `main` @ `fd2fc3db53124ee6115dcf70a914d6a9744dea40`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Original audio kit and provenance

- **Goal:** Eight 16-bit mono SFX files and one looping ambient OGG exist,
  regenerate from a committed local synthesis script, pass validation tests,
  and are recorded in credits/tech-stack.
- **Depends on:** none
- **Covers:** FR-1, FR-2, FR-3, FR-4, NFR-1, NFR-2, NFR-6, NFR-7, AC-1, AC-2, AC-3
- **Touches:** `tools/audio/**`, `assets/audio/**`, `export_presets.cfg`, `tests/test_audio_kit.gd`, `tests/test_export_presets.gd`, `CREDITS.md`, `conductor/tech-stack.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P1.T1: Build the reproducible local audio synthesis script and generate all nine assets** — covers: FR-1, FR-2, FR-3, NFR-1, NFR-2
- [x] **P1.T2: Add audio asset validation and export-hygiene tests; exclude `tools/` from exports** — covers: FR-1, FR-2, NFR-2, NFR-6
- [x] **P1.T3: Record audio provenance in `CREDITS.md` and update the audio pipeline in `tech-stack.md`** — covers: FR-4, NFR-1, NFR-7, AC-3

**Result:** verified
**Checkpoint:** 0039d70
**Evidence:** conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-1.md
**Note:** AC-3's `CREDITS.md` portion is verified in this phase; the `conductor/tech-stack.md` audio-pipeline update is deferred to the primary doc sync before review per the state-ownership guard and is covered with FR-19 in Phase 4.

## Phase 2: AudioDirector cue playback, ambient and pulse hum

- **Goal:** `AudioDirector` plays all eight SFX cues, loops the soft ambient
  track and controls a single pulse-hum loop; gameplay/UI events map to the
  right cues with clean lifecycle, covered by tests.
- **Depends on:** Phase 1
- **Covers:** FR-5, FR-6, FR-7, FR-8, FR-9, FR-10, NFR-2, NFR-3, NFR-4, AC-4, AC-5, AC-6, AC-7, AC-8
- **Touches:** `autoload/audio_director.gd`, `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/garden_shed_page.gd`, `games/signal_garden/ui/postcards_page.gd`, `tests/test_audio_director.gd`, `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified

- [x] **P2.T1: Extend `AudioDirector` with cue catalog/voice pool, looping ambient player and single pulse-hum API** - covers: FR-5, FR-6, FR-7, NFR-2, NFR-3
- [x] **P2.T2: Wire gameplay/UI cue events and ambient/pulse lifecycle across play, Garden Shed and Postcards** - covers: FR-6, FR-7, FR-8, FR-9, NFR-4
- [x] **P2.T3: Add AudioDirector tests for cue playback, unknown/missing cues, ambient gain/loop/stop, pulse-hum lifecycle and headless safety** - covers: FR-10, AC-4, AC-5, AC-6, AC-8
- [x] **P2.T4: Add scene/page tests for cue event mapping, bloom deduplication, newly-completed-only card completion, no slider-drag clicks and pulse stop paths** - covers: FR-8, FR-9, FR-10, AC-7

**Result:** verified
**Checkpoint:** 9cf9263
**Evidence:** conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-2.md
**Note:** Ambient bed is trimmed by `-6.0 dB` on the Ambient bus above the `-10 dBFS` asset master. No gate-toggle action exists in the current controller/board/UI; `valve_toggle` covers valve open/close and filter switch only.

## Phase 3: Final px wordmark, icon, splash and recipe audit

- **Goal:** A bespoke `px` wordmark, final 64x64 app icon, final 256x144 boot
  splash and audited recipes/renders are committed, palette-compliant and
  tested.
- **Depends on:** none
- **Covers:** FR-11, FR-12, FR-13, FR-4, NFR-5, AC-9
- **Touches:** `art/recipes/ui/ui_wordmark_pocket_workshop.px.json`, `art/recipes/brand/app_icon.px.json`, `art/recipes/brand/boot_splash.px.json`, `art/recipes/**`, `assets/art/ui/ui_wordmark_pocket_workshop.png`, `assets/art/brand/app_icon.png`, `assets/art/brand/boot_splash.png`, `assets/art/**`, `tests/test_brand_presentation.gd`, `tests/test_sg_art_contract.gd`, `CREDITS.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P3.T1: Author the `px` wordmark recipe, validate/render it to `assets/art/ui/ui_wordmark_pocket_workshop.png`, and add palette/asset tests** - covers: FR-11, NFR-5
- [x] **P3.T2: Finalize and render the app icon and boot splash recipes from the wordmark/seed-sprout motif** - covers: FR-12, NFR-5
- [x] **P3.T3: Audit existing `px` recipes, make targeted recipe-first polish, re-render changed pieces, and update brand tests and `CREDITS.md` art descriptions** - covers: FR-13, FR-4, AC-9

**Result:** verified
**Checkpoint:** 0fb5ea6
**Evidence:** conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-3.md
**Note:** Wordmark is 208x32 (11 palette colors), final app icon 64x64 (13 colors), final boot splash 256x144 (16 colors); all 71 recipes audited with px_validate and px_render_diff, 68 unchanged.

## Phase 4: Final garden presentation and RM-6 UI/UX debt fixes

- **Goal:** The wordmark appears on the pause page, the 8-tile tray fits the
  viewport, hint state clears across tabs, legacy Sandbox keys are gone,
  empty-Clear copy is clear, and docs/evidence/exports are complete.
- **Depends on:** Phase 2, Phase 3
- **Covers:** FR-14, FR-15, FR-16, FR-17, FR-18, FR-19, NFR-4, NFR-6, AC-10, AC-11, AC-12, AC-13, AC-14, AC-15
- **Touches:** `games/signal_garden/ui/garden_shed_page.gd`, `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/play_controller.gd`, `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `README.md`, `CHANGELOG.md`, `CREDITS.md`, `conductor/tech-stack.md`, `tests/test_garden_shed_page.gd`, `tests/test_sg_play_scene.gd`, `tests/test_sg_play_controller.gd`, `tests/test_brand_presentation.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified

- [x] **P4.T1: Show the wordmark in the Garden Shed/pause header alongside readable page text, add tests and capture visual evidence** - covers: FR-14, NFR-4, AC-10
- [x] **P4.T2: Fix the 8-tile tray overflow while preserving 44x44 targets, add layout/focus regression tests and capture visual evidence** - covers: FR-15, NFR-4, AC-11
- [x] **P4.T3: Clear hint-open state centrally when switching Cards -> Sandbox, remove redundant scene-only handling, and add controller/scene regression tests** - covers: FR-16, AC-12
- [x] **P4.T4: Remove unused `SG_LABEL_SANDBOX_TITLE`/`SG_LABEL_SANDBOX_BODY` keys/constants/translation entries and add clear-specific empty-Clear Sandbox result copy with tests** - covers: FR-17, FR-18, NFR-4, AC-13, AC-14
- [x] **P4.T5: Update `README.md`, `CHANGELOG.md`, `tech-stack.md` and `CREDITS.md` for final audio/art/presentation and note the deferred profile-write debt** - covers: FR-19, AC-15
- [x] **P4.T6: Capture visual evidence for Cards 8-tile tray, Sandbox, Garden Shed wordmark, Postcards and icon/splash; collect audio measurements and record the human listening exception** - covers: FR-19, NFR-2, NFR-4, AC-15
- [x] **P4.T7: Run Windows release and Android debug exports; verify audio/art assets are packaged and `tools/`/recipes are excluded** - covers: NFR-6, AC-15

**Result:** verified
**Checkpoint:** bba685b
**Evidence:** conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-4.md
**Note:** Wordmark in Garden Shed header, 8-tile tray fits 376x56 panel with 44x44 slots, hint clears centrally, legacy Sandbox keys removed, clear-specific empty-Clear copy added, visual/audio evidence and exports recorded; tech-stack update deferred to primary doc sync; human listening remains manual exception.

## Phase R1: Review Fixes

- **Goal:** Resolve review findings F1-F4: fix `StorybookPanel` 9-slice corner-dot stretching behind the wordmark/header and Postcards title, correct stale CHANGELOG doc-sync text and README `valve_toggle` wording, and strengthen bloom cue deduplication coverage end to end.
- **Depends on:** Phase 4
- **Covers:** F1, F2, F3, F4
- **Touches:** `common/ui/storybook_theme.tres`, `tests/test_sg_theme_contract.gd`, `CHANGELOG.md`, `README.md`, `tests/test_sg_play_scene.gd`, `conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-R1.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** aa21515
- **Evidence:** conductor/tracks/20261222-signal-garden-audio-presentation/verification/phase-R1.md

- [x] **R1.T1: Fix StorybookPanel corner-dot stretch and add theme/visual regression coverage** - covers: F1
  - [x] **R1.T1.1: Set `StyleBoxTexture_yi4d0` texture margins to 17.0 so gold corner dots stay unstretched, add a theme contract regression assertion, and capture updated Garden Shed/Postcards visuals**
- [x] **R1.T2: Correct stale documentation and add end-to-end same-tick multi-bloom cue coverage** - covers: F2, F3, F4
  - [x] **R1.T2.1: Fix CHANGELOG doc-sync note and README `valve_toggle` wording, add a two-flower same-tick bloom test asserting one `bloom` cue, run the full gate, and record evidence in `verification/phase-R1.md`**

**Note:** F1-F4 resolved and independently verified; `verification/phase-4.md:77` residual gate-toggle wording deferred to primary post-review doc sync.
