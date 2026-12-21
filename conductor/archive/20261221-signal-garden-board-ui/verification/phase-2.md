# Phase 2 Verification — Initial px Art and Custom Storybook Theme

- **Track:** `20261221-signal-garden-board-ui` — Build the playable Signal Garden board and custom Storybook Garden UI/HUD
- **Phase:** 2 — Initial px art and custom Storybook Theme
- **Date:** 2026-12-21
- **Branch:** `feat/20261221-signal-garden-board-ui`
- **Base commit:** `d4269069d8f1eac27284547f25513a0cb4a47018`
- **Implementation head:** `6feb017` (gameplay art `e27e4ed`, UI art + theme + contract tests `6feb017`; this evidence file is committed in the following docs commit)
- **Result:** VERIFIED — 65/65 px recipes valid and rendered, 17/17 new art/theme contract tests pass, full gate green at 213/213 tests, 96.2% line coverage, 90.5% branch coverage, Godot headless import clean.

## Task Commits

| Task | Status | Commit | Scope |
|---|---|---|---|
| P2.T1 | Done | `e27e4ed` | 20 gameplay recipes + renders/sheets (`art/recipes/sg/`, `assets/art/sg/`) |
| P2.T2 | Done | `6feb017` | 45 UI recipes + renders (`art/recipes/ui/`, `assets/art/ui/`), `common/ui/storybook_theme.tres`, `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd` |
| P2.T3 | Done | docs commit | Gate evidence, px critique summary, this file |

## Asset Inventory

All recipes use `palette.main.colors` = the exact 20 hex colors of `art/recipes/warm_garden_morning.px.json` / `WarmGardenPalette.COLORS`, `alpha_mode: binary`, crisp 1× art, slot references only (`main.N`), and no baked text. Renders were produced by px MCP `px_render` (exported framed recipes via `export: true`); a Godot `.import` sidecar is committed beside every PNG.

### Gameplay art (`art/recipes/sg/*.px.json` → `assets/art/sg/*.png`)

Static unframed 32×32 pieces (10):

| Recipe | PNG | Dimensions | Purpose |
|---|---|---|---|
| `sg_tile_straight` | `assets/art/sg/sg_tile_straight.png` | 32×32 | Straight tile, N–S route, gold bud node |
| `sg_tile_elbow` | `assets/art/sg/sg_tile_elbow.png` | 32×32 | Elbow tile, N–E route, gold bend node |
| `sg_tile_splitter` | `assets/art/sg/sg_tile_splitter.png` | 32×32 | Splitter tile, N–E–W route, gold junction |
| `sg_tile_bridge` | `assets/art/sg/sg_tile_bridge.png` | 32×32 | Bridge tile, 4-way wooden deck with leaf supports |
| `sg_tile_delay` | `assets/art/sg/sg_tile_delay.png` | 32×32 | Delay tile, N–S route, hourglass emblem |
| `sg_locked_marker` | `assets/art/sg/sg_locked_marker.png` | 32×32 | Locked tile marker, gold padlock |
| `sg_blocked_cell` | `assets/art/sg/sg_blocked_cell.png` | 32×32 | Blocked cell/stone obstacle, hatched mossy rock |
| `sg_source_water` | `assets/art/sg/sg_source_water.png` | 32×32 | Water source orb, blue droplet + waves, west outlet |
| `sg_source_light` | `assets/art/sg/sg_source_light.png` | 32×32 | Light source sun orb with rays, west outlet |
| `sg_flower_bloomed` | `assets/art/sg/sg_flower_bloomed.png` | 32×32 | Bloomed flower state, terracotta petals + leaves + gold sparkles |

Framed v1.4 32×32 pieces (10; base PNG frame 0 + single-row sheet PNG + `.sheet.json` + `.sheet.meta.json`; all frames `width=32, height=32, y=0`, x = index × 32):

| Stem / sheet path | Frame order at x offsets (duration) | Sheet size | Purpose |
|---|---|---|---|
| `sg_tile_valve` → `assets/art/sg/sg_tile_valve.sheet.png` | 0 `base-open` (x0) → 1 `closed` (x32, 200 ms) | 64×32 | Valve open/closed wheel: green/gold open with leaf check vs terracotta wheel + bar |
| `sg_tile_filter` → `assets/art/sg/sg_tile_filter.sheet.png` | 0 `base-water` (x0) → 1 `light` (x32, 200 ms) | 64×32 | Filter Water (blue droplet diamond) / Light (gold sun diamond) |
| `sg_tile_gate` → `assets/art/sg/sg_tile_gate.sheet.png` | 0 `base-passive` (x0) → 1 `active` (x32, 200 ms) | 64×32 | Gate passive picket fence / active leaf pillars + gold wings + lit EAST control lever |
| `sg_flower_required` → `assets/art/sg/sg_flower_required.sheet.png` | 0 `base-water` (x0) → 1 `light` (x32, 200 ms) → 2 `both` (x64, 200 ms) | 96×32 | Required-channel badges: blue droplet / gold sun / both |
| `sg_flower_accumulated` → `assets/art/sg/sg_flower_accumulated.sheet.png` | 0 `base-partial` (x0) → 1 `complete` (x32, 200 ms) | 64×32 | Accumulated channel cue: partial blue gauge vs complete split blue/gold ring |
| `sg_flower_bloom_flourish` → `assets/art/sg/sg_flower_bloom_flourish.sheet.png` | 0 `base-bud` (x0) → 1 `open` (x32, 120 ms) → 2 `bloom` (x64, 120 ms) → 3 `sparkle` (x96, 120 ms) | 128×32 | Gentle bloom flourish: bud → open petals → full bloom → bloom + attached sparkles |
| `sg_pulse_water` → `assets/art/sg/sg_pulse_water.sheet.png` | 0 `base` (x0) → 1 `ripple1` (x32, 140 ms) → 2 `ripple2` (x64, 140 ms) → 3 `ripple3` (x96, 140 ms) | 128×32 | Water pulse playback effect: droplet orb + expanding ripple rings |
| `sg_pulse_light` → `assets/art/sg/sg_pulse_light.sheet.png` | 0 `base` (x0) → 1 `ray1` (x32, 140 ms) → 2 `ray2` (x64, 140 ms) → 3 `ray3` (x96, 140 ms) | 128×32 | Light pulse playback effect: sun orb + expanding rays |
| `sg_blocked_puff` → `assets/art/sg/sg_blocked_puff.sheet.png` | 0 `base` (x0) → 1 `wobble` (x32, 140 ms) → 2 `disperse` (x64, 140 ms) → 3 `settle` (x96, 140 ms) | 128×32 | Gentle blocked puff/wobble cue (no red X, no sharking/buzzer shape) |
| `sg_bloom_glow` → `assets/art/sg/sg_bloom_glow.sheet.png` | 0 `base` (x0) → 1 `spread` (x32, 160 ms) → 2 `petals` (x64, 160 ms) → 3 `sparkle` (x96, 160 ms) | 128×32 | Bloom glow/petal flourish with gentle spread |

All framed SG recipes also have `assets/art/sg/<stem>.png` (frame 0), `.sheet.png`, `.sheet.json`, `.sheet.meta.json`, and `.meta.json` sidecars. Frame durations are ≥120 ms; no rapid flashing sequence is authored.

### UI art (`art/recipes/ui/*.px.json` → `assets/art/ui/*.png`)

| Recipe | PNG | Dimensions | Purpose |
|---|---|---|---|
| `ui_panel_storybook` | `assets/art/ui/ui_panel_storybook.png` | 48×48 | Rounded cream paper panel, ink outline, bark print shadow, leaf sprig corners (9-slice 14 px) |
| `ui_tray_frame` | `assets/art/ui/ui_tray_frame.png` | 48×48 | Wooden tray frame with cream well and rivets (9-slice 14 px) |
| `ui_seed_note` | `assets/art/ui/ui_seed_note.png` | 64×48 | Seed Note paper note with tape, leaf stamp, folded corner (9-slice 16/14 px) |
| `ui_frame_completion` | `assets/art/ui/ui_frame_completion.png` | 64×64 | Completion frame: gold double border + corner blooms |
| `ui_frame_error` | `assets/art/ui/ui_frame_error.png` | 64×64 | Gentle error/unmet-bloom frame: terracotta border + seed/sprout marks |
| `ui_card_header` | `assets/art/ui/ui_card_header.png` | 64×32 | Card header panel, gold/cream band with sprigs |
| `ui_sandbox_frame` | `assets/art/ui/ui_sandbox_frame.png` | 64×64 | Sandbox page frame, green/gold stitched border |
| `ui_slot_{normal,hover,selected,focus,disabled}` | `assets/art/ui/ui_slot_<state>.png` | 48×48 each | Tray/slot frames: normal cream well; hover leaf corners; selected gold corners + leaf; focus outer leaf/gold ring + gold ticks; disabled muted |
| `ui_tab_{active,inactive,hover,focus,disabled}` | `assets/art/ui/ui_tab_<state>.png` | 48×44 each | Tabs: active raised with gold underline + leaf sprout; inactive recessed with dot; hover lifted; focus ring + underline; disabled muted |
| `ui_btn_primary_{normal,hover,pressed,focus,disabled}` | `assets/art/ui/ui_btn_primary_<state>.png` | 48×48 each | Warm gold primary button states: lighten on hover, 2 px press shift, focus ring, muted disabled |
| `ui_btn_secondary_{normal,hover,pressed,focus,disabled}` | `assets/art/ui/ui_btn_secondary_<state>.png` | 48×48 each | Cream paper-tag secondary button states (same state language) |
| `ui_btn_grow_{normal,hover,pressed,focus,disabled}` | `assets/art/ui/ui_btn_grow_<state>.png` | 64×48 each | Largest warmest Grow medallion button with sprout + Water droplet + Light sun motif, 5 states |
| `ui_icon_water` | `assets/art/ui/ui_icon_water.png` | 24×24 | Water channel icon: outlined blue droplet + highlight |
| `ui_icon_light` | `assets/art/ui/ui_icon_light.png` | 24×24 | Light channel icon: outlined gold sun + rays |
| `ui_icon_grow` | `assets/art/ui/ui_icon_grow.png` | 24×24 | Grow/sprout: brass medallion with sprout, droplet, sun |
| `ui_icon_undo` | `assets/art/ui/ui_icon_undo.png` | 24×24 | Undo curved arrow (terracotta paper-tag) |
| `ui_icon_reset` | `assets/art/ui/ui_icon_reset.png` | 24×24 | Reset circular loop arrow |
| `ui_icon_rotate` | `assets/art/ui/ui_icon_rotate.png` | 24×24 | Rotate tile square + clockwise gold arc |
| `ui_icon_remove` | `assets/art/ui/ui_icon_remove.png` | 24×24 | Remove: tilted eraser with crumbs |
| `ui_icon_hint` | `assets/art/ui/ui_icon_hint.png` | 24×24 | Hint/Seed Note: cream note + sprout + gold spark |
| `ui_icon_lock` | `assets/art/ui/ui_icon_lock.png` | 24×24 | Lock padlock |
| `ui_icon_prev` | `assets/art/ui/ui_icon_prev.png` | 24×24 | Previous card arrow |
| `ui_icon_next` | `assets/art/ui/ui_icon_next.png` | 24×24 | Next card arrow |
| `ui_icon_cards` | `assets/art/ui/ui_icon_cards.png` | 24×24 | Cards tab: stacked cards with terracotta front |
| `ui_icon_sandbox` | `assets/art/ui/ui_icon_sandbox.png` | 24×24 | Sandbox tab: wooden garden bed with sprout |

UI art is static/framed-per-file (each state is its own unframed recipe); no `.sheet.png` for UI. Total UI PNGs: 45 (7 panels + 5 slots + 5 tabs + 15 buttons + 13 icons).

## Theme Inventory for Phase 3 (`common/ui/storybook_theme.tres`)

Single custom `Theme` resource, `default_font` = `res://assets/fonts/PixelifySans-Regular.ttf` (Pixelify Sans), `default_font_size = 16`; 33 `ext_resource` entries = 1 font + 32 distinct UI PNGs; all 62 styleboxes are `StyleBoxTexture` with central-palette colors, no hex literals, no stock `StyleBoxFlat`/empty style. Color set: INK `#2b2119` for default/hover/pressed/focus text and icons, BARK `#4a3324` for disabled text and `SubtleLabel`, INK outline color, transparent label shadow (`BARK` alpha 0).

### Type and variation names

| Theme type / variation | Base type | Usage / styleboxes | Texture / 9-slice margins (L/T/R/B) / content margins (L/T/R/B) |
|---|---|---|---|
| `Panel` | — | `panel` | `ui_panel_storybook.png`; 14/14/14/14; 14/14/14/14 |
| `PanelContainer` | — | `panel` | `ui_panel_storybook.png`; 14/14/14/14; 14/14/14/14 |
| `StorybookPanel` | `PanelContainer` | `panel` | `ui_panel_storybook.png`; 14/14/14/14; 14/14/14/14 |
| `TrayPanel` | `PanelContainer` | `panel` | `ui_tray_frame.png`; 14/14/14/14; 8/8/8/8 |
| `SeedNotePanel` | `PanelContainer` | `panel` | `ui_seed_note.png`; 16/14/16/14; 18/12/18/14 |
| `HeaderPanel` | `PanelContainer` | `panel` | `ui_card_header.png`; 16/12/16/12; 18/6/18/8 |
| `CompletionPanel` | `PanelContainer` | `panel` | `ui_frame_completion.png`; 20/20/20/20; 18/18/18/18 |
| `ErrorPanel` | `PanelContainer` | `panel` | `ui_frame_error.png`; 20/20/20/20; 18/18/18/18 |
| `SandboxPanel` | `PanelContainer` | `panel` | `ui_sandbox_frame.png`; 18/18/18/18; 16/16/16/16 |
| `TooltipPanel` | `Panel` variation | `panel` | `ui_panel_storybook.png`; 14/14/14/14; 12/10/12/10 |
| `Button` (default) | — | `normal`, `hover`, `pressed`, `hover_pressed`, `disabled`, `focus` | `ui_btn_secondary_<normal|hover|pressed|disabled|focus>.png` (`hover_pressed`→pressed); 14/14/14/14; 14/14/14/16; font 16 |
| `PrimaryButton` | `Button` | same 6 states | `ui_btn_primary_<state>.png`; 14/14/14/14; 14/14/14/16; font 16 |
| `SecondaryButton` | `Button` | same 6 states | `ui_btn_secondary_<state>.png`; 14/14/14/14; 14/14/14/16; font 16 |
| `GrowButton` | `Button` | same 6 states | `ui_btn_grow_<state>.png`; 35/38/13/8; 46/10/16/12; font 24, `h_separation` 10; left margin clears 35 px medallion |
| `IconButton` | `Button` | same 6 states | `ui_btn_secondary_<state>.png`; 14/14/14/14; 10/10/10/10; font 16, `icon_max_width` 24, `h_separation` 6 |
| `TabButton` | `Button` | `normal`→inactive, `hover`→hover, `pressed`/`hover_pressed`/`selected`→active, `disabled`, `focus` | `ui_tab_<inactive|hover|active|disabled|focus>.png`; 14/14/14/12; 14/14/14/14; font 16 |
| `SlotButton` | `Button` | `normal`, `hover`, `pressed`/`hover_pressed`/`selected`→selected, `disabled`, `focus` | `ui_slot_<normal|hover|selected|disabled|focus>.png`; 12/12/12/12; 8/8/8/8; font 16 |
| `TabBar` | — | `tab_selected`, `tab_unselected`, `tab_hovered`, `tab_disabled`, `tab_focus` (+ colors/sizes) | `ui_tab_<active|inactive|hover|disabled|focus>.png`; 14/14/14/12; 14/14/14/14; font 16 |
| `TabContainer` | — | same 5 tab styleboxes + `panel` | tabs as `TabBar`; panel `ui_panel_storybook.png`; 14/14/14/14; 14/14/14/14; font 16 |
| `Label` | — | default label | font 16, INK, `line_spacing` 2 |
| `HeadingLabel` | `Label` | headings | font 24, INK |
| `BodyLabel` | `Label` | body copy | font 16, INK |
| `SubtleLabel` | `Label` | secondary copy | font 16, BARK |
| `TooltipLabel` | `Label` | tooltips | font 16, INK, `line_spacing` 2 |

Hit-target guidance for Phase 3: button/tab textures are at least 44 px in both dimensions and content margins + 16 px font (or 24 px icon) reach ≥44 px; use `custom_minimum_size = Vector2(44, 44)` on discrete controls (Grow `≥ (64, 44)`), spacing on the 8 px grid, `IconButton` with 24×24 icons, `SlotButton` around 32×32 tile visuals (content 8 px + 32 px = 48 px), and `SlotButton` `toggle_mode`/`button_pressed` or `selected` stylebox for active slots. Name and rename scene nodes to the types/variations above (e.g. `theme_type_variation = &"TrayPanel"`). Icon textures are at `res://assets/art/ui/ui_icon_<name>.png` (24×24) for `TextureRect`/button `icon`; tile textures at `res://assets/art/sg/...`; framed sheets have `generic.sheet` entries `{index, x, y, width, height, duration?, id?}` for `AtlasTexture`/region slicing.

## px Critique, Validation, and Visual Notes

Tools used via px MCP only for authoring/rendering/validation: `px_init`, `px_draw`, `px_frame add/edit`, `px_validate`, `px_render` (with `export: true` for all 10 framed SG recipes), `px_critique`, `px_inspect`, `px_histogram`. No PNG was hand-fabricated; px wrote every recipe render and sheet. The px exporter names its sheet metadata `<stem>.sheet.meta.json`; per the Phase 2 brief requirement for `<stem>.sheet.json` pairs, each `<stem>.sheet.json` was copied byte-for-byte from the px-written `<stem>.sheet.meta.json` (both files are committed and tested).

### Findings and fixes (iterations)

1. **Bloom flourish orphan pixels:** first render of `sg_flower_bloom_flourish` was blocked by `E_LINT_GATE` with 10 `ORPHAN_PIXEL` errors in the `sparkle` frame (isolated 1 px sparkles). Re-authored all sparkle marks as attached 2×2 clusters within 2 px of the bloom/flourish shape; re-render `ok: true`, no errors. Gentle ripple/ray/puff/glow effects were authored with the same contiguous-cluster rule.
2. **Theme contrast:** `SubtleLabel` and disabled text originally used SOIL_DARK `#6e4b33`, which only reaches 4.31:1 on CREAM_SHADOW and 2.32:1 on GOLD_DEEP. Switched both to BARK `#4a3324` (≥6.4:1 on cream/gold surfaces; INK remains ≥4.7:1 on all gold/cream surfaces), keeping all colors palette-derived. Contract tests assert WCAG AA ratios.
3. **GrowButton 9-slice geometry:** initial texture margins 35/40/13/8 summed to the full 48 px height, leaving no vertically stretchable center. Reduced top margin to 38 px (35/38/13/8, sum 46 < 48; medallion stays inside left/top fixed corners) while retaining 46 px content-left margin for the medallion. Contract tests now assert every stylebox’s 9-slice margins are positive and sum to less than its texture dimensions.
4. **Channel cue iteration:** filter states were authored as distinct color + shape + icon (blue droplet diamond with waves vs gold sun diamond with rays); source Water/Light use droplet orb vs sun-with-rays; flowers use channel badges (droplet/sun/both) plus gauge/ring fill. Filter/source/flower frame colour counts and frame hashes are asserted in `tests/test_sg_art_contract.gd`.

### Final validation status

- `px_validate` over all 65 recipes: **65/65 ok, 0 errors**, 27 warnings (style/banding hints), 834 info findings.
- `px_critique` on 14 representative recipes (`sg_tile_straight`, `sg_tile_valve`, `sg_tile_filter`, `sg_tile_gate`, `sg_flower_required`, `sg_flower_bloom_flourish`, `sg_pulse_water`, `sg_blocked_puff`, `ui_panel_storybook`, `ui_btn_grow_normal`, `ui_seed_note`, `ui_tab_active`, `ui_icon_grow`, `ui_icon_water`): all `ok: true`, 5/6 criteria met; sole gap is `cluster_discipline` = 1 `CLUSTER_THIN` finding per recipe (deliberate 1–2 px leaf/highlight/sparkle accents authored for the Storybook look; info-level, no error-level findings). No blocking lint issues.
- `px_histogram` (6 samples): `sg_tile_straight.png` 822/1024 painted, 11 colors; `sg_tile_filter.sheet.png` 1644/2048 painted, 14 colors; `sg_flower_required.sheet.png` 1403/3072 painted, 13 colors; `ui_panel_storybook.png` 1806/2304 painted, 9 colors; `ui_btn_grow_normal.png` 2334/3072 painted, 12 colors; `ui_icon_water.png` 222/576 painted, 5 colors. **Off-palette colors: 0** in every sample.
- `px_inspect` summaries: `sg_tile_straight` bounds x1 y0 w30 h32, 822 px; `sg_tile_filter` 822 px base / 30×32 bounds; `ui_btn_grow_normal` bounds x2 y2 w60 h44, 2334 px; `ui_seed_note` bounds x1 y0 w62 h45, 2534 px; `ui_icon_water` bounds x3 y3 w18 h18, 222 px.

### Visual coherence notes

- **Storybook Garden identity:** all pieces use ink `#2b2119`/bark outlines, cream paper faces (`#f0dfbb`/`#f9efd7`), offset bark print shadows, gold/terracotta/leaf accents, and leaf-sprig corner flourishes; this matches the existing seed-sprout motif/boot card language. Panels, buttons, tabs, slots, and icons share one outline weight and palette ramp; no greybox or stock chrome remains.
- **32×32 tile silhouettes (grayscale-readable):** straight (vertical bar + round bud), elbow (L bend), splitter (T junction with round node), bridge (horizontal deck with leaf supports), valve (spoked wheel with open/closed bar), delay (hourglass inside vertical route), filter (diamond inset), gate (picket fence vs open wings). Base ports match `TileRules.BASE_SIGNAL_PORTS` (straight/valve/delay/filter/gate N–S, elbow N–E, splitter N–E–W, bridge all four; gate control lever on EAST). Pairwise-distinct raster hashes are asserted.
- **Channel cues use colour + icon + shape:** Water = blue droplet + waves/orb; Light = gold sun + rays. Filter Water/Light, flower required badges, and accumulated cues each differ in both hue and silhouette (colour-vs-colour pixel counts and frame hashes asserted). Locked/blocked use padlock/rock shapes, not colour alone.
- **Effects are gentle:** pulse/glow/puff frames use small expanding shapes with 120–160 ms durations; blocked feedback is a soft cream puff with tiny wobble and no red X or aggressive symbol; no rapid flashing or screen-shake art.
- **UI state readability:** buttons change fill, highlight, press offset, and focus ring (non-colour shape cues); tabs mark active by raised card shape + gold underline + leaf sprout vs recessed inactive with dot; slots mark hover/selected/focus with corner leaves, gold corners, and outer ring/ticks. Icons are 24×24 with bold shapes, distinct silhouettes, and no essential text baked in.
- **Touch/text guidance:** 16 px is the minimum theme text size; headings/Grow use 24 px; 9-slice margins keep textured corners crisp at integer scales; buttons/tabs/slots support ≥44×44 hit areas via content margins and scene minimum sizes.

## Commands

| Layer | Command | Exit | Summary |
|---|---|---|---|
| px authoring/validation | px MCP `px_validate` on all 65 recipes | 0 (tool ok) | 65/65 valid, 0 errors, 27 warnings, 834 infos |
| px critique/histogram/inspect | px MCP `px_critique` (14), `px_histogram` (6), `px_inspect` (5) | 0 (tool ok) | 5/6 criteria met each; sole gap `cluster_discipline` CLUSTER_THIN info accents; 0 off-palette pixels |
| Format iteration | `gd-tools format tests/test_sg_art_contract.gd tests/test_sg_theme_contract.gd` | 0 | Formatted 2 files (after initial parse/lint fixes) |
| Targeted tests (iteration) | `gd-tools test tests/test_sg_art_contract.gd tests/test_sg_theme_contract.gd --compact` | 1 → 0 | First attempts surfaced test parser/theme contrast/GrowButton margin issues; fixed; final 17/17 passed |
| Dev import | `godot --headless --path . --import` | 0 | Generated `.import` sidecars for 45 UI PNGs + 30 SG PNGs |
| **Exact gate — lint** | `gd-tools check --skip-test` (within gate chain) | 0 | No lint issues; format and lint passed |
| **Exact gate — tests/coverage** | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (within gate chain) | 0 | 213/213 tests passed (17 new: 10 art + 7 theme), 96.2% lines, 90.5% branches |
| **Exact gate — import** | `godot --headless --path . --import` (within gate chain) | 0 | Clean import, no errors |
| **Exact combined gate** | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | All layers green |

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
|---|---|---|---|
| FR-6 | One custom `storybook_theme.tres` styles every Control used in play (panels/tray/seed note/header/completion/error/Sandbox, buttons, tabs, slots, labels) with default/hover/pressed/focus/disabled states and 9-slice textures/fonts; px recipes + renders exist for tiles, state variants, sources, flowers, pulses, blocked/bloom effects, UI panels/buttons/tabs/slots/icons | Theme inventory above; `tests/test_sg_theme_contract.gd` (7 tests); `tests/test_sg_art_contract.gd` (10 tests); 65 px recipes/renders; 213/213 gate | Met |
| NFR-2 | Visible controls use custom Theme and initial px assets (no stock/greybox); 32×32 tile visuals; central palette; px renders critiqued | Theme all-`StyleBoxTexture` check; art test palette/slot checks; px critique/histogram/inspect notes; distinct-hash checks | Met |
| NFR-3 | ≥44×44 logical hit areas for discrete controls with spacing; state cues colour+icon/shape/text; WCAG AA text contrast; ≥3:1 essential boundaries/focus; no rapid flashing (<3 Hz) or screen shake; gentle feedback | Theme 44 px content+font/icon assertions; contrast assertions (INK/BARK ≥4.5:1, LEAF_DEEP focus ≥3:1); px frame durations ≥120 ms; blocked puff gentle design; Phase 3 to apply scene minimum sizes | Met (art/theme layer) |
| AC-6 | Theme contract tests confirm custom styles/states for every used Control and no default chrome; px recipes/rendered PNGs exist for all required pieces sharing central palette; recorded px critique confirms readable silhouettes, storybook coherence, no greybox | `tests/test_sg_theme_contract.gd`, `tests/test_sg_art_contract.gd`, px critique/validation section above | Met |
| P2.T1 | Gameplay recipes/renders for all eight tiles + state variants, fixtures, flowers, effects; validated/critiqued/iterated | 20 SG recipes/30 PNGs; sheet inventory; px findings/fixes | Done |
| P2.T2 | UI recipes/renders + complete custom Theme + contract tests | 45 UI recipes/45 PNGs; Theme inventory; 17 contract tests | Done |
| P2.T3 | Phase 2 gate command passes and evidence recorded | Exact gate exit 0; this file | Done |

## Evidence Paths

- Art recipes: `art/recipes/sg/*.px.json` (20), `art/recipes/ui/*.px.json` (45)
- Renders/sheets/imports: `assets/art/sg/*.png`, `*.sheet.png`, `*.sheet.json`, `*.sheet.meta.json`, `*.meta.json`, `*.png.import`; `assets/art/ui/*.png`, `*.png.import`
- Theme: `common/ui/storybook_theme.tres` (source `.tres` committed)
- Contract tests: `tests/test_sg_art_contract.gd`, `tests/test_sg_theme_contract.gd` (with `.uid` sidecars)
- This evidence: `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-2.md`
- Gate run artifact: `.gd-tools/artifacts/f3984b4f37cc495b9a8757850218d18c/artifacts.json`
- Prior baseline: `conductor/tracks/20261221-signal-garden-board-ui/verification/phase-1.md`

## Deviations

- **Sheet metadata naming:** px `px_render --export` writes `<stem>.sheet.meta.json` (plus `.meta.json`, `.sheet.png`). To satisfy the brief’s `<stem>.sheet.json` pair contract while retaining px’s native metadata, both `<stem>.sheet.json` (byte-identical copy) and `<stem>.sheet.meta.json` are committed for all 10 framed SG recipes; tests verify both and the sheet geometry.
- **No `warm_garden_palette.gd` change:** existing 20-color constants already matched the palette recipe; left untouched.
- **No commit split between test files:** both contract tests were committed with P2.T2 (`6feb017`) since `test_sg_art_contract.gd` covers gameplay + UI art together.
- Scratch generator `.conductor/evidence/gen_storybook_theme.gd` was used once to build the Theme and then removed so `gd-tools check` does not lint an evidence scratch `.gd`; the committed `common/ui/storybook_theme.tres` is the source of truth.

## Notes

- The Phase 2 gate ran exactly as specified: `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` (exit 0).
- **Phase 3 binding hints:** framed SG sheets have `generic.sheet` entries at x = index×32, y = 0 with per-frame `id`/`duration`; use `AtlasTexture`/`AtlasTexture.region = Rect2(index*32, 0, 32, 32)` against `<stem>.sheet.png` (frame 0 is the base PNG). Tabs/trays/slots/buttons use the named theme variations listed above; apply `custom_minimum_size` ≥ (44, 44) for discrete controls and use `IconButton` with the 13 committed 24×24 icons. No product/design decisions were required; no blockers.

## Primary verification

- **Verified by:** primary orchestrator on 2026-12-21.
- **Head inspected:** `e94a22302864d9eec3fb67fde1bbf509a157c251` (`e27e4ed`, `6feb017`, `e94a223`) on `feat/20261221-signal-garden-board-ui`; clean working tree before evidence update.
- **Guard result:** only within-Touches files plus the two accepted Godot-generated `.uid` sidecars (`tests/test_sg_art_contract.gd.uid`, `tests/test_sg_theme_contract.gd.uid`) changed; no conductor-state or secret violations; evidence exists; reported commits squashable.
- **Independent gate rerun:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
  - `gd-tools check --skip-test`: exit 0, format/lint passed.
  - `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered`: exit 0, 213/213 tests passed in 1.90s, 96.2% line coverage / 90.5% branch coverage.
  - `godot --headless --path . --import`: exit 0, clean import with no errors.
- **Asset/contract confirmation:** 20 gameplay recipes (10 static PNGs + 10 framed sheets with sheet JSON/meta) and 45 UI recipes/PNGs present; all 65 recipes use the exact warm-garden-morning 20-color palette; theme contract validates all required types, variations, state styleboxes/textures, 9-slice margins, font, and hit-area/contrast constraints; existing boot theme font assertions continue to pass.
- **Accepted deviations:** px writes `<stem>.sheet.meta.json` natively; byte-identical `<stem>.sheet.json` copies are committed and verified. `P2.T1` and `P2.T2` report split matches commits; `warm_garden_palette.gd` left unchanged. `.uid` sidecars for new contract test scripts accepted as Godot-generated.
- **Result:** Phase 2 independently verified. Phase 3 may bind the committed art/theme inventory above.
