---
description: Which events the app must log: Bluetooth, audio devices, recording, permissions, API, user actions, system calls, lifecycle
paths: ["Verborra/**"]
---

# Logging events

### Rule: detailed diagnostic logging
The app MUST provide detailed diagnostic logging for debugging all aspects of operation.
Why: docs/speckit_archive/constitution.md:175-176
Enforced: VerborraTests/Logging

### Rule: log Bluetooth events
MUST log Bluetooth / AirPods events: discovery, connection, disconnection, profile change (A2DP <-> HFP/SCO), loss of connection with the device.
Why: docs/speckit_archive/constitution.md:233-235

### Rule: log audio device events
MUST log audio device events: enumeration of available devices, start of device use, switching between devices, active stream parameters (sample rate, channels, format). Spec 007 adds: if the device audio stream format does not match the engine's expected format, the mismatch MUST be logged with both formats and the result of automatic conversion (if applicable); if the audio engine cannot start (e.g. device busy with another application), the error MUST be logged with cause description and device name.
Why: docs/speckit_archive/constitution.md:236-239, docs/speckit_archive/specs/007-diagnostic-logging/spec.md:274-278

### Rule: log recording events
MUST log audio recording events: AVAudioEngine initialization, input node setup, tap start/stop, audio format configuration.
Why: docs/speckit_archive/constitution.md:240-242

### Rule: log permission events
MUST log permission events: microphone access request (AVCaptureDevice.requestAccess), request result, Accessibility check (AXIsProcessTrusted), permission status change.
Why: docs/speckit_archive/constitution.md:243-246

### Rule: log API requests
MUST log API requests: URL, HTTP method, payload size, response status, execution time; in DEBUG, full request and response payload (headers without API key, request body, response body).
Why: docs/speckit_archive/constitution.md:247-250

### Rule: log user actions
MUST log user actions: hotkey press, UI button presses, prompt/language selection, settings change (old -> new value, except API key). Spec 015 adds: log at INFO login item changes; shortcut changes as "Global shortcut changed" with `old` and `new` in symbol form; prompt changes as `userAction` INFO "Prompt changed" with `from`, `to`, `source: key|menu` (microphone and language changes get the same log line); and INFO/ERROR `Microphone switch` with names, outcome and duration.
Why: docs/speckit_archive/constitution.md:251-253, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:59, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:207-232

### Rule: log system calls
MUST log system calls: interaction with CGEvent, NSPasteboard, NSWorkspace, SMAppService.
Why: docs/speckit_archive/constitution.md:254-255

### Rule: log lifecycle events
MUST log lifecycle events: app startup, termination, transition to background, return to active state.
Why: docs/speckit_archive/constitution.md:256-257

### Rule: ERROR on every audio setup failure with step, device, formats and reason
Write an ERROR on every audio setup failure, with the method, parameters and reason.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:12, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:59
