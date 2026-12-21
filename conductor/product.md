# Pocket Workshop — Product Definition

## Title

**Pocket Workshop** — MVP bench: **Signal Garden**

## Vision

Pocket Workshop is a cozy, all-ages pixel-art anthology of open-ended tinkering toys built in Godot 4. Players arrange small systems, run them, observe what happens, and adjust. Every bench shares one loop:

> **Arrange → run/observe → diagnose → adjust.**

The MVP ships **Signal Garden** as its first complete bench: a tile-based logic garden where players route **Water** and **Light** channels through eight tile types to make flowers bloom. Curated challenge cards and a seeded free-play sandbox are both available from the start.

A thin, future-proof shell — versioned save data, a bench registry entry, and a postcard-completion hook — lets later benches be added without reshaping Signal Garden. The workshop room, shelf, and other playable benches are deferred.

## Problem the Product Solves

Logic and systems-thinking games often feel like worksheets, rely on fail states and timers, or hide their learning value under heavy text. Cozy sandbox toys are inviting but can lack gentle structure or visible learning outcomes. Pocket Workshop combines toy-like experimentation, visual cause-and-effect, and optional challenge cards that make players feel clever without punishing them.

## Target Users

- **Primary:** All ages, anchored on curious kids aged 8+ and cozy puzzle-loving adults. Minimal reading, icon-first feedback, generous touch targets.
- **Secondary:** Parents and caregivers co-playing with younger children; educators looking for light, language-light logic and systems-thinking practice.
- **Not targeted initially:** Players seeking timed pressure, competitive scoring, or hardcore optimization; unsupervised children under 5.

## Core Use Cases

1. **Short curated play:** Open a card, build a solution in a few minutes, watch the garden bloom, and continue.
2. **Open-ended tinkering:** Switch to Sandbox, pick a blank or seeded garden, and experiment with no goal or failure state.
3. **Learning through visible feedback:** See where a signal stops, change one piece, and understand why the system changed.
4. **Cross-session resume:** Continue card progress or a sandbox layout later on Windows or Android.

## Goals & Success Metrics

The MVP is successful when:

- **Content:** 20 curated cards plus a seeded sandbox are playable end to end.
- **First-session clarity:** A new player lands on Card 1, places a tile, presses Grow, and sees a bloom within seconds — without external explanation.
- **Playtest retention:** Five external testers each play for at least 15 minutes without help; at least three ask to try another card.
- **Reliability:** Progress survives closing and reopening the game on Windows and Android 10+.
- **Fairness:** No dead ends, no fail screens, and no unclear signal failures.
- **Platform:** Windows build and arm64 Android APK both run and are checked on real hardware or an emulator.
- **Scope:** Delivered by a solo developer working part-time in roughly 4–6 weeks, with no cash budget.

## Core Flows

### New Player

1. Launch → land directly on **Card 1** with a tiny contextual prompt.
2. Place or rotate one tile → press **Grow** → signals pulse tick by tick → first flower blooms.
3. The next small prompt appears; the **Cards | Sandbox** switch is visible from the start.

### Challenge Card

1. Select a card → read a short goal and its optional constraints.
2. Place and rotate tiles from the palette; toggle valves and configure filters as needed.
3. Press **Grow** to run the deterministic tick-based signal simulation.
4. Observe where the Water and Light pulses traveled, stopped, or got filtered; undo, reset, or adjust.
5. When the card validator is satisfied, earn its postcard and move on. No failure screen, no timer.

### Sandbox

1. Switch to **Sandbox** → use a blank garden or a preset seed.
2. Place and rotate all eight tile types freely.
3. Run, pause, clear, and rebuild; layout and seed persist.

### Completion Hook

1. Solving a card emits a card-completed event.
2. The profile records the card and unlocks its postcard.
3. The hook is ready for a future workshop shelf but does not render one in the MVP.

### Returning Player

- Launch resumes the last active mode/card or sandbox layout.

## Signal & Puzzle Rules (Locked for MVP)

- **Channels:** Two independent boolean channels — **Water** (blue) and **Light** (gold). Sources and flowers are fixed board fixtures; each flower may require Water, Light, or both.
- **Simulation:** Deterministic, tick-based propagation.
- **Eight tile types:**
  1. **Straight** — passes incoming signals straight through.
  2. **Elbow** — turns incoming signals 90°.
  3. **Splitter** — distributes an incoming signal to multiple connected outputs.
  4. **Bridge** — allows two paths to cross without mixing channels.
  5. **Valve** — manually toggleable; open passes signals, closed blocks them.
  6. **Delay** — emits an incoming pulse one tick later.
  7. **Filter** — passes one chosen channel and blocks the other.
  8. **Gate** — passes its input signal(s) only while the control side receives any pulse.
- **Card success:** Each card defines target flowers that must bloom plus optional simple constraints such as “keep this flower closed” or “use at most N tiles.” Any wiring that satisfies the validator wins.
- **Hints:** One short hint per card (one line plus a pictogram), available at any time. Hints never affect postcards or completion.
- **Sandbox access:** All eight tile types are available in Sandbox from the start; cards introduce them gradually.

## Art & Audio Production Approach

### Art Pipeline

- **Primary tool:** `px` MCP. Recipes are versioned in the repository; rendered PNGs/spritesheets are the Godot-facing artifacts. No paid pixel editor is required.
- **Visual baseline:** 640×360 landscape base, 32×32 tiles, 16–24 color cozy palette, nearest-neighbor integer scaling.
- **Workflow:** Greybox the board and UI in Godot → validate layout and touch targets on Windows/Android → author px recipes for the tile atlas, world/effects sheet, UI sheet, icon, and splash → render and inspect → import into Godot.
- **Tiles:** Eight base tile types; in-engine 90° rotation handles orientations. State variants (valve open/closed, filter Water/Light, gate active/inactive) live in the same recipe family.
- **Postcards:** 20 small framed compositions built from existing flower, pulse, tile, and source sprites, with unique titles and Big Idea lines. No bespoke illustration set.
- **Fallback:** If a non-critical decorative piece becomes a time sink, CC0 assets are allowed with a license entry. Gameplay tiles and UI remain original.

### Audio Pipeline

- **Primary approach:** Original synthesized SFX with jsfxr/Bfxr, trimmed and normalized in Audacity; one optional soft ambient loop, CC0 or generated.
- **Formats:** 16-bit mono WAV for short SFX at 44.1 or 48 kHz; OGG Vorbis with looping enabled for the ambient track.
- **Mix:** Separate `SFX` and `Ambient` buses; ambient starts quieter; volume and mute controls live in Settings.
- **Cues:** `place`, `rotate`, `invalid` (soft nudge, never a harsh buzzer), `valve_toggle`, `pulse_hum` (loopable while signals run), `bloom`, `card_complete`, `ui_click`.
- **Licensing:** A root `CREDITS.md` records asset name, source, author, license, and modifications from day one.

## Scope

### In Scope for MVP

- Signal Garden as a complete standalone bench with the locked two-channel, eight-tile rules above, target board 7×7.
- 20 curated challenge cards, seeded sandbox, undo/reset, first-card tutorial prompts, one hint per card, and 20 postcards.
- Postcards unlock on card completion, each with a small pixel illustration, title, and one-line “Big Idea” note; reviewable in a simple **Postcards** list.
- Versioned local profile save with a Signal Garden section; persists card progress, postcards, sandbox layout and seed, and settings. Mid-simulation tick state is not saved.
- Thin shell: bench registry entry, postcard-completion hook, pause/settings, audio bus, shared UI theme.
- Pixel-art presentation using tile atlases/spritesheets created through `px`; minimal cozy audio kit: eight short cues plus one optional soft garden ambient loop. Placeholder audio is acceptable during development.
- Windows and Android 10+ (API 29), arm64-v8a, landscape-only builds with touch + mouse/keyboard support.
- Simple pixel-art app icon and splash derived from the flower/tile motif; no store-listing asset kit.

### Explicit Non-Goals for MVP

- No other playable benches, workshop room, or shelf.
- No online features, accounts, ads, analytics, cloud saves, or leaderboards.
- No in-game level editor or user-generated card authoring.
- No story campaign, dialogue trees, cutscenes, or voiced characters.
- No timed pressure, fail states, lives, or punitive scoring.
- No cross-bench currency, upgrades, gating, or shared stats.
- Seed-code social sharing is deferred; sandbox seed input/presets remain in scope.

## Constraints

- **Team and budget:** Solo developer, part-time, roughly 4–6 weeks for the MVP, no cash budget, no external artists or contractors.
- **Platforms:** Windows desktop plus Android phones and tablets (Android 10+, arm64-v8a), landscape-only, touch and mouse/keyboard.
- **Art:** Low-volume pixel art through the `px` MCP pipeline; no complex animation or bespoke illustration requirements.
- **Privacy:** Fully offline, no personal data collected.
- **Scope discipline:** One bench first; shell only as thin as the MVP requires.

## Integrations & External Dependencies

- No external services or APIs at runtime.
- No accounts, ads, analytics, or cloud storage.
- Engine: Godot 4.8 stable (pinned in `tech-stack.md`).
- Art creation: `px` MCP for recipes and rendered spritesheets.
- Save/settings stored locally on the device.
- Distribution channels and storefront packaging are outside MVP scope; Windows executable and arm64 Android APK are the deliverables.

## Risks & Unknowns

- **Scope creep and overbuilding the shell (top risk):** Mitigate with a hard MVP boundary and no hub/shelf work until Signal Garden is genuinely fun.
- **Worksheet feel:** Mitigate with cozy theme, tactile snapping, pulsing signals, bloom feedback, sound, and minimal text.
- **Challenge authoring and difficulty curve:** Mitigate with playtesting, multiple valid solutions via constraint-based validation, and validator tests.
- **Simulation clarity:** Players may not understand why a signal stopped. Mitigate with visible pulse paths and clear blocked-tile feedback.
- **Android and cross-platform friction:** Mitigate with landscape-first layout, large touch targets, early export checks, and Android 10+ arm64 verification before declaring MVP done.
- **Solo capacity:** The 4–6 week target is tight; content count or hint/audio polish may be adjusted if needed, without expanding scope.

## Resolved Decisions & Assumptions

All product-level open questions are resolved:

- Signal model and tile set: two channels with the eight-tile set above.
- Card success: mixed constraints, any valid solution passes.
- Hints: one always-available hint per card, no penalty.
- Audio: eight cues plus one optional ambient loop.
- Android: Android 10+ (API 29), arm64-v8a, landscape-only, simple icon and splash.
- Postcards: pixel illustration, title, one-line Big Idea note, simple list.
- Art pipeline: `px` MCP recipes, 640×360 / 32×32 tiles / 16–24 color palette, postcards composed from existing sprites.
- Audio pipeline: original synthesized SFX plus CC0 or generated ambient loop.

Remaining working assumptions:

- The developer has Godot 4.8 stable and working Android export tooling plus an Android 10+ arm64 device or emulator.
- UI language is English for the MVP, with strings kept externalizable for later localization.
- A single local profile is sufficient.
- Card tuning details — exact tile edge geometry, tick rate, final 20-card list, and exact postcard illustrations — are implementation details resolved in the first track spec, not product-level open questions.
- Art and audio assets are original or properly licensed.
- Android verification may use a physical device or emulator.
