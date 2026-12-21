# Credits

Pocket Workshop is built with original code and art unless listed below.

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
recipes in `art/recipes/` are the source of truth and are rendered with `px`:

- `art/recipes/boot/seed_sprout_motif.px.json` →
  `assets/art/boot/seed_sprout_motif.png` (boot title card motif).
- `art/recipes/brand/app_icon.px.json` →
  `assets/art/brand/app_icon.png` (placeholder application icon).
- `art/recipes/brand/boot_splash.px.json` →
  `assets/art/brand/boot_splash.png` (engine boot splash replacement).
- `art/recipes/warm_garden_morning.px.json` →
  `assets/art/palette/warm_garden_morning.png` (20-color warm garden morning
  palette swatch, shared by the recipes and the boot card).

No third-party or stock art is used.
