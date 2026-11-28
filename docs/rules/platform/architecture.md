---
description: Code architecture of Verborra - MVVM with Observation, layering, MainActor isolation, networking and crash handling
paths: ["Verborra/**"]
---

# Architecture

### Rule: MVVM with Observation
The architectural pattern is MVVM using `@Observable` (Observation framework) for macOS 15+.
Why: docs/speckit_archive/constitution.md:53-54

### Rule: URLSession with async/await
Network requests MUST use `URLSession` and Swift Concurrency (`async`/`await`).
Why: docs/speckit_archive/constitution.md:55-56

### Rule: layering models < services < view models < views
Models have no dependencies; services depend on models; ViewModels depend on models and services; views depend on the ViewModel; `OverlayContentView` composes the UI and `VerborraApp` is the entry point. `Verborra/Support/` holds the Objective-C shim.
Why: docs/speckit_archive/specs/005-recording-window-redesign/plan.md:178-182, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:192

### Rule: services and ViewModels are @MainActor
Isolate ViewModels (`RecordingViewModel`, `OnboardingViewModel`) and stateful services such as `AudioCaptureService` with `@MainActor` (`@MainActor @Observable final class`), not with a custom Swift actor: all mutations and UI updates are serialized on the main thread, with lock-free mechanisms for the audio thread. Use `nonisolated` only where MainActor isolation is not required.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:10, docs/speckit_archive/specs/008-fix-async-concurrency/research.md:396-407, docs/speckit_archive/specs/008-fix-async-concurrency/spec.md:226

### Rule: ViewModels stop timers in explicit cleanup() before window close
Invalidate all timers in an explicit `cleanup()` called before the window closes; `deinit` is only a backup, because in Swift 5.9 `deinit` may run on an arbitrary thread.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:179, docs/speckit_archive/specs/008-fix-async-concurrency/research.md:438

### Rule: cross-thread callbacks are @Sendable @MainActor closures
Callbacks invoked across threads are `@Sendable @MainActor` closures, not non-Sendable closures (done for `AudioCaptureService.onAutoStop` and `onDeviceError`; the `AudioDeviceManager` callbacks are still non-Sendable).
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:221

### Rule: crash on uncaught exceptions in DEBUG builds only
In DEBUG builds only, register `NSApplicationCrashOnExceptions = true` via `UserDefaults.standard.register(defaults:)`; release builds keep AppKit's default (log and continue).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:12, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:137-138
