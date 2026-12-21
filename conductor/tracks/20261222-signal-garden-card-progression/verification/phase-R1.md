# Phase R1: Review Fixes

- **Track:** `20261222-signal-garden-card-progression`
- **Round:** 1
- **Touched files:** `common/i18n/sg_strings.csv`, `common/i18n/sg_strings.en.translation`, `tests/test_sg_cards.gd`, `tests/test_sg_play_controller.gd`, `tests/test_sg_play_scene.gd`

Resolved findings:

- **F1 (Medium)** — `CARD_20_HINT` corrected to "Open the valve and switch the filter to light. Turn the splitter upright and lay the delay flat."; compiled `sg_strings.en.translation` regenerated.
- **F2 (Low)** — `tests/test_sg_play_controller.gd` and `tests/test_sg_play_scene.gd` remove generated `user://` fixture JSON after loading the controller/scene.
- **F3 (Low)** — `tests/test_sg_cards.gd` dead locals/parameter removed and redundant re-load/directory-scan loops eliminated.

## Verification

Command: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import && godot --headless --path . --quit-after 2`

- Exit code: 0
- Format/lint: passed
- Tests: 266/266 passed, 0 failed, 0 skipped (5.91s)
- Coverage: 96.7% lines (min 80%), 91.7% branches (min 70%)
- Headless import: clean
- Smoke boot: exit 0, clean
