# Phase 2 Verification — Signal Garden MVP Release

- **Track:** `20261222-signal-garden-mvp-release`
- **Phase:** 2 — Distinct icons, load-error queue, overlay focus and StatusRow safe margins
- **Date:** 2026-12-22
- **Branch:** `chore/20261222-signal-garden-mvp-release`
- **Base commit:** `5105b0bf2c5aac495971b601c1920b7925eb81f9`
- **Head commit:** this final Phase 2 commit (P2.T3 + phase evidence; parent `6949a75`)
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| P2.T1 targeted | `gd-tools test tests/test_sg_art_contract.gd tests/test_sg_play_scene.gd --compact` | 0 | 66/66 passed; new icon contract and scene wiring verified |
| P2.T2 targeted | `gd-tools test tests/test_sg_postcards_page.gd --compact` | 0 | 6/6 passed; queue navigation, reload preservation and focus behavior verified |
| P2.T2 targeted | `gd-tools test tests/test_sg_play_controller.gd tests/test_sg_play_scene.gd --compact` | 0 | 109/109 passed; ordered card queue and overlay controls verified |
| P2.T3 targeted | `gd-tools test tests/test_garden_shed_page.gd --compact` | 0 | 11/11 passed; reset-dialog focus and fallback verified |
| P2.T3 targeted | `gd-tools test tests/test_sg_play_scene.gd --compact` | 0 | 56/56 passed; overlay focus and StatusRow layout tests verified |
| Verification (exact) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Lint/format passed; 425/425 tests passed; 93.7% line / 87.3% branch coverage; Godot import completed cleanly |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| FR-4 / AC-4 | Distinct original 24×24 palette-only binary-alpha `px` Garden Shed and Postcards icons exist; destination buttons use them; old destination reuse is removed while `ui_icon_cards` remains for card/constraint use; art/theme contracts pass | `art/recipes/ui/ui_icon_garden_shed.px.json`, `art/recipes/ui/ui_icon_postcards.px.json`, `assets/art/ui/ui_icon_garden_shed.png`, `assets/art/ui/ui_icon_postcards.png`; `px_validate` strict passed; `tests/test_sg_art_contract.gd`; `tests/test_sg_play_scene.gd`; `.conductor/evidence/phase-2/play_scene_nav_icons.png` | verified |
| FR-6 / AC-6 | Ordered card and postcard load-error queues let every entry be inspected in order with next/previous and dismiss controls; clear empty-state copy exists; entries survive reloads without being dropped | `games/signal_garden/ui/play_controller.gd`, `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/postcards_page.gd`; `common/i18n/sg_strings.csv`; contract tests in `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`, `tests/test_sg_postcards_page.gd`; `.conductor/evidence/phase-2/error_queue_overlay.png`, `error_queue_second_issue.png`, `postcards_error_queue.png` | verified |
| FR-7 / AC-7 | Opening Seed Note, load-error and Completion overlays moves focus inside; closing via confirm/cancel/Esc/Android Back returns focus to the invoking control or a focusable logical default; Garden Shed reset dialog and Postcards page preserve deterministic focus restoration; StatusRow contextual controls remain inside the 640×360 safe area for long localized text | `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/garden_shed_page.gd`; focus/layout tests in `tests/test_sg_play_scene.gd` and `tests/test_garden_shed_page.gd`; `.conductor/evidence/phase-2/status_row_long_locale.png`, `status_row_context_ellipsis.png` | verified |
| NFR-2 / AC-16 | 640×360 Storybook Garden presentation, 44×44 targets, palette-only nearest-neighbour art, non-color cues, Reduced Motion behavior and keyboard/Esc/Back flows are preserved | Full test suite (425/425); `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd`, `tests/test_sg_play_scene.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`; Windows screenshots above | verified (automated); manual device/accessibility checks remain pending |

## Evidence Paths

- `.conductor/evidence/phase-2/play_scene_nav_icons.png` — 640×360 Windows capture showing distinct Garden Shed and Postcards nav icons; uncommitted.
- `.conductor/evidence/phase-2/status_row_long_locale.png` — long synthetic locale StatusRow wrapping and safe-area capture; uncommitted.
- `.conductor/evidence/phase-2/status_row_context_ellipsis.png` — long localized context-button ellipsis capture; uncommitted.
- `.conductor/evidence/phase-2/error_queue_overlay.png` — card error queue first entry (`1 of 2`); uncommitted.
- `.conductor/evidence/phase-2/error_queue_second_issue.png` — card error queue second entry (`2 of 2`); uncommitted.
- `.conductor/evidence/phase-2/postcards_error_queue.png` — postcard error queue (`1 of 2`) with previous/next/dismiss controls; uncommitted.
- `.conductor/evidence/phase-2/build_icons.py` — gitignored scratch generator used for icon recipe authoring; uncommitted.

## Deviations

- None. All changes are within the Phase 2 Touch set plus the allowed phase evidence file and `.conductor/evidence/phase-2/` scratch.

## Notes

- Task commits: P2.T1 `097834b`, P2.T2 `6949a75`; P2.T3 and this evidence file are in the final Phase 2 commit (parent `6949a75`).
- `tests/test_sg_theme_contract.gd` required no change; existing theme icon sizing/contrast checks remain green.
- Windows screenshots were captured on a 640×360 OpenGL window run; logs and screenshots are gitignored and not committed.
- Human-only QA, real-device Android checks and release playtest items remain pending as documented by the release track; Phase 3 module extraction and lint-suppression removal were intentionally left untouched.

## Primary verification

- Phase guard (reported commits `097834b,6949a75,b6cd684`): `ok: true`; no state or secret violations, no outside-touch files, working tree clean, `can_squash: true`.
- Exact verification gate `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`: exit 0; format/lint clean (52 files); 425/425 tests passed; coverage 93.7% lines / 87.3% branches; headless import clean.
- Primary inspected diffs and Windows captures: new Garden Shed/Postcards icons are distinct 24x24 palette-only binary-alpha sprites wired to the destination buttons while Cards/constraint uses keep `ui_icon_cards`; card and postcard error queues inspect every entry in order and have clear empty states; overlay focus moves inside and restores to invoker/default on close/Esc/Back; long-locale StatusRow keeps its contextual button inside 640x360 safe area.
- Primary verdict: accepted. FR-4, FR-6, FR-7, NFR-2, AC-4, AC-6, AC-7 verified; manual device/accessibility checks remain pending.
