---
description: Release gates - verify every selectable OpenAI model before shipping; build releases with scripts/release
always: true
---

# Releases

### Rule: verify every selectable model with a live capability probe before release
Before shipping, verify temperature support and endpoint compatibility of each selectable model; the live capability probe (docs/speckit_archive/specs/015-reliability-shortcuts-models/quickstart.md, section 5.2) is a release gate. During planning, re-confirm model names, IDs, prices, shutdown dates, context size, endpoint compatibility and request settings. If a model fails the probe with its planned request shape (not because of temperature/effort), remove it (enum case, localization key, test rows; its users migrate automatically), record it in the plan of the task in `docs/plans/` (before the migration: `research.md` of the feature) and tell the user. If the failing model is a default (`gpt-6-luna` or `gpt-transcribe`), stop and ask the user instead of choosing a new default.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:227, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:368, docs/speckit_archive/specs/015-reliability-shortcuts-models/spec.md:11

### Rule: build a release only with scripts/release on the owner's Mac
A release is built, signed and published only by `scripts/release <version>` on the owner's Mac (Apple Development certificate of team G292C8CN3X, Sparkle EdDSA private key in the login Keychain). The tag `v<version>` sets both `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` (the version without its `-suffix`); a version with a `-suffix` is a prerelease, which `releases/latest` and so the update feed skip. Each release carries `Verborra.v<version>.zip` and `appcast.xml`.
Why: ADR-0005
