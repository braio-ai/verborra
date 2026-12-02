# Plan: anonymous usage statistics with PostHog (issue #31)

Started 2026-12-02. Decision: ADR-0008. Rules: `logging/analytics`, `quality/observability`, `security/privacy`,
`platform/stack`.

## Why PostHog (dependency justification)

`platform/stack` asks for minimal dependencies, each justified. We do not know how often Verborra is used, on which
macOS and app versions, which models, prompts and languages people pick, or where dictation fails. Answering that
needs an event queue that survives quitting, batching, retries and a server with funnels and insights. PostHog has
an EU region, an MIT-licensed Swift SDK (`PostHog/posthog-ios`) with a `beforeSend` hook that lets the app filter
every event, and switches for every automatic feature, all of which the app keeps off. It is pinned to exactly 4.2.5
because `Package.resolved` is not committed. Only `AnalyticsService` imports it, so replacing it later means
rewriting one file.

## Prototype result

Task 1 linked the static product `PostHog` 4.2.5 and built a Release app (`arm64`, team signing):

- A hosted unit test can `import PostHog` and build a `PostHogConfig`.
- `codesign --verify --deep --strict` passes; the app keeps the Hardened Runtime flag. The SDK is linked statically
  into the app binary: no new framework is embedded.
- Size of `Verborra.app` before the package: 23,524 KB (binary 18,612 KB). With the package linked but not yet
  called: 27,792 KB (binary 22,864 KB), so the SDK adds about 4.2 MB (+18 %).
- SDK facts re-read in the resolved package (4.2.5), all as the plan states: `PostHogConfig(projectToken:host:)`;
  storage in `~/Library/Application Support/<bundle id>/<project key>/`; setup requests `/array/<project key>/config`;
  events go to `/i/v1/analytics/events`; `close()` flushes the queues before it stops; `personProfiles = .never`
  sends `process_person_profile: false` as an option.
