# Product Guidelines

## Experience Principles
1. **Tinkering, not testing.** Players arrange, run, watch, and adjust. There are no fail screens, lives, timers, or punitive scores.
2. **The UI is part of the garden.** Every panel, button, label, and transition should feel drawn from the same storybook garden world as the flowers and signals. No generic chrome.
3. **Make cause and effect visible.** A player should be able to see where a signal starts, where it stops, and what changed after one edit.
4. **One idea per card.** Each card introduces or combines a small number of ideas; Sandbox is always there for free experimentation.
5. **Short sessions, low friction.** A new player is playing within seconds; a returning player resumes where they left off.
6. **All ages by design.** Plain language, generous targets, gentle feedback, and respect for the player's time and attention.

## Voice & Tone
- **Warm, concise, quietly playful.** Short one-line goals and hints in plain, friendly language with a light playful touch.
- **No jargon, no exclamation overload, no condescension.** Write so a card can be read aloud to a child and still feel natural to an adult.
- **Never shame the player.** Avoid “Wrong,” “Error,” “Fail,” and buzzers. Prefer “Not blooming yet,” “Needs Water,” or “Try one more turn.”
- **Direct and inviting.** Goals use short imperative sentences: “Bloom both flowers.” “Keep the valve closed.”
- **Quiet personality in empty states and labels.** A little warmth is welcome; jokes must not carry essential meaning.

## Visual Identity: Storybook Garden
### Core Direction
**Storybook garden:** each screen reads like a page from a cozy garden picture book. Rounded cream paper panels, dark bark outlines, vine corner flourishes, floating wooden sign labels, and picture-book framing hold the pixel garden world. The UI feels illustrated into the world, not laid over it.

### Palette — Warm Garden Morning
- 16–24 colors total.
- Anchors: moss and leaf greens, terracotta, warm cream paper, clear sky blue for Water, brass gold and amber glow for Light, dark bark outlines.
- Accents are used sparingly; goal and feedback states use value and shape shifts, not just hue shifts.
- Final hex values are fixed during the first art recipe track; any new color must enter through the central palette file, not ad hoc.

### Typography
- **Body and UI font:** a verified SIL Open Font License pixel font — primary candidate **Pixelify Sans** — bundled with its OFL license text and recorded in `CREDITS.md`. Verify the actual license file before bundling; choose another verified OFL pixel font if readability at 16px fails playtesting.
- **Wordmark/title:** rendered in `px` as a bespoke pixel wordmark used on the app icon, splash, and pause page.
- **Sizes:** body and button text at a grid-aligned 16px base size at 640×360; headings may use 24px or the px wordmark; essential text is never baked into PNG art.
- **Hierarchy:** one clear title per panel, one-line goals, short supporting text; no dense paragraphs.

### Shape and Icon Language
- Rounded cream panels with 1px–2px dark bark outlines, subtle 2-tone shading, and sparse leaf/vine corner details.
- **Water** always carries a droplet mark and cool sky-blue color.
- **Light** always carries a sun/star mark and warm amber-gold color.
- Channel identity is always **color + icon + shape**. Tile types have distinct silhouettes so they remain readable in grayscale.
- Icons are simple, bold pixel silhouettes with consistent outline weight and no fine detail below 16px.

### No Generic Chrome Rule
- **No stock Godot controls, default Theme, default buttons, debug overlays, or placeholder panels in any playable build.**
- Greybox UI is permitted only while validating layout; it must be replaced by the `px`-authored Theme and UI sheets before a phase is accepted.
- Every shipped UI piece must be reviewed for storybook-garden coherence, readable contrast, and touch-target size.

## UI/HUD Components & Behavior

### Board Frame
The garden page sits inside a rounded storybook frame with subtle vine corners and a wooden sign label for the current card or sandbox seed. Signals and flowers remain the visual focus; frame ornament stays outside the interactive grid.

### Card Header (Seed Packet / Storybook Page)
- Card title, a small illustration or seed-packet emblem, and a one-line goal.
- The goal stays visible during play so the player never has to remember it.
- Optional small rule icons (for example “keep closed” or “max tiles”) appear beside the goal with short labels.

### Mode Switch
- **Cards** and **Sandbox** appear as two large storybook tabs or wooden signposts, always visible on the main screen.
- The active tab is visibly raised/colored and marked with an icon, not color alone.
- No hidden menu is required to switch modes.

### Tile Tray
- A wooden garden tray along the bottom (or side on wider layouts) holding the available tiles for the current context.
- Each slot shows the tile silhouette, channel icon(s), and supports a hit area of at least **44×44 logical pixels** via padding beyond the 32×32 visual tile.
- The selected tile lifts slightly with a warm glow and a text label.
- Cards show only the tile types available on that card; Sandbox exposes all eight.

### Primary Actions
- **Grow:** the largest, warmest action — a brass watering can / pump medallion or storybook button with a Water-and-Light motif. Pressing it runs the deterministic simulation and replays cleanly on a second press.
- **Undo / Reset:** smaller paper-tag style buttons adjacent to Grow. Undo steps back through the card’s placement history; Reset returns the board to its starting layout.
- **Run state:** when the simulation is running or paused, the button and frame show a clear icon + text state (for example “Growing…” / “Paused”). Never rely on motion alone.

### Hint — Seed Note
- A folded seed-note button is always visible and always available.
- Pressing it unfurls one short hint for the current card; closing it returns to the same board state.
- Hints carry no cost, penalty, or stamp downgrade.

### Feedback
- **Blocked or incomplete signal (default):** the pulse fades with a soft storybook puff, and the blocking tile gives a tiny wobble. No red X, buzzer, or “Wrong!” text.
- **Optional diagnostic labels:** a settings toggle adds small icon + label cues such as “Needs Water” or “Needs Light” near a blocked tile, plus clearer source/target markers.
- **Bloom:** a warm petal-open flourish, a soft chime, and a brief glow; skippable or reduced via the Reduced Motion setting.
- **Card complete:** the solution settles, the flower(s) stay bloomed, and a postcard stamp lands in the postcard list. No modal wall of text; a small “Postcard saved” note and the next-card action are enough.
- The locked/solved state of a card always has an icon or shape marker in addition to tint.

### Postcards — Scrapbook List
- A simple scrapbook-style list of 20 postcards.
- Each postcard shows: a small pixel illustration composed from existing flower, pulse, tile, and source art; a title; and a one-line **Big Idea** note.
- Locked postcards appear as muted page silhouettes with their title hidden or shown as a blank stamp, not as a numeric progress score.
- No grading, completion percentage pressure, or leaderboard. The future workshop shelf is not part of the MVP.

### Pause / Settings — Garden Shed Page
A storybook paper panel styled like a garden shed noticeboard, reachable from every screen with a large icon button and `Esc`/Back:
- **Audio:** Master, SFX, and Ambient sliders, with a mute toggle. Custom controls only.
- **Accessibility:** Reduced Motion toggle; Signal Labels toggle (default off).
- **Display (Windows):** Borderless fullscreen / Windowed toggle (`F11` or `Alt+Enter` shortcut as well).
- **Progress:** Reset progress action behind a clear confirmation.
- **Navigation:** Resume, and (when applicable) Back to Cards/Sandbox.
- On Android, the system Back button opens Pause/Back rather than abruptly quitting.

### Wordmark and App Icon
- The **Pocket Workshop** wordmark is a px-authored pixel piece used on the app icon, splash, and pause page.
- First launch still lands directly on Card 1; the wordmark does not gate play.

## UX Principles & Interaction Patterns
- **Start playable:** new players land on Card 1 with one tiny contextual prompt; returning players resume their last active card or sandbox layout.
- **Primary tile interaction:** tap/click a tray tile to select it, then tap/click a board cell to place it. Tap/click a placed tile to select it; use the large **Rotate** button (90° clockwise) to turn it. Dragging is an optional desktop shortcut, never required.
- **No hover-only, right-click-only, double-tap-only, or multi-touch-only actions.** Every action has a visible, tappable control.
- **Undo and Reset are always reachable** during play; no action should feel like it destroys progress.
- **Simulation is explicit:** Grow triggers the run; the player can watch the pulse tick by tick. Nothing moves or punishes while the player is thinking.
- **No fail states, no timers, no lives, no scores.** Feedback is a nudge toward the next experiment.
- **Autosave everything that matters:** card completion, postcards, sandbox layout/seed, settings, and last active mode/card.
- **Shortcuts are accelerators, not requirements:** `Space` = Grow/Replay, `Ctrl+Z` = Undo, `H` = Hint, `Esc` = Pause/Back, `F11`/`Alt+Enter` = fullscreen toggle. All are listed in Pause/Settings and every one has a visible button equivalent.
- **One screen at a time:** no nested inventories, dialogue trees, or multi-step menus for core play.

## Accessibility — Broad All-Ages Baseline
- **Never color alone:** Water versus Light, tile types, selected states, and locked/solved states are distinguished by icon, shape, or text as well as color.
- **Contrast:** meet WCAG AA for text (4.5:1 for body text, 3:1 for large text) and 3:1 for essential UI boundaries and graphics against their backgrounds.
- **No audio-only information:** every cue has a visual counterpart; no essential voice or speech; no loud startling sounds.
- **Reduced Motion toggle:** reduces or removes wobble, particle bursts, floating labels, bloom flourishes, and ambient motion. Essential signal flow remains readable as a simple discrete highlight step, step by step.
- **No rapid flashing or screen shake;** flashing stays below 3 Hz and is never used for core feedback.
- **Large touch targets:** minimum 44×44 logical pixels for interactive controls, with spacing between adjacent targets.
- **Safe areas:** respect Android display cutouts, rounded corners, and gesture insets; keep essential UI inside a 16px base-resolution safe margin.
- **Readable text:** at least 16px body/UI size at 640×360, high-contrast palette pairings, no essential text baked into images.
- **No precision demands:** no timed taps, swipe gestures, or pixel-hunting; optional pointer features never gate progress.
- **Keyboard focus:** desktop controls show a visible focus ring and can be reached without a mouse.
- **Hints and Pause always reachable:** no state locks the player out of help, settings, or back navigation.

## Design System & Component Conventions
- **Theme:** a single custom Godot `Theme` resource (for example `common/ui/storybook_theme.tres`) styles every Control. Stock Godot controls must not appear in playable scenes.
- **px UI recipes:** organized in `art/recipes/ui/` — panels and 9-slice frames, buttons, tabs, sliders, toggles, icon set, seed note, postcard frames, wordmark/title. Rendered PNGs live under `assets/art/ui/`.
- **Naming:** `snake_case`; `ui_` prefix for shared theme pieces, `sg_` prefix for Signal Garden-specific pieces; palette ramps live in one named palette recipe.
- **Sizes:** layout on an 8px grid at 640×360; 16px body text; 32×32 tile art; 44px minimum hit areas; 9-slice margins defined in the recipe metadata.
- **States:** every interactive component has default, hover, pressed, focus, and disabled states; selected states use an additional shape/icon marker.
- **Semantic colors:** one palette source defines Water, Light, bloom/success, muted bark, paper, and ink; UI code references semantic tokens through the Theme, never raw hex values inline.
- **Motion tokens:** tactile snaps and hover/press feedback around 120–250ms ease-out; no long blocking transitions; all animations honor Reduced Motion.
- **One component per user job:** no duplicate almost-identical buttons; if a new UI pattern is needed, add it to the Theme and px UI set, not as a one-off scene hack.

## Content Style & Terminology
### Glossary

| Term | Meaning / Usage |
|---|---|
| **Card** | A curated challenge with a goal and optional constraints. |
| **Goal** | A one-line objective shown in the card header. |
| **Tile** | A placeable garden piece: Straight, Elbow, Splitter, Bridge, Valve, Delay, Filter, Gate. |
| **Tray** | The palette of available tiles. |
| **Grow** | The primary action that runs the signal simulation. |
| **Signal** | A Water or Light pulse travelling through tiles. |
| **Pulse** | One tick of signal movement/activation. |
| **Bloom** | A target flower receiving its required signal. |
| **Hint** | One optional short nudge delivered on a seed note. |
| **Sandbox** | Free-play mode with seeded layouts and no goal. |
| **Seed** | A deterministic sandbox layout identifier/preset. |
| **Postcard** | The collectible summary of a solved card. |
| **Big Idea** | The one-line learning takeaway on a postcard. |

### Copy Rules
- Sentence case for titles, labels, and buttons.
- Use “Not blooming yet” or “Needs Water/Light” instead of negative error language.
- Hints are 1–2 short sentences, action-oriented: “Try turning the Elbow toward the flower.”
- Big Idea notes are one short sentence, no more than roughly 12–16 words: “A signal only moves when its path is complete.”
- Avoid jargon (boolean, logic gate, state machine, tick rate) in player-facing text; describe behavior instead.
- Keep icon labels consistent with the glossary and reuse the same terms across cards, hints, settings, and postcards.
- No external references, memes, or culture-specific idioms that would age badly or translate poorly.

## Platform Conventions
### Windows Desktop
- Starts in **borderless fullscreen** at native monitor resolution using non-exclusive fullscreen; the 16:9 playfield scales with nearest-neighbor and letterboxes on non-16:9 displays.
- `F11` / `Alt+Enter` toggles borderless fullscreen and a resizable 1280×720 window; the choice is saved.
- `Esc` opens Pause/Back; hover may show a preview or tooltip but never reveals required information.
- Mouse and keyboard fully supported; visible focus ring on keyboard navigation.

### Android
- Landscape-only, immersive fullscreen, safe-area aware.
- Touch is primary: large targets, tap-to-select / tap-to-place, explicit Rotate button; drag is optional.
- System Back opens Pause/Back; app backgrounding preserves state.
- No hover-dependent affordances; no multi-finger gestures required.

### Both
- Autosave on every meaningful state change; no manual save button.
- No surprise dialogs; the only confirmation is for destructive actions such as Reset Progress.
- No online prompts, account upsells, or external links in the MVP.

## Internationalization & Localization
- MVP ships in **English only**, but every player-facing string is externalized from day one in Godot translation keys/JSON — never hardcoded in scenes or GDScript and never baked into PNGs.
- The only baked-text exceptions are the brand wordmark/logo and non-linguistic icons.
- Postcard titles and Big Idea lines come from data files, not from rendered illustrations.
- Layouts allow at least ~30% text expansion without breaking buttons or card headers.
- Copy avoids wordplay and culture-specific references so future translations stay straightforward.

## Legal, Privacy & Compliance
- **All-ages content:** no violence, scary imagery, gambling/loot boxes, ads, chat, external links, or manipulative engagement mechanics.
- **Privacy by design:** fully offline; no accounts, analytics, telemetry, ads, or personal data collection. Progress and settings exist only in the local profile; Reset Progress clears them after confirmation.
- **Asset provenance:** original code under MIT; original art/audio under CC BY 4.0; third-party assets only under compatible licenses (CC0, OFL, etc.) with attribution in `CREDITS.md`; bundled font includes its OFL text; no unlicensed references or assets.
- **No formal certification claims:** the accessibility baseline is a design commitment, not a claim of WCAG or platform certification.

## Open Questions & Assumptions
- **No unresolved guideline questions.**
- Assumptions:
  - **Pixelify Sans (OFL)** is the primary UI font candidate, pending final verification of its bundled license and readability at 16px; another verified OFL pixel font may be substituted without changing the design system.
  - Final 16–24 hex values for the warm garden morning palette are chosen during the first art recipe track and recorded in the palette recipe.
  - Storybook frame ornaments, icon silhouettes, and component 9-slice margins are refined through `px` renders during the first UI track.
  - English-only MVP; translation-ready structure as described above.
  - “Signal Labels” defaults to off; the player can enable it in Pause/Settings at any time.
