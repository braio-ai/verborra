---
description: Technology stack of Verborra - native macOS, Swift, minimum OS, allowed languages and dependencies
always: true
---

# Stack

### Rule: SwiftUI and native components only
The UI MUST use exclusively SwiftUI and native macOS components (NSPanel, NSWindow). Changes stay within the existing native macOS stack.
Why: docs/speckit_archive/constitution.md:27-28

### Rule: minimum macOS 26
The minimum supported version is macOS 26 (Tahoe); `project.yml` sets the deployment target to 26.0. Macs on macOS 15–25 stay on Verborra 1.4.x.
Why: ADR-0003

### Rule: support macOS 26 and higher
The app MUST support macOS 26 (Tahoe) and higher.
Why: ADR-0003

### Rule: global hotkey via Accessibility API or CGEvent
The global hotkey MUST work in any application via the Accessibility API / CGEvent.
Why: docs/speckit_archive/constitution.md:31-32

### Rule: paste via system mechanisms
Text insertion into the active field MUST use system mechanisms (NSPasteboard + CGEvent simulation of Cmd+V or the Accessibility API). Spec 001 adds: the simulated Cmd+V is posted with `CGEvent.postToPid()`.
Why: docs/speckit_archive/constitution.md:33-35, docs/speckit_archive/specs/001-voice-input/research.md:178
Enforced: VerborraTests/Services/PasteServiceTests.swift

### Rule: compact non-activating recording panel
The recording window MUST be a compact overlay panel (NSPanel) that does not steal focus from the target application. Spec 001 adds: the panel uses the `.nonactivatingPanel` style mask and is shown with `orderFrontRegardless()`.
Why: docs/speckit_archive/constitution.md:38-39, docs/speckit_archive/specs/001-voice-input/research.md:149

### Rule: no web technologies
Web technologies (Electron, Tauri) are prohibited.
Why: docs/speckit_archive/constitution.md:41-42 (the user expects seamless integration with the system)

### Rule: Swift only
All project code MUST be written in Swift. Spec 009 adds: the CoreAudio C API is called directly from Swift, without Objective-C.
Why: docs/speckit_archive/constitution.md:48, docs/speckit_archive/specs/009-audio-device-selector/plan.md:29

### Rule: Swift 5.9 or higher
The minimum Swift version is 5.9 (or higher, if required to support the target macOS versions).
Why: docs/speckit_archive/constitution.md:50-51

### Rule: Swift Package Manager
Dependency management is Swift Package Manager (SPM).
Why: docs/speckit_archive/constitution.md:52

### Rule: Objective-C only for system APIs
Objective-C is allowed ONLY for interacting with system APIs that have no Swift wrappers (e.g. CGEvent, Accessibility API). Spec 015 adds: the one Objective-C file is `Verborra/Support/ObjCExceptionCatcher.m` (with a bridging header), because Swift cannot catch an `NSException` thrown by AVAudioEngine; it is recorded as a justified exception.
Why: docs/speckit_archive/constitution.md:57-59, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:55

### Rule: minimal dependencies
Third-party dependencies MUST be minimal. Spec 007 adds: logging code uses no external dependencies (no logging library).
Why: docs/speckit_archive/constitution.md:60, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:35

### Rule: justify each dependency
Each dependency MUST be justified in the plan of the task in `docs/plans/`, and in an ADR when the choice is hard to reverse (more than 1–2 days to roll back) (before the migration: `research.md` of the feature). Spec 008 adds: swift-atomics is justified by lock-free audio (research.md R-002 of spec 008).
Why: docs/speckit_archive/constitution.md:61-62, docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:29

### Rule: stack choices
Use this stack: UI SwiftUI; audio capture AVFoundation (AVAudioEngine); Speech-to-Text the OpenAI Audio Transcriptions API; text formatting the OpenAI Chat Completions API; settings UserDefaults / @AppStorage; secrets macOS Keychain (Security framework); global hotkey Carbon (RegisterEventHotKey), CGEventTap for Fn shortcuts; logging os.Logger (Unified Logging) + file; testing XCTest / Swift Testing; CI/CD Xcode Cloud or GitHub Actions (no CI exists yet). Spec 015 adds: the shortcut recorder is a native `NSView` wrapped with `NSViewRepresentable`.
Why: docs/speckit_archive/constitution.md:282-296, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:54
Enforced: VerborraTests/Services/TranscriptionServiceTests.swift, VerborraTests/Services/FormattingServiceTests.swift, VerborraTests/Services/KeychainServiceTests.swift, VerborraTests/Services/FnTrackingTests.swift

### Rule: approved dependencies
The approved SPM dependencies are swift-markdown (swiftlang, MIT, from 0.4.0), KeyboardShortcuts (sindresorhus, MIT, from 2.0.0), swift-atomics (apple, from 1.3.0), Sparkle (sparkle-project, MIT, exactly 2.10.1), Sentry (getsentry/sentry-cocoa, MIT, exactly 9.36.0, product `Sentry`) and PostHog (PostHog/posthog-ios, MIT, exactly 4.2.5, product `PostHog`). KeyboardShortcuts is used for Carbon hotkey registration only; its `Recorder` is not used. Sparkle is pinned to an exact version because `Package.resolved` is not committed; a new Sparkle version needs a reviewed change of `project.yml`. Sentry is pinned the same way, for crash and error reports only (rule `logging/error-reporting`). PostHog is pinned the same way, for usage statistics only (rule `logging/analytics`).
Why: docs/speckit_archive/specs/001-voice-input/plan.md:130-131, docs/speckit_archive/specs/010-default-audio-device/plan.md:15, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:28, ADR-0005, ADR-0007, ADR-0008

### Rule: the Xcode project is generated from project.yml
New files go under a `project.yml` source path (`Verborra/`, `VerborraTests/`); packages (including swift-atomics) are declared in `project.yml`. Run `xcodegen generate` after editing `project.yml`; never edit `Verborra.xcodeproj/project.pbxproj` by hand. Spec 015 added files to the pbxproj by hand; AGENTS.md and CONTRIBUTING.md replace that.
Why: AGENTS.md:11, CONTRIBUTING.md:73-75, project.yml:24, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:36
