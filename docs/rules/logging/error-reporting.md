---
description: Opt-in crash and error reports with Sentry - consent, the only SDK owner, what is sent, scrubbing, SDK options
paths: ["Verborra/**", "scripts/release*"]
---

# Error reporting

### Rule: only ErrorReportingService imports Sentry
Only `Verborra/Services/ErrorReportingService.swift` imports the Sentry SDK; `DiagnosticLogger` and `ErrorReportScrubber` stay free of it.
Why: ADR-0007

### Rule: off until the user opts in
Call `SentrySDK.start` only from `ErrorReportingService.apply(enabled: true)`, only with a non-empty DSN, and in a DEBUG build only with UserDefaults `errorReportingInDebug`; turning reporting off closes the SDK, removes `DiagnosticLogger.remoteSink` and deletes the SDK's cache folder.
Why: ADR-0007
Enforced: VerborraTests/Services/ErrorReportingServiceTests.swift

### Rule: ask once, never pre-ticked
Ask for consent once: an unticked checkbox on the last onboarding step for a new user, one alert for an existing user; either answer sets `errorReportingPromptAnswered`.
Why: ADR-0007
Enforced: VerborraTests/ViewModels/ErrorReportingConsentTests.swift

### Rule: feed Sentry from DiagnosticLogger
Log entries reach Sentry only through `DiagnosticLogger.remoteSink`: ERROR → event, an expected-condition code or more than `report-events-per-fingerprint` events of one fingerprint → breadcrumb, WARN and INFO → breadcrumbs, at every local log level. DEBUG entries never leave the Mac. The sink only enqueues; the SDK is called on the service's serial queue.
Why: ADR-0007
Enforced: VerborraTests/Logging/RemoteSinkTests.swift, VerborraTests/Services/ErrorReportingServiceTests.swift

### Rule: allow-list scrubbing
Send a log key only when `ErrorReportScrubber.allowedKeys` lists it or it ends in `Ms`, `_ms` or `Rate`; free text loses device names and UIDs, the user, full and host names, API keys, bearer tokens and home paths, and is cut to `report-free-text-cap`. A new key that is safe to send is added to the list in a reviewed change.
Why: ADR-0007
Enforced: VerborraTests/Logging/ErrorReportScrubberTests.swift

### Rule: scrub SDK events in beforeSend
`beforeSend` keeps only `user.id`, drops `server_name`, the device name, the time zone and `contexts.app.device_app_hash` (a hardware-derived device ID), and masks home paths in frames and debug images; `beforeBreadcrumb` drops every breadcrumb the service did not make.
Why: ADR-0007
Enforced: VerborraTests/Services/ErrorReportingServiceTests.swift

### Rule: no swizzling, tracing or logs product
Keep `sendDefaultPii`, `enableSwizzling`, `enableUncaughtNSExceptionReporting`, automatic and network breadcrumbs, network tracking, failed-request capture, MetricKit and `enableLogs` off, and leave `tracesSampleRate` unset; keep app-hang tracking and session tracking on.
Why: ADR-0007
Enforced: VerborraTests/Services/ErrorReportingServiceTests.swift

### Rule: one launch is one session
Right after `SentrySDK.start`, post `SentryHybridSdkDidBecomeActive` so a launch of the menu bar app that never becomes active still starts a session, and keep `sessionTrackingIntervalMillis` at `UInt.max` so a later activation never starts a second one.
Why: ADR-0007
Enforced: VerborraTests/Services/ErrorReportingServiceTests.swift

### Rule: keep the hang event single
App hangs are Sentry's hang events; `MainThreadWatchdog` keeps its local WARN, which reaches Sentry only as a breadcrumb.
Why: ADR-0007
