## Summary

Replaces pseudo-random hash-scattered sticker heaps in `SgPostcardIllustration` with four deterministic `96×64` storybook vignette templates (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`) rendered at exact `1:1` (`32×32`) nearest-neighbor scale with integer coordinates, explicit painter's order, proper `sg_flower_base` layering beneath overlays, and crisp `CREAM`/`CREAM_SHADOW`/`BARK` framing. Widens `EntryIllustration` and `LockedStamp` to `96×64` with `ui_stamp_locked.png` centered at `(24, 8)` so unlocked and locked rows align identically, and fixes the 3-high vertical overlap on `#19 clockwork_garden` and `#20 grand_bloom` caught during Phase 2 visual QA.

## Track

- **ID:** `20261226-postcard-storybook-vignettes`
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261226-postcard-storybook-vignettes/spec.md`](conductor/archive/20261226-postcard-storybook-vignettes/spec.md)
- **Plan:** [`conductor/archive/20261226-postcard-storybook-vignettes/plan.md`](conductor/archive/20261226-postcard-storybook-vignettes/plan.md)
- **Review:** [`conductor/archive/20261226-postcard-storybook-vignettes/review.md`](conductor/archive/20261226-postcard-storybook-vignettes/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Deterministic `96×64` Vignettes, Row Alignment & Contract Tests | Replace hash scatter with 4 `96×64` templates, fix flower-base/glow layering, widen rows to `96×64`, update contract tests | verified | `dcec8d6` | 473/473 tests, 92.7% line / 83.5% branch |
| 2: Visual Capture Matrix, Contact Sheet, Changelog Sync & PR Media | Render & inspect 20-card contact sheet + 4 live `640×360` captures, stage PR media, update `CHANGELOG.md` | verified | `7fab389` | Visual QA caught 3-high vertical overlap on `#19`/`#20`; reworked in `4015c63` (squashed into `7fab389`) with regression guard & refreshed captures |

## Requirements

- [x] `FR-1` — 4 deterministic vignette templates (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`) on `96×64` canvas, no `_stable_hash` scatter (test: `tests/test_sg_postcard_illustration.gd`)
- [x] `FR-2` — All 20 `art_key`s map uniquely (`9/6/3/2`) plus safe fallback (test: `tests/test_sg_postcard_illustration.gd`)
- [x] `FR-3` — Integer `1:1` (`32×32`, `scale == 1.0`, `flip_h == false`) placement within `[0..64, 0..32]` and painter's order (test: `tests/test_sg_postcard_illustration.gd`)
- [x] `FR-4` — Zero orphaned `sg_flower_required`, `sg_flower_accumulated`, or `sg_bloom_glow` overlays (test: `tests/test_sg_postcard_illustration.gd`)
- [x] `FR-5` — `TEXTURE_FILTER_NEAREST` and `CREAM`/`CREAM_SHADOW`/`BARK` framed mat with integer centering (test: `tests/test_sg_postcard_illustration.gd`)
- [x] `FR-6` — `EntryIllustration` and `LockedStamp` at `96×64` with stamp centered at `(24, 8)` (test: `tests/test_sg_postcards_page.gd`)
- [x] `FR-7` — Readable `EntryTitle` and 2-line wrapped `EntryBigIdea` across all 20 cards and 16-word/`+30%` strings (test: `tests/test_sg_postcards_page.gd`)
- [x] `FR-8` — Updated unit and contract tests covering all invariants
- [x] `FR-9` — 20-card contact sheet + live `640×360` OpenGL3 captures inspected and attached below
- [x] `NFR-1` — Nearest-neighbor `1:1` pixel crispness
- [x] `NFR-2` — Pure determinism & reduced-motion-safe static rendering
- [x] `NFR-3` — Public API compatibility preserved (`tests/test_mvp_qa_sweep.gd` passes)
- [x] `NFR-4` — Format, lint, 473/473 tests (`92.7%`/`83.5%`), import, smoke, Windows release export, and Android debug export all exit `0`
- [x] `NFR-5` — `CHANGELOG.md` (`0.1.0`) and `conductor/tech-stack.md` (`2026-12-26 (RM-13)`) synced
- [x] `AC-1`–`AC-9` — All acceptance criteria covered (see `review.md`)

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / format + lint | `gd-tools check --skip-test` | pass | `conductor/archive/20261226-postcard-storybook-vignettes/verification/integrated.md` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass (`473/473`, `92.7%` line / `83.5%` branch) | `conductor/archive/20261226-postcard-storybook-vignettes/verification/integrated.md` |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | pass | `conductor/archive/20261226-postcard-storybook-vignettes/verification/integrated.md` |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | pass | `conductor/archive/20261226-postcard-storybook-vignettes/verification/integrated.md` |
| visual | 20-card contact sheet + 4 live `640×360` OpenGL3 captures | pass | `conductor/archive/20261226-postcard-storybook-vignettes/verification/phase-2.md` |
| build / Windows | `C:\Godot\godot_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (`105,474,424` B) | `conductor/archive/20261226-postcard-storybook-vignettes/verification/integrated.md` |
| build / Android | `C:\Godot\godot_console.exe --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (`78,893,192` B) | `conductor/archive/20261226-postcard-storybook-vignettes/verification/integrated.md` |

## Media

Captured against `7fab389` (`feat/20261226-postcard-storybook-vignettes`):

![20-card postcard vignette contact sheet grouped by template at 2x nearest-neighbor](https://github.com/user-attachments/assets/071ba806-aea3-4c96-96c8-fe45278147d2)
![Live 640x360 Postcards screen showing top unlocked cards](https://github.com/user-attachments/assets/3024bd47-f8f4-435d-bf19-1c2306e2bcbf)
![Live 640x360 Postcards screen showing mixed unlocked and locked row alignment](https://github.com/user-attachments/assets/d7978ca9-8068-4b6d-8939-8da2d39b83eb)
![Live 640x360 Postcards screen scrolled to late templates including fixed grand_bloom](https://github.com/user-attachments/assets/18fcef78-9bec-4bf6-b6d9-c68583f847a9)
![Live 640x360 Postcards screen with +30% and 16-word pseudo-l10n wrapping and ellipsis](https://github.com/user-attachments/assets/0f14cdf1-e9de-453a-8fe6-9a6062942236)

## Review

- **Verdict:** `PASS WITH FINDINGS`
- **Rounds:** 1
- **Fixed:** 0 findings
- **Accepted/deferred:** 4 Low findings (see `review.md` Debt — all below `review.issues.min_severity: "medium"`)

## Deviations and risks

- **Accepted Phase 2 deviation (`4015c63`, squashed into `7fab389`):** Minimal edits to `games/signal_garden/ui/postcard_illustration.gd` (replacing 3-high overlapping `grand_bloom` columns on `#19 clockwork_garden` and `#20 grand_bloom` with non-overlapping `y = 0, 32` side columns flanking `(32, 16)`) and `tests/test_sg_postcard_illustration.gd` (column vertical-separation regression test `absf(y1 - y2) >= 32.0`). Visually verified across both the contact sheet and live `640×360` scrolled capture.
- No art assets or postcard JSON files were modified. Risk is low; all 473 tests and both platform exports pass.

## Follow-ups

- None filed (4 Low review observations recorded in `review.md` Debt: occluded `sg_bloom_glow` behind opaque `sg_flower_bloomed`, unrotated elbows on `#16 round_and_round`, duplicated `Vector2(96, 64)` literal in `postcards_page.gd`/`postcards_page_widgets.gd`, and minor `row.size.y == 76.0` assertion placement in `test_sg_postcards_page.gd`).

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No save schema, asset, or migration rollback steps are required.
