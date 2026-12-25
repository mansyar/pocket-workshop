# Review: Upgrade the Synthesized Audio Kit and Runtime Cue Behavior

- **Track:** `20261226-audio-kit-runtime-upgrade`
- **Type:** `bug`
- **Branch:** `fix/20261226-audio-kit-runtime-upgrade`
- **Range:** `4a7f2c917323c9665c76b0d702c4b9baede9bd08..b364bcf`
- **Date:** `2026-12-26`
- **Verdict:** `PASS`

## Summary

Independent read-only review (`antigravity:gemini-helium`) audited per-phase checkpoint diffs (`e56e9d2`, `218b43c`, `f5528d7`) plus cross-phase integration and pre-review doc sync (`b364bcf`) across `4a7f2c9..b364bcf` (Large volume strategy: 22 files, +1124/-206 excluding `conductor/`). All `FR-1..FR-9`, `NFR-1..NFR-5`, and `AC-1..AC-10` are **covered** with zero Critical or High findings, zero race conditions, zero double-fired `ui_click` paths, and honest pending status for human audio listening. Found 1 Medium test-coverage gap (`F1`) and 5 Low cleanup/hardening/doc nits (`F2`–`F6`), all mechanical and safe to fix directly.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| DSP verify | `python tools/audio/synth_audio.py --verify` | pass | Re-run read-only by reviewer (exit `0`), matches `verification/phase-1.md` |
| static / format + lint | `gd-tools check --skip-test` | pass | Reused `verification/integrated.md` on `f5528d7` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | Reused `verification/integrated.md` (`465/465`, `92.6%` / `83.3%`) |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | pass | Reused `verification/integrated.md` |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | pass | Reused `verification/integrated.md` |
| build | Windows release exe + Android debug APK | pass | Reused `verification/integrated.md` (`105,467,280` / `78,834,861` bytes) |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T1 | `tools/audio/synth_audio.py:123-238`, `--verify` | covered |
| FR-2 | P1.T2 | `tools/audio/synth_audio.py:306-568`, `phase-1.md` SHA-256 table | covered |
| FR-3 | P1.T2 | `tools/audio/synth_audio.py:571-645`, decoded OGG seam (`1.01x` RMS step) | covered |
| FR-4 | P1.T1 | `tools/audio/synth_audio.py:825-975`, `--verify` exit `0` | covered |
| FR-5 | P2.T1 | `autoload/audio_director.gd:43,74-81,207-278,411-422`, `test_audio_director.gd` | covered |
| FR-6 | P2.T1 | `autoload/audio_director.gd:145-169`, `test_audio_director.gd` | covered |
| FR-7 | P2.T2 | `play_scene_builder.gd`, `play_scene_refresh.gd`, `play_scene_handlers.gd`, `test_sg_play_scene.gd` | covered |
| FR-8 | P2.T2 | `play_scene_handlers.gd:265-274`, `test_sg_play_scene.gd:3888-3895` | covered |
| FR-9 | P3.T1, doc sync | `CREDITS.md`, `tools/audio/README.md`, `CHANGELOG.md`, `conductor/tech-stack.md` | covered |
| NFR-1 | P1–P3 | `export_presets.cfg:11,59` (`tools/*` excluded) | covered |
| NFR-2 | P1.T2 | Fixed seeds + identical SHA-256 across consecutive runs (`phase-1.md`) | covered |
| NFR-3 | P2.T1, P2.T2 | 8-cue catalog & buses unchanged; 1-arg default call path preserved | covered |
| NFR-4 | P1–P3, integrated | `verification/integrated.md` (all gates exit `0`) | covered |
| NFR-5 | P3.T1, doc sync | CC BY 4.0 retained; human listening explicitly pending | covered |
| AC-1..AC-10 | P1–P3 | `phase-1.md`, `phase-2.md`, `phase-3.md`, `integrated.md`, live `--verify` | covered |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 — Missing direct cue-sequence assertions for newly decoupled nav/action buttons**
  - **File:** `tests/test_sg_play_scene.gd:3876-3959`
  - **What:** `test_audio_cues_map_place_rotate_invalid_valve_filter_and_ui_clicks` does not directly assert single-cue sequences for `PreviousCardButton`, `NextCardButton`, `CompletionNextCardButton`, `PreviousSeedButton`, `NextSeedButton`, invalid `TraySlot_*`, or valid/invalid `GrowButton` (line 3959 clears spy before pressing `GrowButton` without checking `["ui_click"]`).
  - **Why:** Re-enabling `connect_ui_click` on those buttons would not be caught by regression tests.
  - **Fix:** Add brief assertions verifying single `["ui_click"]` on valid nav/seed/grow presses and `["invalid"]` on invalid `GrowButton` / `CompletionNextCardButton`.
  - **Requirement:** `FR-7`, `AC-8`
  - **Test gap:** Add assertions in `test_audio_cues_map_place_rotate_invalid_valve_filter_and_ui_clicks`.

### Low

- **F2 — Dead helper `_normalize()`**
  - **File:** `tools/audio/synth_audio.py:255`
  - **What:** Unused after `_master_cue()` replaced peak-only normalization.
  - **Why:** Dead code clutter.
  - **Fix:** Remove `_normalize()`.
  - **Requirement:** `FR-1`
  - **Test gap:** none

- **F3 — Dead dict `rms_map` in `verify_assets()`**
  - **File:** `tools/audio/synth_audio.py:829` (written line 853)
  - **What:** Populated and never read.
  - **Why:** Dead code clutter.
  - **Fix:** Remove `rms_map`.
  - **Requirement:** `FR-4`
  - **Test gap:** none

- **F4 — Missing peak/DC bounds assertions on decoded `garden_ambience.ogg`**
  - **File:** `tools/audio/synth_audio.py:930-965`
  - **What:** Prints decoded OGG `peak` (`-10.49 dBFS`) and `dcOff` (`-2.14e-09`) without asserting bounds.
  - **Why:** A future regression causing clipping or DC offset in Vorbis output wouldn't fail `--verify`.
  - **Fix:** Assert `peak_db <= -1.0` and `abs(dc) < MAX_DC_OFFSET` on decoded `garden_ambience.ogg`.
  - **Requirement:** `FR-4`, `AC-4`
  - **Test gap:** Covered by `--verify` assertion itself.

- **F5 — Comment ambiguity on `AMBIENT_GAIN_DB`**
  - **File:** `autoload/audio_director.gd:48`
  - **What:** Says `mastered at -10 dBFS` without distinguishing peak ceiling vs `-23.5 dBFS` RMS.
  - **Why:** Mild clarity issue after Active-RMS mastering upgrade.
  - **Fix:** Clarify to `mastered at -10 dBFS peak ceiling (-23.5 dBFS RMS)`.
  - **Requirement:** `FR-9`
  - **Test gap:** none

- **F6 — Line-number citation nit in `phase-3.md`**
  - **File:** `conductor/tracks/20261226-audio-kit-runtime-upgrade/verification/phase-3.md:54`
  - **What:** Cites `synth_audio.py, line 614–615` for `_highpass(bead, 220.0, order=2)`; actual lines are `567–568`.
  - **Why:** Minor doc accuracy nit.
  - **Fix:** Update line reference in `phase-3.md`.
  - **Requirement:** none
  - **Test gap:** none

## Overrides

- none

## Plan compliance

All Phase 1–3 tasks (`P1.T1`–`P1.T3`, `P2.T1`–`P2.T2`, `P3.T1`–`P3.T2`) are `[x]` and implemented in checkpoint commits (`e56e9d2`, `218b43c`, `f5528d7`). Diff stayed strictly within the union of `Touches` plus recorded Conductor state/docs.

## Out of scope

- Pre-existing headless dummy audio driver exit notice (`4 ObjectDB / 2 resources` for `garden_ambience.ogg` on `--quit-after 2`).
- Mandatory human listening pass on desktop speakers, closed-back headphones, and Android phone speakers (`RM-14` / `docs/RELEASE.md`).

## Debt

- none (all 6 Round 1 findings `F1`–`F6` resolved in `verification/phase-R1.md`)

## Doc sync

`none` — R1 touched no public API, assets, or behavior (comment clarification, dead-code removal, stricter verifier assertions, and regression test assertions only).

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 1 | 5 | 6 |
| 1 (post-fix) | PASS | 0 | 0 | 0 | 0 | 0 |
