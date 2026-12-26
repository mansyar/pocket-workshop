# Conductor Roadmap

<!-- next-rm-id: 19 -->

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

## Next

| id | title | type | priority | depends_on | track | origin |
| --- | --- | --- | --- | --- | --- | --- |
| RM-14 | Validate the redesigned art, UI, and audio with automated gates, human listening, and playtest | chore | medium | RM-10, RM-11, RM-12, RM-13 | 20261226-validate-redesigned-art-ui-audio | user |
| RM-17 | Restore Postcard saved label visibility on CompletionPanel | bug | medium | 20261226-validate-redesigned-art-ui-audio | — | implement:20261226-validate-redesigned-art-ui-audio |
| RM-18 | Polish RM-14 visual QA notes (StatusLabel ellipsis, Signal Labels offset, Garden Shed spacing, ErrorOverlay copy) | chore | medium | 20261226-validate-redesigned-art-ui-audio | — | implement:20261226-validate-redesigned-art-ui-audio |

## Later

| id | title | type | priority | depends_on | track | origin |
| --- | --- | --- | --- | --- | --- | --- |
| RM-15 | Evaluate optional palette expansion and larger-tile art direction | chore | low | RM-9, RM-12 | — | user |

## Dropped

| id | title | reason |
| --- | --- | --- |
| RM-4 | Author the 20-card progression, hints, and postcard metadata | completed in archived track 20261222-signal-garden-card-progression |
| RM-5 | Add versioned profile save, resume, settings, and Postcards collection | completed in archived track 20261222-signal-garden-profile-postcards |
| RM-6 | Add the seeded free-play Sandbox with presets and persistence | completed in archived track 20261222-signal-garden-seeded-sandbox |
| RM-7 | Produce the px art kit and synthesized audio kit, and apply the final garden presentation | completed in archived track 20261222-signal-garden-audio-presentation |
| RM-16 | Honor per-frame bloom flourish durations in Signal Garden runtime playback | folded into track 20261225-hero-board-play-ui-redesign (RM-10) |
