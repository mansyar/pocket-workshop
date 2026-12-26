# Release checklist

Status: this checklist is prepared for the MVP release. No release tag has
been pushed and no GitHub Release has been published. Automated pre-tag
validation runs executed on 2026-12-26 against `main` (`38ceb6d`, post
RM-10–RM-13) are recorded below as part of RM-14 Phase 1. Those local runs are
not a release sign-off. The five human-only signoffs at the end of this file
are pending and have not been performed.

## Automated gates

Run every gate on the exact release commit before tagging. Stop if any gate
fails and fix forward on a branch. Do not mark a release ready from an older
commit.

The full local gate chain is:

```sh
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && python tools/audio/synth_audio.py --verify && C:\Godot\godot_console.exe --headless --path . --import && C:\Godot\godot_console.exe --headless --path . --quit-after 2
```

On Windows, invoke `C:\Godot\godot_console.exe` instead of `godot` so
import, smoke, and export commands wait synchronously until completion.

| Gate | Command | Pass condition | Post-redesign pre-tag result (`38ceb6d`, 2026-12-26) |
| --- | --- | --- | --- |
| Format and lint | `gd-tools check --skip-test` | Exit 0; no format or lint issues | PASS (exit 0; format and lint clean) |
| Full tests and coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | Exit 0; all tests pass; line coverage at least 80%; branch coverage at least 70% | PASS (exit 0; 473/473 passed, 0 failed, 0 skipped, 13.25s; **92.7%** line / **83.5%** branch) |
| Audio DSP verification | `python tools/audio/synth_audio.py --verify` | Exit 0; all 9 synthesized audio assets pass DSP/seam assertions | PASS (exit 0; 8 SFX WAVs + 24.0 s `garden_ambience.ogg` verified; `pulse_hum.wav` 2.0 s seam `2.54x` RMS step, ambience seam `1.01x` RMS step) |
| Import | `C:\Godot\godot_console.exe --headless --path . --import` | Exit 0; no import errors | PASS (exit 0; clean scan and script-class update) |
| Headless smoke | `C:\Godot\godot_console.exe --headless --path . --quit-after 2` | Exit 0; no script or asset load errors. Godot may print object or resource cleanup messages during forced `--quit-after` shutdown; check that no script failure or missing asset appears. | PASS (exit 0; pre-existing forced-exit cleanup notice only: `4 ObjectDB instances` / `2 resources still in use at exit`) |
| Windows release export | `C:\Godot\godot_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | Exit 0; `build/windows/PocketWorkshop.exe` exists and launches once | PASS export (exit 0; `105,474,424` bytes; clean-folder GUI launch still unchecked) |
| Android debug export | `C:\Godot\godot_console.exe --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | Exit 0; `build/android/PocketWorkshop-debug.apk` exists | PASS export (exit 0; `78,893,196` bytes; physical Android QA pending; benign post-export `EditorSettings` teardown message after `[ DONE ] export`) |
| Packaging checks | Run `tests/test_export_presets.gd` and `tests/test_release_workflow.gd` in the full suite and inspect the exported artifacts | Preset, exclusion, inclusion, signing-material, and ignore rules pass; see artifact checks below | PASS (`test_export_presets` 9/9, `test_release_workflow` 7/7; PCK & APK inclusion/exclusion audit clean, zero forbidden entries) |

The CI workflow runs the same checks in its `checks`, `windows-export`, and
`android-export` jobs. The `checks` job runs format check, lint, tests with
coverage minimums, import, and smoke.

## Artifact checks and naming

Local preset outputs:

- Windows: `build/windows/PocketWorkshop.exe`, with the PCK embedded in the
  executable.
- Android: `build/android/PocketWorkshop-debug.apk`, built with Gradle for
  `arm64-v8a` only and minimum SDK 29 (Android 10).

Release attachments are named with the product, version, and platform:
`PocketWorkshop-v0.1.0-windows-x86_64.zip` and
`PocketWorkshop-v0.1.0-android-arm64-debug.apk`. The Windows zip contains
`PocketWorkshop.exe`, `README.md`, `CHANGELOG.md`, `CREDITS.md`,
`LICENSE`, `LICENSE-ASSETS`, `OFL.txt`, and `RELEASE_NOTES.md`. Check the names in the published GitHub Release against the
release notes and workflow output. Local preset output names must stay in sync
with `export_presets.cfg` and `tests/test_export_presets.gd`; do not rename
them in one place only.

### Validated local artifacts (pre-tag `38ceb6d`, 2026-12-26)

Generated from branch `chore/20261226-validate-redesigned-art-ui-audio` (no
runtime edits over `main` @ `38ceb6df37d8004872e9688464e2a2fe38251112`).

| Artifact | Size (bytes) | Timestamp (UTC) | SHA-256 | Audit summary |
| --- | --- | --- | --- | --- |
| `build/windows/PocketWorkshop.exe` | `105,474,424` | `2026-12-26T09:07:08Z` | `266C7EAFDEF819104DF5B10ADDF388D3DC5AEF0E96421CA47DBDA4038DB82C5E` | Embedded PCK format 4 (Godot 4.8.0, `1,061,740` bytes, `387` entries): 20 cards, 20 postcards, `sg_strings.en.translation`, 9 imported audio streams, `app_icon.png`, `boot_splash.png`, `ui_wordmark_pocket_workshop`, `storybook_theme.res`, `default_bus_layout.res`; `0` forbidden dev/secret/`seed_sprout_motif` entries |
| `build/android/PocketWorkshop-debug.apk` | `78,893,196` | `2026-12-26T09:07:29Z` | `B361BECC1C08D69F698C8A4FAF52FE5F36F77DA90327EB17F0D5B7A4C9480CBA` | `502` zip entries (`389` under `assets/`); `com.mansyar.pocketworkshop` v`0.1.0` (`versionCode=1`); `minSdkVersion=29`, `targetSdkVersion=36`; `screenOrientation=0` (landscape); `application-label='Pocket Workshop'`; `debuggable=true`; `arm64-v8a` only (`libc++_shared.so`, `libgodot_android.so`); signed with Godot debug cert; same runtime inclusions and `0` forbidden entries |

Raw audit logs are stored locally under `.conductor/evidence/rm14-phase-1/`.

Check each artifact before release:

- [x] File size is non-zero and the SHA-256 hash is recorded for the release
      notes or internal sign-off.
- [ ] Windows executable launches from a clean folder with the game assets
      inside the embedded PCK, creates a profile, and shows the 640 by 360
      Storybook Garden frame.
- [ ] Windows zip opens cleanly and contains no development files, test
      folders, build cache, or secrets. _(Embedded PCK audited clean on
      2026-12-26; release zip itself is assembled by the release workflow.)_
- [x] Android APK opens cleanly, is signed as a debug build, contains only
      `lib/arm64-v8a` native libraries, and reports minimum SDK 29, landscape
      orientation, package `com.mansyar.pocketworkshop`, and the app name
      `Pocket Workshop`.
- [x] Android APK includes the Godot runtime, card and postcard JSON data,
      compiled `sg_strings.en.translation`, audio assets, theme, and art.
- [x] Neither artifact contains `tests/`, `conductor/`, `tools/`,
      `art/recipes/`, `addons/gd-tools-*`, or keystore files.
- [ ] No keystore, password, token, or absolute signing path is present in the
      repository or in an artifact. _(Verified clean in both artifacts,
      `export_presets.cfg`, and `.github/workflows/release.yml`; full repo
      secret scan not run in Phase 1.)_
- [x] `build/` outputs are not committed or attached outside the release
      workflow. (`git ls-files build/` returns `0` files.)

## Required checks on `main`

- [ ] The latest `main` commit has passing `checks`, `windows-export`, and
      `android-export` CI jobs from `.github/workflows/ci.yml`.
- [ ] Repository branch protection requires those three checks on `main` and
      on pull requests. If branch protection cannot be changed, record the
      exception before tagging.
- [ ] Full tests pass with at least 80% line coverage and 70% branch coverage.
      _(Local run on `38ceb6d` passed 473/473 at 92.7% / 83.5%; confirm hosted
      `main` CI matches before tagging.)_
- [ ] No open blocker or major defect from the QA sweep or external playtest
      remains without a recorded decision.

## Pending human-only signoffs

These checks require a person. Agents must not mark them done. Leave the
fields blank until a named person performs the check and records the date,
device, and result. Release notes must list any item still pending.

| Check | Status | Owner | Date | Device, result, and notes |
| --- | --- | --- | --- | --- |
| Human audio listening and feel | Not performed; pending | | | |
| Five-tester external playtest (`docs/PLAYTEST.md`) | Not performed; pending | | | |
| Physical Android 10 or newer arm64 device QA | Not performed; pending | | | |
| Android release signing | Not performed; pending | | | |
| Release owner approval to tag | Not performed; pending | | | |

What each signoff covers (build packet references `38ceb6d` artifacts above):

- **Human audio listening and feel:** Listen on both **speakers** (desktop or
  phone) and **headphones**; confirm mix balance, warmth, zero clipping, and
  comfort at default slider levels:
  - [ ] All 8 SFX cues: `place.wav`, `rotate.wav`, `invalid.wav`,
        `valve_toggle.wav`, `pulse_hum.wav`, `bloom.wav`, `card_complete.wav`,
        `ui_click.wav`.
  - [ ] `garden_ambience.ogg` (`24.0 s` seamless loop): listen across at least
        two full loop boundaries (`~24 s` and `~48 s`) for audible clicks,
        pumps, or tonal jumps.
  - [ ] `pulse_hum.wav` (`2.0 s` seamless loop): confirm smooth loop seam and
        clean `30 ms` fade-in / fade-out when starting and stopping Grow.
  - [ ] Interaction polish: no double-fired `ui_click` over dedicated/invalid
        action cues; soft lower-pitched tile-lift cue (`-3.0 dB`, `0.82×`
        pitch) feels gentle and legible; `pulse_hum` and ambience remain
        audible without harshness on phone speakers.
  - [ ] Record listening device(s), volume setting, subjective feel notes, and
        any follow-up item.
- **Five-tester external playtest:** Run `docs/PLAYTEST.md` with five external
  testers (`T1`–`T5`; all 5 slots in `docs/PLAYTEST.md` were verified blank /
  `Not yet performed` on 2026-12-26). Start from a clean save, follow the
  15-minute unaided script, record each anonymous slot, whether success
  criteria were met, and any bug or friction findings. Do not count
  facilitator help as unaided play.
  - Windows clean-folder launch check: copy `build/windows/PocketWorkshop.exe`
    (SHA-256 `266C7EAF...82C5E`) into an empty folder and launch once; confirm
    640×360 Storybook Garden framing and `profile.json` creation.
- **Physical Android 10 or newer arm64 device QA:** Sideload the verified
  debug APK (SHA-256 `B361BECC...80CBA`):
  ```sh
  "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" install -r build/android/PocketWorkshop-debug.apk
  ```
  - [ ] Offline cold launch shows the refreshed boot splash and app icon.
  - [ ] Landscape immersive display (no overlapping notches/bars or clipping).
  - [ ] Touch targets feel comfortable (`>= 44×44` effective hit area).
  - [ ] Complete Card 1 (place tile, press Grow, see bloom, postcard unlock).
  - [ ] Force-close and reopen; verify completed card, unlocked postcard, and
        Sandbox/settings persist.
  - [ ] Garden Shed audio sliders, toggles, Back navigation, and Reduced Motion
        all behave cleanly; audio is audible on device speaker.
  - [ ] Record device model, Android version, and result. Emulator results do
        not replace this signoff.
- **Android release signing:** Debug builds are for testing only. Before any
  signed Android release beyond the debug APK, the release owner provides a
  keystore and passwords through secure CI secrets outside the repository,
  verifies the signing certificate fingerprint, and records where the secrets
  are stored. Never commit a keystore or password.
- **Release owner approval to tag:** Confirm the automated gates, hosted CI,
  artifact checks, and any remaining manual items before pushing the version
  tag.

## Save compatibility and recovery

The profile save is `user://profile.json` with `schema_version` 1. It stores
settings, completed cards, unlocked postcards, last active mode and card, and
the saved Sandbox layout. Mid-card board layouts and simulation ticks are not
saved.

Check before release:

- [ ] Existing schema-version-1 profiles load and remain readable after
      save and reopen, with settings, completed cards, unlocked postcards, and
      Sandbox layout kept.
- [ ] Profile writes use a temporary file and rename, and an unreadable or
      future-version file is preserved as `profile.json.bak` before defaults
      are used. A corrupt save never causes a crash or a silent overwrite.
- [x] `tests/test_profile_store.gd`, `tests/test_profile_schema.gd`, and
      `tests/test_sg_profile_state.gd` pass. (`17/17`, `13/13`, `7/7` on
      `38ceb6d`, 2026-12-26.)
- [ ] v0.1.0 keeps `schema_version` 1. If a later release changes the schema,
      it adds a migration helper and fixture tests before shipping, and keeps
      schema-version-1 saves readable.
- [ ] Explicit reset or save actions still write as expected. The unchanged
      profile write skip does not suppress required saves or recovery writes.

## Tag and release workflow expectations

- [ ] The release workflow `.github/workflows/release.yml` triggers only on
      pushed `v*` tags. Pull requests and non-tag pushes to `main` must not
      publish a release.
- [ ] The workflow uses the same pinned tool and action versions as CI, runs
      all checks before export or publish, and stops before publishing if any
      check or export fails.
- [ ] Workflow permissions are least privilege: default read permission, with
      `contents: write` only in the publish job that needs it. It uses the
      repository `GITHUB_TOKEN` and no committed secrets.
- [ ] The workflow builds the Windows release zip and Android debug APK and
      creates or updates a GitHub Release with release notes that list pending
      human-only checks.
- [ ] Reruns are safe: an existing release is updated, assets are replaced or
      uploaded without duplicates, and stale or mismatched artifacts fail
      verification instead of being published.
- [ ] Version and tag names follow `vMAJOR.MINOR.PATCH`. For the MVP the
      version is `0.1.0` and the tag is `v0.1.0` on the merged `main` commit.
- [ ] After merge, update `CHANGELOG.md` and version metadata, push the tag,
      watch the release workflow finish, and verify the public GitHub Release
      has the Windows zip, Android debug APK, notes, and pending human-check
      list.

Release sequence:

1. Merge the approved track pull requests into `main`.
2. Confirm the required CI checks pass on the latest `main` commit.
3. Confirm `CHANGELOG.md`, release notes, and version metadata on the tagged
   commit.
4. Push the version tag `vX.Y.Z`.
5. Wait for the release workflow and verify the attached Windows and Android
   artifacts and release notes.
6. Share the release notes with testers and record follow-up items.

## Rollback guidance

- Never force-move or delete a published tag without explicit approval from
  the release owner or user. Treat a pushed version tag as immutable.
- If the release workflow fails after a tag is pushed, read the failure first.
  Rerun the workflow if the failure is environmental or transient, because
  reruns must be safe. If a fix is needed, fix forward on a branch, merge it,
  and publish a new patch tag such as `v0.1.1`.
- If a published asset is wrong or unsafe, publish a clear note and replace it
  through the workflow or a new patch release. Do not silently swap a file on
  an existing release.
- Preserve save compatibility in every fix. Never ship a rollback or patch
  that makes existing schema-version-1 profiles unreadable without a migration
  and fixture tests.
- If a save problem is reported, stop writes, preserve the existing
  `profile.json` and `profile.json.bak` files, restore from the latest valid
  backup or reset to defaults only after preserving the files, and add a
  regression test before the next release.
- Record what was rolled back or fixed forward, which artifacts changed, and
  whether any tester or player action is needed in the new release notes.
