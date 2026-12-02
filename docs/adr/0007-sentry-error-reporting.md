---
status: proposed
date: 2026-12-02
decision-makers: [project owner]
areas: [logging/error-reporting, security/privacy, platform/stack, process/releases]
supersedes:
superseded-by:
---

# ADR-0007: Opt-in crash and error reports with Sentry SaaS in the EU region

## Context
Issue #30. We learn about crashes and errors only when a user sends the JSONL log by hand, and Sparkle ships every
release to every user (ADR-0005), so a bad release can crash on many Macs before anyone reports it. `security/privacy`
forbids telemetry without explicit consent, and `platform/stack` asks for minimal, justified dependencies. Crash
reporting needs a signal-safe crash handler, hang detection with a stack trace and server-side symbolication.

## Options considered
1. Sentry SaaS, EU region (Frankfurt), Cocoa SDK — crash handler, app hangs, release health, `beforeSend` filtering;
   a third-party processor holds the reports.
2. Sentry SaaS, US region — same product / data leaves the EU; the region cannot be changed later.
3. Self-hosted Sentry — data stays with us / a multi-container server to run and patch for one app.
4. Our own crash handler and upload — no dependency / weeks of work repeating audited, signal-safe code.

## Decision
Option 1. The SDK `getsentry/sentry-cocoa` is pinned to exactly 9.36.0 (static product `Sentry`), and only
`ErrorReportingService` imports it. Reporting is off until the user opts in (an unticked onboarding checkbox, one
alert for existing users, a toggle in Settings › Advanced); with it off the SDK is never started. When on, the app
sends crashes, app hangs (Sentry's hang tracking; `MainThreadWatchdog` adds only the `stage` tag and a breadcrumb),
ERROR log entries as events and INFO and WARN entries as breadcrumbs, independent of the local log level; DEBUG
entries never leave the Mac. Session tracking is on, for the crash-free rate per release. Performance tracing,
Sentry Logs, profiling, session replay, screenshots and MetricKit stay off. `enableUncaughtNSExceptionReporting` and
all swizzling stay off, so a Release build keeps logging and continuing on an uncaught main-thread `NSException`.
The DSN is committed in `project.yml` (`SENTRY_DSN`; a DSN only allows sending events); the dSYM upload token stays
in the owner's 1Password and environment. dSYMs are uploaded by `scripts/release-symbols`, without source code.

What is sent: a random install ID made by the SDK, app version and build, macOS version, Mac model, architecture,
memory size, locale, dictation mode, stage, model names, microphone transport type and family, sample rates, step
names, attempt counts, durations, HTTP status, OpenAI error code and type, `NSError` domain and code, lengths.
What is never sent: audio, dictated text, transcripts and LLM output, prompts, Personal Preferences, vocabulary,
clipboard and selected text, API keys and auth headers, OpenAI error bodies, device names and UIDs, the target app,
paths with the user name, the user name, full name and host name, the time zone; the server does not store the IP.

## Consequences
- Good: crashes, hangs and errors of each release reach us with symbolicated stacks and the crash-free session rate.
- Good: an allow-list of log keys fails closed; a key added to a log line later is not sent until it is listed.
- Bad: a new third-party processor; the consent text, the README and the server settings must stay in line with it.
- Bad: main-thread `NSException`s that AppKit swallows stay invisible, as they are today.
- Bad: store load failures happen before the service starts and stay local-only.

## Confirmation
`VerborraTests/Logging/ErrorReportScrubberTests.swift` (nothing planted leaves), `RemoteSinkTests.swift`,
`VerborraTests/Services/ErrorReportingServiceTests.swift` (gating, options, `beforeSend`),
`VerborraTests/ViewModels/ErrorReportingConsentTests.swift`, rule `logging/error-reporting`, and the manual checks in
`docs/plans/2026-12-02-error-reporting-sentry.md`.
