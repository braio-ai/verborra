---
description: Every user-facing feature ships with diagnostic logs and usage events
always: true
---

# Observability

### Rule: features ship with logs and events
A new or changed user-facing feature ships with (a) `DiagnosticLogger` entries at the right level — INFO for user actions and outcomes, WARN for degraded paths, ERROR with a stable `errorCode` for every failure the user sees — so the existing remote sink carries them to Sentry, with any new safe key added to `ErrorReportScrubber.allowedKeys`, and (b) an `AnalyticsEvent` sent through `Analytics.capture` for each use and outcome, with its name and property keys added to `AnalyticsEvent.allowedProperties` and `docs/usage-statistics.md` in the same change.
Why: ADR-0008
Enforced: VerborraTests/Models/AnalyticsEventTests.swift
