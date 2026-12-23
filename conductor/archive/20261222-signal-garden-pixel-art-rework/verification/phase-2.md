# Phase 2 Verification — Signal Garden Pixel-Art Rework

- Track: 20261222-signal-garden-pixel-art-rework

- Phase: 2 — Remaining tile, VFX, and marker polish

- Date: 2026-12-23

- Branch: fix/20261222-signal-garden-pixel-art-rework

- Base commit: 514817b2edc322ed113d763a52001ede958c4cc3

- Head commit: 7b62dc3 (task commits 65a001d, ef88db2, 7b62dc3)

- Result: verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Baseline hygiene contracts (T1) | `gd-tools test tests/test_sg_art_hygiene.gd --compact` | 1 | Intended baseline failure before Phase 2 recipe changes: 8 total, 2 passed, 6 failed. Failing contracts cover passive tile wood rims/recessed plates/isolated pixels, valve shared housing, VFX contrast/outline/anchors, sheet metadata freshness, locked-marker brass language, and blocked-cell faceted shading. Captured in `.conductor/evidence/phase-2/t1-baseline-hygiene-failures.txt`. |
| Test format/lint (T1) | `gd-tools format tests/test_sg_art_hygiene.gd` and `gd-tools check --skip-test` | 0 | Formatting and gdlint passed after adding the repo-convention `# gdlint: disable=max-file-lines` header to the new hygiene test file. |
| Targeted hygiene after tiles (T2) | `gd-tools test tests/test_sg_art_hygiene.gd --compact` | 1 | Intended intermediate state: 8 total, 5 passed, 3 failed (remaining VFX/marker contracts not yet reworked). Captured in `.conductor/evidence/phase-2/t2-hygiene-after-tiles.txt`. |
| Art recipe validation/render (T2/T3) | `px_validate` and `px_render` (px MCP) for all 11 changed recipes | 0 (tool ok) | All 11 recipes validated `ok=true`. Rendered changed static PNGs and framed sheet PNG/meta pairs through `px`; framed `.sheet.json` copied byte-for-byte from `.sheet.meta.json` per repo convention. Repeat render into `.conductor/evidence/phase-2/repro/` was byte-identical for every base PNG, sheet PNG, `.sheet.meta.json`, and `.meta.json` (`determinism-check.txt`: `ALL_DETERMINISTIC=True`). |
| Targeted hygiene after VFX/markers (T3) | `gd-tools test tests/test_sg_art_hygiene.gd --compact` | 0 | 8 total, 8 passed, 0 failed, 0 skipped. Captured in `.conductor/evidence/phase-2/t3-hygiene-after-vfx.txt`. |
| Full verification gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Attempt 2 passed: `gd-tools check --skip-test` OK (format/lint passed, test skipped); `gd-tools test --coverage` ran 449 total, 449 passed, 0 failed, 0 skipped in 24.95s with 92.4% line coverage (threshold 80%) and 83.1% branch coverage (threshold 70%); `godot --headless --path . --import` exited 0. Attempt 1 reported 447 total, 446 passed, 1 failed with 92.4%/83.1% coverage, the sole failure being a transient 300s suite-process timeout in unrelated `test_sg_simulation_golden`; standalone retry passed 3/3 in 0.04s (`t-golden-standalone.txt`), and the attempt 1 log is preserved in `final-gate-attempt1.txt`. Full attempt 2 log: `final-gate.txt` (`GATE_EXIT=0`). |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-2 | Passive tiles use recessed wood/stone-rimmed plates with clean silhouettes and `<10` isolated pixels, and all active ports align on `12..19`; `sg_tile_valve` shares continuous brass ring/wood housing across open/closed frames; all eight tile silhouettes remain distinct and pass palette/frame checks. | `test_remaining_tiles_use_recessed_wood_rimmed_plates`, `test_tiles_align_ports_and_non_port_edges_stay_anchored`, `test_valve_frames_share_brass_wheel_housing`, `test_tile_and_ui_variants_are_pairwise_distinct`, generic recipe/sheet tests, `contact-sheet-1x/2x/4x.png`, `phase2-before-after-3x.png`. | PASS |
| AC-4 | VFX (`sg_pulse_light`, `sg_bloom_glow`, `sg_blocked_puff`) gain dark INK/BARK outlines and `>=3:1` contrast anchors against CREAM; `sg_locked_marker` uses the brass padlock visual language; `sg_blocked_cell` uses directional faceted shading; frame IDs/counts and durations (`>=120` ms) are preserved; `px_validate` passes for all changed recipes. | `test_vfx_frames_anchor_contrast_on_cream_and_stay_clean`, `test_vfx_and_valve_preserve_frame_ids_counts_and_durations`, `test_locked_marker_matches_brass_lock_language`, `test_blocked_cell_uses_directional_faceted_shading`, `recipe-contract-audit.txt`, `contact-sheet-1x/2x/4x.png`. | PASS |
| AC-7 | All changed renders are 32x32 gameplay frames (or sheets of 32x32 frames), binary-alpha, off-palette-free within the unchanged `main.0..19` 20-color palette, sheet metadata matches rendered dimensions, `.sheet.json` matches `.sheet.meta.json`, and repeat render is deterministic. | Generic static/framed/sheet tests in `tests/test_sg_art_contract.gd`, `tests/test_sg_art_hygiene.gd`, `recipe-contract-audit.txt`, `determinism-check.txt`, `repro/`. | PASS |
| AC-8 | New/updated regression tests fail on the pre-rework baseline and pass after the changes; full test/coverage gate passes at `>=80%` lines and `>=70%` branches. | Baseline 6 failures in `t1-baseline-hygiene-failures.txt`; post-rework 8/8 targeted hygiene tests (`t3-hygiene-after-vfx.txt`); full gate attempt 2 passed 449/449 tests with 92.4% lines and 83.1% branches (`final-gate.txt`, exit 0). | PASS |
| AC-9 | Evidence contains native-resolution and zoomed contact-sheet inspection for every changed asset/sheet, with residual visual limitations documented; no 9-slice textures were in Phase 2 Touches, so no 9-slice stretch examples apply to this phase. | `contact-sheet-1x.png` (native), `contact-sheet-2x.png`, `contact-sheet-4x.png`, `phase2-before-after-3x.png`, visual notes below. | PASS |

## Requirements Coverage

| ID | Evidence | Status |
| --- | --- | --- |
| FR-2 | Reworked passive/stateful tile recipes and sprites; `test_remaining_tiles_use_recessed_wood_rimmed_plates`, `test_tiles_align_ports_and_non_port_edges_stay_anchored`, `test_valve_frames_share_brass_wheel_housing`, `test_tile_and_ui_variants_are_pairwise_distinct`. | PASS |
| FR-4 | Reworked VFX/marker recipes and sprites; VFX contrast/outline, lock-language, and faceted-cell tests; frame ID/count/duration audit. | PASS |
| FR-7 | Recipe-only source changes rendered through `px`; 32x32 binary-alpha palette-only outputs; sheet metadata and deterministic repeat renders. | PASS |
| FR-8 | New `tests/test_sg_art_hygiene.gd` baseline contracts fail before rework and pass after (8/8 targeted); full gate attempt 2 passed 449/449 tests with coverage 92.4% lines / 83.1% branches. | PASS |
| FR-9 | Native (1x), 2x, 4x, and before/after visual inspection sheets under `.conductor/evidence/phase-2/`; residual limitations noted below. | PASS |
| NFR-1 | Godot 4.8, typed GDScript test, existing px MCP pipeline; no new runtime dependencies or third-party assets. | PASS |
| NFR-2 | Runtime frame sizes, frame IDs/counts, durations (`200`, `140`, `160` ms), 32x32 gameplay frames, and gameplay code untouched. | PASS |
| NFR-3 | Channel/port identity preserved; dark outlines and `>=3:1` CREAM contrast anchors added to VFX/markers; no rapid flashing introduced. | PASS |
| NFR-4 | Full configured verification gate attempt 2 passed: `gd-tools check --skip-test` OK, 449/449 tests passed at 92.4% line / 83.1% branch coverage, `godot --headless --path . --import` exited 0. | PASS |
| NFR-6 | Original project art only; no attribution changes needed. | PASS |

## Evidence Paths

- `conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-2.md` (this report)
- `.conductor/evidence/phase-2/t1-baseline-hygiene-failures.txt`
- `.conductor/evidence/phase-2/t2-hygiene-after-tiles.txt`
- `.conductor/evidence/phase-2/t3-hygiene-after-vfx.txt`
- `.conductor/evidence/phase-2/recipe-contract-audit.txt`
- `.conductor/evidence/phase-2/determinism-check.txt`
- `.conductor/evidence/phase-2/repro/` (repeat-rendered PNG/sheet/meta outputs)
- `.conductor/evidence/phase-2/contact-sheet-1x.png` (native-resolution contact sheet for all Phase 2 changed assets/frames)
- `.conductor/evidence/phase-2/contact-sheet-2x.png` (in-game-scale nearest-neighbor inspection sheet)
- `.conductor/evidence/phase-2/contact-sheet-4x.png` (zoomed nearest-neighbor inspection sheet)
- `.conductor/evidence/phase-2/phase2-before-after-3x.png` (baseline-versus-reworked comparison for all 11 changed assets)
- `.conductor/evidence/phase-2/baseline/` (baseline PNGs used for before/after sheet)
- `.conductor/evidence/phase-2/tiles-design-preview.txt`, `.conductor/evidence/phase-2/vfx-design-preview.txt` (design metrics)
- `.conductor/evidence/phase-2/gen_phase2_art.py` (deterministic recipe grid generator)
- `.conductor/evidence/phase-2/final-gate.txt` (full gate attempt 2 output; `GATE_EXIT=0`)
- `.conductor/evidence/phase-2/final-gate-attempt1.txt` (full gate attempt 1 output; transient `test_sg_simulation_golden` suite timeout)
- `.conductor/evidence/phase-2/t-golden-standalone.txt` (standalone `test_sg_simulation_golden` retry: 3/3 passed in 0.04s)

## Deviations

- `tests/test_sg_art_hygiene.gd.uid`: Godot 4 generates this `.uid` sidecar for the new typed GDScript test file; committed alongside `tests/test_sg_art_hygiene.gd` so the imported test resource keeps a stable UID. This is the only file outside the literal Touches list.
- No files outside Touches were changed. `.conductor/evidence/` artifacts are gitignored; this evidence report is left uncommitted for the primary state commit per the Phase 1 convention and phase brief allowance.

## Notes

- Visual inspection (native 1x, 2x, 4x nearest-neighbor contact sheets and before/after comparison): passive tiles now read as recessed wood/stone-rimmed plates around a darker CREAM_SHADOW interior, with clean rounded silhouettes and aligned `12..19` conduit bands. `sg_tile_straight` is a clean N-S stem with paired 2px leaf marks and no center diamond; `sg_tile_elbow` is a smooth N-E pipe with one corner leaf and no stray specks; `sg_tile_splitter` is an N-E-W tee with a circular wooden/moss hub; `sg_tile_bridge` is a raised terracotta stone arch over the N-S under-conduit with an underside drop shadow and no top nubs; `sg_tile_delay` is a clean brass-capped hourglass with warm sand and no side ticks; `sg_tile_valve` open/closed share the brass ring and wood plate around the green N-S conduit, with the closed frame adding a bolted terracotta shutter bar across the same housing.
- VFX/markers: `sg_pulse_light` frames grow an outlined gold star core with expanding cardinal rays and spark blocks; `sg_bloom_glow` frames progress from compact outlined gold/terracotta petals to an 8-petal ring, detached petals, and corner sparkle lights; `sg_blocked_puff` frames show an outlined cream-highlighted puff with brown underside, added side puffs, disperse fragments, and a settled puff; all VFX frames have `INK` silhouettes with `0` contrast/outline violations and 44-70% dark anchors. `sg_locked_marker` reads as a brass padlock matching the brass lock icon: outlined shackle, gold body with top-left catchlight, terracotta bottom shade, and dark keyhole. `sg_blocked_cell` is a chamfered rounded boulder with directional faceted shading: bright top-left `CREAM_LIGHT`/`CREAM_SHADOW` facets, mid `SOIL` faces, and `SOIL_DARK`/`BARK` bottom-right shadow, with `0` isolated pixels.
- Full gate: attempt 1 hit a transient runner timeout in the unrelated `test_sg_simulation_golden` suite (`Error: Godot process timed out after 300s running suite 'test_sg_simulation_golden'`); that suite passed standalone in 0.04s, and the exact full gate was rerun once (attempt 2) and passed with exit code 0 (check OK, 449/449 tests, 92.4% lines / 83.1% branches, Godot import OK). No code fixes were needed for the transient timeout. `git status` after the gate shows only this uncommitted evidence report; Godot import produced no `.import` changes.
- Recipe contract audit: all 11 recipes preserve palette, dimensions, version (`1` static, `1.4` framed), metadata, frame counts, IDs, and durations. Sheet timelines: valve `[closed 200]` total 200 ms; pulse_light `[ray1 140, ray2 140, ray3 140]` total 420 ms; bloom_glow `[spread 160, petals 160, sparkle 160]` total 480 ms; blocked_puff `[wobble 140, disperse 140, settle 140]` total 420 ms.
- Residual visual limitations: at 1x the splitter hub reads compact/square-ish and the straight/elbow leaf accents are subtle 2px marks; bloom `petals`/`sparkle` read as spaced geometric petals/lights rather than organic flower anatomy; `sg_blocked_puff` reads slightly critter-like at 2x zoom. None violate the Phase 2 contracts or palette/contrast requirements.
- `px_validate` reports `ok=true` for all 11 changed recipes; any non-blocking `px` banding/edge-contrast advisories on conduit port-edge pixels do not fail the CREAM-based contracts.

## Primary verification

- Date: 2026-12-23
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit: 0
- Results: format/lint/check passed; 449/449 tests passed (0 failed, 0 skipped; 11.18s); coverage 92.4% lines (threshold 80%) / 83.1% branches (threshold 70%); `godot --headless --path . --import` exited 0.
- Guard: `phase_guard.py --track 20261222-signal-garden-pixel-art-rework --phase 2 --reported-commits 65a001d,ef88db2,7b62dc3` returned `ok: true`; the Godot-generated `tests/test_sg_art_hygiene.gd.uid` is an accepted declared deviation.
