---
description: Real-time audio thread: tap handler limits, ring buffer, atomics, hops to the main thread
paths: ["Verborra/Services/**"]
---

# Real-time audio

### Rule: audio buffers reach the main thread through the SPSC ring buffer
Pass `AVAudioPCMBuffer`s from the `installTap` audio callback to the main thread through the lock-free SPSC (single-producer, single-consumer) ring buffer on `swift-atomics`; the main thread reads it via `updateLevelsFromAtomic()` (see limits.md › audio-ring-buffer-capacity, limits.md › audio-drain-interval).
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:66, docs/speckit_archive/specs/008-fix-async-concurrency/spec.md:231
Enforced: VerborraTests/Services/SPSCRingBufferTests.swift

### Rule: no locks, allocations or actor hops in the audio callback
In the real-time audio callback, locks (`NSLock` can block it and drop frames), memory allocation (`Array.append()` can reallocate) and actor hops are forbidden; audio capture must be real-time (lock-free).
Why: docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:19, docs/speckit_archive/specs/008-fix-async-concurrency/research.md:72-73, docs/speckit_archive/specs/009-audio-device-selector/plan.md:18
Enforced: VerborraTests/Services/SPSCRingBufferTests.swift (ring buffer only)

### Rule: no DiagnosticLogger calls from the audio tap
DiagnosticLogger calls are forbidden from the real-time audio tap callback; log from it only through atomic counters (write count, dropped count) incremented there.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/spec.md:238, docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:33

### Rule: log ring buffer stats from the main-thread drain
Log aggregated ring buffer statistics at DEBUG, category `tap`, from the drain on the main thread (`updateLevelsFromAtomic()`) (see limits.md › drain-log-interval).
Why: docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:104, docs/speckit_archive/specs/008-fix-async-concurrency/spec.md:238

### Rule: CoreAudio listeners hop to the main thread
CoreAudio property listeners hop to the main thread via `DispatchQueue.main.async`.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:121

### Rule: scalar values cross threads via atomics
Pass scalar values across threads via atomics: `audioLevel` is a `ManagedAtomic<UInt32>` with a Float ↔ UInt32 bitcast.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:150

### Rule: audio tap handler is nonisolated
Make the audio tap handler a `nonisolated` function to escape `@MainActor` isolation.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:314

### Rule: audio tap uses lock-free operations only
In the tap handler use lock-free operations only (ring buffer write, atomic audioLevel, atomic duration).
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:333

### Rule: audio tap does not call DispatchQueue.main.async
Do not call `DispatchQueue.main.async` in the tap handler.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:337

### Rule: audio tap does not touch @MainActor state
Do not access `@MainActor`-isolated properties in the tap handler.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:338

### Rule: audio tap gates on an atomic recording flag
The tap checks an atomic `_isRecording: ManagedAtomic<Bool>` instead of `engine?.isRunning`; store it `.releasing` in `startRecording` and load it `.acquiring` in the tap.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:345

### Rule: audio thread counts, main thread decides
Count in the audio callback, decide on the main thread: an atomic counter of consecutive zero-buffers in the tap, checked by a Timer on the main thread, detects a dead device, and the decision to stop happens on the main thread.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:363, docs/speckit_archive/specs/008-fix-async-concurrency/research.md:367
