# Plan: opt-in crash and error reporting with Sentry (issue #30)

Started 2026-12-02. Decision: ADR-0007. Rules: `logging/error-reporting`, `security/privacy`, `platform/stack`,
`process/releases`.

## Why Sentry (dependency justification)

`platform/stack` asks for minimal dependencies, each justified. Today we learn about a crash only when a user sends
the JSONL log by hand, and Sparkle now ships every release to every user, so a bad release can crash on many Macs
before anyone reports it. Crash reporting needs a signal-safe crash handler, a report written at crash time and sent
on the next launch, main-thread hang detection with a stack trace, and server-side symbolication with dSYMs. Writing
that ourselves would take weeks and repeat audited code. The Sentry Cocoa SDK (`getsentry/sentry-cocoa`, MIT) does
all of it, has an EU data region, and lets the app filter every event before it is sent (`beforeSend`). It is pinned
to exactly 9.36.0 because `Package.resolved` is not committed. Only `ErrorReportingService` imports it.

## Prototype result

Task 1 linked the static product `Sentry` 9.36.0 and built a Release app (`arm64`, team signing):

- A hosted unit test can `import Sentry` and build an SDK `Event`, so `Sentry-Dynamic` is not needed.
- `codesign --verify --deep --strict` passes; the app keeps the Hardened Runtime flag; the entitlements are the same
  as before (audio input, app-scoped bookmarks, network client).
- Xcode embeds a 64 KB stub `Sentry.framework` (it carries the SDK's privacy manifest); it is signed with the team id
  and the runtime flag. The SDK code itself is linked statically into the app binary.
- Size of `Verborra.app` before the package: 18,560 KB (binary 14,044,608 bytes).
  With the package linked but not yet called: 18,624 KB (binary 14,045,184 bytes).
