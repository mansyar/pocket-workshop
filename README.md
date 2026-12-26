# Pocket Workshop

Pocket Workshop is a cozy, all-ages pixel-art anthology of open-ended
tinkering toys built in Godot 4.8. Its MVP bench is **Signal Garden**: a
tile-based logic garden where players route Water and Light channels to make
flowers bloom.

> **Status: playable Signal Garden with the 20-card progression, seeded
> free-play Sandbox, local profile, Garden Shed settings, Postcards
> scrapbook, original synthesized audio kit, and final brand presentation.**
> The project boots directly into
> `res://games/signal_garden/ui/play_scene.tscn` with the shipped 20-card
> progression, final hints, postcard metadata, persistent progress/settings,
> the Postcards collection, four playable Sandbox seeds with saved layouts,
> eight original SFX cues with looping ambient and pulse-hum playback, and the
> final `px` wordmark, application icon, and boot splash; the foundation boot
> title card is retired. Version `0.1.0`, committed release notes, and the
> tag-driven release workflow are in place; see
> [Releases and manual checks](#releases-and-manual-checks) for downloads and
> the remaining human-only checks.

## What exists today

- A Godot 4.8 project with a 640×360 landscape viewport, Compatibility
  renderer, nearest-neighbour integer scaling, aspect-preserving letterboxing,
  a custom Storybook Garden Theme, and final `px` brand, gameplay, and UI art.
- A playable Signal Garden screen with a custom-drawn board, tile tray, HUD
  shell, tick-by-tick Grow playback, Seed Note hint overlay, playable
  Cards | Sandbox tabs, and a pure typed `SgPlayController` that owns the
  gameplay UI logic. Sandbox offers four seeds (Blank plot, Two brooks, Quiet
  corner, Crossroads), all eight tile types in free play, Clear/Undo, and
  deterministic Grow playback with no goals or card unlocks.
- The shipped 20-card schema-v1 progression under
  `games/signal_garden/data/cards/` with final externalized titles, goals, and
  one Seed Note hint per card, plus 20 matching postcard metadata files under
  `games/signal_garden/data/postcards/`, the pure Signal Garden core,
  card loader/validator, and the `SgPostcardDefinition` metadata loader.
- A small display-preferences core and runtime adapter: desktop starts in
  borderless fullscreen and `F11` / `Alt+Enter` toggles to a resizable
  1280×720 window on Windows; the chosen mode is saved in the local profile
  and restored on Windows startup, and the shortcuts are safe no-ops on
  Android and headless runs.
- A local, versioned player profile at `user://profile.json` (`schema_version:
  1`) owned by the headless-safe `ProfileStore` autoload: autosaves completed
  cards, unlocked postcards, last active card/mode, Sandbox seed and layout,
  and settings; unreadable or future-version files are preserved as
  `user://profile.json.bak` and recover to defaults. The Sandbox layout is
  saved, while card board layouts and mid-simulation ticks are not. Unchanged
  profile commits skip redundant disk writes, while explicit saves, reset
  actions, and recovery writes still write.
- An original synthesized audio kit under `assets/audio/`: eight 16-bit mono
  48 kHz SFX WAVs (`place`, `rotate`, `invalid`, `valve_toggle`, `pulse_hum`
  as a 2.0-second zero-phase loop, `bloom`, `card_complete`, `ui_click`) and a
  24.0-second looping OGG Vorbis ambient bed, regenerated offline by
  deterministic `tools/audio/synth_audio.py` (Python + numpy/scipy + ffmpeg,
  development-only; `--verify` DSP harness). The `AudioDirector` autoload plays
  one-shot cues on the `SFX` bus through a capped voice pool, loops the ambient
  bed at reduced gain on the `Ambient` bus, and runs a single looping
  `pulse_hum` with 30 ms fade-in/out only while signal playback is active; all
  follow the Master/SFX/Ambient controls and mute and degrade safely when
  assets or buses are missing.
- The Garden Shed settings page (always-visible nav button, `Esc`, and Android
  Back) with the final Pocket Workshop wordmark in its header, custom-drawn
  storybook sliders and toggles, persisted Master/SFX/Ambient volumes and
  mute, Reduced Motion and Signal Labels toggles, a Windows display mode
  toggle, a keyboard shortcuts legend (`Space`, `Ctrl+Z`, `H`, `Esc`,
  `F11`/`Alt+Enter`), and a warm terracotta confirmed Reset progress dialog.
  The audio controls apply live to the SFX cues, ambient bed, and pulse hum,
  and persist in the local profile. Confirmed Reset Progress returns Sandbox to
  Blank and Cards to Card 1 while keeping all settings.
- A 20-entry Postcards scrapbook in card order, unlocked by completing each
  linked card, with custom storybook scrollbar chrome and deterministic
  `96×64` `1:1` storybook vignette illustrations (`single_flow`,
  `split_garden`, `crossroads`, `grand_bloom`) plus title and one-line Big
  Idea; locked entries show a centered blank stamp silhouette with title and
  Big Idea hidden and aligned text columns.
- Bundled Pixelify Sans Regular (SIL OFL 1.1, with `liga`/`clig` disabled via
  `FontVariation` for crisp `"flower"`/`"flat"`/`"filter"` legibility) and
  original `px` art: refreshed final application icon (64x64), refreshed boot
  splash (256x144), carved 208x32 Pocket Workshop wordmark lockup, standardized
  24x24 UI icons (including distinct Garden Shed and Postcards nav icons),
  custom scrollbar/slider/toggle chrome, 20-colour warm garden morning palette,
  and the audited Signal Garden gameplay/UI art set. The obsolete foundation
  boot motif (`art/recipes/boot/`, `assets/art/boot/`) has been retired.
- A `gd-tools` 1.0.0 harness with 473 unit, scene, audio, brand, and contract
  tests and an 80% line / 70% branch coverage gate; the current suite passes
  at 92.7% lines and 83.5% branches.
- Windows Desktop release and Android debug export presets, verified locally;
  exports include runtime cards, theme, art (including the wordmark, icon, and
  splash), translations, and all nine audio assets, and exclude
  development-only addons, `tests/` (including card and postcard fixtures),
  `art/recipes/`, `tools/`, and Conductor files.
- A GitHub Actions CI workflow (`.github/workflows/ci.yml`) with `checks`,
  `windows-export`, and `android-export` jobs on pull requests and pushes to
  `main`; CI uploads the Windows executable and Android debug APK as build
  artifacts.
- A tag-driven release workflow (`.github/workflows/release.yml`) triggered
  only by pushed `v*` tags: it runs the same pinned checks before both platform
  exports, packages clearly named Windows x86_64 and Android debug APK assets,
  and creates or updates the GitHub Release with committed release notes and
  both assets using least-privilege permissions and rerun-safe uploads.

### Signal Garden playable preview

The play scene at `games/signal_garden/ui/play_scene.tscn` is the project's
main scene and boots directly into the first card, First sprout
(`card_01_first_sprout`):

- **Board and HUD:** a 640×360 single-screen Storybook layout split into a
  left Hero Garden (`312×328`) and right Workbench (`288×328`). The board uses
  exact integer scaling (`2×` `64×64` cells on 3×3/4×4 starter cards, `1×`
  `32×32` cells up to 7×7), framed alongside a unified card header (title,
  progress, previous/next card) and bottom status strip. The Workbench holds
  the goal/constraints card, a `2×4` tile tray (`>= 4 px` gaps), contextual
  controls, action row (`Grow`, icon-backed `Undo`/`Reset`, `Hint`), and
  navigation tabs. The board renders blocked cells, sources, flowers, locked
  tiles, placed tiles with rotation/state, selection highlights, and gentle
  invalid nudges.
- **Tile editing:** tap/click a tray tile and then a valid empty cell to
  place it; tap a placed tile to select it, then use the contextual Turn,
  Remove, valve Open/Close, and Filter Water/Light controls. Locked tiles and
  fixtures cannot be edited, and edits are disabled during playback.
- **Undo, Reset, and Seed Note:** Undo reverses recorded board mutations
  (bounded history), Reset restores the card's starting layout, and the Seed
  Note control opens the card's hint overlay (pausing active playback) with no
  cost or board mutation.
- **Grow and playback:** Grow validates the current board through
  `CardValidator` without resetting or mutating it, then plays the stored
  trace tick by tick with emissions, blocks, receptions, and blooms. Grow
  toggles Pause/Resume; after completion it replays from tick 1. Passing
  validation marks the card complete, unlocks its linked postcard, saves
  immediately, and shows an inline completion note with a Postcards action,
  and a Next card action that wraps through the 20 cards (`"Postcard saved"`
  label visibility tracked as `RM-17`); unmet targets, `keep_closed`, and
  `max_tiles` use gentle non-shaming copy.
- **Audio feedback:** original synthesized cues follow gameplay events -
  `place` on successful tile placement, `rotate` on successful rotation,
  `invalid` as a soft nudge on rejected placement, blocked cells, or failed
  board actions (not ordinary UI clicks), `valve_toggle` on valve open/close
  or filter switch (gates are pulse-driven, not player-toggled), `bloom` at
  most once per tick with blooms, and `card_complete` once when a card is
  newly completed (not on load,
  restore, or replay). `ui_click` plays on buttons, tabs, toggles, and
  navigation in play, Garden Shed, and Postcards but never on slider drags or
  timer ticks. The ambient bed loops across Cards, Sandbox, Postcards, and
  Garden Shed, while `pulse_hum` loops only during active playback and stops
  on pause, stop, completion, tab switch, or scene exit. Audio is
  supplementary: every cue has a visual counterpart, no information is
  audio-only, Reduced Motion keeps audio active, and all cues follow the
  Master/SFX/Ambient volume and mute settings.
- **Sandbox free play:** the Cards | Sandbox tabs switch between the 20-card
  progression and a goal-free garden without affecting card progress or
  boards. The Sandbox header shows the current seed's title and one-line note
  with large Previous seed and Next seed buttons that cycle four built-in
  seeds in wrapped order: **Blank plot → Two brooks → Quiet corner →
  Crossroads**. All eight tile types are freely placeable, turnable, and
  removable, with valve Open/Close, filter Water/Light, and Undo controls.
  **Clear** removes every placed tile including starter tiles while keeping
  fixed sources, flowers, and blocked cells; Undo restores the cleared tiles.
  Clearing an already-empty plot (blank or seeded) stops active playback if
  needed and shows the gentle clear-specific message "There are no tiles to
  clear." without adding an undo step. Grow plays the same deterministic bloom
  simulation with Pause/Resume and a gentle settled message, but Sandbox has
  no goals, hints, completion panel, or postcard unlocks. The seed and exact
  placed-tile layout (rotation, valve, and filter state in row-major order)
  autosave to the local profile and resume idle on launch when Sandbox was the
  last active mode. Switching tabs stops active playback while keeping each
  board as it was; leaving Cards for Sandbox also clears an open Seed Note
  hint centrally in the controller, so returning to Cards shows the hint
  closed.
- **Shell:** always-visible Cards | Sandbox tabs stop playback when switching,
  alongside always-visible Garden Shed and Postcards nav buttons. `Esc` opens
  the Garden Shed when no overlay is open, and Android Back closes the topmost
  overlay or opens the Garden Shed instead of quitting. The Garden Shed header
  displays the final Pocket Workshop wordmark at native 208x32 scale alongside
  the readable page title, while first launch still opens Card 1 directly with
  no wordmark gate.
- **Accessibility and input:** visible control equivalents plus keyboard
  accelerators on Cards (`Space` Grow/Pause/Resume, `Ctrl+Z` Undo, `H` Hint),
  `Esc` Garden Shed, visible keyboard focus, at least 44×44 logical-pixel
  discrete targets, generous board cell snap, and persisted Reduced Motion and
  Signal Labels toggles in the Garden Shed (both default off, applied live).
  Sandbox uses its visible Grow/Pause/Resume, Undo, Clear, seed, tray, and
  board controls with visible focus order. All eight tile types fit within the
  640x360 safe area with at least 44x44 tray targets even in the worst-case
  8-tile tray. Audio is supplementary to visual feedback and respects the
  persisted Master/SFX/Ambient volume and mute controls.

### Local profile, Garden Shed, and Postcards

- **Versioned profile:** the game keeps progress and settings locally in
  `user://profile.json` with `schema_version: 1`, top-level `settings` and
  `games.signal_garden` sections, and a `games.signal_garden.sandbox` section
  holding the active Sandbox seed and placed tiles. `ProfileStore` loads on
  startup headless-safe, autosaves every change atomically, and recovers
  missing, unreadable, malformed, or future-version files by starting from
  defaults; unreadable or future-version originals are kept as
  `user://profile.json.bak` before rewriting. Invalid settings fall back to
  defaults, unknown keys are ignored, and invalid, duplicate, out-of-bounds,
  fixture, or blocked Sandbox tiles are dropped during normalization; legacy
  or unknown Sandbox data falls back to Blank. The profile is local only.
  The Sandbox layout is saved, while card board layouts and mid-simulation
  ticks are not saved.
- **Resume:** first launch or Reset Progress lands on Card 1. Later launches
  reopen the last active mode (`cards` or `sandbox`). In Cards, the last valid
  active card is restored and every card starts from its initial board layout.
  In Sandbox, the saved seed and exact saved tile layout (including type,
  rotation, valve, and filter state) are restored, show the Sandbox tab, and
  resume idle; the saved card position is kept so switching back to Cards
  resumes that card (falling back to Card 1 if unknown). Switching cards or
  modes saves the last active position, and every Sandbox layout change
  autosaves immediately.
- **Garden Shed:** a custom storybook page reachable from every gameplay
  screen via its always-visible nav button, `Esc`, and Android Back (which
  backs out of the topmost overlay rather than quitting). It offers Master,
  SFX, and Ambient volume sliders plus Mute using custom `px` storybook
  sliders/toggles (with non-color `○`/`✓` cues), applied live to the `Master`,
  `SFX`, and `Ambient` audio buses and persisted; Reduced Motion and Signal
  Labels toggles with immediate effect; a Windows Borderless/Windowed display
  toggle that also follows `F11` / `Alt+Enter` and is applied at startup
  (hidden and a safe no-op on Android and headless runs); a visible keyboard
  shortcuts legend (`Space`, `Ctrl+Z`, `H`, `Esc`, `F11`/`Alt+Enter`); Reset
  Progress behind a warm terracotta confirmation dialog that clears solved
  cards, unlocked postcards, sandbox state, and last active position while
  keeping all settings, returning Sandbox to Blank and Cards to a fresh Card
  1; and Resume/Back actions that return to the same board state. The header
  shows the final Pocket Workshop wordmark at native 208x32 scale alongside
  the readable page title. The audio controls drive the original synthesized
  cue, ambient, and pulse-hum playback live.
- **Postcards scrapbook:** the Postcards page lists all 20 postcards in card
  order with a custom storybook `VScrollBar`. Completing a card unlocks its
  linked postcard by `postcard_id` and unlocks its scrapbook entry. Unlocked
  entries show a deterministic `96×64` `1:1` storybook vignette illustration
  keyed by `art_key` (`single_flow`, `split_garden`, `crossroads`,
  `grand_bloom`), plus the translated title and one-line Big Idea wrapped
  cleanly across up to two lines. Locked entries show a centered blank stamp
  (`ui_stamp_locked.png`) with title and Big Idea hidden and identical
  text-column alignment (`x = 108 px`). The page is reachable from the
  always-visible nav button and the completion panel, hides its error-queue
  banner when empty, and shows no percentages, counts, or grading.

### 20-card progression

`games/signal_garden/data/cards/` holds the shipped 20-card progression as
schema-v1 JSON files `card_01_first_sprout.json` … `card_20_grand_bloom.json`.
The play scene loads them through `SgPlayController.CARDS_DIR` and the
`discover_card_paths()` helper, which orders the zero-padded filenames
deterministically from card 1 to card 20 with zero load errors. Every card
starts unsolved and has a test-verified legal solution.

| # | Card file/id stem and title | Board | Focus / tiles | Constraints | Postcard Big Idea |
| --- | --- | --- | --- | --- | --- |
| 1 | `card_01_first_sprout` — First sprout | 4×3 | Straight; Water; place and turn one tile | — | A signal needs a clear path to reach its flower. |
| 2 | `card_02_little_turn` — Little turn | 3×2 | Elbow; Water; one corner | — | A turn can point a signal in a new direction. |
| 3 | `card_03_open_valve` — Open valve | 4×3 | Valve; open a closed valve | — | A valve holds a signal back until you open it. |
| 4 | `card_04_sunbeam_path` — Sunbeam path | 3×3 | Light channel; Straight/Elbow | — | Light travels its own path, just like water. |
| 5 | `card_05_share_the_water` — Share the water | 4×2 | Splitter; Water to two flowers | — | A splitter shares one signal between two paths. |
| 6 | `card_06_sun_and_rain` — Sun and rain | 5×2 | Water + Light into one flower | — | Some flowers need both water and light to bloom. |
| 7 | `card_07_pick_a_channel` — Pick a channel | 4×2 | Filter; pass one channel | — | A filter lets one kind of signal through. |
| 8 | `card_08_short_rest` — Short rest | 4×2 | Delay; pulse waits one tick | — | A delay gives a pulse a short rest before it moves on. |
| 9 | `card_09_overpass` — Overpass | 3×3 | Bridge; Water and Light paths cross | — | A bridge lets two paths cross without mixing. |
| 10 | `card_10_gate_and_key` — Gate and key | 4×3 | Gate; control pulse opens the way | — | A gate opens only while a pulse reaches its side. |
| 11 | `card_11_just_in_time` — Just in time | 6×4 | Delay + Gate timing | — | Timing matters: a delay can line up two pulses. |
| 12 | `card_12_quiet_companion` — Quiet companion | 5×3 | `keep_closed` flower | `keep_closed` | A gentle path can leave a sleepy flower undisturbed. |
| 13 | `card_13_sorted_stream` — Sorted stream | 5×2 | Filter + Bridge/Splitter; channels to different flowers | — | Filters sort signals so each flower gets what it needs. |
| 14 | `card_14_tidy_trail` — Tidy trail | 5×4 | Compact routing | `max_tiles` | A short path can be just as clever as a long one. |
| 15 | `card_15_color_guard` — Color guard | 5×2 | Filter protects a sleepy flower | `keep_closed` | Holding a signal back can protect a sleeping flower. |
| 16 | `card_16_round_and_round` — Round and round | 5×4 | Splitter + Delay + Bridge loop | — | A loop keeps a pulse moving round and round. |
| 17 | `card_17_double_duty` — Double duty | 5×4 | Splitter + Gate + sleepy flower | `keep_closed` | One signal can do two jobs on the way. |
| 18 | `card_18_crossed_wires` — Crossed wires | 6×5 | Bridge + Filter + Splitter; both channels crossing | — | Clean crossings keep two channels from mixing. |
| 19 | `card_19_clockwork_garden` — Clockwork garden | 6×5 | Delay + Gate + Splitter timed puzzle | `max_tiles` | Careful timing can open the way for a whole garden. |
| 20 | `card_20_grand_bloom` — Grand bloom | 7×7 | Capstone using all eight tile types | `keep_closed` | Small pieces, well arranged, can make a whole garden bloom. |

Together the set covers all eight tile types in both allowed and starting
tiles, both Water and Light channels, flowers needing Water, Light, or both,
`keep_closed` on cards 12, 15, 17, and 20, and `max_tiles` on cards 14 and 19.
Every card also has a `max_ticks` bound within 1–64.

Each card carries exactly one final, action-oriented Seed Note hint (`hint` in
the card JSON with a `text_key` such as `CARD_NN_HINT` and a valid
`SgPlayController.KNOWN_HINT_ICONS` icon). Hints are always available at no
cost, never affect completion, and pause active playback while the overlay is
open.

`games/signal_garden/data/postcards/` holds 20 matching schema-v1 postcard
metadata files (`postcard_01_first_sprout.json` …
`postcard_20_grand_bloom.json`). Each contains only `schema_version: 1`, `id`,
`title_key` (`POSTCARD_NN_TITLE`), `big_idea_key` (`POSTCARD_NN_BIG_IDEA`), and
`art_key` (a unique lowercase slug used to key runtime illustration
composition). Postcard IDs map one-to-one to card `postcard_id`s, with unique
titles and Big Ideas externalized in `common/i18n/sg_strings.csv`. The pure
typed `SgPostcardDefinition` loader parses dictionary, JSON, and file input
with structured errors. The in-game Postcards scrapbook consumes these files,
mapping each `art_key` deterministically to one of four `96×64` `1:1`
storybook vignette templates (`single_flow`, `split_garden`, `crossroads`,
`grand_bloom`) built from the audited `assets/art/sg/` sprite kit.

### Custom Theme and final px art

`common/ui/storybook_theme.tres` is the single custom Theme styling every
Control used in play (panels, buttons, tabs, slots, labels, Seed Note,
completion, error, and Sandbox frames) as well as the Garden Shed and
Postcards pages, using custom `px` scrollbars, sliders, toggles, destructive
buttons, and silhouette stamps with no stock Godot controls, default/hover/
pressed/focus/disabled states, Pixelify Sans typography (`liga`/`clig`
disabled via `FontVariation`), and seam-free 9-slice textures. Original `px`
recipes and rendered PNGs live under `art/recipes/{sg,ui,brand}/` and
`assets/art/{sg,ui,brand}/`:

- Gameplay art covers all eight tile types, Valve/Filter/Gate state variants,
  locked marker, blocked cell, Water/Light sources, Water/Light pulses,
  blocked puff, bloom glow, and layered flower cues (base stem, required
  channel badge, accumulated progress pips, bloomed flower, and bloom
  flourish).
- UI art covers storybook panels/frames, primary/secondary/Grow button states,
  tabs, tray slots, Seed Note, completion/error frames, and the icon set
  (Water, Light, Grow, Undo, Reset, Rotate, Remove, Hint, lock, previous/next,
  Cards, Sandbox, Garden Shed, Postcards).
- Final brand presentation covers the 208x32 Pocket Workshop wordmark lockup
  (`assets/art/ui/ui_wordmark_pocket_workshop.png`, shown in the Garden Shed
  header), the 64x64 final application icon (`assets/art/brand/app_icon.png`),
  and the 256x144 final boot splash (`assets/art/brand/boot_splash.png`),
  generated from `art/recipes/ui/ui_wordmark_pocket_workshop.px.json` and
  `art/recipes/brand/*.px.json`.

The RM-9 through RM-13 art, UI, and audio passes reworked gameplay sprite
readability, 5 px rounded seam-free 9-slice UI surfaces, Hero Garden (`312×328`)
+ Workbench (`288×328`) layout with integer board scaling, upgraded synthesized
audio (`24.0 s` ambient loop, `2.0 s` zero-phase `pulse_hum`), standardized all
15 `24×24` UI icons, refreshed the carved wordmark, app icon, and boot splash,
retired the obsolete boot motif (`art/recipes/boot/`, `assets/art/boot/`), and
introduced deterministic `96×64` storybook postcard vignettes. All art uses the
central warm-garden-morning palette and is rendered nearest-neighbour;
essential text is never baked into art except the wordmark lockup, while the
Garden Shed keeps its readable page title.

### Localization and copy

All player-facing text — UI labels, status/completion copy, error/result
copy, block reasons, constraint labels, the Sandbox seed titles and one-line
notes, Clear and Previous/Next seed actions, the 20 cards' title/goal/hint
copy, and postcard title/Big Idea copy (`CARD_NN_TITLE`, `CARD_NN_GOAL`,
`CARD_NN_HINT`, `POSTCARD_NN_TITLE`, `POSTCARD_NN_BIG_IDEA`) — resolves from
Godot translation keys in `common/i18n/sg_strings.csv` compiled to
`common/i18n/sg_strings.en.translation` (the only registered translation
resource). No visible string is hardcoded in scenes, scripts, or data files.

### Signal Garden headless core

Under `games/signal_garden/core/`, the project includes a pure, typed
GDScript gameplay core with no scenes, autoloads, network, persistence, or
randomness:

- **Typed model and tile geometry:** Water/Light channel masks, N/E/S/W
  directions, all eight tile types (Straight, Elbow, Splitter, Bridge, Valve,
  Delay, Filter, Gate), 0–3 clockwise rotations, and 1–12 rectangular board
  dimensions with a default 7×7 board.
- **Board state (`BoardState`):** blocked cells, fixed sources and flowers,
  locked and editable tiles, allowed tile types, per-tile valve/filter state,
  edit operations (place, rotate, remove, toggle valve, set filter channel),
  reset and copy, and unlocked tile count.
- **Deterministic simulation (`SgSimulation`):** synchronous tick simulation
  with one pulse per source per configured side on tick 1, one-tick-per-edge
  propagation, channel masks, flower accumulation and bloom, all eight tile
  rules, structured block reasons (`empty`, `blocked cell`, `no port`,
  `closed valve`, `filtered`, `gate closed`), a tick cap of `max_ticks`
  (default 64, card-overridable), quiescent early stop, and no mutation of
  board state. Runs return a structured trace and summary of ticks, events,
  stop reason, and flower states.
- **Card schema v1 and loader (`SgCardDefinition`):** JSON card files live
  under `games/signal_garden/data/cards/` and use schema version 1 with fields
  `schema_version`, `id`, `title_key`, `goal_key`, `hint` (`text_key`, `icon`),
  `postcard_id`, `board` (`width`, `height`, `blocked`, `sources`, `flowers`,
  `initial_tiles`), `allowed_tiles`, and `bloom_targets`, plus optional
  `keep_closed`, `max_tiles`, and `max_ticks`. Coordinates are 0-based
  `{ "x", "y" }` objects; channel, direction, and tile type values are
  lower-case strings. The loader parses JSON into typed definitions with strict
  typed structured errors and a board factory.
- **Card validator (`CardValidator`):** runs a clean tick-1 simulation against
  the supplied card board without mutating or resetting it (preserving player
  edits) and returns structured failures for missing blooms, `keep_closed`
  flowers that bloomed, `max_tiles` exceeded (counting unlocked tiles only,
  excluding locked tiles), disallowed tile types, and board/card layout
  mismatches, together with the simulation result and unlocked tile count.
- **Postcard metadata schema v1 and loader (`SgPostcardDefinition`):** JSON
  postcard files under `games/signal_garden/data/postcards/` use
  `schema_version` 1 with exactly `id`, `title_key`, `big_idea_key`, and
  `art_key` (a lowercase slug matching `^[a-z0-9_]+$`). The pure typed loader
  provides `parse_dictionary`, `parse_json`, and `load_file` entry points and
  returns structured errors (`MALFORMED_JSON`, `NON_OBJECT_ROOT`, `FILE_ERROR`,
  `WRONG_SCHEMA_VERSION`, `MISSING_KEY`, `UNKNOWN_KEY`, `WRONG_TYPE`,
  `INVALID_VALUE`) without crashing; JSON integer-valued numbers are normalized
  like the card loader.
- **Sandbox presets and layout (`SgSandboxPresets`, `SgSandboxState`):** four
  built-in 7×7 Sandbox presets (`blank`, `two_brooks`, `quiet_corner`,
  `crossroads`) with fixed sources, flowers, blocked cells, optional starter
  tiles, all eight tile types allowed, and wrapped next/previous lookups; a
  pure `{seed, tiles}` layout schema that normalizes deterministic row-major
  tiles (`x`, `y`, `type`, `rotation`, `valve_open`, `filter_channel`),
  drops invalid/duplicate/fixture/out-of-bounds/blocked entries, and falls
  back to Blank for legacy or unknown data.
- **Test-only fixture cards and postcards:** `tests/fixtures/cards/` and
  `tests/fixtures/postcards/` hold schema version 1 fixtures for development
  and tests only, including integrated loader → board → simulation → validation
  tests and one postcard fixture per loader error class. They are excluded
  from Windows and Android exports by the `tests/*` export filter.

## Requirements

- **Godot 4.8 stable** (standard build, no .NET required) with `godot` on
  your `PATH`.
- **`gd-tools` 1.0.0** for tests, coverage, lint, and formatting, running on
  **Python 3.13**. Install the pinned dev harness from PyPI:

  ```bash
  python -m pip install gd-tools-cli==1.0.0
  ```

  The `gd-tools-cli` 1.0.0 distribution provides the `gd-tools` command and
  pulls in `gdtoolkit` 4.8.0 for `gdlint` and `gdformat`.
- **Windows export:** standard Godot 4.8 export templates installed under
  `%APPDATA%\Godot\export_templates\4.8.stable`.
- **Android export:** JDK 21, Android SDK with platform 36, build-tools
  36.1.0, NDK 29.0.14206865, and CMake 3.22.1 (as used by the Godot 4.8
  Gradle build), plus a local debug keystore configured in Godot's editor
  settings. No release signing keys are needed.

## Setup and commands

Run `gd-tools doctor --fix` after cloning to restore the committed gd-tools
scaffolding and managed addons. Run all commands from the repository root.

| Task | Command |
| --- | --- |
| Setup (fresh clone) | `gd-tools doctor --fix` |
| Run the game | `godot --path .` |
| Run tests | `gd-tools test` |
| Coverage gate | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` |
| Lint | `gd-tools lint` |
| Format | `gd-tools format` |
| Check formatting | `gd-tools format --check` |
| Typecheck / import | `godot --headless --path . --import` |
| Headless smoke boot | `godot --headless --path . --quit-after 2` |
| Windows release build | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` |
| Android debug build | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` |

On a fresh clone, create the export output directories before the first local
export; Godot does not create them automatically:

```bash
mkdir -p build/windows build/android
```

```powershell
New-Item -ItemType Directory -Force build/windows, build/android
```

Open the editor with `godot -e --path .`. Before committing, run the combined
gate:

```bash
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

## Verification

- **Automated gate:** the combined command above passes with format and lint
  clean, 473 tests passing, and 92.7% line coverage / 83.5% branch coverage
  against the 80% / 70% gate, plus `python tools/audio/synth_audio.py --verify`
  passing all DSP checks. `tests/test_sg_cards.gd` is the content contract
  suite for the 20-card inventory/order, schema, progression coverage,
  legal-edit solvability, copy rules, and postcard links, while
  `tests/test_sg_postcard_definition.gd` covers the postcard loader and its
  fixtures. Additional suites cover the profile schema/state/store, Sandbox
  presets and layout normalization, controller/scene Sandbox flows, copy
  audits, the audio director and audio kit (format, loop, peak, and wiring
  contracts), brand presentation, display shortcuts, Garden Shed page, and
  Postcards page and illustration composition. The presentation glue scripts
  `games/signal_garden/ui/play_scene.gd` and `board_view.gd` are excluded from
  coverage, while `games/signal_garden/ui/play_controller.gd` and the pure
  `games/signal_garden/core/` rules remain measured.
- **Headless smoke:** `godot --headless --path . --quit-after 2` boots the
  main play scene and exits 0 with no script, import, or layout warnings (only
  Godot's forced-quit cleanup messages appear).
- **Exports:** both the Windows Desktop release and Android debug presets
  include runtime cards, postcards, theme, art (including the final wordmark,
  application icon, and boot splash), translations, and all nine audio assets,
  and exclude `addons/gd-tools-*`, `tests/*` (including fixtures),
  `art/recipes/*`, `tools/*`, and `conductor/*`. Fresh local exports
  (2026-12-26) produce `build/windows/PocketWorkshop.exe` (`105,474,424` bytes)
  and `build/android/PocketWorkshop-debug.apk` (`78,893,196` bytes).
- **CI:** `.github/workflows/ci.yml` runs `checks` (format, lint, tests with
  coverage gate, headless import, smoke boot), `windows-export`, and
  `android-export` jobs on pull requests and pushes to `main`.
- **Release workflow:** `.github/workflows/release.yml` runs the same pinned
  checks on pushed `v*` tags before the Windows release zip and Android debug
  APK jobs, then publishes both assets to a GitHub Release; see
  [docs/RELEASE.md](docs/RELEASE.md) and [docs/releases/v0.1.0.md](docs/releases/v0.1.0.md).
- **Manual spot-checks:** Windows visual/layout states were reviewed at
  640×360 (Cards with an 8-tile tray, Sandbox, Garden Shed with wordmark,
  Postcards, and the final icon/splash), the audio kit was measured for
  format, duration, peak, RMS, and no clipping, and the Android debug APK
  launched and rendered on an available AVD emulator (host GPU). Human
  listening/feel review of the audio kit remains a manual follow-up before MVP
  sign-off; scripted emulator touch input and physical Android device QA were
  not performed, and physical-device QA remains covered by the workflow manual
  exception recorded in the track evidence.

## Releases and manual checks

Published builds are attached to GitHub Releases at
<https://github.com/mansyar/pocket-workshop/releases>. The current v0.1.0
release ships two assets:

- `PocketWorkshop-v0.1.0-windows-x86_64.zip` — extract and run
  `PocketWorkshop.exe` (the zip also contains `README.md`, `CHANGELOG.md`,
  `CREDITS.md`, and `RELEASE_NOTES.md`).
- `PocketWorkshop-v0.1.0-android-arm64-debug.apk` — debug-signed Android 10+
  arm64 APK for sideload testing only.

The game is offline, has no accounts or telemetry, and ships an English-only
UI. See [docs/releases/v0.1.0.md](docs/releases/v0.1.0.md) for install notes,
save compatibility, and the release summary.

Releases are manual version-tag publications. A release owner pushes a
`vMAJOR.MINOR.PATCH` tag (for example `git tag v0.1.0` then
`git push origin v0.1.0`) after confirming CI is green, `project.godot` version
matches the tag, `CHANGELOG.md` has a dated section, and
`docs/releases/<tag>.md` exists. The tag-only
`.github/workflows/release.yml` workflow then runs the checks, builds both
assets, and creates or updates the GitHub Release with those assets and the
committed notes. The local build and export commands under
[Setup and commands](#setup-and-commands) remain valid for development builds.
`docs/RELEASE.md` records the release checklist and rollback guidance.

The following human-only checks are still pending and are not claimed as
passed by the automated gates or release workflow:

- Human audio listening/feel review of the SFX cues, ambient loop, and pulse
  hum.
- The five-tester external playtest in
  [docs/PLAYTEST.md](docs/PLAYTEST.md) (all five tester slots are blank).
- Physical Android 10 or newer arm64 device QA (the debug APK was only
  launched on an available emulator during development; scripted touch and
  physical-device checks were not performed).
- Android release signing (only a debug-signed APK is produced; no release
  signing keys are committed or configured).
- Release owner approval to tag and publish the release.

## Platform notes

- **Display:** the game renders to a 640×360 internal viewport with
  nearest-neighbour integer scaling and aspect-preserving letterboxing.
- **Windows:** starts in borderless fullscreen (`WINDOW_MODE_FULLSCREEN`,
  `display/window/size/mode=3`). `F11` or `Alt+Enter` toggles between
  borderless fullscreen and a resizable 1280×720 window. The chosen mode is
  saved in the local profile and restored on startup, and the same toggle is
  available in the Garden Shed on Windows.
- **Android:** Android 10+ (API 29), `arm64-v8a`, landscape, immersive mode.
  The system Back button closes the topmost overlay or opens the Garden Shed
  instead of quitting. The fullscreen shortcuts and display toggle are hidden
  or safe no-ops on Android, as on headless runs. Application ID:
  `com.mansyar.pocketworkshop`.
- **Build outputs:** exports are written under `build/`, which is gitignored.
  The Android debug APK is signed with the local debug keystore; keystore
  paths and passwords are never committed.
- **Runtime:** fully offline. The game makes no network calls and keeps
  progress, the saved Sandbox layout, and settings only in the local
  `user://profile.json` profile (with a `.bak` recovery copy when an unreadable
  or future-version file must be preserved). There are no accounts, analytics,
  ads, or telemetry. The original synthesized SFX, ambient loop, and pulse hum
  ship in `assets/audio/` and play through the `SFX` and `Ambient` buses; the
  regenerable synthesis script lives under development-only `tools/audio/`.

## Project layout

Top-level files and directories:

```
.gitattributes          # enforces LF line endings for GDScript and rc files
.github/workflows/ci.yml # GitHub Actions checks and platform export jobs
.github/workflows/release.yml # Tag-triggered checks, exports, and GitHub Release publishing
.gitignore              # ignores .conductor/, .godot/, build/, .gd-tools/
AGENTS.md               # agent instructions and Conductor entry point
CHANGELOG.md            # notable changes (Keep a Changelog style)
CREDITS.md              # asset, font, and tool attribution
LICENSE                 # MIT License (source code)
LICENSE-ASSETS          # CC BY 4.0 (original project assets)
README.md               # this file
addons/                 # managed gd-tools Godot addons
art/recipes/brand/      # brand px source recipes (final app icon, boot splash)
art/recipes/sg/         # gameplay px source recipes (tiles, flowers, effects)
art/recipes/ui/         # Storybook UI px source recipes (panels, buttons, tabs, icons, wordmark)
assets/art/brand/       # final application icon and boot splash renders
assets/audio/           # original synthesized SFX WAVs and looping ambient OGG
assets/art/sg/          # rendered gameplay art, sheets, and metadata
assets/art/ui/          # rendered Storybook UI art including the wordmark
assets/                 # bundled font, OFL text, brand/palette art, and px renders
autoload/               # runtime autoloads (ProfileStore, DisplayAdapter, AudioDirector)
build/                  # local export outputs (ignored; create before export)
common/i18n/            # sg_strings.csv and compiled translation resource
common/ui/              # storybook_theme.tres and warm garden palette
common/core/            # shared display-preferences and profile-schema logic
conductor/              # project context, specs, plans, workflow, evidence
docs/PLAYTEST.md        # 15-minute five-tester external playtest protocol
docs/RELEASE.md         # release checklist, pending manual signoffs, rollback guidance
docs/releases/v0.1.0.md # committed v0.1.0 release notes
export_presets.cfg      # Windows Desktop release and Android debug presets
games/signal_garden/core/ # pure headless core, loaders, sandbox presets/layout, profile state
games/signal_garden/ui/ # play controller, board view, play scene, Garden Shed, Postcards
games/signal_garden/data/cards/ # 20 schema-v1 card definitions
games/signal_garden/data/postcards/ # 20 schema-v1 postcard metadata files
gd-tools.toml           # gd-tools test, coverage, lint, and format config
gdformatrc, gdlintrc    # formatter and linter configuration
project.godot           # Godot 4.8 project settings and main scene
tests/                  # gd-tools native test suites
tests/fixtures/cards/   # test-only card fixtures (excluded from exports)
tests/fixtures/postcards/ # test-only postcard loader fixtures (excluded from exports)
tools/audio/            # development-only deterministic audio synthesis and measurements
```

`build/` is never committed. On a fresh clone, create the `build/windows` and
`build/android` directories before the first local export as noted under
[Setup and commands](#setup-and-commands); GitHub Actions CI
(`.github/workflows/ci.yml`) creates them and runs the checks and both exports
from a clean checkout, uploading the Windows executable and Android debug APK
as workflow artifacts. `.github/workflows/release.yml` packages those platform
builds into clearly named release assets on pushed `v*` tags and publishes
them with `docs/releases/<tag>.md`.

## Credits and licensing

- **Source code:** MIT License; see [LICENSE](LICENSE).
- **Original assets** (px recipes, rendered PNG art, translation strings, and
  original audio assets): Creative Commons Attribution 4.0 International
  (CC BY 4.0); see [LICENSE-ASSETS](LICENSE-ASSETS).
- **Pixelify Sans Regular:** third-party font under the SIL Open Font License
  1.1; license text at [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
- **Attribution and provenance:** see [CREDITS.md](CREDITS.md) and
  [CHANGELOG.md](CHANGELOG.md).

## Deferred and out of scope

v0.1.0 ships the complete Signal Garden MVP: the 20-card progression, seeded
free-play Sandbox with four presets and saved layouts, local versioned profile
and resume (with `.bak` recovery and skip of unchanged disk writes), Garden
Shed settings, the Postcards scrapbook, the original synthesized audio kit with
cue/ambient/pulse-hum playback, the final `px` brand wordmark, application
icon, and boot splash, and the tag-driven release workflow with v0.1.0 release
notes.

Deferred and out of scope for this MVP:

- The Workshop room/shelf/hub shell, additional playable benches, and further
  card, hint, or balance tuning.
- Store distribution, Android release signing, accounts, online features,
  analytics, telemetry, and non-English localizations.
- The pending human-only checks listed under
  [Releases and manual checks](#releases-and-manual-checks); these remain open
  follow-ups and are tracked in [docs/RELEASE.md](docs/RELEASE.md) and
  [docs/PLAYTEST.md](docs/PLAYTEST.md).

Development process and quality gates are described in
[conductor/workflow.md](conductor/workflow.md); product scope is in
[conductor/product.md](conductor/product.md).
