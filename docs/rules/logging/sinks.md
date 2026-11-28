---
description: Where logs go: os.Logger and file sinks, categories, rotation, retention, location, confidential data
paths: ["Verborra/**"]
---

# Logging sinks

### Rule: use os.Logger
Logging MUST use `os.Logger` (Unified Logging System).
Why: docs/speckit_archive/constitution.md:204-205

### Rule: one logger category per module
Each module/service MUST create its own `os.Logger` instance with a unique category (subsystem + category) for filtering in Console.app. Spec 007 adds: the categories and the services that use them are listed in `Verborra/Models/LogCategory.swift` (for example `audio`, `bluetooth`, `engine`, `tap`, `stream` for audio capture, `api` for the API services, `permissions`, `userAction`, `lifecycle`, `settings`, `system`); hotkey services now use their own `hotkey` category. Spec 015 adds: each new service gets its own category.
Why: docs/speckit_archive/constitution.md:205-208, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:156-166, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:59
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift

### Rule: console and file
Logs MUST be output simultaneously to the console (Console.app / Xcode Console) and to a file. Spec 007 adds: these are two independent sinks, os.Logger and a JSONL file.
Why: docs/speckit_archive/constitution.md:209-210, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:9
Enforced: VerborraTests/Logging/DiagnosticLoggerTests.swift

### Rule: rotate log files
Log files MUST be rotated every 1 hour (see limits.md › log-rotation).
Why: docs/speckit_archive/constitution.md:214
Enforced: VerborraTests/Logging/LogFileManagerTests.swift

### Rule: delete old log files
Log files older than 24 hours MUST be deleted automatically (see limits.md › log-retention). Spec 007 adds: the cleanup runs at app startup.
Why: docs/speckit_archive/constitution.md:215-216, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:132
Enforced: VerborraTests/Logging/LogFileManagerTests.swift

### Rule: configurable retention
The retention period (default: see limits.md › log-retention) MUST be configurable in the app's advanced settings.
Why: docs/speckit_archive/constitution.md:217-218

### Rule: logs in Application Support
Log files MUST be located in the app's standard Application Support directory.
Why: docs/speckit_archive/constitution.md:219-220

### Rule: no confidential data in logs
It is PROHIBITED to log confidential data (API keys, audio buffer contents, recognized text). Spec 015 adds: no keystrokes are logged either.
Why: docs/speckit_archive/constitution.md:261-263, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:59
Enforced: VerborraTests/Logging/SensitiveMaskerTests.swift

### Rule: private values in os_log
Confidential values in os_log use `\(value, privacy: .private)`. The current code breaks this rule: `DiagnosticLogger` uses `privacy: .public`.
Why: docs/speckit_archive/constitution.md:263

### Rule: mask confidential data in files
In log files, confidential data MUST be masked (for example, `sk-...XXXX`). Spec 007 adds: `SensitiveMasker` masks it before JSONL serialization.
Why: docs/speckit_archive/constitution.md:264-265, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:146
Enforced: VerborraTests/Logging/SensitiveMaskerTests.swift
