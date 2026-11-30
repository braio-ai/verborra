---
status: superseded          # proposed | accepted | rejected | deprecated | superseded
date: 2026-11-28
decision-makers: [project owner]
areas: [security/app-hardening, platform/login-item]
supersedes:
superseded-by: ADR-0004
---

# ADR-0002: Ad-hoc signing by default

Written during the Spec Kit migration from constitution 2.0.2 (Principle 4), which already held this decision.

## Context
The project has no paid Apple Developer team (`docs/speckit_archive/constitution.md:121-122`).

## Options considered
1. Signing with a stable team identity — the identity survives updates / needs a paid Apple Developer team.
2. Ad-hoc signing ("Sign to Run Locally") — needs no team / the identity changes with every build.

## Decision
Default signing is ad-hoc ("Sign to Run Locally"). Signing with a stable team identity is recommended when one is available.

## Consequences
- Bad: the ad-hoc identity changes with every build, so after an update macOS may ask again for Accessibility and the
  login item may need re-approval (`docs/speckit_archive/constitution.md:123-125`).
- Binding: the app must detect and show both states (rule `security/app-hardening`).

## Confirmation
Review of `project.yml` signing settings; the rule `security/app-hardening` › ad-hoc signing by default.
