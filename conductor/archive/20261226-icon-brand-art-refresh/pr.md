## Summary

Standardizes all 15 `24×24` Storybook Garden UI icons with consistent 1 px `INK`/`BARK` sel-out outlines and 2-tone shading, refreshes the `208×32` `Pocket Workshop` wordmark (carved cream/gold lettering, no center-dot artifact), `64×64` `app_icon` badge, and `256×144` opaque sunlit `boot_splash` (with exact `1887/1887` wordmark pixel parity), retires the orphaned `seed_sprout_motif` boot relic (folded in from `RM-15`), and adds `tests/test_sg_icon_brand_hygiene.gd` to lock in pixel hygiene permanently.

## Track

- **ID:** `20261226-icon-brand-art-refresh` (linked from `RM-12`; stale boot-motif retirement folded in from `RM-15`)
- **Type:** `feature`
- **Spec:** [`conductor/archive/20261226-icon-brand-art-refresh/spec.md`](conductor/archive/20261226-icon-brand-art-refresh/spec.md)
- **Plan:** [`conductor/archive/20261226-icon-brand-art-refresh/plan.md`](conductor/archive/20261226-icon-brand-art-refresh/plan.md)
- **Review:** [`conductor/archive/20261226-icon-brand-art-refresh/review.md`](conductor/archive/20261226-icon-brand-art-refresh/review.md)

## What happened

| Phase | Goal | Result | Checkpoint | Notes |
| --- | --- | --- | --- | --- |
| 1: Rework All 15 `24×24` UI Icons | Consistent 1 px `INK`/`BARK` sel-out, 2-tone shading, bold `remove` `×`, simplified `grow`, clean `rotate` margins, `BARK`-anchored `light` | verified | `12a9880` | `iso4` down to `0–7` (from up to `35`); `non_ink_edges = 0` across all 15 icons; 15 distinct hashes |
| 2: Refresh Brand Art & Retire `seed_sprout_motif` | Carved cream/gold `208×32` wordmark, sunlit `64×64` `app_icon` badge, opaque `256×144` `boot_splash`, delete `seed_sprout_motif.*` | verified | `d20af79` | `app_icon` `WATER_LIGHT` `35.9%` → `7.6%`; `boot_splash` `52.0%` → `5.1%`; `1887/1887` wordmark parity at `(24, 14)` |
| 3: Hygiene Contract Tests, Captures & Docs | Add `tests/test_sg_icon_brand_hygiene.gd`, sync `CREDITS.md` & `CHANGELOG.md` (under `[0.1.0]`), capture live `640×360` PNGs & smoke boot | verified | `b02cc8b` | `471/471` tests (`92.7%` line / `83.5%` branch); `.gd.uid` tracked matching repo convention |
| R1: Review Fixes (Fast Path) | Resolve `F2` (`UI_ICONS` disk cross-check) & `F3` (LF normalization) | verified | `7bceaa7` | `F1` (`ui_icon_rotate` optional 1–2 px inner-gap polish) deferred as non-blocking Low nit |

## Requirements

- [x] `FR-1` — All 15 `24×24` `ui_icon_*` standardized on locked 20-color palette (`tests/test_sg_icon_brand_hygiene.gd`)
- [x] `FR-2` — `ui_wordmark_pocket_workshop` (`208×32`, single layer, 2 `ascii_blit` ops, zero center dot)
- [x] `FR-3` — `app_icon` (`64×64`, transparent rounded badge) and `boot_splash` (`256×144`, opaque sunlit garden scene with exact wordmark parity)
- [x] `FR-4` — Retired `seed_sprout_motif.*`, updated `test_brand_presentation.gd`, `CREDITS.md`, and refined `RM-15`
- [x] `FR-5` — `tests/test_sg_icon_brand_hygiene.gd` (with disk-parity cross-check from R1)
- [x] `FR-6` — Contact sheets + 4 live `640×360` OpenGL3 captures inspected & attached below
- [x] `FR-7` — `CREDITS.md`, `CHANGELOG.md` (under `[0.1.0]`), and `conductor/tech-stack.md` synced
- [x] `NFR-1..NFR-5`, `AC-1..AC-8` — Verified in `verification/{phase-1,phase-2,phase-3,phase-R1,integrated}.md`

## Verification

| Layer | Command | Result | Evidence |
| --- | --- | --- | --- |
| art / `px validate` | `node D:/Projects/px/dist/cli.js validate` ×18 | pass | `conductor/archive/20261226-icon-brand-art-refresh/verification/integrated.md` |
| static / format + lint | `gd-tools check --skip-test` | pass | `conductor/archive/20261226-icon-brand-art-refresh/verification/phase-R1.md` |
| unit + contract + coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | pass | `471/471` passed (`92.7%` line / `83.5%` branch); `6/6` hygiene tests post-R1 |
| typecheck / import | `C:\Godot\godot_console.exe --headless --path . --import` | pass | `conductor/archive/20261226-icon-brand-art-refresh/verification/integrated.md` |
| smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | pass | `conductor/archive/20261226-icon-brand-art-refresh/verification/integrated.md` |
| build | Windows release exe (`105,471,304` B) + Android debug APK (`78,890,400` B) | pass | `conductor/archive/20261226-icon-brand-art-refresh/verification/integrated.md` |

## Media

All captures taken on `feat/20261226-icon-brand-art-refresh` (`b02cc8b` — identical assets at PR head):

![Refreshed 24x24 UI icons contact sheet (1x/4x color + grayscale)](https://github.com/user-attachments/assets/8b26d09c-ca0c-4d1a-bef8-70d89d698d69)

![Refreshed brand assets contact sheet (wordmark, app icon, boot splash)](https://github.com/user-attachments/assets/1ae638e0-39e6-4744-bba2-2a8c1e989865)

![Cards screen (640x360) with standardized icons](https://github.com/user-attachments/assets/7e464062-5c17-4f73-9ab8-473d13da995f)

![Sandbox screen (640x360) with standardized icons](https://github.com/user-attachments/assets/0d5a6e56-6960-4508-a52e-05f02973d653)

![Garden Shed overlay (640x360) with 1:1 carved wordmark](https://github.com/user-attachments/assets/4ac1c035-1854-4f2a-80d4-ac6abed17a9c)

![Postcards scrapbook (640x360) with refreshed Back icon](https://github.com/user-attachments/assets/05c94255-8e10-477d-9842-8992580237e4)

## Review

- **Verdict:** `PASS` (Round 1 returned `PASS WITH FINDINGS`: 0 Critical, 0 High, 0 Medium, 3 Low; `F2` & `F3` fixed, `F1` deferred as optional Low polish)
- **Rounds:** 1
- **Fixed:** 2 findings
- **Accepted/deferred:** 1 (`F1`)

## Deviations and risks

- `tests/test_sg_icon_brand_hygiene.gd.uid` was generated by Godot `--import` and committed to match repo conventions.
- Pending human-only checks (audio listening, 5-tester playtest, physical Android QA, release signing, `v0.1.0` tag) remain pending per `docs/RELEASE.md`.

## Follow-ups

- Optional: revisit `F1` (`ui_icon_rotate` 1–2 px inner gap) if `RM-14` playtest flags it at `1×`.

## Rollback

```bash
# Merge commit
git revert --no-edit -m 1 <merge-commit>
```
