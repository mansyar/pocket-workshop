# Review: Replace random postcard sticker scatter with deterministic storybook vignette compositions

- **Track:** `20261226-postcard-storybook-vignettes`
- **Type:** `feature`
- **Branch:** `feat/20261226-postcard-storybook-vignettes`
- **Range:** `914a2b7314c59f92915608d3894f14e34bd8ce76..0b90806`
- **Date:** `2026-12-26T19:46:00+11:00`
- **Verdict:** `PASS WITH FINDINGS`

## Summary

The track cleanly replaces hash-scattered postcard sticker heaps in `SgPostcardIllustration` with four deterministic `96×64` storybook vignette templates (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`) rendered at exact `1:1` (`32×32`) nearest-neighbor scale with integer coordinates, explicit painter's order, proper `sg_flower_base` layering beneath every `sg_flower_required`/`sg_flower_accumulated` overlay, and crisp `CREAM`/`CREAM_SHADOW`/`BARK` framing. `EntryIllustration` and `LockedStamp` are widened to `Vector2(96, 64)` with `ui_stamp_locked.png` centered at `(24, 8)`, aligning unlocked and locked rows identically (`EntryText` at `x = 108.0 px`). Visual inspection of all 5 refreshed captures confirms the Phase 2 `grand_bloom` rework eliminated vertical overlap on `#19 clockwork_garden` and `#20 grand_bloom`, and all 20 vignettes, locked/unlocked rows, scrolled late cards, and `+30%` / 16-word pseudo-l10n wrapping/ellipsis render crisply without clipping. Zero Critical, High, or Medium findings; four Low non-blocking observations are recorded in Debt.

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / format | `gd-tools check --skip-test` | pass | Reused via freshness check from `verification/integrated.md` (`7fab389`, exit `0`) |
| static / lint | `gd-tools check --skip-test` | pass | Reused via freshness check from `verification/integrated.md` (`7fab389`, exit `0`) |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | `473/473` passed, `92.7%` line / `83.5%` branch (`verification/integrated.md`) |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | pass | Exit `0` (`verification/integrated.md`) |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | pass | Exit `0` (`verification/integrated.md`) |
| visual | 20-card contact sheet + 4 live `640×360` OpenGL3 captures | pass | All 5 PNGs under `.conductor/evidence/rm13-phase-2/` and `.conductor/media/20261226-postcard-storybook-vignettes/` inspected |
| build / Windows | `C:\Godot\godot_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass | Exit `0`, `105,474,424` bytes (`verification/integrated.md`) |
| build / Android | `C:\Godot\godot_console.exe --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass | Exit `0`, `78,893,192` bytes (`verification/integrated.md`) |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T2 | `games/signal_garden/ui/postcard_illustration.gd:7,19-277`, `tests/test_sg_postcard_illustration.gd` | covered |
| FR-2 | P1.T2 | `tests/test_sg_postcard_illustration.gd:180-258` (20/20 unique signatures + fallback) | covered |
| FR-3 | P1.T2 | `_assert_composition_invariants` (`tests/test_sg_postcard_illustration.gd:90-167`) | covered |
| FR-4 | P1.T2 | `_assert_composition_invariants` (adjacent `sg_flower_base`, paired `sg_bloom_glow`) | covered |
| FR-5 | P1.T2 | `postcard_illustration.gd:279,358-378` (`TEXTURE_FILTER_NEAREST`, framing, integer centering) | covered |
| FR-6 | P1.T3 | `postcards_page.gd:449`, `postcards_page_widgets.gd:77,82`, `postcards_mixed_alignment_640x360.png` | covered |
| FR-7 | P1.T3 | `tests/test_sg_postcards_page.gd:246-294`, `postcards_pseudo_l10n_640x360.png` | covered |
| FR-8 | P1.T1 | Updated `tests/test_sg_postcard_illustration.gd` & `tests/test_sg_postcards_page.gd` | covered |
| FR-9 | P2.T1, P2.T2 | 5 PNGs under `.conductor/evidence/rm13-phase-2/` and `.conductor/media/20261226-postcard-storybook-vignettes/` | covered |
| NFR-1 | P1.T2 | Nearest-neighbor `1:1` (`32×32`) blitting verified in code, tests, and PNGs | covered |
| NFR-2 | P1.T2 | Pure deterministic `composition_for()`, static reduced-motion-safe draw | covered |
| NFR-3 | P1.T2 | Public APIs preserved; `tests/test_mvp_qa_sweep.gd` passes | covered |
| NFR-4 | P1, P2 | All CI/verification layers pass (`verification/integrated.md`) | covered |
| NFR-5 | P2.T3, doc-sync | `CHANGELOG.md` (`0.1.0`, `7fab389`), `conductor/tech-stack.md` (`0b90806`), PR media staged for attach | covered |
| AC-1 | P1.T1, P1.T2 | `CANVAS_SIZE == Vector2(96, 64)`, no `_stable_hash`, 4 valid template names | covered |
| AC-2 | P1.T1, P1.T2 | 20/20 distinct deterministic signatures + trimmed/fallback handling | covered |
| AC-3 | P1.T1, P1.T2 | `scale == 1.0`, `flip_h == false`, integer bounds, `32×32` PNGs, painter's order | covered |
| AC-4 | P1.T1, P1.T2 | Zero orphaned `sg_flower_required`, `sg_flower_accumulated`, or `sg_bloom_glow` | covered |
| AC-5 | P2.T1, P2.T2 | Refreshed contact sheet & scrolled late capture visually pass with zero overlap | covered |
| AC-6 | P1.T3, P2.T2 | `96×64` sizing, stamp centered at `(24, 8)`, aligned columns visually confirmed | covered |
| AC-7 | P1.T1, P2.T2 | All 20 + 16-word sample wrap `<= 2` lines, `76 px` row height, clean ellipsis | covered |
| AC-8 | P1, P2 | `473/473` tests, `92.7%` line / `83.5%` branch, lint/format/import/smoke/exports exit `0` | covered |
| AC-9 | P2.T2, P2.T3 | Curated PNGs staged for PR attach; `CHANGELOG.md` & `tech-stack.md` synced | covered |

## Findings

### Critical

- `<none>`

### High

- `<none>`

### Medium

- `<none>`

### Low

- **F1 — `sg_bloom_glow` occluded behind opaque `sg_flower_bloomed`**
  - **File:** `games/signal_garden/ui/postcard_illustration.gd:226-227,256,269-271`
  - **What:** `sg_bloom_glow.png` is a compact ~16×16 cross drawn behind the wider opaque petals of `sg_flower_bloomed.png` at the same `(x, y)` coordinate in `double_duty`, `clockwork_garden`, and `grand_bloom`.
  - **Why:** Invisible in rendered pixels even though structural FR-4/AC-4 pairing passes.
  - **Fix:** Out of scope for this track (art assets untouched); if revisiting art, consider a wider outer halo asset.
  - **Requirement:** FR-4 / AC-4 (structural pass)
  - **Test gap:** none

- **F2 — `#16 round_and_round` uses four unrotated `sg_tile_elbow` sprites**
  - **File:** `games/signal_garden/ui/postcard_illustration.gd:213-218`
  - **What:** All four `sg_tile_elbow` tiles point top-right with `sg_pulse_water` across the left seam.
  - **Why:** Reads as an abstract motif cluster rather than a closed loop because `SgPostcardIllustration` does not rotate tiles per layer.
  - **Fix:** Optional future follow-up if layer rotation (`rotation_deg`) is added to vignette recipes.
  - **Requirement:** AC-3 (passes with `flip_h == false`), AC-5 (readable)
  - **Test gap:** none

- **F3 — `Vector2(96, 64)` duplicated in `postcards_page.gd` and `postcards_page_widgets.gd`**
  - **File:** `games/signal_garden/ui/postcards_page.gd:449`, `games/signal_garden/ui/postcards_page_widgets.gd:77`
  - **What:** `Vector2(96, 64)` is repeated as a literal rather than referencing `SgPostcardIllustration.CANVAS_SIZE`.
  - **Why:** A future canvas-size change would need updating in three places.
  - **Fix:** Reuse `IllustrationScript.CANVAS_SIZE` / `SgPostcardIllustration.CANVAS_SIZE`.
  - **Requirement:** `conductor/code_styleguides/general.md` (maintainability)
  - **Test gap:** none

- **F4 — 16-word Big Idea test checks `row.size.y == 76.0` after restoring shorter text**
  - **File:** `tests/test_sg_postcards_page.gd:246-255`
  - **What:** The 16-word test verifies `get_line_count() <= 2` and `get_combined_minimum_size().y <= 44.0`, while `row.size.y == 76.0` is asserted at lines 267–268 after restoring shorter text.
  - **Why:** Minor coverage gap during stressed text (visually confirmed to stay `76 px` in `postcards_pseudo_l10n_640x360.png`).
  - **Fix:** Add `assert_eq(page.entry_node_at(0).size.y, 76.0)` inside the 16-word block before restoring `saved_text`.
  - **Requirement:** AC-7
  - **Test gap:** minor row-height assertion during stressed text

## Overrides

- `<none>`

## Plan compliance

- Phase 1 (`dcec8d6`) and Phase 2 (`7fab389`) are both `verified` with checkpoints and committed evidence (`verification/phase-1.md`, `verification/phase-2.md`), plus committed `verification/integrated.md`.
- Accepted Phase 2 deviation (`4015c63`, squashed into `7fab389`): minimal edits to `games/signal_garden/ui/postcard_illustration.gd` (replacing 3-high overlapping `grand_bloom` side columns with non-overlapping `y = 0, 32` columns flanking `(32, 16)`) and `tests/test_sg_postcard_illustration.gd` (column separation regression guard `absf(y1 - y2) >= 32.0`).
- Every `[x]` task is implemented and verified. Review diff volume: 6 files, `+510 / -219` (excluding `conductor/`).

## Out of scope

- In `crossroads` (`#06 sun_and_rain`, `#15 color_guard`, `#18 crossed_wires`), upper/lower `sg_pulse_*` sprites at `(32, 0)` / `(32, 32)` lightly overlap the top/bottom rims of the center tile `(32, 16)` and touch the `1 px` `BARK` border; silhouettes remain legible.
- Pre-existing `.conductor/evidence/art-polish/capture.gd` appears in `gd-tools` uncovered report, and Godot emits the pre-existing headless exit warning (`4 ObjectDB instances` / `2 resources` at shutdown).
- PR attachment of `.conductor/media/20261226-postcard-storybook-vignettes/` is executed during PR creation (`gh pr create --attach`).

## Debt

- **F1** (`Low`, not filed — below `review.issues.min_severity: "medium"`): `sg_bloom_glow.png` occluded behind opaque `sg_flower_bloomed.png`; art edits are out of scope for RM-13.
- **F2** (`Low`, not filed — below `review.issues.min_severity: "medium"`): `#16 round_and_round` uses four unrotated `sg_tile_elbow` tiles; deferred unless per-layer rotation is added.
- **F3** (`Low`, not filed — below `review.issues.min_severity: "medium"`): `Vector2(96, 64)` magic literal duplicated across `postcards_page.gd` and `postcards_page_widgets.gd`; minor maintainability nit.
- **F4** (`Low`, not filed — below `review.issues.min_severity: "medium"`): `row.size.y == 76.0` asserted after restoring shorter text rather than inside the 16-word block; visually confirmed `76 px` in live capture.

## Doc sync

`none` — no code or contract changes occurred after review (`CHANGELOG.md` and `conductor/tech-stack.md` were synced prior to review in `7fab389` and `0b90806`).

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 0 | 4 | 0 |
