---
description: Auto-update with Sparkle 2 - UpdateService, when the updater runs, no password prompts, reminders
paths: ["Verborra/**", "scripts/release"]
---

# Updates

### Rule: all Sparkle calls go through UpdateService
Only `Verborra/Services/UpdateService.swift` imports Sparkle in the app. View models take `UpdateServiceProtocol`; views read `UpdateService` from the SwiftUI environment, as they read `LoginItemService`.
Why: ADR-0005
Enforced: VerborraTests/Services/UpdateServiceTests.swift

### Rule: the updater starts only with a public key and never in DEBUG
`UpdateService.start()` starts Sparkle only in a non-DEBUG build whose `SUPublicEDKey` is not empty; otherwise it logs the reason and "Check for Updates…" stays disabled.
Why: ADR-0005
Enforced: VerborraTests/Services/UpdateServiceTests.swift

### Rule: a scheduled check never leads to a password prompt
When the bundle or its folder is not writable by the user, or the bundle belongs to another user, a scheduled update is stopped in `updater(_:shouldProceedWithUpdate:updateCheck:)` before the download. A check the user started always proceeds.
Why: ADR-0005
Enforced: VerborraTests/Services/UpdateServiceTests.swift

### Rule: remind at most once per reminder interval
A stopped scheduled update shows a reminder at most once per `update-reminder-interval` (limits.md); the UserDefaults key `updateReminderIntervalSeconds` overrides it, and a value of 0 or below means the default. The reminder reveals the app in Finder and never moves it.
Why: ADR-0005
Enforced: VerborraTests/Services/UpdateServiceTests.swift

### Rule: verify the EdDSA signature before extraction
`Info.plist` keeps `SUVerifyUpdateBeforeExtraction` = true and `SUPublicEDKey` = `$(SPARKLE_PUBLIC_ED_KEY)`; the check interval is `update-check-interval` (limits.md).
Why: ADR-0005
Enforced: VerborraTests/Services/UpdateServiceTests.swift

### Rule: no system profile
Never set `SUEnableSystemProfiling` and never send a system profile with the update check.
Why: ADR-0005
Enforced: VerborraTests/Services/UpdateServiceTests.swift
