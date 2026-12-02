---
description: Release gates - verify every selectable OpenAI model before shipping; build releases with scripts/release; upload the dSYM to Sentry; every release has a CHANGELOG.md section written for users, in English
always: true
---

# Releases

### Rule: verify every selectable model with a live capability probe before release
Before shipping, verify temperature support and endpoint compatibility of each selectable model; the live capability probe (docs/speckit_archive/specs/015-reliability-shortcuts-models/quickstart.md, section 5.2) is a release gate. During planning, re-confirm model names, IDs, prices, shutdown dates, context size, endpoint compatibility and request settings. If a model fails the probe with its planned request shape (not because of temperature/effort), remove it (enum case, localization key, test rows; its users migrate automatically), record it in the plan of the task in `docs/plans/` (before the migration: `research.md` of the feature) and tell the user. If the failing model is a default (`gpt-6-luna` or `gpt-transcribe`), stop and ask the user instead of choosing a new default.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:227, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:368, docs/speckit_archive/specs/015-reliability-shortcuts-models/spec.md:11

### Rule: build a release only with scripts/release on the owner's Mac
A release is built, signed and published only by `scripts/release <version>` on the owner's Mac (Apple Development certificate of team G292C8CN3X, Sparkle EdDSA private key in the login Keychain). The tag `v<version>` sets both `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` (the version without its `-suffix`); a version with a `-suffix` is a prerelease, which `releases/latest` and so the update feed skip. Each release carries `Verborra.v<version>.zip` and `appcast.xml`.
Why: ADR-0005

### Rule: upload the dSYM to Sentry before the tag
`scripts/release` runs `scripts/release-symbols` after the signature checks and before `git tag`; when the built app has a Sentry DSN it uploads the app's dSYM with `sentry-cli` (no source code) and stops the release when the upload fails. The auth token comes only from env `SENTRY_AUTH_TOKEN` or 1Password and reaches `sentry-cli` only through its environment.
Why: ADR-0007

### Rule: every release has a CHANGELOG.md section written for users
Before `scripts/release <version>`, `CHANGELOG.md` has a section `## [<version without -suffix>] - <date>`, written for users, with any action the user must take at the top. `scripts/release` stops without it. The section is the text of the Sparkle update alert and of the What's New window.
Why: issue #19
Enforced: `scripts/release-notes`, `VerborraTests/Services/WhatsNewPolicyTests.swift`

### Rule: write CHANGELOG.md entries for users, in English
Every entry follows these rules:
- Always English.
- Plain words for users, not developers: no class names, file paths, commit or issue numbers, no internal jargon.
- One change per bullet, in one or two short sentences. Lead with what the user gets or must do, and address the user as "you".
- A friendly, calm tone with no hype, no exclamation marks and no emoji.
- Keep a Changelog 1.1.0 structure: newest first, `## [x.y.z] - YYYY-MM-DD`, groups only from Added, Changed, Deprecated, Removed, Fixed, Security, in that order, empty groups omitted; versions follow Semantic Versioning.
- An optional one-sentence summary may follow the version heading.
- An action the user must take (a permission prompt, a password, a manual step) goes first in the section, in bold.
- UI names are written exactly as on screen, in bold.
Why: owner decision 2026-12-01; the notes are the text of the What's New window and the Sparkle alert
Enforced: review
