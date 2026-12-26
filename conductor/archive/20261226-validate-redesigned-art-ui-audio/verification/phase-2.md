# Phase 2 Verification — Cross-Screen `640×360` Visual Matrix, Doc Reconciliation & Evaluation Addendum

- **Track:** `20261226-validate-redesigned-art-ui-audio` — Validate the redesigned art, UI, and audio with automated gates, human listening, and playtest
- **Phase:** `2` — Cross-Screen `640×360` Visual Matrix, Doc Reconciliation & Evaluation Addendum
- **Date:** `2026-12-26`
- **Branch:** `chore/20261226-validate-redesigned-art-ui-audio`
- **Base commit (phase base):** `5a02d74405d40ee60baccb98fe73901ebba7640b`
- **Task commits:**
  - `7e523db33dc628955bbde1c253ab8c206333900f` — `docs(eval): append RM-10..RM-13 post-redesign status addendum` (`docs/ART_SOUND_EVALUATION.md`)
  - `8013ffe780334d610a684be8221879b496a85d3a` — `docs(release): reconcile README, v0.1.0 notes, and CHANGELOG for RM-14` (`README.md`, `docs/releases/v0.1.0.md`, `CHANGELOG.md`)
- **Head commit:** `8013ffe780334d610a684be8221879b496a85d3a`
- **Result:** `verified`

## Commands & Results

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| visual matrix capture | `C:\Godot\godot_console.exe --path . --rendering-driver opengl3 --windowed --resolution 640x360 --script C:/Users/Ansyar/AppData/Local/Temp/capture_rm14.gd` | `0` | All 15 `640×360` PNGs captured under `.conductor/evidence/rm14-phase-2/` with `err=0` and zero script errors on final run; temp script outside `res://`; temp profile/card files cleaned up on exit. |
| retired boot path check | `Test-Path art/recipes/boot, assets/art/boot` | `0` | `False`, `False` — `seed_sprout_motif` directories confirmed deleted from disk. |
| stale claim sweep | `Select-String -Path README.md, docs/releases/v0.1.0.md -Pattern ...` | `0` | Zero stale `438`, `92.4`, `83.1`, `16-second`, `no postcard illustration redesign`, `105,324,672`, `78,695,893`, or `## [Unreleased]` hits; remaining `boot`/`seed_sprout_motif` mentions explicitly state retirement. |
| static (format + lint) | `gd-tools check --skip-test` | `0` | `[OK] No lint issues found.`, `[OK] format: passed`, `[OK] lint: passed`, `[OK] All checks passed.` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `473/473` passed, `0` failed, `0` skipped (`32.86s`); **92.7% lines** (threshold `80%`), **83.5% branches** (threshold `70%`). Artifact: `.gd-tools/artifacts/3553f90fa70c422592041dad08f7d112/artifacts.json` (includes `test_export_presets` and `test_release_workflow`). |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | `0` | Clean filesystem scan and script-class registration. |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | `0` | Clean exit `0`; pre-existing forced-exit cleanup notice only (`4 ObjectDB instances leaked`, `2 resources still in use at exit`). |

## Per-PNG Visual Inspection (`640×360` OpenGL3)

Every PNG under `.conductor/evidence/rm14-phase-2/` was inspected directly with `read_file`.

| # | File | Screen / State | Verdict | Inspection Notes |
| --- | --- | --- | --- | --- |
| 1 | `01_cards_starter_2x_640x360.png` | Card 1 (`4×3`, `2×` scale) | **Pass** | Crisp `2×` (`64×64`) starter board inside left Hero Garden (`312×328`); warm desk backdrop; clean 5 px rounded 9-slice panels; crisp `sg_locked_marker` padlock; ligature-free `"flower"`; clean `Grow` button 9-slice; icon-backed `Undo`/`Reset`/`Hint`. |
| 2 | `02_cards_card20_1x_640x360.png` | Card 20 (`7×7`, `1×` scale, 8-tile tray) | **Pass** | Exact `1×` (`32×32`) tiles with sharp 1 px outlines; all 8 tile types clearly distinguishable (`straight`, `elbow`, `splitter`, `bridge`, `valve`, `delay`, `filter`, `gate`); zero checkerboard noise on `filter`; strong `sg_source_light` sel-out contrast; `2×4` tray cleanly spaced (`>= 4 px` gaps). |
| 3 | `03_cards_playback_640x360.png` | Card 1 solved, tick 2 playback | **Pass** | Blue water droplet pulses travel crisply along horizontal `2×` conduit; status strip shows `"Growing..."`; primary button reads `"Pause"`; yellow selection marker cleanly anchored on top-left corner of `(2, 1)`. |
| 4 | `04_cards_completion_640x360.png` | Card 1 solved & completed | **Pass with observation** | Crisp bloomed terracotta flower; `"Every flower is glowing."` ligature-free; `"In full bloom"` header and Postcards/Next Card buttons crisp; `TrayPanel` cleanly hidden. **Finding #1 (Medium):** `CompletionPostcardSavedLabel` (`"Postcard saved"`) is invisible because `clip_text = true` + `SIZE_SHRINK_END` with no `custom_minimum_size.x` beside `CompletionTitle`'s `SIZE_EXPAND_FILL` collapses it to `0 px`. |
| 5 | `05_sandbox_640x360.png` | Sandbox (`crossroads` seed) | **Pass** | Green `SandboxPanel` frame active; 8-tile tray cleanly laid out; `Clear`, `Undo`, and `Grow` visible with zero clipping; `"filter"` renders cleanly without ligature bug. |
| 6 | `06_seed_note_hint_640x360.png` | Seed Note hint overlay (Card 1) | **Pass** | Compact `320×176` `SeedNotePanel` with clean 9-slice corners (zero smeared tape/leaf); crisp `2×` (`64×64`) straight tile pictogram; `"flat"` renders ligature-free; `Close` button well-padded. |
| 7 | `07_garden_shed_640x360.png` | Garden Shed settings | **Pass with minor observation** | Chunky carved `ui_wordmark_pocket_workshop` (no center-dot artifact); aligned `116 px` audio sliders with custom `px` tracks/thumbs; custom toggles with `○`/`✓` non-color cues; `"Borderless"` unclipped; full keyboard shortcuts legend visible. **Finding #4 (Low):** `"Show signal labels"` wraps onto 2 lines, making vertical spacing above `"Display"` slightly tight. |
| 8 | `08_garden_shed_reset_confirm_640x360.png` | Reset progress confirm dialog | **Pass** | `0.70` dim backdrop; crisp focus ring on `Cancel`; warm terracotta `DestructiveButton` for `"Reset progress"`; clean 9-slice modal corners. |
| 9 | `09_postcards_unlocked_640x360.png` | Postcards scrapbook (all unlocked, top) | **Pass with noted debt** | Zero `"No load issues to review."` debug leak; custom storybook `VScrollBar`; 3 full rows fit cleanly; crisp `96×64` `1:1` vignettes. **Existing RM-13 Low debt:** `single_flow` vignettes (`First sprout`, `Open valve`) display vertical default tile orientation between horizontal source and flower. |
| 10 | `10_postcards_mixed_locked_640x360.png` | Postcards mixed unlocked/locked (`01`/`03` vs `02`) | **Pass** | `ui_stamp_locked.png` centered cleanly in `96×64` locked row; `"Still growing"` hides title/Big Idea; unlocked and locked text columns share exact horizontal alignment (`x = 108 px`). |
| 11 | `11_postcards_scrolled_grand_bloom_640x360.png` | Postcards scrolled to bottom | **Pass** | Custom `VScrollBar` thumb cleanly at bottom; `Crossed wires`, `Clockwork garden`, and `Grand bloom` vignettes render crisp at `1:1`; 2-line Big Idea wrap on `Grand bloom` fits comfortably inside row bounds. |
| 12 | `12_error_queue_640x360.png` | Error Queue overlay (2 bad temp cards) | **Pass with minor observation** | Clean `ErrorPanel` 9-slice (no smeared red dashes); wrapped text with zero mid-word truncation; `Prev`/`Next` queue buttons and `"Load issue 1 of 2"` indicator work cleanly; clear `Continue` CTA. **Finding #5 (Low):** summary and per-entry detail repeat similar wording on multi-card failure. |
| 13 | `13_cards_signal_labels_640x360.png` | Card 10 tick 1, Signal Labels ON | **Pass with minor observation** | Crisp `Water` and `Light` icon+text badges clamped inside board bounds and non-overlapping with each other. **Finding #3 (Low):** on `2×` scale, the upper `Light` badge overlays most of `sg_source_water` at `(2, 0)` during tick 1. |
| 14 | `14_cards_reduced_motion_640x360.png` | Card 1 completed, Reduced Motion ON | **Pass** | Instant bloom settled cleanly (`has_flourish=false`); zero motion/flourish artifacts; matches completion state (`04`, including Finding #1). |
| 15 | `15_postcards_pseudo_l10n_640x360.png` | Postcards `+30%` pseudo-l10n / 16-word wrap | **Pass** | Expanded titles fit cleanly on 1 line; 16-word Big Ideas wrap cleanly across 2 lines with graceful ellipsis on row 3; zero vertical overflow or clipping inside the 3-row viewport. |

*(Additional transient capture note: the first unsolved-Card-1 run of `04` also revealed **Finding #2 (Low)** — `StatusLabel` clips `"Some flowers are still waiting for ..."` with an ellipsis in the `296 px` single-line bottom strip of `HeroGarden`.)*

## Staged PR Media

10 representative `640×360` PNGs staged under `.conductor/media/20261226-validate-redesigned-art-ui-audio/`:

- `01_cards_starter_2x_640x360.png`
- `02_cards_card20_1x_640x360.png`
- `05_sandbox_640x360.png`
- `06_seed_note_hint_640x360.png`
- `07_garden_shed_640x360.png`
- `08_garden_shed_reset_confirm_640x360.png`
- `10_postcards_mixed_locked_640x360.png`
- `11_postcards_scrolled_grand_bloom_640x360.png`
- `13_cards_signal_labels_640x360.png`
- `15_postcards_pseudo_l10n_640x360.png`

## New Out-of-Scope Observations / Recommended Follow-Ups

No runtime or asset files were mutated in `RM-14`. Recommended `conductor-roadmap` items (`origin: RM-14 Phase 2 visual inspection`):

1. **Medium — Restore `"Postcard saved"` visibility on `CompletionPanel` (`play_scene_builder.gd`):** `CompletionPostcardSavedLabel` uses `clip_text = true` + `SIZE_SHRINK_END` without `custom_minimum_size.x` beside `CompletionTitle` (`SIZE_EXPAND_FILL`), collapsing to `0 px` width in `04_cards_completion_640x360.png` and `14_cards_reduced_motion_640x360.png`.
2. **Low — Prevent `StatusLabel` ellipsis on unsolved Grow feedback:** the `296 px` single-line bottom strip in `HeroGarden` truncates `"Some flowers are still waiting for ..."`.
3. **Low — Offset Signal Labels away from `sg_source_water` on `2×` boards:** on Card 10 tick 1 (`13_cards_signal_labels_640x360.png`), the upper `Light` badge covers most of the water source fixture.
4. **Low — Loosen vertical breathing room above `Display` in Garden Shed:** `"Show signal labels"` wraps to 2 lines cleanly (`07_garden_shed_640x360.png`), leaving tight spacing before the `Display` heading.
5. **Low — Deduplicate multi-card `ErrorOverlay` copy:** when 2+ cards fail to load (`12_error_queue_640x360.png`), the summary and per-entry detail lines repeat similar wording.

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-3 | Complete `640×360` OpenGL3 visual matrix PNGs captured under `.conductor/evidence/rm14-phase-2/`, directly inspected with per-screen notes, and curated shots staged under `.conductor/media/20261226-validate-redesigned-art-ui-audio/`. | All 15 PNGs captured (`err=0`), directly inspected via `read_file`, 10 curated PNGs staged. | `pass` |
| AC-4 | `README.md` and `docs/releases/v0.1.0.md` contain no stale `438`, `92.4%`/`83.1%`, `16-second`, `seed_sprout_motif`, or `"no postcard illustration redesign in scope"` claims; `tests/test_release_workflow.gd` exits `0`. | Committed in `8013ffe`; stale-claim sweep clean (only explicit retirement notes remain); `473/473` tests passed including `test_release_workflow`. | `pass` |
| AC-5 | `docs/ART_SOUND_EVALUATION.md` includes a dated post-RM-10..RM-13 status addendum covering pixel art, UI/UX, and audio closure plus remaining open/deferred items. | Committed in `7e523db` (Section 10, dated `2026-12-26`). | `pass` |
| AC-7 | Any new visual/audio/doc defect found is recorded cleanly for `conductor-roadmap` follow-up (`RM-<n>`), and `git diff --name-only 5a02d74..HEAD` touches only docs & `conductor/`. | 5 follow-ups documented above & returned in JSON `follow_ups`; diff strictly `CHANGELOG.md`, `README.md`, `docs/ART_SOUND_EVALUATION.md`, `docs/releases/v0.1.0.md`. | `pass` |

## Deviations

- None. Zero edits to `games/**`, `autoload/**`, `common/**`, `art/**`, `assets/**`, `tools/**`, `tests/**`, `docs/PLAYTEST.md`, `docs/RELEASE.md`, or `export_presets.cfg`.

## Notes

- First draft of `C:/Users/Ansyar/AppData/Local/Temp/capture_rm14.gd` hit two method-name mismatches (`place_selected_tile`/`current_playback_events`) and omitted re-selecting the placed straight tile before rotating it; fixed in place outside `res://` and re-run cleanly with zero script errors.
- `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` completed in `12m41s` total wall time (test execution `32.86s`, coverage instrumentation accounts for the remainder) with exit `0`.
- `conductor/tracks/20261226-validate-redesigned-art-ui-audio/verification/phase-2.md` is intentionally left uncommitted for the primary state commit.

## Primary verification

- **Independent checks run:**
  - `gd-tools check --skip-test` — exit `0` (`format: passed`, `lint: passed`)
  - `C:\Godot\godot_console.exe --headless --path . --import` — exit `0`
  - `C:\Godot\godot_console.exe --headless --path . --quit-after 2` — exit `0` (pre-existing `4 ObjectDB instances` / `2 resources` cleanup notice)
  - Direct visual inspection of `02_cards_card20_1x_640x360.png`, `04_cards_completion_640x360.png`, `07_garden_shed_640x360.png`, `08_garden_shed_reset_confirm_640x360.png`, and `13_cards_signal_labels_640x360.png` — confirmed crisp pixel-art rendering, ligature-free text, custom chrome, and confirmed the `CompletionPostcardSavedLabel` `0 px` collapse finding in `04`.
- **Test/coverage artifact confirmed:** `.gd-tools/artifacts/3553f90fa70c422592041dad08f7d112/artifacts.json` (`473/473`, `92.7%` line / `83.5%` branch; docs-only phase with zero code/test modifications).
- **Deterministic guard:** working tree clean, zero state/secret violations, zero files outside `Touches`, `can_squash: true`. Task commits `7e523db` and `8013ffe` squashed into phase checkpoint `8bb9265`; `gd-tools test tests/test_release_workflow.gd` re-confirmed `7/7` passed (`0.04s`).
- **Result:** `verified`
