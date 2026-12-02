---
description: Anonymous usage statistics with PostHog - the only SDK owner, on by default, onboarding hold, fixed events, allow-list, scrubbing, SDK options
paths: ["Verborra/**"]
---

# Usage statistics

### Rule: only AnalyticsService imports PostHog
Only `Verborra/Services/AnalyticsService.swift` imports the PostHog SDK, and it calls only `setup`, `capture` and `close`: never `identify`, `alias`, `group`, `register`, `screen`, `reset` or the opt-out calls.
Why: ADR-0008

### Rule: on by default, held until onboarding, off deletes
Usage statistics are on by default (UserDefaults `analyticsEnabled`). `AnalyticsService.apply(enabled: true)` starts the SDK only with a project key, an `https` host and completed onboarding, and in a DEBUG build only with UserDefaults `analyticsInDebug`. Turning it off removes `Analytics.sink` and deletes the SDK's folder (install ID and queue) before it closes the SDK, which flushes; with an empty key nothing is deleted.
Why: ADR-0008
Enforced: VerborraTests/Services/AnalyticsServiceTests.swift, VerborraTests/ViewModels/AnalyticsConsentTests.swift

### Rule: events only through Analytics.capture and the fixed enum
Send usage events only as an `AnalyticsEvent` case through `Analytics.capture`; never call the SDK from a view or view model, and never derive events from log lines.
Why: ADR-0008
Enforced: VerborraTests/ViewModels/DictationAnalyticsTests.swift

### Rule: allow-list and value pattern
An event name and its property keys must be in `AnalyticsEvent.allowedProperties` and in `docs/usage-statistics.md`; every value is an enum raw value, a boolean, a bucket, a model id, a built-in prompt id or a fixed name matching `AnalyticsEvent.valuePattern`. A user's prompt is sent as `custom`; a setting change sends the setting's fixed name, never its value.
Why: ADR-0008
Enforced: VerborraTests/Models/AnalyticsEventTests.swift

### Rule: scrub every event in beforeSend
`AnalyticsService.scrub`, installed as the SDK's `beforeSend`, drops events not on the list and keeps only allow-listed keys, `arch`, `environment` and the SDK keys it names, each with a safe value; the time zone, device name, screen size and `$set` never leave.
Why: ADR-0008
Enforced: VerborraTests/Services/AnalyticsServiceTests.swift

### Rule: SDK options stay off
`makeConfig` keeps `personProfiles = .never`, `disableGeoIp`, and turns off default person properties, lifecycle events, screen views, swizzling, feature flag preload and events, error-tracking autocapture and debug output; the install ID is a random UUID v4.
Why: ADR-0008
Enforced: VerborraTests/Services/AnalyticsServiceTests.swift
