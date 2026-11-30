---
description: App hardening without App Sandbox: entitlements, Hardened Runtime, signing, permissions
always: true
---

# App hardening

### Rule: handle revoked permissions
The application MUST correctly handle revocation of permissions (microphone, Accessibility) and inform the user.
Why: docs/speckit_archive/constitution.md:105-107
Enforced: VerborraTests/Services/PermissionManagerTests.swift

### Rule: no App Sandbox, compensating controls
The application runs without App Sandbox, because its core functions are incompatible with it: the global hotkey via an active CGEventTap (required for Fn/globe shortcuts), CGEvent paste simulation into other apps, and the Accessibility API. Because the app has access to the microphone and system input, user trust is critical: in place of the sandbox, compensating controls are REQUIRED (the rules of this file and of security/input-observers). Spec 015 adds: because the app is not sandboxed (`Verborra.entitlements` has no `app-sandbox`), active event taps are allowed.
Why: ADR-0001, docs/speckit_archive/constitution.md:111-115, docs/speckit_archive/constitution.md:141-143, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:184

### Rule: minimal entitlements
Entitlements MUST be limited to the minimum the features need (currently: audio input, app-scoped security bookmarks).
Why: docs/speckit_archive/constitution.md:116-117

### Rule: justify each entitlement
Every new entitlement MUST be justified in the plan of the task in `docs/plans/`, and in an ADR when the choice is hard to reverse (more than 1–2 days to roll back) (before the migration: `research.md` of the feature that introduces it). Specs 001 and 009 add: `com.apple.security.device.audio-input` = true is for microphone access; `com.apple.security.files.bookmarks.app-scope` = true is for the user-selected debug-audio folder.
Why: docs/speckit_archive/constitution.md:118-119, docs/speckit_archive/specs/001-voice-input/plan.md:140, docs/speckit_archive/specs/009-audio-device-selector/research.md:169

### Rule: Hardened Runtime for release builds
Release builds MUST be built with Hardened Runtime enabled.
Why: docs/speckit_archive/constitution.md:120

### Rule: team signing
Both targets MUST sign with `CODE_SIGN_STYLE = Manual`, `CODE_SIGN_IDENTITY = "Apple Development"` and `DEVELOPMENT_TEAM = G292C8CN3X`, so the designated requirement has no `cdhash` and permissions survive updates. A Release build MUST NOT carry `get-task-allow` (`CODE_SIGN_INJECT_BASE_ENTITLEMENTS = NO` for Release). A contributor without the certificate builds ad-hoc with `CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=` on the command line.
Why: ADR-0004

### Rule: detect re-ask of Accessibility and login item re-approval
After a bundle ID change or an ad-hoc contributor build the code identity changes, so macOS may ask again for Accessibility and the login item may need re-approval; the app MUST detect and show both states. Spec 015 adds: both are surfaced in Settings.
Why: docs/speckit_archive/constitution.md:125, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:49
Enforced: VerborraTests/Services/LoginItemServiceTests.swift

### Rule: no permission requests at startup
The app MUST NOT request Keychain, Accessibility or Microphone permissions immediately at startup; all permission requests happen only on explicit user action, when buttons in onboarding are pressed.
Why: docs/speckit_archive/specs/002-app-settings-onboarding/spec.md:31
Enforced: VerborraTests/Services/PermissionManagerTests.swift

### Rule: one PermissionManager for all permission checks and requests
Use `PermissionManager`, the single permission manager, for permission status checks, requests and background monitoring, and a single reusable component for permission requests across all entry points.
Why: docs/speckit_archive/specs/004-permissions-rework/spec.md:194, docs/speckit_archive/specs/004-permissions-rework/plan.md:12
