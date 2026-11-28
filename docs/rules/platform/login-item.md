---
description: Launch at login - SMAppService status, stored intent, reconcile at launch, LoginItemService
paths: ["Verborra/**"]
---

# Login item

### Rule: show SMAppService.mainApp.status; stored launchAtLogin is intent only
The Settings "Launch at login" control shows the real `SMAppService.mainApp.status` (`.enabled`, `.notRegistered`, `.requiresApproval`, `.notFound`), not the stored flag; `@AppStorage("launchAtLogin")` is the user's intent only. Read the status from the system each time Settings appears and again on app activation (`NSApplication.didBecomeActiveNotification`).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:13-15
Enforced: VerborraTests/Services/LoginItemServiceTests.swift

### Rule: reconcile login item intent at launch after onboarding
In `applicationDidFinishLaunching`, after logging starts and only if onboarding is completed, run `LoginItemService.reconcile(intent:)` (fresh installs do not register before being asked). A missing `launchAtLogin` key counts as intent on. Intent on + `.enabled`: no action. Intent on + `.notRegistered` / `.notFound`: `register()` and log the result. Intent on + `.requiresApproval`: no action (only the user can approve), log INFO, Settings shows "needs approval". Intent off + `.enabled`: no action on the system state (do not override it silently); set the intent to on. Intent off + any other status: no action.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:21-35
Enforced: VerborraTests/Services/LoginItemServiceTests.swift

### Rule: all login item calls go through LoginItemService
`LoginItemService` (protocol `LoginItemServiceProtocol`, mockable) wraps `SMAppService.mainApp` and exposes `status`, `register()`, `unregister()`, `refresh()` and `openSystemSettings()` (`SMAppService.openSystemSettingsLoginItems()`).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:13
Enforced: VerborraTests/Services/LoginItemServiceTests.swift

### Rule: the app never moves its own bundle
The app never moves itself; silently relocating the bundle would surprise the user.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:33
