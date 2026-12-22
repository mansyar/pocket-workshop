# Review: Apply the final garden presentation and synthesized audio kit

- **Track:** `20261222-signal-garden-audio-presentation`
- **Type:** `feature`
- **Branch:** `feat/20261222-signal-garden-audio-presentation`
- **Range:** `fd2fc3db53124ee6115dcf70a914d6a9744dea40..ba5dc2f`
- **Date:** `2026-12-22T12:05:00+11:00`
- **Verdict:** `PASS WITH FINDINGS`

## Summary

Round 2 delta re-review verified the Round 1 fixes at checkpoint `aa21515`
(state commit `ba5dc2f`) against `579871f..ba5dc2f`: all four Round 1 findings
F1-F4 are resolved, with no Critical, High, or Medium findings remaining. F1
`StorybookPanel` 9-slice margins are 17.0 with regression coverage and clean
re-captured Garden Shed/Postcards visuals; F2/F3 documentation wording is
corrected; F4 now exercises an end-to-end same-tick two-flower bloom and asserts
one `bloom` cue. The primary ran the exact gate on the fixed code tree
(409/409 tests, 95.8% lines / 88.7% branches, clean lint/import/smoke). Round 2
found one Low, non-blocking consistency nit (R2-F1): two unused `StyleBoxTexture`
entries referencing `ui_panel_storybook.png` still used 14.0 margins. That
mechanical nit is fixed in the trivial-fix fast path at the end of this review
record.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| test + coverage + lint + import + smoke | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | pass (409/409 tests, 95.8% lines / 88.7% branches, 52 files linted/formatted, import/smoke exit 0) | `verification/phase-R1.md` (on `aa21515`) and `verification/phase-R2.md` (fresh primary run on `21065c1`) |
| build (Windows release) | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0) | `.conductor/evidence/phase-R2/windows_release.log` (re-run after R2-F1) |
| build (Android debug) | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0) | `.conductor/evidence/phase-R2/android_debug.log` (re-run after R2-F1) |
| packaging | Windows savepack log + Android APK archive inspection | pass (9 audio payloads + imports, wordmark/icon/splash packaged, 0 forbidden entries) | `.conductor/evidence/phase-4/exports/packaging-check.txt` |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1 | `tests/test_audio_kit.gd` (8 WAVs, format, durations, peaks, no clipping, loop mode) | covered |
| FR-2 | P1.T1 | `tests/test_audio_kit.gd` (16.0 s looping OGG ambient) | covered |
| FR-3 | P1.T1 | `tools/audio/synth_audio.py`, `tools/audio/README.md`, deterministic SHA-256 checks | covered |
| FR-4 | P1.T3 | `CREDITS.md` provenance section; `tests/test_audio_kit.gd` | covered |
| FR-5 | P2.T1 | `tests/test_audio_director.gd` (catalog, pooled voices, missing/unknown cue handling) | covered |
| FR-6 | P2.T1/T3 | `tests/test_audio_director.gd` (autoload order, ambient on Ambient bus, stop on exit) | covered |
| FR-7 | P2.T1/T3 | `tests/test_audio_director.gd`, `tests/test_sg_play_scene.gd` (single pulse hum lifecycle) | covered |
| FR-8 | P2.T4 | `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd` | covered (F3 resolved: valve open/close and filter switch; gates pulse-driven) |
| FR-9 | P2.T4 | `tests/test_sg_play_scene.gd` Reduced Motion coverage; visual counterparts tests | covered |
| FR-10 | P2.T2/T3/T4 | `tests/test_audio_director.gd`, `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd` | covered (F4 resolved: end-to-end same-tick multi-bloom dedup test) |
| FR-11 | P3.T1 | `art/recipes/ui/ui_wordmark_pocket_workshop.px.json`, `assets/art/ui/ui_wordmark_pocket_workshop.png`, `tests/test_brand_presentation.gd` | covered |
| FR-12 | P3.T2 | final `app_icon.png` (64x64) and `boot_splash.png` (256x144), `tests/test_brand_presentation.gd`, `CREDITS.md` | covered |
| FR-13 | P3.T3 | recipe audit evidence, `tests/test_sg_art_contract.gd` | covered (F1 resolved with 17.0 9-slice margins, regression test, and re-captured visuals) |
| FR-14 | P4.T1 | `games/signal_garden/ui/garden_shed_page.gd`, `tests/test_garden_shed_page.gd`, screenshot evidence | covered (F1 resolved: clean header background) |
| FR-15 | P4.T2 | `games/signal_garden/ui/play_scene.gd`, `tests/test_sg_play_scene.gd`, screenshot evidence | covered |
| FR-16 | P4.T3 | `games/signal_garden/ui/play_controller.gd`, `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| FR-17 | P4.T4 | `common/i18n/sg_strings.csv`, translation reimport, code/test search | covered |
| FR-18 | P4.T4 | `ResultCode.CLEAR_UNCHANGED`, `SG_RESULT_CLEAR_UNCHANGED`, controller/scene tests | covered |
| FR-19 | P4.T5 + doc sync `e5173ac` | `README.md`, `CHANGELOG.md`, `CREDITS.md`, `conductor/tech-stack.md` | covered (F2/F3 resolved) |
| NFR-1 | P1.T1 | offline deterministic synthesis, dev-only tools excluded from exports | covered |
| NFR-2 | P1.T1, P4.T6 | automated format/level/loop checks; human listening recorded as manual exception | covered (manual exception) |
| NFR-3 | P2.T1/T3 | capped pool, single ambient/pulse-hum players, headless-safe tests | covered |
| NFR-4 | P4.T1/T2/T3 | 44x44 targets, visual counterparts, Reduced Motion, brand wordmark only baked text | covered |
| NFR-5 | P3.T1/T2/T3 | palette parity, binary alpha, recipe-first, nearest-neighbor tests | covered |
| NFR-6 | P4.T7 | export presets exclude dev paths; packaging check confirms assets packaged | covered |
| NFR-7 | P1.T3, P3.T2 | offline runtime, CC BY 4.0 provenance in `CREDITS.md` | covered |
| AC-1 | P1.T1/T3 | `tests/test_audio_kit.gd`, `CREDITS.md` | covered |
| AC-2 | P1.T1 | `tests/test_audio_kit.gd` | covered |
| AC-3 | P1.T3 + doc sync | `CREDITS.md`, `conductor/tech-stack.md` | covered |
| AC-4 | P2.T1/T2 | `tests/test_audio_director.gd` | covered |
| AC-5 | P2.T1/T3 | `tests/test_audio_director.gd` | covered |
| AC-6 | P2.T1/T3 | `tests/test_audio_director.gd`, `tests/test_sg_play_scene.gd` | covered |
| AC-7 | P2.T4 | `tests/test_sg_play_scene.gd` | covered (F4 resolved) |
| AC-8 | P2.T2/T3/T4 | `tests/test_audio_director.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd` | covered |
| AC-9 | P3.T1/T2/T3 | `tests/test_brand_presentation.gd`, visual captures | covered (F1 resolved; adapters include storybook panel margins) |
| AC-10 | P4.T1 | `tests/test_garden_shed_page.gd`, screenshot evidence | covered (F1 resolved: clean header background) |
| AC-11 | P4.T2 | `tests/test_sg_play_scene.gd`, screenshot evidence | covered |
| AC-12 | P4.T3 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| AC-13 | P4.T4 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd` | covered |
| AC-14 | P4.T4 | `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`, CSV copy audit | covered |
| AC-15 | P4.T5/T6/T7 | `README.md`, `CHANGELOG.md`, `verification/phase-4.md`, export logs, screenshots | covered (F2/F3 resolved; doc sync cleanup recorded) |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 - `StorybookPanel` 9-slice margin stretches corner dots behind the new Garden Shed wordmark (pre-existing defect surfaced by FR-13 / P4.T1)**
  - **File:** `common/ui/storybook_theme.tres:268-277`, `art/recipes/ui/ui_panel_storybook.px.json:62-65` (and row 32 at line 82)
  - **What:** `StyleBoxTexture_yi4d0` uses `texture_margin_{left,top,right,bottom} = 14.0` on the 48x48 `ui_panel_storybook.png`, whose 1x1 gold accent dots (`O`, `main.17`) sit at `(15, 15)`, `(32, 15)`, `(15, 32)`, and `(32, 32)`. When stretched to 608x328, each dot stretches into a block behind the wordmark, subtitle, and Postcards title.
  - **Why:** FR-13 requires auditing existing `px` recipes/renderings for presentation defects and P4.T1 places the new wordmark over this stretched corner artifact.
  - **Fix:** Set `texture_margin_{left,top,right,bottom}` on `StyleBoxTexture_yi4d0` from `14.0` to `17.0` (leaving the dots inside unstretched corners and a clean 14x14 solid center), add a regression check for the 9-slice margin, and re-capture Garden Shed/Postcards visuals.
  - **Requirement:** FR-13, FR-14
  - **Test gap:** Existing wordmark test checks layout/texture properties only and cannot detect stretched 9-slice background artifacts.
  - **Resolution (Round 2):** resolved at `aa21515` — `StyleBoxTexture_yi4d0` margins set to 17.0 on all sides; `tests/test_sg_theme_contract.gd` asserts margins and dot containment; Garden Shed/Postcards re-captured and visually confirmed clean.

### Low

- **F2 - Stale "deferred to doc-sync" note in `CHANGELOG.md`**
  - **File:** `CHANGELOG.md:48-49`
  - **What:** Still states that the audio-pipeline update to `conductor/tech-stack.md` is deferred to the primary doc-sync step.
  - **Why:** Doc-sync commit `e5173ac` already updated `conductor/tech-stack.md`, so this sentence is stale on HEAD.
  - **Fix:** Replace with a statement that `conductor/tech-stack.md` was updated with the Python/numpy/scipy + ffmpeg audio pipeline, or remove the deferred clause.
  - **Requirement:** FR-19
  - **Test gap:** None (documentation only).
  - **Resolution (Round 2):** resolved at `aa21515` — `CHANGELOG.md` now states `conductor/tech-stack.md` documents the Python/numpy/scipy + ffmpeg pipeline added in `e5173ac`.

- **F3 - `README.md` mentions a non-existent "gate toggle" trigger for `valve_toggle`**
  - **File:** `README.md:116-117` (also `verification/phase-4.md:75`)
  - **What:** Lists `valve_toggle` on valve open/close, filter switch, or gate toggle.
  - **Why:** No gate-toggle action exists in controller, board state, or UI; gates are driven passively by side pulses.
  - **Fix:** Change to "valve open/close or filter switch" and optionally note gates are pulse-driven rather than player-toggled.
  - **Requirement:** FR-8, FR-19
  - **Test gap:** None (documentation accuracy).
  - **Resolution (Round 2):** resolved at `aa21515` — `README.md` now says `valve_toggle` on valve open/close or filter switch (gates are pulse-driven, not player-toggled). Residual mention in `verification/phase-4.md:75` corrected in post-review doc sync; internal `tools/audio/synth_audio.py:149` docstring mention is harmless and deferred to a future audio edit.

- **F4 - `bloom` multi-event deduplication test checks helper directly rather than end-to-end tick count**
  - **File:** `tests/test_sg_play_scene.gd:3592-3602`
  - **What:** The test verifies single-flower bloom cue counts and calls `scene._tick_has_bloom(duplicate_events)` with synthetic duplicate `TraceEvent`s.
  - **Why:** Production logic returns true on the first bloom event, so this is a test-strength gap rather than a bug; a real simultaneous two-flower bloom tick should assert `spy.count("bloom") == 1` end to end.
  - **Fix:** Add an end-to-end assertion against a fixture/card where two flowers bloom on the same tick and verify `bloom` fires once for that tick.
  - **Requirement:** FR-8, AC-7
  - **Test gap:** End-to-end multi-bloom-same-tick cue assertion.
  - **Resolution (Round 2):** resolved at `aa21515` — `fixture_05_twin_bloom` + `test_audio_same_tick_multi_bloom_plays_bloom_cue_once` drive a real scene tick, assert at least 2 `EVENT_FLOWER_BLOOM` events in one tick, and assert `spy.count("bloom") == 1` for that tick and across the run.

- **R2-F1 - Two unused `StyleBoxTexture` entries on `ui_panel_storybook.png` still use 14.0 margins**
  - **File:** `common/ui/storybook_theme.tres:642-651` (`StyleBoxTexture_g7ya3`, `TabContainer/styles/panel`) and `common/ui/storybook_theme.tres:708-717` (`StyleBoxTexture_gg08m`, `TooltipPanel/styles/panel`)
  - **What:** Two unused styleboxes referencing `ui_panel_storybook.png` retained `texture_margin_{left,top,right,bottom} = 14.0` while the shared storybook panel stylebox was fixed to 17.0.
  - **Why:** Low, non-blocking — neither `TabContainer` nor `TooltipPanel` is currently used in game screens, so no rendered artifact appears; aligning them prevents future regressions if those controls are introduced.
  - **Fix:** Set both styleboxes' four texture margins to 17.0 and extend the theme regression assertion to cover `TabContainer` and `TooltipPanel`.
  - **Requirement:** FR-13
  - **Test gap:** Theme contract regression test should assert these stylebox margins too.
  - **Resolution (Round 2 trivial-fix fast path):** resolved at `21065c1` - both unused styleboxes set to 17.0 margins and the theme regression test extended to `TabContainer` and `TooltipPanel`; full gate passed (409/409 tests, clean lint/import/smoke) and exports succeeded. See `verification/phase-R2.md`.

## Overrides

- none

## Plan compliance

All four implementation phases and Phase R1 (Review Fixes) are verified with
matching checkpoints and evidence. Every task and subtask is checked and
implemented. Non-conductor changes are within the union of plan Touches or the
Phase R1 fix touches, with documented deviations: Godot 4.8 generated
`tests/test_audio_kit.gd.uid` companion UID, the Phase 1
`conductor/tech-stack.md` update deferred to primary doc sync and completed in
`e5173ac`, and Phase R1 residual `verification/phase-4.md:75` wording
corrected in post-review doc sync. Round 2 trivial-fix fast path resolved
`R2-F1` at `21065c1` with a theme regression test and full gate/export re-runs.

## Out of scope

- Pre-existing `ProfileStore._commit_candidate` unchanged-profile disk-write
  optimization remains deferred debt.
- Human audio listening/feel review and physical Android device visual QA
  remain documented manual exceptions for MVP sign-off.

## Debt

- `ProfileStore._commit_candidate` writes to disk even when serialized profile
  data is unchanged; explicitly excluded from this track and documented in
  `README.md` / `CHANGELOG.md`.
- Human listening/feel review of the audio kit (mix balance, loop seam, cue
  pleasantness) is a manual follow-up before MVP sign-off.
- Android physical-device visual check remains covered by the documented
  manual exception when an emulator/device is unavailable.

## Doc sync

`updated` - Pre-review `conductor/tech-stack.md` sync committed at `e5173ac`.
Post-review doc sync corrected the residual `gate toggle` wording in
`verification/phase-4.md:75`, refreshed `verification/integrated.md` for the
final checkpoints and 409-test gate, and recorded the R2-F1 trivial-fix
resolution and export re-run in this review record. `conductor/product.md` and
`conductor/product-guidelines.md` required no changes.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 1 | 3 | 4 |
| 2 | PASS WITH FINDINGS | 0 | 0 | 0 | 1 | 1 |
