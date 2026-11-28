---
description: How the logging code works: DiagnosticLogger facade, JSONL writer, file naming and rotation, flushing, masking, throttling, watchdog
paths: ["Verborra/**"]
---

# Logging implementation

### Rule: logging call never blocks the caller
A logging call MUST NOT block the calling thread: pass the data asynchronously to a serial queue and write the file on a background thread; the real-time audio callback depends on this. Logging MUST NOT add more than 10 ms to hotkey reaction time (see limits.md › logging-latency-budget).
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:24-25, docs/speckit_archive/specs/007-diagnostic-logging/spec.md:302

### Rule: breadcrumb trail on ERROR
Keep a per-flow breadcrumb trail of 20 steps (see limits.md › breadcrumb-depth) for contextual ERROR messages.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:13
Enforced: VerborraTests/Logging/FlowTrackerTests.swift

### Rule: log directory Application Support/Verborra/Logs
Store the logs as JSONL files (`*.jsonl`) in `~/Library/Application Support/Verborra/Logs/`.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:129
Enforced: VerborraTests/Logging/LogFileManagerTests.swift

### Rule: os.Logger subsystem dev.apeek.verborra
Each DiagnosticLogger wraps an `os.Logger` with subsystem `dev.apeek.verborra`.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:102

### Rule: OFF during recording takes effect after it ends
Switching to OFF during an active recording is deferred until the current recording operation completes, so context is not lost in case of an error; until then only ERROR is written. This contradicts logging/levels › level change without restart (the constitution's "immediately"); the owner decides which stands.
Why: docs/speckit_archive/specs/007-diagnostic-logging/spec.md:269
Enforced: VerborraTests/Logging/DeferredOffTests.swift

### Rule: hourly log file name verborra-yyyy-MM-dd'T'HH.jsonl
Name log files `verborra-yyyy-MM-dd'T'HH.jsonl` (hourly granularity, sorts lexicographically); a size rotation adds a `_N` suffix.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:130
Enforced: VerborraTests/Logging/LogFileManagerTests.swift

### Rule: rotate hourly or at the size limit
Rotate the log file every hour (see limits.md › log-rotation) or at 50 MB (see limits.md › log-file-max-size), whichever comes first.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:131
Enforced: VerborraTests/Logging/LogFileManagerTests.swift

### Rule: flush the file immediately on ERROR
Flush the log file immediately on every ERROR, so ERROR messages are on disk if the app crashes; flush the other levels periodically, every 5 s (see limits.md › log-flush-interval).
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:133, docs/speckit_archive/specs/007-diagnostic-logging/spec.md:298

### Rule: on disk error fall back to os_log only
If the disk is full or the log file cannot be created, switch to os_log (console) only and attempt cleanup to free space; the writer retries the file after 30 s.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:134

### Rule: mask API keys as sk-...last4
Mask an API key as `sk-...XXXX` (prefix of 3 characters plus the last 4 characters); a key shorter than 8 characters becomes `***`.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:147, docs/speckit_archive/specs/007-diagnostic-logging/research.md:105
Enforced: VerborraTests/Logging/SensitiveMaskerTests.swift

### Rule: cap logged payloads
Spec 007 (and the code) logs API request/response payloads in DEBUG as their first 500 characters, which contradicts the constitution's full payload in logging/levels › DEBUG mode content (the owner decides) (see limits.md › debug-payload-max-chars); `FormattingService` logs the first 200 characters of the prompt and input text. Cap OpenAI error bodies (see limits.md › openai-error-body-log-cap), streaming error bodies (see limits.md › streaming-error-body-log-cap) and the logged system prompt (see limits.md › system-prompt-log-cap). A cap never allows logging confidential data (see logging/sinks › no confidential data in logs).
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:149

### Rule: log audio metadata only, never samples
Never log the audio buffer; log only its metadata (samples, format).
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:150
Enforced: VerborraTests/Logging/SensitiveMaskerTests.swift

### Rule: logger per type via DiagnosticLogger.logger(for:)
Each service creates its own logger with the static factory method and stores it as a property: `private let log = DiagnosticLogger.logger(for: .audio)`. Do NOT pass the logger through a DI constructor, so signatures and protocols of existing services stay unchanged.
Why: docs/speckit_archive/specs/007-diagnostic-logging/plan.md:185, docs/speckit_archive/specs/007-diagnostic-logging/research.md:122
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift

### Rule: log only through DiagnosticLogger
All logging, including new async paths, uses the existing `DiagnosticLogger` facade: it dispatches to two independent sinks (os.Logger and a JSONL file via an async serial queue) and provides categories, levels OFF/ERROR/INFO/DEBUG, sessionId, FlowTracker breadcrumbs and SensitiveMasker.
Why: docs/speckit_archive/specs/007-diagnostic-logging/research.md:8, docs/speckit_archive/specs/008-fix-async-concurrency/spec.md:191
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift

### Rule: file log is JSONL, one JSON object per line
Write the file log as JSON Lines (JSONL): each line is one valid JSON object.
Why: docs/speckit_archive/specs/007-diagnostic-logging/research.md:27
Enforced: VerborraTests/Logging/LogEntryTests.swift

### Rule: throttle Bluetooth events per device
Log each Bluetooth connect/disconnect event, but no more often than once per 100 ms per device, throttling each device independently (see limits.md › bluetooth-log-throttle). The constitution's logging/events › log Bluetooth events has no throttle; the owner decides whether throttled events may be dropped.
Why: docs/speckit_archive/specs/007-diagnostic-logging/spec.md:263
Enforced: VerborraTests/Logging/BluetoothLogThrottleTests.swift

### Rule: log the OpenAI error body on every non-200, capped
On every non-200 response, capture the response body as the `body` parameter of the ERROR log line in both `StreamingFormattingService.swift` and the non-streaming `FormattingService.swift`, capped (see limits.md › openai-error-body-log-cap).
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:79

### Rule: log uncaught exceptions at ERROR and flush in all builds
In all builds, install `NSSetUncaughtExceptionHandler`; the handler writes an ERROR and calls `JSONLFileWriter.shared.flushSync()`.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:136

### Rule: the watchdog never touches main-actor state
The watchdog never touches main-actor state: it reads only the HangContext snapshot and never calls into main-actor code, including `DiagnosticLogger.appStateProvider`.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:40, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:126
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift

### Rule: MainThreadWatchdog writes WARN on main-thread stalls
`MainThreadWatchdog` runs on its own utility `DispatchQueue`. If the main thread has not answered for more than 2 s (see limits.md › main-thread-stall-threshold) and no stall is open, it writes one WARN with context and opens a stall episode; on recovery it writes INFO "Main thread recovered" with the total stall duration. It starts in `applicationDidFinishLaunching` and is suspended while logging is OFF.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:124-126
Enforced: VerborraTests/Logging/MainThreadWatchdogTests.swift
