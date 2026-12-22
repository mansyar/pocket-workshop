# Phase 4 Verification — Signal Garden MVP Release

- **Track:** `20261222-signal-garden-mvp-release`
- **Phase:** 4 — MVP QA sweep and playtest kit
- **Date:** 2026-12-22
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Base commit:** `144944fa321cb7fdf457bfff4896f7e3ca133a97`
- **Task commits:** `07a8e5d` (P4.T1 QA sweep), `113bd3a` (P4.T2 docs/evidence), and the final Phase 4 wording commit on this branch
- **Head commit:** this final Phase 4 wording commit (docs and evidence wording; parent `113bd3a`)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Static + full tests + import (exact) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Format and lint clean; 430/430 tests passed in 10.26s; 92.4% line / 83.1% branch coverage; headless import completed cleanly. Log: `.conductor/evidence/phase-4/qa/final-gate.log`. |
| Targeted new QA test | `gd-tools test tests/test_mvp_qa_sweep.gd` | 0 | 3/3 new QA sweep tests passed; later included in the 430-test full gate run. |
| Targeted format/lint | `gd-tools check --skip-test -- tests/test_mvp_qa_sweep.gd` | 0 | Format passed, lint passed, test stage skipped. |
| Headless smoke | `godot --headless --path . --quit-after 2` | 0 | Booted headless. Only Godot forced-quit object/resource cleanup messages; no script or asset load errors. Log: `.conductor/evidence/phase-4/qa/smoke.log`. |
| Windows release export | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | 0 | Built `build/windows/PocketWorkshop.exe`, 105,324,624 bytes, embedded PCK. Log: `.conductor/evidence/phase-4/qa/windows-export.log`. |
| Windows exported smoke | `build/windows/PocketWorkshop.exe --headless --quit-after 2` | 0 | Exported executable booted headless; same forced-quit cleanup messages, no script or asset load errors. Log: `.conductor/evidence/phase-4/qa/windows-export-smoke.log`. |
| Android debug export | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | 0 | Built `build/android/PocketWorkshop-debug.apk`, 78,695,881 bytes. Log ends with a benign `EditorSettings` not-instantiated warning after `[ DONE ] export`; export exit 0. Log: `.conductor/evidence/phase-4/qa/android-export.log`. |
| Packaging and archive inspection | `tests/test_export_presets.gd` in full suite plus `tar -tf build/android/PocketWorkshop-debug.apk` | 0 | Preset contract tests passed in full run. APK: 468 entries, 0 forbidden development paths, 20 card JSON files, 20 postcard JSON files, compiled `sg_strings.en.translation`, 9 audio samples, only `arm64-v8a` native libraries. APK has no forbidden `tests/`, `conductor/`, `tools/`, `art/recipes/`, or `addons/gd-tools` paths. Recorded in `.conductor/evidence/phase-4/qa/packaging-inspection.txt`. |
| Windows 640x360 QA capture | `godot --path . --rendering-driver opengl3 --resolution 640x360 --script C:\Users\Ansyar\AppData\Local\Temp\opencode\sg_phase4_qa_capture.gd` | 0 | 11 640x360 PNGs saved with `err=0`; state log confirms Card 1, Card 20, all four Sandbox seeds, locked Postcards, Garden Shed, Seed Note, and 20 unlocked postcards. Log: `.conductor/evidence/phase-4/qa/windows-capture.log`. |

Commands were run synchronously in the foreground. PowerShell did not expose `$LASTEXITCODE` reliably for `godot.exe`, so the Godot commands and the exact gate chain were invoked through `cmd /c` with redirection; each logged exit code was 0.

## QA Matrix

| Area | Automation and evidence | Status |
| --- | --- | --- |
| All 20 card solutions | `tests/test_mvp_qa_sweep.gd::test_all_twenty_cards_solve_through_controller_and_unlock_postcards_end_to_end` drives all 20 shipped cards through the public `SgPlayController` edit API, `Grow`, and playback ticks, asserting completion and validation for every card. `tests/test_sg_cards.gd` independently checks all 20 `SOLUTIONS`, deterministic simulation stop reasons, bloom targets, `keep_closed`, and max tiles. | verified |
| All 20 postcard unlocks, definitions, and renderings | Same end-to-end test records each card completion, saves and reloads the profile, then verifies 20 completed cards and 20 unlocked postcards in order. It opens `SgPostcardsPage` and checks all 20 entries unlocked, ids in card order, translated titles and Big Ideas matching the compiled translation, and non-empty art keys with non-fallback deterministic compositions. Existing `tests/test_sg_postcard_definition.gd`, `tests/test_sg_postcard_illustration.gd` (20 distinct deterministic compositions), and `tests/test_sg_postcards_page.gd` (locked/unlocked rows, Back focus, error queue, audio) pass in the full run. Windows captures: `07_postcards_locked.png`, `10_postcards_unlocked_top.png`, `11_postcards_unlocked_last.png`. | verified |
| Four Sandbox seeds | `tests/test_mvp_qa_sweep.gd::test_all_four_sandbox_seeds_cycle_settle_and_persist_through_profile` cycles `blank`, `two_brooks`, `quiet_corner`, and `crossroads`; checks 7x7 boards, starter tile counts 0/6/6/8, translated title and note keys, `Grow` settling to `KEY_STATUS_SANDBOX_SETTLED` within the tick cap, and saving/reloading each layout through `ProfileStore` with cards/postcards untouched. Existing `tests/test_sg_sandbox_presets.gd`, controller tests, and scene sandbox tests pass. Windows captures `03_sandbox_blank.png` through `06_sandbox_crossroads.png`. | verified |
| Profile persistence, recovery, and schema-v1 compatibility | New end-to-end test verifies save/load round-trip of all 20 completed cards and unlocks and each Sandbox seed layout. Existing `tests/test_profile_store.gd` (17 tests: corrupt/future recovery with `.bak`, atomic save, backup failure, signals, unchanged-write skip, completion idempotence, reset preserving settings), `tests/test_profile_schema.gd` (13 tests: valid/invalid/future fixtures and deterministic round-trip), and `tests/test_sg_profile_state.gd` (7 tests) pass in the full 430-test run. | verified (automated); physical device close/reopen check pending manual |
| Settings and audio wiring | Existing `tests/test_audio_director.gd`, `tests/test_audio_kit.gd`, `tests/test_display_preferences.gd`, `tests/test_garden_shed_page.gd` (volume, mute, Reduced Motion, display mode, reset confirmation, focus, 44x44 targets), and `tests/test_sg_play_scene.gd` (UI/SFX/ambience/pulse-hum cue wiring and settings persistence) pass in the full run. Windows capture `08_garden_shed.png` shows the settings page. | verified (automated); human audio listening and feel pending manual |
| Copy and accessibility audit | `tests/test_mvp_qa_sweep.gd::test_copy_and_accessibility_sweep_matches_compiled_translation` reads all 230 CSV rows and verifies each compiled `sg_strings.en.translation` message matches exactly, outer whitespace is absent, exclamation marks and banned/shame words are absent, and sentences are sentence case after placeholder stripping. Existing `tests/test_sg_cards.gd` enforces card/postcard copy rules and bans jargon. Existing `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, and `tests/test_sg_postcards_page.gd` cover palette-only binary-alpha art, nearest-neighbour presentation, WCAG contrast, 44x44 targets, 640x360 safe area, non-color-only cues, Reduced Motion, and keyboard/Back/Esc focus flows. None failed. | verified (automated) |
| Windows and Android export contract | `tests/test_export_presets.gd` (9 tests: presets, exclusions, runtime card/audio/translation inclusions, keystore/absolute-path absence, build ignored) passes. Both local exports exit 0. Windows executable 105,324,624 bytes, SHA-256 `477883E2E230FB8923EC70A7170E4782ED47B13372707ACB9DC3247A325B3BDB`; Android debug APK 78,695,881 bytes, SHA-256 `4C148C5B6843BA8E67810E2D74300E860947BB464E9833A00FF2F7EBA339874D`; archive inspection confirms runtime contents and exclusions. | verified (local exports and automated contract); physical Android device QA pending manual |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| FR-8 / AC-8 | QA sweep records pass/evidence for all 20 card solutions, 20 postcard unlocks, four Sandbox seeds, profile save/recovery, settings/audio wiring, copy/accessibility, and both platform exports; objective defects fixed; no speculative tuning | QA Matrix above; `tests/test_mvp_qa_sweep.gd` plus existing suites; 430/430 tests pass in `.conductor/evidence/phase-4/qa/final-gate.log`; export/smoke/capture logs and 11 Windows screenshots under `.conductor/evidence/phase-4/qa/`; packaging inspection record | verified |
| FR-9 / AC-9 | `docs/PLAYTEST.md` has the 15-minute five-tester protocol, observation prompts, success criteria, and privacy-safe notes; release checklist documents automated gates, artifact checks, manual signoff fields, and rollback guidance | `docs/PLAYTEST.md` (five anonymous slots T1-T5, all status fields "Not yet performed"; 15-minute script, observation prompts, success criteria, privacy-safe notes, bug/friction capture); `docs/RELEASE.md` (automated gates with exact commands, artifact naming/checks, required `main` checks, blank pending human signoff table, save compatibility/recovery, tag/release workflow expectations, rollback guidance) | verified (documents committed); manual signoff fields intentionally blank and pending |
| NFR-2 / AC-16 | Preserve 640x360 Storybook Garden, 44x44 touch targets, accessible contrast, non-color-only cues, nearest-neighbour palette-only art, Reduced Motion, keyboard/Back/Esc flows; docs mark manual checks pending | Existing art/theme/scene/page/focus/accessibility tests pass in full run; Windows 640x360 captures `01`-`11`; `docs/PLAYTEST.md` and `docs/RELEASE.md` mark human-only checks as pending. Physical Android device and human accessibility checks are not claimed as performed. | verified (automated); manual device checks pending |
| NFR-6 | Docs distinguish completed automated verification from pending human-only checks and never claim manual checks performed | `docs/RELEASE.md` separates automated gates and release-commit result fields from the "Pending human-only signoffs" table with blank owner/date/result fields for audio listening/feel, five-tester playtest, physical Android 10+ arm64 device QA, Android release signing, and release owner approval; `docs/PLAYTEST.md` starts with "not yet performed" and blank tester rows. This report marks manual items pending. | verified |

## Evidence Paths

- `.conductor/evidence/phase-4/qa/final-gate.log` — exact verification command output (format/lint, 430 tests, 92.4% lines / 83.1% branches, import; exit 0); uncommitted.
- `.conductor/evidence/phase-4/qa/smoke.log` — headless smoke log (exit 0); uncommitted.
- `.conductor/evidence/phase-4/qa/windows-export.log` — Windows release export log (exit 0); uncommitted.
- `.conductor/evidence/phase-4/qa/windows-export-smoke.log` — exported Windows executable headless smoke log (exit 0); uncommitted.
- `.conductor/evidence/phase-4/qa/android-export.log` — Android debug export log (exit 0); uncommitted.
- `.conductor/evidence/phase-4/qa/packaging-inspection.txt` — artifact sizes, SHA-256 hashes, and APK contents/exclusion inspection; uncommitted.
- `.conductor/evidence/phase-4/qa/windows-capture.log` — Windows 640x360 capture state and focus log; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/01_cards_card_01.png` — Cards tab, Card 1; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/02_cards_card_20.png` — Cards tab, Card 20; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/03_sandbox_blank.png` — Sandbox `blank` seed, 0 starter tiles; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/04_sandbox_two_brooks.png` — Sandbox `two_brooks` seed, 6 starter tiles; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/05_sandbox_quiet_corner.png` — Sandbox `quiet_corner` seed, 6 starter tiles; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/06_sandbox_crossroads.png` — Sandbox `crossroads` seed, 8 starter tiles; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/07_postcards_locked.png` — Postcards page with 0 unlocked entries; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/08_garden_shed.png` — Garden Shed settings page; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/09_seed_note.png` — Seed Note overlay with focus on Close; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/10_postcards_unlocked_top.png` — Postcards page with all 20 entries unlocked, top rows; uncommitted.
- `.conductor/evidence/phase-4/qa/screens/11_postcards_unlocked_last.png` — Postcards page scrolled to entry 20, all unlocked; uncommitted.
- `tests/test_mvp_qa_sweep.gd` and `.gd.uid` — new committed QA sweep test (3 tests); `docs/PLAYTEST.md` and `docs/RELEASE.md` — committed playtest and release documents.
- Temporary capture harness `C:\Users\Ansyar\AppData\Local\Temp\opencode\sg_phase4_qa_capture.gd` — outside the repository and not committed.

## Defects Found and Fixed

No product, content, copy, save, audio, export, or accessibility defects were found. No production source, card data, postcard data, translation, preset, or tooling file was changed in Phase 4.

One test-authoring issue occurred: the first local run of the new QA test failed on `SG_SHED_ON` (`On`) because the new sentence-case helper rejected a short capitalized word as all-caps. The helper was corrected to allow words that contain lowercase letters; the test then passed. This was a bug in the new test helper, not in the game.

**No speculative tuning:** no card difficulty, hint, progression, timing, balance, or copy changes were made. The existing 427 tests plus 3 new QA tests all pass.

## Deviations

None. Changes stayed within the Phase 4 touch list: `tests/`, `docs/`, and this verification file. Export build outputs and evidence remain uncommitted under ignored `.conductor/evidence/` and ignored `build/` paths.

## Notes

- **Pending human-only checks (not performed):**
  - Human audio listening and feel of the eight SFX, garden ambience, and pulse hum: pending, not yet performed.
  - Five-tester external playtest per `docs/PLAYTEST.md`: pending, not yet performed; all five tester slots remain blank.
  - Physical Android 10 or newer arm64 device QA: pending, not yet performed; the debug APK was built and inspected locally but not installed or run on a device.
  - Android release signing: pending, not yet performed; only a debug APK was exported, and preset keystore fields remain empty.
  - Release owner approval to tag and publish: pending, not yet performed; no tag was pushed, no PR opened, and `.github/workflows/release.yml` is Phase 5 work.
- Windows and headless smoke logs show Godot's forced-quit `ObjectDB instances were leaked at exit` / `resources still in use at exit` messages with exit 0; no script or asset load errors appear. The Android export log includes a benign `EditorSettings not instantiated` warning after export completion with exit 0.
- The new test uses an isolated `user://mvp_qa_sweep_test_profile.json` path and restores the original profile path/contents in `after_each`; the capture harness uses a temporary `user://phase4_qa_capture_profile.json` path and removes its files on exit.

## Primary verification

- Date: 2026-12-22
- Reported commits: `07a8e5d`, `113bd3a`, `bb57cbd`
- Guard: `phase_guard.py --track 20261222-signal-garden-mvp-release --phase 4 --reported-commits 07a8e5d,113bd3a,bb57cbd` returned `ok: true` with no state, secret, or outside-touch violations, clean working tree, and `can_squash: true`.
- Exact verification: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` exited 0. Format/lint clean; 430/430 tests passed; coverage 92.4% lines / 83.1% branches; headless import clean.
- Smoke: `godot --headless --path . --quit-after 2` exited 0 with only Godot forced-quit cleanup messages.
- Artifact inspection by primary: `build/windows/PocketWorkshop.exe` (105,324,624 bytes) and `build/android/PocketWorkshop-debug.apk` (78,695,881 bytes) exist with matching SHA-256 values recorded in `.conductor/evidence/phase-4/qa/packaging-inspection.txt`; APK inspection shows 468 entries, 0 forbidden dev paths, 20 cards, 20 postcards, compiled translation, 9 audio samples, and arm64-v8a only; 11 Windows 640x360 QA screenshots captured with err=0.
- Rework: primary requested a wording correction to `docs/RELEASE.md` (avoid archived track path and future-tense release workflow wording); subagent committed `bb57cbd`, primary re-ran the exact gate (430/430 tests) and confirmed the corrected wording.
- Docs review: `docs/PLAYTEST.md` contains the 15-minute script, five anonymous slots, prompts, success criteria, and privacy-safe notes, all marked not yet performed. `docs/RELEASE.md` separates automated gates/artifact checks from blank pending human-only signoff rows and documents save compatibility and rollback guidance.
- Accepted: FR-8, FR-9, NFR-2, NFR-6, AC-8, AC-9, AC-16 verified. No product defects were found and no speculative tuning was made. Pending human-only checks (audio listening/feel, five-tester external playtest, physical Android 10+ device QA, Android release signing, release-owner tag approval) remain not performed.
