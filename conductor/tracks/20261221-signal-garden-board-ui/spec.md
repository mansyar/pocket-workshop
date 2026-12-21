# Build the playable Signal Garden board and custom Storybook Garden UI/HUD — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

Deliver the first playable Signal Garden screen in Godot 4.8: one 640×360
Storybook Garden play scene that boots directly into a development card, renders
the board, sources, flowers, blocked cells, and all eight tile types with
initial `px`-authored gameplay and UI art, handles tile editing and tick-by-tick
Grow playback from the existing pure core trace, shows card goals, constraints,
hints, and gentle completion feedback, and provides Undo, Reset, and a
Cards | Sandbox shell. The temporary foundation boot title scene is retired and
the play scene becomes the application's main scene. This track establishes the
custom `Theme`, initial art recipes, and tested UI/controller logic that RM-4
through RM-7 depend on, without authoring the real 20 cards, save/profile,
Sandbox gameplay, audio, or final art polish.

## Problem / Motivation

RM-2 delivered a deterministic, well-tested Signal Garden core, card schema v1
loader, and validator, but there is still no way for a player to see or use
them: launching the game shows only a static foundation preview, and no board,
input, playback, or Storybook UI exists. Players cannot route signals, observe
cause and effect, or experience a card; the real 20 cards cannot be tuned
against actual play; the art kit has no gameplay/UI layout target; and RM-5,
RM-6, and RM-7 are blocked behind a playable screen. Without this track the
project cannot demonstrate its core loop or produce a meaningful preview build.

## Goals & Success Metrics

- **Goal:** A launchable Windows and Android build that opens directly to a
  dev card and lets a player select, place, rotate, configure, remove, undo,
  reset, and Grow tiles, watch a deterministic tick-by-tick simulation with
  clear blocked/bloom feedback, and see inline completion on four dev cards
  covering all eight tile types and both card constraints.
- **Metric:** The exact project gate passes with new UI/controller, theme,
  asset, localization, and existing-core tests; the headless smoke boots the
  new main scene with exit code 0; CI builds Windows and Android exports
  successfully; every dev card is loadable and playable through the UI
  controller; all eight tile types and both channels are exercised; no stock
  Godot chrome appears; and the documented Windows/Android visual and touch
  spot-check checklist is complete before merge.

## Scope

### In Scope

- A playable Signal Garden screen under `games/signal_garden/ui/` with a pure,
  testable controller/session layer and a thin scene/presentation layer.
- Replacing `project.godot`'s main scene with the playable screen and retiring
  the temporary foundation boot title card.
- Board rendering for schema-valid cards (dev cards up to 7×7): blocked cells,
  fixed sources, fixed flowers, placed tiles with rotation and state, locked
  indicators, selection, and gentle invalid-edit feedback.
- Tile tray and interaction: select tray tile, place, select placed tile,
  rotate clockwise, remove, toggle Valve open/closed, switch Filter
  Water/Light, with Undo and Reset.
- Grow action backed by `CardValidator.validate` / `SgSimulation.run` output:
  tick-by-tick playback of emissions, blocks, flower receptions and blooms,
  pause/resume, clean replay, and inline validation/completion feedback.
- One hint per dev card via a Seed Note control, using the card's hint
  translation key and icon token.
- Single-screen Storybook Garden layout: card header with title, one-line goal,
  constraint icons/labels, compact previous/next card control, board frame,
  tile tray, Grow/Undo/Reset/Hint controls, and always-visible Cards | Sandbox
  tab shell. Sandbox opens a designed non-playable future-track page.
- Initial `px`-authored gameplay and UI art: recipes under `art/recipes/` and
  rendered PNGs under `assets/art/`, a full custom `storybook_theme.tres` for
  every used Control with default/hover/pressed/focus/disabled states, and
  icon + shape + colour state cues.
- Four development card files under `games/signal_garden/data/cards/` using
  schema v1, collectively covering all eight tile types, Water and Light,
  `keep_closed`, and `max_tiles`, with draft copy and externalized translation
  keys. They are explicitly development content to be replaced by RM-4.
- Accessible baseline in RM-3: large hit targets for discrete controls, visible
  keyboard focus, keyboard navigation and shortcuts (`Space` Grow/Replay,
  `Ctrl+Z` Undo, `H` Hint), no hover-only or right-click-only actions, and
  in-memory hooks for Reduced Motion and Signal Labels (both default off; no
  settings UI or persistence yet).
- Automated tests for controller/state/playback/undo/card navigation/theme and
  asset contracts; updating obsolete boot tests; updating coverage exclusions
  so scene glue is excluded while core logic stays measured.
- README and CHANGELOG sync describing the playable dev preview and remaining
  missing work.

### Out of Scope

- The real 20 challenge cards, final hint copy, difficulty curve, postcard
  metadata, and card-completion progression (RM-4).
- Profile save/resume, settings UI, display-preference persistence, Reduced
  Motion/Signal Labels settings controls, postcard unlocking, Pause/Settings
  page, and the Postcards scrapbook list (RM-5).
- Sandbox gameplay, seeded presets, sandbox persistence, and free-play clearing
  (RM-6).
- Final full art kit, audio/SFX/ambient kit, final polish, and audio buses
  (RM-7). RM-3 includes only the initial `px` gameplay/UI pieces needed to
  deliver a coherent, non-stock playable screen.
- Workshop shell, bench registry, future shelf, release tags, store assets, and
  cross-platform playtest QA for v0.1.0 (RM-8).
- Changes to deterministic simulation rules, tile geometry, card schema v1, or
  validator semantics. RM-3 consumes the RM-2 core as-is.
- Localization beyond English, gamepad support, portrait layout, or custom
  non-16:9 layouts beyond the existing scaling/letterbox behaviour.
- Audio playback or placeholder audio; RM-3 feedback is visual only.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | **Entry and card loading.** `project.godot` uses the Signal Garden play scene as `run/main_scene`, and launching lands directly on the first dev card with no title-screen gate. The foundation boot scene is retired. The game discovers/loads exactly four dev card files from `games/signal_garden/data/cards/` in deterministic filename order through `SgCardDefinition.load_file`, validates them as schema v1, builds each `BoardState` via the existing factory, and presents a custom non-crashing error state (with a way to continue/return) if a card path is missing or invalid. | must |
| FR-2 | **Board rendering.** The play scene renders any dev card board within the board frame: cell grid, blocked cells, fixed sources with channel identity and configured output sides, fixed flowers with required/accumulated channel cues and bloomed state, placed tiles with type silhouette, rotation, and state (Valve open/closed, Filter Water/Light, Gate active/passive during playback), locked indicators, and a distinct selection highlight when an editable placed tile is selected. Tile/fixture identity always uses colour plus icon or shape, never colour alone. Board state changes update the view immediately. | must |
| FR-3 | **Tile tray and editing.** The tile tray shows only the current card's `allowed_tiles`, each in a slot with at least a 44×44 logical-pixel hit area and a selected/lifted state with a text label. Tap/click a tray tile to select it, then tap/click a valid empty editable cell to place it at rotation 0. Tap/click a placed editable tile to select it. While a placed tile is selected, a large Rotate control rotates it 90° clockwise; a taut Remove control removes it; a selected Valve exposes an explicit Open/Closed toggle and a selected Filter exposes an explicit Water/Light switch. Locked tiles and fixtures cannot be edited; blocked and occupied cells reject placement with a gentle invalid nudge and no board mutation. All edits go through `BoardState` and its typed errors leave state unchanged. While playback is running or paused, tile editing controls are disabled; Undo, Reset, Hint, card navigation, and mode navigation remain reachable and stop playback before applying. | must |
| FR-4 | **Grow, playback, and card completion.** Pressing Grow runs `CardValidator.validate(card, board)` on the current board without resetting or mutating it, using the resulting simulation result as the single source of playback. Playback shows the exact trace tick by tick at a steady cadence: source/tile emission pulses travel from their emission cell toward the target cell with channel identity; block events show a soft puff/wobble and a reason marker at the target cell using non-shaming copy; flower receptions update accumulated channel cues; flower blooms show a petal-open flourish/glow; and the final frame preserves final flower states and the validation outcome. The Grow control shows icon plus text for Grow / Pause / Resume / Grow again; tapping during playback pauses/resumes, and pressing Grow after completion or pause cleanly starts a fresh playback from tick 1. While playing the status label shows Growing…, and while paused it shows Paused for a moment. Both use gentle non-shaming wording. Every tick in the trace, including loop/max-tick runs, reaches a terminal state. When validation passes, an inline custom completion note appears and the Next-card action advances to the next dev card (wrapping to the first after the last); no modal, postcard unlock, or save occurs. When validation fails or is incomplete, gentle icon+label status explains unmet bloom targets, `keep_closed` blooms, or `max_tiles` excess without “Wrong”, “Error”, or “Fail”. | must |
| FR-5 | **Undo, Reset, and Hint.** Undo and Reset are always visible. The controller records board mutations (place, rotate, remove, Valve toggle, Filter switch, and Reset) on a bounded undo stack; Undo reverses the most recent recorded change and is disabled when empty; Reset restores the card's initial layout; Grow/playback and selection changes do not add undo entries; switching cards clears playback and undo history and resets the board to that card's starting layout. The Seed Note hint control is always available, opens a custom storybook note showing the card's `hint.text_key` and `hint.icon` (unknown icon tokens fall back to a generic seed-note icon), closes back to the same board state, carries no cost or completion effect, and pauses active playback while open. | must |
| FR-6 | **Storybook Theme and initial px art.** `common/ui/storybook_theme.tres` becomes the single custom Theme styling every Control used in play (panels, buttons, tabs, labels, seed note, tray, card header), with default/hover/pressed/focus/disabled states and 9-slice/texture/font definitions where applicable; no stock Godot visual chrome, default button styles, debug overlays, or placeholder panels appear in playable scenes. Initial `px` recipes are committed under `art/recipes/` and their rendered PNGs under `assets/art/` for: all eight tile types and required state variants, Water/Light sources, flowers (required/accumulated/bloomed cues), Water/Light pulses, blocked/bloom effects, storybook panels/buttons/tabs/tray/seed note, and icons for Water, Light, Grow, Undo, Reset, Rotate, Remove, Hint, lock, and previous/next. All recipes use the central warm-garden-morning palette; any new colour enters through the central palette recipe/runtime file rather than ad-hoc hex values; nearest-neighbour rendering is used; essential text is at least 16px and never baked into art. | must |
| FR-7 | **Single-screen shell, navigation, and localization.** The main play screen is laid out on the 640×360 design space with a rounded storybook garden frame, card header (title, one-line goal, optional constraint icons/labels for `keep_closed` and `max_tiles`), compact previous/next dev-card navigation, board, tile tray, primary Grow action, Undo/Reset, Seed Note, and an always-visible Cards | Sandbox mode switch styled as raised storybook tabs/signposts with active state marked by more than colour. Selecting Sandbox stops playback and shows a designed custom future-track page with a clear return to Cards; no Sandbox gameplay or persistence is implied. Switching dev cards or tabs stops active playback and applies the same clean state rules as FR-5. All player-facing text (UI labels, button text, status/completion copy, dev card title/goal/hint copy, Sandbox future note) is read from Godot translation keys in committed CSV/compiled translation resources; no visible string is hardcoded in scenes or scripts. Visible keyboard focus and keyboard navigation work for all controls; `Space`, `Ctrl+Z`, and `H` act as documented button accelerators. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | **Testable, deterministic UI logic.** Card selection, tile/tray selection, edit operations, error handling, undo/reset, Grow invocation, playback state/tick progression/event selection, pause/replay, completion, tab/card navigation, and accessibility flags live in pure, typed RefCounted/controller code testable headlessly without the scene tree. Playback consumes events from the single `RunResult` trace in its canonical deterministic order; repeated Grow/playback/card-switch sequences produce identical tick/event outcomes and never mutate the board during simulation or validation. |
| NFR-2 | **Custom visual quality.** Every visible control in playable scenes is styled by the custom Storybook Garden `Theme` and initial `px` assets; no stock Godot theme, default controls, debug overlays, or greybox panels survive into accepted phases. Layout uses an 8px grid at 640×360, 32×32 tile visuals, readable font sizes, and the central palette; px renders are visually critiqued before acceptance. |
| NFR-3 | **All-ages accessibility and input.** All discrete interactive controls (tray slots, buttons, tabs, card nav, hint, seed note) have at least 44×44 logical-pixel hit areas with spacing; board cell input snaps without precision demands. Tap-to-select/tap-to-place works on touch and mouse; no hover-only, right-click-only, double-tap-only, or multi-touch-only actions exist. Channel, tile type, selection, locked, and completion states use icon/shape/text plus colour. Text meets WCAG AA contrast targets and essential UI boundaries meet 3:1. Keyboard focus is visible and all controls are keyboard reachable. Feedback never shames or fails the player. Reduced Motion and Signal Labels flags default off and work when toggled in memory: Reduced Motion removes wobble/tweens/flourishes while keeping discrete step-by-step signal readability; Signal Labels adds icon+label diagnostic cues near blocked tiles/sources/targets. No rapid flashing (<3 Hz) or screen shake. |
| NFR-4 | **Responsiveness and clean lifecycle.** The play scene remains responsive on a 7×7 board with up to 64-tick traces; playback timers/callbacks are cancelled cleanly on pause, replay, Reset, card switch, tab switch, Hint, and scene exit with no orphaned timers or stale events. Undo history is bounded so repeated edits cannot grow without limit. Headless boot smoke (`godot --headless --path . --quit-after 2`) exits 0 with no script errors. |
| NFR-5 | **Localization-ready copy.** All player-facing text is externalized through Godot translation keys, including dev card title/goal/hint copy and all status/feedback/button/tab/error-state copy. Copy follows the product voice (warm, concise, sentence case, no jargon, no “Wrong/Error/Fail”), allows roughly 30% text expansion without breaking layout of essential controls, and keeps icons non-linguistic. |
| NFR-6 | **Offline data, exports, and scope safety.** Only local card JSON and bundled project assets are read; RM-3 makes no network calls and writes no save/profile/settings data. Export presets continue to exclude `tests/*`, `art/recipes/*`, `conductor/*`, and managed addons while including runtime `games/signal_garden/data/cards/*` and new assets/translations. The four dev cards are schema v1 and clearly development-only. |
| NFR-7 | **Verification, coverage, and documentation.** The exact project verification command passes; targeted UI/controller tests exercise the new logic; `gd-tools.toml` excludes only scene/UI glue (for example `games/signal_garden/ui`) so `games/signal_garden/core` remains measured at ≥80% lines / ≥70% branches. Because the main scene and visible UI change, the smoke check, Windows/Android CI exports, and a documented manual visual/touch spot-check checklist (Windows plus Android build or emulator/device when available; record any unavailable device under the workflow exception) are completed and recorded. README and CHANGELOG accurately describe the playable dev-card preview, new structure/assets, test/coverage counts, and remaining missing real cards/save/Sandbox/final art/audio. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | Launching the project boots directly into the Signal Garden play scene (verified by project setting and headless smoke); the foundation boot scene is retired; exactly four dev cards load in deterministic order; every dev card passes schema v1 loading and board creation and collectively uses all eight tile types, both channels, `keep_closed`, and `max_tiles`; a missing or invalid card path yields a custom non-crashing error state that can return to a valid card. | FR-1 |
| AC-2 | Board rendering reflects blocked cells, source sides/channels, flowers with required/accumulated/bloomed cues, placed tiles with type/rotation/valve/filter/gate state, locked indicators, and selection; state changes after edits appear immediately; each tile type and channel is distinguishable by grayscale silhouette/icon/shape as well as colour. | FR-2 |
| AC-3 | Tray contains only the current card's allowed tiles; place/select/rotate/remove/valve-toggle/filter-switch update `BoardState`; every invalid edit (blocked cell, fixture, occupied cell, locked tile, disallowed action) leaves the board unchanged and gives gentle feedback; locked tiles and fixtures are not editable; editing controls are disabled during playback; all required controls have ≥44×44 hit areas and keyboard focus; tap and mouse paths are covered. | FR-3 |
| AC-4 | Grow calls the validator/simulation on the current board without reset or mutation; playback visits every tick of the resulting trace in canonical order and displays emissions, blocks (all six reason types where fixtures exercise them), flower receptions, and blooms; pause/resume/replay work cleanly and replay starts at tick 1; loop/max-tick traces terminate; validation passes show inline completion + Next, validation failures show gentle unmet-target/keep-closed/max-tiles copy; Reduced Motion and Signal Labels hooks alter presentation as specified. | FR-4 |
| AC-5 | Undo reverses place/rotate/remove/valve/filter and Reset actions in order, disables at empty, and respects the history bound; Reset restores the initial layout; card switch clears playback/history and resets the board; Seed Note shows the card hint text/icon, pauses active playback, closes without board mutation, has no completion effect, and falls back cleanly for an unknown icon token. | FR-5 |
| AC-6 | Theme contract tests confirm custom styles/states exist for every used Control and no default chrome is left active; px recipes and rendered PNGs exist for all required tile/state/source/flower/pulse/effect/UI pieces and share the central palette; a recorded px render critique confirms readable silhouettes, storybook coherence, and no greybox panels. | FR-6 |
| AC-7 | The 640×360 screen shows card header title/goal/constraint cues, prev/next dev-card control, board, tray, Grow/Undo/Reset/Hint, and Cards | Sandbox tabs with non-colour active marking; Sandbox tab shows a custom future-track page and returns to Cards; all player-facing copy resolves from translation keys and meets the copy rules; keyboard navigation and Space/Ctrl+Z/H accelerators work alongside visible buttons. | FR-7 |
| AC-8 | Full project gate passes, including UI/controller tests for all interaction/playback/undo/error paths; coverage exclusions keep core rules measured at or above 80/70; headless main-scene smoke exits 0; export presets include runtime card JSON/assets/translations and exclude tests, recipes, and conductor files; builds contain no persisted save writes or network calls from RM-3 code. | NFR-1, NFR-2, NFR-4, NFR-6, NFR-7 |
| AC-9 | The documented manual visual/touch spot-check checklist is completed for Windows and Android (or Android recorded under the workflow's emulator/device exception), covering first launch, all four dev cards, tap/select/place/rotate/config/remove, Grow playback, pause/replay, Undo/Reset, Hint, completion, Sandbox shell, 44px targets, keyboard focus, and Storybook coherence; README and CHANGELOG are updated with accurate preview status, layout, test/coverage counts, and remaining work. | NFR-2, NFR-3, NFR-5, NFR-7 |

## Edge Cases

- Missing card directory/file, malformed JSON, schema error, or board factory failure in one dev card does not crash the game; the custom error state identifies that a card could not be loaded and offers a return/next valid card path.
- Schema-valid small boards (1×1 through 7×7) render without clipping; dev cards use at most 7×7. Board cells outside the current card dimensions are not interactive.
- Empty board or no selected tile: Grow runs cleanly with zero pulses and completes without error; Undo is disabled; selection-dependent controls are hidden or disabled with clear visual state.
- Tapping blocked, fixture, locked, or occupied cells: blocked/fixture/locked cells are not placed on; tapping an occupied editable cell selects the tile; tapping a locked tile/fixture or blocked cell gives a gentle non-shaming nudge and no mutation.
- Invalid edit attempts after board changes (e.g., stale selection after Reset/card switch) are ignored without crashing; selection is cleared when the selected tile is removed, card switched, or board reset.
- Grow after edits, Grow with unchanged board, replay after completion, pressing Grow while playing/paused, pressing Undo/Reset/Hint/card/tab switch during playback, and scene exit during playback all leave clean state and stop timers; no stale events bleed into the next run.
- Zero-tick/quiescent simulation, `max_ticks` stop with in-flight loops, multiple sources/channels on the same tick, Splitter duplicate emissions, Bridge crossing, Delay/Gate timing, Filter blocking, valve closed blocks, and blooms reached on different ticks all render from the trace without diverging from core results.
- Duplicate/same-tick events at one cell remain in trace order; playback does not drop or reorder events; block reasons `empty`, `blocked cell`, `no port`, `closed valve`, `filtered`, and `gate closed` each have a gentle icon/text mapping.
- Dev cards enforcing `keep_closed` or `max_tiles`: header constraint cues are visible; exceeding `max_tiles` or blooming a keep-closed flower shows gentle status, never “Wrong/Fail”; reaching allowed tile count updates feedback.
- Hint open during playback pauses and closes back to the same board/ticks state; hint icon token missing/unknown falls back to generic icon; missing translation key is prevented by tests.
- Last/first dev card navigation wraps predictably; card switch during playback stops it and starts the target card cleanly; completing final dev card shows the inline completion/Next path without error.
- Mode switch to Sandbox and back preserves the current card's board in memory? (Assumption: returning to Cards preserves the current board and selection/history, but stops playback; no persistence across app restart.) Sandbox page has no interactive stock controls and a large return target.
- Unknown card dimensions/allowed tiles/locked layouts are handled by the loader before reaching UI; UI does not assume all 64 cells exist or all 8 tile types are in a card's tray.
- Android safe-area/landscape and 640×360 letterboxing: essential UI stays within the 16px base safe margin; no hover-dependent behavior; touch targets remain reachable; desktop F11/Alt+Enter continues working.
- Missing/unavailable Android device for spot-check is recorded explicitly under the workflow manual exception, with Android export/CI build evidence plus available emulator/desktop checks; no claim of unperformed device QA.

## Dependencies

- **Tracks:** RM-1 `20261221-bootstrap-godot-foundation` (complete/merged) and RM-2 `20261221-signal-garden-sim-core` (complete/merged at `36deeb0`; provides the core, schema loader, validator, and fixture conventions). No other track must merge first.
- **External:** Godot 4.8 standard and installed export templates; `gd-tools` 1.0.0 / `gdtoolkit` 4.8.0; `px` MCP for authoring/rendering recipes; no runtime services, credentials, or paid assets.

## Open Questions & Assumptions

- **Question:** none open; scope/interaction/art/content/shell/verification decisions were resolved in the planning interview.
- **Assumption:** Board cells use 32×32 visual tiles within a manageable 7×7 board; the 44×44 minimum hit-area rule applies to tile-tray slots and all discrete controls, while board input snaps generously to cells so the board fits the 640×360 storybook layout.
- **Assumption:** Selected editable tile controls are Rotate, Remove, and (only for Valve/Filter) Open/Closed toggle or Water/Light switch. Selection is cleared on removal/reset/card switch.
- **Assumption:** Undo records every board mutation including Reset; Reset restores the initial layout; switching cards clears the undo stack. Grow/playback does not alter the board or undo history.
- **Assumption:** Playback tick cadence is a code constant (about 0.25 s per tick) with pause/resume; no user-facing speed setting in RM-3. Reduced Motion replaces tweens/wobble/flourishes with discrete per-tick highlights. Signal Labels is an in-memory flag defaulting off.
- **Assumption:** The four dev cards live in `games/signal_garden/data/cards/` with unique dev IDs and placeholder `postcard_id`s; draft titles/goals/hints are externalized in translation resources and clearly temporary. Their exact puzzles are chosen during implementation to cover all eight tiles, both channels, `keep_closed`, and `max_tiles` within 7×7.
- **Assumption:** The temporary foundation boot scene and boot-only tests/strings are retired; branding splash/icon, palette, font, and reusable boot motif assets remain. `boot_strings.csv` content is replaced or superseded by a Signal Garden strings table registered in project settings.
- **Assumption:** Cards | Sandbox switching preserves the current in-memory card board when returning to Cards in the same session, while stopping playback; no state is persisted across restarts. Pause/Settings, Postcards, and Sandbox gameplay are later tracks.
- **Assumption:** No audio is added in RM-3; all feedback is visual. Initial `px` art is the first coherent Storybook Garden set, with final art/audio polish owned by RM-7.
- **Assumption:** `gd-tools.toml` coverage exclusion is extended to `games/signal_garden/ui` so scene/presentation glue is excluded; pure controller code is still unit-tested and core coverage remains project-gated at 80/70.
- **Assumption:** Manual visual/touch spot-check is performed by the user at the review/merge boundary for Windows and Android (emulator/device or CI-built APK/export); if no Android device/emulator is available, it is explicitly recorded under `workflow.md`'s manual exception rather than claimed.
- **Assumption:** All new colours, if any, enter through the central palette recipe and runtime palette file; no ad-hoc hex values in UI code. Existing Pixelify Sans remains the bundled OFL font.

## References

- `conductor/product.md` — Signal Garden rules, core flows, MVP scope, style and platform constraints.
- `conductor/product-guidelines.md` — Storybook Garden visual identity, UI/HUD components, interaction and accessibility baseline, copy rules.
- `conductor/tech-stack.md` — Godot 4.8, custom Theme/px pipeline, layout, verification layers, coverage scope.
- `conductor/roadmap.md` — RM-3 row and dependencies.
- `conductor/workflow.md` — verification command, smoke/build/visual layers, manual exception.
- `games/signal_garden/core/` — `sg_types.gd`, `tile_rules.gd`, `board_state.gd`, `simulation.gd`, `card_definition.gd`, `card_validator.gd` (RM-2 merged).
- `conductor/archive/20261221-signal-garden-sim-core/review.md` — RM-2 review, out-of-scope observations, and accepted conventions.
