---
status: proposed            # proposed | accepted | rejected | deprecated | superseded
date: 2026-11-28
decision-makers: [project owner]
areas: [security/app-hardening, security/input-observers]
supersedes:
superseded-by:
---

# ADR-0001: No App Sandbox; compensating controls take its place

Written during the Spec Kit migration from constitution 2.0.2 (Principle 4), which already held this decision.

## Context
Core functions of Verborra are incompatible with the App Sandbox: a global hotkey through an active CGEventTap
(required for Fn/globe shortcuts), CGEvent paste simulation into other apps, and the Accessibility API
(`docs/speckit_archive/constitution.md:111-115`). The app has access to the microphone and to system input, so user
trust is critical (`docs/speckit_archive/constitution.md:141-143`).

## Options considered
1. App Sandbox on — the usual macOS containment / breaks the global Fn hotkey, the paste into other apps and the Accessibility API.
2. No App Sandbox, with compensating controls — keeps the core functions / the containment must be built by hand.

## Decision
The app runs without App Sandbox. Compensating controls are required in its place: minimal entitlements, each one
justified, Hardened Runtime for release builds, and the rules for system input observers.

## Consequences
- Good: the global hotkey (including Fn), the paste into other apps and the Accessibility API work.
- Bad: no OS containment; every rule of `security/app-hardening` and `security/input-observers` must hold instead.

## Confirmation
Review against `docs/rules/security/app-hardening.md` and `docs/rules/security/input-observers.md`;
`Verborra/Verborra.entitlements` has no `com.apple.security.app-sandbox`.
