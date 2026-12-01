# Plan: auto-update from GitHub Releases with Sparkle 2 (issue #3)

Started 2026-12-01. Decision: ADR-0005. Rules: `platform/updates`, `process/releases`.

## Why Sparkle (dependency justification)

`platform/stack` asks for minimal dependencies, each justified. Sparkle 2 (sparkle-project, MIT) is the standard
updater for macOS apps outside the App Store. It downloads, verifies (EdDSA, before extraction), installs and
relaunches; writing and securing that ourselves would take weeks and repeat Sparkle's audited code. It needs no
server: the feed is an `appcast.xml` asset of the latest GitHub release. It is pinned to exactly 2.10.1 because
`Package.resolved` is not committed, so a range would let a release build take an unreviewed updater version.

## Prototype result

A scratch copy of the app with Sparkle 2.10.1 linked and referenced at launch ran a hosted test class:

- Team signing: the test passes; the app and the embedded `Sparkle.framework` both carry the team id and the
  Hardened Runtime flag; the app needs no `disable-library-validation` entitlement.
- Ad-hoc signing (`CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=`): the test passes; an ad-hoc build carries no runtime
  flag, so library validation does not apply.
- The issue's question "does Sparkle accept an update whose ad-hoc identity changed" is moot: release builds are
  team-signed (ADR-0004), and the EdDSA signature is the mandatory check before the archive is opened.

## Owner setup (once)

1. Run Sparkle's `generate_keys` (from `build/SourcePackages/artifacts/sparkle/Sparkle/bin/` after one build). It
   stores the private key in the login Keychain and prints the public key.
2. Commit the public key as `SPARKLE_PUBLIC_ED_KEY` in `project.yml` (done on 2026-12-01). Changing it later needs
   an intermediate release signed with the old key.
3. Export the private key (`generate_keys -x <file>`) into 1Password, then delete the file. Without the private key
   no update can reach installed apps.
4. Keep the Apple Development certificate of team G292C8CN3X in the login Keychain and `gh` signed in.

A release is then `scripts/release <version>`, for example `scripts/release 2.1.0`; `scripts/release 2.1.0-test1`
publishes a prerelease.

## Manual checks (issue #3 acceptance criteria)

A suffixed test tag is a prerelease, and `releases/latest` skips prereleases, so checks 1–5 point the installed app
at the test release first and remove the override at the end:

```bash
defaults write ai.braio.verborra SUFeedURL https://github.com/dbknv/verborra/releases/download/v<test version>/appcast.xml
defaults delete ai.braio.verborra SULastCheckTime              # the next launch checks at once
defaults write ai.braio.verborra updateReminderIntervalSeconds -float 60   # check 3 only
# afterwards:
defaults delete ai.braio.verborra SUFeedURL
defaults delete ai.braio.verborra updateReminderIntervalSeconds
```

The update flow runs only in a Release build (the updater never starts in DEBUG). Install an older Release build,
then publish a newer test version with `scripts/release`.

- [ ] 1. The app finds a new release within 24 hours: after `defaults delete … SULastCheckTime` and a relaunch, the
      log (category `update`) shows the check and the update.
- [ ] 2. An app in `~/Applications` of a standard user updates without a password prompt.
- [ ] 3. An app the user cannot write to (in `/Applications`, owned by `root:admin`, standard account) shows the
      reminder at most once per interval (set to 60 s) and never a password prompt; "Show in Finder" reveals the app.
- [ ] 4. An archive with a bad EdDSA signature is rejected: change one byte of the zip on a test release, then the
      Sparkle log shows the signature failure and the app stays as it was.
- [ ] 5. The updated app opens without right-click → Open.
- [ ] 6. "Check for Updates…" in the menu bar starts a check and shows Sparkle's window.
- [ ] 7. `scripts/release <version>-test1` publishes `Verborra.v<version>-test1.zip` and `appcast.xml` as a
      prerelease (no CI workflow: releases are built on the owner's Mac, ADR-0005).
