---
description: Log modes OFF/ERROR/INFO/DEBUG, the WARN severity, what each mode writes, ERROR context, level setting
paths: ["Verborra/**"]
---

# Logging levels

### Rule: four log modes
Four logging modes are supported: OFF, ERROR, INFO, DEBUG. Spec 015 adds: do not change the user-selectable log modes.
Why: docs/speckit_archive/constitution.md:180-181, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:40
Enforced: VerborraTests/Logging/LogLevelFilterTests.swift

### Rule: default level INFO
The default logging level is INFO.
Why: docs/speckit_archive/constitution.md:182

### Rule: OFF disables both sinks
OFF: logging is fully disabled (both sinks, os_log and file, stop writing).
Why: docs/speckit_archive/constitution.md:183-184
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift, VerborraTests/Logging/LogLevelFilterTests.swift

### Rule: ERROR mode content
ERROR mode: only errors and failures.
Why: docs/speckit_archive/constitution.md:185
Enforced: VerborraTests/Logging/LogLevelFilterTests.swift

### Rule: INFO mode content
INFO mode: errors + key lifecycle events: start/stop of recording, audio device selection, device switching, API call results, user actions (button presses, hotkeys). Spec 013 adds: chat message and transcription content are never logged at INFO.
Why: docs/speckit_archive/constitution.md:186-189, docs/speckit_archive/specs/013-dictation-flow-rework/research.md:162
Enforced: VerborraTests/Logging/LogLevelFilterTests.swift

### Rule: DEBUG mode content
DEBUG mode: everything: audio stream parameters, intermediate states, timings, full payload of API requests and responses (except confidential data). The 500-character cap of spec 007 and the code contradicts this: see logging/implementation › cap logged payloads (an open question for the owner).
Why: docs/speckit_archive/constitution.md:190-193, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:120

### Rule: WARN severity
Log entries MAY carry the WARN severity (degraded but non-failing conditions, e.g. an unresponsive main thread). WARN entries MUST be written whenever ERROR entries are written (ERROR, INFO, DEBUG modes) and never in OFF. WARN does not add a fifth mode. Spec 015 adds: `LogLevel` gets no new case; a separate `LogEntry` severity label carries "WARN".
Why: docs/speckit_archive/constitution.md:194-198, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:146
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift

### Rule: errors in every mode but OFF
Errors MUST be logged at the ERROR, INFO, and DEBUG levels. In OFF mode logging is fully disabled, including errors.
Why: docs/speckit_archive/constitution.md:199-201

### Rule: ERROR context
Each ERROR message MUST contain context: the method name, call parameters, and error description. Spec 007 adds: on ERROR, drain the flow's breadcrumbs (a per-flow ring buffer, see limits.md › breadcrumb-depth) into the JSONL record and remove the flow; a flow runs from the initiating user action (hotkey press, recording start) to completion (text paste) or the error.
Why: docs/speckit_archive/constitution.md:202-203, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:139-140, docs/speckit_archive/specs/007-diagnostic-logging/research.md:63-70
Enforced: VerborraTests/Logging/ErrorContextTests.swift, VerborraTests/Logging/FlowTrackerTests.swift

### Rule: log level in Advanced Settings
The logging level MUST be configurable in the app's Advanced Settings. Spec 007 adds: logging adds one section to Advanced Settings (a Picker for `LogLevel` in `AdvancedSettingsTab.swift`) and does not affect the main UI.
Why: docs/speckit_archive/constitution.md:224-225, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:36, docs/speckit_archive/specs/007-diagnostic-logging/research.md:137

### Rule: level change without restart
Switching the level MUST take effect immediately, without restarting the app. Spec 007 adds: the level is checked on every logging call; a switch during active recording applies immediately and does not interrupt the recording. The deferred OFF of spec 007 contradicts this: see logging/implementation › OFF during recording takes effect after it ends (an open question for the owner).
Why: docs/speckit_archive/constitution.md:226-227, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:124, docs/speckit_archive/specs/007-diagnostic-logging/spec.md:267
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift, VerborraTests/Logging/DeferredOffTests.swift
