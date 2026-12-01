---
description: Product principles: native macOS feel, minimalism, menu bar app, latency, progress, memory, icons
always: true
---

# Product principles

### Rule: native macOS feel
The application MUST feel like a native part of macOS. Spec 005 adds: build the UI with SwiftUI and NSPanel.
Why: docs/speckit_archive/constitution.md:25, docs/speckit_archive/specs/005-recording-window-redesign/plan.md:28

### Rule: follow Apple HIG
The application MUST follow Human Interface Guidelines from Apple for macOS.
Why: docs/speckit_archive/constitution.md:36-37

### Rule: one task done well
The application MUST solve one task and solve it excellently.
Why: docs/speckit_archive/constitution.md:72

### Rule: minimal interface
The interface MUST contain a minimum of elements: the recording window, status indicator, settings (hotkey, API key, language).
Why: docs/speckit_archive/constitution.md:74-76

### Rule: menu bar app without Dock icon
The application MUST live in the Menu Bar (LSUIElement = YES), without an icon in the Dock. Spec 001 adds: LSUIElement is set in `Info.plist`, so the app shows neither in the Dock nor in Cmd+Tab.
Why: docs/speckit_archive/constitution.md:77-78, docs/speckit_archive/specs/001-voice-input/research.md:245

### Rule: hotkey to recording latency
The time from pressing the hotkey to readiness for recording MUST NOT exceed 300 ms (see limits.md › hotkey-to-recording).
Why: docs/speckit_archive/constitution.md:79-80

### Rule: show progress while waiting for the API
The time from the end of recording to receiving the text depends on the API, but the UI MUST show progress (animation).
Why: docs/speckit_archive/constitution.md:81-82

### Rule: idle memory footprint
Keep RAM use while idle under 50 MB, a performance goal and constraint of spec 001 (see limits.md › idle-memory).
Why: docs/speckit_archive/specs/001-voice-input/plan.md:19

### Rule: SF Symbols for all icons
Use system SF Symbols (`Image(systemName:)`) for icons, with no additional icon resources. Exception: the brand mark is not an SF Symbol. The app icon is `Verborra/VerborraAppIcon.icon`, the menu bar shows its five bars as a template image drawn in code (`MenuBarIcon`), and the About tab and the onboarding welcome step show the app icon.
Why: docs/speckit_archive/specs/005-recording-window-redesign/research.md:56, issue #2 (owner decision 2026-12-01)
