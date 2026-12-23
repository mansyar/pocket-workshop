## Summary

Reworks Signal Garden's 18 P0/P1 gameplay recipes and 32 UI 9-slice surfaces for contrast, readability, seam-free stretching, and a coherent 5-frame bloom animation, staying within the existing 20-color palette and binary alpha. Regenerates all affected PNG/sheet assets through `px`, synchronizes the storybook theme's 9-slice margins (`ui_panel_storybook` 17→12 px), and adds executable contracts that failed against the v0.1.0 baseline and pass now.

## Track

- **ID:** `20261222-signal-garden-pixel-art-rework`
- **Type:** `bug`
- **Spec:** [`conductor/archive/20261222-signal-garden-pixel-art-rework/spec.md`](conductor/archive/20261222-signal-garden-pixel-art-rework/spec.md)
- **Plan:** [`conductor/archive/20261222-signal-garden-pixel-art-rework/plan.md`](conductor/archive/20261222-signal-garden-pixel-art-rework/plan.md)
- **Review:** [`conductor/archive/20261222-signal-garden-pixel-art-rework/review.md`](conductor/archive/20261222-signal-garden-pixel-art-rework/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: P0 gameplay readability and bloom animation | Rework light source, gate/filter tiles, flower set, and 5-frame bloom flourish; add failing-then-passing contracts | verified | `bbeb20e` | 7 recipes/assets + `test_sg_art_contract.gd`; `px 1.4` frame-0 timing limitation handled by explicit committed-metadata assertions later in R1 |
| 2: Remaining tile, VFX, and marker polish | Rework passive/stateful tiles, VFX, lock marker, blocked cell; add hygiene contracts | verified | `e9468ec` | 11 recipes/assets + new `test_sg_art_hygiene.gd` (+ Godot `.uid` sidecar); frame IDs/counts/durations preserved |
| 3: UI 9-slice surfaces, theme margins, and docs | Rework 32 UI 9-slice textures, sync theme margins, add 9-slice contracts, update docs/evidence | verified | `d3cd844` | 32 recipes/PNGs, `storybook_theme.tres`, theme/9-slice tests, `CHANGELOG.md`; all 32 textures have 0 stretch-band variation and flat centers |
| R1: Review Fixes | Resolve round-1 findings F1–F5 | verified | `b3571ae` | Expanded changelog to all phases, fixed tautological bloom contract, removed disabled-Grow stray pixels, strengthened 4-corner and multi-accent 9-slice contracts |

## Requirements

- [x] `FR-1` — `sg_source_light` matches water source weight, has dark outline, no Water pixels, and ≥3:1 contrast on `CREAM` (`tests/test_sg_art_contract.gd`)
- [x] `FR-2` — Gate/filter/tile coherence, aligned `12..19` ports, `<10` isolated filter pixels, shared valve housing, distinct passive tiles (`test_sg_art_contract.gd`, `tests/test_sg_art_hygiene.gd`)
- [x] `FR-3` — Flower base/accumulated/bloomed readability and 5-frame bloom flourish with committed `px 1.4` metadata assertions (`test_sg_art_contract.gd`)
- [x] `FR-4` — VFX/marker contrast anchors, brass lock language, faceted blocked cell; existing frame IDs/counts/durations preserved (`test_sg_art_hygiene.gd`)
- [x] `FR-5` — All 32 UI 9-slices use soft rounded storybook corners, corner-only ornaments, uniform stretch bands, flat centers, preserved state counts/44×44 sizes, Grow medallion (`tests/test_sg_ui_9slice_contract.gd`)
- [x] `FR-6` — Theme margins match revised recipes (`ui_panel_storybook` 12 px) with no unrelated theme changes (`tests/test_sg_theme_contract.gd`, `test_sg_ui_9slice_contract.gd`)
- [x] `FR-7` — Changes originate in `.px.json`, rendered through `px`; `32×32` frames, binary alpha, `main.0..19` palette, sheet metadata consistent
- [x] `FR-8` — New/updated contracts cover contrast, noise, ports, bloom progression/timing, palette/alpha, and 9-slice uniformity; baseline failure logs recorded
- [x] `FR-9` — Native/zoomed contact sheets, 32 stretched seam examples, and residual limitations recorded in phase evidence
- [x] `NFR-1` — Godot 4.8, typed GDScript tests, existing `px` pipeline; no new dependencies/assets
- [x] `NFR-2` — Frame sizes/IDs/counts, durations ≥120 ms, ≥44×44 interactive textures, and all gameplay/save/card behavior preserved
- [x] `NFR-3` — Color+shape channel cues, ≥3:1 contrast anchors, no rapid flashing introduced
- [x] `NFR-4` — Full configured gate passes (format/lint, 456/456 tests, 92.4% lines / 83.1% branches, import, smoke, builds, visual evidence)
- [x] `NFR-5` — Diff bounded to art recipes/assets, contract tests, theme margins, and required docs/track artifacts
- [x] `NFR-6` — All artwork remains original CC BY 4.0 project art; `CREDITS.md` remains accurate
- [x] `AC-1` — Automated ≥3:1 contrast and outline/channel checks pass for light/source and active gate
- [x] `AC-2` — Gate East port alignment, filter `<10` isolated pixels, eight distinct tile silhouettes
- [x] `AC-3` — Flower contracts, 5-frame sequence, settle equals `sg_flower_bloomed.png`, clean sparkles
- [x] `AC-4` — VFX/marker frame preservation and readability contracts; `px_validate` passes for all changed recipes
- [x] `AC-5` — All changed 9-slices pass stretch/uniformity/corner/ornament contracts and visual seam inspection
- [x] `AC-6` — Theme margin diff contains only required panel margin updates; contracts confirm
- [x] `AC-7` — Palette/alpha/sheet metadata checks and deterministic repeat renders pass
- [x] `AC-8` — Baseline contracts failed on v0.1.0, final 456/456 tests pass with coverage gates
- [x] `AC-9` — Native-resolution and zoomed visual evidence exists for every changed asset/sheet and stretched 9-slice
- [x] `AC-10` — Complete-track scope audit shows no out-of-scope icon/brand/audio/palette/UI-behavior/postcard changes

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| static / lint / format | `gd-tools check --skip-test` | pass | `conductor/archive/20261222-signal-garden-pixel-art-rework/verification/phase-R1.md` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass — 456/456 tests, 92.4% lines / 83.1% branches | `verification/phase-R1.md`, `verification/integrated.md` |
| typecheck / import | `godot --headless --path . --import` | pass (exit 0) | `verification/phase-R1.md`, `verification/integrated.md` |
| smoke | `godot --headless --path . --quit-after 2` | pass (exit 0) | `verification/phase-R1.md`, `verification/integrated.md` |
| build / Windows | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | pass (exit 0; 105,320,768 bytes) | `verification/integrated.md` |
| build / Android | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | pass (exit 0; 78,691,669 bytes) | `verification/integrated.md` |
| visual | `px_validate`/`px_render`, contact sheets, 32 stretched 9-slice examples, seam before/after sheets, scope audit | pass | `.conductor/evidence/phase-{1,2,3}/`, `verification/phase-{1,2,3,R1}.md` |

## Media

- Gameplay recipes at 6× zoom (captured from branch phase-1 evidence at `bbeb20e`): ![Gameplay art zoom 6x](https://github.com/user-attachments/assets/de00e224-aa66-4f9d-bd91-013a120b1032)
- Tiles/VFX baseline-vs-reworked comparison at 3× (phase-2 evidence at `e9468ec`): ![Tiles and VFX before/after](https://github.com/user-attachments/assets/4ed0c4fa-da0e-4df1-9cac-177abdb039a5)
- Reworked 9-slice stretched seam examples (phase-3 evidence at `d3cd844`): ![UI 9-slice stretched seams](https://github.com/user-attachments/assets/21e53df8-427c-4ba9-bc30-d0698d25ffbe)

The post-R1 `ui_btn_grow_disabled` pixel fix was visually checked at native and 8× zoom in `verification/phase-R1.md`; platform builds were refreshed on the post-R1 tree (`0e6b8d1`).

## Review

- **Verdict:** `PASS`
- **Rounds:** 2
- **Fixed:** 5 findings (F1–F5 resolved in R1 and re-verified)
- **Accepted/deferred:** 0

## Deviations and risks

- `px 1.4` cannot assign an independent `id`/`duration` to base sheet frame 0, so `sg_flower_bloom_flourish` encodes the `anticipation` pose as frame 0 (120 ms timing asserted in tests) while recipe/sheet frames 1–4 carry `crack`/`open_overshoot`/`settle`/`sparkle` with `120/140/160/200` ms and `timeline.total_ms = 620`. Runtime playback still uses flat 160 ms per frame (out-of-scope behavior; captured as RM-16).
- `px_validate` rejects unknown recipe metadata keys, so 9-slice margins remain authoritative in `common/ui/storybook_theme.tres` and contract tests rather than recipe metadata.
- `CHANGELOG.md` entries are placed under the existing `[0.1.0]` section because unchanged release-workflow tests forbid `## [Unreleased]`; a version bump can reorganize later.
- Godot 4 generated `.uid` sidecars for the two new typed test scripts; committed for stable resource IDs.
- Residual visual limits documented in phase evidence: closed-gate busy detail at 1×, `crack` frame reads as a terracotta crown at 1×, pre-existing compact leaves on some tiles. Pre-existing `sg_flower_required.sheet.json`/`.sheet.meta.json` mismatch is untouched.
- Human-only release/playtest checks from v0.1.0 remain pending and are not part of this track.

## Follow-ups

- RM-16 — Honor per-frame bloom flourish durations in Signal Garden runtime playback (`conductor/roadmap.md`).

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>

# Squash commit
git revert --no-edit <squash-commit>
```

No data migration or feature flags. Reverting restores v0.1.0 art recipes/renders, theme margins, and tests together; no game/save data format changes.
