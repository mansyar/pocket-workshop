# Standardize the 24x24 Icon Family, Refresh Brand Art, and Retire Stale Boot Motif — Implementation Plan

> **Branch:** `feat/20261226-icon-brand-art-refresh`
> **Base:** `main` @ `6c5739b23220a7db6028461666d180c55385457d`
>
> Phase states are `pending`, `in_progress`, `verified`, `failed`, or `blocked`.
> Only the primary agent writes this file. Phase subagents report results and the
> primary records them.

## Phase 1: Rework All 15 `24×24` UI Icons

- **Goal:** Standardize all 15 `ui_icon_*.px.json` recipes and re-render `24×24` PNGs to one cohesive Warm Garden Morning storybook style (1 px `INK`/`BARK` sel-out, 2-tone top-left shading, isolated px `< 10`, clean margins), validated via offline `px` CLI and inspected on a 1×/4× + grayscale contact sheet.
- **Depends on:** none
- **Covers:** FR-1, NFR-1, NFR-2, NFR-3, AC-1, AC-2
- **Touches:** `art/recipes/ui/ui_icon_*.px.json`, `assets/art/ui/ui_icon_*.png`, `assets/art/ui/ui_icon_*.png.import`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P1.T1: Rework action & navigation icons (`remove`, `grow`, `rotate`, `undo`, `reset`, `prev`, `next`, `hint`)** — covers: FR-1, NFR-1, NFR-2
  - [x] **P1.T1.1: Replace `ui_icon_remove` with bold rounded terracotta `×` (§4.8 Snippet C), simplify `ui_icon_grow`, give `ui_icon_rotate` clean border margin (clear of `y=0`), and add 2-tone shading + 1 px `INK`/`BARK` sel-out to `undo`, `reset`, `prev`, `next`, and `hint`**
- [x] **P1.T2: Rework channel, lock & mode icons (`water`, `light`, `lock`, `cards`, `sandbox`, `postcards`, `garden_shed`)** — covers: FR-1, NFR-1, NFR-2
  - [x] **P1.T2.1: Harmonize outline weight (1 px `INK`/`BARK` sel-out, fixing `water`'s 2 px halo), anchor `light` sun/rays with `BARK` for >= 3:1 contrast on cream, and polish 2-tone shading on `lock`, `cards`, `sandbox`, `postcards`, and `garden_shed`**
- [x] **P1.T3: Validate, render all 15 icons with `px` CLI, and generate contact sheet** — covers: FR-1, NFR-3, AC-1, AC-2
  - [x] **P1.T3.1: Run `node D:/Projects/px/dist/cli.js validate` and `render` on all 15 `ui_icon_*.px.json` recipes, generate 1×/4× color + grayscale contact sheet under `.conductor/evidence/rm12-phase-1/`, and reimport via Godot**

**Result:** verified
**Checkpoint:** 12a9880
**Evidence:** conductor/tracks/20261226-icon-brand-art-refresh/verification/phase-1.md

## Phase 2: Refresh Wordmark, App Icon & Boot Splash + Retire Stale Boot Motif

- **Goal:** Refresh `ui_wordmark_pocket_workshop` (`208×32`, chunky carved cream/gold lettering, no center dot), `app_icon` (`64×64`, sunlit storybook badge), and `boot_splash` (`256×144`, opaque sunlit morning garden scene reusing the refreshed wordmark), delete `seed_sprout_motif`, update `tests/test_brand_presentation.gd`, and produce a brand contact sheet.
- **Depends on:** Phase 1
- **Covers:** FR-2, FR-3, FR-4, NFR-1, NFR-2, NFR-3, AC-3, AC-4, AC-5
- **Touches:** `art/recipes/ui/ui_wordmark_pocket_workshop.px.json`, `assets/art/ui/ui_wordmark_pocket_workshop.png`, `assets/art/ui/ui_wordmark_pocket_workshop.png.import`, `art/recipes/brand/app_icon.px.json`, `assets/art/brand/app_icon.png`, `assets/art/brand/app_icon.png.import`, `art/recipes/brand/boot_splash.px.json`, `assets/art/brand/boot_splash.png`, `assets/art/brand/boot_splash.png.import`, `art/recipes/boot/seed_sprout_motif.px.json`, `assets/art/boot/seed_sprout_motif.png`, `assets/art/boot/seed_sprout_motif.png.import`, `tests/test_brand_presentation.gd`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Status:** verified

- [x] **P2.T1: Refresh `ui_wordmark_pocket_workshop.px.json` (`208×32`) and render PNG** — covers: FR-2, NFR-1, NFR-2
  - [x] **P2.T1.1: Replace thin `INK`+`GOLD_DEEP` stems and center dot with chunky carved cream/gold pixel lettering, `BARK`/`INK` outline, cohesive glyph heights, and single-layer `>= 2` `ascii_blit` structure**
- [x] **P2.T2: Refresh `app_icon.px.json` (`64×64`) and `boot_splash.px.json` (`256×144`) and render PNGs** — covers: FR-3, NFR-1, NFR-2
  - [x] **P2.T2.1: Replace dominant flat `WATER_LIGHT` sky fills with warm sunlit storybook garden scenes (`WATER_LIGHT` < 30% on `app_icon`, < 35% on `boot_splash`), rounded transparent badge on `app_icon`, and centered refreshed wordmark on opaque `boot_splash`**
- [x] **P2.T3: Retire `seed_sprout_motif` and update `tests/test_brand_presentation.gd`** — covers: FR-4, AC-5
  - [x] **P2.T3.1: Delete `art/recipes/boot/seed_sprout_motif.px.json`, `assets/art/boot/seed_sprout_motif.png`, and `.png.import`; remove active motif assertions from `tests/test_brand_presentation.gd`; render brand contact sheet under `.conductor/evidence/rm12-phase-2/`; validate all 3 brand recipes with `px` CLI and reimport**

**Result:** verified
**Checkpoint:** d20af79
**Evidence:** conductor/tracks/20261226-icon-brand-art-refresh/verification/phase-2.md

## Phase 3: Icon & Brand Hygiene Contract Tests, Live 640×360 Captures & Docs

- **Goal:** Add automated hygiene contracts for all 15 icons, 3 brand assets, and retired `seed_sprout_motif`, sync `CREDITS.md` and `CHANGELOG.md` (under `## [0.1.0]`), capture fresh live `640×360` screenshots (Cards, Sandbox, Garden Shed, Postcards) for inspection and PR media, and verify smoke boot.
- **Depends on:** Phase 2
- **Covers:** FR-5, FR-6, FR-7, NFR-4, NFR-5, AC-6, AC-7, AC-8
- **Touches:** `tests/test_sg_icon_brand_hygiene.gd`, `CREDITS.md`, `CHANGELOG.md`
- **Verification:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`
- **Status:** verified

- [x] **P3.T1: Add `tests/test_sg_icon_brand_hygiene.gd`** — covers: FR-5, AC-6
  - [x] **P3.T1.1: Assert 24×24 binary alpha, 20-color palette, isolated px `< 10`, pairwise distinct hashes, `ui_icon_rotate` clean `y=0` margin, `boot_splash` `< 35%` `WATER_LIGHT` & opaque, `app_icon` `< 30%` `WATER_LIGHT` & transparent corners, and non-existence of retired `seed_sprout_motif` files**
- [x] **P3.T2: Sync `CREDITS.md` and `CHANGELOG.md`** — covers: FR-7, AC-8
  - [x] **P3.T2.1: Remove `seed_sprout_motif` row from `CREDITS.md` and describe refreshed icon family, wordmark, app icon, and boot splash; add concise RM-12 entry under `## [0.1.0]` in `CHANGELOG.md` (no `## [Unreleased]`)**
- [x] **P3.T3: Capture live `640×360` OpenGL3 screenshots & run smoke boot** — covers: FR-6, NFR-4, NFR-5, AC-7
  - [x] **P3.T3.1: Capture Cards, Sandbox, Garden Shed, and Postcards at `640×360` under `.conductor/evidence/rm12-phase-3/` (and stage curated PNGs for PR media under `.conductor/media/20261226-icon-brand-art-refresh/`), verify visually, and run headless smoke boot**

**Result:** verified
**Checkpoint:** b02cc8b
**Evidence:** conductor/tracks/20261226-icon-brand-art-refresh/verification/phase-3.md
