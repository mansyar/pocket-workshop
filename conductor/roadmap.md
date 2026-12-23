# Conductor Roadmap

<!-- next-rm-id: 17 -->

> Planned and future work. The roadmap stores **intent** — ordering, priority,
> and dependencies — not live state. `conductor-status` joins every entry whose
> `track` column is filled to that track's real metadata and registry state, so
> this file never has to be kept in sync by hand. Reorder rows within a bucket
> to set sequence. The roadmap is forward-looking: when a track completes, the
> completion commit removes its row — there is no Done bucket. Abandoned tracks
> move to `Dropped` with an `abandoned after <track-id>` reason. Use
> `conductor-roadmap` to add, refine, promote, or drop items; do not hand-edit
> the `id` or `track` columns.

## Now

| id | title | type | priority | depends_on | track | origin |
| --- | --- | --- | --- | --- | --- | --- |
| RM-9 | Rework Signal Garden pixel-art recipes for readability, seam-free 9-slices, and animation | bug | high | — | 20261222-signal-garden-pixel-art-rework | user |
| RM-10 | Redesign the 640x360 play UI around a hero garden board and compact storybook workbench | feature | high | RM-9 | — | user |
| RM-11 | Upgrade the synthesized audio kit and runtime cue behavior for balanced, mobile-audible, seamless sound | bug | high | — | — | user |

## Next

| id | title | type | priority | depends_on | track | origin |
| --- | --- | --- | --- | --- | --- | --- |
| RM-12 | Standardize the 24x24 icon family and refresh the wordmark, app icon, and boot splash | feature | high | RM-9 | — | user |
| RM-13 | Replace random postcard sticker scatter with deterministic storybook vignette compositions | feature | medium | RM-10 | — | user |
| RM-16 | Honor per-frame bloom flourish durations in Signal Garden runtime playback | bug | medium | 20261222-signal-garden-pixel-art-rework | — | review:20261222-signal-garden-pixel-art-rework |
| RM-14 | Validate the redesigned art, UI, and audio with automated gates, human listening, and playtest | chore | medium | RM-10, RM-11, RM-12, RM-13 | — | user |

## Later

| id | title | type | priority | depends_on | track | origin |
| --- | --- | --- | --- | --- | --- | --- |
| RM-15 | Retire stale boot art and evaluate optional palette expansion and larger-tile art direction | chore | low | RM-9, RM-12 | — | user |

## Dropped

| id | title | reason |
| --- | --- | --- |
| RM-4 | Author the 20-card progression, hints, and postcard metadata | completed in archived track 20261222-signal-garden-card-progression |
| RM-5 | Add versioned profile save, resume, settings, and Postcards collection | completed in archived track 20261222-signal-garden-profile-postcards |
| RM-6 | Add the seeded free-play Sandbox with presets and persistence | completed in archived track 20261222-signal-garden-seeded-sandbox |
| RM-7 | Produce the px art kit and synthesized audio kit, and apply the final garden presentation | completed in archived track 20261222-signal-garden-audio-presentation |
