# Phase 4 Verification - Launch Directly Into Signal Garden and Retire Boot Card

**Track:** `20261221-signal-garden-board-ui`
**Branch:** `feat/20261221-signal-garden-board-ui`
**Base:** `c4e5cbc42ba42768dc728a5bcc0b1c9dbe0213df` (`conductor(plan): Mark phase 'Playable scene, board view, HUD shell, and playback presentation' as complete`)
**Status:** verified (headless)

## Task-to-commit mapping

| Task | Scope | Commit |
| --- | --- | --- |
| P4.T1.1 | Boot directly into `play_scene.tscn`; retire foundation boot scene/script and boot strings; keep and re-document brand/motif assets; remove obsolete boot translation expectation from dev-card test; swap export-preset main-scene expectation | `468fc6f268ba51cc708932cdb2bdfc4ab4831e91` |
| P4.T1.2 | Replace boot-only presentation test with brand/main-scene/localization contract test; add runtime export coverage for cards/assets/translations | `9165e9987471b96523aef1a1dd12421cf29cb100` |

Phase 4 code/test commits are content-identical to the tree that passed the exact gate below. The evidence file itself is intentionally left uncommitted for the primary state commit.

## Files changed

Committed:
- `project.godot`
- `CREDITS.md`
- `LICENSE-ASSETS`
- `tests/test_brand_presentation.gd` (+ `.uid`, new)
- `tests/test_export_presets.gd`
- `tests/test_sg_dev_cards.gd` (deviation)
- Deleted: `common/ui/foundation_boot.gd`, `common/ui/foundation_boot.gd.uid`, `common/ui/foundation_boot.tscn`
- Deleted: `common/i18n/boot_strings.csv`, `common/i18n/boot_strings.csv.import`, `common/i18n/boot_strings.en.translation`
- Deleted: `tests/test_boot_presentation.gd`, `tests/test_boot_presentation.gd.uid`

Uncommitted (this evidence file):
- `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-4.md`

No changes were made to `games/signal_garden/ui/play_scene.tscn` (inspected: root full-rect themed Control bound to `play_scene.gd`, no boot asset references; loads standalone and as main scene), `play_scene.gd`, `board_view.gd`, `common/ui/storybook_theme.tres`, `common/ui/warm_garden_palette.gd`, `common/i18n/sg_strings.csv`/`.en.translation`, non-flower art/recipes, core scripts, `export_presets.cfg`, README/CHANGELOG, or other Conductor state.

## Settings diff (`project.godot`)

```diff
-run/main_scene="res://common/ui/foundation_boot.tscn"
+run/main_scene="res://games/signal_garden/ui/play_scene.tscn"
-locale/translations=PackedStringArray("res://common/i18n/boot_strings.en.translation", "res://common/i18n/sg_strings.en.translation")
+locale/translations=PackedStringArray("res://common/i18n/sg_strings.en.translation")
```

Retained unchanged: `config/icon="res://assets/art/brand/app_icon.png"`, `boot_splash/image="res://assets/art/brand/boot_splash.png"`, `boot_splash/use_filter=false`, `boot_splash/bg_color`, `theme/custom="res://common/ui/storybook_theme.tres"`, display/rendering settings, and autoloads.

## Retained brand and reusable boot assets

- App icon: `art/recipes/brand/app_icon.px.json` -> `assets/art/brand/app_icon.png`
- Boot splash: `art/recipes/brand/boot_splash.px.json` -> `assets/art/brand/boot_splash.png`
- Palette: `art/recipes/warm_garden_morning.px.json` -> `assets/art/palette/warm_garden_morning.png`, runtime `common/ui/warm_garden_palette.gd`
- Reusable seed/sprout motif: `art/recipes/boot/seed_sprout_motif.px.json` -> `assets/art/boot/seed_sprout_motif.png`
- Font and license: `assets/fonts/PixelifySans-Regular.ttf`, `assets/fonts/OFL.txt`
- Signal Garden strings: `common/i18n/sg_strings.csv` -> `common/i18n/sg_strings.en.translation` (only registered translation)

`CREDITS.md` now credits the reusable seed/sprout brand motif, app icon, boot splash, palette swatch, px art/recipes, Signal Garden gameplay/UI px art, Pixelify Sans/OFL, and Godot, and states Signal Garden strings live in `common/i18n/sg_strings.csv`. `LICENSE-ASSETS` describes current brand/runtime px art and the Signal Garden translation source; no retired boot card or boot strings are claimed as shipped.

## Tests added / updated

### `tests/test_brand_presentation.gd` (8 tests, new)
1. `test_palette_recipe_matches_runtime_constants`
2. `test_px_recipes_share_the_warm_garden_palette`
3. `test_px_recipe_renders_are_committed`
4. `test_theme_wires_pixelify_sans_with_default_size`
5. `test_pixelify_sans_license_is_bundled_and_verified`
6. `test_sg_strings_are_externalized_in_translation_resource` (`SG_TAB_CARDS`, `SG_ACTION_GROW`, `SG_HINT_TITLE`, `CARD_DEV_01_TITLE`)
7. `test_project_settings_wire_branding_theme_and_new_main_scene` (icon, splash, `use_filter=false`, theme, main scene exists/loads/can instantiate, SG translation registered, boot translation not registered)
8. `test_retired_boot_scene_script_and_strings_are_removed`

### `tests/test_export_presets.gd` (1 test added)
- `test_export_presets_keep_runtime_cards_assets_and_translations`: asserts runtime play scripts, dev card, SG translation, theme, SG/UI art, icon, and splash exist, SG translation is registered, and neither Windows nor Android exclude filters match these runtime paths.

### `tests/test_sg_dev_cards.gd` (deviation)
- Removed `BOOT_TRANSLATION_PATH` and its `translations.has(...)` assertion; kept the SG translation registration and all string-resolution checks.

### Retired
- `tests/test_boot_presentation.gd` (and `.uid`) deleted with the foundation boot script/strings.

## Verification

Exact command run synchronously in foreground from `D:\Projects\pocket-workshop`:

```text
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

- **Exit code:** `0`
- **Format/lint:** `[OK] No lint issues found.`, `[OK] format: passed`, `[OK] lint: passed`, tests skipped for `check --skip-test`.
- **Tests:** `247 total, 247 passed, 0 failed, 0 skipped` in `2.87s`; `[OK] All 247 test(s) passed.`
- **Coverage:** `96.4%` lines (threshold 80%), `91.2%` branches (threshold 70%).
- **`--show-uncovered`:** lists only measured core/controller files (`card_definition.gd`, `card_validator.gd`, `simulation.gd`, `play_controller.gd`); presentation exclusions unchanged.
- **Godot import:** `Godot Engine v4.8.stable.official.6b1d9928d`, exit 0, no errors.

Headless smoke (foreground, synchronous):

```text
godot --headless --path . --quit-after 2
```

- **Exit code:** `0`
- **Result:** boots directly into `res://games/signal_garden/ui/play_scene.tscn`; no script errors, import errors, or crash. Only a pre-existing `play_scene.gd:104` non-equal-opposite-anchors size warning is emitted. The `--quit-after 2` run exits cleanly.

## Acceptance criteria status

- **AC-1 - Verified:** launching the project uses `res://games/signal_garden/ui/play_scene.tscn` as `run/main_scene`; smoke exits 0 and loads the play scene with no errors; retired foundation boot scene/script/strings are removed and tests assert their absence and that no boot translation is registered.
- **AC-7 - Verified:** brand/theme/motif/palette pieces still render and wire Pixelify Sans default 16 with `type="Theme"`; app icon, boot splash, and palette settings unchanged; brand presentation tests pass alongside 247-test suite.
- **AC-8 - Verified:** export presets remain unchanged and exclude development-only paths (`addons/gd-tools-*`, `tests/*`, `art/recipes/*`, `conductor/*`) while keeping runtime cards, assets, theme, and SG translation exportable; SG translation is the only registered locale resource; full gate and Godot import exit 0.

## Deviations

1. `tests/test_sg_dev_cards.gd` - not in the brief's Touches; removed the `BOOT_TRANSLATION_PATH` reference and registration assertion because the retired boot translation is no longer in project settings. Minimal required for the suite to pass.
2. `tests/test_boot_presentation.gd` deletion and the minimal `BOOT_SCENE_PATH` -> `PLAY_SCENE_PATH` update in `tests/test_export_presets.gd` landed in the P4.T1.1 commit so every commit keeps the suite green; the new brand contract test and runtime export coverage test landed in P4.T1.2.
3. `tests/test_brand_presentation.gd.uid` - Godot-generated sidecar for the new test script.

## Blockers

None.

## Primary verification

- **Verified by:** primary orchestrator on 2026-12-21.
- **Head inspected:** `9165e9987471b96523aef1a1dd12421cf29cb100` (`468fc6f`, `9165e99`) on `feat/20261221-signal-garden-board-ui` at base `c4e5cbc42ba42768dc728a5bcc0b1c9dbe0213df`; evidence untracked before acceptance, tree otherwise clean.
- **Guard result:** clean tree, only accepted deviation (`tests/test_sg_dev_cards.gd`) and Godot `.uid` sidecars outside Touches, no state/secret violations, commits squashable.
- **Independent gate rerun:** exit 0. `gd-tools check --skip-test` format/lint passed; `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` 247/247 tests passed in 2.79s, 96.4% lines / 91.2% branches; uncovered report still lists `play_controller.gd` and core scripts; `godot --headless --path . --import` exit 0.
- **Independent headless smoke:** `godot --headless --path . --quit-after 2` exit 0, boots `res://games/signal_garden/ui/play_scene.tscn` with no script/import errors or crash. Emits the pre-existing anchor warning at `games/signal_garden/ui/play_scene.gd:104`; queued for Phase 5 polish.
- **Diff confirmation:** main scene now `res://games/signal_garden/ui/play_scene.tscn`; only `sg_strings.en.translation` registered; foundation boot script/scene/uid and boot strings removed; brand motif/icon/splash/palette/font/OFL retained; `CREDITS.md` and `LICENSE-ASSETS` updated; export presets retain dev exclusions and runtime cards/art/translation remain exported. No theme, controller, core, or gameplay scene script changes.
- **Accepted deviations:** removal of obsolete `BOOT_TRANSLATION_PATH` assertion in `tests/test_sg_dev_cards.gd`; minimal main-scene test swap committed in P4.T1.1 to keep commits green; Godot-generated `.uid` sidecars.
- **Result:** Phase 4 independently verified (headless).
