# Changelog

All notable changes to Pocket Workshop are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.0] - 2026-12-22

### Changed

#### RM-14 - 2026-12-26: Post-redesign automated validation, visual matrix, and doc reconciliation

- **Automated gates & package audit (`docs/RELEASE.md`):** validated integrated
  `main` (`38ceb6d`) across format/lint, `473/473` tests (`92.7%` line /
  `83.5%` branch coverage), `python tools/audio/synth_audio.py --verify`,
  console Godot import/smoke boot, and fresh Windows release
  (`105,474,424` bytes) and Android debug (`78,893,196` bytes) exports with
  SHA-256 hashes and package inclusion/exclusion audits; all five human-only
  signoff rows remain `Not performed; pending`.
- **Cross-screen `640×360` visual matrix & evaluation addendum
  (`docs/ART_SOUND_EVALUATION.md`):** captured and directly inspected 15 fresh
  OpenGL3 `640×360` screenshots across Cards (`2×` starter & `1×` Card 20),
  playback, completion, Sandbox, Seed Note, Garden Shed, Reset confirm,
  Postcards (unlocked, mixed locked/unlocked, scrolled `grand_bloom`, `+30%`
  pseudo-l10n), Error Queue, Signal Labels, and Reduced Motion; appended the
  dated post-RM-9..RM-13 closure addendum and logged five out-of-scope UI
  observations (notably `CompletionPostcardSavedLabel` collapsing to `0 px`
  width on `CompletionPanel`) as roadmap follow-ups (`RM-17` and `RM-18`).
- **Doc reconciliation (`README.md`, `docs/releases/v0.1.0.md`):** updated
  stale pre-redesign test counts (`473`), coverage (`92.7%`/`83.5%`),
  `24.0-second` ambient / `2.0-second` `pulse_hum` loop durations, Hero Garden
  + Workbench layout, deterministic `96×64` postcard vignettes, refreshed brand
  art, retired `seed_sprout_motif`, and fresh artifact sizes/hashes without
  altering any runtime code, assets, or save schema.

#### RM-13 - 2026-12-26: Deterministic 96x64 storybook postcard vignettes

- **Deterministic storybook vignette templates (`games/signal_garden/ui/postcard_illustration.gd`):**
  replaced hash-scattered sticker heaps, fractional scaling, and random flips
  with four named templates (`single_flow`, `split_garden`, `crossroads`,
  `grand_bloom`) on a `96×64` `TEXTURE_FILTER_NEAREST` canvas framed by a
  `CREAM` paper mat, `CREAM_SHADOW` ground band, and `1 px` `BARK` border.
  All 20 `art_key`s map deterministically at `1:1` (`32×32`) scale with
  integer coordinates, explicit painter's order, and `sg_flower_base` layered
  beneath every `sg_flower_required`/`sg_flower_accumulated` overlay.
- **Postcards row alignment & contract tests (`postcards_page*.gd`, `tests/`):**
  widened `EntryIllustration` and `LockedStamp` to `Vector2(96, 64)` with
  `ui_stamp_locked.png` centered at `(24, 8)` so locked and unlocked rows
  share identical text-column alignment (`x = 108 px`) and clean 2-line wrap /
  ellipsis at `+30%` text expansion; updated
  `tests/test_sg_postcard_illustration.gd` and `tests/test_sg_postcards_page.gd`.

#### RM-12 - 2026-12-26: Standardized 24x24 icon family, refreshed brand art, and retired boot motif

- **Standardized 24×24 UI icons (`art/recipes/ui/ui_icon_*.px.json`, `assets/art/ui/`):**
  reworked all 15 icons to one Warm Garden Morning storybook style with 1 px
  `INK`/`BARK` sel-out outlines, top-left 2-tone shading, binary alpha, and
  `iso4 < 10` (bold rounded terracotta `×` for `remove`, simplified `grow`,
  clean border margins on `rotate`, `BARK`-anchored rays on `light`, 1 px
  `water` sel-out, and shaded `undo`/`reset`/`prev`/`next`).
- **Refreshed brand art (`ui_wordmark_pocket_workshop`, `app_icon`, `boot_splash`):**
  rebuilt the `208×32` wordmark with carved cream/gold pixel lettering and clean
  word spacing (removing the center-dot artifact), updated `app_icon` (`64×64`,
  transparent corners, `WATER_LIGHT` `7.6%`) to a rounded sunlit garden badge,
  and refreshed `boot_splash` (`256×144`, opaque, `WATER_LIGHT` `5.1%`) with a
  morning workshop/garden scene carrying the exact wordmark pixels at `(24, 14)`.
- **Retired orphaned boot motif & added hygiene contracts:** deleted
  `seed_sprout_motif` (`.px.json`, `.png`, `.png.import`), updated
  `tests/test_brand_presentation.gd` and `CREDITS.md`, and added
  `tests/test_sg_icon_brand_hygiene.gd` guarding all 15 icons, 3 brand assets,
  and retired motif removal.

#### RM-11 - 2026-12-26: Synthesized audio kit upgrade and runtime cue polish

- **Balanced, mobile-audible audio kit (`tools/audio/synth_audio.py`, `assets/audio/`):**
  added shared DSP primitives (`_dc_block`, `_modal_hit`, `_soft_saturate`,
  `_mini_room`, `_master_cue`) and a `--verify` harness; regenerated all eight
  WAV cues with Active RMS mastering targets, DC offset `< 1e-4`, `>= 50%`
  energy in `300–3500 Hz` on interaction cues, and a `2.000 s` zero-phase
  `pulse_hum.wav` loop, plus a `24.0 s` seamless `garden_ambience.ogg` loop
  (`-q:a 5 -fflags +bitexact`, mono 48 kHz).
- **Runtime cue polish (`autoload/audio_director.gd`, `games/signal_garden/ui/`):**
  added a 30 ms fade-in/out tween on `pulse_hum` start/stop with safe rapid
  toggling and immediate `_exit_tree()` cleanup; added optional backwards-compatible
  `volume_db`/`pitch_scale` overrides on `play_cue()` with voice-pool reset;
  suppressed double-fired `ui_click` over dedicated gameplay cues and `invalid`
  responses; and added a soft wood-lift cue (`ui_click` at `-3.0 dB`, `0.82`
  pitch) on successful tile removal.
- **Pending manual check:** subjective human audio listening on desktop
  speakers, headphones, and Android phone speakers remains pending (see
  `conductor/workflow.md` and `docs/RELEASE.md`).

#### RM-10 + RM-16 - 2026-12-25: Hero-board 640x360 play UI redesign and bloom flourish timing

- **Typography & UI chrome foundation (`common/ui/storybook_theme.tres`, `assets/art/ui/`):**
  wrapped `PixelifySans-Regular.ttf` in a `FontVariation` disabling OpenType
  `liga`/`clig` features so `"flowers"`, `"flat"`, and `"filter"` render
  distinctly without the `"A"` ligature glyph; added palette-only binary-alpha
  `px` assets for `VScrollBar`/`HScrollBar`, slider track/fill/thumb, on/off
  toggles (with non-color `○`/`✓` cues), `DestructiveButton` states,
  `ui_board_frame`, `ui_backdrop_desk`, `ui_postcard_row`, and
  `ui_stamp_locked`.
- **Integer hero-board scaling & RM-16 bloom flourish (`board_view*.gd`):**
  computed exact integer cell scales (`2×` `64×64` for 3×3/4×4 grids, `1×`
  `32×32` for 5×5-7×7 grids) inside the hero plot, replaced procedural frame
  drawing with `ui_board_frame` / `ui_sandbox_frame`, and updated bloom
  flourish playback to honor per-frame durations `[120, 120, 140, 160, 200]` ms
  (`740 ms` total) synced to `sg_flower_bloom_flourish.sheet.json` while
  keeping Reduced Motion instant-bloom.
- **640×360 Option A Hero Garden & Workbench (`play_scene*.gd`):** rebuilt the
  playfield around a left Hero Garden (`312×328`) with unified `Prev`/`Next`
  header and bottom status strip plus a right Workbench (`288×328`) featuring a
  2×4 tile tray (`<= 4` tiles centered on 1 row, `>= 4 px` gaps), `SandboxPanel`
  switching, icon-backed `Undo`/`Reset`, removed duplicate `ActiveTabMarker`,
  enabled `Space`/`Ctrl+Z` in Sandbox mode, tightened `SeedNotePanel` to
  `320×176` with a `64×64` pictogram, and wrapped `ErrorDetailLabel` across 2
  lines.
- **Garden Shed & Postcards chrome (`garden_shed_*.gd`, `postcards_page*.gd`):**
  aligned audio slider labels (`116 px` min width, `clip_text` + tooltip),
  widened `SgShedToggle.STATE_WIDTH` to `96 px` with `8 px` gap, replaced raw
  `draw_rect`/`draw_arc` widgets with the new `px` textures and hover/focus
  rings, freed `KEY_UP`/`KEY_DOWN` in `SgShedSlider` for vertical focus
  traversal, added the keyboard shortcuts legend (`SG_SHED_SHORTCUTS_LEGEND`),
  decluttered the Garden Shed header, raised dimmer opacity to `0.70`, styled
  `ResetConfirmButton` with `DestructiveButton`, hid empty
  `PostcardsErrorQueueRow`, and enabled 2-line `EntryBigIdea` wrapping so 3
  full postcard rows fit cleanly.

#### RM-9 - 2026-12-23: Signal Garden pixel-art readability, bloom animation, and 9-slice rework

- **Phase 1 gameplay readability and bloom animation:** `px` recipes and renders
  for `sg_source_light`, `sg_tile_gate`, `sg_tile_filter`, and the flower set
  (`sg_flower_base`, `sg_flower_accumulated`, `sg_flower_bloomed`) sharpen
  board state readability while staying palette-only and binary-alpha; the
  bud-anticipation `sg_flower_bloom_flourish` sheet adds a 5-frame sequence
  with `[120, 120, 140, 160, 200]` ms recipe timing (`crack` 120,
  `open_overshoot` 140, `settle` 160, `sparkle` 200 ms on frames 1-4; `px 1.4`
  cannot set frame 0 `id`/`duration`, while `timeline.total_ms` is `620` ms).
- **Phase 2 remaining tiles, VFX, and markers:** `px` recipes and renders for
  the remaining tile set (`sg_tile_straight`, `sg_tile_elbow`,
  `sg_tile_splitter`, `sg_tile_bridge`, `sg_tile_delay`, `sg_tile_valve`) and
  VFX/markers (`sg_pulse_light`, `sg_bloom_glow`, `sg_blocked_puff`,
  `sg_locked_marker`, `sg_blocked_cell`) complete the readability pass.
- **Phase 3 seam-free UI 9-slice surfaces:** all 32 Storybook Garden UI 9-slice
  textures (`ui_panel_storybook`, tray, card header, seed note, completion,
  error, sandbox frame, primary/secondary/grow buttons, tabs, and slots) were
  re-rendered from their `px` recipes with soft 5px storybook rounded corners,
  corner-confined leaf/gold vine or flower ornaments, uniform horizontal and
  vertical stretch bands, flat single-color centers, and binary-alpha
  palette-only output; the baked Grow medallion, state counts, and minimum
  44x44 sizes are preserved.
- **Theme and contract alignment:** `common/ui/storybook_theme.tres` now uses
  `12px` 9-slice margins for every `ui_panel_storybook` stylebox (Panel,
  PanelContainer, StorybookPanel, TabContainer panel, TooltipPanel) and keeps
  all other theme styles, colors, fonts, and content margins unchanged; new
  `tests/test_sg_ui_9slice_contract.gd` and updated theme/art contracts guard
  stretch uniformity, corner-only ornaments, state counts/sizes, and palette
  determinism.

### Added

#### RM-8 — 2026-12-22: MVP thin shell contracts, QA sweep, and v0.1.0 release automation

- **Thin MVP shell contracts:** a pure typed bench registry entry for Signal
  Garden (bench id, localized title key, main scene path, profile section, and
  package identity) resolves without loading scenes or player data, and a
  postcard-completion hook fires once per newly completed card without firing
  on load, restore, or replay. No workshop room, shelf, hub, or new shell
  screen was added.
- **Profile write skip:** `ProfileStore._commit_candidate` now skips the atomic
  disk write when the serialized profile equals the last saved content, while
  explicit `save_profile()`, change signals, `.bak` recovery, and atomic save
  behavior remain intact.
- **Distinct Garden Shed and Postcards nav icons:** original 24x24
  palette-only binary-alpha `px` recipes and renders replace the reused
  `ui_icon_grow`/`ui_icon_cards` icons for those destinations, with CREDITS
  and art/theme/scene contract tests updated.
- **Load-error queue, modal focus, and StatusRow layout:** multiple card and
  postcard load errors are queued so each can be viewed in order with an
  explicit empty state; overlays move focus inside on open and return it to
  the invoking control or default on close, `Esc`, and Android Back; and the
  StatusRow contextual button stays inside the 640x360 safe area for long
  localized labels.
- **F7 UI modularization and lint debt:** cohesive helper modules were
  extracted from `play_scene.gd`, `play_controller.gd`, `board_view.gd`,
  `garden_shed_page.gd`, and `postcards_page.gd`; production UI scripts no
  longer carry file-level `max-file-lines` or `max-returns` suppressions, and
  only documented public API facades keep a minimal `max-public-methods`
  suppression.
- **QA sweep and playtest/release docs:** automated QA covers all 20 card
  solutions, 20 postcard unlocks, four Sandbox seeds, profile save/recovery,
  settings/audio wiring, copy/accessibility, and both exports; committed
  `docs/PLAYTEST.md` provides the 15-minute five-tester protocol and
  `docs/RELEASE.md` the release checklist, save compatibility, and rollback
  guidance.
- **v0.1.0 release automation and metadata:** `.github/workflows/release.yml`
  runs checks before building a Windows release zip and Android debug APK on
  pushed `v*` tags, then creates or updates a GitHub Release with both assets
  using least-privilege permissions and rerun-safe uploads; `project.godot`
  reports version `0.1.0`, and `docs/releases/v0.1.0.md` records the release
  notes and pending manual checks.
- **Documentation drift:** stale README test counts and future-tense release
  items, the `tools/audio/synth_audio.py` gate-toggle wording, and CREDITS/art
  contract rows for the new navigation icons were audited and corrected.
- **Pending human-only checks and out-of-scope follow-ups:** human audio
  listening and feel, the five-tester external playtest, physical Android 10+
  arm64 device QA, Android release signing (debug APK only), and release-owner
  tag approval have not been performed and remain pending. The Workshop room,
  shelf, hub/menu, additional benches, and store distribution remain out of
  scope for this MVP.

#### RM-7 — 2026-12-22: Original audio kit, final brand art, and presentation polish

- **Original synthesized audio kit:** eight 48 kHz 16-bit mono PCM WAV SFX
  files (`place`, `rotate`, `invalid`, `valve_toggle`, `pulse_hum`, `bloom`,
  `card_complete`, `ui_click`) and a 16-second seamless looping mono 48 kHz
  OGG Vorbis ambient bed (`garden_ambience.ogg`) under `assets/audio/sfx/`
  and `assets/audio/ambient/`. `pulse_hum` is a 1.00 s seamless loop; files
  are generated deterministically with fixed seeds by
  `tools/audio/synth_audio.py` (Python 3.13, numpy/scipy, ffmpeg;
  development-only and excluded from exports) and documented for
  regeneration in `tools/audio/README.md`. All assets are original CC BY 4.0
  work with measurements and attribution in `CREDITS.md`.
- **`AudioDirector` cues, ambience, and pulse hum:** the autoload plays the
  eight one-shot SFX through a capped SFX voice pool, loops the ambient bed
  at reduced gain on the `Ambient` bus, and runs a single looping `pulse_hum`
  only while signal playback is active; all follow the persisted
  Master/SFX/Ambient volume and mute settings and safely skip missing buses
  or assets in headless runs. Play, Garden Shed, and Postcards wire
  `ui_click`, while play wires `place`, `rotate`, `invalid`, `valve_toggle`,
  `bloom` (at most once per tick), and `card_complete` (once when a card is
  newly completed), with visual counterparts for every cue.
- **Final brand presentation and art audit:** final 64x64 application icon,
  256x144 boot splash, and new 208x32 Pocket Workshop wordmark lockup under
  `assets/art/brand/` and `assets/art/ui/`, sourced from `px` recipes; all
  71 recipes were audited for shared palette, binary alpha, dimensions, and
  render drift. Brand presentation tests and CREDITS cover the final icon,
  splash, wordmark, font license, and audio provenance.
- **Garden Shed wordmark:** the pause/settings page header now shows the Pocket
  Workshop wordmark at native 208x32 scale with nearest-neighbour filtering
  alongside the readable localized title and subtitle, fitting the 640x360
  safe area without overlapping controls or adding a launch gate; first
  launch still opens Card 1.
- **Presentation documentation and verification:** README, CHANGELOG, CREDITS,
  visual captures at 640x360, audio format/level measurements, export
  packaging checks, and workflow manual exceptions are recorded for RM-7.
  `conductor/tech-stack.md` documents the Python/numpy/scipy + ffmpeg audio
  pipeline added in doc-sync commit `e5173ac`.
- **Deferred follow-ups:** the audio-kit listening/feel sign-off and physical
  Android device QA remained pending manual checks; the unchanged-profile
  disk-write optimization in `ProfileStore._commit_candidate`, final
  playtest/balance and progression tuning, Workshop shell scope, cross-platform
  QA, and the v0.1.0 release workflow were addressed or scoped in RM-8 (see
  above).

#### RM-6 - 2026-12-22: Seeded free-play Sandbox and saved layouts

- **Playable Sandbox with four seeds:** the Sandbox tab is now a live,
  goal-free garden alongside the existing Cards tab. A Sandbox header shows
  the current seed title and one-line note with Previous seed and Next seed
  buttons cycling four built-in seeds in wrapped order: **Blank plot → Two
  brooks → Quiet corner → Crossroads**. All eight tile types are freely
  placeable, turnable, and removable with valve Open/Close, filter
  Water/Light, and Undo controls; fixed sources, flowers, and blocked cells
  stay in place. **Clear** removes every placed tile including starter tiles
  while keeping fixtures and blocked cells, and Undo restores the cleared
  tiles. Grow/Pause/Resume plays the deterministic bloom simulation with a
  gentle settled status but no goals, hints, completion panel, or postcard
  unlocks. Cards and Sandbox keep independent boards, undo history, and
  playback state; the 20-card progression and 20 postcards are unaffected.
- **Saved Sandbox layouts and resume:** `games.signal_garden.sandbox` in
  `user://profile.json` stores the active seed and row-major placed tiles with
  `x`, `y`, `type`, `rotation`, `valve_open`, and `filter_channel`. Every
  Sandbox layout change autosaves immediately through `ProfileStore`.
  Launching with Sandbox as the last active mode restores the saved seed and
  exact tile layout (including rotation, valve, and filter state) idle on the
  Sandbox tab without disturbing the saved card position. Invalid, duplicate,
  out-of-bounds, fixture, or blocked tile entries are dropped during
  normalization, legacy or unknown sandbox data falls back to Blank, and
  `schema_version` stays 1. Confirmed Reset Progress returns Sandbox to Blank
  and Cards to Card 1 while keeping settings.
- **Sandbox accessibility, focus, and copy:** the Sandbox header, seed
  buttons, all-eight tile tray, Clear, Grow, and board controls use the custom
  Storybook theme with 44×44 minimum targets, visible keyboard focus traversal,
  `Esc`/Android Back behavior consistent with existing overlays, and live
  Reduced Motion and Signal Labels support. Twelve new localized keys cover
  the four seed titles and notes, Clear, Previous/Next seed, and the gentle
  Sandbox settled status; the CSV copy audit passes with no banned words or
  exclamation marks. README and CHANGELOG now document the Sandbox and its
  saved layout.
- **Follow-ups delivered in later tracks:** audio assets, SFX/ambient cues,
  final pixel art, postcard illustration polish, wordmark, and garden
  presentation polish were delivered in RM-7; final playtest/balance and
  progression tuning, Workshop shell scope, cross-platform QA, and the v0.1.0
  release workflow were addressed or scoped in RM-8 (see above).
  `conductor/tech-stack.md` sync is handled by the primary doc-sync step.

#### RM-5 — 2026-12-22: Local profile, Garden Shed settings, and Postcards scrapbook

- **Versioned local profile and `ProfileStore` autoload:** `user://profile.json`
  with `schema_version: 1`, top-level `settings` and `games` sections, and a
  namespaced `games.signal_garden` state (`completed_cards`,
  `unlocked_postcards`, `last_mode`, `last_card_id`, and reserved empty
  `sandbox`). The headless-safe `ProfileStore` autoload loads on startup,
  autosaves every mutation atomically via a temporary file and rename, emits
  change signals, and keeps a `.bak` copy of unreadable or future-version
  originals before recovering to defaults. Invalid settings normalize to
  defaults, unknown keys are ignored, and the profile stays local-only with
  no board layouts or mid-simulation ticks saved.
- **Garden Shed pause/settings page:** custom storybook-themed page reachable
  from gameplay via an always-visible nav button, `Esc`, and Android Back,
  with Master/SFX/Ambient volume sliders and mute, Reduced Motion and Signal
  Labels toggles, a Windows borderless/windowed display toggle, confirmed
  Reset progress, and Resume/Back actions. Changes apply immediately and
  persist; modal overlays move focus in on open and restore prior focus on
  close.
- **Audio buses and display persistence:** `SFX` and `Ambient` audio buses
  added alongside `Master`, with an `AudioDirector` autoload applying profile
  volume/mute settings live to `AudioServer` and skipping missing buses safely
  in headless runs. `DisplayAdapter` now persists the Windows display mode in
  the profile, restores it at startup, and writes profile updates when `F11`
  or `Alt+Enter` toggles; Android and headless runs remain safe no-ops.
- **Resume, completion unlock, and reset flow:** the play scene resumes the
  last valid active card/mode on startup (falling back to Card 1 for first
  launch or unknown card IDs), saves last active position when switching
  cards or modes, and starts every card from its initial layout. Completing a
  card marks it complete, unlocks its linked postcard by `postcard_id`,
  saves immediately, and shows a "Postcard saved" note plus a Postcards
  action on the completion panel; replaying a solved card is idempotent.
  Confirmed Reset progress clears solved cards, unlocked postcards, sandbox
  state, and last active position while keeping all settings and returning to
  a fresh Card 1.
- **Postcards scrapbook:** a 20-entry Postcards page in card order, reachable
  from the always-visible nav button and completion panel. Unlocked entries
  show a deterministic mini illustration composed at runtime from existing
  `assets/art/sg/` flower/pulse/tile/source sprites keyed by `art_key`, plus
  the translated title and one-line Big Idea; locked entries show a muted page
  silhouette/blank stamp with title and Big Idea hidden. No percentages,
  counts, or grading are shown.
- **Deferred follow-ups:** seeded Sandbox gameplay and sandbox persistence
  (RM-6) and audio assets/cue playback/ambience plus final postcard and garden
  art (RM-7) remain future work. The profile reserves an empty `sandbox`
  section and audio buses/controls are wired, but no sandbox persistence or
  audio files/cues ship in this entry.

#### Earlier tracks

- Godot 4.8 project scaffold with a 640×360 landscape viewport, Compatibility
  renderer, nearest-neighbour integer-friendly scaling, aspect-preserving
  letterboxing, borderless fullscreen desktop default
  (`WINDOW_MODE_FULLSCREEN`), and a resizable 1280×720 windowed fallback.
- `F11` and `Alt+Enter` fullscreen/windowed toggle on Windows through a typed
  display-preferences core and runtime adapter; both shortcuts are safe no-ops
  on Android and headless runs. `Alt+F11` and other modified chords are ignored.
  Preference persistence was added in RM-5 (see above).
- Bundled Pixelify Sans Regular font under the SIL Open Font License 1.1 with
  its license text and credits entry.
- Original `px` art: seed/sprout brand motif, placeholder application icon,
  boot splash, and 20-colour warm garden morning palette, committed as source
  recipes with rendered PNGs.
- Headless Signal Garden simulation core under `games/signal_garden/core/`:
  typed model and rotation-aware tile geometry (Water/Light channels, N/E/S/W
  directions, all eight tile types, 0–3 clockwise rotations, 1–12 rectangular
  boards with default 7×7), editable `BoardState` (blocked cells, fixed
  sources/flowers, locked and editable tiles, allowed tile types, valve/filter
  state, edit operations, reset/copy, unlocked tile count), and deterministic
  pure tick simulation (one pulse per source side on tick 1, one-tick-per-edge
  propagation, flower accumulation/bloom, all eight tile rules, structured
  block reasons and trace, `max_ticks` default 64, quiescent early stop, no
  board mutation). The core remains scene-independent; the playable screen is
  wired on top of it.
- Card schema v1 JSON loader with strict typed structured errors, typed card
  definitions, and a board factory, plus schema v1 test-only fixture cards
  under `tests/fixtures/cards/` (excluded from exports; the shipped 20-card
  progression lives under `games/signal_garden/data/cards/`).
- Card validator with structured failures (bloom targets, `keep_closed`,
  `max_tiles` over unlocked tiles only, allowed tile types, and board/card
  layout match), simulation result and unlocked tile count, and integrated
  loader → board → simulation → validation tests.
- Pure typed `SgPlayController` under `games/signal_garden/ui/` (no scene-tree
  dependency) owning card discovery and loading from
  `games/signal_garden/data/cards/` through `CARDS_DIR` and
  `discover_card_paths()` (20 shipped cards in order) with a custom load-error
  state and recovery path, card/tab navigation, tray/board selection, tile
  placement/rotation/removal and valve/filter configuration, bounded
  undo/reset, Grow validation and single-trace tick-by-tick playback with
  pause/resume/replay, gentle validation/completion copy, Seed Note hints,
  in-memory Reduced Motion and Signal Labels flags, and `Space`/`Ctrl+Z`/`H`
  shortcut dispatch.
- Shipped the 20-card Signal Garden progression under
  `games/signal_garden/data/cards/` (`card_01_first_sprout` …
  `card_20_grand_bloom`), loaded in deterministic zero-padded filename order.
  The set covers all eight tile types in allowed and starting tiles, both
  Water and Light channels, flowers needing Water, Light, or both,
  `keep_closed` on cards 12, 15, 17, and 20, and `max_tiles` on cards 14 and
  19; every card starts unsolved and has a test-verified legal solution.
- Twenty schema-v1 postcard metadata files under
  `games/signal_garden/data/postcards/` (`postcard_01_first_sprout` …
  `postcard_20_grand_bloom`) linked one-to-one with card `postcard_id`s, with
  unique titles and Big Ideas and unique lowercase `art_key` slugs used by the
  RM-5 Postcards scrapbook to compose runtime illustrations.
- Pure typed `SgPostcardDefinition` postcard metadata loader under
  `games/signal_garden/core/` with `parse_dictionary`, `parse_json`, and
  `load_file` entry points and strict structured errors for malformed JSON,
  non-object roots, file errors, wrong schema version, missing/unknown keys,
  wrong types, and invalid or empty values; covered by unit tests and
  `tests/fixtures/postcards/` fixtures.
- Content contract suite `tests/test_sg_cards.gd` covering 20-card
  inventory/order, schema and board creation, progression and tile coverage,
  legal-edit solvability, copy rules and translations, and postcard
  one-to-one links.
- Externalized Signal Garden copy in `common/i18n/sg_strings.csv` and the
  compiled `sg_strings.en.translation` resource, registered as the project's
  translation; all player-facing labels, status/completion/error/block copy,
  constraint labels, 20 cards' final title/goal/hint copy, and 20 postcards'
  title/Big Idea copy resolve from translation keys (`CARD_NN_TITLE`,
  `CARD_NN_GOAL`, `CARD_NN_HINT`, `POSTCARD_NN_TITLE`,
  `POSTCARD_NN_BIG_IDEA`). Each card has one final action-oriented Seed Note
  hint with a valid `KNOWN_HINT_ICONS` icon, available at no cost and never
  affecting completion.
- Custom Storybook Garden `Theme` at `common/ui/storybook_theme.tres`
  styling every Control used in play (panels, tray, Seed Note, header,
  completion, error, Sandbox frames, primary/secondary/Grow buttons, tabs,
  slots, and labels) with default/hover/pressed/focus/disabled states,
  Pixelify Sans typography, 9-slice textures, and palette-based colors.
- Initial `px` gameplay and UI art as recipes under `art/recipes/{sg,ui}/` and
  rendered PNGs/sheets under `assets/art/{sg,ui}/`: all eight tile types and
  Valve/Filter/Gate state variants, locked marker, blocked cell, Water/Light
  sources, Water/Light pulses, blocked puff, bloom glow, reworked layered
  flower cues (base stem, required channel badge, accumulated progress pips,
  bloomed flower, and bloom flourish), storybook panels/frames, button/tab/
  slot states, and the icon set (Water, Light, Grow, Undo, Reset, Rotate,
  Remove, Hint, lock, previous/next, Cards, Sandbox). This art set is
  temporary RM-3 preview content to be expanded and polished in RM-7.
- Playable Signal Garden screen (`games/signal_garden/ui/play_scene.tscn` and
  `play_scene.gd`) with custom `board_view.gd` rendering: board/HUD shell,
  card header with goal/constraints/progress/prev-next, tile tray, contextual
  Turn/Remove/valve/Filter controls, Undo/Reset, Grow playback visuals with
  emissions/blocks/receptions/blooms, inline completion and Next card
  wrapping, Seed Note overlay, custom error overlay, Cards | Sandbox tabs
  with a designed future-track Sandbox page and return control, visible
  keyboard focus, keyboard accelerators, ≥44×44 discrete hit targets, board
  cell snap, and in-memory Reduced Motion/Signal Labels presentation hooks.
- `gd-tools` 1.0.0 harness (native test runner, coverage, lint, format) with
  335 tests (including profile schema/state/store, audio/display, Garden Shed,
  Postcards page/illustration, controller, card content contract, postcard
  loader, art/theme contract, board-view, play-scene, brand, and export-preset
  suites) and an 80% line / 70% branch coverage gate; the current suite passes
  at 96.1% lines and 89.0% branches. Presentation glue
  `play_scene.gd`/`board_view.gd` is excluded from coverage while
  `play_controller.gd` and core rules remain measured.
- Windows Desktop release and Android debug export presets and locally
  verified builds: `build/windows/PocketWorkshop.exe` and
  `build/android/PocketWorkshop-debug.apk`, with Android application ID
  `com.mansyar.pocketworkshop`, Android 10+ (API 29), `arm64-v8a`, landscape,
  and immersive mode. Both presets include runtime cards, theme, art, and
  translations and exclude development-only addons, tests (including
  fixtures), art recipes, and Conductor files from shipped builds.
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) with `checks`,
  `windows-export`, and `android-export` jobs on pull requests and pushes to
  `main`, uploading the Windows release executable and Android debug APK as
  workflow artifacts.
- Repository documentation and licensing: `README.md`, `CHANGELOG.md`,
  `CREDITS.md`, MIT `LICENSE`, CC BY 4.0 `LICENSE-ASSETS`, `.gitignore` rules
  for `.conductor/`, `.godot/`, `build/`, and `.gd-tools/`, and `.gitattributes`
  LF rules for GDScript and rc files.

### Changed

#### RM-7 — 2026-12-22

- `SgPlayController.select_tab` now clears any open Seed Note hint centrally
  when leaving Cards for Sandbox, so tab buttons, keyboard/navigation paths,
  and direct controller calls all agree; Sandbox still never opens hints, and
  returning to Cards shows the hint closed.
- Removed the unused legacy `SG_LABEL_SANDBOX_TITLE` and
  `SG_LABEL_SANDBOX_BODY` keys from `common/i18n/sg_strings.csv`, the
  compiled `sg_strings.en.translation`, and the `SgPlayController` constants;
  the Sandbox header keeps using its dedicated seed title and note keys.
- Clearing an already-empty Sandbox (blank or seeded) now returns a dedicated
  `CLEAR_UNCHANGED` result and a gentle clear-specific one-line message
  ("There are no tiles to clear.") distinct from the Cards Reset message
  ("The garden is already in its starting layout."), without adding an undo
  step; Cards Reset keeps `RESET_UNCHANGED`.

#### RM-6 - 2026-12-22

- The Sandbox tab replaced its placeholder page with the shared playable
  board, tile tray, action row, and inline status view; card-only goal,
  constraint, hint, card navigation, completion, and error panels are hidden
  in Sandbox. Reset on the Sandbox tab is now **Clear**, and the profile's
  reserved `sandbox` section now persists the active seed and placed-tile
  layout instead of staying empty.
- The play scene resumes a saved Sandbox layout idle when Sandbox was the last
  active mode, keeps the saved card position for switching back to Cards, and
  resets Sandbox to Blank alongside Cards on confirmed Reset Progress.
  README and CHANGELOG now describe the seeded Sandbox, controls, persistence,
  and later follow-ups.

#### RM-5 — 2026-12-22

- The play scene now opens the Garden Shed from a main-nav button, `Esc`, or
  Android Back (closing the topmost overlay instead of quitting), exposes a
  main-nav Postcards button, and resumes the last active card/mode with its
  completion panel linking to the unlocked Postcards entry. Display, audio,
  accessibility, and progress settings are persisted in the local profile
  rather than living only in memory, and 29 new player-facing keys were
  externalized in `common/i18n/sg_strings.csv` with the compiled
  `sg_strings.en.translation` regenerated.
#### Earlier tracks

- The main scene now boots directly into
  `res://games/signal_garden/ui/play_scene.tscn`. The temporary foundation
  boot title card scene/script, boot-only translation strings, and the
  obsolete boot presentation test were retired; reusable brand assets
  (seed/sprout motif, app icon, boot splash, palette, font) remain.
- Android and Windows export presets now ship the runtime Signal Garden
  cards, theme, art, and translation resources while continuing to exclude
  development-only paths.
- The temporary four-card `dev_*` preview set, its `CARD_DEV_*` translation
  strings, the `DEV_CARDS_DIR` / `discover_dev_card_paths()` naming, and
  `tests/test_sg_dev_cards.gd` were retired; `SgPlayController` now discovers
  and loads the 20 shipped cards through `CARDS_DIR` and `discover_card_paths()`
  with zero load errors.

### Fixed

#### RM-7 — 2026-12-22

- Worst-case 8-tile tray overflow fixed: the tray row now fits eight 44x44
  slots inside the 376 px `TrayPanel` within the 640x360 safe area on both
  Cards and Sandbox without clipping, overlap, or losing tray focus
  traversal.
- The Sandbox tab no longer relies on a scene-local hint-toggle workaround;
  hint state is cleared once in the controller for every path leaving Cards
  for Sandbox.

#### RM-5 - 2026-12-22

- Modal overlays now move keyboard focus to their first interactive control on
  open and restore the previous focus on close; `StatusRow` wraps longer
  localized copy up to three lines and grows its height without clipping or
  overlapping adjacent controls; and multiple card load errors are collected
  and dismissed together with one Continue action instead of one at a time.
#### Earlier tracks

- Unreadable card files are now reported as structured `FILE_ERROR` instead of
  `MALFORMED_JSON`, and JSON number normalization behavior is documented and
  covered by direct `parse_json` tests.
- Trace event ordering now compares fields directly instead of through a
  delimited string sort key, preserving deterministic ordering without
  delimiter or prefix edge cases.
- Validator documentation now clarifies that validation runs a clean tick-1
  simulation against the supplied board without resetting or mutating it.
  Delay-aligned Gate opening and Filter pass immutability are covered by
  tests.
- Play-scene layout warning and quadrant offset fixed by removing the
  conflicting explicit root size, so the 640×360 screen renders centered.
- Button icon tinting fixed so authored full-colour icons keep their palette
  colours, with a distinct faded alpha when disabled.
- Action-row overflow/truncation and completion-note clipping fixed with
  compact button chrome, text-only Undo, adjusted spacing, and a wider
  completion note; all ActionRow controls stay inside the safe rect at
  ≥44×44 targets.
- Error overlay is now modal (no click-through), and zero-valid-card states
  show the dedicated gentle "no cards" copy instead of the fallback-card
  message.
- Tab icons are now always semantic Cards/Sandbox icons, with the active tab
  marked by raised art, a gold marker bar, and a sprout corner shape rather
  than colour alone.
- Signal Labels cue badges were enlarged to 16px text/icons with collision-
  avoiding placement clamped inside the board, with bounds and non-overlap
  tests.
- Review fixes for the playable preview: the modal error overlay now blocks
  keyboard shortcuts and stale playback timer callbacks; keyboard focus
  neighbors are scoped to the visible active layer; Gate active visuals reset
  each tick and are no longer overwritten by same-tick signal arrivals;
  completed flowers settle to the persistent bloomed sprite instead of a
  sprout frame; the redundant `BoardBackdrop` node was removed; and the
  contextual Valve/Filter control moved to `StatusRow`, giving `ActionRow` about
  36% horizontal slack and restoring comfortable `GrowButton` right padding.

[0.1.0]: https://github.com/mansyar/pocket-workshop/releases/tag/v0.1.0
