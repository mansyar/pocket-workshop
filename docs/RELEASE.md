# Release checklist

Status: this checklist is prepared for the MVP release. No release tag has
been pushed and no GitHub Release has been published. Automated checks run
during Phase 4 on 2026-12-22 are recorded in the track verification record.
Those local runs are not a release sign-off. The manual checks at the end of
this file are pending and have not been performed.

## Automated gates

Run every gate on the exact release commit before tagging. Stop if any gate
fails and fix forward on a branch. Do not mark a release ready from an older
commit.

The full local gate chain is:

```sh
gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import
```

| Gate | Command | Pass condition | Release commit result |
| --- | --- | --- | --- |
| Format and lint | `gd-tools check --skip-test` | Exit 0; no format or lint issues | |
| Full tests and coverage | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` | Exit 0; all tests pass; line coverage at least 80%; branch coverage at least 70% | |
| Import | `godot --headless --path . --import` | Exit 0; no import errors | |
| Headless smoke | `godot --headless --path . --quit-after 2` | Exit 0; no script or asset load errors. Godot may print object or resource cleanup messages during forced `--quit-after` shutdown; check that no script failure or missing asset appears. | |
| Windows release export | `godot --headless --path . --export-release "Windows Desktop" build/windows/PocketWorkshop.exe` | Exit 0; `build/windows/PocketWorkshop.exe` exists and launches once | |
| Android debug export | `godot --headless --path . --export-debug "Android" build/android/PocketWorkshop-debug.apk` | Exit 0; `build/android/PocketWorkshop-debug.apk` exists | |
| Packaging checks | Run `tests/test_export_presets.gd` in the full suite and inspect the exported artifacts | Preset, exclusion, inclusion, signing-material, and ignore rules pass; see artifact checks below | |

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

Check each artifact before release:

- [ ] File size is non-zero and the SHA-256 hash is recorded for the release
      notes or internal sign-off.
- [ ] Windows executable launches from a clean folder with the game assets
      inside the embedded PCK, creates a profile, and shows the 640 by 360
      Storybook Garden frame.
- [ ] Windows zip opens cleanly and contains no development files, test
      folders, build cache, or secrets.
- [ ] Android APK opens cleanly, is signed as a debug build, contains only
      `lib/arm64-v8a` native libraries, and reports minimum SDK 29, landscape
      orientation, package `com.mansyar.pocketworkshop`, and the app name
      `Pocket Workshop`.
- [ ] Android APK includes the Godot runtime, card and postcard JSON data,
      compiled `sg_strings.en.translation`, audio assets, theme, and art.
- [ ] Neither artifact contains `tests/`, `conductor/`, `tools/`,
      `art/recipes/`, `addons/gd-tools-*`, or keystore files.
- [ ] No keystore, password, token, or absolute signing path is present in the
      repository or in an artifact.
- [ ] `build/` outputs are not committed or attached outside the release
      workflow.

## Required checks on `main`

- [ ] The latest `main` commit has passing `checks`, `windows-export`, and
      `android-export` CI jobs from `.github/workflows/ci.yml`.
- [ ] Repository branch protection requires those three checks on `main` and
      on pull requests. If branch protection cannot be changed, record the
      exception before tagging.
- [ ] Full tests pass with at least 80% line coverage and 70% branch coverage.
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

What each signoff covers:

- **Human audio listening and feel:** Listen to all eight sound effects, the
  looping garden ambience, and the pulse hum on speakers and headphones.
  Check levels, loop seams, clipping, and whether the mix feels comfortable.
  Record the listening device and any follow-up.
- **Five-tester external playtest:** Run `docs/PLAYTEST.md` with five external
  testers. Record each anonymous slot, whether the success criteria were met,
  and any bug or friction findings. Do not count facilitator help as unaided
  play.
- **Physical Android 10 or newer arm64 device QA:** Install
  `PocketWorkshop-debug.apk` on a real device. Check offline launch, landscape
  immersive display, touch targets of at least 44 by 44, a full Card 1 place
  and Grow and bloom, postcard unlock, close and reopen with saved progress
  kept, Garden Shed settings, audio, Back navigation, and Reduced Motion.
  Record device model, Android version, and result. Emulator results do not
  replace this signoff.
- **Android release signing:** Debug builds are for testing only. Before any
  signed Android release beyond the debug APK, the release owner provides a
  keystore and passwords through secure CI secrets outside the repository,
  verifies the signing certificate fingerprint, and records where the secrets
  are stored. Never commit a keystore or password.
- **Release owner approval to tag:** Confirm the automated gates, artifact
  checks, and any remaining manual items before pushing the version tag.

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
- [ ] `tests/test_profile_store.gd`, `tests/test_profile_schema.gd`, and
      `tests/test_sg_profile_state.gd` pass.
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
