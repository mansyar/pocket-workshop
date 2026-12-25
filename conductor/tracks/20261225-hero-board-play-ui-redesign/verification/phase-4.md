# Phase 4 Verification — Garden Shed, Postcards Chrome, Visual Captures & Final Gates

- **Track:** `20261225-hero-board-play-ui-redesign` — Redesign the 640×360 play UI around a hero garden board and compact storybook workbench
- **Phase:** `4` — Garden Shed, Postcards Chrome, Visual Captures & Final Gates
- **Date:** `2026-12-25`
- **Branch:** `feat/20261225-hero-board-play-ui-redesign`
- **Base commit:** `f7e6f5f6850f77fbc503468c40eab3c8ebbe743f`
- **Head commit:** `a36c9d4`
- **Result:** `verified`

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Format & Lint | `gd-tools check --skip-test` | `0` | All `78` files formatted; `0` lint issues |
| Tests & Coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | `0` | `461/461` passed (`0` failed, `0` skipped, `18.49s`); coverage **92.4% lines**, **83.0% branches** |
| Import | `C:\Godot\godot_console.exe --headless --path . --import` | `0` | Clean headless import (`sg_strings.csv` reimported to `sg_strings.en.translation`) |
| Smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | `0` | Clean boot and exit (standard 4 ObjectDB / 2 resource exit warning only) |

> Note: `C:\Godot\godot_console.exe` was used for synchronous stdout/exit waiting on Windows (same Godot `4.8.stable.official.6b1d9928d` binary paired with `C:\Godot\godot.exe`).

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | `PixelifySans-Regular.ttf` `liga`/`clig` disabled via `FontVariation`; `"flowers"`, `"flat"`, and `"filter"` render without `"A"`. | Verified visually in `02_cards_starter_2x.png`, `03_playback_flourish.png`, `05_sandbox.png`, `08_postcards.png`, and `10_error_queue.png` (`"flower"`, `"flowers"`, `"filter"`, `"files"` all legible). | verified |
| AC-2 | Option A `HeroGarden` + `Workbench` layout on `640×360` with unified header `Prev`/`Next` and 2×4 tray (`<= 4` centered on 1 row). | Verified visually in `01_cards_7x7.png`, `02_cards_starter_2x.png`, and `05_sandbox.png`. | verified |
| AC-5 | No raw `draw_rect`/`draw_arc` base widgets in `SgShedSlider`, `SgShedToggle`, `EntryRow`, or `LockedStamp`; `ui_slider_*`, `ui_toggle_*`, `ui_postcard_row`, `ui_stamp_locked`, and themed `VScrollBar` wired. | `games/signal_garden/ui/garden_shed_slider.gd`, `garden_shed_toggle.gd`, `postcards_page_widgets.gd`; source assertions in `tests/test_garden_shed_page.gd` and `tests/test_sg_postcards_page.gd`; visual confirmation in `06_garden_shed.png` and `08_postcards.png`. | verified |
| AC-6 | `>= 44×44` targets with `>= 4 px` spacing across play scene controls and no clipped controls under +30% pseudo-l10n on Garden Shed. | Automated layout assertions in `test_sg_play_scene.gd` + visual stress check in `12_pseudo_l10n.png` (zero overlap/collisions; note minor Phase 3 `"Sandbo"` tab clip below). | verified |
| AC-7 | Audio slider labels `>= 116 px` aligned on one vertical track left edge; `SgShedToggle.STATE_WIDTH >= 96` with `8 px` gap + `clip_text`/tooltip; `KEY_UP`/`KEY_DOWN` leave focus traversal free; shortcuts legend lists `Space`, `Ctrl+Z`, `H:`, `Esc`, `F11`, `Alt+Enter`; header decluttered; dimmer alpha `>= 0.65`; `ResetConfirmButton` uses `DestructiveButton`. | `games/signal_garden/ui/garden_shed_page.gd`, `garden_shed_slider.gd`, `garden_shed_toggle.gd`, `tests/test_garden_shed_page.gd`; visual confirmation in `06_garden_shed.png`, `07_garden_shed_reset_confirm.png`, and `12_pseudo_l10n.png`. | verified |
| AC-8 | Empty `PostcardsErrorQueueRow` hidden (`visible = false`); 3 full postcard rows fit inside `>= 236 px` scroll viewport; themed `VScrollBar`; `ui_postcard_row` and `ui_stamp_locked`; `EntryBigIdea` wraps across up to 2 lines without clipping a 16-word sample. | `games/signal_garden/ui/postcards_page.gd`, `postcards_page_widgets.gd`, `tests/test_sg_postcards_page.gd`; visual confirmation in `08_postcards.png`. | verified |
| AC-13 | Format, lint, `461/461` tests (`92.4%` lines / `83.0%` branches), import, smoke pass; `CHANGELOG.md` updated under `[0.1.0]` with no `## [Unreleased]` (`test_release_workflow.gd` passes); zero out-of-scope edits (`RM-11`, `RM-12`, `RM-13`, `RM-15`, core simulation). | `git diff --name-only afe055a3ed7d4ad4887994543077be22f86bb397` verified zero edits in `assets/audio/`, `tools/audio/`, `autoload/audio_director.gd`, existing `ui_icon_*`, `ui_wordmark_*`, `assets/art/brand/`, `assets/art/boot/`, `postcard_illustration.gd`, or `games/signal_garden/core/`. | verified |

## Visual Captures (`.conductor/evidence/phase-4/`, 640×360, OpenGL3 Compatibility)

All 12 captures saved cleanly at `640×360` (`err=0`) and inspected with `read_file`. The temporary capture script (`.conductor/evidence/phase-4/harness/capture.gd`) was deleted after capture so `gd-tools lint` stays clean.

| File | Visual Inspection Findings |
| --- | --- |
| `01_cards_7x7.png` | Crisp 1:1 `32×32` Card 20 board, warm desk backdrop, 2×4 wooden tray with clear spacing, zero `GrowButton` bevel warping, clean `"Grand bloom"`. *Phase 3 note:* `SandboxTab` clips trailing `"x"` (`"Sandbo"`), and goal text truncates (`"Use all eight tile types to bloom..."`). |
| `02_cards_starter_2x.png` | Crisp 2× `64×64` starter tiles and centered 1-row tray slot; `"flower"` renders cleanly with zero ligature bug. *Phase 3 note:* same `"Sandbo"` tab clip. |
| `03_playback_flourish.png` | Mid-playback state (`"Growing..."`, `"Pause"` CTA, active selection highlight, water pulse emitted). *Capture note:* script stopped at tick 2 before pulse entered tile `(2,1)` / bloom flourish started (`pulses=0 flourishes=0` in harness log). |
| `04_completion_banner.png` | `CompletionPanel` fits cleanly (`"In full bloom"`, `"Beautifully grown. Ready for the next card?"`, Postcards + Next card icon buttons, `"Every flower is glowing."`, `"Grow again"`). *Capture note:* Card 1 flower sprite stayed on bud frame in this headless-free harness snapshot; verify bloom visual settlement during final review if desired. |
| `05_sandbox.png` | `SandboxPanel` and green stitched `ui_sandbox_frame` active on Crossroads; `"filter"` renders cleanly without ligature bug; 2×4 all-eight tile tray crisp. *Phase 3 note:* `"Sandbo"` tab clip and goal truncation (`"Paths meet at the middle bridge with a filter and a valve ready..."`). |
| `06_garden_shed.png` | **Pass — clean:** Decluttered header (`Wordmark` + `"Garden shed"`), all 3 sliders share exact vertical left edge with `ui_slider_*` art and brass thumbs, `"Reduce motion"` / `"Show signal\nlabels"` / `"Display mode"` all fully legible with zero ellipsis, `"Borderless"` has generous spacing before the `○` toggle, single-line shortcuts legend (`Space: Grow · Ctrl+Z: Undo · H: Hint · Esc: Pause · F11/Alt+Enter: Fullscreen`), crisp 44 px footer buttons. |
| `07_garden_shed_reset_confirm.png` | **Pass — clean:** `0.70` dimmer cleanly isolates the modal with zero distracting corner bleed; terracotta `DestructiveButton` `"Reset progress"` CTA is clear, warm, and high-contrast beside `"Cancel"`. |
| `08_postcards.png` | **Pass — clean:** Empty `PostcardsErrorQueueRow` hidden, 3 full postcard rows fit symmetrically, themed wooden `VScrollBar`, crisp perforated `ui_stamp_locked.png`, `ui_postcard_row.png` corners clean, and the 16-word `EntryBigIdea` sample wraps across 2 full lines with zero clipping. |
| `09_seed_note.png` | Snug `320×176` panel with crisp 2× `64×64` straight tile pictogram. *Phase 3 note:* `"Place a straight tile in the..."` truncates inside `SeedNotePanel` (before `"flat"`). |
| `10_error_queue.png` | Clean modal framing, `"Load issue 1 of 2"`, `"Continue"` button, `"files"` renders cleanly with zero ligature bug. *Phase 3 note:* `ErrorDetailLabel` area renders blank when invalid cards coexist with valid Card 1. |
| `11_reduced_motion_labels.png` | Clean Card 20 idle layout with Reduced Motion ON + Signal Labels ON (no active pulses to badge at tick 0 idle). |
| `12_pseudo_l10n.png` | **Pass — clean:** +30% pseudo-localized stress pass on Garden Shed wraps/ellipsizes gracefully with zero overlap or collision; all sliders remain aligned and `"Borderless..."` stays well clear of the switch. |

## Visual Fixes Applied During Phase 4 Inspection

1. **`games/signal_garden/ui/garden_shed_toggle.gd`:** First capture ellipsized `"Show signal labels"` to `"Show signal..."` because `label_height` (`40 px`) with default `line_spacing = 2` was 2 px shy of 2 wrapped lines. Set `line_spacing = 0` on `_label` and `label_height = size.y` (`44 px`); re-capture confirmed both lines render cleanly.
2. **`games/signal_garden/ui/postcards_page.gd`:** First capture hid `EntryBigIdea` (`get_visible_line_count() == 0`) because `inner` `offset_top/bottom = 6` + `separation = 2` + `line_spacing = 2` left `40 px` for 2 lines needing `42 px`. Tightened `inner` `offset_top/bottom` to `5 px`, `text_column` `separation` to `0`, `line_spacing = 0` on `EntryTitle` and `EntryBigIdea`, and `clip_text = false` on `EntryBigIdea`; re-capture confirmed the 16-word sample renders fully on 2 lines inside the `76 px` row.

## Deviations

- **No changes made to `tests/test_mvp_qa_sweep.gd`:** Existing QA sweep already verifies all 20 cards, 20 postcards, 4 sandbox seeds, and every CSV/compiled translation row including the new `SG_SHED_SHORTCUTS_LEGEND` key (passed inside `461/461`).
- **Header subtitle removed (`SubtitleLabel`) rather than hidden:** Removed the redundant third header text block (`SG_SHED_SUBTITLE`) from `SgGardenShedPage` to satisfy decluttering while keeping `SG_SHED_SUBTITLE` in `common/i18n/sg_strings.csv` for compatibility.
- **Compact footer button `content_margin` overrides in `garden_shed_page.gd`:** Cloned `SecondaryButton`/`PrimaryButton` styleboxes with `content_margin_top = 8, bottom = 10` on the three main footer buttons so `FooterRow` fits cleanly at `44 px` height (with `24×24` `ui_icon_reset.png` intact) inside `GardenShedPanel`'s `608×328` safe rect without modifying `common/ui/storybook_theme.tres`.
- **Follow-up visual polish notes (outside Phase 4 Touches — NOT edited):** `"Sandbo"` tab clip, truncated goal lines on Card 20 / Crossroads, truncated `SeedNotePanel` hint body, blank `ErrorDetailLabel` row, and `04_completion_banner.png` bud sprite state live in Phase 2/3 files (`play_scene_builder.gd`, `play_scene_refresh.gd`, `board_view.gd`) and are reported here for the final review pass rather than edited outside Phase 4 `Touches`.

## Notes

- Commits:
  - `17fef70` — `feat(garden-shed): align controls, wire px chrome, add legend and DestructiveButton`
  - `b4f5a55` — `feat(postcards): hide empty error row, use px row and stamp, wrap Big Idea`
  - `a36c9d4` — `test(sg-ui): update Garden Shed and Postcards tests and changelog`
- Zero out-of-scope files modified; `.conductor/evidence/phase-4/` contains all 12 fresh PNGs and no lingering `.gd` scripts.
- All Phase 4 tests (`test_garden_shed_page.gd`, `test_sg_postcards_page.gd`, `test_mvp_qa_sweep.gd`, `test_release_workflow.gd`) pass inside the full `461/461` suite.

## Primary verification

- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && C:\Godot\godot_console.exe --headless --path . --import && C:\Godot\godot_console.exe --headless --path . --quit-after 2`
- **Exit code:** `0`
- **Result:** `verified` — format and lint passed (`0` issues); `461/461` tests passed (`92.4%` line coverage, `83.0%` branch coverage); Godot headless import and `--quit-after 2` smoke exited `0`.
- **Guard & visual inspection:** Deterministic guard clean (`0` state violations, `0` secret violations, `0` files outside `Touches`). Visually inspected all 10 key captures under `.conductor/evidence/phase-4/` (`01_cards_7x7`, `02_cards_starter_2x`, `04_completion_banner`, `05_sandbox`, `06_garden_shed`, `07_garden_shed_reset_confirm`, `08_postcards`, `09_seed_note`, `10_error_queue`, `12_pseudo_l10n`): Garden Shed, Reset Confirm, Postcards, and +30% pseudo-l10n pass cleanly. Confirmed Phase 3 visual polish findings to address during mandatory review: `"Sandbo"` tab clip, truncated Card 20/Crossroads goal lines, truncated `SeedNotePanel` hint body, left-edge alignment on `"Ready when you are."`, and blank `ErrorDetailLabel` row.
- **Accepted deviations:** no edits needed in `test_mvp_qa_sweep.gd`; `SubtitleLabel` removed from Garden Shed header; compact footer `content_margin` overrides in `garden_shed_page.gd`; Phase 3 visual polish items deferred cleanly to the mandatory track review (`Phase R1`).
- **Checkpoint:** `da5b158`
