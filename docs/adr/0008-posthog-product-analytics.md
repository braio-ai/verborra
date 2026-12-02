---
status: proposed
date: 2026-12-02
decision-makers: [project owner]
areas: [logging/analytics, quality/observability, security/privacy, platform/stack]
supersedes:
superseded-by:
---

# ADR-0008: Anonymous usage statistics with PostHog Cloud in the EU region, on by default

## Context
Issue #31. We do not know how often Verborra is used, on which app and macOS versions, which models, prompts and
languages people pick, or where dictation fails; the local JSONL log and the opt-in Sentry reports (ADR-0007) answer
none of that. `security/privacy` forbids telemetry without explicit consent, `process/governance` allows a deviation
only through a rule change with an ADR, and `platform/stack` asks for minimal, justified dependencies.

## Options considered
1. PostHog Cloud, EU region, with the `posthog-ios` SDK — queue, batching, retries, funnels and insights; a
   `beforeSend` hook filters every event; brings code we keep switched off (replay, surveys, crash capture).
2. PostHog Cloud with a hand-written `URLSession` client — no dependency / we would rebuild the queue, retries and
   the disk store, and follow PostHog's API changes ourselves.
3. TelemetryDeck — privacy-first, hashes the ID on the device / fewer analysis tools, a second vendor to learn.
4. Aptabase — small, open source / no funnels or per-property breakdowns we need, little hosting choice.
5. No analytics — no new processor / product decisions stay guesses.

## Decision
Option 1. The SDK `PostHog/posthog-ios` is pinned to exactly 4.2.5 (product `PostHog`), and only `AnalyticsService`
imports it. Events go to PostHog Cloud in the EU (`https://eu.i.posthog.com`); the owner keeps the shortest data
retention that still shows a release cycle.

Usage statistics are on by default; the user turns them off in Settings › Advanced. On a new install nothing is set
up or sent until the user leaves onboarding with the ticked **Share anonymous usage statistics** box; unticked, it is
turned off and nothing is ever sent. A user who finished onboarding before this change starts sending after the
update and learns it from the release notes the What's New window shows, and from the README. In the EU, sending
without asking rests on legitimate interest under GDPR, and storing a random ID on the Mac may still need consent
under ePrivacy Article 5(3); the owner accepted this risk, and it is why `security/privacy` gains one named exception.
Turning the switch to opt-in later is one default value and one checkbox state.

What is sent: exactly 11 events (`app_launched`, `update_installed`, `onboarding_step_viewed`,
`onboarding_completed`, `dictation_started`, `dictation_completed`, `dictation_cancelled`, `error_shown`,
`result_delivered`, `feature_used`, `setting_changed`) whose values are enums, booleans, duration buckets, model ids,
built-in prompt ids or fixed setting names; with every event a random install ID (a UUID v4, not the SDK's
time-based v7), a random session ID, app version and build, macOS version, system language, `arch`, `environment`
and the SDK name and version. What is never sent: audio, transcripts, LLM output, chat text, prompt names and text,
Personal Preferences, vocabulary, clipboard and selected text, API keys, file paths, device and microphone names, the
target app, the user or computer name, the time zone and the screen size. `docs/usage-statistics.md` is the public
list, and a test keeps it in line with the code.

How: call sites send a fixed `AnalyticsEvent` through `Analytics.capture`, whose sink exists only while the service
runs; events are not derived from log lines, which are not a stable contract. The SDK's `beforeSend` drops any event
not on the list and any key or value not allowed. No person profiles, no `identify`, no groups, GeoIP disabled, no
autocapture, screen views, lifecycle events, swizzling, feature flags, session replay, surveys or error tracking; the
owner turns on "Discard client IP data". Turning the switch off deletes the SDK's folder (install ID and unsent
queue) before closing the SDK, because `close()` flushes the queue. A DEBUG build sends only with UserDefaults
`analyticsInDebug`. The project key is the build setting `POSTHOG_PROJECT_KEY` in `project.yml` (a write-only public
key); no personal API key is used or stored. A setting change is reported by its fixed name 2 s after the last
change, so a slider drag counts once. A completed dictation and its paste or copy are two events, because in the full
window the user pastes later or keeps chatting. There is no daily heartbeat: an install is active on a day it sent
any event. Two SDK behaviours stay: one request for the project's configuration at start (project key only) and the
random session ID. Start, stop and switch are logged at INFO, so Sentry sees them only as breadcrumbs.

Every user-facing feature from now on ships with `DiagnosticLogger` entries at the right level and an
`AnalyticsEvent` for each use and outcome (rule `quality/observability`).

## Consequences
- Good: usage, versions, model and prompt choice, the dictation success rate and the share of new installs that keep statistics on become visible. A new install sends nothing until onboarding ends with the box ticked, so there is no onboarding funnel; `onboarding_step_viewed` comes only from an onboarding shown again to a user whose statistics already run.
- Good: the allow-list fails closed; a property added later is not sent until the list and the public page name it.
- Bad: a second third-party processor and about 4.2 MB more app size.
- Bad: on by default after an update, which some users and EU regulators may object to.
- Bad: PostHog sees the IP address of each request, as any server does; only its storage is turned off.

## Confirmation
`VerborraTests/Models/AnalyticsEventTests.swift` (the list, the buckets, the public page),
`VerborraTests/Services/AnalyticsServiceTests.swift` (gating, onboarding hold, deletion before stop, scrub, SDK
options), `VerborraTests/ViewModels/AnalyticsConsentTests.swift`, `VerborraTests/ViewModels/DictationAnalyticsTests.swift`,
rule `logging/analytics`, and the manual checks in `docs/plans/2026-12-02-product-analytics-posthog.md`; after them
this ADR becomes `accepted`.
