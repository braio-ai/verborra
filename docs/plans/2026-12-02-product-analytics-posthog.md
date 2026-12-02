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

## Owner setup (once)

1. Sign in at posthog.com and create the project in the EU region (`eu.i.posthog.com`). The region cannot be changed
   later.
2. Project settings: turn on "Discard client IP data". Leave autocapture, heatmaps, session replay, surveys, feature
   flags, web analytics and error tracking off.
3. Set the shortest data retention that still shows a full release cycle.
4. The project API key (`phc_…`) is `POSTHOG_PROJECT_KEY` in `project.yml`. It is a public, write-only key: it only
   allows sending events. Never put a personal API key (`phx_…`) in the repository or the app. If the project key is
   abused, rotate it in PostHog and ship the new one in an update. An empty key turns usage statistics off (the switch
   is disabled).

## Manual checks

On a Release build (`analyticsInDebug` is needed for a Debug build):

1. Fresh install (delete the app's UserDefaults domain and the folder `~/Library/Application Support/ai.braio.verborra/<project key>`):
   during onboarding `nettop -m tcp -p Verborra` shows no PostHog connection and the folder is not created. Finish with
   **Share anonymous usage statistics** ticked: `onboarding_completed` arrives. Repeat with it unticked: nothing
   arrives, ever.
2. Toggle off in **Settings › Advanced**: no further PostHog connection, and the storage folder is gone.
3. Toggle on: the 11 events arrive with only the listed properties, and no IP address, time zone or device name is
   stored. `app_launched` arrives once per launch.
4. In PostHog the dictation success rate (`dictation_completed` over `dictation_started`) can be built as an
   insight. There is no onboarding funnel: a new install sends nothing before onboarding ends with the box ticked.
5. Then set ADR-0008 to `accepted`.

Screenshots for the pull request: **Settings › Advanced** with the **Usage statistics** section and the last
onboarding step with the third checkbox, in English and Russian.
