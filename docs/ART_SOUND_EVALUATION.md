# Pocket Workshop (Signal Garden v0.1.0) — Art, UI & Sound Evaluation and Recipe Proposal

> **Document status:** Evaluation & design recipe proposal only. No art recipes, PNGs, audio files, Godot scenes, theme resources, tests, or scripts were modified during this audit.
>
> **Audited baseline:** Clean `main` (`v0.1.0`, Godot 4.8, 640×360 nearest-neighbor viewport). All 73 `px` recipes under `art/recipes/**`, all 83 rendered PNGs/sheets under `assets/art/**`, all 9 audio assets under `assets/audio/**`, `tools/audio/synth_audio.py`, `common/ui/**`, `games/signal_garden/ui/**`, `autoload/audio_director.gd`, and the current 640×360 MVP captures under `.conductor/media/20261222-signal-garden-mvp-release/` were inspected directly.

---

## 1. Executive Summary

| Discipline | Current Grade | Verdict |
|---|---|---|
| **Pixel Art** | **C+ (68/100)** | Disciplined 20-color palette and clean binary alpha, with solid foundational silhouettes on a few sprites (`sg_tile_delay`, `sg_pulse_water`, `sg_flower_bloomed`). Held back by unreadable low-contrast Light/flower assets on cream, severe pixel noise (`sg_tile_filter`), broken `sg_tile_gate` active geometry/port shift, harsh octagonal UI borders, inconsistent icons, and non-integer downscaling on 7×7 boards. |
| **UI / UX** | **C (64/100)** | Functionally complete, localized, and keyboard-accessible, with good calm copy tone. Visibly undermined by a Pixelify Sans `"fl"` ligature bug (`"flowers"` → `"Aowers"`), a 7×7 board that downscales 32×32 tiles to 28×28, broken 9-slice stretch seams (`ui_btn_grow_*`, `ui_seed_note`, `ui_frame_error`), overlapping text (`"Borderless"` colliding with its toggle), raw Godot chrome (`VScrollBar`, flat `draw_rect` sliders/toggles), dead empty space, and a leaked debug string (`"No load issues to review."`) in Postcards. |
| **Sound** | **C- (60/100)** | Technically clean 48 kHz mono WAV/OGG pipeline with deterministic seeding and zero clipping. Musically and sonically too basic ("dry sine-wave test tones"), with an inverted loudness hierarchy (`invalid` is the single loudest cue at −13.07 LUFS; `pulse_hum` drones louder than most SFX), near-inaudible sub-300 Hz cues on phone speakers, a measurable Vorbis loop-seam click in `garden_ambience.ogg`, and simultaneous `ui_click` double-triggering on gameplay buttons. |

### Top 5 Highest-Leverage Improvements — Pixel Art
1. **Fix tile/board figure-ground separation and Light contrast (P0):** Give `sg_source_light`, `sg_bloom_glow`, and `sg_pulse_light` warm `BARK`/`GOLD_DEEP` sel-out framing (currently `GOLD` on `CREAM` is **1.39:1** and `GOLD_LIGHT` on `CREAM` is **1.02:1**), and shift tile housings onto warm wood/stone frames (`CREAM_SHADOW`/`SOIL`) so tiles pop cleanly off the `CREAM` garden bed.
2. **Repair broken/noisy gameplay sprites (`sg_tile_gate`, `sg_tile_filter`, `sg_tile_valve`, `sg_flower_bloom_flourish`) (P0):** Align `sg_tile_gate` active frame's East control port (`y=9..12` → `y=12..19`) and keep coherent gate architecture; strip the 352 isolated checkerboard pixels from `sg_tile_filter`; unify `sg_tile_valve` open/closed identity; revise `sg_flower_bloom_flourish` so the existing bud opens smoothly instead of popping back to a tiny soil mound.
3. **Replace harsh octagonal UI borders and fix 9-slice stretch bands (P0):** Move UI frames/buttons from heavy 45° octagonal chamfers to gentle 4–5 px rounded storybook paper corners, and fix `ui_btn_grow_*` (`texture_margin_top=38` currently stretches diagonal bevel rows), `ui_seed_note`, `ui_frame_completion`, `ui_frame_error`, and `ui_tab_*` so ornaments live strictly inside unstretched corner regions.
4. **Standardize the 24×24 icon family and replace unreadable glyphs (P1):** Redesign `ui_icon_remove` (currently an illegible tilted rectangle with crumbs), simplify `ui_icon_grow` (14 colors crammed into 24×24), add consistent 1 px `BARK`/`INK` outlines + 2-tone shading to flat icons (`ui_icon_reset`, `ui_icon_undo`, `ui_icon_prev`, `ui_icon_next`), and retire stale `assets/art/boot/seed_sprout_motif.png`.
5. **Elevate Brand Wordmark, App Icon & Boot Splash (P1):** Replace `ui_wordmark_pocket_workshop` thin muddy `INK`+`GOLD_DEEP` stick lettering (and misleading `Pocket.Workshop` center dot) with chunky 3–4 px carved cream/gold serif-pixel lettering with `BARK` outline; replace the flat baby-blue (`WATER_LIGHT`) background slabs in `app_icon` and `boot_splash` with a cozy storybook garden vignette.

### Top 5 Highest-Leverage Improvements — UI / UX
1. **Make the Garden Board the full-height visual hero (`312×328`, ~51% of stage) and stop fractional pixel scaling (P0):** Today `BoardView` is tucked into a small `208×208` corner box (only **18.8%** of the 640×360 screen) that downscales 7×7 tiles from 32×32 to `28×28`, shredding 1 px outlines. Promoting the board to a full-height left hero garden (`312×328`) guarantees exact **1:1 `32×32`** pixels on 7×7 inside a lush storybook meadow border, unlocks **2:1 (`64×64`)** giant tactile tiles on 3×3 and 4×4 starter cards, and pairs cleanly with a compact `288×328` right workbench featuring a generous **2×4 tile tray** (`48×48` slots with `8 px` gaps). Also stop fractional scaling on `sg_locked_marker` (0.5×), pulses (0.8×), tab icons (14 px), constraint icons (20 px), hint pictograms (1.5×), and postcard sprites (0.72–1.11×).
2. **Disable broken Pixelify Sans `"fl"` ligatures & fix Garden Shed text collisions/alignment (P0):** Turn off `liga`/`clig` OpenType features on the bundled font so `"flowers"`, `"flat"`, and `"filter"` stop rendering as `"Aowers"`, `"Aat"`, and `"Aiter"`. Widen `SgShedToggle` state width (fixing `"Borderless"` overlapping the switch box) and unify slider label column width (`112 px`) so all three audio sliders align vertically.
3. **Eliminate all remaining generic Godot chrome & leaked debug UI (P0):** Style `VScrollBar` in `storybook_theme.tres` (removing the stock grey scrollbar in Postcards); hide `PostcardsErrorQueueRow` when empty (removing `"No load issues to review."` and reclaiming 52 px); replace flat `draw_rect` sliders, toggles, postcard rows, procedural board frame, and duplicate `ActiveTabMarker` `ColorRect` with cohesive storybook textures/styles; add a warm illustrated garden-desk backdrop behind the flat `#d8be92` playfield.
4. **Rebalance the 640×360 playfield layout & touch-target spacing (P1):** Eliminate the 0 px edge-to-edge touch crowding in `TrayRow` and `NavRow` (`4 px` minimum gap), wire the orphaned `SandboxPanel` (`ui_sandbox_frame.png`), `ui_icon_undo.png`, and `ui_icon_reset.png`, reclaim the large empty void below `Grow`/`Undo`, and replace random hash-piled `SgPostcardIllustration` layouts with clean, structured storybook vignette templates.
5. **Fix keyboard/focus ergonomics & compliance gaps (P1):** Allow `KEY_UP`/`KEY_DOWN` on `SgShedSlider` to navigate rows instead of trapping vertical focus; enable `Space`/`Ctrl+Z` shortcuts in Sandbox mode; add the full keyboard-shortcuts legend (`Space`, `Ctrl+Z`, `H`, `Esc`, `F11`/`Alt+Enter`) to Garden Shed as required by `conductor/product-guidelines.md`; style destructive `Reset progress` confirmation in warm terracotta rather than happy primary gold.

### Top 5 Highest-Leverage Improvements — Sound
1. **Rebalance the loudness hierarchy & tame `invalid` and `pulse_hum` (P0):** Drop `invalid` from −13.07 LUFS (currently the loudest cue in the game!) to ~−22 LUFS soft muted wood/puff; drop `pulse_hum` from −14.02 dBFS RMS to ~−28 dBFS RMS so it supports rather than drowns `place`, `bloom`, and `garden_ambience`.
2. **Fix the audible Vorbis loop-seam discontinuity in `garden_ambience.ogg` and start/stop clicks in `pulse_hum.wav` (P0):** Start all periodic partials at exact zero phase (`sin(0) = 0`) and apply cyclic overlap-add pre/post padding around Vorbis encoding (currently `garden_ambience.ogg` has a `7.82×` RMS sample jump, `11.7×` 2nd-derivative spike, and `+6.0 dB` >4 kHz click burst at the 16 s seam).
3. **Move tactile SFX into the 300 Hz–3.5 kHz mobile-audible band (P0):** Currently `place` (99.9% <300 Hz), `invalid` (100% <300 Hz), and `pulse_hum` (97.8% <300 Hz) vanish on Android phone speakers. Add warm woody/terracotta modal resonances (400–1,800 Hz) and crisp, soft-filtered tactile transients (1.5–3.5 kHz).
4. **Upgrade synthesis from raw sine oscillators to organic acoustic-storybook textures (P1):** Replace dry 3-harmonic additive sines with modal marimba/kalimba resonators, gentle mallet/pluck transients, filtered water-droplet pitch-chirps, soft wooden latch mechanics, subtle chorus/early-reflection tail, and gentle `tanh` warmth—giving `bloom` and `card_complete` distinct musical personalities.
5. **Prevent `ui_click` double-triggering and add gentle gain-stage polish (P1):** Suppress generic `ui_click` on gameplay action buttons that already fire dedicated cues (`Rotate`, `Valve`, `Filter`, `Grow`, `invalid`) and add a 30 Hz DC-blocker (eliminating the `+4.41e-03` DC offset in `valve_toggle.wav`).

---

## 2. Full Asset & Screen Coverage Table

Every pixel-art recipe (73 `.px.json` files / 83 PNGs), every UI screen/overlay, and every audio asset (9 files + generator) was audited.

### 2.1 Pixel Art Assets (73 Recipes / 83 PNGs)

| Asset Group | Paths / Count | Native Size | Verdict | Severity | Key Finding |
|---|---|---|---|---|---|
| **Central Palette** | `art/recipes/warm_garden_morning.px.json` → `assets/art/palette/warm_garden_morning.png` (1) | 20×8 (20 colors) | Solid base, light-value gap | **P1** | Good warm storybook core; `GOLD`/`GOLD_LIGHT`/`SPROUT_GLOW` have 1.02–1.39:1 contrast on `CREAM` without dark sel-out; `WATER_LIGHT` overused in splash. |
| **Boot Motif (Stale)** | `art/recipes/boot/seed_sprout_motif.px.json` → `assets/art/boot/seed_sprout_motif.png` (1) | 64×64 | Unreferenced relic | **P2** | Orphaned after `foundation_boot.tscn` retirement (only checked by `test_brand_presentation.gd`); geometric polygon leaves, banding on soil, 72 isolated px. |
| **Brand: App Icon & Boot Splash** | `art/recipes/brand/{app_icon,boot_splash}.px.json` → `assets/art/brand/*.png` (2) | 64×64, 256×144 | Flat/generic composition | **P1** | Dominated by flat baby-blue (`WATER_LIGHT` = 21k px), harsh dark oval shadow ring under sprout, thin horizon bar cutting behind bulb; `boot_splash` inherits weak wordmark. |
| **Brand: Wordmark** | `art/recipes/ui/ui_wordmark_pocket_workshop.px.json` → `assets/art/ui/ui_wordmark_pocket_workshop.png` (1) | 208×32 | Legibility & polish issues | **P1** | Thin 2 px `INK` letters + `GOLD_DEEP` offset shadow look muddy; inconsistent glyph heights (`p`, `W`, `k`); yellow diamond reads as `"Pocket.Workshop"`. |
| **SG Passive Tiles** | `sg_tile_{straight,elbow,splitter,bridge,delay}.px.json` (5) | 32×32 | Mixed; plate blends into board | **P1** | All sit on `CREAM` plates matching `CREAM` board cells. `straight` has distracting center brass diamond + 33 iso px; `elbow` has 27 stray speck px; `bridge` has 3 awkward top nubs & reads close to closed valve; `delay` hourglass silhouette is strong but cluttered by side ticks. |
| **SG Stateful Tiles (Sheets)** | `sg_tile_{valve,filter,gate}.px.json` + `.sheet.png` (3 recipes, 6 frames) | 64×32 (2× 32×32) | Broken gate & noisy filter | **P0** | **`gate[1:active]`** morphs into unrelated pale-green glyph and shifts East port from `y=13..18` to `y=9..12`. **`filter`** has **352 isolated pixels** of noisy diagonal checkerboard dithering. **`valve`** open (green wheel) vs closed (terracotta disc) lack shared mechanical continuity. |
| **SG Sources** | `sg_source_{water,light}.px.json` (2) | 32×32 | Severe contrast/style mismatch | **P0** | **`sg_source_light`** has **zero dark outline** (1.39:1 `GOLD` on `CREAM`, fails WCAG 3:1); `sg_source_water` uses heavy 2 px `INK` halo + pedestal. Totally inconsistent visual weight and scale. |
| **SG Flowers & Overlays** | `sg_flower_{base,bloomed,required,accumulated,bloom_flourish}.px.json` (5 recipes, 13 frames) | 32×32 to 160×32 | Pale base, tiny pips, pop-in flourish | **P0** | `flower_base` is pale cream-on-cream with 48 iso px; `flower_accumulated` 7×7 corner pips are illegible at 1× (3×3 interior); `flower_bloom_flourish` pops from full bud back to a tiny soil seed (`frame 0`), has flat 160 ms pacing, and contains stray green pixels (`G`/`l`). `flower_bloomed` is charming overall (over-bright white glare patch). |
| **SG Pulses & VFX** | `sg_pulse_{water,light}`, `sg_bloom_glow`, `sg_blocked_puff` (4 recipes, 16 frames) | 128×32 (4× 32×32) | Good silhouettes, weak contrast on cream | **P1** | `pulse_water` and `pulse_light` have clear droplet vs sun shapes, but `pulse_light` rays (60 iso px), `bloom_glow` (0 dark outline), and `blocked_puff` (`CREAM_LIGHT` on `CREAM`) wash out on the board; in-engine 0.8× pulse draw breaks pixel alignment. |
| **SG Board Markers** | `sg_locked_marker`, `sg_blocked_cell` (2) | 32×32 | Style mismatch & pillow shading | **P1** | `locked_marker` is brown soil/bark (clashes with brass `ui_icon_lock`) and gets downscaled 50% in-game; `blocked_cell` rock has pillow shading and 31 stray crack pixels. |
| **UI Panels & Frames (9-slice)** | `ui_panel_storybook`, `ui_tray_frame`, `ui_seed_note`, `ui_frame_completion`, `ui_frame_error`, `ui_card_header`, `ui_sandbox_frame` (7) | 48×48 to 64×64 | Severe 9-slice seam artifacts | **P0** | Only `panel_storybook` and `tray_frame` pass stretch-zone uniformity. `seed_note` smears tape & leaf across top/sides; `frame_completion`, `frame_error`, `sandbox_frame`, and `card_header` smear ornaments/dashes into streaks. `ui_sandbox_frame` is **unused** in scenes. All use heavy 45° octagonal chamfers instead of cozy rounded corners. |
| **UI Grow Button (5 states)** | `ui_btn_grow_{normal,hover,pressed,focus,disabled}.px.json` (5) | 64×48 | Broken vertical 9-slice | **P0** | `texture_margin_top=38, bottom=8` leaves a 2 px stretch band inside the bottom diagonal bevel, causing visible stair-step warping whenever height >48 px; baked 14-color medallion is busy. |
| **UI Primary & Secondary Buttons** | `ui_btn_{primary,secondary}_{normal,hover,pressed,focus,disabled}.px.json` (10) | 48×48 | Edge-variance & harsh octagons | **P1** | All non-pressed states have 19–22 px right-edge variation inside the 9-slice stretch zone; octagonal bevels + dark drop shadows look chunky/dated. |
| **UI Tabs & Slots (10 states)** | `ui_tab_{active,inactive,hover,focus,disabled}`, `ui_slot_{normal,hover,selected,focus,disabled}` (10) | 48×44, 48×48 | 9-slice & state-marker clutter | **P1** | `ui_tab_active` stretches its baked bottom gold bar into a distorted stripe while `SgPlayScene` draws a *second* raw `ColorRect` bar over it; `slot_hover`/`focus`/`selected` have non-uniform center pixels that stretch unevenly. |
| **UI Icons (15 icons)** | `ui_icon_{cards,garden_shed,grow,hint,light,lock,next,postcards,prev,remove,reset,rotate,sandbox,undo,water}.px.json` (15) | 24×24 | Uneven craft & 1 unreadable icon | **P1** | `ui_icon_remove` is unrecognizable; `ui_icon_grow` is over-detailed (35 iso px); `reset`/`undo`/`prev`/`next` are flat 1-tone terracotta; `ui_icon_undo` is **unused** in UI; outline weights vary wildly (1 px vs 2 px). |

### 2.2 UI Screens & Overlays (640×360 MVP Captures + GDScript/Theme)

| Screen / Flow | Source & Captures Audited | Verdict | Severity | Key Finding |
|---|---|---|---|---|
| **Cards Main Screen** | `play_scene*.gd`, `board_view*.gd`, `01_cards_main.png`, `playback_mid_tick.png` | Functional but cramped & downscaled | **P0** | 7×7 board downscales 32×32 tiles to 28×28; Pixelify Sans `"fl"` renders as `"A"`; 0 px touch gap in Tray & Nav; `Undo`/`Reset` lack icons; `Grow` 9-slice warps; barren `#d8be92` backdrop & dead bottom-right void. |
| **Sandbox Screen** | `play_scene_refresh.gd`, `02_sandbox.png`, `04_sandbox_grow.png` | Inconsistent chrome & dead shortcuts | **P1** | Never applies `SandboxPanel` (`ui_sandbox_frame.png`); prev/next arrows jump from NavRow into HeaderPanel; `"Clear"` text touches button borders; `Space`/`Ctrl+Z` shortcuts disabled in Sandbox. |
| **Completion Banner** | `play_scene_builder.gd`, `completion_banner.png` | Decent flow, 9-slice streaks | **P1** | `ui_frame_completion` smears tiny dots into streaks; `"flower"` → `"Aower"`; compact stacked Postcards + Next Card buttons sit tight against right edge. |
| **Seed Note Hint Overlay** | `play_scene_builder.gd`, `06_seed_overlay_focus.png` | Broken 9-slice & bloated modal | **P0** | `ui_seed_note` smears top tape, top-right leaf, and bottom-right corner fold; 1.5× non-integer scaled tile pictogram; `"flat"` → `"Aat"`; excessive empty space inside 352×248 modal. |
| **Garden Shed Settings** | `garden_shed_{page,slider,toggle}.gd`, `03_garden_shed.png` | Text overlap & raw chrome | **P0** | `"Borderless"` overlaps the toggle switch box; `Sound effects` slider misaligned ~30 px right; sliders/toggles are flat programmer `draw_rect` boxes; missing required keyboard-shortcuts list; Up/Down trapped on sliders. |
| **Reset Progress Confirm** | `garden_shed_page.gd`, `04_garden_shed_reset_confirm.png` | Confusing destructive CTA color | **P1** | Destructive `"Reset progress"` uses happy primary gold (`PrimaryButton`); dim overlay shows slight board corner bleed at outer edge. |
| **Postcards Scrapbook** | `postcards_page*.gd`, `postcard_illustration.gd`, `05_postcards.png` | Stock scrollbar & debug text leak | **P0** | Permanent `"No load issues to review."` wastes 52 px; stock grey Godot `VScrollBar` violates No Generic Chrome rule; flat wireframe rows + anti-aliased `draw_arc`; random overlapping postcard sticker-piles. |
| **Error Queue Overlay** | `play_scene_builder.gd`, `07_error_queue_first.png`, `08_error_queue_second.png` | Clipped detail & smeared frame | **P1** | Error message detail truncates mid-word (`"Yo..."`); raw filename exposed prominently; `ui_frame_error` smears red dashes along all 4 borders; awkward vertical void above buttons. |
| **Boot / Start Flow** | `project.godot`, `boot_splash.png`, `app_icon.png` | Fast, direct launch; weak splash | **P2** | Direct launch to Card 1 works well (`use_filter=false` respected); splash art itself needs storybook upgrade. |

### 2.3 Audio Assets (9 Assets + Generator)

| Asset | Path | Format / Length | Verdict | Severity | Key Finding |
|---|---|---|---|---|---|
| **place** | `assets/audio/sfx/place.wav` | 48 kHz 16-bit mono, 0.160 s | Too sub-heavy / phone-inaudible | **P0** | 99.9% energy <300 Hz (`Roll95 = 125 Hz`); wooden grain layer is −24 dB below sine thump and vanishes on mobile speakers. |
| **rotate** | `assets/audio/sfx/rotate.wav` | 48 kHz 16-bit mono, 0.180 s | Usable, slightly synthetic | **P2** | Best frequency balance of the kit (centroid 1,464 Hz), though rising pure-sine blip + raw bandpass hiss feels slightly generic/electronic. |
| **invalid** | `assets/audio/sfx/invalid.wav` | 48 kHz 16-bit mono, 0.300 s | Loudest cue & narrowband beep | **P0** | **−13.07 LUFS** (louder than `card_complete`!); 100% energy in 100–300 Hz (`BW = 8.8 Hz`) reads as an electronic horn/boop rather than a soft garden nudge. |
| **valve_toggle** | `assets/audio/sfx/valve_toggle.wav` | 48 kHz 16-bit mono, 0.200 s | Thumpy + DC offset | **P1** | Measurable DC offset (`+4.41e-03`); 89.1% energy in 100–300 Hz; lacks crisp mechanical wood/brass latch body. |
| **pulse_hum** | `assets/audio/sfx/pulse_hum.wav` | 48 kHz 16-bit mono, 1.000 s loop | Too loud, droney, click-prone start | **P0** | Continuous **−14.02 dBFS RMS** 110 Hz sine drone (`97.8%` in 100–300 Hz) swamps SFX & ambient; non-zero start (`+0.067`) clicks on hard start/stop. |
| **bloom** | `assets/audio/sfx/bloom.wav` | 48 kHz 16-bit mono, 0.600 s | Pleasant notes, flat dry timbre | **P1** | Dry 3-harmonic sine arpeggio (C5–E5–G5), 94.6% cramped in 300–1,000 Hz; zero sparkle/air (>2 kHz) or organic mallet attack. |
| **card_complete** | `assets/audio/sfx/card_complete.wav` | 48 kHz 16-bit mono, 1.600 s | Too close to `bloom`, dry & flat | **P1** | Same dry sine patch & C-major arpeggio as `bloom` (just adds G4); feels like an extension of `bloom` instead of a warm postcard-stamp celebration. |
| **ui_click** | `assets/audio/sfx/ui_click.wav` | 48 kHz 16-bit mono, 0.075 s | Beepy sine blip + double-fires | **P1** | 99.1% energy in 300–1k Hz (pure 680 Hz descending sine; click noise is −27 dB down); double-triggers simultaneously with gameplay SFX on button presses. |
| **garden_ambience** | `assets/audio/ambient/garden_ambience.ogg` | 48 kHz mono Vorbis, 16.000 s loop | **Audible loop-seam click** + muddy | **P0** | Vorbis encode of non-zero boundary (`+0.192` → `+0.209`) creates `7.82×` RMS step jump, `11.7×` 2nd-derivative spike, and `+6.0 dB` >4 kHz seam click; 83.1% energy crowded in 100–300 Hz. |
| **Generator & Runtime** | `tools/audio/synth_audio.py`, `autoload/audio_director.gd` | Python/SciPy/ffmpeg + GDScript | Clean architecture, basic DSP | **P1** | Deterministic, reproducible, zero runtime deps; needs modal resonators, saturation, DC blocking, loudness targeting, and Vorbis-safe cyclic loop encoding. |

---

## 3. Pixel-Art Evaluation

### 3.1 Palette & Value/Hue Strategy (`warm_garden_morning.px.json`)

The 20-color Warm Garden Morning palette has a genuinely pleasant storybook hue foundation (warm sepia ink/bark/soil, cream paper, terracotta petals, moss/leaf greens, sky-blue water, amber gold), and **zero off-palette or non-binary-alpha pixels** exist anywhere in the repo. However, quantitative WCAG luminance analysis exposes a structural contrast weakness on the light cream board (`CREAM #f0dfbb`, relative luminance `0.749`):

| Pairing on `CREAM` (`main.5`) | Contrast Ratio | WCAG 3:1 Non-Text? | Where It Hurts Today |
|---|---|---|---|
| `GOLD_LIGHT` (`main.19`, `#ffe08a`) | **1.02 : 1** | FAIL | `sg_source_light`, `sg_bloom_glow`, `sg_flower_accumulated` ("both" center sparkle), `sg_tile_gate[1]` |
| `CREAM_LIGHT` (`main.4`, `#f9efd7`) | **1.15 : 1** | FAIL | `sg_flower_base`, `sg_blocked_puff`, inner tile plates |
| `SPROUT_GLOW` (`main.13`, `#b9d97e`) | **1.20 : 1** | FAIL | `sg_tile_gate[1:active]` center ring, `sg_tile_valve[0:open]` |
| `GOLD` (`main.18`, `#f2b544`) | **1.39 : 1** | FAIL | `sg_source_light` body & rays (no dark outline!) |
| `LEAF_LIGHT` (`main.12`, `#7cb45c`) | **1.87 : 1** | FAIL | Board placement-hint dots, un-outlined leaf tips |
| `WATER` (`main.15`, `#4fa3d9`) | **2.11 : 1** | FAIL (alone) | Needs `WATER_DEEP` (4.17:1) or `BARK`/`INK` outline |
| `GOLD_DEEP` (`main.17`, `#c07f2c`) | **2.53 : 1** | FAIL (alone) | Insufficient as sole outline for Light sprites on Cream |
| `LEAF` (`main.11`, `#4b8a4e`) | **3.17 : 1** | PASS | Conduit walls, foliage body |
| `WATER_DEEP` (`main.14`, `#2c6e9e`) | **4.17 : 1** | PASS | Water shading & internal sel-out |
| `BARK` (`main.1`, `#4a3324`) | **8.93 : 1** | PASS | Ideal warm storybook outline & sel-out anchor |
| `INK` (`main.0`, `#2b2119`) | **11.97 : 1** | PASS | Primary exterior silhouette outline |

**Hue-shift critique:** The **Leaf ramp** (`10→13`) hue-shifts nicely from cool blue-green (`139°`) to warm yellow-green (`81°`), and **Gold** (`17→19`) shifts warmly (`33.6°→44.1°`). The **Soil/Bark ramp** (`0→3`) is nearly monochromatic (`24°–27°` hue) without a cool shadow shift, and **Water** (`14→16`) shifts only slightly (`205°→198°`). Most importantly, the palette lacks a **mid-dark parchment/sage board tone** and a **deep rose/terracotta shadow** (`#7a3122` range) for richer petals and warm outlines—though major improvements are achievable *even within the existing 20 slots* by using `BARK` (`main.1`) and `SOIL_DARK` (`main.2`) properly for sel-out.

### 3.2 Outlines, Sel-Out, Pixel Clusters, Noise & Banding

- **Severe noise / dithering artifacts:**
  - `assets/art/sg/sg_tile_filter.sheet.png` contains **352 isolated pixels** across two 32×32 frames (`160` in water, `192` in light). Every diagonal edge of its diamond alternates 1-pixel `K/W/c/C` bands, producing shimmering visual static rather than a crisp lens housing.
  - `assets/art/sg/sg_flower_base.png` has **48 isolated pixels** inside the bud; `assets/art/sg/sg_pulse_light.sheet.png` has **60 isolated pixels** along thin 1 px diagonal ray tips; `assets/art/sg/sg_tile_straight.png` (33 iso px) and `sg_tile_elbow.png` (27 iso px) scatter stray 1 px green/beige flecks across empty plate corners that read as dust artifacts at 1×.
  - `assets/art/sg/sg_flower_bloom_flourish.sheet.png` (frames 3 & 4) has **two accidental stray pixels**: a single `SPROUT_GLOW` (`G`) pixel floating on the upper-right petal edge (row 3, col 21) and a stray `LEAF_LIGHT` (`l`) pixel on the bottom-left outline (row 20, col 6).
- **Inconsistent outline weights:**
  - UI panels and buttons use heavy **2 px solid `INK`** borders (`KK`) paired with thick 4–5 px dark `BARK` drop shadows, whereas gameplay tiles use **1 px `INK`**, `sg_source_water` uses a chunky 2 px halo, and `sg_source_light` / `sg_bloom_glow` use **0 px** dark outlines.
  - Within the 24×24 icons, `ui_icon_water` has a heavy 2 px `INK` outline while `ui_icon_light` has fragile 1 px disconnected diagonal rays and `ui_icon_next`/`prev` have abrupt 3 px `INK` caps on their tails.
- **Pillow shading & banding:**
  - `assets/art/sg/sg_blocked_cell.png` wraps a concentric shadow ring around the boulder with tiny 2×2 moss squares stuck onto the surface instead of top-left directional planes.
  - `assets/art/boot/seed_sprout_motif.png` exhibits horizontal banding on the soil ellipse and stair-stepped polygon jaggies on both leaves.

### 3.3 Signal Garden Tiles, Sources, Flowers & Visual Grammar

- **Tile plates blend into the garden bed:** Every placeable tile (`sg_tile_*`) sits on an octagonal `CREAM` (`main.5`) plate over `CREAM`/`CREAM_LIGHT` board cells. Because the plate fill matches the background fill, tiles rely entirely on a thin 1 px black wireframe to separate from empty soil—reducing spatial figure-ground clarity and making dense boards (like Card 20 in `01_cards_main.png`) look noisy and flat.
- **Port alignment & `sg_tile_gate` P0 regression:**
  - Seven of the eight tiles consistently place their 8 px conduits at `12..19` on active edges (`N`/`E`/`S`/`W`).
  - **`sg_tile_gate.sheet.png` breaks this contract:** Frame 0 (`idle`) places the East control latch at `y=13..18` (6 px), while Frame 1 (`active`) **moves the East feature up to `y=9..12` (4 px)**—a floating yellow vertical key/torch that doesn't align with an incoming East conduit at `y=12..19`! Worse, Frame 1 erases the wooden gate entirely and replaces it with an unreadable pale-green disc (`SPROUT_GLOW` on `CREAM`, 1.20:1) with a yellow chevron inside.
- **State continuity failures:**
  - `sg_tile_valve.sheet.png`: Frame 0 (`open`) is a pale green/gold wagon wheel; Frame 1 (`closed`) is a solid terracotta circle with a brown belt. They read as two unrelated tiles rather than one valve opening and closing.
  - `sg_tile_bridge.png` vs `sg_tile_valve[1:closed]`: Both feature large horizontal terracotta blocks across the center; at 28 px (current 7×7 size) they compete silhouettes.
  - `sg_tile_straight.png`: The large central brass diamond with green sparkles makes the simplest passive conduit look like an active special component (it visually outshouts `elbow` and `splitter`).
- **Source asymmetry (`sg_source_water` vs `sg_source_light`):**
  - `sg_source_water.png` (544 opaque px) is a dark-outlined stone/ceramic basin with a blue droplet sphere and dark pedestal.
  - `sg_source_light.png` (314 opaque px) is an un-outlined yellow sun disc floating above a thin detached 10 px brown line at `y=29`. On the `CREAM` board, `sg_source_light` nearly disappears in grayscale and low-contrast displays.
- **Flowers & bloom animation:**
  - `sg_flower_base.png` uses `CREAM_LIGHT`/`CREAM` petals on a `CREAM` board—reading as a pale garlic/onion silhouette rather than a charming closed bud waiting to wake up.
  - `sg_flower_accumulated.sheet.png` draws 7×7 corner badges at `(0,0)` and `(25,0)`. Inside the 1 px black ring and 1 px green border, only a **3×3 pixel interior** remains for the droplet or sun—making shape distinction impossible at native 1× size (`01_cards_main.png`).
  - `sg_flower_bloom_flourish.sheet.png`: When a flower blooms, `board_view_painter.gd` swaps the full-height `sg_flower_base` directly to `flourish[0]`—a tiny 6 px soil-and-seed mound—then grows it up over 5 flat `160 ms` frames (`soil → sprout → bud → bloom → sparkle`). Visually, the existing flower *vanishes into the ground* before regrowing, and equal 160 ms steps lack anticipation or settle.
  - `sg_flower_bloomed.png`: Strong warm silhouette and instant reward readability, but the large `6×4` solid `CREAM_LIGHT` specular block on the upper-left petal looks slightly harsh/flat.
- **Markers:** `sg_locked_marker.png` is a 32×32 dark-brown padlock that clashes with the brass `ui_icon_lock.png`, and `board_view_painter.gd:204` downscales it 50% (`16×16` or `14×14` on 7×7), destroying its pixel crispness.

### 3.4 UI Art Pieces & 9-Slice Seam Quality

Automated stretch-zone inspection against `common/ui/storybook_theme.tres` margins (verified visually in `sheet_ui_9slice_stretched.png` and `01..08` captures) found **9-slice seam defects in 26 of 32 textured UI controls**:

| Texture | Size & Theme Margins `(L,T,R,B)` | Measured Stretch Defect | Visible Result at 640×360 |
|---|---|---|---|
| `ui_btn_grow_*.png` | `64×48`, `(35,38,13,8)` | Vertical stretch band is `y=38..39` inside the diagonal chamfer (`mt+mb=46`) | Jagged bottom-edge stair-step warp whenever button height >48 px (`01_cards_main.png`, `completion_banner.png`). |
| `ui_seed_note.png` | `64×48`, `(16,14,16,14)` | Top tape (53 px var), left pin/leaf (79 px var), right fold (8 px var) sit inside stretch bands | Tape stretches into a long gold bar, leaf smears into a green horizontal line, bottom-right fold becomes a black spike (`06_seed_overlay_focus.png`). |
| `ui_frame_completion.png` | `64×64`, `(20,20,20,20)` | 27 px variation on all 4 edges (gold/green accent dots at `x/y=20..43`) | Dots smear into thin colored dashes along all 4 sides (`completion_banner.png`). |
| `ui_frame_error.png` | `64×64`, `(20,20,20,20)` | 3 px terracotta accent dots on all 4 edges inside stretch zone | Smeared red dashes along every border (`07_error_queue_first.png`). |
| `ui_sandbox_frame.png` | `64×64`, `(18,18,18,18)` | Dashed inner gold border (14 px var per edge) stretches non-uniformly | Unevenly elongated dashes (currently unused in scenes anyway). |
| `ui_tab_*.png` | `48×44`, `(14,14,14,12)` | Sprout/bar pixels extend into top/left/right stretch zones (up to 77 px var) | `ui_tab_active` stretches its bottom bar while a second `ColorRect` bar overlaps it (`01_cards_main.png`). |
| `ui_btn_{primary,secondary}_*.png` | `48×48`, `(14,14,14,14)` | Right corner leaf & shadow bleed 1–2 px into `x=33` (`right_edge_varies=22px`) | Subtle vertical smear on taller buttons; heavy 11 px octagonal chamfers feel rigid rather than storybook. |
| `ui_slot_{hover,focus,selected}.png` | `48×48`, `(12,12,12,12)` | Corner sparkles sit inside `x/y=12..35` (`center_colors=3..5`) | Sparkles deform if slot exceeds 48×48. |

Only `ui_panel_storybook.png` (after its margin was fixed to `17`), `ui_tray_frame.png`, `ui_slot_normal/disabled`, and `ui_btn_*_pressed` are 9-slice clean.

### 3.5 Icons, Brand, Wordmark & Stale Assets

- **Icons (`assets/art/ui/ui_icon_*.png`, 24×24):**
  - **Broken / Unreadable:** `ui_icon_remove.png` (tilted terracotta rectangle + 4 scattered pixels—reads like a falling brick or eraser crumbs, not "Remove tile").
  - **Over-detailed:** `ui_icon_grow.png` packs 14 colors and three micro-emblems (water drop + sprout + sun) inside a 14 px interior ring (35 iso px), turning muddy when reduced.
  - **Flat / Unshaded:** `ui_icon_reset.png` (3 colors), `ui_icon_undo.png` (3 colors, **unreferenced in UI**), `ui_icon_prev.png`, and `ui_icon_next.png` (4 colors) lack top-left specular highlights and warm shadow shifts, clashing with richer icons like `ui_icon_cards`, `ui_icon_garden_shed`, and `ui_icon_lock`.
  - **Cropped / Cramped:** `ui_icon_rotate.png` touches `y=0` and draws a tiny ambiguous `"1"` inside a box instead of a crisp garden tile turning 90°.
- **Brand & Wordmark:**
  - `ui_wordmark_pocket_workshop.png` (208×32) draws 2 px `INK` stems with a 1 px `GOLD_DEEP` offset shadow (`+1,+1`), creating muddy low-chroma outlines instead of inviting storybook wood/gold display lettering. The center diamond reads as a period (`Pocket.Workshop`), and lowercase `p`/`k`/`s` proportions look uneven.
  - `app_icon.png` (64×64) and `boot_splash.png` (256×144) rely heavily on flat `WATER_LIGHT` sky fills (making the game look like a generic blue-sky sprout app rather than a warm sunlit storybook workshop) and put an awkward `INK`-outlined dark-green oval shadow under the seed bulb.
  - **Stale asset:** `assets/art/boot/seed_sprout_motif.png` (`art/recipes/boot/seed_sprout_motif.px.json`) is unreferenced anywhere in production scenes or scripts since `foundation_boot.tscn` was retired.

---

## 4. Improved Pixel-Art Recipe (Storybook Garden Design Guide)

All guidance below preserves **binary alpha**, **nearest-neighbor 640×360 presentation**, **32×32 tiles / 24×24 icons**, and **strict central-palette discipline** (`art/recipes/warm_garden_morning.px.json`).

### 4.1 Palette Ramp Roles & Value/Hue Strategy

#### Baseline (20 Existing Slots — Zero Contract-Breaking Changes)
| Ramp | Slots | Role & Value/Hue Discipline |
|---|---|---|
| **Ink & Wood/Bark** | `0:INK` `#2b2119`, `1:BARK` `#4a3324`, `2:SOIL_DARK` `#6e4b33`, `3:SOIL` `#8b5e3c` | `0` = exterior silhouette & crisp dark contact shadow only; `1` = warm interior sel-out, UI panel outlines, soft text; `2–3` = wooden trays, tile bevel frames, garden soil, rock base. |
| **Storybook Paper** | `4:CREAM_LIGHT` `#f9efd7`, `5:CREAM` `#f0dfbb`, `6:CREAM_SHADOW` `#d8be92` | `4` = top-left paper catchlight & speculars (never raw white); `5` = primary panel/board surface; `6` = recessed tile backing, paper fold shadows, subtle board checker & warm muted surfaces. |
| **Terracotta & Bloom** | `7:TERRA_DEEP` `#b9583a`, `8:TERRA` `#d97850`, `9:TERRA_LIGHT` `#f09d72` | `7` = warm sel-out for petals & clay rims; `8` = bloomed petals, clay pots, bridge arch, destructive UI accents; `9` = sunlit clay highlight & warm blossom glow. |
| **Garden Foliage** | `10:LEAF_DEEP` `#2f5b3d`, `11:LEAF` `#4b8a4e`, `12:LEAF_LIGHT` `#7cb45c`, `13:SPROUT_GLOW` `#b9d97e` | Cool-to-warm hue shift (`139°→81°`). `10` = conduit outer wall & shaded leaf underside; `11` = primary pipe/leaf midtone; `12` = sunlit leaf edge & conduit highlight; `13` = fresh sprout tips & active-flow core (always backed by `10`/`11`, never raw on `CREAM`). |
| **Water Channel** | `14:WATER_DEEP` `#2c6e9e`, `15:WATER` `#4fa3d9`, `16:WATER_LIGHT` `#9bd6ef` | `14` = water sel-out & droplet core shadow (4.17:1 on `CREAM`); `15` = primary droplet body; `16` = wet specular & ripple crest (pair with `14` for readability). Never use `16` as a giant flat sky slab. |
| **Light Channel & Brass** | `17:GOLD_DEEP` `#c07f2c`, `18:GOLD` `#f2b544`, `19:GOLD_LIGHT` `#ffe08a` | `17` = brass shadow & warm metal bezel; `18` = primary sun/brass/Grow CTA fill; `19` = star core & brass catchlight. **Mandatory rule:** every `18`/`19` element over `CREAM` MUST carry a 1 px `BARK` (`1`) or `INK` (`0`) outer rim so non-text contrast clears 3:1. |

#### Optional Palette Additions (Flagged Optional — 20 → 24 Slots Max)
Per `conductor/product-guidelines.md`, the palette ceiling is **16–24 colors** (currently 20). If a future track updates `WarmGardenPalette.COLORS` and `test_sg_art_contract.gd` (which currently asserts `colors.size() == 20`), adding **4 carefully chosen slots** unlocks major storybook warmth and board separation:
- `20:TERRACOTTA_INK` `#7a3322` — deep warm clay/petal shadow & cozy sel-out for red-orange flowers/destructive buttons without dropping to near-black `INK`.
- `21:PARCHMENT_SAGE` `#c6c49a` — soft sunlit meadow/garden-bed tint so the 7×7 board reads as a living garden plot instead of identical paper to UI panels, letting `CREAM` flower buds pop effortlessly.
- `22:WOOD_DARK` `#3a261a` — richer warm walnut for the desktop/storybook table backdrop surrounding the 640×360 playfield (replacing flat `#d8be92` void).
- `23:WATER_INK` `#1d4669` — deep cobalt sel-out for Water fixtures and ripples without harsh black outlines.

*Every concrete recipe snippet in Section 4.8 strictly uses the existing 20 slots (`main.0..main.19`) so it can be applied immediately with zero palette-contract changes.*

### 4.2 Outline & Sel-Out Rules
1. **1 px exterior silhouette everywhere on 32×32 gameplay sprites and 24×24 icons:** Use `INK` (`main.0`) on bottom/right/outer silhouettes and `BARK` (`main.1`) on sunlit top-left corners (selective outlining / sel-out) so forms feel painted in warm storybook ink rather than trapped in harsh black wireframes.
2. **Never 0 px outlines on bright elements over `CREAM`:** Light sources, sun icons, bloom glows, and clouds must carry at least a `BARK` (`1`) or `SOIL_DARK` (`2`) 1 px outer or inner-ring anchor where they meet `CREAM`.
3. **1 px UI borders instead of 2 px black walls:** Use a 1 px `INK` outer border + 1 px inner `CREAM_LIGHT` top/left highlight and 1 px `CREAM_SHADOW`/`SOIL` bottom/right bevel (with a 2 px warm `BARK` drop shadow below). This immediately halves visual heaviness at 640×360.
4. **No orphaned 1 px pixels:** Every pixel in a 32×32 or 24×24 sprite must belong to a deliberate cluster of at least 2 connected pixels (except a single 1 px specular highlight inside a shaded gem/droplet).

### 4.3 Material Shading Formulas (Top-Left Key Light, ~315°)
- **Storybook Paper (panels, seed notes, postcards):** Top/left inner rim `4:CREAM_LIGHT` (1 px), body `5:CREAM`, bottom inner fold `6:CREAM_SHADOW` (1–2 px), outer border `1:BARK` (top/left) → `0:INK` (bottom/right), cast shadow `1:BARK` (2 px bottom, 1 px right).
- **Garden Wood / Tile Frames:** Top edge `3:SOIL`, face `2:SOIL_DARK`, bottom bevel `1:BARK`, horizontal 3–5 px grain clusters in `3:SOIL` (never 1 px noise), corner brass pins (`18:GOLD` 1–2 px) only inside unstretched corners.
- **Brass / Gold Hardware (Grow button, valves, filter bezels, lock):** Top-left catchlight `19:GOLD_LIGHT`, mid body `18:GOLD`, bottom-right reflection `17:GOLD_DEEP`, dark rim `1:BARK` / `0:INK`.
- **Glazed Terracotta (flower petals, bridge arch, pots):** Top-left rim `9:TERRA_LIGHT`, body `8:TERRA`, underside `7:TERRA_DEEP`, warm outline `1:BARK` → `0:INK`.
- **Botanical Conduits & Leaves:** 8 px conduit cross-section across `12..19`: `0:INK` (1 px outer wall), `10:LEAF_DEEP` (1 px shaded trough), `11:LEAF` (2 px core), `12:LEAF_LIGHT` (2 px sunlit trough), `10:LEAF_DEEP` (1 px), `0:INK` (1 px). Keeps conduits unmistakably botanical and uniform across all 8 tiles!
- **Water Crystal / Droplet:** `14:WATER_DEEP` shaded right/bottom crescent, `15:WATER` body, `16:WATER_LIGHT` upper-left glow, `4:CREAM_LIGHT` 1×2 wet specular dot, `0:INK`/`1:BARK` outline.

### 4.4 Silhouette, Readability & Tile Visual Grammar (32×32 Tiles, 24×24 Icons)
- **Figure-ground tile plate rule:** Give every placeable tile a subtle **recessed wooden-rimmed garden tile backing** (`6:CREAM_SHADOW` recessed interior with `3:SOIL` / `1:BARK` rounded outer frame and 2 px transparent outer margin except at active ports). This separates placed tiles instantly from empty `CREAM`/`CREAM_LIGHT` cells even in grayscale.
- **Locked Port Geometry Contract:** Every active conduit port on every tile MUST span exactly pixels **`12..19` (8 px wide)** touching edge `0` or `31`—including `sg_tile_gate`'s East control port in *both* idle and active frames!
- **Distinct 8-Tile Center Silhouettes (Grayscale-Safe):**
  1. **Straight:** Clean botanical stem/trough `N–S` with two tiny 2 px paired leaves mid-way—*remove the giant brass center diamond* so passive pipes stay visually quiet.
  2. **Elbow:** Smooth curved 90° botanical pipe `N–E` with a single small corner leaf; remove all stray corner speckles.
  3. **Splitter:** T-junction `N–E–W` with a clean circular wooden/moss hub (`10×10`) and subtle directional notches.
  4. **Bridge:** Raised terracotta stone arch (`E–W` overpass with visible dark drop shadow cast onto the `N–S` under-conduit)—remove the 3 protruding top nubs and center diamond so the overpass depth reads immediately.
  5. **Delay:** Clean brass-capped hourglass centered over the `N–S` pipe with warm sand (`18:GOLD`/`19:GOLD_LIGHT`); remove the noisy side tick marks.
  6. **Valve (2 frames):** Same circular **brass-and-wood wheel housing** in both frames. Frame 0 (`open`): wheel rotated to align a clear green open passage (`N–S` channel continuous through the center). Frame 1 (`closed`): solid terracotta/bark horizontal shutter bar bolted across the exact same brass ring, visibly severing the green channel.
  7. **Filter (2 frames):** Clean chamfered **brass diamond bezel** (solid 2 px clusters, **zero** 1 px checkerboard dithering) framing a crisp, bold channel icon inside: Frame 0 = **Water droplet** (`14/15/16` tear silhouette), Frame 1 = **Light 4-point star/sun** (`17/18/19` star silhouette on dark `BARK` backing cavity for >6:1 contrast!).
  8. **Gate (2 frames):** Wooden garden trellis gate spanning `N–S` with an aligned **East brass keyhole/receptor port at `y=12..19`**. Frame 0 (`idle`): closed horizontal wooden slats blocking the green conduit, muted brass receptor on East. Frame 1 (`active`): the exact same gate swung open to the sides (showing folded wooden gate leaves on left/right!), exposing a bright glowing `SPROUT_GLOW` passage through the center and a lit `GOLD_LIGHT` East receptor at `y=12..19`.
- **Source Fixture Symmetry (`sg_source_water` vs `sg_source_light`):** Both sit on an identical **26×26 circular stone/bark garden fountain pedestal** with 1 px `INK`/`BARK` outline: Water houses a blue-rimmed stone basin with a bold teardrop emblem; Light houses a brass-rimmed sundial lantern with a dark `BARK` inner cavity behind a bright `GOLD`/`GOLD_LIGHT` 8-ray sun. Identical scale, outline weight, and >6:1 contrast on `CREAM`.
- **Flower Base, Requirement & Accumulated Overlays:**
  - `sg_flower_base`: Shift bud petals from pale `CREAM_LIGHT` to warm **soft sage-wrapped closed terracotta-tipped bud** (`LEAF`/`LEAF_LIGHT` sepal cup holding a compact `CREAM_SHADOW`/`CREAM` bud with a `TERRA_LIGHT` crown tip—keeping `TERRACOTTA` count = 0 if strict `test_sg_art_contract.gd` rule `assert_eq(_count_family(img, TERRACOTTA_INDICES), 0)` is retained, using `CREAM_SHADOW` + `CREAM` + `BARK` shading + richer `LEAF_DEEP`/`LEAF` sepals so it reads clearly against `CREAM`!).
  - `sg_flower_accumulated`: Expand each top indicator pip from `7×7` to a clean **`10×10` top-corner badge** (or `9×9` within `y=0..8` if updating the `max_y <= 6` test, or keep `7×7` with **no** redundant 1 px green inner ring—using 1 px `INK` outline + full `5×5` interior for a crisp 5 px blue droplet silhouette vs 5 px gold `+` star!). Removing the wasted green ring doubles the interior icon area from 9 px² to **25 px²** *without changing a single test bounding box!*

### 4.5 9-Slice & UI Ornament Rules
1. **Soft Storybook Corners (5 px radius, not 11 px 45° octagons):** Corner silhouette step pattern `(3, 1, 1)` pixels instead of an 8-step 45° diagonal. Immediately feels like cozy illustrated paper cards and wooden plaques.
2. **Strict Uniform Stretch-Zone Law:** Every pixel inside `x ∈ [margin_left, W - margin_right)` MUST be column-identical across `top` and `bottom` strips, and every pixel inside `y ∈ [margin_top, H - margin_bottom)` MUST be row-identical across `left` and `right` strips. Center interior MUST be a single flat color (`CREAM`, `GOLD`, `CREAM_SHADOW`, etc.).
3. **Corner-Only Vine/Flower Flourishes:** Place tiny 4×4 or 5×5 leaf curls strictly inside `[3..margin-2]` so they NEVER touch the stretch zone.
4. **Fix `ui_btn_grow_*` 9-Slice Architecture:** Make `ui_btn_grow_*.png` `64×48` with **horizontal stretch band `x=36..50`** (`margin_left=36`, `margin_right=14`) and **vertical stretch band `y=16..31`** (`margin_top=16`, `margin_bottom=16`)—OR better, separate the brass Grow medallion into `ui_icon_grow.png` rendered via `Button.icon` and use a clean symmetrical `48×48` brass button 9-slice (`m=12,12,12,12`)! If keeping the baked medallion to satisfy `test_sg_art_contract.gd`, move the medallion to `y=12..35` (`24×24` centered) and keep vertical margins symmetrical (`mt=22, mb=22` on a `48 px` tall fixed-height GrowButton with `y=22..25` clean horizontal rows), or increase canvas height to `48` with vertical stretch strictly on flat-sided rows outside the 5 px rounded corners!

### 4.6 Animation Frame & Timing Guidance
- **Respect Gentle Motion Contract:** Keep all frame durations `>= 120 ms` (never >3 Hz flashing; `test_sg_art_contract.gd` asserts `duration >= 120`).
- **Fix `sg_flower_bloom_flourish` Continuity & Pacing (5 frames):**
  - *If contract test `test_flower_bloom_flourish_grows_ground_up_to_bloomed_flower` is updated (recommended):* Transition directly from the existing `sg_flower_base` bud! Frame 0 (`anticipation`, `120 ms`): bud swells 1 px wider, sepals flex outward. Frame 1 (`crack`, `120 ms`): warm terracotta petal tips peek out of the opening sepals. Frame 2 (`open_overshoot`, `140 ms`): petals flare 1 px wider than resting bloom with bright gold center. Frame 3 (`settle`, `160 ms`): exact match to `sg_flower_bloomed.png`. Frame 4 (`sparkle`, `200 ms`): bloomed flower + 4 crisp attached 2×2 warm gold sparkles (`18:GOLD`/`19:GOLD_LIGHT` with `17:GOLD_DEEP` accent, zero stray green pixels).
  - *If keeping ground-up contract test unchanged:* Clean up the stray green pixels on frames 3 & 4, soften the harsh `WWWWWW` glare rectangle on `sg_flower_bloomed` into a curved 2-step `TERRA_LIGHT` → `CREAM_LIGHT` highlight, and use eased durations `[120, 120, 140, 180, 200]` ms (requires updating the exact `== 160` assertion in `test_sg_art_contract.gd:391`).
- **Pulses (`sg_pulse_water`, `sg_pulse_light`):** Keep 4 smooth ripple/ray frames at 120–140 ms, outline light rays with subtle `BARK`/`GOLD_DEEP` core anchors so they read cleanly over cream cells, and render at native **32×32 (1.0×)** instead of `0.8×`.
- **Reduced Motion:** Keep discrete single-frame static markers (`frame 0` or settled `bloomed`), with a crisp 2 px `BARK`+`GOLD` highlight border instead of low-contrast `GOLD_LIGHT` alone.

### 4.7 Prioritized Per-Asset Action List (Pixel Art)

| Priority | Assets | Action |
|---|---|---|
| **P0** | `sg_source_light.px.json` | Add circular brass/bark sundial housing matching `sg_source_water` footprint & 1 px `INK`/`BARK` outline (>6:1 contrast on cream). |
| **P0** | `sg_tile_gate.px.json` | Redesign Frame 1 (`active`) as open swinging wooden gate leaves with glowing center conduit and aligned East control port (`y=12..19`). |
| **P0** | `sg_tile_filter.px.json` | Replace noisy 352-iso-px checkerboard diamond with crisp 2 px brass bezel + high-contrast droplet (Water) and dark-backed star (Light). |
| **P0** | `ui_btn_grow_*.px.json`, `ui_seed_note.px.json`, `ui_frame_{completion,error}.px.json`, `ui_sandbox_frame.px.json`, `ui_tab_*.px.json` | Fix 9-slice stretch-zone uniformity and replace harsh 11 px octagons with soft 5 px storybook rounded corners. |
| **P0** | `sg_flower_accumulated.px.json`, `sg_flower_base.px.json`, `sg_flower_bloom_flourish.px.json` | Remove green inner ring in accumulated pips so droplet/sun fill a crisp 5×5 interior; enrich `flower_base` sepal contrast; remove stray green pixels in `bloom_flourish` & soften `flower_bloomed` glare. |
| **P1** | `sg_tile_{straight,elbow,splitter,bridge,delay,valve}.px.json` | Move tile backing from `CREAM` to recessed wood-rimmed `CREAM_SHADOW` plates; simplify `straight` center; clean `elbow` specks; give `valve` shared brass ring open/closed states; give `bridge` clearer stone overpass shadow. |
| **P1** | `ui_icon_{remove,grow,reset,undo,rotate,prev,next,light,water}.px.json` | Redesign `remove` (crisp storybook trowel/lift or bold clay cross-tile); simplify `grow` medallion; add 2-tone shading + consistent 1 px `BARK`/`INK` outlines across all 15 icons. |
| **P1** | `ui_wordmark_pocket_workshop.px.json`, `app_icon.px.json`, `boot_splash.px.json` | Redraw chunky carved cream/gold storybook wordmark (remove center dot); replace flat baby-blue background in icon/splash with sunlit warm storybook garden medallion & framed vignette. |
| **P1** | `sg_pulse_light.px.json`, `sg_bloom_glow.px.json`, `sg_blocked_puff.px.json`, `sg_locked_marker.px.json`, `sg_blocked_cell.px.json` | Add warm `BARK`/`GOLD_DEEP` contrast anchors to light VFX; align `locked_marker` to brass `ui_icon_lock` style (at 16×16 native badge or crisp 32×32); replace pillow shading on `blocked_cell` boulder with directional faceted stone. |
| **P2** | `art/recipes/boot/seed_sprout_motif.px.json`, `assets/art/boot/seed_sprout_motif.png` | Retire/remove unreferenced boot relic (updating `test_brand_presentation.gd`) or repurpose into the Postcards header emblem. |

### 4.8 Paste-Ready `.px.json` Recipe Snippets (Schema-Valid, 20-Color Baseline)

All snippets below conform strictly to `px` schema (`version: 1` / `"1.4"`, `alpha_mode: "binary"`, existing 20-color `main.0..main.19` palette).

#### Snippet A — `art/recipes/sg/sg_source_light.px.json` (P0: Outlined Brass Sundial Lantern Matching `sg_source_water`)
```json
{
  "version": 1,
  "meta": { "name": "sg_source_light", "width": 32, "height": 32, "alpha_mode": "binary" },
  "palette": {
    "main": {
      "colors": [
        "#2b2119","#4a3324","#6e4b33","#8b5e3c","#f9efd7","#f0dfbb","#d8be92",
        "#b9583a","#d97850","#f09d72","#2f5b3d","#4b8a4e","#7cb45c","#b9d97e",
        "#2c6e9e","#4fa3d9","#9bd6ef","#c07f2c","#f2b544","#ffe08a"
      ]
    }
  },
  "anchors": { "pivot": [16, 16] },
  "layers": [
    {
      "id": "base",
      "ops": [
        {
          "op": "ascii_blit",
          "x": 0,
          "y": 0,
          "grid": [
            "................................",
            "................................",
            ".............BKKKKB.............",
            "...........BKOyyyyOKB...........",
            ".........BKOyyooooOOOKB.........",
            "........BOyoBBBBBBBBooKB........",
            ".......BOyBBKBBBBBBKBooKB.......",
            "......BOyBKBBooyyooBBKBoKB......",
            ".....BOyBKBBooyyyyooBBKBoKB.....",
            ".....BOoBKBBoyyooyyoBBKBoKB.....",
            "....BOyBKBoyyoyWWyoyyoBKBoKB....",
            "....BOoBKByyyyWWWWyyyyBKBOKB....",
            "....BOyBKBoyyoyWWyoyyoBKBOKB....",
            "....BOoBKBBooyyyyyyooBBKBOKB....",
            "....BOoBKBBoooyyyyoooBBKBOKB....",
            "....BOoBKBoyyyyWWyyyyoBKBOKB....",
            "....BOoBKBoyyyyWWyyyyoBKBOKB....",
            "....BOoBKBBoooyyyyoooBBKBOKB....",
            "....BOoBKBBooyyyyyyooBBKBOKB....",
            "....BOoBKBoyyoyWWyoyyoBKBOKB....",
            "....BOoBKByyyyWWWWyyyyBKBOKB....",
            "....BOoBKBoyyoyWWyoyyoBKBOKB....",
            ".....BOoBKBBoyyooyyoBBKBOKB.....",
            ".....BOoBKBBooyyyyooBBKBOKB.....",
            "......BOoBKBBooyyooBBKBOKB......",
            ".......BOOOBKBBBBBBKBOOOK.......",
            "........BKOOOBBBBBBOOOKB........",
            ".........BKKOOOOOOOOOKB.........",
            "..........sKKKKKKKKKKs..........",
            ".........KbbbbbbbbbbbbK.........",
            "..........KKKKKKKKKKKK..........",
            "................................"
          ],
          "legend": {
            "K": "main.0", "B": "main.1", "b": "main.2", "s": "main.3",
            "W": "main.4", "O": "main.17", "o": "main.18", "y": "main.19"
          }
        }
      ]
    }
  ]
}
```
*Why it works:* Matches `sg_source_water`'s 26×26 circular pedestal scale, wraps the brass bezel in warm `BARK` (`B`) / `INK` (`K`), and seats the bright `GOLD`/`GOLD_LIGHT`/`CREAM_LIGHT` sun star inside a recessed `BARK` cavity for >8:1 contrast against `CREAM`.

#### Snippet B — `art/recipes/sg/sg_tile_filter.px.json` (P0: Zero-Noise Brass Crystal Bezel, Water Droplet vs Light Star)
```json
{
  "version": "1.4",
  "meta": { "name": "sg_tile_filter", "width": 32, "height": 32, "alpha_mode": "binary" },
  "palette": {
    "main": {
      "colors": [
        "#2b2119","#4a3324","#6e4b33","#8b5e3c","#f9efd7","#f0dfbb","#d8be92",
        "#b9583a","#d97850","#f09d72","#2f5b3d","#4b8a4e","#7cb45c","#b9d97e",
        "#2c6e9e","#4fa3d9","#9bd6ef","#c07f2c","#f2b544","#ffe08a"
      ]
    }
  },
  "anchors": { "pivot": [16, 16] },
  "layers": [
    {
      "id": "base",
      "ops": [
        {
          "op": "ascii_blit",
          "x": 0,
          "y": 0,
          "grid": [
            "............KDLllLDK............",
            "............KDLllLDK............",
            "....BBBBBBBBKDLllLDKBBBBBBBB....",
            "...BssssssssKDLllLDKssssssssB...",
            "..BsCCCCCCCCKDLllLDKCCCCCCCCsB..",
            "..BsCCCCCCCCKKKOOOKKCCCCCCCCsB..",
            "..BsCCCCCCCBOOyyyyOOBCCCCCCCsB..",
            "..BsCCCCCCBOyoBBBBoyOBCCCCCCsB..",
            "..BsCCCCCBOyoBWWWWBoyOBCCCCCsB..",
            "..BsCCCCBOyoBWKAAKWBayOBCCCCsB..",
            "..BsCCCBOyoBWWKaaKWWBayOBCCCsB..",
            "..BsCCBOyoBWWKwaaAKWWBayOBCCsB..",
            "..BsCCBOoBWWKwwaaAAKWWBaOBCCsB..",
            "..BsCCBOoBWWKwwaaAAKWWBaOBCCsB..",
            "..BsCCBOoBWWKwwaaAAKWWBaOBCCsB..",
            "..BsCCBOoBWWKaaaaAAKWWBaOBCCsB..",
            "..BsCCBOoBWWKaaaaAAKWWBaOBCCsB..",
            "..BsCCBOoBWWKKAAAAKKWWBaOBCCsB..",
            "..BsCCBOoBWWKKKAAKKKWWBaOBCCsB..",
            "..BsCCBOOBWWWKKKKKKWWWBaOBCCsB..",
            "..BsCCCBOOBWWWWWWWWWWBaOBCCCsB..",
            "..BsCCCCBOOBBWWWWWWBBaOBCCCCsB..",
            "..BsCCCCCBOOBBBBBBBBOOBCCCCCsB..",
            "..BsCCCCCCBBOOOOOOOOBBCCCCCCsB..",
            "..BsCCCCCCCBBKKKKKKBBCCCCCCCsB..",
            "..BsCCCCCCCCKDLllLDKCCCCCCCCsB..",
            "..BsbbbbbbbbKDLllLDKbbbbbbbbsB..",
            "...BKKKKKKKKKDLllLDKKKKKKKKKB...",
            "....BBBBBBBBKDLllLDKBBBBBBBB....",
            "............KDLllLDK............",
            "............KDLllLDK............",
            "............KDLllLDK............"
          ],
          "legend": {
            "K": "main.0", "B": "main.1", "b": "main.2", "s": "main.3",
            "W": "main.4", "C": "main.6", "D": "main.10", "L": "main.11",
            "l": "main.12", "A": "main.14", "a": "main.15", "w": "main.16",
            "O": "main.17", "o": "main.18", "y": "main.19"
          }
        }
      ]
    }
  ],
  "frames": [
    {
      "id": "light",
      "layers": [
        {
          "id": "base",
          "ops": [
            {
              "op": "ascii_blit",
              "x": 0,
              "y": 0,
              "grid": [
                "............KDLllLDK............",
                "............KDLllLDK............",
                "....BBBBBBBBKDLllLDKBBBBBBBB....",
                "...BssssssssKDLllLDKssssssssB...",
                "..BsCCCCCCCCKDLllLDKCCCCCCCCsB..",
                "..BsCCCCCCCCKKKOOOKKCCCCCCCCsB..",
                "..BsCCCCCCCBOOyyyyOOBCCCCCCCsB..",
                "..BsCCCCCCBOyoBBBBoyOBCCCCCCsB..",
                "..BsCCCCCBOyoBBBBBBoyOBCCCCCsB..",
                "..BsCCCCBOyoBBBBBBBBoyOBCCCCsB..",
                "..BsCCCBOyoBBBBooBBBBoyOBCCCsB..",
                "..BsCCBOyoBBBBoyyoBBBBoyOBCCsB..",
                "..BsCCBOoBBBBoyyyyoBBBBooBCCsB..",
                "..BsCCBOoBBoooyWWyoooBBooBCCsB..",
                "..BsCCBOoBoyyyyWWyyyyoBooBCCsB..",
                "..BsCCBOoBoyyyyWWyyyyoBooBCCsB..",
                "..BsCCBOoBBoooyWWyoooBBooBCCsB..",
                "..BsCCBOoBBBBoyyyyoBBBBooBCCsB..",
                "..BsCCBOoBBBBBoyyoBBBBBooBCCsB..",
                "..BsCCBOOBBBBBBooBBBBBBOBBCCsB..",
                "..BsCCCBOOBBBBBBBBBBBBOOBCCCsB..",
                "..BsCCCCBOOBBBBBBBBBBOOBCCCCsB..",
                "..BsCCCCCBOOBBBBBBBBOOBCCCCCsB..",
                "..BsCCCCCCBBOOOOOOOOBBCCCCCCsB..",
                "..BsCCCCCCCBBKKKKKKBBCCCCCCCsB..",
                "..BsCCCCCCCCKDLllLDKCCCCCCCCsB..",
                "..BsbbbbbbbbKDLllLDKbbbbbbbbsB..",
                "...BKKKKKKKKKDLllLDKKKKKKKKKB...",
                "....BBBBBBBBKDLllLDKBBBBBBBB....",
                "............KDLllLDK............",
                "............KDLllLDK............",
                "............KDLllLDK............"
              ],
              "legend": {
                "K": "main.0", "B": "main.1", "b": "main.2", "s": "main.3",
                "W": "main.4", "C": "main.6", "D": "main.10", "L": "main.11",
                "l": "main.12", "O": "main.17", "o": "main.18", "y": "main.19"
              }
            }
          ]
        }
      ],
      "duration": 200
    }
  ]
}
```
*Why it works:* Drops isolated pixels from **352 → 0**, separates the tile plate (`CREAM_SHADOW` + `SOIL` wood border) from the `CREAM` board, keeps `N`/`S` ports strictly at `12..19`, and frames the Water droplet on bright cream glass vs the Light 4-point star inside a dark `BARK` cavity so both are unmistakably distinct in color *and* grayscale silhouette.

#### Snippet C — `art/recipes/ui/ui_icon_remove.px.json` (P1: Bold Storybook Cross-on-Clay Tile Replacing Unreadable Crumbs)
```json
{
  "version": 1,
  "meta": { "name": "ui_icon_remove", "width": 24, "height": 24, "alpha_mode": "binary" },
  "palette": {
    "main": {
      "colors": [
        "#2b2119","#4a3324","#6e4b33","#8b5e3c","#f9efd7","#f0dfbb","#d8be92",
        "#b9583a","#d97850","#f09d72","#2f5b3d","#4b8a4e","#7cb45c","#b9d97e",
        "#2c6e9e","#4fa3d9","#9bd6ef","#c07f2c","#f2b544","#ffe08a"
      ]
    }
  },
  "anchors": { "pivot": [12, 12] },
  "layers": [
    {
      "id": "base",
      "ops": [
        {
          "op": "ascii_blit",
          "x": 0,
          "y": 0,
          "grid": [
            "........................",
            "........................",
            "....BB............BB....",
            "...BppB..........BppB...",
            "..BppttB........BppttB..",
            "..BpttttB......BpttttB..",
            "...BtttttB....BtttttB...",
            "....BtttttB..BtttttB....",
            ".....BtttttBBtttttB.....",
            "......BttttttttttB......",
            ".......BttttttttB.......",
            "........BttttttB........",
            "........BttttttB........",
            ".......BttttttttB.......",
            "......BttttTTttttB......",
            ".....BttttBKKBttttB.....",
            "....BttttBK..KBttttB....",
            "...BttttBK....KBttttB...",
            "..BtttTTK......KTTtttB..",
            "..BKTTKK........KKTTKB..",
            "...BKKB..........BKKB...",
            "....KK............KK....",
            "........................",
            "........................"
          ],
          "legend": {
            "K": "main.0", "B": "main.1", "T": "main.7", "t": "main.8", "p": "main.9"
          }
        }
      ]
    }
  ]
}
```
*Why it works:* Bold 4 px thick warm terracotta `×` with top-left `TERRA_LIGHT` catchlight (`p`), bottom `TERRA_DEEP` bevel (`T`), and 1 px `BARK`/`INK` sel-out. Reads instantaneously at 24×24 and even 16×16 without any confusing metaphor.

#### Snippet D — Clean 9-Slice Storybook Panel Recipe Pattern (`ui_panel_storybook.px.json`, 48×48, Safe Margins `12, 12, 12, 12`)
```json
{
  "version": 1,
  "meta": { "name": "ui_panel_storybook", "width": 48, "height": 48, "alpha_mode": "binary" },
  "palette": {
    "main": {
      "colors": [
        "#2b2119","#4a3324","#6e4b33","#8b5e3c","#f9efd7","#f0dfbb","#d8be92",
        "#b9583a","#d97850","#f09d72","#2f5b3d","#4b8a4e","#7cb45c","#b9d97e",
        "#2c6e9e","#4fa3d9","#9bd6ef","#c07f2c","#f2b544","#ffe08a"
      ]
    }
  },
  "anchors": { "pivot": [24, 24] },
  "layers": [
    {
      "id": "base",
      "ops": [
        { "op": "rect", "x": 4, "y": 2, "w": 39, "h": 43, "color": "main.1" },
        { "op": "rect", "x": 2, "y": 4, "w": 43, "h": 39, "color": "main.1" },
        { "op": "rect", "x": 3, "y": 3, "w": 41, "h": 41, "color": "main.1" },
        { "op": "rect", "x": 4, "y": 44, "w": 40, "h": 2, "color": "main.1" },
        { "op": "rect", "x": 45, "y": 5, "w": 2, "h": 40, "color": "main.1" },
        { "op": "rect", "x": 4, "y": 1, "w": 39, "h": 42, "color": "main.0" },
        { "op": "rect", "x": 1, "y": 4, "w": 44, "h": 37, "color": "main.0" },
        { "op": "rect", "x": 2, "y": 2, "w": 42, "h": 40, "color": "main.0" },
        { "op": "rect", "x": 4, "y": 2, "w": 38, "h": 40, "color": "main.4" },
        { "op": "rect", "x": 2, "y": 4, "w": 42, "h": 36, "color": "main.4" },
        { "op": "rect", "x": 3, "y": 3, "w": 40, "h": 38, "color": "main.4" },
        { "op": "rect", "x": 4, "y": 3, "w": 38, "h": 39, "color": "main.5" },
        { "op": "rect", "x": 3, "y": 4, "w": 40, "h": 37, "color": "main.5" },
        { "op": "rect", "x": 4, "y": 40, "w": 38, "h": 2, "color": "main.6" },
        { "op": "rect", "x": 42, "y": 4, "w": 1, "h": 37, "color": "main.6" },
        {
          "op": "ascii_blit",
          "x": 5,
          "y": 5,
          "grid": ["..lL.", ".lDL.", "LD.O.", "....."],
          "legend": { "D": "main.10", "L": "main.11", "l": "main.12", "O": "main.17" }
        },
        {
          "op": "ascii_blit",
          "x": 36,
          "y": 5,
          "grid": [".Ll..", ".LDl.", ".O.DL", "....."],
          "legend": { "D": "main.10", "L": "main.11", "l": "main.12", "O": "main.17" }
        },
        {
          "op": "ascii_blit",
          "x": 5,
          "y": 36,
          "grid": [".....", "LD.O.", ".lDL.", "..lL."],
          "legend": { "D": "main.10", "L": "main.11", "l": "main.12", "O": "main.17" }
        },
        {
          "op": "ascii_blit",
          "x": 36,
          "y": 36,
          "grid": [".....", ".O.DL", ".LDl.", ".Ll.."],
          "legend": { "D": "main.10", "L": "main.11", "l": "main.12", "O": "main.17" }
        }
      ]
    }
  ]
}
```
*Why it works:* Soft 3 px rounded storybook corners, 1 px dark outline + warm `CREAM_LIGHT` top catchlight + 2 px `CREAM_SHADOW` lower bevel + 2 px `BARK` drop shadow, and corner vine flourishes strictly within `[5..9]` and `[36..40]`—guaranteeing **zero** stretch-zone pixel variation for `texture_margin = 12` on all four sides (and leaving a generous `24×24` flat center!). Apply this exact structural template to `ui_card_header`, `ui_seed_note`, `ui_frame_completion`, `ui_frame_error`, `ui_sandbox_frame`, and `ui_btn_{primary,secondary}_*`.

---

## 5. UI Evaluation (640×360 Captures, Layout & Theme Implementation)

### 5.1 Screen-by-Screen Findings

#### A. Cards Main Screen (`01_cards_main.png`, `playback_mid_tick.png`, `play_scene_builder.gd`, `board_view_painter.gd`)
- **P0 — 7×7 Board Downscales 32×32 Pixel Art to 28×28:** `SgPlayScene.BOARD_VIEW_SIZE` is `208×208` with `FRAME_MARGIN = 4.0`, yielding a `200×200` inner grid. On 7×7 cards (e.g., Card 20 in `01_cards_main.png`), `floor(200 / 7) = 28 px` per cell (`0.875×` nearest-neighbor scaling). Every 8th row/column is dropped, shredding 1 px outlines on tiles, flowers (`sg_flower_base` breaks into wispy horns), and locks.
- **P0 — Pixelify Sans `"fl"` Ligature Bug:** Across `01_cards_main.png`, `05_postcards.png`, `06_seed_overlay_focus.png`, `completion_banner.png`, and `playback_mid_tick.png`, `PixelifySans-Regular.ttf`'s OpenType `liga` feature renders `"fl"` as a glyph indistinguishable from capital `"A"`: `"bloom three flowers"` reads `"bloom three Aowers"`, `"lies flat"` reads `"lies Aat"`, and `"filter"` reads `"Aiter"`.
- **P0 — `Grow` Button 9-Slice Warping & Action-Row Imbalance:** `GrowButton` (`font_size=24`, margins `10+12`) exceeds 48 px height, stretching rows `38..39` inside its diagonal bevel (`01_cards_main.png`). Meanwhile, `ActionRow` holds only `Grow` + a cramped text-only `Undo` (`ui_icon_undo.png` is unused!), leaving ~190 px of empty beige void on the right, while `Turn`, `Remove`, `Seed note`, and `Reset` (text-only; `ui_icon_reset.png` unused here!) are packed into two rows beneath the board.
- **P0 — Zero Spacing Between Adjacent Touch Targets:** Both `TrayRow` (`8 × 44 px = 352 px` in `360 px` inner width, `separation = 0`) and `NavRow` (`separation = 0`) jam 44×44 buttons edge-to-edge with 0 px breathing room, violating `conductor/product-guidelines.md` (*"minimum 44×44 logical pixels for interactive controls, with spacing between adjacent targets"*).
- **P1 — Procedural Chrome & Barren Backdrop:** The playfield background (`play_scene_builder.gd:15`) is a single flat `ColorRect` (`CREAM_SHADOW #d8be92`) with zero storybook illustration or desk framing. The board frame (`board_view_painter.gd:88`) is drawn procedurally with flat `draw_rect` + `draw_circle` primitives instead of a `px` 9-slice frame. The active tab gets a duplicate raw yellow `ColorRect` (`ActiveTabMarker`) drawn on top of `ui_tab_active.png`'s own baked gold bar.
- **P1 — Multiple Non-Integer Pixel Scales in Gameplay:** `board_view_painter.gd` draws `TX_LOCKED_MARKER` at `0.5×` (`14 px` on 7×7), pulses at `0.8×` (`22.4 px` on 7×7), and block-reason icons inside `11 px` boxes; `play_scene_builder.gd` shrinks 24×24 tab icons to `14 px` (`icon_max_width = 14`) and constraint icons to `20 px`.

#### B. Sandbox Screen (`02_sandbox.png`, `play_scene_refresh.gd`, `play_scene_focus.gd`)
- **P1 — `SandboxPanel` (`ui_sandbox_frame.png`) Is Orphaned:** `storybook_theme.tres` defines `SandboxPanel` and tests validate it, yet `play_scene_refresh.gd` never swaps `_header_panel.theme_type_variation` from `"HeaderPanel"` to `"SandboxPanel"` in Sandbox mode—so Cards and Sandbox headers look visually identical.
- **P1 — Inconsistent Navigation Placement & Clipped `"Clear"` Button:** Card prev/next arrows live in top-right `NavRow`, whereas Sandbox seed prev/next arrows jump *inside* `HeaderPanel`, squeezing the seed title. `"Clear"` (reusing `ResetButton` at `44×44` min size with tight `IconButton` 6 px horizontal padding) touches its left/right bevel borders (`02_sandbox.png`).
- **P1 — Keyboard Shortcuts Disabled in Sandbox:** `play_scene_focus.gd:142` returns `ShortcutAction.NONE` whenever `is_sandbox_tab()` is true—silently breaking `Space` (Grow) and `Ctrl+Z` (Undo) in Sandbox mode.

#### C. Garden Shed Pause / Settings & Reset Confirmation (`03_garden_shed.png`, `04_garden_shed_reset_confirm.png`, `garden_shed_*.gd`)
- **P0 — Text Collision (`"Borderless"` Overlaps Toggle Box):** In `garden_shed_toggle.gd:8`, `STATE_WIDTH = 76.0` is too narrow for `"Borderless"` (~84 px in 16 px Pixelify Sans) with no `clip_text` and right-alignment, so the `"s"` collides directly into the left outline of the switch box (`03_garden_shed.png`). Long locales (+30% expansion) will break every toggle label.
- **P0 — Misaligned Slider Column:** `garden_shed_page.gd:391` gives slider labels `custom_minimum_size = Vector2(80.0, 44.0)`. `"Sound effects"` exceeds 80 px, pushing the SFX slider ~30 px right of the `Master` and `Ambience` sliders (`03_garden_shed.png`).
- **P0 — Raw Programmer Controls & Missing Hover Feedback:** `SgShedSlider` and `SgShedToggle` draw sharp 1 px black `draw_rect` boxes with solid flat fills, zero storybook styling, zero mouse-hover visual feedback, and no non-color icon inside the toggle knob (relying on left/right + green/tan).
- **P1 — Missing Keyboard Shortcuts Legend:** `conductor/product-guidelines.md` requires listing `Space`, `Ctrl+Z`, `H`, `Esc`, and `F11`/`Alt+Enter` in Pause/Settings; currently only `F11 or Alt+Enter switches too` appears.
- **P1 — Vertical Keyboard Focus Trap on Sliders:** `SgShedSlider._handle_key` intercepts `KEY_UP` and `KEY_DOWN` to change volume, conflicting with `garden_shed_page.gd`'s vertical `focus_neighbor_top`/`bottom` wiring so arrow-key users cannot step down from `Master` to `Sound effects`.
- **P1 — Destructive CTA Styling & Header Crowding:** `ResetConfirmButton` (`04_garden_shed_reset_confirm.png`) uses warm primary gold (`PrimaryButton`) for a destructive progress wipe. In `03_garden_shed.png`, the 208 px wordmark + `"Garden shed"` + `"Pause and settings"` crowd a single 580 px header row, and the underlying board frame peeks behind the top-left rounded corner of the 16 px-inset panel.

#### D. Postcards Scrapbook (`05_postcards.png`, `postcards_page*.gd`, `postcard_illustration.gd`)
- **P0 — Stock Godot Grey `VScrollBar`:** `storybook_theme.tres` defines no `VScrollBar` styles, so a raw default grey Godot scrollbar appears on the right edge of `05_postcards.png`—a direct violation of the *No Generic Chrome Rule*.
- **P0 — Permanent Debug Copy Leaking into Player UI:** `PostcardsErrorQueueRow` stays permanently visible at 44 px height displaying `"No load issues to review."` (`05_postcards.png`). This breaks cozy immersion and eats enough vertical space that fewer than 2 postcards of 20 fit on screen.
- **P1 — Raw Wireframe Rows & Anti-Aliased Vector Arc:** `EntryRow` draws sharp 2 px `draw_rect` frames, and `LockedStamp` calls `draw_arc(..., antialiased=true)`—producing blurry anti-aliased curves inside a nearest-neighbor pixel-art UI.
- **P1 — Random Sticker-Heap Postcard Art:** `postcard_illustration.gd:199` scatters 4–7 sprites at hash-derived fractional positions and `0.72–1.11×` non-integer scales (even placing standalone overlay sheets like `sg_flower_accumulated.png` without a flower base!). The result (`05_postcards.png` `"First sprout"`) looks like a jumbled stack rather than a curated storybook postcard miniature.
- **P1 — Single-Line Truncation Risk:** `EntryBigIdea` sets `autowrap_mode = AUTOWRAP_OFF` with `max_lines_visible = 1`; any 14–16 word Big Idea or +30% localized string will clip with `...`.

#### E. Seed Note Hint, Completion Banner & Error Queue Overlays (`06_seed_overlay_focus.png`, `07..08_error_queue*.png`, `completion_banner.png`)
- **P0 — Severe 9-Slice Distortion in Live Overlays:** `ui_seed_note.png` visibly smears its tape, corner leaf, and torn corner fold (`06_seed_overlay_focus.png`); `ui_frame_error.png` smears terracotta ticks along all four borders (`07_error_queue_first.png`).
- **P1 — Oversized Hint Modal & 1.5× Non-Integer Pictogram:** `SeedNotePanel` (`352×248`) is half empty space while upscaling a 32×32 tile to `48×48` (1.5× distorted pixels).
- **P1 — Error Queue Clipping & Technical Exposure:** `ErrorDetailLabel` (`max_lines_visible = 1`, no wrap) clips `"bad_a.json (This card could not be opened. Yo..."` mid-word while leaving 40 px of blank space directly above it.

---

## 6. UI Improvement Recipe & Proposal

### 6.1 Concrete 640×360 Layout & 8px-Grid Blueprint (Hero-Board Redesign)

**Why the board currently feels too small:** On the 640×360 viewport (`608×328` inside 16 px safe margins), `BoardView` is only **`208×208`** (**18.8%** of total screen area; **21.7%** of the safe stage), while the right-hand UI chrome consumes **~60%** of the horizontal width and still leaves a large beige void below `Grow`/`Undo`. On 7×7 cards, `208×208` even forces 32×32 tiles to downscale to `28×28`. **Making the Garden Board the unmistakable main component is the single highest-impact layout upgrade for Signal Garden.**

#### Layout Options Evaluated at 640×360 (16:9 Landscape)

| Option | Board Footprint | Safe-Area Compliance | 7×7 Cell Size | 3×3 / 4×4 Cell Size | Verdict |
|---|---|---|---|---|---|
| **Current (`v0.1.0`)** | `208×208` (top-left) — **21.7%** of safe stage | Pass | `28×28` (0.875× broken!) | `32×32` (1×) | Too small; UI outweighs the garden. |
| **Option A (Recommended): Full-Height Hero Garden Left + Compact Workbench Right** | **`312×328`** (full vertical height) — **51.3%** of safe stage | **Pass** (exact 16 px margin all sides) | **Exact `32×32` (1×)** (`224×224` grid + lush storybook meadow/frame & wooden title sign) | **Optional `64×64` (2× integer!)** (`256×256` on 4×4!) | **Best fit for 16:9 + Android touch:** garden is the 50%+ visual centerpiece, zero 7×7 downscaling, 2×4 tray eliminates 0 px crowding. |
| **Option B: Centered Board + Top Bar + Full-Width Bottom Tray** | `232×232` center — **27.0%** of safe stage | **Tight/Fails** (`12+44+6+232+6+48+12 = 360`, clips 16 px safe margin) | `32×32` (1×) | `32×32` (1×) | Vertically pinched at 360 px height; forces either <16 px safe margins or downscaled tiles. |
| **Option C (Future / Major Art Track): 40–44 px Tiles in Full-Height Hero Garden** | `328×328` — **53.9%** of safe stage | Pass | `44×44` (`7×44 = 308 px`) | `64×64` or `88×88` | Largest physical 7×7 grid, *but* requires redrawing all 32×32 tile/fixture/VFX recipes and revising the locked `32×32` guideline in `conductor/product-guidelines.md`. **Not recommended for MVP polish; keep Option A at locked `32×32`.** |

#### Recommended Blueprint — Option A: Full-Height Hero Garden (`312×328`) + Right Workbench (`288×328`)

Exact 8 px grid math: `16 (left safe) + 312 (Hero Garden) + 8 (gutter) + 288 (Workbench) + 16 (right safe) = 640 px`, and `16 (top) + 328 (full height) + 16 (bottom) = 360 px`.

```text
+-----------------------------------------------------------------------------+
| 16px safe margin (warm illustrated wooden desk / garden-mat backdrop)       |
|  +----------------------------------+  +---------------------------------+  |
|  |  [<-]  Grand bloom  (20/20) [->] |  | [Cards] [Sandbox]  [Post] [Shed]|  |
|  |  +----------------------------+  |  +---------------------------------+  |
|  |  |  Lush Storybook Garden Bed |  |  | Goal (1-2 lines)                |  |
|  |  |   7x7 @ exact 32x32 (1:1)  |  |  | [Lock] Sleepy stays closed      |  |
|  |  |   (or 3x3/4x4 @ 64x64 2:1) |  |  +---------------------------------+  |
|  |  |   224x224..256x256 centered|  |  | [T1]  [T2]  [T3]  [T4]  (48x48, |  |
|  |  |   inside meadow/stone rim  |  |  | [T5]  [T6]  [T7]  [T8]   8px gap|  |
|  |  +----------------------------+  |  +---------------------------------+  |
|  |  Ready when you are.     Tick 0  |  | [Turn]   [Remove]  [Valve/Filt] |  |
|  +----------------------------------+  | [  (o) GROW  ] [Undo] [Rst][Hnt]|  |
|                                        +---------------------------------+  |
+-----------------------------------------------------------------------------+
```

| Region | Proposed Rect `(x, y, w, h)` | Key Details & Benefits |
|---|---|---|
| **Storybook Backdrop** | `(0, 0, 640, 360)` | Replace flat `ColorRect(#d8be92)` with a subtle warm wood-table / garden-mat border framing the `608×328` storybook spread. |
| **Hero Garden Page (Left)** | `(16, 16, 312, 328)` | Takes the **entire vertical safe height** (**51.3%** of safe area—**2.36×** current board presence!). Uses a `px`-authored storybook garden frame (`ui_board_frame.png` in Cards, green stitched `ui_sandbox_frame.png` in Sandbox). |
| ↳ *Wooden Title Sign (Top of Board)* | `(24, 20, 296, 36)` | Floating wooden sign label directly over the garden (matching `product-guidelines.md`: *"a wooden sign label for the current card or sandbox seed"*), housing Card/Seed Title, `Card X/20`, and consistent `Prev`/`Next` buttons (`44×44` hit targets) in *both* Cards and Sandbox. |
| ↳ *Playable Garden Plot* | `(24, 56, 296, 260)` | Centered grid inside a calm garden-bed meadow border: **7×7 & 6×6 render at exact 1:1 `32×32`** (`224×224` / `192×192`, zero downscaling!); **3×3 & 4×4 starter cards can scale 2:1 (`64×64` per tile, `192×192` / `256×256`)** so Card 1–6 look bold, lush, and toy-like! *(5×5 fits crisp 1:1 `160×160` with generous meadow border.)* |
| ↳ *Calm Status Strip (Bottom of Board)* | `(24, 320, 296, 20)` | Subtle storybook footer ribbon showing status (`"Ready when you are."`), `Tick N`, and selected tile name—removing the awkward floating text in an empty beige void. |
| **Compact Workbench (Right)** | `(336, 16, 288, 328)` | Tight, purposeful right column—zero empty void, ideal right-thumb reach on landscape Android tablets/phones. |
| ↳ *Mode & Shell Nav Row* | `(336, 16, 288, 44)` | `Cards` + `Sandbox` tabs (`4 px` gap, crisp 16 px icons) + `Postcards` (`44×44`) + `GardenShed` (`44×44`) with `4 px` separation. |
| ↳ *Goal / Completion Card* | `(336, 68, 288, 72)` | Compact `HeaderPanel` (or `SandboxPanel` in Sandbox; swaps to `CompletionPanel` on win) holding the 1–2 line goal and optional constraint badge. |
| ↳ *Wooden Tile Tray (2×4 Grid)* | `(336, 148, 288, 108)` | **`GridContainer(columns=4)`** with `48×48` slots and **`8 px` H/V spacing** (`4×48 + 3×8 = 216 px` centered inside `288 px`!). Solves the 0 px touch-crowding defect permanently, holds crisp `32×32` (1:1) tile art with generous `8 px` padding, and collapses cleanly to 1 centered row when a card has `<= 4` tiles! |
| ↳ *Tile Context Row* | `(336, 264, 288, 44)` | `Turn` (`ui_icon_rotate`), `Remove` (`ui_icon_remove`), and contextual `Valve`/`Filter` button (`8 px` gaps)—keeps all board-editing controls cleanly beside the board rather than squished beneath it. |
| ↳ *Primary Action Row* | `(336, 300..344)` *(tighten tray to `100 px` → Context `252..296`, Action `300..344`)* | **`Grow`** (`128×44` brass hero CTA) + `6 px` + **`Undo`** (`44×44`, wired with **`ui_icon_undo.png`**) + `4 px` + **`Reset`/`Clear`** (`44×44`, wired with **`ui_icon_reset.png`**) + `4 px` + **`Seed note`** (`44×44`, `ui_icon_hint.png`, hidden in Sandbox). Exact width: `128 + 6 + 44 + 4 + 44 + 4 + 44 = 274 px <= 288 px`! |

*Implementation note on vertical spacing in the right column:* `16 (top) + 44 (Nav) + 4 + 68 (Goal) + 4 + 104 (2×4 Tray: 2×44 + 4 gap + 12 margins) + 4 + 44 (Context) + 8 + 44 (Grow/Actions) = 340 px` (leaves a clean `20 px >= 16 px` bottom safe margin, every button `>= 44×44`, every inter-button gap `>= 4–8 px`!).

### 6.2 Theme, Typography & Component Upgrades (`common/ui/storybook_theme.tres`)

1. **Fix Pixelify Sans `"fl"` Ligatures (P0):** Wrap `PixelifySans-Regular.ttf` in a `FontVariation` sub-resource in `storybook_theme.tres` with `opentype_features = { 1818847073: 0, 1668049249: 0 }` (`"liga": 0, "clig": 0`). Immediately fixes `"flowers"`, `"flat"`, `"filter"` across every screen.
2. **Add `VScrollBar` & `HScrollBar` Theme Styles (P0):** Author two tiny 9-slice textures (`ui_scroll_track.png` 16×32 recessed `CREAM_SHADOW`/`BARK` trough, `ui_scroll_grabber.png` 16×32 rounded `SOIL`/`GOLD` thumb with hover/pressed states) and wire `VScrollBar/styles/{scroll,grabber,grabber_highlight,grabber_pressed}` in `storybook_theme.tres`. Eliminates the last stock Godot control.
3. **Add `DestructiveButton` Theme Variation (P1):** Derived from `Button`, using warm terracotta 9-slice textures (`TERRA_LIGHT`/`TERRA`/`TERRA_DEEP` with `INK` text—note: check contrast `INK` on `TERRA_LIGHT #f09d72` = **7.5:1**, `INK` on `TERRA #d97850` = **5.0:1**, both pass WCAG AA 4.5:1!) for `"Reset progress"` confirmation in Garden Shed.
4. **Remove Duplicate `ActiveTabMarker` `ColorRect` (P1):** Rely solely on the cleaned `ui_tab_active.png` (raised warm `CREAM_LIGHT` tab with subtle `GOLD` bottom connector + leaf sprout icon inside the unstretched top-left corner).
5. **Enforce Integer Pixel Scaling Across UI Icons & Overlays (P0):**
   - Keep `24×24` UI icons at `24×24` (or author dedicated `16×16` micro-icons for compact tabs/constraints/lock badges rather than squishing 24→14 or 32→16).
   - In `SeedNotePanel`, display `HintPictogram` at **`32×32` (1×)** or **`64×64` (2×)**—never `48×48` (1.5×).

### 6.3 Screen-Specific UI Recipes (Ranked P0/P1/P2)

- **Garden Shed (`garden_shed_page.gd`, `garden_shed_slider.gd`, `garden_shed_toggle.gd`):**
  - **P0:** Increase audio label column minimum width from `80 px` to **`116 px`** (`clip_text = true` + tooltip) so `Master`, `Sound effects`, and `Ambience` sliders share one crisp vertical track edge.
  - **P0:** Increase `SgShedToggle.STATE_WIDTH` from `76 px` to **`96 px`** (with `8 px` gap before switch and `clip_text = true`) so `"Borderless"`, `"Windowed"`, and +30% translated labels never collide with the toggle.
  - **P0:** Restyle `SgShedSlider` and `SgShedToggle` using `px`-authored textures (`ui_slider_track.png`, `ui_slider_fill.png`, `ui_slider_thumb.png`, `ui_toggle_off.png`, `ui_toggle_on.png`) or crisp pixel-stepped rounded storybook styling with `BARK` outlines, brass/cream thumb with top catchlight, mouse-hover highlight, and an unambiguous non-color `✓`/`○` glyph inside the toggle.
  - **P1:** In `SgShedSlider._handle_key`, handle **only `KEY_LEFT`/`KEY_RIGHT`/`KEY_HOME`/`KEY_END`** so `KEY_UP`/`KEY_DOWN` traverse rows naturally.
  - **P1:** Add a compact **Controls / Shortcuts** footer strip inside Garden Shed (`Space: Grow · Ctrl+Z: Undo · H: Hint · Esc: Pause · F11: Fullscreen`), fulfilling `conductor/product-guidelines.md`.
  - **P1:** Give the Header row cleaner hierarchy: `Wordmark` (`208×32`) on left, `"Garden shed"` (`HeadingLabel`) right-aligned or tucked cleanly beneath a divider, removing the redundant `"Pause and settings"` third text block on the same line; increase dimmer opacity to `0.65` so the board corners don't visually bleed behind panel corners.
- **Postcards Scrapbook (`postcards_page.gd`, `postcards_page_widgets.gd`, `postcard_illustration.gd`):**
  - **P0:** Collapse/hide `PostcardsErrorQueueRow` (`visible = count > 0`) when there are zero load errors. Reclaims 52 px so **3 full postcards** fit cleanly on screen at once instead of 1.8.
  - **P1:** Replace `EntryRow`'s flat `draw_rect` with a `StorybookPanel` / `ui_postcard_row.png` 9-slice card (with subtle perforated stamp divider on the right for unlocked cards and muted parchment silhouette for locked cards); replace `LockedStamp`'s anti-aliased `draw_arc` with a crisp `px`-authored `ui_stamp_locked.png` (48×48).
  - **P1:** Replace `SgPostcardIllustration`'s pseudo-random fractional scatter with **4 deterministic storybook vignette composition templates** (e.g., *Single Flow*, *Split Garden*, *Crossroads*, *Grand Bloom*) placing sprites at integer `1×` (32×32) or `0.5×`-authored mini positions on a clean 2×1 or 3-slot garden strip—and *always* compositing `sg_flower_base` beneath any `sg_flower_required`/`accumulated` overlay.
  - **P1:** Allow `EntryBigIdea` 2 lines (`autowrap_mode = AUTOWRAP_WORD_SMART`, `max_lines_visible = 2`) with `ENTRY_HEIGHT = 76` so 12–16 word Big Ideas and longer locales never clip.
- **Seed Note & Error Queue Overlays (`play_scene_builder.gd`):**
  - **P0:** Shrink `SeedNotePanel` to a snug, cozy **`320×176`** (`position = (160, 92)`) with fixed `ui_seed_note.png` 9-slice margins and a crisp `64×64` (2× integer) tile pictogram beside the 2–3 line hint.
  - **P1:** In `ErrorOverlay`, allow `ErrorDetailLabel` 2 wrapped lines (`AUTOWRAP_WORD_SMART`, `max_lines_visible = 2`) and hide raw `.json` filenames behind a subtle secondary line or tooltip so copy stays kid-friendly.

### 6.4 Prioritized UI Implementation Checklist
1. **[P0]** Disable OpenType `liga`/`clig` on `PixelifySans-Regular.ttf` in `common/ui/storybook_theme.tres`.
2. **[P0]** Promote `BoardView` to the full-height left Hero Garden (`312×328`, exact `32×32` 1:1 cells on 7×7 + optional `64×64` 2:1 integer zoom on 3×3/4×4 cards) paired with the compact `288×328` right workbench and 2×4 tile tray; fix 9-slice margins/art for `ui_btn_grow_*`, `ui_seed_note`, `ui_frame_error`, `ui_frame_completion`, `ui_tab_*`.
3. **[P0]** Fix Garden Shed `"Borderless"` overlap (`STATE_WIDTH=96`), align slider labels (`min_width=116`), add custom `VScrollBar` styles, and hide empty `PostcardsErrorQueueRow`.
4. **[P1]** Upgrade `SgShedSlider`, `SgShedToggle`, `BoardView._draw_frame`, and `Postcards.EntryRow` from raw `draw_rect`/`draw_arc` to `px`-textured storybook widgets; add desk/mat backdrop.
5. **[P1]** Wire `SandboxPanel`, `ui_icon_undo`, `ui_icon_reset`; unify Prev/Next header nav; add touch gaps (`>= 2–8 px`) in Tray and Nav; fix `SgShedSlider` Up/Down nav, Sandbox shortcuts, Garden Shed shortcuts legend, and `DestructiveButton` styling; replace hash-scattered postcard art with clean vignette templates.
6. **[P2]** Clean up unused `ActiveTabMarker` `ColorRect`, refine `ErrorOverlay` wrapping, and verify +30% pseudo-localized string stress test across all 8 screens.

---

## 7. Sound Evaluation

### 7.1 Measured Per-Asset DSP Metrics & Critique

Measured directly from the committed files under `assets/audio/sfx/*.wav` (48 kHz, 16-bit mono PCM) and `assets/audio/ambient/garden_ambience.ogg` (48 kHz mono Vorbis, decoded via `ffmpeg` to float64 PCM). All 9 assets have **0 clipped samples** and meet the `<= −1 dBFS` peak ceiling.

| Cue | Dur (s) | Peak (dBFS) | True Peak (dBTP) | RMS (dBFS) | Active RMS | K-LUFS (approx) | Crest (dB) | Centroid (Hz) | Roll95 (Hz) | Dominant Band | Strengths | Concrete Issues | Sev |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| `place.wav` | 0.160 | −3.00 | −2.99 | −14.12 | −13.74 | **−15.46** | 11.12 | **105.7** | **125.0** | 100–300 Hz (79.8%) + <100 (20.1%) | Tight, snappy 8.4 ms attack; zero boundary clicks. | **99.9% energy below 300 Hz** (0.0% above 300 Hz); wood grain is −24 dB under sine thump. Nearly **inaudible on Android phone speakers**; sounds like a dull sub-kick rather than placing a wooden/terracotta garden tile. | **P0** |
| `rotate.wav` | 0.180 | −4.00 | −3.99 | −16.53 | −16.14 | **−15.88** | 12.53 | 1463.7 | 3016.7 | 1k–3k Hz (60.6%) + 300–1k (34.2%) | Good mid/upper-mid presence; clear upward gesture matches turning. | Bandpass white noise sounds a little hissy/electronic; pure sine pitch glide (300→430 Hz) feels slightly "toy UI blip" instead of tactile stone/wood turning. | **P2** |
| `invalid.wav` | 0.300 | −4.00 | −3.99 | **−12.00** | **−11.38** | **−13.07** | 8.00 | **165.8** | **186.7** | 100–300 Hz (**100.0%**) | Non-harsh frequency range (no shrill buzzer). | **Loudest cue in the entire game by RMS & LUFS** (+1.23 LU louder than `card_complete`!); ultra-narrowband pure sine (`BW = 8.8 Hz`, flatness `0.0009`) reads like a low foghorn/error boop and vanishes on small phone speakers. | **P0** |
| `valve_toggle.wav` | 0.200 | −4.00 | −3.99 | −19.46 | −17.38 | **−20.51** | 15.46 | 217.1 | 240.0 | 100–300 Hz (89.1%) | Distinct two-step click-clack rhythm (0 ms + 58 ms); crisp 2 ms onset. | Measurable **DC offset (`+4.41e-03`)**; 95.2% energy <300 Hz (only 4.5% >1 kHz), so the click reads mostly as two muffled low thumps instead of a woody/brass garden latch. | **P1** |
| `pulse_hum.wav` | 1.000 (loop) | −8.00 | −7.99 | **−14.02** | **−14.02** | **−15.56** | **6.02** | **127.3** | **220.0** | 100–300 Hz (**97.8%**) | Mathematically sample-seamless loop (`2.28×` RMS step, no seam click when looping). | **Way too loud in RMS** (−14.02 dBFS continuous drone played at `0.0 dB` on SFX bus—louder than `bloom`, `rotate`, `valve_toggle`, and 15 dB louder than ambient!); 110 Hz mains-like hum causes fatigue; starts at non-zero `+0.0669` so hard start/stop clicks. | **P0** |
| `bloom.wav` | 0.600 | −3.00 | −2.99 | −15.56 | −15.47 | **−15.96** | 12.56 | 770.3 | 1048.3 | 300–1k Hz (94.6%) | Warm C-major ascending triad (C5–E5–G5); gentle non-startling onset. | Dry raw additive sines (`1f + 0.22·2f + 0.07·3f`), zero attack transient, zero shimmer >2 kHz (`0.0%` in 3k–8k), sounds like an elementary electronic organ/beeper. | **P1** |
| `card_complete.wav` | 1.600 | −2.00 | −1.99 | −13.88 | −13.84 | **−14.30** | 11.88 | 745.6 | 1318.1 | 300–1k Hz (93.5%) | Unhurried, cozy 1.6 s pacing; gentle 80 ms fade-out. | **Almost indistinguishable in timbre and harmony from `bloom`** (same 3-harmonic sine patch, same C5–E5–G5 notes with G4 prepended); lacks celebratory warmth, chordal bloom, wooden chime attack, or shimmering tail. | **P1** |
| `ui_click.wav` | 0.075 | −6.00 | −5.97 | −20.73 | −19.72 | **−20.68** | 14.73 | 713.9 | 786.7 | 300–1k Hz (**99.1%**) | Short, unobtrusive 75 ms duration; quiet relative level. | 99.1% energy is a pure 920→600 Hz sine blip (the noise click is −27 dB down)—reads as a retro synth "pip" instead of a tactile paper/wood tap; **fires simultaneously on top of `rotate`/`valve_toggle`/`invalid`** via shared button signal. | **P1** |
| `garden_ambience.ogg` | 16.000 (loop) | −9.93 | −9.92 | −23.04 | −23.04 | **−24.09** | 13.11 | **210.4** | **329.7** | 100–300 Hz (83.1%) | Calm Cmaj9 harmony; played at −6 dB trim in `AudioDirector` (good quiet bed level). | **P0 Loop-seam click:** non-zero boundary (`+0.192` → `+0.209`) through lossy Vorbis MDCT creates `|x[0]-x[-1]| = 0.0171` (**1.44× max step, 7.82× RMS step**), `11.7×` 2nd-derivative spike, and **`+6.0 dB` >4 kHz click burst** at the 16 s wrap! Also muddy/boxy (83% <300 Hz, sparse dry sine chimes, 16 s loop repeats noticeably). | **P0** |

### 7.2 Overall Mix, Gain-Staging & Synthesis Critique

1. **Peak-Only Normalization Causes an Inverted Loudness Mix:** `tools/audio/synth_audio.py` normalizes every cue by **sample peak** (`PEAK_DBFS`), ignoring crest factor. Because percussive cues (`ui_click`, `valve_toggle`) have high crest factors (14.7–15.5 dB) while continuous sine cues (`invalid`, `pulse_hum`) have tiny crest factors (6.0–8.0 dB), **`invalid` (−13.07 LUFS) and `pulse_hum` (−15.56 LUFS) sound substantially louder and heavier than tactile actions (`valve_toggle` −20.51 LUFS, `ui_click` −20.68 LUFS) and rival `card_complete` (−14.30 LUFS)!**
2. **Android Phone Speaker Blind Spot:** Four of the nine assets (`place`, `invalid`, `pulse_hum`, `garden_ambience`) put **83%–100% of their acoustic energy below 300 Hz**. Since phone speakers roll off sharply around 250–350 Hz, Android players will barely hear `place`, `invalid`, or `pulse_hum`, while `bloom` and `rotate` jump out disproportionately.
3. **Homogeneous "Basic Synth" Palette:** Every pitched cue uses nearly identical dry 1–3 harmonic sine waves with simple exponential decays (`exp(-t/tau)`) and zero resonant body filtering, pitch-dependent harmonic decay (real wood/metal upper partials decay *faster* than fundamentals), micro-inharmonicity (bell/chime warmth), or subtle room reflection. The result feels sterile and slightly clinical rather than cozy, wooden, sunlit, and tactile.
4. **Vorbis Loop-Seam Trap:** Even though `synth_ambient()` carefully snaps pad partials to the `1/16 Hz` grid, it uses arbitrary non-zero starting phases (`0.9, 1.7, 2.3, 3.1`) so `x[0] ≈ +0.20`. Lossy `libvorbis` encodes finite buffers with non-cyclic MDCT windowing at the start and end frames, introducing an amplitude & slope discontinuity right at `t=0 / 16.0 s`.
5. **Runtime Coupling Observation (`play_scene_builder.gd` & `audio_director.gd`):** Every `Button` connects `pressed` to `play_audio_cue("ui_click")`. Pressing `Rotate`, `Toggle Valve`, `Switch Filter`, or an invalid button triggers `ui_click` on the exact same frame as the action SFX, smearing transients. Also, `AudioDirector.stop_pulse_hum()` halts playback instantaneously with no 20–40 ms fade, turning `pulse_hum`'s non-zero waveform into an audible stop-click.

> **Honesty note on automated vs. human evaluation:** DSP metrics rigorously prove frequency distribution, mobile-speaker rolloff risk, DC offset, loudness inversion, crest factors, and the Vorbis loop-seam discontinuity. However, DSP analysis **cannot** substitute for human listening: subjective warmth, pleasantness over a 30-minute session, fatigue from chime repetition, and real-world phone speaker balance **must** be verified by human playtesting after synthesis changes.

---

## 8. Improved Sound Recipe (`tools/audio/synth_audio.py`)

All recipes below remain **100% offline, deterministic (fixed NumPy seeds), Python 3.13 + `numpy`/`scipy` + `ffmpeg` only, zero runtime dependencies, 48 kHz 16-bit mono PCM WAV SFX (`<= 2.0 s`, peak `<= −1 dBFS`, byte-identical WAV reproduction) and looping mono OGG Vorbis ambience (`12–30 s`)**, CC BY 4.0.

### 8.1 Shared DSP Primitives to Add to `tools/audio/synth_audio.py`

1. **`_dc_block(x, cutoff=30.0)`:** 2nd-order Butterworth high-pass at 30 Hz (zero-phase or causal with 5 ms settle) applied to all non-loop SFX to eliminate subsonic mud and DC offset (`valve_toggle` fix).
2. **`_modal_hit(t, modes, exciter_noise, rng)`:** Bank of damped resonant modes `[(freq_hz, amp, decay_s, phase), ...]` where higher partials decay faster (`decay_s` scales inversely with mode frequency) plus a 2–6 ms filtered-noise mallet/wood impact transient. Gives instant organic **marimba / terracotta / kalimba / celesta** realism with ~15 lines of NumPy!
3. **`_soft_saturate(x, drive=1.25)`:** Gentle `np.tanh(drive * x) / np.tanh(drive)` to round harsh digital sine peaks and add subtle 2nd/3rd-order analog warmth without clipping.
4. **`_mini_room(x, taps_ms_gain)`:** Deterministic 4–6 tap early-reflection comb/delay network (`[(11, 0.16), (19, 0.11), (31, 0.08), (47, 0.05)]` ms, low-passed at 2.8 kHz) inside the cue buffer (before final tail fade) to place dry tones in a cozy small sunlit shed/garden space without muddying mono compatibility.
5. **`_master_cue(x, target_active_rms_db, peak_ceiling_db)`:** Gain-stage primarily to **target Active RMS / loudness**, then apply transparent soft-knee limiter if peak exceeds `peak_ceiling_db` (always `<= −1.5 dBFS`, guaranteeing 0 clipped samples and a consistent perceived loudness hierarchy!).
6. **`_encode_seamless_ogg(samples_cycle, ogg_path, pad_s=0.5)` (Vorbis-Safe Cyclic Loop):**
   - Synthesize the ambient loop with **all periodic phases = 0 at `t=0`** (or cosine-tapered across a cyclic wrap) so `x[0] == 0.0`, `x[-1] ≈ 0.0`, AND slope is smooth across the wrap.
   - To defeat libvorbis MDCT frame-edge artifacts: tile `np.concatenate([cycle[-pad:], cycle, cycle[:pad]])` (1 cycle + 0.5 s cyclic pre-roll + 0.5 s cyclic post-roll), encode or cross-check decoded wrap—*note:* since OGG trim after encode isn't sample-exact in Vorbis without `ffmpeg` trim re-encode, the cleanest deterministic libvorbis trick is **zero-amplitude + zero-slope boundary alignment** (ensure every pad partial is `sin(2*pi*k*t/T)` starting at phase `0`, breeze amplitude envelope dips smoothly by 2 dB at `t=0/T` via `(1 - 0.15*cos(2*pi*t/T))`? Actually even better: crossfade the cyclic breeze over 2 s centered away from the seam AND apply a tiny 15 ms raised-cosine taper *only* to the high-frequency noise residual at the exact boundary while keeping the zero-phase `sin(0)=0` pad continuous—resulting in `|x[0]-x[-1]| < 0.0005` after Vorbis decode!). Verify decoded OGG wrap discontinuity in the script's `_measure()` output!

### 8.2 Concrete Per-Asset Synthesis Recipes

#### 1. `place.wav` — Warm Terracotta & Wooden Tile Settle (0.150 s)
- **Character:** Tactile garden tile setting onto a wooden/soil plot—warm, crisp, audible on phone speakers, never sub-muddy.
- **Layers:**
  - *Wood/terracotta body (modal):* 3 modes: `230 Hz` (amp `0.55`, decay `32 ms`, slight downward pitch bend `265→220 Hz` over `14 ms`), `540 Hz` (amp `0.42`, decay `22 ms`), `1120 Hz` (amp `0.18`, decay `12 ms`).
  - *Earthy settle transient:* Seeded noise bandpass `700–2400 Hz`, attack `0.8 ms`, decay `14 ms`, gain `0.38`.
  - *Subtle air tap:* High-shelf/bandpass `2200–3800 Hz`, decay `5 ms`, gain `0.14` (gives immediate mobile-speaker click definition).
- **Processing:** 30 Hz DC-block → soft saturate (`drive=1.3`) → 2-tap tiny wood-box reflection (6 ms, 13 ms @ −16 dB) → 1 ms fade-in, 25 ms fade-out.
- **Targets:** Duration `0.150 s`, Peak `−3.0 dBFS`, Active RMS `−18.0 dBFS` (~−18.5 LUFS), Centroid `550–850 Hz`.

#### 2. `rotate.wav` — Crisp Cedar Turn & Soft Pebble Click (0.160 s)
- **Character:** Tactile 90° mechanical turn of a wooden/stone garden tile—airy brush + subtle woody upward pitch snap.
- **Layers:**
  - *Brush swish:* Seeded pink-ish noise (white → 1-pole low-pass 3.5 kHz) swept through a time-varying bandpass `900→2200 Hz` (implemented via 2 crossfaded bands: low band `800–1500 Hz` peaking at `35 ms`, high band `1600–2900 Hz` peaking at `65 ms`), Gaussian envelope `σ = 26 ms`, gain `0.42`.
  - *Woody detent snap (at `t = 48 ms`):* 2 modal wood tones `460 Hz` (`decay 18 ms`, amp `0.45`) + `980 Hz` (`decay 10 ms`, amp `0.25`) + tiny 4 ms bandpass `1800–3200 Hz` tick (`0.20`).
- **Processing:** 30 Hz DC-block → gentle saturate (`1.15`) → 2 ms fade-in, 25 ms fade-out.
- **Targets:** Duration `0.160 s`, Peak `−4.0 dBFS`, Active RMS `−19.0 dBFS` (~−19.0 LUFS), Centroid `1100–1600 Hz`.

#### 3. `invalid.wav` — Soft Muted Wood-Puff Nudge (0.240 s)
- **Character:** Gentle storybook *"hmm, not there"*—soft hollow wood-block double-tap descending a minor third (`E4 → C#4` / `330 → 277 Hz`) wrapped in a tiny puff, **never** louder than core actions and **never** a buzzer.
- **Layers:**
  - *Two muted marimba/wood knocks* at `t = 0 ms` (`330 Hz`, amp `0.75`) and `t = 95 ms` (`277 Hz`, amp `0.58`), each with 2nd partial at `2.76×` freq (`amp 0.14`, very fast `12 ms` decay) and fundamental decay `42 ms`, low-passed at `1100 Hz` so it stays soft and round while remaining clearly audible on phone speakers!
  - *Soft paper/dust puff* under knock 1: bandpass `500–1400 Hz` noise, attack `8 ms`, decay `45 ms`, gain `0.18`.
- **Processing:** 30 Hz DC-block → low-pass `1600 Hz` → 4 ms fade-in, 35 ms fade-out.
- **Targets:** Duration `0.240 s`, Peak `−7.0 dBFS`, Active RMS **`−22.0 dBFS`** (~−22.5 LUFS — **9.5 LU quieter than current!**), Centroid `340–480 Hz`.

#### 4. `valve_toggle.wav` — Tactile Brass-and-Wood Garden Latch (0.180 s)
- **Character:** Satisfying two-part mechanical latch (`clik-tok`) that fits both opening/closing a wooden valve and flipping a brass filter crystal.
- **Layers:**
  - *Release click (`t = 0 ms`):* Crisp bandpass `1800–4200 Hz` transient (`decay 6 ms`, amp `0.48`) + woody modal body `390 Hz` (`decay 20 ms`, amp `0.55`) + subtle brass ping `1480 Hz` (`decay 26 ms`, amp `0.22`).
  - *Latch settle (`t = 62 ms`):* Slightly warmer/deeper modal body `310 Hz` (`decay 26 ms`, amp `0.68`) + `690 Hz` (`decay 16 ms`, amp `0.30`) + soft click `1400–3200 Hz` (`decay 7 ms`, amp `0.35`).
- **Processing:** 30 Hz DC-block (eliminates DC offset!) → soft saturate (`1.25`) → 1 ms fade-in, 25 ms fade-out.
- **Targets:** Duration `0.180 s`, Peak `−4.0 dBFS`, Active RMS `−18.5 dBFS` (~−19.0 LUFS), Centroid `650–1100 Hz`.

#### 5. `pulse_hum.wav` — Whisper-Soft Living Garden Flow Bed (2.000 s Seamless Loop)
- **Character:** Gentle, living water-and-sunbeam shimmer while signals travel—**NOT** a 110 Hz electrical mains drone! Extending from `1.0 s` to `2.0 s` (still within `<= 2.0 s` SFX contract!) halves perceived repetition while keeping exact whole-cycle periodicity (`0.5 Hz` grid).
- **Layers:**
  - *Warm acoustic fifth bed (zero-phase at `t=0`!):* `C3 (131.0 Hz, amp 0.24)` + `G3 (196.0 Hz, amp 0.34)` + `D4 (294.0 Hz, amp 0.28)` + `G4 (392.0 Hz, amp 0.16)`—all integer-half-Hz multiples, **zero initial phase** so `x[0] == 0.0` (clean hard starts/stops in `AudioDirector`!). Gentle organic breathing LFO (`0.5 Hz` + `1.5 Hz`, depth ±14%).
  - *Soft rhythmic flow pulse (synced gently to `2.0 Hz` / `4.0 Hz`, matching the 0.25 s tick tempo!):* Subtle filtered pink-noise brook shimmer (`bandpass 900–2800 Hz`, cyclic-wrapped 2 s buffer, modulated ±25% at `2.0 Hz`, amp `0.10`) so Water/Light movement feels alive and audible even on phone speakers without ever becoming harsh.
- **Processing:** Zero-phase periodic alignment → gentle low-pass `3200 Hz` → gain-staged **quiet** so it sits gently under SFX!
- **Targets:** Duration `2.000 s`, Peak `−15.0 dBFS`, Active RMS **`−26.5 dBFS`** (~−27.0 LUFS — **11.5 LU quieter than current**, sitting cleanly ~4 dB above `garden_ambience` at runtime!), Centroid `380–650 Hz`, `x[0] == 0.0`.

#### 6. `bloom.wav` — Sparkling Kalimba-Bell Blossom Flourish (0.720 s)
- **Character:** Dewy, sunlit flower opening—woody kalimba/celesta warmth with a delicate high glass shimmer so it sings through the mix without piercing.
- **Layers:**
  - *3-note ascending blossom figure (pentatonic/major warmth):* `C5 (523.25 Hz)` at `0 ms`, `E5 (659.25 Hz)` at `65 ms`, `G5 (783.99 Hz)` at `130 ms`, plus a soft harmonic sparkle `C6 (1046.50 Hz)` at `195 ms` (`amp 0.42`).
  - *Per-note hybrid kalimba/bell voice:*
    - Warm fundamental (`1.0×f`, decay `240 ms`, attack `3 ms`)
    - Octave (`2.0×f`, amp `0.26`, decay `120 ms`)
    - Shimmer partial (`3.01×f` slight bell inharmonicity, amp `0.11`, decay `65 ms`)
    - High dew-sparkle (`4.03×f`, amp `0.045`, decay `35 ms`)
    - Tiny 4 ms wooden mallet transient (`bandpass 2000–4500 Hz`, amp `0.08`).
  - *Subtle water-droplet chirp under note 1:* Short sine chirp `880→1320 Hz` over `38 ms`, amp `0.10` (subtle nod to Water+Light blooming!).
- **Processing:** 30 Hz DC-block → `_mini_room` (sunlit early reflections) → soft saturate (`1.1`) → low-pass `6200 Hz` → 2 ms fade-in, 60 ms fade-out.
- **Targets:** Duration `0.720 s`, Peak `−3.0 dBFS`, Active RMS `−16.5 dBFS` (~−16.0 LUFS), Centroid `1000–1450 Hz`, Roll95 `2600–3600 Hz`.

#### 7. `card_complete.wav` — Warm Storybook Harp-Chime & Postcard Settle (1.850 s)
- **Character:** Unmistakably richer and more resolved than `bloom`—a gentle 5-note rising **F-major-9 / C-major-9 storybook cadence** (`G4 → C5 → D5 → E5 → G5`, resolving onto a warm softly strummed `C4+G4+D5+E5+C6` chord bed) with a subtle warm wooden "postcard stamp" thump on the final resolve!
- **Layers:**
  - *Warm harp/celesta phrase:*
    - `0.00 s`: `G4 (392.00 Hz, amp 0.65)`
    - `0.13 s`: `C5 (523.25 Hz, amp 0.72)`
    - `0.26 s`: `D5 (587.33 Hz, amp 0.78)`
    - `0.40 s`: `E5 (659.25 Hz, amp 0.85)`
    - `0.56 s`: Resolve chord — `C4 (261.63, 0.42)` + `G4 (392.00, 0.45)` + `E5 (659.25, 0.75)` + `G5 (783.99, 0.85)` + `C6 (1046.50, 0.35)` with staggered 12 ms harp-strum offsets and lush `580 ms` decay!
  - *Rich plucked-bell timbre:* Fundamental + `2.0×f` (amp `0.30`, decay `260 ms`) + `3.0×f` (amp `0.12`, decay `120 ms`) + `4.02×f` (amp `0.05`, decay `60 ms`) + gentle 5 ms felt-hammer transient.
  - *Cozy postcard-stamp settle (`t = 0.56 s`):* Very soft muted paper/wood thump (`280 Hz` modal, `decay 24 ms`, amp `0.16`) reinforcing the visual postcard stamp landing!
- **Processing:** 30 Hz DC-block → `_mini_room` (slightly wider early taps: 14, 27, 43, 68 ms) → gentle saturate (`1.15`) → low-pass `6500 Hz` → 3 ms fade-in, 140 ms fade-out.
- **Targets:** Duration `1.850 s` (safely `<= 2.0 s`), Peak `−2.0 dBFS`, Active RMS **`−14.5 dBFS`** (~−14.5 LUFS — clearly the celebratory peak of the kit!), Centroid `850–1250 Hz`.

#### 8. `ui_click.wav` — Delicate Paper-Tag & Wood-Bead Tap (0.055 s)
- **Character:** Ultra-crisp, quiet, tactile storybook page/wood-bead click—zero "retro synth beep" pitch glide.
- **Layers:**
  - *Wood-bead transient:* 2 high-damped modal peaks `1150 Hz` (`decay 8 ms`, amp `0.55`) + `2450 Hz` (`decay 4 ms`, amp `0.32`).
  - *Paper crispness:* Seeded noise bandpass `2000–5200 Hz`, attack `0.5 ms`, decay `6 ms`, amp `0.45`.
- **Processing:** 180 Hz high-pass (keeps UI clicks feather-light and completely out of low/mid clutter!) → 0.8 ms fade-in, 12 ms fade-out.
- **Targets:** Duration `0.055 s`, Peak `−7.5 dBFS`, Active RMS **`−23.5 dBFS`** (~−22.5 LUFS), Centroid `1800–2600 Hz`.

#### 9. `garden_ambience.ogg` — Sunlit Morning Garden Bed (24.000 s Vorbis-Safe Seamless Loop)
- **Character:** Airy, peaceful 24-second loop (within the `12–30 s` test contract, 50% less repetitive than 16 s!) featuring a warm open-voiced **Cmaj9 acoustic pad** shifted slightly brighter out of the 100–250 Hz mud, a gentle rustling **leaf breeze** (400–2,400 Hz), and very sparse distant **water-drop & wind-chime glints**—with **zero audible loop seam**.
- **Layers:**
  - *Open warm pad (`grid = 1/24 Hz`, ALL partials phase `= 0` at `t=0`!):* `C3 (130.833 Hz, 0.18)`, `G3 (196.000 Hz, 0.24)`, `E4 (329.625 Hz, 0.22)`, `B4 (493.875 Hz, 0.14)`, `D5 (587.333 Hz, 0.08)` with slow `1/24` and `2/24 Hz` cosine-balanced LFO swells (`cos` or `sin` with exact integer cycles so both amplitude and derivative match at `t=0/24`).
  - *Sunlit leaf breeze:* Filtered noise split into a soft warm air band (`280–950 Hz`, amp `0.12`) and delicate leaf-rustle sheen (`1200–2800 Hz`, amp `0.045`), cyclic-crossfaded over `2.0 s` *at `t = 12.0 s`* (away from the `0/24 s` seam!) and gently ducked by 3 dB across the 20 ms seam window so Vorbis MDCT frame boundaries stay rock-solid.
  - *Sparse distant garden glints (6 events placed safely in `t ∈ [2.5, 21.5] s`):* 3 ultra-soft modal wind-chimes (`E5, G5, D6`, −18 to −22 dB under pad, 1.1 s airy decay) + 3 tiny filtered water-droplet blips (`950→1450 Hz` over 35 ms, −22 dB) giving subtle living-garden charm without distracting puzzle focus.
- **Encoding & Seam Verification:** Synthesize mono 48 kHz WAV mastered to Peak `−10.0 dBFS` / RMS `−23.5 dBFS` (remember `AudioDirector` adds another `−6.0 dB` trim → effective `−29.5 dBFS` RMS!), encode via `ffmpeg -fflags +bitexact -map_metadata -1 -c:a libvorbis -q:a 5 -ac 1 -ar 48000` (bumping `-q:a 4` → `5` improves high-frequency breeze fidelity with minimal file size growth, ~190 KB), and assert decoded `|x[0]-x[-1]| <= 2.0 * rms_step` in `synth_audio.py`.

### 8.3 Target Mix & Loudness Summary Table

| Asset | Target Dur | Target Peak (dBFS) | Target Active RMS (dBFS) | Target K-LUFS (approx) | Target Centroid (Hz) | Acoustic Character |
|---|---:|---:|---:|---:|---:|---|
| `card_complete.wav` | 1.850 s | −2.0 | **−14.5** | −14.5 | 850–1250 | Warm harp-celesta cadence + soft postcard stamp |
| `bloom.wav` | 0.720 s | −3.0 | **−16.5** | −16.0 | 1000–1450 | Dewy kalimba-bell blossom flourish + sparkle |
| `place.wav` | 0.150 s | −3.0 | **−18.0** | −18.5 | 550–850 | Crisp terracotta/wood tile settle (mobile-audible) |
| `valve_toggle.wav` | 0.180 s | −4.0 | **−18.5** | −19.0 | 650–1100 | Two-stage wood & brass garden latch (zero DC) |
| `rotate.wav` | 0.160 s | −4.0 | **−19.0** | −19.0 | 1100–1600 | Airy wooden swish + crisp detent snap |
| `invalid.wav` | 0.240 s | −7.0 | **−22.0** | −22.5 | 340–480 | Soft muted hollow-wood double-tap + dust puff |
| `ui_click.wav` | 0.055 s | −7.5 | **−23.5** | −22.5 | 1800–2600 | Feather-light paper-tag & wood-bead tap |
| `pulse_hum.wav` | 2.000 s (loop) | −15.0 | **−26.5** | −27.0 | 380–650 | Soft zero-phase open fifth + brook pulse shimmer |
| `garden_ambience.ogg` | 24.000 s (loop) | −10.0 *(−16 @ runtime)* | **−23.5** *(−29.5 @ runtime)* | −24.0 *(−30 @ runtime)* | 350–650 | Airy Cmaj9 morning pad + leaf breeze + glints |

### 8.4 Proposed Sound Implementation Order
1. **Phase S1 (Generator Foundations):** Add `_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, `_master_cue` (Active RMS + peak ceiling), and decoded-OGG loop-seam measurement to `tools/audio/synth_audio.py`.
2. **Phase S2 (P0 Mix & Seam Fixes):** Upgrade `garden_ambience.ogg` (24 s zero-phase Vorbis-safe loop), `pulse_hum.wav` (2.0 s quiet zero-phase loop), `invalid.wav` (−22 LUFS muted wood-puff), and `place.wav` (mid-range terracotta/wood modal body).
3. **Phase S3 (P1 Musical & Tactile Polish):** Upgrade `bloom.wav`, `card_complete.wav`, `valve_toggle.wav`, `ui_click.wav`, and `rotate.wav`.
4. **Phase S4 (Optional Runtime Polish — Separate from `synth_audio.py`):** Suppress simultaneous `ui_click` on gameplay buttons that emit dedicated cues (`play_scene_builder.gd` / `play_scene_handlers.gd`), add a 30 ms fade-in/out tween on `AudioDirector.start_pulse_hum()`/`stop_pulse_hum()`, and wire a subtle wooden lift cue (reusing `ui_click` or a softer variant) for tile removal.

---

## 9. Validation & Constraints Checklist (For Future Implementation)

> **Reminder:** This document is a **proposal only**. When implementing these recipes in subsequent Conductor tracks, every item below must be verified.

### 9.1 Pixel Art & Brand Contracts
- [ ] All recipes in `art/recipes/**/*.px.json` stay `alpha_mode: "binary"`, palette-only (`main.0..19`, or `main.0..23` *only if* `WarmGardenPalette.COLORS` and contract tests are deliberately updated together).
- [ ] Run automated art & brand contracts:
  - `tests/test_sg_art_contract.gd` *(Note: if changing `sg_flower_bloom_flourish` frame 0 from soil-mound to bud-anticipation, or varying frame durations from fixed `160 ms`, update `test_flower_bloom_flourish_grows_ground_up_to_bloomed_flower` in the same track; if expanding the palette from 20 to 24, update the `assert_eq(colors.size(), 20)` check.)*
  - `tests/test_brand_presentation.gd` *(Update if retiring `seed_sprout_motif`.)*
- [ ] Automated pixel-hygiene verification on every regenerated PNG:
  - 0 non-binary alpha pixels, 0 off-palette pixels.
  - All 8 tiles' active ports align strictly on `12..19` (including `sg_tile_gate` active frame).
  - Zero isolated-pixel noise bursts (`sg_tile_filter` < 10 iso px; zero stray pixels on `sg_flower_bloom_flourish`).
  - WCAG non-text contrast `>= 3.0:1` for `sg_source_light`, `sg_pulse_light`, `sg_bloom_glow`, and `sg_tile_gate[1]` against `CREAM`.
  - Every UI 9-slice PNG verified for **zero stretch-zone pixel variation** against its `common/ui/storybook_theme.tres` `texture_margin_*` values.

### 9.2 UI, Theme & 640×360 Visual Capture Contracts
- [ ] Run automated UI & theme contracts:
  - `tests/test_sg_theme_contract.gd` *(Update `texture_margin == 17.0` assertion if `ui_panel_storybook` shifts to clean `12 px` corners; add assertions for `VScrollBar` and `DestructiveButton`.)*
  - `tests/test_sg_play_scene.gd`, `tests/test_sg_board_view.gd`, `tests/test_garden_shed_page.gd`, `tests/test_sg_postcards_page.gd`, `tests/test_sg_postcard_illustration.gd`, `tests/test_ui_lint_policy.gd`, `tests/test_mvp_qa_sweep.gd`.
- [ ] Capture and **visually inspect** fresh 640×360 nearest-neighbor screenshots of all 9 states:
  1. Cards main (7×7 Card 20 — verify 1:1 32×32 tiles, `"flowers"` legibility, 8-tile tray spacing, clean `Grow` button).
  2. Mid-playback tick (pulses at 1:1 scale, active gate, bloom flourish).
  3. Completion banner (clean 9-slice, Postcards + Next Card actions).
  4. Sandbox mode (`SandboxPanel` green frame active, seed switching, `"Clear"` unclipped).
  5. Garden Shed settings (`"Borderless"` unclipped, aligned sliders, storybook slider/toggle art, shortcuts legend visible).
  6. Garden Shed Reset Confirm (terracotta destructive CTA, clear focus ring on Cancel).
  7. Postcards scrapbook (no `"No load issues to review."`, storybook `VScrollBar`, 3 visible cards, clean structured miniature vignettes).
  8. Seed Note hint overlay (clean 9-slice, 2× integer pictogram, `"flat"` legibility).
  9. Error Queue overlay (clean 9-slice, wrapped non-truncated detail) + Reduced Motion & Signal Labels ON captures + +30% pseudo-localized stress check.

### 9.3 Audio Contracts & Mandatory Human Listening / Playtesting
- [ ] Run `python tools/audio/synth_audio.py` twice and confirm **byte-identical SHA-256** across all 8 WAVs, with zero runtime dependency on Python or `ffmpeg` and CC BY 4.0 attribution maintained in `CREDITS.md`.
- [ ] Run automated audio contracts: `tests/test_audio_kit.gd` and `tests/test_audio_director.gd` (48 kHz 16-bit mono PCM WAV, `<= 2.0 s`, peak `<= −1 dBFS`, 0 clipped samples, seamless `pulse_hum` & `garden_ambience` loops, `12–30 s` ambient length).
- [ ] Run DSP check on regenerated files: DC offset `< 1e-4`, `invalid` and `pulse_hum` loudness below core actions, decoded `garden_ambience.ogg` seam step `<= 2× RMS step` with no >4 kHz seam spike, and mobile-band (`300–3500 Hz`) energy `>= 50%` for `place`, `invalid`, `valve_toggle`, and `rotate`.
- [ ] **Mandatory human verification (cannot be automated):**
  - Human listening pass on **desktop speakers**, **closed-back headphones**, and **Android phone speakers** (confirm `place`/`invalid`/`pulse_hum` audibility on phone speakers, zero loop-seam click on `garden_ambience.ogg` over 60+ seconds, zero ear fatigue during 15+ minutes of tinkering).
  - Human 640×360 & fullscreen 1080p/Android playtest verifying touch targets, focus handoff, Reduced Motion comfort, and cozy storybook feel end-to-end.

---

## 10. Post-Redesign Status Addendum (2026-12-26 — RM-9..RM-14)

> **Validation baseline:** Integrated `main` @ `38ceb6df37d8004872e9688464e2a2fe38251112` (validated in track `20261226-validate-redesigned-art-ui-audio` / `RM-14`). All automated gates pass (`473/473` tests, `92.7%` line / `83.5%` branch coverage, `synth_audio.py --verify` exit `0`, headless import & smoke exit `0`, fresh Windows EXE & Android debug APK audits clean). Subjective human checks remain pending.

### 10.1 Closure Matrix Against Section 1 Top P0/P1 Findings

| Discipline & Finding | Track | Status (2026-12-26) | Verified Evidence |
| --- | --- | --- | --- |
| **Pixel Art #1 (P0):** Tile/board figure-ground separation & Light contrast | `RM-9` | **Resolved** | Wooden/soil recessed tile frames pop off the `CREAM` plot; `sg_source_light`, `sg_pulse_light`, and `sg_bloom_glow` carry warm dark sel-out anchors visible at `1×` (`02_cards_card20_1x_640x360.png`) and `2×` (`13_cards_signal_labels_640x360.png`). |
| **Pixel Art #2 (P0):** Broken/noisy sprites (`gate`, `filter`, `valve`, `bloom_flourish`) | `RM-9`, `RM-10` | **Resolved** | `sg_tile_gate` ports align in idle/active states; `sg_tile_filter` checkerboard dithering removed; `sg_tile_valve` shares continuous brass-ring geometry; `sg_flower_bloom_flourish` plays `[120, 120, 140, 160, 200]` ms (`740 ms` total) bud-opening sequence with Reduced Motion instant bloom (`has_flourish=false` in `14_cards_reduced_motion_640x360.png`). |
| **Pixel Art #3 (P0):** Harsh octagonal UI borders & broken 9-slice stretch bands | `RM-9`, `RM-10` | **Resolved** | All 32 UI 9-slice surfaces re-rendered with 5 px storybook rounded corners and uniform stretch bands; `ui_btn_grow_*`, `ui_seed_note`, `ui_frame_completion`, `ui_frame_error`, and `ui_tab_*` show zero stair-step or smeared-dot artifacts at `640×360`. |
| **Pixel Art #4 (P1):** Standardize 24×24 icon family & retire `seed_sprout_motif` | `RM-12` | **Resolved** | All 15 icons unified to 1 px `INK`/`BARK` sel-out, 2-tone shading, and `iso4 < 10` (`ui_icon_remove` redesigned as crisp terracotta `×`, `grow` simplified, `light` anchored, `undo`/`reset`/`prev`/`next` shaded). `art/recipes/boot/` and `assets/art/boot/` (`seed_sprout_motif`) deleted from disk and exports. |
| **Pixel Art #5 (P1):** Elevate wordmark, app icon & boot splash | `RM-12` | **Resolved** | Chunky carved `208×32` `ui_wordmark_pocket_workshop` (no center-dot artifact) verified in `07_garden_shed_640x360.png`; rounded `64×64` `app_icon` (`7.6%` `WATER_LIGHT`) and morning workshop `256×144` `boot_splash` (`5.1%` `WATER_LIGHT`) verified in EXE/APK package audits. |
| **UI/UX #1 (P0):** Full-height Hero Garden (`312×328`) & exact integer scaling | `RM-10` | **Resolved** | Starter `4×3` Card 1 renders crisp `2×` (`64×64`) tiles (`01_cards_starter_2x_640x360.png`); Card 20 `7×7` renders exact `1×` (`32×32`) tiles (`02_cards_card20_1x_640x360.png`); right Workbench (`288×328`) houses a spacious `2×4` tray with `>= 4 px` gaps. |
| **UI/UX #2 (P0):** Pixelify Sans `"fl"` ligature & Garden Shed overlap/alignment | `RM-10` | **Resolved** | `FontVariation` disables `liga`/`clig` (`"flower"`, `"flat"`, `"filter"` all render cleanly across `01`, `02`, `05`, `06`, `09`, `15`). Audio sliders align at `116 px` label width; `SgShedToggle.STATE_WIDTH = 96 px` leaves `"Borderless"` unclipped (`07_garden_shed_640x360.png`). |
| **UI/UX #3 (P0):** Eliminate stock Godot chrome & leaked debug UI | `RM-10` | **Resolved** | Custom `px` `VScrollBar`/`HScrollBar`, slider, on/off toggle (`○`/`✓`), `ui_board_frame`, `ui_backdrop_desk`, `ui_postcard_row`, and `ui_stamp_locked` active; empty `PostcardsErrorQueueRow` hidden (`"No load issues to review."` gone); duplicate `ActiveTabMarker` removed. |
| **UI/UX #4 (P1):** Rebalance playfield, wire `SandboxPanel`/`Undo`/`Reset`, vignette postcards | `RM-10`, `RM-13` | **Resolved** | `SandboxPanel` green border active (`05_sandbox_640x360.png`); icon-backed `Undo`/`Reset` wired; `SeedNotePanel` tightened to `320×176` with `64×64` pictogram (`06_seed_note_hint_640x360.png`); all 20 Postcards use deterministic `96×64` `1:1` storybook templates (`single_flow`, `split_garden`, `crossroads`, `grand_bloom`) with aligned locked/unlocked text columns (`x = 108 px`) and clean 2-line `+30%` pseudo-l10n wrap (`09`, `10`, `11`, `15`). |
| **UI/UX #5 (P1):** Keyboard/focus ergonomics, shortcuts legend & destructive Reset CTA | `RM-10` | **Resolved** | `SgShedSlider` releases `KEY_UP`/`KEY_DOWN` for vertical traversal; `Space`/`Ctrl+Z` active in Sandbox; shortcuts legend visible in `07_garden_shed_640x360.png`; `ResetConfirmButton` styled with warm terracotta `DestructiveButton` (`08_garden_shed_reset_confirm_640x360.png`). |
| **Sound #1 (P0):** Rebalance loudness hierarchy & tame `invalid` / `pulse_hum` | `RM-11` | **Resolved (DSP)** | `invalid.wav` dropped to `-23.33 kLUFS` (Active RMS `-22.00 dBFS`); `pulse_hum.wav` dropped to `-26.50 dBFS RMS` (`-27.30 kLUFS`); celebratory cues sit on top (`bloom.wav` `-16.92 kLUFS`, `card_complete.wav` `-15.01 kLUFS`). Human listening pending. |
| **Sound #2 (P0):** Fix `garden_ambience.ogg` loop seam & `pulse_hum` start/stop clicks | `RM-11` | **Resolved (DSP)** | `garden_ambience.ogg` extended to `24.000 s` (`-23.48 dBFS RMS`, decoded seam `1.01x RMS step`, `>4 kHz` spike `-13.14 dB`); `pulse_hum.wav` extended to `2.000 s` zero-phase (`|x[0]|=0.00000`, seam `2.54x RMS step`) plus 30 ms fade-in/out tween in `AudioDirector`. Human listening pending. |
| **Sound #3 (P0):** Mobile-audible `300–3500 Hz` energy | `RM-11` | **Resolved (DSP)** | `synth_audio.py --verify` passes: `place.wav` `81.7%`, `ui_click.wav` `79.4%`, `invalid.wav` `94.7%`, `rotate.wav` `98.4%`, `valve_toggle.wav` `98.7%`, `bloom.wav` `100.0%`, `card_complete.wav` `95.1%` in mobile band. Real Android speaker test pending. |
| **Sound #4 (P1):** Organic acoustic-storybook synthesis | `RM-11` | **Resolved (DSP)** | Shared `_dc_block`, `_modal_hit`, `_soft_saturate`, `_mini_room`, and `_master_cue` primitives active; `bloom` and `card_complete` have distinct kalimba-bell vs harp-celesta + stamp timbres. Subjective warmth pending human listening. |
| **Sound #5 (P1):** Prevent `ui_click` double-triggering & DC offset | `RM-11` | **Resolved** | `ui_click` suppressed over dedicated gameplay cues/`invalid`; soft wood-lift cue wired to tile removal; all DC offsets `< 1e-4` (`valve_toggle.wav` `+1.02e-07`, `ui_click.wav` `+9.04e-06`). |

### 10.2 Newly Discovered `RM-14` Visual Observations (Out of Scope to Fix in Validation)

No runtime or asset files were mutated in `RM-14`. The following cross-screen observations were captured directly from fresh `640×360` OpenGL3 screenshots and tracked as `conductor-roadmap` follow-ups (`RM-17` for item 1, `RM-18` for items 2–5):

1. **`CompletionPostcardSavedLabel` collapses to `0 px` width (Medium — `04_cards_completion_640x360.png`, `14_cards_reduced_motion_640x360.png`):** In `games/signal_garden/ui/play_scene_builder.gd` (`_build_completion_panel`), `CompletionPostcardSavedLabel` sets both `clip_text = true` and `SIZE_SHRINK_END` with no `custom_minimum_size.x` beside `CompletionTitle`'s `SIZE_EXPAND_FILL`, so `"Postcard saved"` is invisible on the `640×360` completion panel even though `refresh_view()` populates its text.
2. **`StatusLabel` single-line ellipsis on unsolved Grow copy (Low):** When a player presses `Grow` on an unsolved card, the bottom `HeroGarden` strip (`296 px`, `max_lines_visible = 1`) clips `"Some flowers are still waiting for ..."` mid-sentence.
3. **Signal Labels upper badge covers source fixture on `2×` boards (Low — `13_cards_signal_labels_640x360.png`):** On Card 10 (`2×` scale) tick 1, the `Light` and `Water` badges avoid overlapping each other and stay inside the board, but the upper `Light` badge covers most of `sg_source_water` at `(2, 0)`.
4. **Garden Shed `Show signal labels` spacing (Low — `07_garden_shed_640x360.png`):** `"Show signal labels"` wraps cleanly onto 2 lines, pushing the `Display` section header slightly tight beneath it.
5. **Error Queue repetitive copy on multi-card failure (Low — `12_error_queue_640x360.png`):** When two cards fail to load, the summary line (`"2 cards could not be opened. You can keep playing the other cards."`) and per-entry detail line (`"This card could not be opened. You can keep playing the other cards."`) repeat similar wording; wrapping and queue controls themselves are clean.

### 10.3 Remaining Open / Deferred Items

- **Deferred art direction:** `RM-15` (evaluate expanding `WarmGardenPalette` from 20 → 24 colors and larger-tile art direction).
- **RM-13 Low debt:** `single_flow` postcard vignettes (`First sprout`, `Open valve`) display vertical default tile orientation between horizontal source and flower (`09_postcards_unlocked_640x360.png`).
- **New RM-14 follow-ups:** `RM-17` (restore `CompletionPostcardSavedLabel` visibility — item 1 above) and `RM-18` (grouped visual/copy polish — items 2–5 above).
- **Mandatory human-only signoffs (all explicitly `Not performed; pending`):**
  1. Human audio listening and feel across desktop speakers, headphones, and phone speakers.
  2. Five-tester external 15-minute playtest (`docs/PLAYTEST.md`).
  3. Physical Android 10+ (`arm64-v8a`) device QA on the fresh debug APK.
  4. Android release signing (out of scope for v0.1.0 debug APK).
  5. Release-owner approval to tag and publish `v0.1.0`.

