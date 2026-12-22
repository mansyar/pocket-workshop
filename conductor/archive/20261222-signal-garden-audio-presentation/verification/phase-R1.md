# Phase R1 Verification — Review Fixes

- **Track:** `20261222-signal-garden-audio-presentation`
- **Phase:** R1 — Review Fixes
- **Date:** Tue Dec 22 2026
- **Branch:** `feat/20261222-signal-garden-audio-presentation`
- **Phase base commit:** `579871f0f7912b042cb8d70ee9a430caffbca61a`
- **Task commits:**
  - R1.T1 `3cf2c71b64127dd7cc2d8f2b5f655fb7d11bdff9` — `fix(ui): stop storybook panel corner dots stretching`
  - R1.T2 docs `7b97b096e656d27f67854aa170091a292c66694f` — `docs(signal-garden): fix stale audio and panel notes`
  - R1.T2 tests `37e0da5454acf48bf649233b6e5b4ea7a3d0511b` — `test(signal-garden): cover same-tick multi-bloom cue deduplication`
- **Result:** verified

## Findings Resolution

| Finding | Severity | Resolution | Evidence / Tests | Status |
| --- | --- | --- | --- | --- |
| F1 — `StorybookPanel` 9-slice margin stretches corner dots | Medium | Set `texture_margin_{left,top,right,bottom}` on shared `StyleBoxTexture_yi4d0` (`StorybookPanel`, `Panel`, `PanelContainer`) in `common/ui/storybook_theme.tres` from `14.0` to `17.0`. The 48x48 `ui_panel_storybook.png` places 1x1 gold dots (`main.17`) at `(15,15)`, `(32,15)`, `(15,32)`, `(32,32)`, so 17px corners contain every dot (15 < 17; 48 - 1 - 32 = 15 < 17) while the 14x14 center (17..30) remains clean solid fill. Added `tests/test_sg_theme_contract.gd::test_storybook_panel_texture_margins_keep_accent_dots_unstretched`, asserting exact 17.0 margins for `StorybookPanel`/`Panel`/`PanelContainer`, 48x48 texture size, and that all four dot coordinates lie inside the unstretched corner margins. Re-captured 640x360 Garden Shed and Postcards visuals and visually confirmed the stretched amber/gold blocks behind the wordmark and title are gone. | `tests/test_sg_theme_contract.gd` (11/11 pass), visuals below | resolved / verified |
| F2 — stale CHANGELOG doc-sync note | Low | Replaced the deferred `conductor/tech-stack.md` clause in `CHANGELOG.md` with a statement that `conductor/tech-stack.md` documents the Python/numpy/scipy + ffmpeg audio pipeline added in doc-sync commit `e5173ac`. | `CHANGELOG.md` lines 45-49; grep shows no `deferred to the primary doc-sync step` audio-pipeline clause remains | resolved / verified |
| F3 — README references non-existent gate toggle | Low | Changed `README.md` `valve_toggle` trigger wording to "valve open/close or filter switch (gates are pulse-driven, not player-toggled)". Searched repository docs for other gate-toggle trigger wording: only the intentionally untouched `verification/phase-4.md:77` and the fixed `README.md` line matched; `conductor/tracks/.../verification/phase-4.md:77` will be corrected by the primary post-review doc sync per the state-ownership guard. | `README.md` lines 116-118 | resolved / verified |
| F4 — same-tick multi-bloom deduplication tested only via helper | Low | Added a dedicated fixture `fixture_05_twin_bloom` (source -> splitter -> two flowers north/east) written by the existing fixture harness and not added to `ALL_CARD_FIXTURES`, plus `tests/test_sg_play_scene.gd::test_audio_same_tick_multi_bloom_plays_bloom_cue_once`. The test clears spy cues before each tick, advances through `scene._on_playback_timer_timeout()`, asserts a tick's `scene.controller.current_tick_events()` contains >= 2 `EVENT_FLOWER_BLOOM` events, and asserts `spy.count("bloom") == 1` for that tick and 1 total bloom cue over the run. Existing single-flower/pulse-lifecycle assertions were kept intact. | `tests/test_sg_play_scene.gd` (52/52 pass) | resolved / verified |

## Verification Commands

| Layer | Exact command | Exit | Result |
| --- | --- | --- | --- |
| Format + lint | `gd-tools check --skip-test` | 0 | `format: passed`, `lint: passed`, no lint issues found (52 files checked); `test: skipped (--skip-test)` |
| Full tests + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | 0 | 409 total, 409 passed, 0 failed, 0 skipped (15.23 s); 95.8% line coverage (threshold 80%), 88.7% branch coverage (threshold 70%) |
| Headless import | `godot --headless --path . --import` | 0 | Godot 4.8 headless import clean |
| Headless smoke boot | `godot --headless --path . --quit-after 2` | 0 | Godot 4.8 headless startup/shutdown completed (exit 0; ends with non-blocking Godot resource-at-exit warnings same as prior phases) |
| Full gate chain | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | All stages passed; check/test exit 0 and import/smoke exit 0 confirmed separately due to PowerShell `godot.exe` GUI-subsystem redirection behavior (logs below) |
| Targeted theme test | `gd-tools test tests/test_sg_theme_contract.gd` | 0 | 11/11 passed |
| Targeted play scene test | `gd-tools test tests/test_sg_play_scene.gd` | 0 | 52/52 passed |

Run artifact (full gate): `D:\Projects\pocket-workshop\.gd-tools\artifacts\a3617e7099d140b6b0d42ba2f66a9859\artifacts.json`.

Gate logs:
- `.conductor/evidence/phase-R1/audio-presentation/gate.log` (format/lint + tests/coverage)
- `.conductor/evidence/phase-R1/audio-presentation/import.log`, `import.err.log`
- `.conductor/evidence/phase-R1/audio-presentation/smoke.log`, `smoke.err.log`

## Visual Evidence

Captured non-headlessly on Windows with OpenGL 3.3 driver (NVIDIA GeForce RTX 3070 Ti, display `Windows`) using an unmodified copy of the Phase 4 SceneTree harness with output redirected to the Phase R1 media directory; source retained at `.conductor/evidence/phase-R1/audio-presentation/capture.gd.txt` (`.txt` so `gd-tools check` does not lint scratch GDScript). Capture log: `.conductor/evidence/phase-R1/audio-presentation/capture.log`; all captures `size=(640, 360) err=0`.

| # | Path | State verified |
| --- | --- | --- |
| 01 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-R1/01_garden_shed_wordmark.png` | Garden Shed overlay with 208x32 wordmark + "Garden shed" title + "Pause and settings" subtitle. Visual inspection: corner gold accent dots render as single 1x1 dots at the panel corners; no stretched amber/gold blocks behind the wordmark, title, subtitle, or controls; panel center clean. |
| 02 | `.conductor/media/20261222-signal-garden-audio-presentation/phase-R1/02_postcards_scrapbook.png` | Postcards scrapbook with one unlocked entry ("First sprout") and locked entries. Visual inspection: corner accent dots are clean 1x1 dots; no stretched blocks behind "Postcards" title or "Garden scrapbook" subtitle; entry rows readable. |

The full harness also emitted `03_garden_shed_wordmark.png`, `04_postcards_scrapbook.png`, `01_cards_8_tile_tray.png`, `02_sandbox_two_brooks.png`, `05_final_app_icon_5x.png`, and `06_final_boot_splash_2x.png` in the same Phase R1 media directory; `01_garden_shed_wordmark.png` and `02_postcards_scrapbook.png` are copies of the re-captured Garden Shed and Postcards shots under the requested names.

## Notes / Deviations

- Only product/test/doc files in Phase R1 Touches plus this verification file were modified; no other `conductor/**` file was touched.
- `verification/phase-4.md:77` still mentions a gate-toggle trigger; per the Phase R1 brief and state-ownership guard it was not edited and will be corrected by the primary post-review doc sync.
- The capture harness lives under `.conductor/evidence/phase-R1/audio-presentation/` as `capture.gd.txt`; screenshots/logs under `.conductor/evidence/**` and `.conductor/media/**` are gitignored and not committed.
- PowerShell did not wait for or propagate exit codes from `godot.exe` (GUI-subsystem executable) through plain redirection in this shell; headless import and smoke boot were run via `Start-Process -Wait -PassThru` to capture exit code 0 and logs, matching the Phase 4 environment note.
- Existing tests and gameplay behavior were preserved; no gameplay code changed.

## Primary verification

- **Verified by:** primary (independent of subagent report).
- **Guard:** `python "C:\Users\Ansyar\.config\opencode\skills\conductor-implement\scripts\phase_guard.py" --track 20261222-signal-garden-audio-presentation --phase R1 --reported-commits 3cf2c71,7b97b09,37e0da5,832cd82` → `ok: true`, no state/secret violations, no outside-touch files, working tree clean, `can_squash: true`.
- **Diff review:** inspected `579871f..832cd82` for `common/ui/storybook_theme.tres`, `tests/test_sg_theme_contract.gd`, `CHANGELOG.md`, `README.md`, and `tests/test_sg_play_scene.gd`. Margins changed to 17.0; regression test checks margins and dot containment; CHANGELOG/README wording corrected; end-to-end `fixture_05_twin_bloom` test asserts ≥2 `EVENT_FLOWER_BLOOM` events in one tick with exactly one `bloom` cue.
- **Exact gate:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` → exit 0; lint/format passed (52 files), 409/409 tests passed, 95.8% lines / 88.7% branches, headless import and smoke boot clean.
- **Visual check:** independently viewed Phase R1 Garden Shed and Postcards captures; gold corner dots render as single pixels, no stretched amber blocks behind wordmark/title, content readable.
- **Findings F1–F4:** all resolved. F3 residual in `verification/phase-4.md:77` will be corrected by primary post-review doc sync; `profile` disk-write debt remains out of scope as planned.
