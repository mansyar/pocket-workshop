# Phase 3 Verification - Signal Garden Pixel-Art Rework

- Track: 20261222-signal-garden-pixel-art-rework
- Phase: 3 - UI 9-slice surfaces, theme margins, and docs
- Date: 2026-12-23
- Branch: fix/20261222-signal-garden-pixel-art-rework
- Base commit: 276c9db52deefbf86fbc68fa9a40ca549f6f528c
- Head commit: 802b5c472e248a69e25d3a9804087880bd5e1695 (task commits a492067, ba98ca8, 60af584, 802b5c4)
- Result: verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Baseline 9-slice contracts (P3.T1) | `gd-tools test tests/test_sg_ui_9slice_contract.gd --compact` | 1 | Intended baseline failure on v0.1.0: 6 total, 2 passed, 4 failed. Failures covered theme/recipe margin mismatch (`ui_panel_storybook` 17px vs 12px), stretch-zone uniformity, corner-only ornaments, and soft storybook corner silhouette. Preserved state counts/sizes, Grow medallion, and binary-alpha/palette checks passed baseline. Log: `.conductor/evidence/phase-3/t1-baseline-9slice-failures.txt`. |
| Recipe validation/render (P3.T2) | `px_validate` and `px_render` (px MCP) for all 32 in-scope UI recipes | 0 (tool ok) | All 32 recipes validated `ok=true` with 0 error findings and rendered to `assets/art/ui/*.png`. All recipes remained static (`version: 1`, no frames/sheets), palette-only `main.0..19`, binary alpha. |
| Intermediate targeted contracts (P3.T2 before theme update) | `gd-tools test tests/test_sg_ui_9slice_contract.gd --compact` | 1 | Expected intermediate failure: 6 total, 4 passed, 2 failed (`ui_panel_storybook` theme margins still 17px and `ui_btn_secondary_focus` accent-family mapping). Captured in `.conductor/evidence/phase-3/t2-9slice-before-theme-update.txt`; fixed in P3.T3. |
| Targeted contracts after rework/theme (P3.T3) | `gd-tools format tests/test_sg_theme_contract.gd tests/test_sg_ui_9slice_contract.gd` then `gd-tools test tests/test_sg_ui_9slice_contract.gd tests/test_sg_theme_contract.gd tests/test_sg_art_contract.gd --compact` | 0 | Formatting already clean; 34 total, 34 passed, 0 failed, 0 skipped. Log: `.conductor/evidence/phase-3/t3-targeted-contracts.txt`. |
| Visual evidence generation (P3.T2/T4) | `python .conductor/evidence/phase-3/make_evidence.py` | 0 | Generated native 1x and 3x zoomed contact sheets, 32 per-texture stretched 9-slice images (native 2x + wide/medium/tall stretched sizes), phase-3 and baseline combined stretched seam sheets, and stretch uniformity report (`PASS`: 0 stretch-band variation, 1 center color for all 32 textures). |
| Deterministic repeat render (P3.T2) | `px_render` to `.conductor/evidence/phase-3/repro/` plus SHA-256 comparison against `assets/art/ui/` | 0 | 32/32 repeat-rendered PNGs byte-identical; mismatches=0. Log: `.conductor/evidence/phase-3/determinism_check.txt`. |
| Full verification gate attempt 1 | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 1 | Check passed; 455 total, 454 passed, 1 failed (`test_release_workflow.test_release_version_metadata_and_notes_list_pending_manual_checks` asserted changelog must not contain `## [Unreleased]`). Caused by the initial changelog placement; moved the RM-9 entry under the existing `[0.1.0]` section. Log: `.conductor/evidence/phase-3/final-gate-attempt1.txt`. |
| Full verification gate attempt 2 (final) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2` | 0 | Passed: `gd-tools check --skip-test` OK (format/lint passed, test skipped); 455 total, 455 passed, 0 failed, 0 skipped in 18.50s with 92.4% line coverage (threshold 80%) and 83.1% branch coverage (threshold 70%); `godot --headless --path . --import` exited 0; smoke `godot --headless --path . --quit-after 2` exited 0. Log: `.conductor/evidence/phase-3/final-gate.txt` (`GATE_EXIT=0`). |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-5 | Every changed UI 9-slice texture passes the stretch-zone uniformity check against its declared margins, retains corner-only ornaments, preserves state counts and minimum sizes, and keeps the Grow medallion contract. | `tests/test_sg_ui_9slice_contract.gd` tests (`test_theme_margins_match_declared_nine_slice_contract`, `test_stretch_bands_are_uniform_and_centers_are_flat`, `test_ornaments_stay_inside_unstretched_corner_regions`, `test_soft_storybook_corner_silhouettes`, `test_preserve_state_counts_sizes_and_grow_medallion`), `tests/test_sg_art_contract.gd` (unchanged Grow medallion/distinctness/palette tests), `stretch_uniformity_report.txt`, 32 per-texture stretched images, `stretched_contact_sheet_phase3.png`. Corners use radius-5 silhouette `(3,1,1,0,0)`; all 32 textures report 0 band variation and 1 flat center color. | PASS |
| AC-6 | Theme margin tests pass with `ui_panel_storybook` at `12 px` margins and all changed stylebox margins matching recipes; no unrelated theme properties changed. | `tests/test_sg_theme_contract.gd` updated `test_storybook_panel_texture_margins_keep_corner_vines_unstretched` (12.0px for StorybookPanel/Panel/PanelContainer/TabContainer/TooltipPanel + corner-only vine check) and all other theme tests; `scope-diff-audit.txt` theme diff shows only the three `ui_panel_storybook` stylebox margin blocks (`StyleBoxTexture_yi4d0`, `g7ya3`, `gg08m`) changing 17.0 -> 12.0; all content margins, colors, fonts, and other styleboxes unchanged; `test_sg_theme_contract.gd` 34/34 targeted pass and full gate pass. | PASS |
| AC-7 | All changed renders are binary-alpha, off-palette-free, within the unchanged 20-color palette, and sheet metadata matches rendered dimensions; repeat render is deterministic. | `tests/test_sg_art_contract.gd` UI checks, `tests/test_sg_ui_9slice_contract.gd` palette/alpha test, `px_validate` all 32 `ok=true`, `determinism_check.txt` (32 checked, 0 mismatches), `repro/` repeat renders; all UI recipes stay static (no sheets). | PASS |
| AC-8 | New/updated regression tests fail on the v0.1.0 baseline and pass after the changes; full test/coverage gate passes at `>=80%` lines and `>=70%` branches. | Baseline 4 intended failures in `t1-baseline-9slice-failures.txt` (2 preserved guards passed); post-rework 34/34 targeted contracts in `t3-targeted-contracts.txt`; full gate attempt 2 passed 455/455 tests with 92.4% lines and 83.1% branches (`final-gate.txt`, exit 0). | PASS |
| AC-9 | Evidence file contains native-resolution render/contact-sheet inspection and 9-slice stretch examples for all changed assets. | `native_contact_sheet.png` (1x), `zoomed_contact_sheet.png` (3x), `stretched_contact_sheet_phase3.png`, `stretched_contact_sheet_baseline.png` (before/after), `stretched/<name>_stretched.png` for all 32 textures (native 2x + wide/medium/tall stretched), `stretch_uniformity_report.txt`; visual inspection notes and residual limitations below. | PASS |
| AC-10 | Diff contains no changes to icons/brand, audio, palette colors, UI behavior/layout, postcard illustrations, or other out-of-scope files; full configured checks pass. | `scope-diff-audit.txt`: Phase 3 changed 32 UI recipes, 32 UI PNGs, theme margins, 2 UI contract tests (+ generated UID sidecar), and `CHANGELOG.md`; 0 out-of-scope icon/brand/audio/palette/UI-behavior/postcard/docs files; Phase 1/2 files untouched in Phase 3; complete track diff audited; full gate exit 0. | PASS |

## Requirements Coverage

| ID | Evidence | Status |
| --- | --- | --- |
| FR-5 | All 32 UI 9-slice recipes reworked to soft radius-5 storybook corners, corner-only leaf/gold vine/flower ornaments, uniform stretch bands, flat centers; state counts, minimum sizes, and baked Grow medallion preserved; `tests/test_sg_ui_9slice_contract.gd`. | PASS |
| FR-6 | `common/ui/storybook_theme.tres` `ui_panel_storybook` margins 12px for every referencing stylebox; all other theme properties unchanged; `tests/test_sg_theme_contract.gd`. | PASS |
| FR-7 | All UI art changes originate in `.px.json` recipes and rendered via `px`; binary-alpha, palette-only `main.0..19`; deterministic repeat render; `px_validate` 32/32 ok. | PASS |
| FR-8 | New 9-slice contract failed 4/6 checks on v0.1.0 baseline and passes after rework/theme alignment; updated theme contract; full gate 455/455 with 92.4%/83.1% coverage. | PASS |
| FR-9 | Native, zoomed, and stretched 9-slice seam evidence for every in-scope UI texture, before/after baseline comparison, uniformity report, and residual limitations recorded. | PASS |
| NFR-1 | Godot 4.8, typed GDScript tests, existing px MCP pipeline; no new runtime deps or third-party assets. | PASS |
| NFR-2 | UI state counts, minimum 44x44 texture dimensions, Grow medallion, runtime theme content margins, and all gameplay/UI code untouched. | PASS |
| NFR-3 | Existing palette/WCAG theme contrast tests pass; focus rings and distinct state palettes preserved; no flashing introduced. | PASS |
| NFR-4 | Full configured gate passed on attempt 2 (check OK, 455/455 tests, 92.4% lines / 83.1% branches, Godot import OK, smoke quit-after-2 exit 0). | PASS |
| NFR-5 | Diff bounded to Phase 3 Touches (plus generated test UID sidecar); no unrelated code/audio/UI behavior changes; complete track audit in `scope-diff-audit.txt`. | PASS |
| NFR-6 | Original CC BY 4.0 project art rendered from committed px recipes; `CREDITS.md` reviewed and unchanged (its original-art statement and `art/recipes/ui/*.px.json -> assets/art/ui/*.png` row remain accurate). | PASS |

## Evidence Paths

- `conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-3.md` (this report)
- `.conductor/evidence/phase-3/t1-baseline-9slice-failures.txt` (intended baseline failures)
- `.conductor/evidence/phase-3/t2-9slice-before-theme-update.txt` (expected intermediate failures)
- `.conductor/evidence/phase-3/t3-targeted-contracts.txt` (34/34 targeted contracts pass)
- `.conductor/evidence/phase-3/final-gate-attempt1.txt` (attempt 1 failure due changelog `[Unreleased]` guard)
- `.conductor/evidence/phase-3/final-gate.txt` (final full verification gate, `GATE_EXIT=0`)
- `.conductor/evidence/phase-3/scope-diff-audit.txt` (Phase 3 + complete-track scope/diff audit)
- `.conductor/evidence/phase-3/stretch_uniformity_report.txt` (all 32 textures: 0 stretch-band variation, 1 center color)
- `.conductor/evidence/phase-3/determinism_check.txt` (32 repeat renders byte-identical, 0 mismatches)
- `.conductor/evidence/phase-3/repro/` (repeat-rendered PNGs for determinism check)
- `.conductor/evidence/phase-3/baseline/` (baseline v0.1.0 UI PNGs used for before/after comparison)
- `.conductor/evidence/phase-3/native_contact_sheet.png` (native 1x contact sheet, all 32 UI textures grouped by family)
- `.conductor/evidence/phase-3/zoomed_contact_sheet.png` (3x nearest-neighbor contact sheet, all 32 UI textures)
- `.conductor/evidence/phase-3/stretched_contact_sheet_phase3.png` (reworked 9-slice seam sheet: native + wide 148x76 + tall 112x104 per texture)
- `.conductor/evidence/phase-3/stretched_contact_sheet_baseline.png` (baseline v0.1.0 stretched seam comparison)
- `.conductor/evidence/phase-3/stretched/` (32 per-texture stretched examples: native 2x, wide 144-160x68-72, medium 96-112x88, tall 88-96x112)
- `.conductor/evidence/phase-3/gen_phase3_ui.py` (deterministic recipe generator with uniformity/corner/medallion assertions)
- `.conductor/evidence/phase-3/make_evidence.py` (contact sheet and stretched seam renderer)
- `.conductor/evidence/phase-3/analyze_9slice.py` (baseline 9-slice uniformity analysis helper)

## Deviations

- `tests/test_sg_ui_9slice_contract.gd.uid`: Godot 4 generated this `.uid` sidecar for the new typed GDScript test file; committed alongside `tests/test_sg_ui_9slice_contract.gd` (same convention as Phase 2 `tests/test_sg_art_hygiene.gd.uid`). This is the only file outside the literal Phase 3 Touches list.
- `CHANGELOG.md`: the RM-9 entry is recorded as `### Changed` under the existing `## [0.1.0] - 2026-12-22` heading instead of a new `## [Unreleased]` heading, because unchanged `tests/test_release_workflow.gd` asserts the changelog does not contain `## [Unreleased]`. No project version, release notes, or release metadata were changed.
- Recipe metadata convention: `px_validate` rejects unknown recipe meta keys (`E_BAD_META`; accepted `meta` keys are only `name,width,height,alpha_mode,profile`), so the per-texture 9-slice margins cannot be stored in `.px.json` metadata; they are declared and checked in `tests/test_sg_ui_9slice_contract.gd` and matched against `common/ui/storybook_theme.tres`, as permitted by the spec's recipe-metadata/tests wording. No `.px.json` wrapper or palette/anchors schema changes were made.

## Notes

- Design: all 32 in-scope textures use the same soft storybook body geometry: transparent 1-2px outer inset with radius-5 rounded silhouette insets `(3,1,1,0,0)`, depth-rimmed border/fill rings, a flat single-color center, and 4x4/3x3 corner-only vine, leaf, gold-flower, or ghost motifs strictly inside corner bounds. State palettes, anchor pivots, recipe version/meta/palette wrappers, and dimensions are unchanged.
- Margins used and verified against theme: `ui_panel_storybook` 12/12/12/12 (theme updated 17 -> 12 for `StyleBoxTexture_yi4d0`, `g7ya3`, `gg08m`), `ui_tray_frame` 14 all, `ui_card_header` 16/12/16/12, `ui_seed_note` 16/14/16/14, `ui_frame_completion` 20 all, `ui_frame_error` 20 all, `ui_sandbox_frame` 18 all, `ui_btn_primary_*` and `ui_btn_secondary_*` 14 all, `ui_btn_grow_*` 35/38/13/8, `ui_tab_*` 14/14/14/12, `ui_slot_*` 12 all. Theme diff is limited to 12 margin-line replacements (24-line diff); no content margins, colors, fonts, base types, or other styleboxes changed.
- `ui_btn_grow_*` keeps the baked 64x48 medallion in its existing left corner region (margins 35/38/13/8) with clean uniform rows/columns outside the corner, preserving the Grow medallion contract (normal/active gold/leaf counts, disabled ghost variant distinct) while eliminating the old diagonal-chamfer vertical-band warp visible in `stretched_contact_sheet_baseline.png`.
- `ui_tab_active` gold bar now spans only the flat lower face rows inside the bottom stretch band without touching top/left/right corners; `ui_seed_note` tape/pin/fold motifs became corner-only leaf vines; `ui_frame_completion`/`ui_frame_error`/`ui_sandbox_frame` accents no longer sit in edge bands; `ui_slot_*` sparkles/vines are strictly corner-only and no longer deform when slots stretch beyond 48x48.
- Visual inspection: native/zoomed sheets show crisp rounded storybook panels and clear state differentiation (gold primary, cream secondary, green/gold focus rings, muted disabled, baked Grow medallion, active tab gold bar, slot selected/hover/focus accents). Stretched phase-3 sheet and all 32 per-texture examples show clean corners, uniform edge bands, and flat centers with no streaks or smeared ornaments; the baseline comparison sheet shows the prior smears/warps.
- Residual visual limitations: corner vine/flower motifs are intentionally tiny 4x4/3x3 pixel accents at 1x (subtle but readable at 2x/3x); disabled states are intentionally ornament-free flat muted surfaces; the Grow medallion is anchored in the left corner region under the existing asymmetric theme margins, so in very tall stretched buttons it remains top-left rather than vertically re-centering (a pre-existing layout/margin contract, not a seam defect); no other residual defects were observed.
- Complete-track scope/diff audit: Phase 1 (bbeb20e) and Phase 2 (e9468ec) files were not modified in Phase 3; Phase 3 changed exactly 32 UI recipes, 32 UI PNGs, `common/ui/storybook_theme.tres`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_ui_9slice_contract.gd` (+ `.uid`), and `CHANGELOG.md`. Across the complete track, zero icon/brand/audio/palette/UI behavior/postcard/product-doc files changed; the full file list and theme diff are recorded in `.conductor/evidence/phase-3/scope-diff-audit.txt`. `CREDITS.md` needed no edit because it already documents all UI art as original px-rendered project art with the `art/recipes/ui/* -> assets/art/ui/*` row.
- Full gate attempt 1 failed only on the release-workflow guard forbidding `[Unreleased]` in `CHANGELOG.md`; moving the entry under `[0.1.0]` resolved it without touching tests/code. Attempt 2 passed every step of the exact verification command; no other retries were needed.

## Subagent verification summary

- Date: 2026-12-23
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- Exit code: 0
- Summary: check OK; 455/455 tests passed; 92.4% line coverage (min 80%), 83.1% branch coverage (min 70%); Godot import OK; smoke run OK.
- Log: `.conductor/evidence/phase-3/final-gate.txt`

## Primary verification

- Date: 2026-12-23
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- Exit code: 0
- Results: format/lint/check passed; 455/455 tests passed (0 failed, 0 skipped; 22.43s); coverage 92.4% lines (threshold 80%) / 83.1% branches (threshold 70%); `godot --headless --path . --import` exited 0; `godot --headless --path . --quit-after 2` exited 0.
- Guard: `phase_guard.py --track 20261222-signal-garden-pixel-art-rework --phase 3 --reported-commits a492067,ba98ca8,60af584,802b5c4` returned `ok: true`; the Godot-generated `tests/test_sg_ui_9slice_contract.gd.uid` is an accepted declared deviation.
