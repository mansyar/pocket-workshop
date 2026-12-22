# Phase 1 Verification — Signal Garden Pixel-Art Rework

- Track: 20261222-signal-garden-pixel-art-rework

- Phase: 1 — P0 gameplay readability and bloom animation

- Date: 2026-12-23

- Branch: fix/20261222-signal-garden-pixel-art-rework

- Base commit: 41072f438a166cd6ace695a2f044e24f664bcb47

- Head commit: a881715b3b5db3876d981386bcac3f8f6d17f362 (task commits 74c022e, 53b9ded, a881715)

- Result: verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Baseline contract regression (T1) | `gd-tools test tests/test_sg_art_contract.gd --compact` | 1 | Intended baseline failure before recipe changes: 17 total, 10 passed, 7 failed. New contracts failed for source-light footprint/weight/contrast, gate port alignment/contrast, filter isolated pixels, base sepals, accumulated pip ring/fill, bloomed glare/stray greens, old flourish IDs/sequence. Captured in `.conductor/evidence/phase-1/t1-baseline-contract-failures.txt`. |
| Test format/lint (T1) | `gd-tools format tests/test_sg_art_contract.gd` and `gd-tools check --skip-test` | 0 | Formatting and gdlint passed after adding repo-convention `# gdlint: disable=max-file-lines` header to the test file. |
| Art recipe validation/render | `px_validate` and `px_render` (px MCP) for all 7 changed recipes | 0 (tool ok) | All 7 recipes validated ok with 0 warnings/errors. Rendered changed static PNGs and sheet PNG/meta pairs through `px`; framed `.sheet.json` copied byte-for-byte from `.sheet.meta.json` per repo convention. Repeat render into `.conductor/evidence/phase-1/repeat/` was byte-identical for all changed PNGs, sheet PNGs, and sheet metadata (`.conductor/evidence/phase-1/repeat-render-hashes.txt`). |
| Targeted contracts (T3) | `gd-tools test tests/test_sg_art_contract.gd --compact` | 0 | 17 total, 17 passed, 0 failed after flower rework. |
| Full verification gate | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Format/lint passed; 441/441 tests passed (0 failed, 0 skipped); coverage 92.4% lines / 83.1% branches (thresholds 80% / 70%); Godot 4.8 headless import exited 0. |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-1 | `sg_source_light` matches `sg_source_water` footprint/visual weight, has dark INK/BARK outline, no Water pixels, and passes >=3:1 contrast vs CREAM; gate active also passes contrast contract. | `test_source_light_housing_outline_and_cream_contrast`, `test_gameplay_tiles_align_ports_and_use_clean_emblems`, `test_channel_cues_use_colour_plus_distinct_variants`, native/6x contact sheets. | PASS |
| AC-2 | Gate active is coherent with closed and aligns all ports including East port on 12..19; filter has <10 isolated pixels and distinct Water/Light emblems; all eight tile silhouettes remain distinct and palette/frame valid. | `test_gameplay_tiles_align_ports_and_use_clean_emblems`, `test_tile_and_ui_variants_are_pairwise_distinct`, generic recipe/sheet checks, contact sheets. | PASS |
| AC-3 | Flower base gains sepal contrast while preserving neutral fixture contract; accumulated pips are crisp with no green inner ring; bloomed glare is softened without stray greens; flourish has 5 approved frames (`anticipation`, `crack`, `open_overshoot`, `settle`, `sparkle`) with timing `[120, 120, 140, 160, 200]` ms, starts from the bud, `settle` exactly matches `sg_flower_bloomed.png`, and `sparkle` adds clean attached 2x2 gold clusters with no stray green. | `test_flower_base_is_neutral_unbloomed_fixture`, `test_flower_accumulated_pips_are_top_overlay_channel_cues`, `test_flower_bloomed_softens_glare_and_removes_stray_green_specks`, `test_flower_bloom_flourish_anticipation_sequence_settles_to_bloomed`, contact sheets. | PASS |
| AC-7 | Outputs are 32x32 gameplay frames with binary alpha and only palette slots `main.0..19`; sheet metadata matches PNG dimensions; repeat render is deterministic. | Generic static/framed/sheet tests in `tests/test_sg_art_contract.gd`, `repeat-render-hashes.txt`. | PASS |
| AC-8 | New/updated regression tests fail on v0.1.0 baseline and pass after; full lint/test/coverage gate meets >=80% lines and >=70% branches. | Baseline 7 failures in `t1-baseline-contract-failures.txt`; post-rework 17/17 targeted contracts and 441/441 full suite; coverage 92.4% lines / 83.1% branches. | PASS |
| AC-9 | Native-resolution render/contact-sheet inspection exists for every changed recipe/sheet, with residual visual limitations documented. | `.conductor/evidence/phase-1/phase1-native-contact-sheet.png`, `.conductor/evidence/phase-1/phase1-zoom6x-contact-sheet.png`, visual notes below. | PASS |

## Evidence Paths

- `conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-1.md` (this report)
- `.conductor/evidence/phase-1/t1-baseline-contract-failures.txt`
- `.conductor/evidence/phase-1/repeat-render-hashes.txt`
- `.conductor/evidence/phase-1/repeat/` (repeat-rendered PNG/sheet/meta outputs)
- `.conductor/evidence/phase-1/phase1-native-contact-sheet.png` (1x native contact sheet for all changed frames plus `sg_source_water` reference)
- `.conductor/evidence/phase-1/phase1-zoom6x-contact-sheet.png` (nearest-neighbor 6x inspection sheet)

## Deviations

- `art/recipes/sg/sg_flower_bloom_flourish.px.json`: px 1.4 rejects retiming/ID on base sheet frame 0 (`E_BAD_PARAM Frame 0 cannot be retimed`). To keep the 5-frame 160x32 sheet required by runtime `FLOURISH_FRAMES = 5` while staying within Touches, frame 0 is the `anticipation` pose rendered from base layers (contract asserts it starts from the bud and has 120 ms timing), and the recipe `frames` array carries `crack` 120 ms, `open_overshoot` 140 ms, `settle` 160 ms, `sparkle` 200 ms. The sheet JSON frame 0 has no stored id/duration; all 5 approved IDs and durations are asserted by the flourish contract test.
- No files outside Touches were changed. `.conductor/evidence/` artifacts are gitignored; this evidence report is left uncommitted for the primary state commit per the phase brief.

## Notes

- Visual inspection (native 1x and 6x nearest-neighbor sheets): `sg_source_light` reads as a circular brass sundial lantern with dark cavity and bright gold sun, matching `sg_source_water` housing footprint (same bounds `x=3..28, y=3..30`; 520 vs 544 painted pixels); `sg_tile_gate` closed/active share silhouette, with active showing folded side leaves, glowing green center passage, and lit East receptor aligned at `y=12..19`; `sg_tile_filter` shows crisp water droplet and four-point gold star emblems with 0 isolated checkerboard pixels; `sg_flower_base` has a richer dark-green sepal cup and intact neutral fixture; `sg_flower_accumulated` pips have 5x5 interiors with no green ring; `sg_flower_bloomed` has a softened curved highlight and no stray green specks; flourish frames read as bud anticipation, terracotta crack tip, wider overshoot, exact settled bloom, and four attached 2x2 gold sparkle clusters.
- Residual visual limitations: closed trellis gate is dense/busy at 1x; the flourish `crack` frame reads as a small terracotta crown/cap rather than multiple discrete petal tips; base/bloomed side leaves keep the pre-existing compact pixel-cluster motif. None violate Phase 1 contracts.
- `px_render` emitted non-blocking `LOW_CONTRAST` warnings against `#808080` on conduit `l` edge pixels and flower leaf edges; they do not fail the CREAM-based Phase 1 contracts. Phase 2 VFX assets (`sg_pulse_light`, `sg_bloom_glow`, etc.) were outside Phase 1 Touches and were not modified.

## Primary verification

- Date: 2026-12-23
- Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- Exit code: 0
- Result: format/lint checks passed; 441/441 tests passed (0 failed, 0 skipped); coverage 92.4% lines / 83.1% branches (thresholds 80% / 70%); Godot 4.8 headless import exited 0.
