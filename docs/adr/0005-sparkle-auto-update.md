---
status: accepted
date: 2026-12-01
decision-makers: [project owner]
areas: [platform/updates, platform/stack, process/releases, security/app-hardening]
supersedes:
superseded-by:
---

# ADR-0005: Auto-update from GitHub Releases with Sparkle 2

## Context
Issue #3. Users update Verborra by downloading a zip from GitHub Releases by hand, so most of them run old builds.
ADR-0004 gives every build a stable team identity (team G292C8CN3X), so an update keeps the Microphone,
Accessibility and login item grants. Many users run the app from a folder they cannot change; an updater must never
ask them for an administrator password on a scheduled check.

## Options considered
1. Manual updates — no dependency / users stay on old versions and download zips by hand.
2. Sparkle 2 with EdDSA signatures and an `appcast.xml` feed on GitHub Releases — the standard macOS updater,
   verifies every archive before it opens it, works without a server / one more dependency, and the feed URL and the
   public key become a contract with every released build.
3. An own updater — no dependency / signature checks, installation and relaunch must be written and kept secure by us.

## Decision
The app links Sparkle 2 (SPM, exact 2.10.1) and reads `https://github.com/dbknv/verborra/releases/latest/download/appcast.xml`
once a day. Every archive is signed with an EdDSA key; `SUPublicEDKey` comes from the build setting
`SPARKLE_PUBLIC_ED_KEY` in `project.yml`, and `SUVerifyUpdateBeforeExtraction` makes the signature the first check.
A scheduled update that would need authorization is stopped before the download and replaced by a reminder.
Releases are built, signed and published by `scripts/release` on the owner's Mac.

## Consequences
- Good: users get new versions without downloading a zip by hand; a user who cannot change the app folder gets an
  occasional reminder instead of a password prompt.
- Good: no new entitlement; Sparkle loads under Hardened Runtime with team signing, and ad-hoc builds carry no
  `runtime` flag. The self-signed certificate asked for in the issue is not needed: ADR-0004 already gives a stable
  identity.
- Bad: the feed URL and the public key are a contract with every released build; changing the key needs an
  intermediate release signed with the old key.
- Bad: the private key lives only in the owner's login Keychain and in 1Password; losing it means users must download
  the next version by hand.
- Bad: releases are built and signed on the owner's Mac, not in CI; the Apple Development certificate never leaves it.
- Binding: every user sends one HTTPS request a day to github.com until they turn the check off; no system profile
  is sent.

## Confirmation
`VerborraTests/Services/UpdateServiceTests.swift` checks the Info.plist keys and the update policy; `scripts/release`
refuses an empty public key, a build not signed by team G292C8CN3X and a binary that is not arm64 only (rule
`platform/updates`).
