---
description: Audio capture setup: AVAudioEngine, CoreAudio devices, engine host, tap installation, start deadline
paths: ["Verborra/Services/**"]
---

# Audio capture

### Rule: device sample rate from kAudioDevicePropertyNominalSampleRate
Get the device sample rate by an explicit CoreAudio `kAudioDevicePropertyNominalSampleRate` request, not from `inputNode.outputFormat(forBus: 0)`, which can return a stale rate after setInputDevice (44100 vs 48000).
Why: docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:141, docs/speckit_archive/specs/008-fix-async-concurrency/spec.md:239

### Rule: CFString from CoreAudio via Unmanaged takeRetainedValue
Read the device UID from CoreAudio as `Unmanaged<CFString>?` and take it with `takeRetainedValue()`, not via `&uid` on a CFString; CoreAudio returns a retained CFString, so `takeRetainedValue()` manages its memory.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/research.md:180, docs/speckit_archive/specs/008-fix-async-concurrency/research.md:205

### Rule: new AVAudioEngine for every recording
Create a new AVAudioEngine for every recording; Bluetooth devices require a full AVAudioEngine recreation for every recording.
Why: docs/speckit_archive/specs/008-fix-async-concurrency/spec.md:248

### Rule: never change the system default input device
Do not change the system default input device; it is invasive for other applications.
Why: docs/speckit_archive/specs/009-audio-device-selector/research.md:284

### Rule: all AVAudioEngine and CoreAudio setup runs on the AudioEngineHost serial queue, never main
Do all `AVAudioEngine` and CoreAudio setup (creation, `inputNode`, `AudioUnitSetProperty(CurrentDevice)`, `installTap`, `prepare`, `start`, `stop`, `removeTap`) in `AudioEngineHost`, a `final class` that owns the `AVAudioEngine` and runs this work on its private serial `DispatchQueue`; never block main with CoreAudio or engine calls. `AudioCaptureService` stays the `@MainActor` facade over the host. The host never touches main-actor state; its results come back as value types only.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:12, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:40, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:65

### Rule: install the tap with format nil after a stale-node check
Do not force the hardware-rate tap format: if the node rate (`inputNode.outputFormat(forBus: 0)`) equals the hardware rate (`kAudioDevicePropertyNominalSampleRate`), install the tap with `format: nil`; if they differ, throw away the engine, create a fresh one, set the device and check once more; if they still differ, fail with `recordingStartFailed(.formatMismatch)` and log ERROR with both formats.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:12, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:75
Enforced: VerborraTests/ViewModels/RecordingStartTests.swift

### Rule: wrap installTap, prepare and start in the VBRTryCatch shim
Wrap `installTap`, `prepare` and `start` in the Objective-C `@try/@catch` shim `VBRTryCatch(void (^)(void)) -> NSError?`, so AVAudioEngine `NSException`s become recoverable errors; log a caught exception at ERROR and count the attempt as failed.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:12, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:76

### Rule: never switch microphone automatically
Never switch the microphone automatically: there is no automatic fallback to the system default microphone.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:40, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:12
Enforced: VerborraTests/ViewModels/RecordingStartTests.swift

### Rule: reuse the audio host unless one of its calls timed out
Reuse the audio host unless a call on it timed out, so stop and start never overlap: the `hostTimedOut` flag is set only when `raceWithTimeout` fires for a call on that host (cleared on a new host); a queued teardown runs before the next start on the same serial queue; a host is abandoned only after one of its calls actually timed out.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:18, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:400
Enforced: VerborraTests/Services/AudioCaptureHostReuseTests.swift

### Rule: recording start finishes or fails within the deadline
Recording start succeeds or shows an error within 5 s (see limits.md › recording-start-deadline).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:38
Enforced: VerborraTests/ViewModels/RecordingStartTests.swift
