# Review: Rework Signal Garden Pixel-Art Recipes for Readability, Seam-Free 9-Slices, and Animation

- **Track:** `20261222-signal-garden-pixel-art-rework`
- **Type:** `bug`
- **Branch:** `fix/20261222-signal-garden-pixel-art-rework`
- **Range:** `b694bfd08c704461bc61cd45c3f9dd47d0fa12ef..b036b71`
- **Date:** `2026-12-23T11:35:00+11:00`
- **Verdict:** `PASS`

## Summary

Independent review by `antigravity:gemini-helium` found **0 Critical, 0 High, 2 Medium, and 3 Low** findings. The 140-file non-Conductor diff implements all 10 plan tasks across the three verified phases and stays within the union of their `Touches` plus two declared Godot-generated `.uid` sidecars. All 18 gameplay recipes and 32 UI 9-slice recipes were audited directly, and the configured verification/build/visual layers are valid because no non-Conductor files changed after integrated verification at `33158d7`.

The two Medium findings were documentation/test-quality gaps: `CHANGELOG.md` described only the Phase 3 UI rework and omitted the Phase 1/2 gameplay art, and the bloom flourish contract seeded frame 0's expected ID/timing from itself rather than asserting the committed `px 1.4` metadata. The three Low findings were a leftover disabled-Grow corner mark and two narrow 9-slice contract assertions (only the top-left corner and one accent family per texture were checked). All five findings were fixed in Review Fixes phase R1 (`b3571ae`) and independently verified in round 2 delta re-review, which returned **PASS** with no new findings.

## Verification

Checks were reused per `conductor/workflow.md` freshness rules: `git diff --name-only 33158d7..HEAD -- . ':!conductor'` was empty.

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / lint / format | `gd-tools check --skip-test` | pass | `verification/phase-3.md`, `verification/integrated.md` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass — 456/456 tests after R1, 92.4% lines / 83.1% branches | `verification/phase-R1.md` primary verification, `verification/integrated.md` |
| typecheck / import | `godot --headless --path . --import` | pass (exit 0) | `verification/phase-3.md`, `verification/integrated.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass (exit 0) | `verification/phase-3.md`, `verification/integrated.md` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0; 105,320,784 bytes) | `verification/integrated.md` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0; 78,691,689 bytes) | `verification/integrated.md` |
| visual | `px_validate`/`px_render` evidence, contact sheets, 32 stretched 9-slice examples, seam before/after sheets, scope audit | pass | `.conductor/evidence/phase-1/`, `.conductor/evidence/phase-2/`, `.conductor/evidence/phase-3/`; `verification/phase-{1,2,3}.md` |

## Requirements

| ID | Implemented by | Verified by | Status |
| --- | --- | --- | --- |
| FR-1 | P1.T2 | `tests/test_sg_art_contract.gd` (`test_source_light_housing_outline_and_cream_contrast`), Phase 1 evidence | covered |
| FR-2 | P1.T2, P2.T2 | `tests/test_sg_art_contract.gd` tile/gate/filter contracts, `tests/test_sg_art_hygiene.gd` tile/valve contracts, Phase 1/2 evidence | covered |
| FR-3 | P1.T3, R1.T1 | `tests/test_sg_art_contract.gd` flower/flourish contracts; F2 fixed with explicit committed metadata assertions | covered |
| FR-4 | P2.T3 | `tests/test_sg_art_hygiene.gd` VFX/marker contracts, Phase 2 evidence | covered |
| FR-5 | P3.T2, R1.T1 | `tests/test_sg_ui_9slice_contract.gd`, Phase 3 stretch/uniformity evidence; F3–F5 fixed and re-verified | covered |
| FR-6 | P3.T3 | `tests/test_sg_theme_contract.gd`, `tests/test_sg_ui_9slice_contract.gd`, theme diff audit | covered |
| FR-7 | P1.T2, P1.T3, P2.T2, P2.T3, P3.T2 | palette/alpha/sheet contracts, deterministic repeat-render evidence, `px_validate` results | covered |
| FR-8 | P1.T1, P1.T3, P2.T1, P2.T3, P3.T1, P3.T3, R1.T1 | baseline failure logs in `phase-{1,2,3}.md`, 456/456 final tests; F2 fixed | covered |
| FR-9 | P1.T2, P1.T3, P2.T2, P2.T3, P3.T2, P3.T4 | Phase 1–3 contact sheets, stretched seam examples, residual-limitation notes | covered |
| NFR-1 | P1–P3 | no engine/dependency/addon changes; typed GDScript tests | covered |
| NFR-2 | P1–P3 | frame/state dimensions/counts and runtime behavior preserved; only art/theme-margin/tests/docs changed | covered |
| NFR-3 | P1–P3 | channel shape/color contracts, contrast contracts, frame durations `120..200` ms | covered |
| NFR-4 | P1–P3 | `verification/integrated.md` — all configured layers pass | covered |
| NFR-5 | P3.T4 | bounded 140-file diff; all files in scope plus declared `.uid` sidecars | covered |
| NFR-6 | P3.T4 | original CC BY 4.0 `px` recipes/renders; `CREDITS.md` remains accurate | covered |
| AC-1 | P1.T2, P2.T3 | `test_sg_art_contract.gd`, `test_sg_art_hygiene.gd`, independent pixel audit | covered |
| AC-2 | P1.T2, P2.T2 | gate/filter/tile contracts and independent audit | covered |
| AC-3 | P1.T3, R1.T1 | flower/flourish pixel contracts and explicit committed `px 1.4` metadata assertions | covered |
| AC-4 | P2.T3 | VFX/marker contracts, `px_validate` evidence | covered |
| AC-5 | P3.T2, R1.T1 | `test_sg_ui_9slice_contract.gd` and independent 32-texture audit; F3–F5 fixed | covered |
| AC-6 | P3.T3 | `test_sg_theme_contract.gd`, theme diff showing only `17.0 -> 12.0` panel margin changes | covered |
| AC-7 | P1–P3 | palette/alpha/sheet contracts, deterministic repeat renders, independent audit | covered |
| AC-8 | P1.T1, P1.T3, P2.T1, P2.T3, P3.T1, P3.T3, R1.T1 | baseline failure logs, 456/456 tests, 92.4%/83.1% coverage; F2 fixed | covered |
| AC-9 | P1–P3 | native/zoomed contact sheets, 32 stretched 9-slice examples, baseline comparison | covered |
| AC-10 | P3.T4 | scope/diff audit, no out-of-scope icon/brand/audio/palette/UI-behavior/postcard changes | covered |

## Findings

### Critical

- none

### High

- none

### Medium

- **F1 — `CHANGELOG.md` omits Phase 1 and Phase 2 rework**
  - **File:** `CHANGELOG.md:11-27`
  - **What:** The RM-9 changelog entry is titled `Signal Garden UI 9-slice storybook surface rework` and documents only Phase 3. It omits the 18 reworked Phase 1/2 gameplay recipes (light/gate/filter, flowers and 5-frame bloom flourish, passive/valve tiles, VFX, lock marker, blocked cell).
  - **Why:** Documentation Sync requires the changelog to record user-facing changes; readers miss the P0 readability and bloom-animation work.
  - **Fix:** Expand the RM-9 entry to summarize Phase 1, Phase 2, and Phase 3, with a track-wide heading such as `#### RM-9 - 2026-12-23: Signal Garden pixel-art readability, bloom animation, and 9-slice rework`.
  - **Requirement:** NFR-5 / Documentation Sync (spec Scope `CHANGELOG.md`)
  - **Test gap:** none (documentation prose).

- **F2 — Tautological frame-0 assertion in bloom flourish contract masks `px 1.4` metadata**
  - **File:** `tests/test_sg_art_contract.gd:621-633` and `assets/art/sg/sg_flower_bloom_flourish.sheet.json:242-371`
  - **What:** `test_flower_bloom_flourish_anticipation_sequence_settles_to_bloomed()` initializes `played_ids[0]` and `played_ms[0]` from `expected_ids[0]`/`expected_ms[0]`, then asserts equality with those same expected arrays. The committed metadata omits frame-0 `id`/`duration`, starts frame 1 at `0 ms`, and has `total_ms = 620`.
  - **Why:** The assertion cannot fail for the actual on-disk frame-0 metadata and creates false confidence that FR-3's full 5-frame metadata timing is enforced.
  - **Fix:** Assert the committed `px 1.4` metadata contract explicitly: frame 0 omits `id`/`duration`, frames 1–4 have IDs `crack`, `open_overshoot`, `settle`, `sparkle` with durations `120`, `140`, `160`, `200` ms, and `timeline.total_ms` matches the actual sum (`620`), with a comment explaining the frame-0 pose is structurally/visually verified while `px 1.4` cannot retime frame 0.
  - **Requirement:** FR-3, FR-8, AC-3, AC-8
  - **Test gap:** `tests/test_sg_art_contract.gd:621-633` directly.

### Low

- **F3 — Leftover corner mark in `ui_btn_grow_disabled`**
  - **File:** `art/recipes/ui/ui_btn_grow_disabled.px.json:55-58` (contradicts `conductor/tracks/20261222-signal-garden-pixel-art-rework/verification/phase-3.md:86`)
  - **What:** Rows 5–8 retain stray `s`/`c` pixels forming a small top-right corner accent; other disabled textures are flat there, and Phase 3 notes state disabled states are ornament-free.
  - **Why:** Minor visual inconsistency and inaccurate evidence note.
  - **Fix:** Replace the stray interior `s`/`c` pixels with `C` (keeping border/shadow intact) and re-render `assets/art/ui/ui_btn_grow_disabled.png` through `px`, or update `phase-3.md:86` if the ghost flourish is intentional; add a test assertion if flattened.
  - **Requirement:** FR-5
  - **Test gap:** No assertion that disabled textures stay ornament-free outside the Grow medallion.

- **F4 — Soft-corner contract checks only the top-left corner**
  - **File:** `tests/test_sg_ui_9slice_contract.gd:208-231`
  - **What:** `test_ui_textures_use_soft_storybook_rounded_corners()` checks `SOFT_CORNER_OFFSETS` only from the top-left opaque bounds.
  - **Why:** A regression breaking rounding on the other three corners would pass.
  - **Fix:** Extend the checks to top-right, bottom-left, and bottom-right corner insets, accounting for the 2 px right/bottom drop shadow.
  - **Requirement:** FR-5, FR-8, AC-5
  - **Test gap:** Three of four corners unverified.

- **F5 — `ORNAMENT_ACCENTS` checks only one accent family per UI texture**
  - **File:** `tests/test_sg_ui_9slice_contract.gd:71-99,170-205`
  - **What:** The corner-only ornament test checks a single accent family per texture (e.g., only `LEAF_ACCENT` for `ui_panel_storybook`, which also contains gold corner-vine pixels).
  - **Why:** A uniform secondary-accent stripe on textures without intentional full-width bars could slip past the corner-only test.
  - **Fix:** Allow multiple accent families per texture (e.g., leaf and gold for `ui_panel_storybook`) and check all listed families.
  - **Requirement:** FR-5, FR-8
  - **Test gap:** Secondary accent family unchecked.

## Round 2 delta re-review

Independent delta re-review by a fresh `antigravity:gemini-helium` reviewer audited `d96dfbc..b036b71` excluding `conductor/` (task commit `b3571ae`, state commit `b036b71`) against the original range `b694bfd..b036b71`. Verdict: **PASS** — 0 Critical, 0 High, 0 Medium, 0 Low, no new findings.

| Finding | Status | Round 2 evidence |
| --- | --- | --- |
| F1 | fixed | `CHANGELOG.md:11-40` — track-wide heading now covers all 18 gameplay recipes across Phase 1/2 and all 32 UI 9-slice surfaces in Phase 3, respecting the release-workflow guard forbidding `## [Unreleased]`. |
| F2 | fixed | `tests/test_sg_art_contract.gd:616-636` — asserts committed 5-frame `px 1.4` metadata (frame 0 omits `id`/`duration`, frames 1–4 `crack/open_overshoot/settle/sparkle` with `120/140/160/200` ms, `timeline.frames[1].start_ms == 0`, `total_ms == 620`) against the on-disk recipe/sheet; no tautological self-seeding. |
| F3 | fixed | `ui_btn_grow_disabled.px.json:55-58` + re-rendered PNG — only 6 stray `s`/`c` pixels changed to `C`, deterministic SHA-256 matches `phase-R1.md`, and `test_disabled_ui_textures_stay_flat_and_ornament_free` catches all six pre-fix pixels. |
| F4 | fixed | `tests/test_sg_ui_9slice_contract.gd:284-334,541-593` — all four corners check `SOFT_CORNER_OFFSETS` with 2 px right/bottom drop shadow excluded via `_body_bounds`/`_body_pixel`; audit confirmed opaque bounds extend by exact `(2, 2)` on all 32 UI textures. |
| F5 | fixed | `tests/test_sg_ui_9slice_contract.gd:71-99,179-217` — `ORNAMENT_ACCENTS` lists arrays of families and checks every family; `ui_panel_storybook` and `ui_btn_secondary_normal` list `[LEAF_ACCENT, GOLD_ACCENT]`, matching independent audit. |

Fresh primary verification after R1 (`verification/phase-R1.md`) passed the full gate: `gd-tools check --skip-test` OK, 456/456 tests, 92.4% line / 83.1% branch coverage, `godot --headless --path . --import` exit 0, `godot --headless --path . --quit-after 2` exit 0. Round 2 confirmed commit `b3571ae` touched only the five declared R1 files and `b036b71` only conductor state/evidence; reviewer made no changes and `git status --porcelain` remained clean. Non-blocking notes: stale comment in `test_sg_ui_9slice_contract.gd:69-70` (no action required); metadata totals kept at 3 phases/10 tasks per archive precedent for review-fix phases.

## Overrides

- none

## Plan compliance

All three phases in `plan.md` plus `Phase R1: Review Fixes` are marked verified with `Result`, `Checkpoint` (`bbeb20e`, `e9468ec`, `d3cd844`, `b3571ae`), and `Evidence`. All 10 plan tasks (`P1.T1`–`P3.T4`) and `R1.T1` are `[x]` and implemented. The final diff stays within the union of the phases' `Touches` plus the declared Godot-generated `.uid` sidecars. Declared deviations (`sg_flower_bloom_flourish` frame-0 `px 1.4` limitation, theme/test-owned 9-slice margins, `CHANGELOG.md` placement under `[0.1.0]`, and `.uid` sidecars) are documented and acceptable. Round 1 findings F1–F5 were resolved in R1.

## Out of scope

- Runtime bloom playback in `games/signal_garden/ui/board_view_art.gd:87-88` and `board_view.gd:61-62,410-411` still uses a flat 160 ms per frame instead of per-frame durations; behavior changes are explicitly out of scope for RM-9 and belong to a follow-up (e.g., RM-10).
- Pre-existing metadata mismatch on untouched `assets/art/sg/sg_flower_required.sheet.json` vs `.sheet.meta.json`; all 9 RM-9-touched sheets are consistent.
- Pre-existing `tests/test_release_workflow.gd:262` forbids `## [Unreleased]` in `CHANGELOG.md`, forcing post-`v0.1.0` entries under `[0.1.0]` until a version bump.

## Debt

- none deferred; all five findings are assigned to the Review Fixes phase.

## Doc sync

`none` — review fixes changed `CHANGELOG.md` directly in R1; post-review sync confirmed no additional spec, tech-stack, product, or product-guideline changes were required.

## History

| Round | Verdict | Critical | High | Medium | Low | Fixed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS WITH FINDINGS | 0 | 0 | 2 | 3 | 0 |
| 2 | PASS | 0 | 0 | 0 | 0 | 5 |
