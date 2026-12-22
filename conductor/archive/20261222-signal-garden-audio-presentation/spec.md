# Apply the final garden presentation and synthesized audio kit — Specification

> Requirements are stable. Once an `FR`, `NFR`, or `AC` ID is approved, do not
> renumber it. If a requirement is removed, mark it `Withdrawn` instead of
> deleting it.

## Overview

This track completes the last MVP feature gap: it adds an original synthesized
SFX and ambient audio kit with `AudioDirector` playback, wires cues to gameplay
and UI events, finalizes the `px` wordmark, app icon, boot splash and art
presentation polish, and resolves four small RM-6 UI/UX debts.

## Problem / Motivation

The playable build currently has Master/SFX/Ambient volume and mute buses but
no audio assets, no cue playback or ambience, a placeholder app icon, no
wordmark, and several known polish defects: the 8-tile tray overflows the
640px viewport by 4px, hint-open state can survive a Cards-to-Sandbox tab
change, unused legacy Sandbox keys remain, and clearing an empty Sandbox uses
slightly imprecise reset copy. Without this track, RM-8 would playtest and
release a build with unfinished presentation and no sound.

## Goals & Success Metrics

- **Goal:** Finish the original audio kit and runtime playback plus the final
  brand/garden presentation with no new runtime dependencies.
- **Metric:** All 8 SFX WAVs and 1 ambient OGG load in Godot; AudioDirector
  playback/ambient/pulse-hum tests pass; wordmark, icon, and splash render from
  `px` recipes and are displayed; the 8-tile tray fits the 640x360 viewport
  with 44x44 targets; the coverage gate and both platform exports pass; visual
  evidence and human audio-listening sign-off are recorded.

## Scope

### In Scope

- Original synthesized 8-cue SFX kit and soft ambient loop, committed synthesis
  script, provenance, and credits.
- `AudioDirector` cue playback, ambient loop, `pulse_hum` lifecycle, and
  gameplay/UI cue wiring.
- Bespoke `px` wordmark, final app icon and boot splash, recipe/presentation
  audit and polish.
- Four RM-6 UI/UX fixes: 8-tile tray overflow, hint overlay tab-switch state,
  unused Sandbox keys/constants, clearer empty-Clear copy.
- Tests, visual/audio evidence, and documentation updates for the audio/art
  changes.

### Out of Scope

- RM-8 cross-platform QA, playtest fixes, release workflow, and `v0.1.0`
  version bump.
- `ProfileStore` unchanged-profile disk-write optimization (deferred).
- Full `px` art rewrite, postcard illustration redesign, new cards or gameplay
  rules.
- New settings/toggles/screens, extra audio tracks, localization expansions,
  network/external audio services, or CC0 downloads.

## Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | Commit eight original SFX as 16-bit mono PCM WAV at 44.1/48 kHz under `assets/audio/sfx/`: `place.wav`, `rotate.wav`, `invalid.wav`, `valve_toggle.wav`, `pulse_hum.wav`, `bloom.wav`, `card_complete.wav`, `ui_click.wav`. Each is short (<= 2 s; `pulse_hum` loopable) with no clipped samples and a gentle ceiling; `invalid` is a soft nudge. | must |
| FR-2 | Commit one original soft garden ambient loop as looping OGG Vorbis at `assets/audio/ambient/garden_ambience.ogg` (12-30 s, seamless-loop playback). | must |
| FR-3 | Commit a deterministic, documented local synthesis script under `tools/audio/` (Python + numpy/scipy + installed ffmpeg) that regenerates all nine audio files without network access; committed assets are canonical. | must |
| FR-4 | Record all audio assets in `CREDITS.md` with asset name, original synthesis source/script, author/project, CC BY 4.0 license and modifications; remove the "no audio assets yet" statement. | must |
| FR-5 | Extend `AudioDirector` with a cue catalog and one-shot `play_cue` playback on the `SFX` bus for all eight cue names; overlapping cues are supported; unknown cues/missing streams warn and skip without crashing; no new settings or UI. | must |
| FR-6 | Ambient loop starts after settings load on the `Ambient` bus, loops continuously across Cards, Sandbox, Postcards and Garden Shed at reduced gain relative to SFX, and follows existing Master/SFX/Ambient volumes and mute; it stops cleanly on exit/tests and remains headless-safe. | must |
| FR-7 | `pulse_hum` loops while signal playback is actively running, at most one instance at a time, and stops on pause/stop/completion/tab switch/scene exit; it uses the SFX bus and respects SFX volume/mute. | must |
| FR-8 | Cue events: `place` on successful tile placement; `rotate` on successful rotation; `invalid` on rejected placement, blocked cell or failed board action; `valve_toggle` on valve open/close, filter switch or gate toggle; `bloom` when flowers bloom (deduplicated to one cue per playback tick); `card_complete` once on a newly completed card (not on load/restore); `ui_click` on buttons, tabs, toggles and navigation in play, Garden Shed and Postcards (not slider drags or timer ticks). | must |
| FR-9 | All audio is supplementary: every cue has a visual counterpart, no information is audio-only, Reduced Motion still leaves audio active, and audio never affects gameplay outcomes. | must |
| FR-10 | Automated tests cover cue catalog/playback, ambient start/stop/looping, pulse-hum lifecycle, cue event mapping, missing-asset/unknown-cue behavior and headless safety; existing bus volume/mute tests remain green. | must |
| FR-11 | Create a bespoke `px` wordmark recipe under `art/recipes/ui/` (proposed `ui_wordmark_pocket_workshop.px.json`) rendered to `assets/art/ui/ui_wordmark_pocket_workshop.png`, palette-limited and readable at 1x on 640x360. | must |
| FR-12 | Replace the placeholder app icon and finalize the boot splash using `px` recipes/renderings derived from the wordmark/seed-sprout motif; update `CREDITS.md` asset descriptions so the icon is no longer labeled placeholder. | must |
| FR-13 | Audit the existing `px` recipes/renderings for palette consistency and presentation defects; any changed recipe is re-validated and re-rendered through `px` (recipe-first, no gameplay art rewrite). | should |
| FR-14 | Display the wordmark on the Garden Shed/pause page alongside readable page text; wordmark is also used by the app icon and splash; first launch still opens Card 1 with no wordmark gate. | must |
| FR-15 | With an 8-tile tray, every tray slot fits within the 640x360 viewport and safe margins with no horizontal overflow while retaining at least 44x44 logical hit targets. | must |
| FR-16 | Switching Cards -> Sandbox clears hint-open state centrally in the controller (keyboard/tab/navigation paths included); returning to Cards shows the hint closed with no stale overlay. | must |
| FR-17 | Remove unused legacy `SG_LABEL_SANDBOX_TITLE` / `SG_LABEL_SANDBOX_BODY` CSV keys, generated translation entries and controller constants; no code/tests reference them. | should |
| FR-18 | Clearing an already-empty Sandbox (blank or seeded plot) shows a clear-appropriate gentle sentence-case message distinct from `SG_RESULT_RESET_UNCHANGED`; Cards reset keeps its existing message. | should |
| FR-19 | Update user/developer docs (`README.md`, `CHANGELOG.md`, `CREDITS.md`, `conductor/tech-stack.md`, and affected product docs through the doc-sync step) for the audio pipeline, final art/brand and presentation changes. | must |

## Non-Functional Requirements

| ID | Requirement |
| --- | --- |
| NFR-1 | Audio generation is reproducible and local: no new runtime dependencies, no network downloads, fixed synthesis seeds/parameters; Python/ffmpeg are development-only tools. |
| NFR-2 | Audio format/level safety: 16-bit mono WAV SFX at 44.1/48 kHz with peak at or below -1 dBFS and no clipped samples; OGG Vorbis ambient; ambient sits quieter than SFX; no loud or startling cues. |
| NFR-3 | Runtime reliability/performance: capped reusable SFX voice pool, one ambient player, one pulse-hum player, no stream creation per frame; missing buses/assets degrade with warnings, never crashes; headless boot/tests clean. |
| NFR-4 | Accessibility/UI quality preserved: 44x44 targets, no color-only or audio-only feedback, no essential text baked into images except the brand wordmark, custom Storybook Garden chrome only, Reduced Motion remains functional. |
| NFR-5 | Art constraints: new/changed art authored as `px` recipes under `art/recipes/`, rendered PNGs under `assets/art/`, Warm Garden Morning 20-color palette, nearest-neighbor pixel presentation. |
| NFR-6 | Export/package hygiene: development-only `tools/` and `art/recipes/` are excluded from Windows/Android exports while audio/art assets are included; both exports succeed. |
| NFR-7 | Offline and licensing: fully offline at runtime; all audio/art original under CC BY 4.0; provenance recorded in `CREDITS.md`; no third-party asset downloads. |

## Acceptance Criteria

| ID | Criterion | Verifies |
| --- | --- | --- |
| AC-1 | All eight SFX files exist, load as 16-bit mono WAV at a supported sample rate, are within duration limits with no clipped samples, and the synthesis script regenerates them offline. | FR-1, FR-3, NFR-1, NFR-2 |
| AC-2 | Ambient OGG exists, loads as looping `AudioStreamOggVorbis`, is within 12-30 s, and regenerates from the script. | FR-2, FR-3, NFR-2 |
| AC-3 | `CREDITS.md` records all nine audio assets/source/license and tech-stack reflects the Python + ffmpeg audio pipeline. | FR-4, FR-19, NFR-7 |
| AC-4 | `AudioDirector.play_cue` plays every known cue on the SFX bus, tolerates unknown/missing cues with warnings, and is safe headless. | FR-5, FR-10, NFR-3 |
| AC-5 | Ambient starts on startup after settings load at reduced gain, loops across screens, respects volume/mute, and stops cleanly on exit. | FR-6, FR-10, NFR-2 |
| AC-6 | Pulse hum starts/stops with active simulation lifecycle and at most one instance exists. | FR-7, FR-10, NFR-3 |
| AC-7 | Gameplay/UI event tests confirm the FR-8 cue mapping, visual counterparts, deduplicated bloom, newly-completed-only `card_complete`, and no slider-drag click spam. | FR-8, FR-9, NFR-4 |
| AC-8 | Full automated gate passes with new AudioDirector/UI tests and coverage >= 80% lines / >= 70% branches; headless import and smoke boot are clean. | FR-10, NFR-3 |
| AC-9 | Wordmark, final icon and boot splash render from valid `px` recipes; palette/histogram checks pass; existing recipes were audited and changed recipes re-validated/rendered. | FR-11, FR-12, FR-13, NFR-5 |
| AC-10 | Garden Shed/pause page shows the wordmark with readable page title; app icon and splash use the final pieces; first launch still opens Card 1. | FR-14, NFR-4 |
| AC-11 | An 8-tile tray test asserts every slot is inside the 640x360 viewport/safe margins and >= 44x44; visual evidence shows no overflow. | FR-15, NFR-4 |
| AC-12 | Controller and scene tests prove Cards -> Sandbox clears hint state and returning to Cards shows no stale overlay. | FR-16 |
| AC-13 | Legacy Sandbox title/body keys, translation entries and constants are gone with no remaining references; resource import is clean. | FR-17 |
| AC-14 | Empty Clear on blank and seeded Sandbox plots shows the new gentle clear-specific message; Cards reset unchanged copy remains; translation/CSV tests pass. | FR-18, NFR-4 |
| AC-15 | Visual evidence covers Cards with 8-tile tray, Sandbox, Garden Shed with wordmark, Postcards, icon/splash; Windows release and Android debug exports pass; docs updated; human audio-listening check recorded. | FR-19, NFR-6, NFR-2, NFR-4 |

## Edge Cases

- Missing or corrupt audio file, missing bus, or no audio device/headless: warn
  and continue; gameplay, tests and boot never fail.
- Rapid/overlapping SFX, slider drags, multiple blooms in one tick: voice pool
  caps cleanly, no leaks or clipping; one bloom cue per tick.
- Playback pause/stop/completion/reset, tab switch, scene exit and app quit
  while `pulse_hum` or ambient is active: active loops stop or fade cleanly with
  no stale players.
- Mute or zero volume during playback: silent as expected; restoring
  volume/mute resumes without new settings or stuck loops.
- Empty Clear pressed on Blank plot, on a seeded plot after clearing all tiles,
  or while playback is running: playback stops, gentle clear copy appears, no
  undo snapshot for a no-op.
- Hint open while switching tabs via keyboard shortcut, direct controller call
  or profile restore: state clears centrally; returning to Cards does not show
  a stale overlay.
- 8-tile tray on 640x360 and Android safe areas: all slots visible with 44x44
  targets; keyboard focus order remains valid.
- Wordmark at icon scale (64x64) and splash scale (256x144): remains legible or
  uses a motif-led composition; no unreadable tiny text; visual evidence records
  approval.
- Reduced Motion enabled: bloom/visual flourish reduces as before while audio
  cues still play and visual counterparts remain visible.
- Loading a profile with completed cards: `card_complete` does not fire; no
  ambient/pulse loop duplication on scene reload.

## Dependencies

- **Tracks:** `20261221-signal-garden-board-ui` (RM-3, required by roadmap),
  plus `20261222-signal-garden-profile-postcards` (RM-5) and
  `20261222-signal-garden-seeded-sandbox` (RM-6) for the settings UI and
  Sandbox/hint code touched here. All are complete and merged on `main` @
  `fd2fc3d`.
- **External:** none. Python 3.13, numpy/scipy and ffmpeg are already available
  local development tools; no runtime service, download or credential is
  required.

## Open Questions & Assumptions

- **Assumption:** Approved audio pipeline is committed Python + numpy/scipy
  synthesis with ffmpeg OGG encoding instead of unavailable Bfxr/Audacity;
  `tech-stack.md` is updated to record this pipeline.
- **Assumption:** Ambient starts at boot after settings load, loops across all
  screens, uses reduced player gain (e.g., about -8 dB relative to SFX) while
  the existing Ambient bus setting remains authoritative; no new settings/UI.
- **Assumption:** `pulse_hum` is a loopable WAV started only while simulation
  playback is actively running; pause/stop/completion/tab switch stops it. It
  uses the SFX bus.
- **Assumption:** Cue mapping follows FR-8; `invalid` is reserved for rejected
  placements/blocked cells/failed board actions and is not used for ordinary UI
  clicks.
- **Assumption:** `bloom` is limited to one cue per playback tick;
  `card_complete` fires only for newly completed cards.
- **Assumption:** Proposed asset paths and recipe names
  (`ui_wordmark_pocket_workshop`, `assets/audio/sfx/*.wav`,
  `assets/audio/ambient/garden_ambience.ogg`, `tools/audio/synth_audio.py`) are
  used unless legibility or tooling requires a recorded deviation.
- **Assumption:** RM-6 scope is the four agreed visual/UX fixes only; the
  unchanged-profile disk-write optimization stays deferred.
- **Assumption:** Human listening is a workflow manual exception; the agent
  supplies waveform/duration/loudness/format evidence and flags the
  gentle-direction confirmation before MVP sign-off.

## References

- `conductor/product.md` — Art & Audio Production Approach, Audio Pipeline,
  MVP success criteria.
- `conductor/product-guidelines.md` — Wordmark and App Icon, px UI recipes,
  accessibility, copy rules.
- `conductor/tech-stack.md` — audio storage/pipeline, art pipeline, exports.
- `conductor/workflow.md` — verification layers, manual exceptions, docs sync.
- `conductor/archive/20261222-signal-garden-seeded-sandbox/review.md` — RM-6
  review debt: tray overflow, hint state, legacy keys, empty-Clear copy.
- Existing code/assets: `autoload/audio_director.gd`, `default_bus_layout.tres`,
  `games/signal_garden/ui/play_scene.gd`, `games/signal_garden/ui/play_controller.gd`,
  `games/signal_garden/ui/board_view.gd`, `games/signal_garden/ui/garden_shed_page.gd`,
  `common/i18n/sg_strings.csv`, `art/recipes/`, `assets/art/`, `CREDITS.md`.
