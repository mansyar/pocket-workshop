# Phase 5 Verification - Screen-Level Visual QA, Accessibility Polish, and Runtime Evidence

**Track:** `20261221-signal-garden-board-ui`
**Branch:** `feat/20261221-signal-garden-board-ui`
**Base:** `3de4bcb65fa4a256b9f4f72327a196fa80fe0bf5` (`conductor(plan): Mark phase 'Main scene switch, boot retirement, and brand/preset cleanup' as complete`)
**Head:** `522fe05413502327953e59ed8cbdd0c6d3e70241` (`fix(sg): polish phase 5 visuals, accessibility, and contracts`)
**Date:** 2026-12-21
**Status:** verified (runtime visual evidence + Windows and Android emulator launch checks; no physical Android device attached)

## Task-to-commit mapping

| Task | Scope | Commit |
| --- | --- | --- |
| P5.T1 | Runtime screenshot capture for all listed states, visual review and fixes (anchor warning, ActionRow overflow, completion note truncation, duplicate Grow icon, icon tinting, semantic tab icons, modal/accurate error overlay, 16px non-overlapping cue badges) | `522fe05413502327953e59ed8cbdd0c6d3e70241` |
| P5.T2 | Android debug export + AVD emulator probe/launch, touch/focus/lifecycle audit, scene/theme accessibility fixes, expanded play-scene/board tests | `522fe05413502327953e59ed8cbdd0c6d3e70241` |
| P5.T3 | Strengthened theme/art/scene/board contract tests, exact full gate, Phase 5 evidence | `522fe05413502327953e59ed8cbdd0c6d3e70241` |

Code, theme, and test fixes are combined into one conventional commit so every commit keeps the suite green (the old tab-icon/layout assertions changed together with the behavior). Evidence (`phase-5.md` and screenshots) is intentionally left uncommitted for the primary state commit. `build/` and `.conductor/evidence/` are gitignored and uncommitted.

## Files changed (committed)

- `games/signal_garden/ui/play_scene.gd`
  - Removed `size = VIEW_SIZE` from `_init()`, eliminating the `play_scene.gd:104` non-equal-opposite-anchors warning and the runtime offset/scale defect (scene previously rendered shifted to `(-320,-180)` at `1280x720`, showing only the top-left quadrant).
  - GrowButton no longer sets a separate icon (its gold medallion is baked into `ui_btn_grow_*`); UndoButton is text-only like Reset. Both remain ≥44×44 with translated labels.
  - ActionRow spacing tightened to 0; completion panel `CompletionContent` separation 4, CompletionNote minimum width 200 so "Beautifully grown. Ready for the next card?" wraps to 2 fully visible lines.
  - Tab icons are always semantic (`ui_icon_cards.png`, `ui_icon_sandbox.png`); active state is communicated by the raised `ui_tab_active.png` art plus the gold `ActiveTabMarker` bar and sprout corner mark.
  - Error overlay and dim are `MOUSE_FILTER_STOP` (modal, no click-through); dim alpha `0.35`; when zero valid cards remain, the message prefers `empty_state_key()` / `SG_LOAD_ERROR_NO_CARDS` instead of misleading "play the other cards" copy; partial fallback still reports the bad card.
- `games/signal_garden/ui/board_view.gd`
  - Signal Labels cues now use 16px font/icon, 24px badge height, 2px inset/gap, and a collision-avoiding lane/stack layout clamped inside the 208×208 board; added `get_signal_cue_badges()` for deterministic bounds/overlap tests.
- `common/ui/storybook_theme.tres`
  - All seven button-like variations use palette `CREAM_LIGHT` (`f9efd7`) for icon normal/hover/pressed/hover_pressed/focus colors instead of `INK`/`BARK`, preserving full-colour art icons; `icon_disabled_color` uses the same RGB at alpha `0.55`.
  - GrowButton content right margin 16→8 (medallion left margin 46 preserved); IconButton content left/right 10→6 and `h_separation` 6→4; PrimaryButton content left/right 14→10 and `h_separation` 8→4; CompletionPanel content left/right 18→14. Vertical/met-44px targets unchanged and guarded by theme + scene tests.
- `tests/test_sg_play_scene.gd`
- `tests/test_sg_board_view.gd`
- `tests/test_sg_theme_contract.gd`
- `tests/test_sg_art_contract.gd`

No art/recipe files (`art/recipes/{sg,ui}`, `assets/art/{sg,ui}`) needed changes; no px MCP edits were required. No controller/core/export-preset/project-settings/README/CHANGELOG/state files were modified. No new `.uid` sidecars were produced.

## P5.T1 — Runtime capture and visual review

### Capture harness

Throwaway GDScript harness (not committed) at `.conductor/evidence/phase-5/harness/capture.gd` (after capture it was archived to `C:\Users\Ansyar\AppData\Local\Temp\opencode\phase5-harness\capture.gd` so uncommitted scratch GDScript under `.conductor/evidence/` is not scanned by `gd-tools check`). It was run as a real windowed OpenGL process on the Windows desktop:

```text
godot --path . --rendering-driver opengl3 --resolution 640x360 --script .conductor/evidence/phase-5/harness/capture.gd
```

- Environment: Windows display 2560×1440, OpenGL API 3.3.0 NVIDIA 621.14, Compatibility renderer, RTX 3070 Ti laptop GPU.
- Harness behavior: `extends SceneTree`; per state it instantiates the real `res://games/signal_garden/ui/play_scene.tscn`, adds it to the root viewport (640×360), calls `initialize_for_paths(paths)`, drives the real scene/controller through cell clicks on `BoardView._gui_input`, button `pressed` signals, hint/tab/sandbox/error flows, and for playback stops the timer and calls the real `_on_playback_timer_timeout()` to capture deterministic mid-tick/paused/completion states. It reads `get_root().get_texture().get_image()` and writes 640×360 PNGs via `save_png`; every frame reported `size=(640, 360) err=0`, `CAPTURE_DONE`, exit 0 with no warnings/errors.
- A second throwaway windowed harness (`audit.gd`, same archive folder) walked card starts, selection/toggle/playback/pause/completion, solved dev_02 (filter + valve + elbow rotate loop), Sandbox, Seed Note and both error states; it reported `VIOLATIONS=0` for button ≥44×44 sizes, 16px safe bounds, ActionRow child containment, and completion-note visible-line count.
- Re-ran the capture harness after all fixes (including final theme disabled-alpha change); the 17 PNGs below are the final post-fix runtime frames. Helper crops/measure probes used during review are throwaway and not committed.

### Screenshots (all 640×360, 25–31 KB each)

Directory: `conductor/tracks/20261221-signal-garden-board-ui/verification/screenshots/phase-5/`

| State | File |
| --- | --- |
| Card 1 start (`dev_01`, header/goal/tray/board) | `card_01_start.png` |
| Card 2 start (`dev_02`, 6-tile tray, filter/valve) | `card_02_start.png` |
| Card 3 start (`dev_03`, constraints: sleep stays closed / up to 3 tiles, blocked cell) | `card_03_start.png` |
| Card 4 start (`dev_04`, 6-tile tray, blocked cell) | `card_04_start.png` |
| Tray tile selected (lifted selected slot + translated label) | `selection_tray_tile.png` |
| Placed editable filter selected + contextual "Switch filter" | `selection_placed_filter.png` |
| Placed editable valve selected + contextual "Open valve" | `selection_placed_valve.png` |
| Invalid nudge on blocked cell, gentle copy, no mutation | `invalid_nudge_blocked_cell.png` |
| Grow playback mid-tick (pulses, tick indicator updated) | `playback_mid_tick.png` |
| Paused playback (Grow becomes Resume; Pause/Resume wording) | `playback_paused.png` |
| Completion banner + inline Next card after real solve | `completion_banner.png` |
| Seed Note overlay with hint text + tile pictogram | `seed_note_overlay.png` |
| Missing card path + valid fallback, custom ErrorPanel + Continue | `error_missing_card.png` |
| No valid cards (malformed path only), disabled Continue, "no cards" copy | `error_no_valid_cards.png` |
| Sandbox future-track page, Cards \| Sandbox active marker, Cards return button | `sandbox_future_page.png` |
| Keyboard focus ring visible on Grow | `keyboard_focus_grow.png` |
| Reduced Motion + Signal Labels playback (static markers + 16px cues) | `playback_reduced_motion_signal_labels.png` |

### Visual review checklist and issues found/fixed

Checklist applied to every captured frame: 640×360 frame without clipping/overlap/truncation; 8px grid/16px safe margin; ≥16px body/button text (Grow 24px, headings 24px); warm palette and contrast; grayscale/shape/icon readability (no colour-only cues); custom Storybook chrome only; distinct focus/pressed/disabled/selected states; ≥44px targets and spacing; uncrowded board/tray/actions; polished completion/Seed Note/error/Sandbox; no hardcoded English copy (all visible copy resolves from `sg_strings.csv` and localized-copy tests).

Issues found and fixed during P5.T1.2:

1. **Scene offset + layout warning** (`play_scene.gd:104`): full-rect anchored root also assigned `size = VIEW_SIZE`; runtime warning and scene positioned at `(-320,-180)` size `1280x720`, clipping the UI to the top-left quadrant. Fixed by removing the explicit size in `_init()`; post-fix screenshots are centered 640×360 and smoke/import emit no warning.
2. **Dark/black button icons**: theme `icon_*_color` multiplied full-colour icons to INK/BARK silhouettes. Fixed to cream (`f9efd7`, disabled alpha `0.55`) across all button-like variations; icons now keep authored blue/gold/terracotta/green colours.
3. **Duplicate Grow icon**: GrowButton drew its own 24px icon on top of the medallion baked into `ui_btn_grow_*`. Removed the redundant `icon`; medallion is the FR-4 icon.
4. **ActionRow overflow/truncation**: "Close valve"/"Switch filter" (and "Grow again") extended past x=640. Compacted theme horizontal chrome (preserving vertical ≥44px targets and Grow's 46px medallion clearance), made Undo text-only, and set ActionRow separation 0. Worst case "Grow again" + "Undo" + "Switch filter" measures 182+49+139 = 370 ≤ 376 and every visible ActionRow child stays inside the row and safe rect; tests assert it.
5. **Completion note truncation**: "Beautifully grown. Ready for the next card?" lost "card?". Widened note minimum to 200, reduced completion content separation and panel side padding; note now wraps to 2 fully visible lines inside the panel (tests assert visible lines == line count and end within panel).
6. **Active tab icon was `ui_icon_grow.png`** (unrelated semantics). Tab buttons now keep semantic cards/sandbox icons always; active tab is still clearly marked by raised active stylebox art + gold `ActiveTabMarker` bar under the active tab (non-colour shape/position + style; tested).
7. **Error overlay non-modal/misleading copy**: dim/overlay used `IGNORE` (click-through) and showed "play the other cards" even when no valid card existed. Overlay/dim are now `STOP`, dim alpha 0.35, and zero-valid-card states show the gentle `SG_LOAD_ERROR_NO_CARDS` copy; partial-failure states keep the specific card message.
8. **Signal Labels cue badges**: 12px font, 18px badges, overlapping/clipped text at board edges. Now 16px font, 16px icon, 24px high badges, inset 2px with collision-free lane/stack placement clamped to the board; tests assert bounds and pairwise non-overlap for single and crowded ticks.
9. **Disabled icon state**: disabled icon colour now fades to alpha 0.55, complementing the flat lighter disabled stylebox (screenshot `sandbox_future_page.png`/`error_missing_card.png` confirm disabled prev/next/Continue remain visibly distinct).
10. Confirmed already-good states after fixes: card 1–4 headers/goals/constraints fit with wrapped goal text; tray slots show lifted gold selection and labels; Seed Note pictogram/text/Close fit; Sandbox custom page and large Cards return; focus ring visible on Grow (green outline in `keyboard_focus_grow.png`); no English-only hardcoded copy found.

## P5.T2 — Android export, device probe, and touch/focus/lifecycle audit

### Android export

- Prepared `build/android` (gitignored) and ran synchronously:

```text
godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk
```

- **Exit code:** `0`; export log: `.conductor/evidence/phase-5/android-export.log` (`[ DONE ] export`, log also contains non-fatal `EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"` engine message).
- **APK:** `build/android/PocketWorkshop-debug.apk`, `78,244,455` bytes, built 2026-12-21 21:00:21 +11:00.
- **Configuration (SDK `build-tools/36.1.0/aapt2.exe dump badging`):** package `com.mansyar.pocketworkshop`, versionCode `1`, versionName `1.0.0`, label `Pocket Workshop`, minSdk `29`, targetSdk/compileSdk `36`, debuggable, native-code `arm64-v8a`.
- Note: an earlier overlapping export invocation collided with Gradle `clean` while another Godot export process was still finishing; after ensuring no Godot process remained, the clean synchronous export above exited 0 and produced the APK verified here.

### Device / emulator probe

Probe logs: `.conductor/evidence/phase-5/android-device-probe*.log`; emulator screenshot: `.conductor/evidence/phase-5/android-launch-long-30.png`.

- SDK at `C:\Users\Ansyar\AppData\Local\Android\Sdk`; `adb` 1.0.41, `emulator.exe` present.
- `adb devices -l`: no physical devices attached.
- `emulator -list-avds`: `Pixel_5_API_30`, `Pixel_5_API_36`; AVDs exist with x86/x86_64 system images. `Pixel_5_API_36` reports `ro.product.cpu.abilist=x86_64,arm64-v8a` (arm64 translation enabled).
- Attempt 1 (`Pixel_5_API_36`, `-no-window -gpu swiftshader_indirect`): installed (`Success`), launched to foreground `com.mansyar.pocketworkshop/com.godot.game.GodotAppLauncher`, but logcat showed GLES shader link failure (`Fragment shader active uniforms exceed GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)`) and the screenshot was `#f9efd7` only (no rendered UI).
- Attempt 2 (`-no-window -gpu host`): installed/launched, OpenGL ES 3.1 via host NVIDIA GPU, no shader errors, but a 10 s screenshot was still the splash/clear colour (arm64-translated startup takes longer under emulator).
- Attempt 3 (windowed, `-gpu host`): installed (`Success`), launched, and the Signal Garden start screen rendered at 640×360 integer-scaled 3× within the 2340×1080 emulator display after ~30 s (boot splash visible at 15 s; full UI at 30 s and 45 s; logcat had only a cached-shader warning/header mismatch that recompiled). The rendered frame matches the desktop layout: header/title/goal, tray, board, Grow/Undo, Turn/Remove/Seed note/Reset, Cards/Sandbox tabs, prev/next, 16px safe margins and readable text.
- Result: Android debug APK builds and launches/renders on the available AVD emulator with host GPU; touch interaction was not scripted, and no physical Android device was attached. Physical-device QA remains under the workflow manual exception ("Physical Android device check when emulator is unavailable"), with emulator launch/render evidence recorded; no claim of physical device or full touch QA is made. All emulator/adb/Gradle processes were stopped after probing (`adb kill-server`, `adb emu kill`, `gradlew --stop`).

### Touch/focus/lifecycle audit

- **Hit targets:** discrete buttons/tabs/tray slots use scene `custom_minimum_size ≥ 44×44` and theme vertical metrics; 32×32 board cells keep `HIT_SNAP_PADDING = 8px` (48×48 effective snap target). Windowed audit harness confirmed every visible Button in card starts, selection, playback, pause, completion, Sandbox, Seed Note and error states is ≥44×44 and within the 16px safe rect (`x 16..624`, `y 16..344`); no violations.
- **No hover/right-click-only paths:** all actions exist as visible/toggle buttons (turn, remove, hint/Seed note, reset, Grow/Pause/Resume/Grow again, Undo, contextual valve/filter, tabs, prev/next, completion Next, error Continue, Seed Close, Sandbox return) plus keyboard accelerators (Space Grow/Pause/Resume, Ctrl+Z Undo, H Hint); focus chain is wired and tested; focus ring visible on Grow capture and focus styleboxes exist for all buttons/tabs/slots.
- **Keyboard accelerators match visible buttons:** existing shortcut/focus tests pass; new tests verify tab active non-colour marker, semantic icons, compact ActionRow containment, completion note lines, modal error overlay and accurate zero-card message.
- **Playback timer lifecycle:** existing tests cover start/stop on Grow/pause/resume/replay, tab switch, hint open, card navigation, Sandbox, stale timer callbacks, exit_tree, and completion stopping; error overlay now blocks input and `_refresh_timer` keeps playback stopped in error/sandbox/hint states. No timer regressions found.
- **Reduced Motion / Signal Labels:** flags default off; reduced-motion playback emits static markers/settles without flourish; signal-label badges fit within the board and do not overlap; tested in board and scene suites.
- **Warnings/layout:** `play_scene.gd:104` warning removed; headless smoke and windowed capture emit no layout/script warnings.

## P5.T3 — Expanded tests

`tests/test_sg_play_scene.gd`:
- Updated scene contract: Grow/Undo have no redundant icon; tab icons semantic; ErrorOverlay/ErrorDim are `MOUSE_FILTER_STOP`.
- Completion test asserts note line count ≤2, visible lines == line count, and note right edge inside the completion panel.
- Error tests assert modal dim/overlay, dim alpha ≥0.3, zero-valid-card copy (no "other cards" text) for single missing file while keeping the specific load-error message for missing+valid fallback.
- Sandbox test asserts semantic icons remain on both tabs, active marker gold `GOLD_LIGHT`, marker position under active tab.
- Reduced-motion playback asserts `get_signal_cue_badges()` matches cues and stays within the 208×208 view.
- New `test_action_row_fits_longest_labels_and_tabs_mark_active_without_colour`: solves `dev_02` via real controller/scene interactions, selects filter after completion to force "Grow again" + "Undo" + "Switch filter", asserts all ActionRow children fit row/safe rect at ≥44×44, completion note fully visible, tab icons unchanged, tab active/inactive textures distinct and marker under the active tab.

`tests/test_sg_board_view.gd`:
- Existing signal-label test extended with badge font/height constants, in-bounds rects (inset 2px), 24px height and pairwise non-overlap.
- New `test_signal_label_badges_stack_without_overlap_for_crowded_ticks`: crowded emission/block tick produces ≥6 badges, all in bounds and pairwise non-overlapping.

`tests/test_sg_theme_contract.gd`:
- Updated IconButton horizontal target assertion for compact chrome (vertical ≥44 preserved; scene enforces 44×44 via custom minimum).
- New `test_button_icon_colors_keep_art_untinted_and_fade_when_disabled`: all seven button types use `f9efd7` full-opacity icon colours and disabled alpha in (0.3, 0.9).
- New `test_action_row_chrome_is_compact_while_targets_and_panels_keep_padding`: asserts IconButton/GrowButton/PrimaryButton/CompletionPanel spacing invariants and vertical target padding.

`tests/test_sg_art_contract.gd`:
- Extended `test_tile_and_ui_variants_are_pairwise_distinct` with pairwise-distinct slot states (normal/hover/selected/focus/disabled).
- New `test_grow_button_medallion_is_baked_into_its_states`: confirms grow normal art contains gold medallion + leaf sprout and that disabled state fades the medallion art (justifying no separate Grow icon).

Net test count: 247 → 252 (5 new tests, 4 extended tests).

## Exact gate and smoke

Exact command run synchronously in foreground from `D:\Projects\pocket-workshop` (log: `.conductor/evidence/phase-5/full-gate.log`):

```text
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

- **Exit code:** `0`
- **Format/lint:** `[OK] No lint issues found.`, `[OK] format: passed`, `[OK] lint: passed`, tests skipped for `check --skip-test`.
- **Tests:** `252 total, 252 passed, 0 failed, 0 skipped` in `2.69s`; `[OK] All 252 test(s) passed.`
- **Coverage:** `96.4%` lines (threshold 80%), `91.2%` branches (threshold 70%). Uncovered report lists only measured core/controller files (`card_definition.gd`, `card_validator.gd`, `simulation.gd`, `play_controller.gd`); presentation exclusions unchanged.
- **Godot import:** `Godot Engine v4.8.stable.official.6b1d9928d`, exit 0, no errors.

Headless smoke (foreground, synchronous; log `.conductor/evidence/phase-5/headless-smoke.log`):

```text
godot --headless --path . --quit-after 2
```

- **Exit code:** `0`; only the engine banner; no script errors, no layout/anchor warnings (the prior `play_scene.gd:104` warning is gone), no crash.

## Acceptance criteria status

| AC | Status | Evidence |
| --- | --- | --- |
| AC-2 | Verified | Board renders blocked cells, sources/channels, flowers/required/accumulated/bloomed, tiles with valve/filter/gate frames, locked markers, selection; art contract pairwise-distinct silhouettes/states; post-fix screenshots card starts, selection, playback mid-tick, reduced-motion/signal-labels; board unit tests pass. |
| AC-3 | Verified | Tray/board edit tests cover place/select/rotate/remove/valve/filter, invalid nudge no mutation, locked/fixture rejection, playback edit lock, ≥44×44 controls and keyboard focus; runtime audit zero violations; focus-ring screenshot; tap/mouse paths tested. |
| AC-4 | Verified | Playback/pause/resume/replay/completion and failed-validation gentle copy tests pass; completion screenshot driven by real solve; mid-tick/paused screenshots; Reduced Motion/Signal Labels presentation tested (16px non-overlapping cues). |
| AC-5 | Verified | Undo/Reset/history/card-switch/Seed Note tests pass; Seed Note pauses playback, preserves board/completion, closes cleanly, fallback icon covered; screenshot seed_note_overlay. |
| AC-6 | Verified | Theme contract (custom styles/states, palette-only colors, contrast, icon colors, 9-slice textures) and art contract (recipes/renders/sheets/palette/tile/UI states/icons) pass; runtime review confirms Storybook coherence, no stock chrome/greybox panels; no art changes needed. |
| AC-7 | Verified | 640×360 screenshots show header title/goal/constraints, progress, prev/next, board, tray, actions, Cards \| Sandbox tabs with non-colour active marker, Sandbox page and return; all visible copy localized (localized-copy tests + review); keyboard shortcuts/focus chain tested. |
| AC-9 | Partially verified (honest) | Windows visual/touch-layout spot-check completed across all captured states; Android debug APK exported and launched/rendered on available AVD emulator with host GPU; no physical Android device attached, emulator touch interaction not scripted, physical-device manual exception recorded; README/CHANGELOG updates are Phase 6 scope. |

## Deviations

1. The throwaway capture/audit harness was authored and run under `.conductor/evidence/phase-5/harness/` as required, then archived to `C:\Users\Ansyar\AppData\Local\Temp\opencode\phase5-harness\` before lint so uncommitted scratch GDScript under `.conductor/evidence/` (ignored by git but scanned by gd-tools) would not fail the lint gate.
2. All code/theme/test fixes landed in one conventional commit (`522fe05`) instead of per-task commits, keeping every commit green because existing tests asserted the old tab-icon behavior and IconButton margins.
3. No art/recipe edits or px MCP regeneration were needed; no new `.uid` sidecars.
4. Physical Android device QA is covered only by the manual exception (no device attached) plus the AVD emulator launch/render observation above; emulator SwiftShader GLES failed shader linking, while host-GPU windowed emulator rendered after ~30s arm64-translation startup.
5. `write` produced `verification/phase-5.md` and screenshots remain uncommitted as intended evidence.

## Blockers

None.

## Notes

- Evidence screenshots are 17 PNGs totaling ~0.45 MB; Godot import-generated `*.png.import` sidecars in the evidence directory were removed so only PNG evidence remains.
- `.conductor/evidence/phase-5/` logs kept (gitignored): `full-gate.log`, `headless-smoke.log`, `android-export.log`, `android-device-probe.log`, `android-device-probe-host.log`, `android-device-probe-window.log`, `android-device-probe-long.log`, `android-launch*.png`.
- README/CHANGELOG preview/test count updates are intentionally deferred to Phase 6 (`Documentation sync`).

## Primary verification

The primary orchestrator independently verified Phase 5 on 2026-12-21 at reported head `522fe05413502327953e59ed8cbdd0c6d3e70241`:

- Guard/evidence checks: clean committed tree with only intended uncommitted evidence (`verification/phase-5.md` and `verification/screenshots/phase-5/`); all committed changes are in Phase 5 Touches (`common/ui/storybook_theme.tres`, `games/signal_garden/ui/board_view.gd`, `games/signal_garden/ui/play_scene.gd`, four test files); no state/secret violations; no new `.uid` sidecars.
- Independently reran the exact full gate from `D:\Projects\pocket-workshop`: `gd-tools check --skip-test` passed format/lint; `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` passed 252/252 tests in 2.83s with 96.4% lines / 91.2% branches (exclusions unchanged: only `play_scene.gd` and `board_view.gd` presentation glue; `play_controller.gd` and core remain measured); `godot --headless --path . --import` exited 0.
- Visually inspected key runtime screenshots (`card_02_start.png`, `completion_banner.png`, `playback_mid_tick.png`, `sandbox_future_page.png`): 640×360 frames fill correctly with no quadrant offset, custom Storybook chrome, readable text, semantic tabs, no clipping in completion/ActionRow states, and non-colour active/selection cues.
- Accepted deviations: consolidated conventional commit `522fe05` to keep tests green; throwaway harness archived outside repo; no art/recipe edits required; Android physical-device QA remains a recorded manual exception with honest AVD emulator launch/render evidence and no claim of scripted touch/device QA. The `play_scene.gd:104` anchor warning is fixed and headless smoke is clean per evidence.
- AC-2 through AC-7 pass; AC-9 is accepted as implemented with the documented manual exception, to be reiterated in final handoff/PR notes. Phase 6 documentation sync remains.
