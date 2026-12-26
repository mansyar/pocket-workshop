# Replace Random Postcard Sticker Scatter with Deterministic Storybook Vignette Compositions — Implementation Plan

> **Branch:** `feat/20261226-postcard-storybook-vignettes`
> **Base:** `main` @ `914a2b7314c59f92915608d3894f14e34bd8ce76`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Deterministic `96×64` Vignettes, Row Alignment & Contract Tests

- **Goal:** Replace hash-scattered postcard sticker piles with 4 deterministic `96×64` exact `1:1` (`32×32`) storybook vignette templates, fix all flower-base / glow layering, widen `EntryIllustration` & `LockedStamp` to `96×64`, and enforce all invariants in unit/contract tests.
- **Depends on:** none
- **Covers:** FR-1, FR-2, FR-3, FR-4, FR-5, FR-6, FR-7, FR-8, NFR-1, NFR-2, NFR-3, AC-1, AC-2, AC-3, AC-4, AC-6, AC-7, AC-8
- **Touches:** `games/signal_garden/ui/postcard_illustration.gd`, `games/signal_garden/ui/postcards_page.gd`, `games/signal_garden/ui/postcards_page_widgets.gd`, `tests/test_sg_postcard_illustration.gd`, `tests/test_sg_postcards_page.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** dcec8d6
- **Evidence:** conductor/tracks/20261226-postcard-storybook-vignettes/verification/phase-1.md

- [x] **P1.T1: Update postcard illustration & page contract tests** — covers: FR-8, AC-1, AC-2, AC-3, AC-4, AC-6, AC-7, AC-8
  - [x] **P1.T1.1: Update `tests/test_sg_postcard_illustration.gd` to assert `CANVAS_SIZE == Vector2(96, 64)`, 4 valid template names, `scale == 1.0`, integer coords in `[0..64, 0..32]`, zero orphaned `sg_flower_required`/`sg_flower_accumulated`/`sg_bloom_glow` overlays, `20/20` unique signatures, determinism, and fallback safety**
  - [x] **P1.T1.2: Update `tests/test_sg_postcards_page.gd` to verify `EntryIllustration` and `LockedStamp` `96×64` sizing, aligned text columns, all 20 titles/Big Ideas, and 16-word Big Idea 2-line wrapping**
- [x] **P1.T2: Implement the 4 deterministic `96×64` vignette templates** — covers: FR-1, FR-2, FR-3, FR-4, FR-5, NFR-1, NFR-2, NFR-3
  - [x] **P1.T2.1: Replace `_stable_hash(...)` scatter in `games/signal_garden/ui/postcard_illustration.gd` with `CANVAS_SIZE = Vector2(96, 64)`, templates `single_flow`, `split_garden`, `crossroads`, and `grand_bloom`, explicit integer-snapped `1:1` recipes for all 20 `art_key`s + fallback, and painter's-order base layering (`sg_flower_base` beneath overlays, `sg_bloom_glow` behind blooms)**
  - [x] **P1.T2.2: Set `TEXTURE_FILTER_NEAREST` and draw the framed storybook paper mat (`CREAM`, subtle `CREAM_SHADOW` ground band/inner line, `1 px` `BARK` border) with integer-snapped stage centering**
- [x] **P1.T3: Align `EntryIllustration` and `LockedStamp` at `96×64`** — covers: FR-6, FR-7, AC-6, AC-7
  - [x] **P1.T3.1: Update `EntryIllustration` in `games/signal_garden/ui/postcards_page.gd` and `LockedStamp` in `games/signal_garden/ui/postcards_page_widgets.gd` to `Vector2(96, 64)` with `ui_stamp_locked.png` centered at `(24, 8)`**

## Phase 2: Visual Capture Matrix, Contact Sheet, Changelog Sync & PR Media

- **Goal:** Generate and visually inspect a 20-card contact sheet and fresh `640×360` live OpenGL3 Postcards captures, stage curated media for PR attachment, and update `CHANGELOG.md`.
- **Depends on:** Phase 1
- **Covers:** FR-9, NFR-4, NFR-5, AC-5, AC-6, AC-7, AC-9
- **Touches:** `CHANGELOG.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified
- **Result:** verified
- **Checkpoint:** 7fab389
- **Evidence:** conductor/tracks/20261226-postcard-storybook-vignettes/verification/phase-2.md

- [x] **P2.T1: Render 20-card contact sheet & live `640×360` Postcards captures** — covers: FR-9, AC-5, AC-6, AC-7
  - [x] **P2.T1.1: Render a 20-card vignette contact sheet (all 4 templates labeled) plus live `640×360` OpenGL3 captures (unlocked top cards, mixed locked/unlocked alignment, scrolled late templates, `+30%` pseudo-l10n) under `.conductor/evidence/rm13-phase-2/`**
- [x] **P2.T2: Visually inspect captures and stage PR media** — covers: FR-9, AC-5, AC-9
  - [x] **P2.T2.1: Inspect every rendered PNG for `1:1` crispness, base layering, zero clipping, and alignment; copy curated screenshots into `.conductor/media/20261226-postcard-storybook-vignettes/`**
- [x] **P2.T3: Update `CHANGELOG.md` under `0.1.0`** — covers: NFR-5, AC-9
  - [x] **P2.T3.1: Add the RM-13 bullet under `## [0.1.0] - 2026-12-22` (no `## [Unreleased]`) and verify `tests/test_release_workflow.gd` passes**
