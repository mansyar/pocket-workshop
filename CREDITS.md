# Credits

Pocket Workshop is built with original code and art unless listed below. All
current art is original `px` output rendered from the committed recipes under
`art/recipes/`; no third-party or stock art is bundled. No audio assets have
been added yet.

## Fonts

- **Pixelify Sans Regular** — Copyright 2021 The Pixelify Sans Project Authors
  (https://github.com/eifetx/Pixelify-Sans), designed by Stefie Justprince.
  - License: SIL Open Font License, Version 1.1
    (https://scripts.sil.org/OFL). The full license text is bundled at
    `assets/fonts/OFL.txt`.
  - Source: https://github.com/googlefonts/Pixelify-Sans at commit
    `39df74aba80df8157546034b878e8be1eb565ced`
    (`fonts/ttf/PixelifySans-Regular.ttf`), also distributed by Google Fonts
    at https://github.com/google/fonts/tree/main/ofl/pixelifysans.
  - Bundled file: `assets/fonts/PixelifySans-Regular.ttf`
    (SHA-256 `5436d485d1713afa376e1744911cbbcc0849eae1eb55ec9bc34c0753993ffef9`).
  - License verification: the bundled `assets/fonts/OFL.txt` matches the
    `OFL.txt` published in the Google Fonts repository for Pixelify Sans, and
    the font's name table declares the SIL Open Font License 1.1.

## Art

All pixel art in `assets/art/` is original to Pocket Workshop. The committed
recipes in `art/recipes/` are the source of truth and are validated and
rendered with the `px` MCP pixel-art pipeline:

| Recipe (source of truth) | Rendered output | Purpose |
| --- | --- | --- |
| `art/recipes/boot/seed_sprout_motif.px.json` | `assets/art/boot/seed_sprout_motif.png` | Reusable seed/sprout brand motif |
| `art/recipes/brand/app_icon.px.json` | `assets/art/brand/app_icon.png` | Placeholder application icon (project icon, Windows executable icon source, Android launcher and splash icon source) |
| `art/recipes/brand/boot_splash.px.json` | `assets/art/brand/boot_splash.png` | Engine boot splash replacement |
| `art/recipes/warm_garden_morning.px.json` | `assets/art/palette/warm_garden_morning.png` | 20-colour warm garden morning palette swatch, shared by the recipes and the runtime palette |
| `art/recipes/sg/*.px.json` | `assets/art/sg/*.png` | Signal Garden gameplay px art (tiles, sources, flowers, pulses, block and bloom effects) |
| `art/recipes/ui/*.px.json` | `assets/art/ui/*.png` | Storybook Garden UI px art (panels, buttons, tabs, tray, seed note, icons) |

No third-party or stock art is used, and no engine-default Godot icon or
splash is used in the build.

Player-facing Signal Garden strings are original to Pocket Workshop and live in
`common/i18n/sg_strings.csv` (imported to
`common/i18n/sg_strings.en.translation`).

## Audio

No audio assets have been added yet. Audio is planned as original synthesized
SFX plus an optional CC0 or generated ambient loop, and will be recorded here
when added.

## Tools

- **Godot Engine 4.8** (stable) — game engine and exporter; MIT License
  (https://godotengine.org).
- **gd-tools 1.0.0** (`gd-tools-cli`, MIT) — test runner, coverage, lint, and
  format harness for this project, including the committed managed
  `addons/gd-tools-*` scaffolding and `gd-tools.toml`.
- **gdtoolkit 4.8.0** (MIT) — provides `gdlint` and `gdformat` underneath
  `gd-tools`.
- **px MCP** — pixel-art recipe validation and rendering pipeline used to
  author the original art listed above.
- **Python 3.13** — runtime for the `gd-tools` development harness.
