# Map: Spec Kit → rules, ADRs, plans (verborra)

The plan of task 0-spec-kit-migration (stage 3 of `/mangal:speckit-migrate`). Built from `inventory.tsv` and
`facts/*.md` (17 ledgers, 2968 facts) and checks of the code. Approve it by answering the questions at the end and
writing your name and the date into `approved` next to this file.

Conflict order used: the code and CI; the later constitution version (2.0.2); an ADR; `CLAUDE.md`; the spec with the
higher number. "The code wins" was used only for facts about the project, never to change a rule: a rule the code
breaks stays as written and is listed under "Code that breaks a rule".

Paths after the move: `docs/rules/`, `docs/adr/`, `docs/plans/`, `docs/speckit_archive/` (specs under
`docs/speckit_archive/specs/`, the constitution at `docs/speckit_archive/constitution.md`).

## Facts

| id | goes to | how much | reason |
|---|---|---|---|
| C-001 | archive | whole | constitution version history; archive keeps it |
| C-002 | archive | whole | constitution version history; archive keeps it |
| C-003 | archive | whole | constitution version history; archive keeps it |
| C-004 | agents | whole (project line) | - |
| C-005 | agents | whole (stack line) | - |
| C-006 | agents | whole (stack line) | - |
| C-007 | rule process/governance: follow the rules | whole; 'principles' are now the rule files | - |
| C-008 | rule process/governance: deviation only by changing the rule | Spec Kit amendment commands left out (dropped); the owner-approved change of a rule file is the procedure | - |
| C-009 | rule product/principles: native macOS feel | whole | - |
| C-010 | rule platform/stack: SwiftUI and native components only | whole | - |
| C-011 | rule platform/stack: minimum macOS 15 | whole | - |
| C-012 | rule platform/stack: support macOS 15, 26 and higher | whole | - |
| C-013 | rule platform/stack: global hotkey via Accessibility API or CGEvent | whole | - |
| C-014 | rule platform/stack: paste via system mechanisms | whole | - |
| C-015 | rule product/principles: follow Apple HIG | whole | - |
| C-016 | rule platform/stack: compact non-activating recording panel | whole | - |
| C-017 | rule platform/stack: no web technologies | whole; the rationale is the Why | - |
| C-018 | rule platform/stack: Swift only | whole | - |
| C-019 | rule platform/stack: Swift 5.9 or higher | whole | - |
| C-020 | rule platform/stack: Swift Package Manager | whole | - |
| C-021 | rule platform/architecture: MVVM with Observation | whole | - |
| C-022 | rule platform/architecture: URLSession with async/await | whole | - |
| C-023 | rule platform/stack: Objective-C only for system APIs | whole | - |
| C-024 | rule platform/stack: minimal dependencies | whole | - |
| C-025 | rule platform/stack: justify each dependency | place changed: research.md of the feature -> the plan of the feature in docs/plans/ (question Q4) | - |
| C-026 | archive | whole | rationale of Principle 2; rules cite it as Why |
| C-027 | rule product/principles: one task done well | whole | - |
| C-028 | rule product/principles: minimal interface | whole | - |
| C-029 | rule product/principles: menu bar app without Dock icon | whole | - |
| C-030 | rule product/principles: hotkey to recording latency | whole; number also in limits.md › hotkey-to-recording | - |
| C-031 | rule product/principles: show progress while waiting for the API | whole | - |
| C-032 | rule platform/storage: settings in UserDefaults or AppStorage | whole | - |
| C-033 | rule platform/storage: no external databases | whole; no DB exists, the ban stands | - |
| C-034 | rule platform/storage: API key in Keychain | whole | - |
| C-035 | archive | whole | rationale of Principle 3; rules cite it as Why |
| C-036 | rule security/privacy: maximum protection for audio and keys | whole | - |
| C-037 | rule security/privacy: audio goes directly to OpenAI | whole | - |
| C-038 | rule security/privacy: no audio on disk | whole | - |
| C-039 | rule security/privacy: debug audio only when the user enables it | whole | - |
| C-040 | rule security/privacy: debug audio off by default | whole | - |
| C-041 | rule platform/storage: API key in Keychain | whole (same as C-034) | - |
| C-042 | rule security/privacy: no API key in UserDefaults, plist or plain text | whole | - |
| C-043 | rule security/app-hardening: handle revoked permissions | whole | - |
| C-044 | rule security/privacy: HTTPS with TLS 1.2 or higher | whole | - |
| C-045 | rule security/privacy: no telemetry without consent | whole | - |
| C-046 | rule security/app-hardening: no App Sandbox, compensating controls | whole; reason in ADR-0001 | - |
| C-047 | adr new 0001-no-app-sandbox | whole | - |
| C-048 | rule security/app-hardening: no App Sandbox, compensating controls | whole | - |
| C-049 | rule security/app-hardening: minimal entitlements | whole | - |
| C-050 | rule security/app-hardening: justify each entitlement | place changed: research.md of the feature -> the plan of the feature in docs/plans/ (question Q4) | - |
| C-051 | rule security/app-hardening: Hardened Runtime for release builds | whole | - |
| C-052 | rule security/app-hardening: ad-hoc signing by default | whole; reason in ADR-0002 | - |
| C-053 | adr new 0002-ad-hoc-signing | whole | - |
| C-054 | rule security/app-hardening: detect re-ask of Accessibility and login item re-approval | whole | - |
| C-055 | rule security/app-hardening: stable team identity recommended | whole | - |
| C-056 | rule security/input-observers: input observers do not log keystrokes | whole | - |
| C-057 | rule security/input-observers: input observers log only shortcut fired and own state | whole | - |
| C-058 | rule security/input-observers: input observers off the main thread | whole | - |
| C-059 | rule security/input-observers: what counts as an input observer | whole | - |
| C-060 | rule security/input-observers: what counts as an input observer | whole | - |
| C-061 | rule security/input-observers: what counts as an input observer | whole | - |
| C-062 | adr new 0001-no-app-sandbox | whole | - |
| C-063 | rule quality/code: code is testable and maintainable | whole | - |
| C-064 | rule quality/code: unit tests for business logic | whole | - |
| C-065 | rule quality/code: network behind protocols | whole | - |
| C-066 | rule quality/code: UI tests recommended for critical scenarios | whole | - |
| C-067 | rule quality/code: every PR passes SwiftLint | whole | - |
| C-068 | rule quality/code: every PR builds without warnings | whole | - |
| C-069 | rule quality/code: lint covers changed files | whole | - |
| C-070 | rule quality/code: SwiftLint is development-only | whole | - |
| C-071 | rule quality/code: SwiftLint is not shipped | whole | - |
| C-072 | rule quality/code: follow Swift API Design Guidelines | whole | - |
| C-073 | rule quality/code: graceful API errors with clear messages | whole | - |
| C-074 | archive | whole | rationale of Principle 5; rules cite it as Why |
| C-075 | rule logging/events: detailed diagnostic logging | whole | - |
| C-076 | rule logging/levels: four log modes | whole | - |
| C-077 | rule logging/levels: default level INFO | whole | - |
| C-078 | rule logging/levels: OFF disables both sinks | whole | - |
| C-079 | rule logging/levels: ERROR mode content | whole | - |
| C-080 | rule logging/levels: INFO mode content | whole | - |
| C-081 | rule logging/levels: DEBUG mode content | whole | - |
| C-082 | rule logging/levels: WARN severity | whole | - |
| C-083 | rule logging/levels: WARN severity | whole | - |
| C-084 | rule logging/levels: WARN severity | whole | - |
| C-085 | rule logging/levels: errors in every mode but OFF | whole | - |
| C-086 | rule logging/levels: errors in every mode but OFF | whole | - |
| C-087 | rule logging/levels: ERROR context | whole | - |
| C-088 | rule logging/sinks: use os.Logger | whole | - |
| C-089 | rule logging/sinks: one logger category per module | whole | - |
| C-090 | rule logging/sinks: console and file | whole | - |
| C-091 | rule logging/sinks: rotate log files | whole; number also in limits.md › log-rotation | - |
| C-092 | rule logging/sinks: delete old log files | whole; number also in limits.md › log-retention | - |
| C-093 | rule logging/sinks: configurable retention | whole | - |
| C-094 | rule logging/sinks: logs in Application Support | whole | - |
| C-095 | rule logging/levels: log level in Advanced Settings | whole | - |
| C-096 | rule logging/levels: level change without restart | whole | - |
| C-097 | rule logging/events: log Bluetooth events | whole | - |
| C-098 | rule logging/events: log audio device events | whole | - |
| C-099 | rule logging/events: log recording events | whole | - |
| C-100 | rule logging/events: log permission events | whole | - |
| C-101 | rule logging/events: log API requests | whole | - |
| C-102 | rule logging/events: log user actions | whole | - |
| C-103 | rule logging/events: log system calls | whole | - |
| C-104 | rule logging/events: log lifecycle events | whole | - |
| C-105 | rule logging/sinks: no confidential data in logs | whole | - |
| C-106 | rule logging/sinks: private values in os_log | whole; the code breaks it (see Code that breaks a rule) | - |
| C-107 | rule logging/sinks: mask confidential data in files | whole | - |
| C-108 | archive | whole | rationale of Principle 6; rules cite it as Why |
| C-109 | rule platform/stack: Swift 5.9 or higher | whole (same as C-019) | - |
| C-110 | rule platform/stack: stack choices | whole | - |
| C-111 | rule platform/stack: minimum macOS 15 | whole (same as C-011) | - |
| C-112 | rule platform/stack: support macOS 15, 26 and higher | whole (same as C-012) | - |
| C-113 | rule platform/stack: Swift Package Manager | whole (same as C-020) | - |
| C-114 | rule platform/stack: stack choices | whole | - |
| C-115 | rule platform/stack: stack choices | whole | - |
| C-116 | rule platform/stack: stack choices | whole | - |
| C-117 | rule platform/stack: stack choices | whole | - |
| C-118 | rule platform/stack: stack choices | whole | - |
| C-119 | rule platform/stack: stack choices | whole | - |
| C-120 | rule platform/architecture: MVVM with Observation | whole (same as C-021) | - |
| C-121 | rule platform/stack: stack choices | whole | - |
| C-122 | rule platform/stack: stack choices | whole | - |
| C-123 | rule quality/code: SwiftLint is development-only | whole (same as C-070) | - |
| C-124 | rule platform/stack: stack choices | whole; no CI exists yet (see Code that breaks a rule) | - |
| C-125 | rule process/governance: record decisions as ADRs | whole; the amendment is now a change of a rule file plus an ADR | - |
| C-126 | rule process/governance: owner approves rule changes | whole | - |
| C-127 | rule process/governance: check dependent docs after a rule change | Sync Impact Report (Spec Kit) left out; the check of dependent rule files, ADRs and AGENTS.md stays | - |
| C-128 | dropped | - | Spec Kit process: Constitution Check stage of plan.md; compliance itself stays in C-007 |
| C-129 | dropped | - | Spec Kit process: /speckit.verify (does not exist in Spec Kit v1.2.0) |
| C-130 | rule process/governance: undocumented deviation is a defect | place changed: 'Complexity Tracking' of plan.md -> the plan of the task in docs/plans/ | - |
| CM-001 | agents | whole (project line) | - |
| CM-002 | dropped | - | Spec Kit process: this migration removes Spec Kit |
| CM-003 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-004 | agents | whole (storage line) | - |
| CM-005 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-006 | agents | whole (storage line) | - |
| CM-007 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-008 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-009 | agents | whole (storage line) | - |
| CM-010 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-011 | agents | whole (storage line) | - |
| CM-012 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-013 | agents | whole (storage line) | - |
| CM-014 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-015 | agents | file name corrected: CLAUDE.md says system_prompts.json, code writes prompts.json (Verborra/Services/PromptsStore.swift:21); both named | - |
| CM-016 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-017 | archive | whole | feature note of 014: no dependency added |
| CM-018 | agents | whole (storage line) | - |
| CM-019 | rule prompts/system-prompts: response-language override is in-memory only | whole | - |
| CM-020 | archive | whole | feature note of 014: its log event |
| CM-021 | agents | whole (stack lines with versions; Xcode 15+ kept with project.yml 16.0, swift-atomics 1.2.0+ with project.yml 1.3.0) | - |
| CM-022 | agents | whole (storage line) | - |
| CM-023 | agents | whole (model catalog line) | - |
| CM-024 | archive | whole | feature note of 015: no dependency added |
| 001-voice-input-001 | agents | whole | - |
| 001-voice-input-002 | rule platform/stack: Swift 5.9 or higher | whole (same as constitution) | - |
| 001-voice-input-003 | rule platform/stack: stack choices | whole (same as constitution) | - |
| 001-voice-input-004 | rule platform/storage: app data as JSON files in Application Support with atomic writes | UserDefaults, Keychain and no-DB parts are existing platform/storage rules | - |
| 001-voice-input-005 | rule quality/code: tests use XCTest or Swift Testing | SwiftLint part is quality/code every PR passes SwiftLint | - |
| 001-voice-input-006 | archive | - | superseded; code now MACOSX_DEPLOYMENT_TARGET 15.0 (project.yml), rule minimum macOS 15 |
| 001-voice-input-007 | archive | - | project description; single-user desktop app |
| 001-voice-input-008 | rule product/principles: hotkey to recording latency | whole (same as constitution); 300 ms overlay goal is the spec's number | - |
| 001-voice-input-009 | archive | - | feature success criterion SC-002 |
| 001-voice-input-010 | rule product/principles: idle memory footprint | whole (50 MB idle); no code check exists; number in limits.md › idle-memory | - |
| 001-voice-input-011 | rule integrations/openai: audio upload under the file size limit | whole (25 MB, AudioCaptureService.maxFileSize); number in limits.md › max-recording-file | - |
| 001-voice-input-012 | archive | - | feature note; app depends on the OpenAI API |
| 001-voice-input-013 | archive | - | plan scale estimate |
| 001-voice-input-014 | dropped | - | Spec Kit process (Constitution Check gate) |
| 001-voice-input-015 | rule platform/stack: stack choices | whole (same as constitution; spans Swift, SPM, MVVM, URLSession rules) | - |
| 001-voice-input-016 | rule product/principles: menu bar app without Dock icon | UserDefaults/Keychain/no-DB parts are platform/storage rules | - |
| 001-voice-input-017 | rule security/privacy: no audio on disk | whole (same as constitution); AudioFileWriter writes only when user enables audio saving | - |
| 001-voice-input-018 | rule security/privacy: HTTPS with TLS 1.2 or higher | only HTTPS; TLS version is the constitution's | - |
| 001-voice-input-019 | dropped | - | App Sandbox removed (no app-sandbox entitlement); replaced by no App Sandbox, compensating controls |
| 001-voice-input-020 | rule security/privacy: no telemetry without consent | whole (same as constitution); spec's stricter none not kept | - |
| 001-voice-input-021 | rule quality/code: network behind protocols | whole (same as constitution) | - |
| 001-voice-input-022 | rule quality/code: graceful API errors with clear messages | whole (same as constitution) | - |
| 001-voice-input-023 | dropped | - | App Sandbox removed (no app-sandbox entitlement); no DMG/notarization in repo |
| 001-voice-input-024 | rule platform/stack: Objective-C only for system APIs | whole (same as constitution) | - |
| 001-voice-input-025 | archive | - | feature detail; code now 3 dependencies, swift-atomics added (project.yml) |
| 001-voice-input-026 | rule product/principles: menu bar app without Dock icon | only LSUIElement; NSMicrophoneUsageDescription is a plist detail | - |
| 001-voice-input-027 | archive | - | feature detail (SupportedLanguage.swift) |
| 001-voice-input-028 | archive | - | feature design detail (APIKeyValidationService) |
| 001-voice-input-029 | archive | - | feature detail; code now 8 tabs (SettingsView.swift) |
| 001-voice-input-030 | agents | whole (code layout Verborra/Models, Services, Views, ViewModels) | - |
| 001-voice-input-031 | dropped | - | Spec Kit process (Complexity Tracking) |
| 001-voice-input-032 | rule platform/stack: approved dependencies | whole (swift-markdown >= 0.4.0) | - |
| 001-voice-input-033 | rule platform/stack: approved dependencies | whole (KeyboardShortcuts >= 2.0.0) | - |
| 001-voice-input-034 | dropped | - | App Sandbox removed (no app-sandbox entitlement) |
| 001-voice-input-035 | rule security/app-hardening: justify each entitlement | only the audio-input entitlement and its reason | - |
| 001-voice-input-036 | dropped | - | network.client entitlement gone with App Sandbox (Verborra.entitlements) |
| 001-voice-input-037 | archive | - | feature detail of permission flow |
| 001-voice-input-038 | archive | - | feature detail; code now asks in onboarding (PermissionsStep.swift) |
| 001-voice-input-039 | dropped | - | reason void: App Sandbox removed; no distribution setup in repo |
| 001-voice-input-040 | dropped | - | no DMG/notarization in repo; conflicts with ad-hoc signing by default |
| 001-voice-input-041 | archive | - | feature design detail (PermissionManager) |
| 001-voice-input-042 | archive | - | feature detail (count of protocols) |
| 001-voice-input-D1 | archive | - | feature design decision (MarkdownTextView) |
| 001-voice-input-043 | archive | - | feature design rationale |
| 001-voice-input-044 | archive | - | feature design rationale |
| 001-voice-input-045 | archive | - | feature detail; no didProcessEditing hook in code now |
| 001-voice-input-046 | archive | - | rejected option |
| 001-voice-input-047 | archive | - | rejected option |
| 001-voice-input-048 | archive | - | rejected option |
| 001-voice-input-049 | archive | - | rejected option |
| 001-voice-input-050 | rule platform/stack: approved dependencies | whole (swift-markdown: SPM, MIT, Apple) | - |
| 001-voice-input-D2 | archive | - | feature design decision (GlobalHotkeyService) |
| 001-voice-input-051 | archive | - | design rationale |
| 001-voice-input-052 | dropped | - | App Sandbox removed (no app-sandbox entitlement) |
| 001-voice-input-053 | archive | - | feature detail; code now custom ShortcutRecorderField.swift |
| 001-voice-input-054 | archive | - | design rationale |
| 001-voice-input-055 | archive | - | design rationale |
| 001-voice-input-056 | archive | - | design rationale |
| 001-voice-input-057 | archive | - | design rationale estimate |
| 001-voice-input-058 | archive | - | rejected option; code now uses CGEventTap for Fn (FnEventTap.swift, spec 015) |
| 001-voice-input-059 | archive | - | rejected option |
| 001-voice-input-060 | archive | - | rejected option |
| 001-voice-input-061 | archive | - | rejected option |
| 001-voice-input-062 | rule platform/stack: approved dependencies | whole (KeyboardShortcuts: SPM, MIT) | - |
| 001-voice-input-D3 | rule security/privacy: audio goes directly to OpenAI | only in-memory and direct send; WAV 16 kHz mono format is feature detail | - |
| 001-voice-input-063 | archive | - | design rationale |
| 001-voice-input-064 | archive | - | design calculation |
| 001-voice-input-065 | archive | - | feature implementation detail |
| 001-voice-input-066 | rule security/privacy: no audio on disk | whole (same as constitution); AudioFileWriter writes only when user enables audio saving | - |
| 001-voice-input-067 | archive | - | feature implementation detail |
| 001-voice-input-068 | dropped | - | replaced by spec 015 model catalog; STTModel now only gpt-transcribe |
| 001-voice-input-069 | archive | - | rejected option |
| 001-voice-input-070 | archive | - | rejected option |
| 001-voice-input-071 | archive | - | rejected option |
| 001-voice-input-D4 | rule platform/architecture: URLSession with async/await | whole (same as constitution) | - |
| 001-voice-input-072 | archive | - | feature detail; model list replaced (STTModel.swift) |
| 001-voice-input-073 | archive | - | feature detail; model list replaced (LLMModel.swift) |
| 001-voice-input-074 | rule platform/architecture: URLSession with async/await | whole (same as constitution) | - |
| 001-voice-input-075 | archive | - | design estimate |
| 001-voice-input-076 | archive | - | design estimate |
| 001-voice-input-077 | archive | - | feature detail; code now streams chat (StreamingFormattingService.swift) |
| 001-voice-input-078 | archive | - | OpenAI API reference note |
| 001-voice-input-079 | archive | - | OpenAI API reference note |
| 001-voice-input-080 | archive | - | OpenAI API reference note |
| 001-voice-input-081 | archive | - | OpenAI API reference note; logprobs not used |
| 001-voice-input-082 | rule integrations/openai: transcription uses response_format json | whole | - |
| 001-voice-input-083 | archive | - | rejected option |
| 001-voice-input-084 | archive | - | rejected option |
| 001-voice-input-085 | archive | - | rejected option; reversed, code now streams (StreamingFormattingService.swift) |
| 001-voice-input-086 | archive | - | API contract detail (TranscriptionService) |
| 001-voice-input-087 | archive | - | API contract detail (TranscriptionService) |
| 001-voice-input-088 | archive | - | API contract detail |
| 001-voice-input-089 | archive | - | API contract detail (FormattingService) |
| 001-voice-input-090 | archive | - | feature detail; code now sets 0.2 only when model supportsTemperature (FormattingService.swift) |
| 001-voice-input-091 | archive | - | feature detail (PromptsStore) |
| 001-voice-input-D5 | rule platform/stack: compact non-activating recording panel | whole (same as constitution) | - |
| 001-voice-input-092 | rule platform/stack: compact non-activating recording panel | whole (same as constitution) | - |
| 001-voice-input-093 | archive | - | feature detail; code now becomesKeyOnlyIfNeeded = false (OverlayPanel.swift) |
| 001-voice-input-094 | archive | - | panel config detail (OverlayPanel.swift) |
| 001-voice-input-095 | archive | - | panel config detail (OverlayPanel.swift) |
| 001-voice-input-096 | archive | - | panel config detail (OverlayPanel.swift) |
| 001-voice-input-097 | archive | - | panel config detail (OverlayPanel.swift) |
| 001-voice-input-098 | archive | - | panel config detail (OverlayPanel.swift) |
| 001-voice-input-099 | archive | - | panel config detail (OverlayPanel.swift) |
| 001-voice-input-D6 | rule platform/stack: paste via system mechanisms | whole (same as constitution) | - |
| 001-voice-input-100 | archive | - | feature detail (PasteService fallback) |
| 001-voice-input-101 | archive | - | design rationale |
| 001-voice-input-102 | archive | - | design rationale |
| 001-voice-input-103 | archive | - | feature detail (PasteService) |
| 001-voice-input-104 | rule security/privacy: restore the user's clipboard after paste | whole; 200 ms delay and changeCount check are the rule's detail | - |
| 001-voice-input-105 | dropped | - | reason void: App Sandbox removed; no distribution setup in repo |
| 001-voice-input-106 | dropped | - | no DMG/notarization in repo; conflicts with ad-hoc signing by default |
| 001-voice-input-107 | archive | - | feature detail; code now asks via onboarding buttons (PermissionsStep.swift) |
| 001-voice-input-108 | archive | - | rejected option |
| 001-voice-input-109 | archive | - | rejected option |
| 001-voice-input-110 | archive | - | rejected option |
| 001-voice-input-D7 | rule platform/storage: API key in Keychain | only Keychain; SecItem thin wrapper is feature detail | - |
| 001-voice-input-111 | rule platform/storage: API key in Keychain | whole (same as constitution) | - |
| 001-voice-input-112 | rule platform/storage: Keychain item attributes | whole (generic password, service bundle ID, account openai-api-key) | - |
| 001-voice-input-113 | dropped | - | App Sandbox removed (no app-sandbox entitlement) |
| 001-voice-input-114 | archive | - | design rationale |
| 001-voice-input-D8 | archive | - | feature design decision (LoginItemService) |
| 001-voice-input-115 | archive | - | design rationale |
| 001-voice-input-116 | dropped | - | App Sandbox removed (no app-sandbox entitlement) |
| 001-voice-input-117 | archive | - | feature implementation detail |
| 001-voice-input-118 | archive | - | platform note |
| 001-voice-input-D9 | rule product/principles: menu bar app without Dock icon | only LSUIElement; MenuBarExtra is feature detail | - |
| 001-voice-input-119 | archive | - | feature design detail |
| 001-voice-input-120 | archive | - | feature design detail |
| 001-voice-input-121 | rule product/principles: menu bar app without Dock icon | whole (same as constitution) | - |
| 001-voice-input-D10 | rule platform/storage: app data as JSON files in Application Support with atomic writes | whole | - |
| 001-voice-input-122 | rule platform/storage: app data as JSON files in Application Support with atomic writes | whole (rationale) | - |
| 001-voice-input-123 | rule platform/storage: app data as JSON files in Application Support with atomic writes | whole (Codable part) | - |
| 001-voice-input-124 | rule platform/storage: app data as JSON files in Application Support with atomic writes | whole (Application Support part) | - |
| 001-voice-input-125 | archive | - | feature detail (PromptsStore path prompts.json) |
| 001-voice-input-126 | archive | - | feature detail; voiceLanguage/textLanguage now read only for migration |
| 001-voice-input-127 | archive | - | rejected option |
| 001-voice-input-128 | archive | - | rejected option |
| 001-voice-input-129 | archive | - | rejected option |
| 001-voice-input-130 | archive | - | rejected option |
| 001-voice-input-D11 | archive | - | feature detail; selectors now in LLMSettingsTab.swift |
| 001-voice-input-131 | archive | - | feature design decision |
| 001-voice-input-132 | archive | - | feature UI detail (LLMSettingsTab) |
| 001-voice-input-133 | archive | - | feature detail; model now only in ModelSelectionMigrator.swift |
| 001-voice-input-134 | dropped | - | replaced by spec 015 model catalog |
| 001-voice-input-135 | archive | - | feature detail; model now only in ModelSelectionMigrator.swift |
| 001-voice-input-136 | dropped | - | replaced by spec 015 model catalog |
| 001-voice-input-137 | archive | - | feature detail; model now only in ModelSelectionMigrator.swift |
| 001-voice-input-138 | dropped | - | replaced by spec 015 model catalog |
| 001-voice-input-139 | archive | - | feature detail; model now only in ModelSelectionMigrator.swift |
| 001-voice-input-140 | rule integrations/openai: transcription uses response_format json | whole | - |
| 001-voice-input-141 | rule integrations/openai: transcription uses response_format json | whole | - |
| 001-voice-input-D12 | dropped | - | per-prompt languages removed; replaced by global language setting (spec 014) |
| 001-voice-input-142 | archive | - | feature design rationale |
| 001-voice-input-143 | archive | - | feature design rationale |
| 001-voice-input-144 | archive | - | feature detail (prompt language line) |
| 001-voice-input-145 | archive | - | feature detail (SupportedLanguage.swift) |
| 001-voice-input-146 | archive | - | feature UI detail |
| 001-voice-input-147 | dropped | - | per-prompt languages removed (spec 014) |
| 001-voice-input-148 | dropped | - | per-prompt languages removed (spec 014) |
| 001-voice-input-149 | archive | - | feature detail (RecordingViewModel) |
| 001-voice-input-150 | archive | - | feature detail; code now 3 dependencies (project.yml) |
| 001-voice-input-151 | archive | - | feature detail of permission flow |
| 001-voice-input-152 | archive | - | feature detail (PermissionsStep.swift) |
| 001-voice-input-153 | dropped | - | App Sandbox removed; network.client entitlement gone |
| 001-voice-input-154 | archive | - | feature detail (activation policy in VerborraApp.swift) |
| 001-voice-input-155 | archive | - | feature detail (OverlayPanel canBecomeKey) |
| 001-voice-input-156 | archive | - | feature detail (VerborraApp.swift) |
| 001-voice-input-157 | archive | - | feature design decision |
| 001-voice-input-158 | archive | - | feature design decision |
| 001-voice-input-159 | archive | - | feature design decision |
| 001-voice-input-160 | archive | - | feature design decision (PromptsStore) |
| 001-voice-input-161 | archive | - | feature design decision |
| 001-voice-input-162 | archive | - | feature design decision |
| 001-voice-input-163 | archive | - | feature design decision; code now also asks in onboarding |
| 001-voice-input-164 | archive | - | feature design decision |
| 001-voice-input-165 | rule platform/storage: Keychain item attributes | whole (kSecAttrAccessibleAfterFirstUnlock) | - |
| 001-voice-input-166 | rule platform/storage: no kSecUseDataProtectionKeychain | whole | - |
| 001-voice-input-167 | archive | - | feature design decision |
| 001-voice-input-168 | archive | - | feature design decision |
| 001-voice-input-169 | archive | - | feature design decision |
| 001-voice-input-170 | rule security/privacy: no dictation history stored | whole | - |
| 001-voice-input-171 | archive | - | feature design decision |
| 001-voice-input-172 | archive | - | feature design decision |
| 001-voice-input-173 | archive | - | feature design decision |
| 001-voice-input-174 | archive | - | feature detail; code now adds 60 min (MaxRecordingDuration.swift) |
| 001-voice-input-175 | limits: max-recording-file | whole (25 MB) | - |
| 001-voice-input-176 | archive | - | feature UI detail |
| 001-voice-input-177 | archive | - | feature detail (30 s warning) |
| 001-voice-input-178 | archive | - | feature design decision |
| 001-voice-input-179 | archive | - | feature design decision |
| 001-voice-input-180 | rule platform/stack: SwiftUI and native components only | whole (same as constitution) | - |
| 001-voice-input-181 | archive | - | feature detail; selectors now in LLMSettingsTab.swift |
| 001-voice-input-182 | archive | - | feature design decision (PasteService, TargetAppTracker) |
| 001-voice-input-183 | rule platform/storage: API key in Keychain | whole (same as constitution) | - |
| 001-voice-input-184 | rule platform/storage: settings in UserDefaults or AppStorage | JSON prompts part goes to NEW app data as JSON rule | - |
| 001-voice-input-185 | archive | - | feature default (GlobalHotkeyService) |
| 001-voice-input-186 | archive | - | feature default (LocalizationManager) |
| 001-voice-input-187 | archive | - | feature detail; code now default twentyMinutes (MaxRecordingDuration.swift) |
| 001-voice-input-188 | archive | - | feature design decision (MarkdownStripper) |
| 001-voice-input-189 | rule security/privacy: no dictation history stored | whole | - |
| 001-voice-input-190 | archive | - | feature default |
| 001-voice-input-191 | archive | - | feature default |
| 001-voice-input-192 | archive | - | feature UI decision |
| 001-voice-input-193 | archive | - | verification finding V001 |
| 001-voice-input-194 | archive | - | verification finding V002 |
| 001-voice-input-195 | archive | - | verification finding V003 |
| 001-voice-input-196 | archive | - | verification finding V004; recorder now ShortcutRecorderField.swift |
| 001-voice-input-197 | archive | - | verification finding V005; behavior gone with per-prompt languages |
| 001-voice-input-198 | archive | - | verification finding V006 |
| 001-voice-input-199 | archive | - | verification finding V007 |
| 001-voice-input-200 | archive | - | verification finding V008 |
| 001-voice-input-201 | archive | - | verification finding V009 |
| 001-voice-input-202 | archive | - | verification finding V010 |
| 001-voice-input-203 | archive | - | verification finding V011 |
| 001-voice-input-204 | archive | - | verification finding V012 |
| 001-voice-input-205 | archive | - | verification finding V013 |
| 001-voice-input-206 | archive | - | verification finding V014 |
| 001-voice-input-207 | archive | - | verification finding V015 |
| 001-voice-input-208 | archive | - | verification finding V016 |
| 001-voice-input-209 | archive | - | verification finding V017 |
| 001-voice-input-210 | rule integrations/openai: request timeouts | whole (60 s, TranscriptionService.swift); number in limits.md › transcription-timeout | - |
| 001-voice-input-211 | rule integrations/openai: retry only on 429 and 5xx | whole (code: 429, 500...599) | - |
| 001-voice-input-212 | archive | - | verification finding V018 |
| 001-voice-input-213 | limits: chat-timeout | whole (30 s FormattingService; streaming service uses 60 s) | - |
| 001-voice-input-214 | archive | - | verification finding V019 |
| 001-voice-input-215 | archive | - | verification finding V020 |
| 001-voice-input-216 | archive | - | verification finding V021 |
| 001-voice-input-217 | archive | - | verification finding V022 |
| 001-voice-input-218 | archive | - | verification finding V023 |
| 001-voice-input-219 | archive | - | verification finding V024 |
| 002-app-settings-onboarding-001 | rule platform/stack: Swift 5.9 or higher | whole (same as constitution) | - |
| 002-app-settings-onboarding-002 | archive | - | superseded; code now deploymentTarget 15.0 (project.yml), rule minimum macOS 15 |
| 002-app-settings-onboarding-003 | rule platform/stack: approved dependencies | whole (KeyboardShortcuts >= 2.0.0) | - |
| 002-app-settings-onboarding-004 | rule platform/stack: approved dependencies | whole (swift-markdown >= 0.4.0) | - |
| 002-app-settings-onboarding-005 | rule platform/stack: stack choices | whole (same as constitution) | - |
| 002-app-settings-onboarding-006 | rule platform/storage: settings in UserDefaults or AppStorage | whole (same as constitution) | - |
| 002-app-settings-onboarding-007 | rule platform/storage: API key in Keychain | whole (same as constitution) | - |
| 002-app-settings-onboarding-008 | rule platform/storage: app data as JSON files in Application Support with atomic writes | whole | - |
| 002-app-settings-onboarding-009 | rule quality/code: tests use XCTest or Swift Testing | whole | - |
| 002-app-settings-onboarding-010 | rule product/principles: menu bar app without Dock icon | whole (same as constitution) | - |
| 002-app-settings-onboarding-011 | rule product/principles: hotkey to recording latency | whole (same as constitution) | - |
| 002-app-settings-onboarding-012 | archive | - | plan performance goal; no code check |
| 002-app-settings-onboarding-013 | rule security/app-hardening: no App Sandbox, compensating controls | whole (same as constitution) | - |
| 002-app-settings-onboarding-014 | rule product/principles: menu bar app without Dock icon | whole (same as constitution) | - |
| 002-app-settings-onboarding-015 | archive | - | history; now 139 .swift files |
| 002-app-settings-onboarding-016 | archive | - | history |
| 002-app-settings-onboarding-017 | archive | - | plan scale note |
| 002-app-settings-onboarding-018 | rule security/app-hardening: no App Sandbox, compensating controls | whole (same as constitution; deviation now in the rule) | - |
| 002-app-settings-onboarding-019 | archive | - | feature note; no distribution setup in repo |
| 002-app-settings-onboarding-020 | archive | - | rejected option |
| 002-app-settings-onboarding-021 | archive | - | feature structure decision |
| 002-app-settings-onboarding-022 | archive | - | feature detail; code now 8 tabs (SettingsView.swift) |
| 002-app-settings-onboarding-023 | archive | - | feature UI decision |
| 002-app-settings-onboarding-024 | archive | - | feature UI decision |
| 002-app-settings-onboarding-025 | archive | - | feature UI decision |
| 002-app-settings-onboarding-026 | archive | - | feature UI decision |
| 002-app-settings-onboarding-027 | dropped | - | recording hotkey removed in spec 015 (VerborraApp.swift deletes its keys) |
| 002-app-settings-onboarding-028 | archive | - | feature decision (ShortcutValidator) |
| 002-app-settings-onboarding-029 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-030 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-031 | archive | - | feature detail; local monitor now serves overlay keys (OverlayPanel.swift) |
| 002-app-settings-onboarding-032 | archive | - | feature detail; code now 0.02 from bottom (OverlayPanel.swift:58) |
| 002-app-settings-onboarding-033 | archive | - | feature detail; code now dynamic height (OverlayPanel.swift updateHeight) |
| 002-app-settings-onboarding-034 | archive | - | feature UI detail (OverlayPanel styleMask) |
| 002-app-settings-onboarding-035 | archive | - | feature design decision |
| 002-app-settings-onboarding-036 | archive | - | feature design decision |
| 002-app-settings-onboarding-037 | archive | - | feature detail; code now isMovableByWindowBackground true (OverlayPanel.swift:27) |
| 002-app-settings-onboarding-038 | archive | - | feature detail; code now dynamic height (OverlayPanel.swift) |
| 002-app-settings-onboarding-039 | archive | - | feature detail; code now 240 (SettingsView.swift:59) |
| 002-app-settings-onboarding-040 | archive | - | feature UI decision |
| 002-app-settings-onboarding-041 | archive | - | feature UI decision |
| 002-app-settings-onboarding-042 | archive | - | feature UI decision |
| 002-app-settings-onboarding-043 | archive | - | platform note |
| 002-app-settings-onboarding-044 | archive | - | platform note |
| 002-app-settings-onboarding-045 | archive | - | feature verification note |
| 002-app-settings-onboarding-046 | archive | - | feature requirement (onboarding gate) |
| 002-app-settings-onboarding-047 | archive | - | feature implementation note |
| 002-app-settings-onboarding-048 | archive | - | feature edge case |
| 002-app-settings-onboarding-D1 | archive | - | feature design decision (OnboardingWindow) |
| 002-app-settings-onboarding-049 | archive | - | feature size detail |
| 002-app-settings-onboarding-050 | archive | - | feature implementation detail |
| 002-app-settings-onboarding-051 | archive | - | rejected option |
| 002-app-settings-onboarding-D2 | archive | - | feature design decision |
| 002-app-settings-onboarding-052 | archive | - | history |
| 002-app-settings-onboarding-D3 | archive | - | feature design decision |
| 002-app-settings-onboarding-053 | archive | - | feature UI detail |
| 002-app-settings-onboarding-054 | archive | - | feature UI detail |
| 002-app-settings-onboarding-055 | archive | - | feature UI detail |
| 002-app-settings-onboarding-056 | archive | - | feature UI detail |
| 002-app-settings-onboarding-D4 | dropped | - | recording hotkey removed in spec 015; KeyCaptureView absent |
| 002-app-settings-onboarding-057 | archive | - | library note |
| 002-app-settings-onboarding-058 | archive | - | platform constraint enforced in ShortcutValidator (feature detail) |
| 002-app-settings-onboarding-059 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-060 | dropped | - | KeyCaptureView absent; recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-061 | dropped | - | recording keys removed in spec 015 (VerborraApp.swift:91-92) |
| 002-app-settings-onboarding-062 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-063 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-064 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-065 | archive | - | rejected option |
| 002-app-settings-onboarding-066 | archive | - | rejected option; local monitor now used for overlay keys |
| 002-app-settings-onboarding-D5 | archive | - | feature UI decision (SettingsView) |
| 002-app-settings-onboarding-067 | archive | - | platform note |
| 002-app-settings-onboarding-068 | archive | - | superseded; code now targets macOS 15.0 (project.yml) |
| 002-app-settings-onboarding-069 | archive | - | history |
| 002-app-settings-onboarding-070 | archive | - | platform note |
| 002-app-settings-onboarding-071 | archive | - | feature option not used |
| 002-app-settings-onboarding-072 | archive | - | rejected option |
| 002-app-settings-onboarding-073 | archive | - | rejected option |
| 002-app-settings-onboarding-D6 | archive | - | feature detail; model catalog since replaced (LLMModel.swift) |
| 002-app-settings-onboarding-074 | dropped | - | replaced by spec 015 model catalog |
| 002-app-settings-onboarding-075 | dropped | - | replaced by spec 015 model catalog |
| 002-app-settings-onboarding-076 | dropped | - | replaced by spec 015 model catalog; only legacyDefaultRawValue |
| 002-app-settings-onboarding-077 | archive | - | feature detail (LLMModel.swift:7) |
| 002-app-settings-onboarding-078 | dropped | - | model never existed at OpenAI (CHANGELOG.md:79) |
| 002-app-settings-onboarding-079 | archive | - | feature design note |
| 002-app-settings-onboarding-D7 | archive | - | feature design decision (OverlayPanel) |
| 002-app-settings-onboarding-080 | archive | - | feature implementation detail |
| 002-app-settings-onboarding-081 | archive | - | feature implementation detail |
| 002-app-settings-onboarding-082 | archive | - | feature detail; code now 0.02 (OverlayPanel.swift:58) |
| 002-app-settings-onboarding-083 | archive | - | feature detail; code now dynamic height (updateHeight) |
| 002-app-settings-onboarding-084 | archive | - | feature implementation step (done) |
| 002-app-settings-onboarding-085 | dropped | - | ResultView replaced by ChatView |
| 002-app-settings-onboarding-086 | archive | - | feature design decision |
| 002-app-settings-onboarding-087 | archive | - | feature detail; code uses .borderless |
| 002-app-settings-onboarding-088 | archive | - | rejected option |
| 002-app-settings-onboarding-089 | archive | - | rejected option |
| 002-app-settings-onboarding-D8 | archive | - | feature detail; conflicts now in ShortcutValidator.swift |
| 002-app-settings-onboarding-090 | archive | - | feature design decision |
| 002-app-settings-onboarding-091 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-092 | archive | - | feature detail (ShortcutValidator) |
| 002-app-settings-onboarding-093 | archive | - | feature detail (ShortcutValidator) |
| 002-app-settings-onboarding-D9 | archive | - | feature detail; code now 8 tabs |
| 002-app-settings-onboarding-094 | archive | - | feature UI decision |
| 002-app-settings-onboarding-095 | archive | - | feature UI decision |
| 002-app-settings-onboarding-096 | archive | - | feature UI decision |
| 002-app-settings-onboarding-097 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-098 | archive | - | feature UI decision |
| 002-app-settings-onboarding-D10 | archive | - | feature UI decision |
| 002-app-settings-onboarding-099 | archive | - | feature implementation note |
| 002-app-settings-onboarding-D11 | dropped | - | recording hotkey recorder absent; removed in spec 015 |
| 002-app-settings-onboarding-100 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-101 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-102 | archive | - | feature detail (GlobalShortcut.swift UCKeyTranslate) |
| 002-app-settings-onboarding-103 | archive | - | feature detail; code now rejects any key without modifier (ShortcutValidator.swift) |
| 002-app-settings-onboarding-D12 | archive | - | feature note |
| 002-app-settings-onboarding-D13 | archive | - | feature design decision |
| 002-app-settings-onboarding-104 | archive | - | feature design rationale |
| 002-app-settings-onboarding-105 | archive | - | history |
| 002-app-settings-onboarding-106 | archive | - | history; models since replaced |
| 002-app-settings-onboarding-107 | archive | - | history; whisper-1 no longer in STTModel |
| 002-app-settings-onboarding-108 | rule platform/storage: app data as JSON files in Application Support with atomic writes | Keychain and UserDefaults parts are existing platform/storage rules | - |
| 002-app-settings-onboarding-109 | archive | - | history |
| 002-app-settings-onboarding-110 | archive | - | feature note; app depends on the OpenAI API |
| 002-app-settings-onboarding-111 | archive | - | feature UI decision (CompletionStep) |
| 002-app-settings-onboarding-112 | archive | - | history of spec numbering |
| 002-app-settings-onboarding-113 | archive | - | feature requirement (onboarding window) |
| 002-app-settings-onboarding-114 | archive | - | feature requirement (onboarding window) |
| 002-app-settings-onboarding-115 | archive | - | feature requirement (onboarding navigation) |
| 002-app-settings-onboarding-116 | rule security/app-hardening: no permission requests at startup | whole | - |
| 002-app-settings-onboarding-117 | rule security/app-hardening: no permission requests at startup | whole (only on explicit user action) | - |
| 002-app-settings-onboarding-118 | archive | - | feature requirement (onboarding gate) |
| 002-app-settings-onboarding-119 | archive | - | feature requirement; code reshows onboarding if microphone not granted (VerborraApp.swift:156) |
| 002-app-settings-onboarding-120 | archive | - | feature UI decision (AdvancedSettingsTab) |
| 002-app-settings-onboarding-121 | archive | - | feature requirement (OnboardingViewModel) |
| 002-app-settings-onboarding-122 | archive | - | feature requirement |
| 002-app-settings-onboarding-123 | archive | - | feature UI requirement |
| 002-app-settings-onboarding-124 | archive | - | history; superseded by 6- then 8-tab layout |
| 002-app-settings-onboarding-125 | archive | - | feature UI decision |
| 002-app-settings-onboarding-126 | archive | - | feature UI requirement |
| 002-app-settings-onboarding-127 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-128 | archive | - | feature design decision |
| 002-app-settings-onboarding-129 | archive | - | feature UI requirement |
| 002-app-settings-onboarding-130 | archive | - | feature UI requirement |
| 002-app-settings-onboarding-131 | archive | - | feature requirement (Cmd+Q/W reserved in ShortcutValidator) |
| 002-app-settings-onboarding-132 | archive | - | feature UI requirement |
| 002-app-settings-onboarding-133 | archive | - | feature UI decision; recording hotkey part removed |
| 002-app-settings-onboarding-134 | archive | - | feature UI decision |
| 002-app-settings-onboarding-135 | archive | - | feature detail; code now 8 tabs |
| 002-app-settings-onboarding-136 | archive | - | feature detail; code now 0.02 from bottom (OverlayPanel.swift:58) |
| 002-app-settings-onboarding-137 | archive | - | feature detail; not user-resizable, height adapts to content (OverlayPanel.swift) |
| 002-app-settings-onboarding-138 | archive | - | feature UI decision |
| 002-app-settings-onboarding-139 | archive | - | history; gpt-5.3 never existed (CHANGELOG.md:79) |
| 002-app-settings-onboarding-140 | dropped | - | Spec Kit process (research.md step) |
| 002-app-settings-onboarding-141 | archive | - | feature design decision |
| 002-app-settings-onboarding-142 | archive | - | feature requirement (OnboardingViewModel) |
| 002-app-settings-onboarding-143 | dropped | - | recording hotkey removed in spec 015 |
| 002-app-settings-onboarding-144 | archive | - | feature migration requirement |
| 002-app-settings-onboarding-145 | archive | - | feature detail; visibleFrame kept, factor now 0.02 (OverlayPanel.swift:51) |
| 002-app-settings-onboarding-146 | archive | - | verification finding |
| 002-app-settings-onboarding-147 | archive | - | verification finding |
| 002-app-settings-onboarding-148 | archive | - | verification finding |
| 002-app-settings-onboarding-149 | archive | - | verification finding |
| 002-app-settings-onboarding-150 | archive | - | verification finding |
| 002-app-settings-onboarding-151 | archive | - | verification finding (OverlayPanel.swift:61-62) |
| 002-app-settings-onboarding-152 | archive | - | feature detail; code now initialSize 800x200 |
| 002-app-settings-onboarding-153 | archive | - | history |
| 003-multilanguage-support-001 | archive | - | feature scope; instant switching kept as rule (see 133) |
| 003-multilanguage-support-002 | archive | - | feature scope; English name now "Speech To Text" (PromptsStore.swift) |
| 003-multilanguage-support-003 | archive | - | feature scope |
| 003-multilanguage-support-004 | rule platform/stack: Swift 5.9 or higher | whole | - |
| 003-multilanguage-support-005 | archive | - | dependency snapshot of the time; project.yml is the source |
| 003-multilanguage-support-006 | archive | - | storage snapshot of the time |
| 003-multilanguage-support-007 | archive | - | test framework snapshot |
| 003-multilanguage-support-008 | rule platform/stack: minimum macOS 15 | whole (spec text "macOS 24+" is a slip; project.yml sets 15.0) | - |
| 003-multilanguage-support-009 | rule product/principles: menu bar app without Dock icon | part: only menu bar app; Dock icon not stated | - |
| 003-multilanguage-support-010 | limits: ui-language-switch | whole; used by rule NEW ui/localization: interface language switches instantly without restart | - |
| 003-multilanguage-support-011 | archive | - | scale at the time |
| 003-multilanguage-support-012 | archive | - | scale at the time |
| 003-multilanguage-support-013 | archive | - | scale at the time |
| 003-multilanguage-support-014 | archive | - | scale at the time |
| 003-multilanguage-support-015 | rule ui/localization: UI strings live in String Catalogs | whole; SwiftUI + NSPanel part is platform/stack | - |
| 003-multilanguage-support-016 | rule platform/stack: minimal dependencies | part: "no new dependencies" is this feature's claim; Swift/SPM same as Swift only, Swift Package Manager | - |
| 003-multilanguage-support-017 | archive | - | feature UI decision |
| 003-multilanguage-support-018 | archive | - | Constitution Check note of the feature |
| 003-multilanguage-support-019 | rule quality/code: unit tests for business logic | whole | - |
| 003-multilanguage-support-020 | archive | - | feature design detail |
| 003-multilanguage-support-021 | archive | - | feature design detail (registry file, 10 languages) |
| 003-multilanguage-support-022 | archive | - | feature note |
| 003-multilanguage-support-023 | archive | - | feature change list |
| 003-multilanguage-support-024 | archive | - | feature structure decision |
| 003-multilanguage-support-025 | rule ui/localization: UI strings live in String Catalogs | whole | - |
| 003-multilanguage-support-026 | archive | - | feature design detail |
| 003-multilanguage-support-027 | archive | - | feature design detail |
| 003-multilanguage-support-028 | archive | - | feature design detail |
| 003-multilanguage-support-029 | archive | - | feature design detail |
| 003-multilanguage-support-030 | rule prompts/system-prompts: system prompts cannot be edited or deleted | whole | - |
| 003-multilanguage-support-031 | rule prompts/system-prompts: system prompt texts are hardcoded in Swift, not in String Catalogs | whole | - |
| 003-multilanguage-support-032 | archive | - | feature UI decision |
| 003-multilanguage-support-033 | archive | - | feature design detail |
| 003-multilanguage-support-034 | archive | - | one-time migration step |
| 003-multilanguage-support-035 | archive | - | one-time migration step |
| 003-multilanguage-support-036 | rule platform/storage: versioned forward-only data migrations | whole (promptsDataVersion key) | - |
| 003-multilanguage-support-037 | archive | - | feature design detail |
| 003-multilanguage-support-038 | archive | - | feature design detail |
| 003-multilanguage-support-039 | archive | - | feature design detail |
| 003-multilanguage-support-040 | archive | - | feature design detail |
| 003-multilanguage-support-041 | archive | - | bug history |
| 003-multilanguage-support-042 | archive | - | feature size; still 980 (SettingsView.swift) |
| 003-multilanguage-support-043 | archive | - | feature layout fix |
| 003-multilanguage-support-044 | archive | - | feature layout fix |
| 003-multilanguage-support-045 | archive | - | feature layout fix |
| 003-multilanguage-support-046 | archive | - | bug history |
| 003-multilanguage-support-047 | dropped | - | engine.reset no longer used; engine is recreated (AudioEngineHost.swift) |
| 003-multilanguage-support-048 | archive | - | bug history |
| 003-multilanguage-support-049 | archive | - | audio bugfix design detail |
| 003-multilanguage-support-050 | archive | - | audio bugfix design detail |
| 003-multilanguage-support-051 | archive | - | audio bugfix design detail |
| 003-multilanguage-support-052 | archive | - | audio bugfix detail of one feature |
| 003-multilanguage-support-053 | dropped | - | installRecordingTap no longer in code |
| 003-multilanguage-support-054 | archive | - | audio bugfix error mapping detail |
| 003-multilanguage-support-055 | archive | - | entitlement history of the bugfix |
| 003-multilanguage-support-056 | archive | - | feature change list |
| 003-multilanguage-support-057 | rule prompts/system-prompts: system prompt texts are hardcoded in Swift, not in String Catalogs | whole | - |
| 003-multilanguage-support-058 | rule platform/storage: versioned forward-only data migrations | part: custom Codable and test update are feature detail | - |
| 003-multilanguage-support-D1 | rule ui/localization: interface language switches instantly without restart | whole (via custom LocalizationManager over String Catalogs) | - |
| 003-multilanguage-support-059 | archive | - | rationale of D1 |
| 003-multilanguage-support-060 | archive | - | LocalizationManager implementation detail |
| 003-multilanguage-support-061 | archive | - | LocalizationManager implementation detail |
| 003-multilanguage-support-062 | rule ui/localization: UI strings live in String Catalogs | whole | - |
| 003-multilanguage-support-063 | rule ui/localization: look up UI strings via l10n.string | whole | - |
| 003-multilanguage-support-064 | rule ui/localization: English fallback for missing translations | whole | - |
| 003-multilanguage-support-065 | archive | - | rejected option of D1 |
| 003-multilanguage-support-066 | archive | - | rejected option of D1 |
| 003-multilanguage-support-067 | archive | - | rejected option of D1 (SwiftGen) |
| 003-multilanguage-support-D2 | rule prompts/system-prompts: system prompt texts are hardcoded in Swift, not in String Catalogs | whole (dictionary type is detail) | - |
| 003-multilanguage-support-068 | archive | - | rationale of D2 |
| 003-multilanguage-support-069 | archive | - | rationale of D2 |
| 003-multilanguage-support-070 | archive | - | rationale of D2 |
| 003-multilanguage-support-071 | archive | - | rationale of D2 |
| 003-multilanguage-support-072 | archive | - | rejected option of D2 |
| 003-multilanguage-support-073 | archive | - | rejected option of D2 |
| 003-multilanguage-support-074 | archive | - | rejected option of D2 |
| 003-multilanguage-support-D3 | rule prompts/system-prompts: system prompts are registered in SystemPromptRegistry | whole | - |
| 003-multilanguage-support-075 | archive | - | rationale of D3 |
| 003-multilanguage-support-076 | archive | - | SystemPromptDefinition API detail |
| 003-multilanguage-support-077 | archive | - | registry API detail |
| 003-multilanguage-support-078 | archive | - | rejected option of D3 |
| 003-multilanguage-support-079 | archive | - | rejected option of D3 |
| 003-multilanguage-support-080 | archive | - | rejected option of D3 |
| 003-multilanguage-support-D4 | rule platform/storage: versioned forward-only data migrations | whole (run in PromptsStore.init) | - |
| 003-multilanguage-support-081 | archive | - | rationale of D4 |
| 003-multilanguage-support-082 | rule platform/storage: versioned forward-only data migrations | part: v2 threshold is this migration's detail | - |
| 003-multilanguage-support-083 | rule platform/storage: versioned forward-only data migrations | part: v2 threshold is this migration's detail | - |
| 003-multilanguage-support-084 | archive | - | one-time migration step |
| 003-multilanguage-support-085 | archive | - | one-time migration step |
| 003-multilanguage-support-086 | archive | - | one-time migration step |
| 003-multilanguage-support-087 | archive | - | one-time migration behavior |
| 003-multilanguage-support-088 | archive | - | one-time migration behavior |
| 003-multilanguage-support-089 | archive | - | feature detail; code now migrates up to v4 (PromptsStore.swift) |
| 003-multilanguage-support-090 | archive | - | Codable migration detail |
| 003-multilanguage-support-091 | archive | - | Codable migration detail |
| 003-multilanguage-support-092 | archive | - | rejected option of D4 |
| 003-multilanguage-support-093 | archive | - | rejected option of D4 |
| 003-multilanguage-support-D5 | archive | - | feature design (global language keys in AppSettings) |
| 003-multilanguage-support-094 | archive | - | rationale of D5 |
| 003-multilanguage-support-095 | archive | - | rationale of D5; restates settings in UserDefaults or AppStorage |
| 003-multilanguage-support-096 | archive | - | feature default; still .ru (AppSettings.swift) |
| 003-multilanguage-support-097 | archive | - | feature UI placement |
| 003-multilanguage-support-098 | archive | - | feature design detail |
| 003-multilanguage-support-099 | archive | - | feature behavior of the recording window |
| 003-multilanguage-support-100 | archive | - | rejected option of D5 |
| 003-multilanguage-support-101 | archive | - | rejected option of D5 |
| 003-multilanguage-support-D6 | archive | - | feature UI decision (lock icon) |
| 003-multilanguage-support-102 | archive | - | feature UI detail |
| 003-multilanguage-support-103 | archive | - | feature UI detail; code uses isReadOnly (SettingsView.swift) |
| 003-multilanguage-support-104 | archive | - | feature UI detail |
| 003-multilanguage-support-105 | archive | - | feature UI detail |
| 003-multilanguage-support-106 | archive | - | rejected option of D6 |
| 003-multilanguage-support-107 | archive | - | rejected option of D6 |
| 003-multilanguage-support-D7 | rule ui/localization: every user-facing string is localized | whole | - |
| 003-multilanguage-support-108 | dropped | - | RecordingError.swift removed |
| 003-multilanguage-support-109 | archive | - | history of D7 |
| 003-multilanguage-support-110 | archive | - | history of D7 |
| 003-multilanguage-support-111 | archive | - | history of D7 |
| 003-multilanguage-support-112 | archive | - | rationale of D7 |
| 003-multilanguage-support-113 | archive | - | rejected option of D7 |
| 003-multilanguage-support-D8 | rule platform/stack: minimal dependencies | part: "no new dependencies" is this feature's claim | - |
| 003-multilanguage-support-114 | archive | - | rationale of D8 |
| 003-multilanguage-support-115 | archive | - | rationale of D8 |
| 003-multilanguage-support-116 | archive | - | rationale of D8 |
| 003-multilanguage-support-117 | archive | - | rationale of D8; restates minimal dependencies |
| 003-multilanguage-support-118 | archive | - | string inventory at the time |
| 003-multilanguage-support-119 | archive | - | string inventory at the time |
| 003-multilanguage-support-120 | archive | - | string inventory at the time |
| 003-multilanguage-support-121 | archive | - | string inventory at the time |
| 003-multilanguage-support-122 | archive | - | string inventory at the time |
| 003-multilanguage-support-123 | archive | - | string inventory at the time |
| 003-multilanguage-support-124 | archive | - | string inventory at the time |
| 003-multilanguage-support-125 | archive | - | string inventory at the time |
| 003-multilanguage-support-126 | archive | - | string inventory at the time |
| 003-multilanguage-support-127 | archive | - | string inventory at the time |
| 003-multilanguage-support-128 | archive | - | string inventory at the time |
| 003-multilanguage-support-129 | archive | - | string inventory at the time |
| 003-multilanguage-support-130 | archive | - | string inventory at the time |
| 003-multilanguage-support-131 | archive | - | string inventory at the time |
| 003-multilanguage-support-132 | archive | - | feature UI placement |
| 003-multilanguage-support-133 | rule ui/localization: interface language switches instantly without restart | whole | - |
| 003-multilanguage-support-134 | rule ui/localization: interface languages are English and Russian | whole | - |
| 003-multilanguage-support-135 | archive | - | feature detail; code now "Fix spelling errors and add punctuation..." (SystemPromptDefinition.swift) |
| 003-multilanguage-support-136 | archive | - | feature detail; English name now "Speech To Text", id simple-voice-to-text kept |
| 003-multilanguage-support-137 | rule prompts/system-prompts: system prompts cannot be edited or deleted | whole | - |
| 003-multilanguage-support-138 | archive | - | feature note on future prompts |
| 003-multilanguage-support-139 | archive | - | feature UI requirement |
| 003-multilanguage-support-140 | archive | - | feature verification step |
| 003-multilanguage-support-141 | archive | - | feature design (global languages) |
| 003-multilanguage-support-142 | archive | - | feature design detail |
| 003-multilanguage-support-143 | archive | - | one-time migration behavior |
| 003-multilanguage-support-144 | archive | - | LocalizationManager behavior detail of the feature |
| 003-multilanguage-support-145 | archive | - | LocalizationManager behavior detail of the feature |
| 003-multilanguage-support-146 | rule ui/localization: English fallback for missing translations | whole | - |
| 003-multilanguage-support-147 | rule prompts/system-prompts: user prompts are never translated or rewritten | whole | - |
| 003-multilanguage-support-148 | archive | - | one-time migration behavior |
| 003-multilanguage-support-149 | archive | - | feature edge case of the prompts list |
| 003-multilanguage-support-150 | rule prompts/system-prompts: system prompts are translated into every interface language | whole | - |
| 003-multilanguage-support-151 | archive | - | bug history |
| 003-multilanguage-support-152 | archive | - | audio bugfix design detail |
| 003-multilanguage-support-153 | archive | - | bug history |
| 003-multilanguage-support-154 | archive | - | bug history |
| 003-multilanguage-support-155 | archive | - | feature entity description |
| 003-multilanguage-support-156 | archive | - | feature data-model note |
| 003-multilanguage-support-157 | archive | - | feature data-model decision |
| 003-multilanguage-support-158 | archive | - | feature entity description |
| 003-multilanguage-support-159 | rule ui/localization: interface languages are English and Russian | whole | - |
| 003-multilanguage-support-160 | rule ui/localization: UI strings live in String Catalogs | whole (Localizable.strings alternative not used) | - |
| 003-multilanguage-support-161 | rule ui/texts: Russian texts read as written by a native speaker | whole | - |
| 003-multilanguage-support-162 | rule ui/texts: technical terms are not translated | whole | - |
| 003-multilanguage-support-163 | archive | - | menu bar menu items of the feature |
| 003-multilanguage-support-164 | archive | - | feature scope note |
| 003-multilanguage-support-165 | rule prompts/system-prompts: system prompt texts are hardcoded in Swift, not in String Catalogs | whole | - |
| 003-multilanguage-support-166 | archive | - | history of the Standard prompt |
| 003-multilanguage-support-167 | rule prompts/system-prompts: system prompts are registered in SystemPromptRegistry | whole | - |
| 003-multilanguage-support-168 | archive | - | one-time migration |
| 003-multilanguage-support-169 | archive | - | feature default; still .ru (AppSettings.swift) |
| 003-multilanguage-support-170 | rule ui/texts: informational style without word abbreviations | whole | - |
| 003-multilanguage-support-171 | archive | - | code does not follow: LLM and API used without spelled-out first mention (Localizable.xcstrings) |
| 003-multilanguage-support-172 | rule ui/texts: Russian texts use Russian words, not jargon or Anglicisms | whole (code still has "промпт" in 4 keys) | - |
| 003-multilanguage-support-173 | rule ui/texts: error texts state only the problem | whole (4 error strings still add instructions) | - |
| 003-multilanguage-support-174 | archive | - | feature detail; code now 0.02 offset (OverlayPanel.swift) |
| 004-permissions-rework-001 | archive | - | feature design; code names .authorized as .granted (PermissionChecking.swift) |
| 004-permissions-rework-002 | archive | - | feature behavior for denied microphone |
| 004-permissions-rework-003 | archive | - | feature design of polling |
| 004-permissions-rework-004 | rule security/app-hardening: one PermissionManager for all permission checks and requests | whole (shared PermissionStatusView is detail) | - |
| 004-permissions-rework-005 | rule platform/stack: Swift 5.9 or higher | whole | - |
| 004-permissions-rework-006 | archive | - | dependency snapshot of the feature |
| 004-permissions-rework-007 | rule platform/storage: settings in UserDefaults or AppStorage | part: Keychain part is API key in Keychain | - |
| 004-permissions-rework-008 | archive | - | test framework snapshot |
| 004-permissions-rework-009 | rule platform/stack: minimum macOS 15 | whole | - |
| 004-permissions-rework-010 | rule product/principles: menu bar app without Dock icon | part: only menu bar app; Dock icon not stated | - |
| 004-permissions-rework-011 | archive | - | feature polling interval; still 1.0 s (PermissionManager.swift) |
| 004-permissions-rework-012 | archive | - | feature performance goal, not measured |
| 004-permissions-rework-013 | archive | - | macOS TCC cache behavior note |
| 004-permissions-rework-014 | archive | - | project scale note |
| 004-permissions-rework-015 | dropped | - | Spec Kit process (Constitution Check gate) |
| 004-permissions-rework-016 | archive | - | Constitution Check note with feature UI choices |
| 004-permissions-rework-017 | rule platform/architecture: MVVM with Observation | part: Swift 5.9+ is Swift 5.9 or higher | - |
| 004-permissions-rework-018 | rule platform/stack: minimal dependencies | part: "no new dependencies" is this feature's claim | - |
| 004-permissions-rework-019 | archive | - | feature structure note |
| 004-permissions-rework-020 | rule security/app-hardening: minimal entitlements | part: "no new entitlements" is this feature's claim | - |
| 004-permissions-rework-021 | rule quality/code: code is testable and maintainable | part: PermissionChecking protocol for mocks is the feature's detail | - |
| 004-permissions-rework-022 | rule quality/code: unit tests for business logic | part: names the permission state machine tests | - |
| 004-permissions-rework-023 | archive | - | feature file layout |
| 004-permissions-rework-024 | archive | - | feature file layout |
| 004-permissions-rework-025 | archive | - | feature file layout |
| 004-permissions-rework-026 | archive | - | feature file layout |
| 004-permissions-rework-027 | archive | - | feature file layout |
| 004-permissions-rework-028 | archive | - | feature file layout |
| 004-permissions-rework-029 | archive | - | feature file layout |
| 004-permissions-rework-030 | archive | - | feature file layout |
| 004-permissions-rework-031 | rule ui/localization: UI strings live in String Catalogs | whole | - |
| 004-permissions-rework-032 | archive | - | feature structure decision |
| 004-permissions-rework-D1 | archive | - | feature API choice for microphone status |
| 004-permissions-rework-033 | archive | - | macOS API note |
| 004-permissions-rework-034 | archive | - | rejected option of D1 |
| 004-permissions-rework-035 | archive | - | rejected option of D1 |
| 004-permissions-rework-D2 | archive | - | feature API choice for Accessibility status |
| 004-permissions-rework-036 | archive | - | rejected option of D2 |
| 004-permissions-rework-037 | archive | - | rejected option of D2 |
| 004-permissions-rework-D3 | archive | - | feature request logic |
| 004-permissions-rework-038 | archive | - | feature request logic |
| 004-permissions-rework-039 | archive | - | feature detail; code opens Settings only for .restricted (PermissionManager.swift) |
| 004-permissions-rework-040 | archive | - | feature request logic |
| 004-permissions-rework-041 | archive | - | macOS permission dialog behavior note |
| 004-permissions-rework-042 | archive | - | feature constant (Settings URL) |
| 004-permissions-rework-D4 | archive | - | feature request logic |
| 004-permissions-rework-043 | archive | - | feature request logic |
| 004-permissions-rework-044 | archive | - | feature request logic |
| 004-permissions-rework-045 | archive | - | macOS Accessibility API note |
| 004-permissions-rework-046 | archive | - | feature constant (Settings URL) |
| 004-permissions-rework-047 | archive | - | feature detail; code prompts once then opens Settings (PermissionManager.swift) |
| 004-permissions-rework-D5 | archive | - | feature polling lifecycle (monitoringCount) |
| 004-permissions-rework-048 | archive | - | feature polling detail |
| 004-permissions-rework-049 | archive | - | feature polling detail |
| 004-permissions-rework-050 | archive | - | feature detail; method now pollStatuses() (PermissionManager.swift) |
| 004-permissions-rework-051 | archive | - | rejected option of D5 |
| 004-permissions-rework-052 | archive | - | rejected option of D5 |
| 004-permissions-rework-053 | archive | - | rejected option of D5 |
| 004-permissions-rework-D6 | archive | - | feature UI behavior on status change |
| 004-permissions-rework-054 | archive | - | macOS behavior note |
| 004-permissions-rework-055 | archive | - | feature layering decision of PermissionManager |
| 004-permissions-rework-D7 | rule platform/stack: minimal dependencies | part: "no new dependencies" is this feature's claim | - |
| 004-permissions-rework-056 | archive | - | feature framework list |
| 004-permissions-rework-057 | archive | - | feature framework list |
| 004-permissions-rework-058 | archive | - | feature framework list |
| 004-permissions-rework-059 | archive | - | feature framework list |
| 004-permissions-rework-060 | archive | - | feature framework list |
| 004-permissions-rework-061 | rule platform/stack: minimal dependencies | whole | - |
| 004-permissions-rework-D8 | archive | - | feature behavior: quit after denied microphone (TCC cache) |
| 004-permissions-rework-062 | archive | - | macOS TCC cache note |
| 004-permissions-rework-063 | archive | - | macOS TCC cache note |
| 004-permissions-rework-064 | archive | - | macOS TCC cache note |
| 004-permissions-rework-065 | archive | - | feature polling note |
| 004-permissions-rework-066 | archive | - | feature polling limitation |
| 004-permissions-rework-067 | archive | - | feature polling note |
| 004-permissions-rework-068 | archive | - | rejected option of D8 |
| 004-permissions-rework-069 | archive | - | rejected option of D8 |
| 004-permissions-rework-070 | archive | - | rejected option of D8 |
| 004-permissions-rework-D9 | archive | - | feature UI choice (NSAlert) |
| 004-permissions-rework-071 | archive | - | feature detail; code now "Restart Required" (Localizable.xcstrings) |
| 004-permissions-rework-072 | archive | - | feature detail; code text reworded (Localizable.xcstrings) |
| 004-permissions-rework-073 | archive | - | feature alert detail |
| 004-permissions-rework-074 | archive | - | feature detail; first button now "OK, Open Settings" (Localizable.xcstrings) |
| 004-permissions-rework-075 | archive | - | feature alert behavior |
| 004-permissions-rework-076 | archive | - | feature alert behavior |
| 004-permissions-rework-077 | archive | - | rejected option of D9 |
| 004-permissions-rework-078 | archive | - | rejected option of D9 |
| 004-permissions-rework-079 | archive | - | rejected option of D9 |
| 004-permissions-rework-D10 | archive | - | feature choice of NSApp.terminate |
| 004-permissions-rework-080 | archive | - | AppKit behavior note |
| 004-permissions-rework-081 | archive | - | AppKit behavior note |
| 004-permissions-rework-082 | archive | - | AppKit behavior note |
| 004-permissions-rework-083 | archive | - | feature step |
| 004-permissions-rework-084 | archive | - | feature delay; still 0.5 s (PermissionManager.swift) |
| 004-permissions-rework-085 | archive | - | rejected option of D10 |
| 004-permissions-rework-086 | archive | - | rejected option of D10 |
| 004-permissions-rework-087 | archive | - | rejected option of D10 |
| 004-permissions-rework-088 | rule security/app-hardening: handle revoked permissions | part: detection via AVAudioEngine error and stop with error is the spec's detail | - |
| 004-permissions-rework-089 | archive | - | feature edge case (isRequestInProgress) |
| 004-permissions-rework-090 | dropped | - | not built ("Undefined" status absent), no issue |
| 004-permissions-rework-091 | dropped | - | not built (openSystemSettings returns silently), no issue |
| 004-permissions-rework-092 | archive | - | feature edge case note |
| 004-permissions-rework-093 | archive | - | feature edge case |
| 004-permissions-rework-094 | archive | - | feature detail; code opens Settings without a dedicated message |
| 004-permissions-rework-095 | archive | - | feature entity description |
| 004-permissions-rework-096 | archive | - | feature detail; code uses .granted (PermissionChecking.swift) |
| 004-permissions-rework-097 | rule security/app-hardening: one PermissionManager for all permission checks and requests | whole | - |
| 004-permissions-rework-098 | archive | - | feature clarification (onboarding) |
| 004-permissions-rework-099 | archive | - | feature clarification (floating window) |
| 004-permissions-rework-100 | archive | - | feature clarification (floating window) |
| 004-permissions-rework-101 | archive | - | feature clarification (denied microphone) |
| 004-permissions-rework-102 | archive | - | feature history |
| 004-permissions-rework-103 | archive | - | feature history |
| 004-permissions-rework-104 | archive | - | feature clarification (polling) |
| 004-permissions-rework-105 | archive | - | feature detail; button now "OK, Open Settings" (Localizable.xcstrings) |
| 004-permissions-rework-106 | rule platform/stack: minimum macOS 15 | whole | - |
| 004-permissions-rework-107 | archive | - | macOS permission behavior note |
| 004-permissions-rework-108 | archive | - | macOS TCC limitation note |
| 004-permissions-rework-109 | archive | - | macOS Accessibility API note |
| 004-permissions-rework-110 | archive | - | feature assumption |
| 004-permissions-rework-111 | archive | - | feature assumption on .restricted |
| 005-recording-window-redesign-001 | archive | - | history of the feature |
| 005-recording-window-redesign-002 | rule platform/stack: Swift 5.9 or higher | whole (same as constitution rule); Xcode 15+ is the spec's detail | - |
| 005-recording-window-redesign-003 | rule platform/stack: approved dependencies | part: system frameworks are covered by SwiftUI and native components only | - |
| 005-recording-window-redesign-004 | rule platform/stack: approved dependencies | whole | - |
| 005-recording-window-redesign-005 | rule platform/stack: approved dependencies | whole | - |
| 005-recording-window-redesign-006 | rule platform/storage: settings in UserDefaults or AppStorage | part: Keychain = API key in Keychain; in-memory chat = NEW chat history rule | - |
| 005-recording-window-redesign-007 | agents | whole | tests use XCTest and Swift Testing side by side in VerborraTests/ |
| 005-recording-window-redesign-008 | rule platform/stack: support macOS 15, 26 and higher | whole (same as constitution rule) | - |
| 005-recording-window-redesign-009 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-010 | rule product/principles: hotkey to recording latency | whole (same as constitution rule) | - |
| 005-recording-window-redesign-011 | archive | - | number of one feature |
| 005-recording-window-redesign-012 | archive | - | feature design: LLM response streamed in the recording window |
| 005-recording-window-redesign-013 | archive | - | number of one feature |
| 005-recording-window-redesign-014 | archive | - | number of one feature |
| 005-recording-window-redesign-015 | archive | - | number of one feature |
| 005-recording-window-redesign-016 | archive | - | number of one feature |
| 005-recording-window-redesign-017 | archive | - | number of one feature |
| 005-recording-window-redesign-018 | archive | - | design decision of the recording window palette (light only) |
| 005-recording-window-redesign-019 | archive | - | number of one feature |
| 005-recording-window-redesign-020 | rule product/principles: native macOS feel | part: SF Symbols = NEW SF Symbols rule; paste = paste via system mechanisms | - |
| 005-recording-window-redesign-021 | rule platform/architecture: MVVM with Observation | part: Swift 5.9 and URLSession async/await are their own constitution rules | - |
| 005-recording-window-redesign-022 | rule platform/stack: minimal dependencies | whole (same as constitution rule) | - |
| 005-recording-window-redesign-023 | rule security/privacy: maximum protection for audio and keys | part: chat not persisted = NEW chat history rule | - |
| 005-recording-window-redesign-024 | rule quality/code: unit tests for business logic | part: the named test subjects are the feature's detail | - |
| 005-recording-window-redesign-025 | agents | whole | code is grouped by type in Verborra/Models, Services, ViewModels, Views; add new files there |
| 005-recording-window-redesign-026 | archive | - | design decision of one feature |
| 005-recording-window-redesign-027 | archive | - | feature detail; code now initial size 800x200 (OverlayPanel.swift) |
| 005-recording-window-redesign-028 | archive | - | history of the feature |
| 005-recording-window-redesign-029 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-030 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-031 | archive | - | implementation step of the feature |
| 005-recording-window-redesign-032 | archive | - | design decision of one feature |
| 005-recording-window-redesign-033 | archive | - | design decision of one feature |
| 005-recording-window-redesign-034 | archive | - | design decision of one feature |
| 005-recording-window-redesign-035 | archive | - | design decision of one feature |
| 005-recording-window-redesign-036 | archive | - | design decision of one feature |
| 005-recording-window-redesign-037 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-038 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-039 | archive | - | design decision of one feature |
| 005-recording-window-redesign-040 | archive | - | design decision of one feature |
| 005-recording-window-redesign-041 | rule security/privacy: chat history in memory only, deleted on window close | part: [ChatMessage] type is the feature's detail | - |
| 005-recording-window-redesign-042 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-043 | archive | - | number of one feature |
| 005-recording-window-redesign-044 | archive | - | number of one feature |
| 005-recording-window-redesign-045 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-046 | archive | - | feature detail; code now initial size 800x200 (OverlayPanel.swift) |
| 005-recording-window-redesign-047 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-048 | archive | - | feature detail; code now does not use onGeometryChange (OverlayPanel.swift) |
| 005-recording-window-redesign-049 | archive | - | number of one feature |
| 005-recording-window-redesign-050 | archive | - | design decision of one feature |
| 005-recording-window-redesign-051 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-052 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-053 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-054 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-055 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-056 | archive | - | feature detail; code mixes filled and non-filled icons (ControlBarView.swift, SettingsView.swift) |
| 005-recording-window-redesign-057 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-058 | archive | - | feature detail; code now has no input-language button (ControlBarView.swift) |
| 005-recording-window-redesign-059 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-060 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-061 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-062 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-063 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-064 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-065 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-066 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-067 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-068 | dropped | - | code no longer has the Accessibility ? button (removed as dead code, V007) |
| 005-recording-window-redesign-069 | archive | - | feature detail; code now non-filled rectangle.portrait.and.arrow.right (ControlBarView.swift) |
| 005-recording-window-redesign-070 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-071 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-072 | rule platform/architecture: layering models < services < view models < views | whole | - |
| 005-recording-window-redesign-073 | rule platform/architecture: layering models < services < view models < views | part: concrete view names are the feature's detail | - |
| 005-recording-window-redesign-074 | archive | - | design decision of one feature |
| 005-recording-window-redesign-075 | archive | - | design decision of one feature |
| 005-recording-window-redesign-076 | archive | - | design decision of one feature |
| 005-recording-window-redesign-077 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D1 | archive | - | design decision of one feature |
| 005-recording-window-redesign-078 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-079 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-080 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-081 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-082 | archive | - | design decision of one feature |
| 005-recording-window-redesign-083 | archive | - | design decision of one feature |
| 005-recording-window-redesign-084 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D2 | archive | - | design decision of one feature |
| 005-recording-window-redesign-085 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-086 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-087 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-088 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-089 | archive | - | rejected option of the feature; later adopted by spec 015 (FnEventTap.swift) |
| 005-recording-window-redesign-D3 | rule product/principles: SF Symbols for all icons | part: filled variants are not project-wide (Settings uses non-filled) | - |
| 005-recording-window-redesign-090 | archive | - | feature detail; code mixes filled and non-filled icons (ControlBarView.swift, SettingsView.swift) |
| 005-recording-window-redesign-091 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-092 | archive | - | feature detail; code now has no input-language button (ControlBarView.swift) |
| 005-recording-window-redesign-093 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-094 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-095 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-096 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-097 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-098 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-099 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-100 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-101 | archive | - | feature detail; code now non-filled rectangle.portrait.and.arrow.right (ControlBarView.swift) |
| 005-recording-window-redesign-102 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-103 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-104 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-105 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-106 | dropped | - | code no longer has the Accessibility ? button (removed as dead code, V007) |
| 005-recording-window-redesign-107 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-108 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-109 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-110 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D4 | archive | - | design decision of one feature |
| 005-recording-window-redesign-111 | archive | - | feature detail; code now initial size 800x200 (OverlayPanel.swift) |
| 005-recording-window-redesign-112 | archive | - | number of one feature |
| 005-recording-window-redesign-113 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-114 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-115 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-116 | archive | - | number of one feature |
| 005-recording-window-redesign-117 | archive | - | number of one feature |
| 005-recording-window-redesign-118 | archive | - | design decision of one feature |
| 005-recording-window-redesign-119 | archive | - | feature detail; code now does not use onGeometryChange (OverlayPanel.swift) |
| 005-recording-window-redesign-120 | archive | - | number of one feature |
| 005-recording-window-redesign-121 | agents | whole | NSPanel frame animates only via NSAnimationContext; SwiftUI withAnimation does not move the window |
| 005-recording-window-redesign-122 | archive | - | design decision of one feature |
| 005-recording-window-redesign-123 | archive | - | design decision of one feature |
| 005-recording-window-redesign-124 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D5 | archive | - | design decision of one feature |
| 005-recording-window-redesign-125 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-126 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-127 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-128 | archive | - | design decision of one feature |
| 005-recording-window-redesign-129 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D6 | archive | - | design decision of one feature |
| 005-recording-window-redesign-130 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-131 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-132 | archive | - | number of one feature |
| 005-recording-window-redesign-133 | archive | - | number of one feature |
| 005-recording-window-redesign-134 | archive | - | design decision of one feature |
| 005-recording-window-redesign-135 | dropped | - | model gpt-4.1-nano removed; catalog replaced by spec 015 (TokenEstimator.swift) |
| 005-recording-window-redesign-136 | dropped | - | model gpt-4o-mini removed from catalog by spec 015 (only migrator/tests) |
| 005-recording-window-redesign-137 | dropped | - | model gpt-4.1-mini removed from catalog by spec 015 (only tests) |
| 005-recording-window-redesign-138 | dropped | - | model gpt-5-nano removed from catalog by spec 015 (only migrator/tests) |
| 005-recording-window-redesign-139 | dropped | - | model gpt-5-mini removed from catalog by spec 015 (only migrator/tests) |
| 005-recording-window-redesign-140 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-141 | archive | - | design decision of one feature |
| 005-recording-window-redesign-142 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D7 | archive | - | feature decision; MarkdownEditorView gone, code uses MarkdownTextView |
| 005-recording-window-redesign-143 | dropped | - | ResultView removed, replaced by ChatView |
| 005-recording-window-redesign-144 | dropped | - | MarkdownEditorView gone, replaced by MarkdownTextView |
| 005-recording-window-redesign-145 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-146 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-147 | archive | - | design decision of one feature |
| 005-recording-window-redesign-148 | archive | - | design decision of one feature |
| 005-recording-window-redesign-149 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D8 | archive | - | design decision of one feature |
| 005-recording-window-redesign-150 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-151 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-152 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-153 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D9 | archive | - | design decision of one feature |
| 005-recording-window-redesign-154 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-155 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-156 | archive | - | design decision of one feature |
| 005-recording-window-redesign-157 | archive | - | design decision of one feature |
| 005-recording-window-redesign-158 | archive | - | design decision of one feature |
| 005-recording-window-redesign-159 | archive | - | design decision of one feature |
| 005-recording-window-redesign-D10 | archive | - | design decision of one feature |
| 005-recording-window-redesign-160 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-161 | archive | - | number of one feature |
| 005-recording-window-redesign-D11 | archive | - | design decision of one feature |
| 005-recording-window-redesign-162 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-163 | archive | - | number of one feature |
| 005-recording-window-redesign-164 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-D12 | archive | - | design decision of one feature |
| 005-recording-window-redesign-165 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-166 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-167 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-168 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-169 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-170 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-171 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-172 | archive | - | feature detail; hover never implemented, V011 still open (ControlBarView.swift) |
| 005-recording-window-redesign-173 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-174 | archive | - | number of one feature |
| 005-recording-window-redesign-175 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-176 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-177 | rule security/privacy: chat history in memory only, deleted on window close | part: session settings and unlimited message count are the feature's detail | - |
| 005-recording-window-redesign-178 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-179 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-180 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-181 | archive | - | design decision of one feature |
| 005-recording-window-redesign-182 | archive | - | number of one feature |
| 005-recording-window-redesign-183 | archive | - | design decision of one feature |
| 005-recording-window-redesign-184 | archive | - | design decision of one feature |
| 005-recording-window-redesign-185 | archive | - | design decision of one feature |
| 005-recording-window-redesign-186 | archive | - | design decision of one feature |
| 005-recording-window-redesign-187 | archive | - | design decision of the recording window palette (light only) |
| 005-recording-window-redesign-188 | archive | - | design decision of one feature |
| 005-recording-window-redesign-189 | rule quality/code: graceful API errors with clear messages | part: Retry button and keeping the recording are the feature's detail | - |
| 005-recording-window-redesign-190 | archive | - | feature detail; code now uses the key window screen, no cursor lookup (OverlayPanel.swift) |
| 005-recording-window-redesign-191 | archive | - | design decision of one feature |
| 005-recording-window-redesign-192 | rule security/privacy: chat history in memory only, deleted on window close | whole | - |
| 005-recording-window-redesign-193 | archive | - | design decision of one feature |
| 005-recording-window-redesign-194 | archive | - | design decision of one feature |
| 005-recording-window-redesign-195 | archive | - | design decision of one feature |
| 005-recording-window-redesign-196 | archive | - | design decision of one feature |
| 005-recording-window-redesign-197 | archive | - | feature detail; code now sets .fullScreenAuxiliary (OverlayPanel.swift) |
| 005-recording-window-redesign-198 | archive | - | design decision of one feature |
| 005-recording-window-redesign-199 | archive | - | number of one feature |
| 005-recording-window-redesign-200 | archive | - | design decision of one feature |
| 005-recording-window-redesign-201 | archive | - | design decision of one feature |
| 005-recording-window-redesign-202 | archive | - | design decision of one feature |
| 005-recording-window-redesign-203 | archive | - | design decision of one feature |
| 005-recording-window-redesign-204 | archive | - | design decision of one feature |
| 005-recording-window-redesign-205 | archive | - | design decision of one feature |
| 005-recording-window-redesign-206 | archive | - | design decision of the recording window palette (light only) |
| 005-recording-window-redesign-207 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-208 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-209 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-210 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-211 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-212 | archive | - | feature detail; code now does not use #B6B6B6 for icons (ControlBarView.swift) |
| 005-recording-window-redesign-213 | archive | - | feature detail; code now #9A9A9A (RecordingView.swift) |
| 005-recording-window-redesign-214 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-215 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-216 | archive | - | implementation step of the feature |
| 005-recording-window-redesign-217 | archive | - | implementation step of the feature |
| 005-recording-window-redesign-218 | archive | - | design decision of one feature |
| 005-recording-window-redesign-219 | rule security/privacy: chat history in memory only, deleted on window close | whole | - |
| 005-recording-window-redesign-220 | archive | - | design decision of one feature |
| 005-recording-window-redesign-221 | archive | - | design decision of one feature |
| 005-recording-window-redesign-222 | archive | - | design decision of one feature |
| 005-recording-window-redesign-223 | archive | - | design decision of one feature |
| 005-recording-window-redesign-224 | archive | - | design decision of the recording window palette (light only) |
| 005-recording-window-redesign-225 | archive | - | number of one feature |
| 005-recording-window-redesign-226 | archive | - | number of one feature |
| 005-recording-window-redesign-227 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-228 | archive | - | requirement or design detail of one feature |
| 005-recording-window-redesign-229 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-230 | archive | - | note about the feature or the codebase at the time |
| 005-recording-window-redesign-231 | rule platform/stack: paste via system mechanisms | part: Accessibility API with Cmd+V emulation is the spec's detail | - |
| 005-recording-window-redesign-232 | archive | - | feature detail; code now has a different default prompt text (SystemPromptDefinition.swift) |
| 005-recording-window-redesign-233 | archive | - | feature detail; code now omits this sentence (SystemPromptDefinition.swift) |
| 005-recording-window-redesign-234 | archive | - | feature detail; code now 'Return only the corrected text.' (SystemPromptDefinition.swift) |
| 005-recording-window-redesign-235 | archive | - | number of one feature |
| 005-recording-window-redesign-236 | archive | - | number of one feature |
| 005-recording-window-redesign-237 | archive | - | verification findings |
| 005-recording-window-redesign-238 | archive | - | verification findings |
| 005-recording-window-redesign-239 | archive | - | verification findings |
| 005-recording-window-redesign-240 | archive | - | verification findings |
| 005-recording-window-redesign-241 | archive | - | history of the feature |
| 005-recording-window-redesign-242 | archive | - | history of the feature |
| 005-recording-window-redesign-243 | archive | - | history of the feature |
| 005-recording-window-redesign-244 | archive | - | history of the feature |
| 005-recording-window-redesign-245 | archive | - | history of the feature |
| 005-recording-window-redesign-246 | archive | - | history of the feature |
| 005-recording-window-redesign-247 | archive | - | history of the feature |
| 005-recording-window-redesign-248 | archive | - | history of the feature |
| 005-recording-window-redesign-249 | archive | - | history of the feature |
| 005-recording-window-redesign-250 | archive | - | history of the feature |
| 005-recording-window-redesign-251 | archive | - | history of the feature |
| 005-recording-window-redesign-252 | archive | - | history of the feature |
| 005-recording-window-redesign-253 | archive | - | history of the feature |
| 005-recording-window-redesign-254 | archive | - | history of the feature |
| 005-recording-window-redesign-255 | archive | - | history; code now bottom inset 2% (OverlayPanel.swift) |
| 005-recording-window-redesign-256 | archive | - | verification findings |
| 005-recording-window-redesign-257 | archive | - | verification findings |
| 005-recording-window-redesign-258 | archive | - | verification findings |
| 005-recording-window-redesign-259 | archive | - | verification finding; hover still not implemented (ControlBarView.swift) |
| 005-recording-window-redesign-260 | archive | - | verification findings |
| 007-diagnostic-logging-001 | rule logging/events: detailed diagnostic logging | whole (same as constitution) | - |
| 007-diagnostic-logging-002 | rule logging/sinks: console and file | whole (same as constitution) | - |
| 007-diagnostic-logging-003 | rule logging/levels: four log modes | whole (same as constitution) | - |
| 007-diagnostic-logging-004 | rule logging/implementation: logging call never blocks the caller | whole | - |
| 007-diagnostic-logging-005 | limits: log-rotation | whole (1 hour) | - |
| 007-diagnostic-logging-006 | limits: log-file-max-size | whole (50 MB) | - |
| 007-diagnostic-logging-007 | limits: log-retention | whole (24 h default; code allows 1-168 h, AppSettings.logRetentionHours) | - |
| 007-diagnostic-logging-008 | rule logging/implementation: breadcrumb trail on ERROR | whole (20 steps); number in limits.md › breadcrumb-depth | - |
| 007-diagnostic-logging-009 | rule logging/levels: log level in Advanced Settings | whole; the without-restart part is the rule level change without restart | - |
| 007-diagnostic-logging-010 | rule platform/stack: Swift 5.9 or higher | whole (same as constitution) | - |
| 007-diagnostic-logging-011 | rule logging/sinks: use os.Logger | os.Logger only; FileHandle/DispatchQueue are writer internals | - |
| 007-diagnostic-logging-012 | rule logging/implementation: log directory Application Support/Verborra/Logs | whole | - |
| 007-diagnostic-logging-013 | rule platform/storage: settings in UserDefaults or AppStorage | whole (same as constitution) | - |
| 007-diagnostic-logging-014 | agents | whole: Tests use XCTest / Swift Testing in the VerborraTests target | - |
| 007-diagnostic-logging-015 | rule platform/stack: minimum macOS 15 | whole (same as constitution) | - |
| 007-diagnostic-logging-016 | agents | whole: single macOS app; Xcode project generated from project.yml (XcodeGen), dependencies via SPM | - |
| 007-diagnostic-logging-017 | rule logging/implementation: logging call never blocks the caller | whole (logging adds at most 10 ms to hotkey reaction); number in limits.md › logging-latency-budget | - |
| 007-diagnostic-logging-018 | rule logging/implementation: logging call never blocks the caller | whole | - |
| 007-diagnostic-logging-019 | archive | - | scope estimate of the feature; code now 32 files use DiagnosticLogger |
| 007-diagnostic-logging-020 | archive | - | feature detail; code now 15 categories (Verborra/Models/LogCategory.swift) |
| 007-diagnostic-logging-021 | rule platform/stack: minimal dependencies | logging part only: no logging libraries | - |
| 007-diagnostic-logging-022 | rule logging/levels: log level in Advanced Settings | whole (one section in Advanced Settings) | - |
| 007-diagnostic-logging-023 | rule logging/sinks: mask confidential data in files | API keys only | - |
| 007-diagnostic-logging-024 | rule logging/sinks: no confidential data in logs | audio contents only | - |
| 007-diagnostic-logging-025 | rule logging/sinks: private values in os_log | whole (same as constitution); code violates it, uses privacy: .public | - |
| 007-diagnostic-logging-026 | archive | - | feature detail; code has only the AppStateProvider protocol in Logging/ |
| 007-diagnostic-logging-027 | rule quality/code: unit tests for business logic | logging logic only | - |
| 007-diagnostic-logging-028 | agents | whole: logging code lives in Verborra/Services/Logging/, its models in Verborra/Models/ | - |
| 007-diagnostic-logging-029 | archive | - | placement decision of the feature; covered by the agents line of 028 |
| 007-diagnostic-logging-030 | archive | - | integration approach of the feature |
| 007-diagnostic-logging-031 | rule logging/implementation: os.Logger subsystem dev.apeek.verborra | subsystem only; the category part is one logger category per module | - |
| 007-diagnostic-logging-032 | archive | - | design detail of JSONLFileWriter |
| 007-diagnostic-logging-033 | archive | - | design detail of JSONLFileWriter (serial utility queue) |
| 007-diagnostic-logging-034 | archive | - | design detail of JSONLFileWriter |
| 007-diagnostic-logging-035 | limits: log-flush-interval | whole (5 s) | - |
| 007-diagnostic-logging-036 | rule logging/sinks: one logger category per module | whole (same as constitution) | - |
| 007-diagnostic-logging-037 | archive | - | implementation detail of DiagnosticLogger (filterSnapshot since spec 015) |
| 007-diagnostic-logging-038 | rule logging/implementation: logging call never blocks the caller | whole | - |
| 007-diagnostic-logging-039 | archive | - | implementation detail of DiagnosticLogger |
| 007-diagnostic-logging-040 | rule logging/levels: OFF disables both sinks | whole (same as constitution) | - |
| 007-diagnostic-logging-041 | rule logging/levels: ERROR mode content | whole (same as constitution) | - |
| 007-diagnostic-logging-042 | rule logging/levels: INFO mode content | whole (same as constitution) | - |
| 007-diagnostic-logging-043 | rule logging/levels: DEBUG mode content | whole; the 500-character cap is limits: debug-payload-max-chars | - |
| 007-diagnostic-logging-044 | rule platform/storage: settings in UserDefaults or AppStorage | storage only; key name logLevel is a feature detail | - |
| 007-diagnostic-logging-045 | rule logging/levels: level change without restart | whole (same as constitution) | - |
| 007-diagnostic-logging-046 | rule logging/implementation: OFF during recording takes effect after it ends | whole (code: under OFF while recording only ERROR is written) | - |
| 007-diagnostic-logging-047 | rule logging/implementation: log directory Application Support/Verborra/Logs | whole | - |
| 007-diagnostic-logging-048 | rule logging/implementation: hourly log file name verborra-yyyy-MM-dd'T'HH.jsonl | whole (size rotation adds _N suffix) | - |
| 007-diagnostic-logging-049 | rule logging/implementation: rotate hourly or at the size limit | whole; numbers are limits log-rotation-interval and log-file-max-size | - |
| 007-diagnostic-logging-050 | rule logging/sinks: delete old log files | startup cleanup only; hourly cleanup not built (VerborraApp.swift) | - |
| 007-diagnostic-logging-051 | rule logging/implementation: flush the file immediately on ERROR | whole | - |
| 007-diagnostic-logging-052 | limits: log-flush-interval | whole (5 s for INFO/DEBUG) | - |
| 007-diagnostic-logging-053 | rule logging/implementation: on disk error fall back to os_log only | whole (code retries the file after 30 s) | - |
| 007-diagnostic-logging-054 | limits: breadcrumb-depth | whole (20) | - |
| 007-diagnostic-logging-055 | rule logging/levels: ERROR context | flow scope only (from the initiating action) | - |
| 007-diagnostic-logging-056 | rule logging/levels: ERROR context | whole (same as constitution) | - |
| 007-diagnostic-logging-057 | archive | - | design detail of FlowTracker (NSLock) |
| 007-diagnostic-logging-058 | rule logging/sinks: private values in os_log | API keys part; code violates it, uses privacy: .public | - |
| 007-diagnostic-logging-059 | rule logging/sinks: mask confidential data in files | whole (SensitiveMasker is the means) | - |
| 007-diagnostic-logging-060 | rule logging/implementation: mask API keys as sk-...last4 | whole | - |
| 007-diagnostic-logging-061 | rule logging/levels: DEBUG mode content | recognized text part; conflicts with 122 (length-only); cap is limits: debug-payload-max-chars | - |
| 007-diagnostic-logging-062 | rule logging/implementation: cap logged payloads | whole (500; FormattingService uses 200 for prompt and input text); number in limits.md › debug-payload-max-chars | - |
| 007-diagnostic-logging-063 | rule logging/implementation: log audio metadata only, never samples | whole | - |
| 007-diagnostic-logging-064 | rule logging/sinks: one logger category per module | category audio for audio capture; full list lives in LogCategory.swift | - |
| 007-diagnostic-logging-065 | rule logging/sinks: one logger category per module | category bluetooth for device events; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-066 | rule logging/sinks: one logger category per module | category engine for AVAudioEngine; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-067 | rule logging/sinks: one logger category per module | category tap for the input tap; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-068 | rule logging/sinks: one logger category per module | category stream for audio streams; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-069 | rule logging/sinks: one logger category per module | category api for API services; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-070 | rule logging/sinks: one logger category per module | category permissions; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-071 | rule logging/sinks: one logger category per module | category userAction; hotkey services now use hotkey (LogCategory.swift) | - |
| 007-diagnostic-logging-072 | rule logging/sinks: one logger category per module | category lifecycle; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-073 | rule logging/sinks: one logger category per module | category settings; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-074 | rule logging/sinks: one logger category per module | category system; list lives in LogCategory.swift | - |
| 007-diagnostic-logging-075 | archive | - | integration approach of the feature |
| 007-diagnostic-logging-076 | rule logging/implementation: logger per type via DiagnosticLogger.logger(for:) | no-DI part | - |
| 007-diagnostic-logging-077 | rule logging/implementation: logger per type via DiagnosticLogger.logger(for:) | whole | - |
| 007-diagnostic-logging-D1 | rule logging/implementation: log only through DiagnosticLogger | whole (facade over both sinks) | - |
| 007-diagnostic-logging-078 | archive | - | reason of D1 |
| 007-diagnostic-logging-079 | archive | - | design detail; code masks at call sites, not in the facade |
| 007-diagnostic-logging-080 | rule logging/sinks: one logger category per module | whole (same as constitution) | - |
| 007-diagnostic-logging-081 | archive | - | rejected option of D1 |
| 007-diagnostic-logging-082 | rule platform/stack: minimal dependencies | whole (same as constitution) | - |
| 007-diagnostic-logging-083 | archive | - | rejected option of D1 |
| 007-diagnostic-logging-084 | archive | - | rejected option of D1 |
| 007-diagnostic-logging-D2 | rule logging/implementation: file log is JSONL, one JSON object per line | whole | - |
| 007-diagnostic-logging-085 | archive | - | reason of D2 |
| 007-diagnostic-logging-086 | archive | - | reason of D2 |
| 007-diagnostic-logging-087 | archive | - | reason of D2 |
| 007-diagnostic-logging-088 | archive | - | reason of D2 |
| 007-diagnostic-logging-089 | archive | - | rejected option of D2 |
| 007-diagnostic-logging-090 | archive | - | rejected option of D2 |
| 007-diagnostic-logging-091 | archive | - | rejected option of D2 |
| 007-diagnostic-logging-D3 | archive | - | design detail of JSONLFileWriter (FileHandle + serial queue) |
| 007-diagnostic-logging-092 | archive | - | design detail of JSONLFileWriter |
| 007-diagnostic-logging-093 | archive | - | design detail of JSONLFileWriter (code uses synchronize()) |
| 007-diagnostic-logging-094 | archive | - | design detail of JSONLFileWriter |
| 007-diagnostic-logging-095 | archive | - | design detail of JSONLFileWriter |
| 007-diagnostic-logging-096 | archive | - | design detail of JSONLFileWriter |
| 007-diagnostic-logging-097 | archive | - | rejected option of D3 |
| 007-diagnostic-logging-098 | archive | - | rejected option of D3 |
| 007-diagnostic-logging-099 | archive | - | volume estimate of the feature |
| 007-diagnostic-logging-100 | archive | - | rejected option of D3 |
| 007-diagnostic-logging-D4 | rule logging/levels: ERROR context | per-flow ring buffer detail; depth is limits: breadcrumb-depth | - |
| 007-diagnostic-logging-101 | rule logging/levels: ERROR context | flow scope only (hotkey to paste or error) | - |
| 007-diagnostic-logging-102 | archive | - | design detail of FlowTracker |
| 007-diagnostic-logging-103 | archive | - | design detail of FlowTracker |
| 007-diagnostic-logging-104 | archive | - | design detail of FlowTracker (NSLock) |
| 007-diagnostic-logging-105 | rule logging/levels: ERROR context | whole (same as constitution) | - |
| 007-diagnostic-logging-106 | archive | - | rejected option of D4 |
| 007-diagnostic-logging-107 | archive | - | rejected option of D4 |
| 007-diagnostic-logging-108 | archive | - | rejected option of D4 |
| 007-diagnostic-logging-D5 | rule logging/implementation: rotate hourly or at the size limit | rotation part; cleanup is delete old log files | - |
| 007-diagnostic-logging-109 | rule logging/implementation: hourly log file name verborra-yyyy-MM-dd'T'HH.jsonl | whole | - |
| 007-diagnostic-logging-110 | archive | - | implementation detail of the writer |
| 007-diagnostic-logging-111 | archive | - | feature detail; code now reads file attributes on every write (LogFileManager.swift) |
| 007-diagnostic-logging-112 | rule logging/sinks: delete old log files | startup cleanup only; hourly cleanup not built (VerborraApp.swift) | - |
| 007-diagnostic-logging-113 | rule logging/implementation: on disk error fall back to os_log only | whole | - |
| 007-diagnostic-logging-114 | archive | - | rejected option of D5 |
| 007-diagnostic-logging-115 | archive | - | rejected option of D5 |
| 007-diagnostic-logging-116 | archive | - | rejected option of D5 |
| 007-diagnostic-logging-D6 | rule logging/sinks: mask confidential data in files | file level only; the os_log level is the rule private values in os_log (not built) | - |
| 007-diagnostic-logging-117 | rule logging/sinks: private values in os_log | whole (same as constitution); code violates it, uses privacy: .public | - |
| 007-diagnostic-logging-118 | archive | - | Apple platform behaviour note |
| 007-diagnostic-logging-119 | archive | - | Apple platform behaviour note |
| 007-diagnostic-logging-120 | rule logging/sinks: mask confidential data in files | whole (SensitiveMasker is the means) | - |
| 007-diagnostic-logging-121 | rule logging/implementation: mask API keys as sk-...last4 | whole (keys under 8 chars become ***) | - |
| 007-diagnostic-logging-122 | archive | - | not applied: TranscriptionService logs prefix(500), maskTranscription unused; conflicts with 061 |
| 007-diagnostic-logging-123 | rule logging/implementation: log audio metadata only, never samples | whole | - |
| 007-diagnostic-logging-124 | archive | - | not built; services mask at call sites, DiagnosticLogger does not call SensitiveMasker |
| 007-diagnostic-logging-125 | archive | - | rejected option of D6 |
| 007-diagnostic-logging-126 | archive | - | rejected option of D6 |
| 007-diagnostic-logging-D7 | rule logging/implementation: logger per type via DiagnosticLogger.logger(for:) | whole | - |
| 007-diagnostic-logging-127 | rule logging/implementation: logger per type via DiagnosticLogger.logger(for:) | whole | - |
| 007-diagnostic-logging-128 | rule logging/implementation: logger per type via DiagnosticLogger.logger(for:) | no-DI part | - |
| 007-diagnostic-logging-129 | rule logging/implementation: logger per type via DiagnosticLogger.logger(for:) | private let log property part | - |
| 007-diagnostic-logging-130 | archive | - | implementation step of the feature |
| 007-diagnostic-logging-131 | archive | - | rejected option of D7 |
| 007-diagnostic-logging-132 | archive | - | rejected option of D7 |
| 007-diagnostic-logging-133 | archive | - | rejected option of D7 |
| 007-diagnostic-logging-D8 | rule logging/levels: log level in Advanced Settings | Picker part; the Show in Finder button is a feature detail | - |
| 007-diagnostic-logging-134 | archive | - | history of AdvancedSettingsTab |
| 007-diagnostic-logging-135 | archive | - | UI detail of the feature (Picker control) |
| 007-diagnostic-logging-136 | archive | - | UI detail of the feature (Show in Finder) |
| 007-diagnostic-logging-137 | rule platform/storage: settings in UserDefaults or AppStorage | storage only; key name logLevel is a feature detail | - |
| 007-diagnostic-logging-138 | archive | - | rejected option of D8 |
| 007-diagnostic-logging-139 | archive | - | rejected option of D8 |
| 007-diagnostic-logging-140 | archive | - | rejected option of D8 |
| 007-diagnostic-logging-141 | archive | - | spec status history |
| 007-diagnostic-logging-142 | archive | - | purpose of the feature |
| 007-diagnostic-logging-143 | rule logging/implementation: on disk error fall back to os_log only | fallback part; the disk error itself is not logged in code | - |
| 007-diagnostic-logging-144 | rule logging/implementation: throttle Bluetooth events per device | whole; interval is limits: bluetooth-log-throttle | - |
| 007-diagnostic-logging-145 | rule logging/levels: level change without restart | whole (same as constitution) | - |
| 007-diagnostic-logging-146 | rule logging/implementation: OFF during recording takes effect after it ends | whole | - |
| 007-diagnostic-logging-147 | rule logging/sinks: no confidential data in logs | whole (same as constitution) | - |
| 007-diagnostic-logging-148 | rule logging/events: log audio device events | format mismatch detail (both formats and conversion result) | - |
| 007-diagnostic-logging-149 | rule logging/events: log audio device events | engine start failure detail (cause and device name) | - |
| 007-diagnostic-logging-150 | rule logging/implementation: flush the file immediately on ERROR | whole | - |
| 007-diagnostic-logging-151 | limits: log-flush-interval | whole (loss window equals the 5 s flush interval) | - |
| 007-diagnostic-logging-152 | archive | - | platform behaviour note |
| 007-diagnostic-logging-153 | rule logging/implementation: file log is JSONL, one JSON object per line | whole | - |
| 007-diagnostic-logging-154 | limits: breadcrumb-depth | whole (20) | - |
| 007-diagnostic-logging-155 | rule logging/levels: four log modes | whole (same as constitution) | - |
| 007-diagnostic-logging-156 | archive | - | UI detail of the feature (Show in Finder) |
| 007-diagnostic-logging-157 | rule logging/implementation: OFF during recording takes effect after it ends | whole | - |
| 007-diagnostic-logging-158 | limits: log-file-max-size | whole (50 MB; rotation rule is rotate hourly or at the size limit) | - |
| 007-diagnostic-logging-159 | rule logging/sinks: console and file | whole (same as constitution) | - |
| 007-diagnostic-logging-160 | rule logging/implementation: flush the file immediately on ERROR | whole; periodic interval is limits: log-flush-interval | - |
| 007-diagnostic-logging-161 | rule logging/levels: OFF disables both sinks | whole (same as constitution) | - |
| 007-diagnostic-logging-162 | limits: bluetooth-log-throttle | whole (100 ms per device) | - |
| 007-diagnostic-logging-163 | rule logging/levels: ERROR context | flow scope only | - |
| 007-diagnostic-logging-164 | rule logging/implementation: logging call never blocks the caller | whole | - |
| 008-fix-async-concurrency-001 | rule audio/realtime: audio buffers reach the main thread through the SPSC ring buffer | ring buffer part; MainActor and atomics parts are their own rules | - |
| 008-fix-async-concurrency-002 | rule platform/stack: Swift 5.9 or higher | whole (same as constitution) | - |
| 008-fix-async-concurrency-003 | archive | - | dependency recorded in project.yml; justification is 017 |
| 008-fix-async-concurrency-004 | archive | - | dependency list of the feature; lives in project.yml |
| 008-fix-async-concurrency-005 | archive | - | feature context |
| 008-fix-async-concurrency-006 | agents | whole: Tests use XCTest / Swift Testing in the VerborraTests target | - |
| 008-fix-async-concurrency-007 | rule platform/stack: minimum macOS 15 | whole (same as constitution) | - |
| 008-fix-async-concurrency-008 | archive | - | feature context |
| 008-fix-async-concurrency-009 | rule product/principles: hotkey to recording latency | whole (same as constitution) | - |
| 008-fix-async-concurrency-010 | archive | - | performance goal of 008; nothing measures it, no rule uses it |
| 008-fix-async-concurrency-011 | limits: audio-drain-interval | whole (50-100 ms; code uses 50 ms) | - |
| 008-fix-async-concurrency-012 | rule audio/realtime: no locks, allocations or actor hops in the audio callback | whole | - |
| 008-fix-async-concurrency-013 | archive | - | feature detail; code now configurable 1-60 min (Verborra/Models/MaxRecordingDuration.swift) |
| 008-fix-async-concurrency-014 | archive | - | feature detail of AudioCaptureService (StartTimeouts.bluetooth) |
| 008-fix-async-concurrency-015 | archive | - | feature detail; code now 88 Swift files |
| 008-fix-async-concurrency-016 | rule platform/architecture: services and ViewModels are @MainActor | UI updates on MainActor part | - |
| 008-fix-async-concurrency-017 | rule platform/stack: justify each dependency | swift-atomics justification (lock-free audio) | - |
| 008-fix-async-concurrency-018 | archive | - | scope of the feature |
| 008-fix-async-concurrency-019 | archive | - | design note of SPSCRingBuffer |
| 008-fix-async-concurrency-020 | rule security/privacy: no audio on disk | audio in memory part; Keychain and networking parts are feature notes | - |
| 008-fix-async-concurrency-021 | rule quality/code: unit tests for business logic | SPSCRingBuffer only | - |
| 008-fix-async-concurrency-022 | rule quality/code: every PR builds without warnings | whole (same as constitution) | - |
| 008-fix-async-concurrency-023 | rule quality/code: code is testable and maintainable | protocols for mocking part | - |
| 008-fix-async-concurrency-024 | rule logging/implementation: log only through DiagnosticLogger | whole | - |
| 008-fix-async-concurrency-025 | rule audio/realtime: no DiagnosticLogger calls from the audio tap | whole | - |
| 008-fix-async-concurrency-026 | archive | - | feature dependency note |
| 008-fix-async-concurrency-027 | archive | - | spec size history |
| 008-fix-async-concurrency-028 | archive | - | feature detail (error types) |
| 008-fix-async-concurrency-029 | archive | - | scope of the feature |
| 008-fix-async-concurrency-030 | archive | - | structure decision of the feature |
| 008-fix-async-concurrency-031 | limits: audio-drain-interval | whole (50 ms main-thread drain timer) | - |
| 008-fix-async-concurrency-032 | archive | - | feature detail; code now >100 zero buffers (AudioCaptureService.swift) |
| 008-fix-async-concurrency-033 | rule audio/realtime: log ring buffer stats from the main-thread drain | whole (DEBUG, category tap) | - |
| 008-fix-async-concurrency-034 | rule audio/realtime: CoreAudio listeners hop to the main thread | whole (code: CoreAudioDeviceProvider.swift) | - |
| 008-fix-async-concurrency-035 | dropped | - | no debounce; replaced by onDeviceDisconnected without debounce (AudioDeviceManager) |
| 008-fix-async-concurrency-036 | dropped | - | no debounce; replaced by onDefaultDeviceChanged without debounce (AudioDeviceManager) |
| 008-fix-async-concurrency-037 | rule audio/capture: device sample rate from kAudioDevicePropertyNominalSampleRate | whole | - |
| 008-fix-async-concurrency-038 | archive | - | feature detail (format listener) |
| 008-fix-async-concurrency-039 | archive | - | feature detail (auto-restart on format change) |
| 008-fix-async-concurrency-040 | archive | - | feature detail (switchAudioDevice) |
| 008-fix-async-concurrency-041 | limits: drain-log-interval | whole (every 50th drain) | - |
| 008-fix-async-concurrency-042 | archive | - | reason of 041 |
| 008-fix-async-concurrency-043 | archive | - | implementation phase of the feature |
| 008-fix-async-concurrency-044 | archive | - | implementation phase of the feature |
| 008-fix-async-concurrency-045 | archive | - | implementation phase of the feature |
| 008-fix-async-concurrency-046 | archive | - | implementation phase of the feature |
| 008-fix-async-concurrency-047 | archive | - | UI detail of the feature |
| 008-fix-async-concurrency-048 | archive | - | implementation phase of the feature |
| 008-fix-async-concurrency-049 | archive | - | review step of the feature; the rule itself is 094 |
| 008-fix-async-concurrency-050 | limits: audio-ring-buffer-capacity | whole (256 slots) | - |
| 008-fix-async-concurrency-051 | rule platform/architecture: ViewModels stop timers in explicit cleanup() before window close | whole | - |
| 008-fix-async-concurrency-052 | archive | - | test step of the feature |
| 008-fix-async-concurrency-053 | archive | - | migration order of the feature |
| 008-fix-async-concurrency-054 | archive | - | feature detail of AudioCaptureService |
| 008-fix-async-concurrency-055 | archive | - | feature detail of AudioCaptureService |
| 008-fix-async-concurrency-056 | dropped | - | Spec Kit Constitution Check |
| 008-fix-async-concurrency-D1 | rule platform/architecture: services and ViewModels are @MainActor | whole (@MainActor @Observable class, not actor) | - |
| 008-fix-async-concurrency-057 | archive | - | reason of D1 |
| 008-fix-async-concurrency-058 | archive | - | reason of D1 |
| 008-fix-async-concurrency-059 | archive | - | reason of D1 |
| 008-fix-async-concurrency-060 | archive | - | rejected option of D1 |
| 008-fix-async-concurrency-061 | archive | - | rejected option of D1 |
| 008-fix-async-concurrency-062 | rule platform/architecture: services and ViewModels are @MainActor | whole | - |
| 008-fix-async-concurrency-D2 | rule audio/realtime: audio buffers reach the main thread through the SPSC ring buffer | whole | - |
| 008-fix-async-concurrency-063 | rule audio/realtime: no locks, allocations or actor hops in the audio callback | locks part | - |
| 008-fix-async-concurrency-064 | rule audio/realtime: no locks, allocations or actor hops in the audio callback | allocation part | - |
| 008-fix-async-concurrency-065 | archive | - | rejected option of D2 |
| 008-fix-async-concurrency-066 | archive | - | rejected option of D2 |
| 008-fix-async-concurrency-067 | archive | - | rejected option of D2 |
| 008-fix-async-concurrency-068 | archive | - | implementation of SPSCRingBuffer, covered by SPSCRingBufferTests |
| 008-fix-async-concurrency-069 | limits: audio-ring-buffer-capacity | whole (256) | - |
| 008-fix-async-concurrency-070 | archive | - | sizing calculation of the feature |
| 008-fix-async-concurrency-071 | archive | - | sizing calculation of the feature |
| 008-fix-async-concurrency-072 | archive | - | setup step; code uses project.yml (XcodeGen) |
| 008-fix-async-concurrency-D3 | rule audio/realtime: scalar values cross threads via atomics | whole (audioLevel as ManagedAtomic UInt32 bitcast) | - |
| 008-fix-async-concurrency-073 | archive | - | reason of D3 |
| 008-fix-async-concurrency-074 | archive | - | reason of D3 |
| 008-fix-async-concurrency-075 | archive | - | feature detail (level formula) |
| 008-fix-async-concurrency-076 | archive | - | design detail of D3 (relaxed ordering) |
| 008-fix-async-concurrency-077 | archive | - | reason of 076 |
| 008-fix-async-concurrency-D4 | rule audio/capture: CFString from CoreAudio via Unmanaged takeRetainedValue | whole | - |
| 008-fix-async-concurrency-078 | archive | - | reason of D4 |
| 008-fix-async-concurrency-079 | rule audio/capture: CFString from CoreAudio via Unmanaged takeRetainedValue | whole | - |
| 008-fix-async-concurrency-080 | archive | - | rejected option of D4 |
| 008-fix-async-concurrency-081 | archive | - | rejected option of D4 |
| 008-fix-async-concurrency-D5 | rule platform/architecture: cross-thread callbacks are @Sendable @MainActor closures | whole; AudioDeviceManager still has non-Sendable closures | - |
| 008-fix-async-concurrency-082 | archive | - | reason of D5 |
| 008-fix-async-concurrency-083 | archive | - | rejected option of D5 |
| 008-fix-async-concurrency-084 | archive | - | rejected option of D5 |
| 008-fix-async-concurrency-085 | archive | - | rejected option of D5 |
| 008-fix-async-concurrency-086 | archive | - | superseded by 095; tap still uses it for onAutoStop (AudioCaptureService.swift:687) |
| 008-fix-async-concurrency-087 | dropped | - | replaced by non-Sendable onDeviceDisconnected/onDefaultDeviceChanged (AudioDeviceManager) |
| 008-fix-async-concurrency-D6 | archive | - | one-time fix of the feature |
| 008-fix-async-concurrency-088 | archive | - | reason of D6 |
| 008-fix-async-concurrency-089 | archive | - | reason of D6 |
| 008-fix-async-concurrency-090 | archive | - | reason of D6 |
| 008-fix-async-concurrency-091 | archive | - | feature detail (durationTimer 0.1 s) |
| 008-fix-async-concurrency-092 | archive | - | one-time fix of the feature |
| 008-fix-async-concurrency-093 | archive | - | one-time fix of the feature |
| 008-fix-async-concurrency-D7 | rule audio/realtime: audio tap handler is nonisolated | whole | - |
| 008-fix-async-concurrency-094 | rule audio/realtime: audio tap uses lock-free operations only | whole; tap also writes debug audio via audioFileWriter when enabled | - |
| 008-fix-async-concurrency-095 | rule audio/realtime: audio tap does not call DispatchQueue.main.async | whole; code violates it on auto-stop (AudioCaptureService.swift:687,697) | - |
| 008-fix-async-concurrency-096 | rule audio/realtime: audio tap does not touch @MainActor state | whole | - |
| 008-fix-async-concurrency-097 | rule audio/realtime: audio tap gates on an atomic recording flag | whole (store releasing, load acquiring) | - |
| 008-fix-async-concurrency-D8 | rule audio/realtime: audio thread counts, main thread decides | whole (zero-buffer counter) | - |
| 008-fix-async-concurrency-098 | rule audio/realtime: audio thread counts, main thread decides | whole | - |
| 008-fix-async-concurrency-099 | archive | - | feature detail; code now >100 zero buffers, about 8.5 s (AudioCaptureService.swift) |
| 008-fix-async-concurrency-100 | archive | - | feature detail; code now uses max amplitude == 0 (vDSP_maxmgv) |
| 008-fix-async-concurrency-D9 | rule platform/architecture: services and ViewModels are @MainActor | ViewModels part | - |
| 008-fix-async-concurrency-101 | archive | - | reason of D9 |
| 008-fix-async-concurrency-102 | rule platform/architecture: services and ViewModels are @MainActor | whole | - |
| 008-fix-async-concurrency-103 | archive | - | consequence of D9; rule is D5 |
| 008-fix-async-concurrency-104 | archive | - | consequence of D9 |
| 008-fix-async-concurrency-105 | rule platform/architecture: services and ViewModels are @MainActor | nonisolated exception part | - |
| 008-fix-async-concurrency-D10 | rule platform/architecture: ViewModels stop timers in explicit cleanup() before window close | cleanup() part; deinit not built | - |
| 008-fix-async-concurrency-106 | archive | - | reason of D10 |
| 008-fix-async-concurrency-107 | dropped | - | no deinit in ViewModels; replaced by cleanup() |
| 008-fix-async-concurrency-108 | archive | - | Swift language note |
| 008-fix-async-concurrency-109 | rule platform/architecture: ViewModels stop timers in explicit cleanup() before window close | whole | - |
| 008-fix-async-concurrency-110 | archive | - | dependency map of the feature |
| 008-fix-async-concurrency-111 | archive | - | history: trigger of the feature |
| 008-fix-async-concurrency-112 | archive | - | motivation of the feature |
| 008-fix-async-concurrency-113 | rule logging/implementation: log only through DiagnosticLogger | whole | - |
| 008-fix-async-concurrency-114 | archive | - | feature detail; code now >100 zero buffers, key error.silenceDetected |
| 008-fix-async-concurrency-115 | archive | - | superseded clarification |
| 008-fix-async-concurrency-116 | dropped | - | no device-lost debounce; replaced by onDeviceDisconnected (AudioDeviceManager) |
| 008-fix-async-concurrency-117 | rule platform/architecture: services and ViewModels are @MainActor | whole | - |
| 008-fix-async-concurrency-118 | archive | - | feature detail (device switch) |
| 008-fix-async-concurrency-119 | archive | - | UI detail of the feature |
| 008-fix-async-concurrency-120 | archive | - | feature detail of AudioCaptureService |
| 008-fix-async-concurrency-121 | archive | - | feature detail of AudioCaptureService |
| 008-fix-async-concurrency-122 | archive | - | UI detail of the feature |
| 008-fix-async-concurrency-123 | rule audio/realtime: audio buffers reach the main thread through the SPSC ring buffer | whole | - |
| 008-fix-async-concurrency-124 | archive | - | feature detail of AudioCaptureService |
| 008-fix-async-concurrency-125 | archive | - | feature detail (zero buffer definition) |
| 008-fix-async-concurrency-126 | archive | - | feature detail (deviceNotResponding) |
| 008-fix-async-concurrency-127 | rule audio/realtime: no DiagnosticLogger calls from the audio tap | whole | - |
| 008-fix-async-concurrency-128 | rule audio/realtime: log ring buffer stats from the main-thread drain | whole | - |
| 008-fix-async-concurrency-129 | rule audio/capture: device sample rate from kAudioDevicePropertyNominalSampleRate | whole | - |
| 008-fix-async-concurrency-130 | archive | - | example of 129 |
| 008-fix-async-concurrency-131 | archive | - | feature detail (auto-restart on A2DP to HFP) |
| 008-fix-async-concurrency-132 | archive | - | feature detail (switchAudioDevice) |
| 008-fix-async-concurrency-133 | limits: drain-log-interval | whole (50) | - |
| 008-fix-async-concurrency-134 | rule platform/stack: Swift 5.9 or higher | whole (same as constitution) | - |
| 008-fix-async-concurrency-135 | archive | - | motivation of the feature |
| 008-fix-async-concurrency-136 | rule audio/capture: new AVAudioEngine for every recording | whole (AudioEngineHost.swift) | - |
| 008-fix-async-concurrency-137 | archive | - | assumption of the feature |
| 008-fix-async-concurrency-138 | archive | - | assumption of the feature |
| 008-fix-async-concurrency-139 | archive | - | assumption of the feature |
| 008-fix-async-concurrency-140 | archive | - | dependency on spec 007 |
| 008-fix-async-concurrency-141 | archive | - | scope of the feature |
| 008-fix-async-concurrency-142 | archive | - | scope of the feature |
| 008-fix-async-concurrency-143 | archive | - | scope of the feature |
| 008-fix-async-concurrency-144 | archive | - | scope of the feature |
| 008-fix-async-concurrency-145 | archive | - | scope of the feature |
| 008-fix-async-concurrency-146 | archive | - | scope of the feature |
| 008-fix-async-concurrency-147 | archive | - | scope of the feature |
| 008-fix-async-concurrency-148 | archive | - | scope of the feature |
| 008-fix-async-concurrency-149 | archive | - | scope of the feature |
| 008-fix-async-concurrency-150 | archive | - | scope of the feature |
| 008-fix-async-concurrency-151 | archive | - | scope of the feature |
| 008-fix-async-concurrency-152 | archive | - | scope of the feature |
| 008-fix-async-concurrency-153 | archive | - | scope of the feature |
| 008-fix-async-concurrency-154 | archive | - | scope of the feature; later work added bluetoothProfileManager |
| 008-fix-async-concurrency-155 | archive | - | scope of the feature |
| 008-fix-async-concurrency-156 | archive | - | scope of the feature; code now 15 categories |
| 009-audio-device-selector-001 | archive | - | context of this feature |
| 009-audio-device-selector-002 | archive | - | context of this feature |
| 009-audio-device-selector-003 | archive | - | feature design decision |
| 009-audio-device-selector-004 | archive | - | feature history; code now uses sample rate only (CoreAudioDeviceProvider) |
| 009-audio-device-selector-005 | archive | - | feature-specific number |
| 009-audio-device-selector-006 | archive | - | feature design decision |
| 009-audio-device-selector-007 | rule platform/stack: Swift 5.9 or higher | whole (same as C) | - |
| 009-audio-device-selector-008 | archive | - | dependency snapshot of the feature; versions live in project.yml |
| 009-audio-device-selector-009 | archive | - | storage snapshot of the feature; UserDefaults/Keychain covered by C |
| 009-audio-device-selector-010 | archive | - | context of this feature |
| 009-audio-device-selector-011 | rule platform/stack: support macOS 15, 26 and higher | whole (same as C) | - |
| 009-audio-device-selector-012 | archive | - | context of this feature |
| 009-audio-device-selector-013 | rule product/principles: hotkey to recording latency | whole (same as C) | - |
| 009-audio-device-selector-014 | archive | - | feature number: BT switch 5 s budget |
| 009-audio-device-selector-015 | rule audio/realtime: no locks, allocations or actor hops in the audio callback | whole | - |
| 009-audio-device-selector-016 | dropped | - | replaced: no App Sandbox per constitution; entitlements have no app-sandbox key |
| 009-audio-device-selector-017 | rule security/privacy: debug audio off by default | whole (same as C) | - |
| 009-audio-device-selector-018 | rule platform/stack: minimal dependencies | whole (same as C) | - |
| 009-audio-device-selector-019 | archive | - | feature-specific number |
| 009-audio-device-selector-020 | dropped | - | Spec Kit process (Constitution Check) |
| 009-audio-device-selector-021 | archive | - | feature design decision |
| 009-audio-device-selector-022 | rule platform/stack: Swift only | whole; CoreAudio-without-Obj-C is feature detail | - |
| 009-audio-device-selector-023 | archive | - | feature design decision |
| 009-audio-device-selector-024 | rule security/privacy: debug audio only when the user enables it | whole; constitution v1.3.1 history left out | - |
| 009-audio-device-selector-025 | archive | - | feature design decision |
| 009-audio-device-selector-026 | rule logging/sinks: one logger category per module | whole; .audio/.bluetooth names are feature detail, dual sink = console and file | - |
| 009-audio-device-selector-027 | dropped | - | Spec Kit process (Constitution Check) |
| 009-audio-device-selector-028 | archive | - | feature design decision |
| 009-audio-device-selector-029 | archive | - | feature design decision |
| 009-audio-device-selector-030 | archive | - | history of the debug-audio deviation; now covered by C debug-audio rules |
| 009-audio-device-selector-031 | archive | - | feature history |
| 009-audio-device-selector-032 | archive | - | feature history |
| 009-audio-device-selector-033 | archive | - | feature design decision |
| 009-audio-device-selector-034 | archive | - | feature history |
| 009-audio-device-selector-035 | archive | - | feature design decision |
| 009-audio-device-selector-036 | archive | - | feature history |
| 009-audio-device-selector-037 | dropped | - | code no longer has onDeviceFallback (AudioCaptureService, RecordingViewModel) |
| 009-audio-device-selector-038 | archive | - | feature history |
| 009-audio-device-selector-039 | archive | - | feature design decision |
| 009-audio-device-selector-040 | archive | - | feature history |
| 009-audio-device-selector-041 | archive | - | feature design decision |
| 009-audio-device-selector-042 | archive | - | feature design decision |
| 009-audio-device-selector-043 | archive | - | feature design decision |
| 009-audio-device-selector-D1 | archive | - | feature design decision |
| 009-audio-device-selector-044 | archive | - | feature history |
| 009-audio-device-selector-045 | archive | - | context of this feature |
| 009-audio-device-selector-046 | archive | - | feature design decision |
| 009-audio-device-selector-047 | archive | - | rejected option of the feature |
| 009-audio-device-selector-048 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D2 | archive | - | feature design decision |
| 009-audio-device-selector-049 | archive | - | context of this feature |
| 009-audio-device-selector-050 | archive | - | feature history |
| 009-audio-device-selector-051 | archive | - | feature design decision |
| 009-audio-device-selector-052 | archive | - | feature design decision |
| 009-audio-device-selector-053 | archive | - | rejected option of the feature |
| 009-audio-device-selector-054 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D3 | archive | - | feature design decision |
| 009-audio-device-selector-055 | archive | - | context of this feature |
| 009-audio-device-selector-056 | archive | - | feature design decision |
| 009-audio-device-selector-057 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D4 | archive | - | feature design decision |
| 009-audio-device-selector-058 | archive | - | feature history |
| 009-audio-device-selector-059 | archive | - | feature design decision |
| 009-audio-device-selector-060 | rule quality/code: code is testable and maintainable | whole; applies it to device logic, AVAudioEngine detail is the feature's | - |
| 009-audio-device-selector-061 | archive | - | feature-level requirement |
| 009-audio-device-selector-062 | archive | - | feature design decision |
| 009-audio-device-selector-063 | archive | - | feature design decision |
| 009-audio-device-selector-064 | archive | - | feature design decision |
| 009-audio-device-selector-065 | archive | - | feature design decision |
| 009-audio-device-selector-066 | archive | - | feature design decision |
| 009-audio-device-selector-067 | archive | - | feature design decision |
| 009-audio-device-selector-068 | archive | - | feature design decision |
| 009-audio-device-selector-069 | archive | - | feature design decision |
| 009-audio-device-selector-070 | archive | - | feature design decision |
| 009-audio-device-selector-071 | archive | - | feature design decision |
| 009-audio-device-selector-072 | archive | - | feature design decision |
| 009-audio-device-selector-073 | archive | - | feature design decision |
| 009-audio-device-selector-074 | archive | - | rejected option of the feature |
| 009-audio-device-selector-075 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D5 | archive | - | feature design decision |
| 009-audio-device-selector-076 | archive | - | feature-level requirement |
| 009-audio-device-selector-077 | archive | - | feature design decision |
| 009-audio-device-selector-078 | archive | - | feature design decision |
| 009-audio-device-selector-079 | archive | - | feature step |
| 009-audio-device-selector-080 | archive | - | feature step |
| 009-audio-device-selector-081 | archive | - | feature step |
| 009-audio-device-selector-082 | archive | - | feature step |
| 009-audio-device-selector-083 | archive | - | rejected option of the feature |
| 009-audio-device-selector-084 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D8 | archive | - | feature design decision |
| 009-audio-device-selector-085 | archive | - | context of this feature |
| 009-audio-device-selector-086 | archive | - | feature design decision |
| 009-audio-device-selector-087 | archive | - | feature-level requirement |
| 009-audio-device-selector-088 | archive | - | feature detail: debug-audio write errors never break recording |
| 009-audio-device-selector-089 | archive | - | feature step |
| 009-audio-device-selector-090 | archive | - | feature step |
| 009-audio-device-selector-091 | archive | - | feature step |
| 009-audio-device-selector-092 | archive | - | feature detail: debug-audio write errors never break recording |
| 009-audio-device-selector-093 | archive | - | feature-level requirement |
| 009-audio-device-selector-094 | archive | - | feature-level requirement |
| 009-audio-device-selector-095 | archive | - | feature-level requirement |
| 009-audio-device-selector-096 | archive | - | rejected option of the feature |
| 009-audio-device-selector-097 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D9 | archive | - | feature detail; bookmarks kept though App Sandbox is off (AppSettings.swift) |
| 009-audio-device-selector-098 | dropped | - | replaced: no App Sandbox per constitution; entitlements have no app-sandbox key |
| 009-audio-device-selector-099 | archive | - | feature detail; bookmarks kept though App Sandbox is off (AppSettings.swift) |
| 009-audio-device-selector-100 | archive | - | feature design decision |
| 009-audio-device-selector-101 | rule security/app-hardening: justify each entitlement | only the justification of bookmarks.app-scope (user-selected debug-audio folder) | - |
| 009-audio-device-selector-102 | archive | - | feature step |
| 009-audio-device-selector-103 | archive | - | feature step |
| 009-audio-device-selector-104 | archive | - | feature step |
| 009-audio-device-selector-105 | archive | - | feature step |
| 009-audio-device-selector-106 | archive | - | feature step |
| 009-audio-device-selector-107 | archive | - | feature step |
| 009-audio-device-selector-108 | archive | - | feature-level requirement |
| 009-audio-device-selector-109 | archive | - | context of this feature |
| 009-audio-device-selector-110 | archive | - | rejected option of the feature |
| 009-audio-device-selector-111 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D10 | archive | - | feature design decision |
| 009-audio-device-selector-112 | archive | - | context of this feature |
| 009-audio-device-selector-113 | archive | - | feature-level requirement |
| 009-audio-device-selector-114 | archive | - | feature design decision |
| 009-audio-device-selector-115 | archive | - | feature-level requirement |
| 009-audio-device-selector-116 | archive | - | rejected option of the feature |
| 009-audio-device-selector-117 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D11 | archive | - | history of the debug-audio deviation; now covered by C debug-audio rules |
| 009-audio-device-selector-118 | rule security/privacy: no audio on disk | whole (same as C) | - |
| 009-audio-device-selector-119 | archive | - | context of this feature |
| 009-audio-device-selector-120 | rule security/privacy: debug audio off by default | whole (same as C) | - |
| 009-audio-device-selector-121 | rule security/privacy: debug audio only when the user enables it | whole (same as C); Advanced Settings location is feature detail | - |
| 009-audio-device-selector-122 | rule security/privacy: debug audio only to a user-selected folder | whole | - |
| 009-audio-device-selector-123 | archive | - | feature-level requirement |
| 009-audio-device-selector-124 | archive | - | feature-level requirement |
| 009-audio-device-selector-125 | archive | - | context of this feature |
| 009-audio-device-selector-D6 | archive | - | feature design decision |
| 009-audio-device-selector-126 | archive | - | feature design decision |
| 009-audio-device-selector-127 | archive | - | feature-specific number |
| 009-audio-device-selector-128 | archive | - | feature-specific number |
| 009-audio-device-selector-129 | archive | - | feature-specific number |
| 009-audio-device-selector-130 | archive | - | feature-specific number |
| 009-audio-device-selector-131 | archive | - | feature-specific number |
| 009-audio-device-selector-132 | archive | - | feature-level requirement |
| 009-audio-device-selector-133 | archive | - | rejected option of the feature |
| 009-audio-device-selector-134 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D12 | archive | - | feature design decision |
| 009-audio-device-selector-135 | archive | - | feature-level requirement |
| 009-audio-device-selector-136 | archive | - | feature-level requirement |
| 009-audio-device-selector-137 | archive | - | feature history |
| 009-audio-device-selector-138 | archive | - | feature design decision |
| 009-audio-device-selector-139 | archive | - | feature design decision |
| 009-audio-device-selector-140 | archive | - | feature design decision |
| 009-audio-device-selector-141 | archive | - | feature design decision |
| 009-audio-device-selector-142 | archive | - | feature design decision |
| 009-audio-device-selector-143 | archive | - | feature design decision |
| 009-audio-device-selector-144 | archive | - | context of this feature |
| 009-audio-device-selector-145 | archive | - | feature-level requirement |
| 009-audio-device-selector-146 | archive | - | feature-level requirement |
| 009-audio-device-selector-147 | archive | - | feature-level requirement |
| 009-audio-device-selector-148 | archive | - | feature-level requirement |
| 009-audio-device-selector-149 | archive | - | context of this feature |
| 009-audio-device-selector-150 | archive | - | feature step |
| 009-audio-device-selector-151 | dropped | - | replaced by sample-rate-only profile detection (D13, CoreAudioDeviceProvider) |
| 009-audio-device-selector-152 | archive | - | feature step |
| 009-audio-device-selector-153 | archive | - | feature step |
| 009-audio-device-selector-154 | archive | - | feature number: BT switch 5 s budget |
| 009-audio-device-selector-155 | dropped | - | replaced by sample-rate-only profile detection (D13, CoreAudioDeviceProvider) |
| 009-audio-device-selector-156 | archive | - | context of this feature |
| 009-audio-device-selector-157 | archive | - | feature design decision |
| 009-audio-device-selector-158 | archive | - | feature design decision |
| 009-audio-device-selector-159 | rule audio/capture: never change the system default input device | whole | - |
| 009-audio-device-selector-160 | archive | - | feature-level requirement |
| 009-audio-device-selector-161 | archive | - | rejected option of the feature |
| 009-audio-device-selector-162 | archive | - | rejected option of the feature |
| 009-audio-device-selector-163 | archive | - | rejected option of the feature |
| 009-audio-device-selector-164 | archive | - | rejected option of the feature |
| 009-audio-device-selector-165 | archive | - | context of this feature |
| 009-audio-device-selector-D13 | archive | - | feature design decision |
| 009-audio-device-selector-166 | archive | - | feature design decision |
| 009-audio-device-selector-167 | archive | - | feature-level requirement |
| 009-audio-device-selector-168 | archive | - | feature step |
| 009-audio-device-selector-169 | archive | - | feature step |
| 009-audio-device-selector-170 | archive | - | feature-specific number |
| 009-audio-device-selector-171 | archive | - | feature design decision |
| 009-audio-device-selector-172 | archive | - | feature history; code now uses sample rate only (CoreAudioDeviceProvider) |
| 009-audio-device-selector-173 | archive | - | feature history; code now uses sample rate only (CoreAudioDeviceProvider) |
| 009-audio-device-selector-174 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D14 | archive | - | feature design decision |
| 009-audio-device-selector-175 | archive | - | feature detail: BT log event names and fields |
| 009-audio-device-selector-176 | archive | - | feature detail: BT log event names and fields |
| 009-audio-device-selector-177 | dropped | - | event no longer logged; replaced by bt_switch_* events in AudioCaptureService |
| 009-audio-device-selector-178 | dropped | - | event no longer logged; replaced by bt_switch_* events in AudioCaptureService |
| 009-audio-device-selector-179 | archive | - | feature detail: BT log event names and fields |
| 009-audio-device-selector-180 | archive | - | feature detail: BT log event names and fields |
| 009-audio-device-selector-181 | archive | - | feature detail: BT log event names and fields |
| 009-audio-device-selector-182 | rule logging/sinks: console and file | whole (same as C) | - |
| 009-audio-device-selector-D7 | archive | - | feature design decision |
| 009-audio-device-selector-183 | archive | - | feature-level requirement |
| 009-audio-device-selector-184 | archive | - | context of this feature |
| 009-audio-device-selector-185 | archive | - | feature design decision |
| 009-audio-device-selector-186 | archive | - | feature design decision |
| 009-audio-device-selector-187 | archive | - | rejected option of the feature |
| 009-audio-device-selector-188 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D15 | archive | - | feature design decision |
| 009-audio-device-selector-189 | archive | - | context of this feature |
| 009-audio-device-selector-190 | archive | - | feature history |
| 009-audio-device-selector-191 | archive | - | feature history |
| 009-audio-device-selector-192 | archive | - | feature step |
| 009-audio-device-selector-193 | archive | - | feature-level requirement |
| 009-audio-device-selector-194 | archive | - | feature step |
| 009-audio-device-selector-195 | archive | - | rejected option of the feature |
| 009-audio-device-selector-196 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D16 | dropped | - | code no longer has onDeviceFallback (AudioCaptureService, RecordingViewModel) |
| 009-audio-device-selector-197 | archive | - | feature history |
| 009-audio-device-selector-198 | archive | - | feature history |
| 009-audio-device-selector-199 | dropped | - | code no longer has onDeviceFallback (AudioCaptureService, RecordingViewModel) |
| 009-audio-device-selector-200 | dropped | - | code no longer has onDeviceFallback (AudioCaptureService, RecordingViewModel) |
| 009-audio-device-selector-201 | dropped | - | code no longer has onDeviceFallback (AudioCaptureService, RecordingViewModel) |
| 009-audio-device-selector-202 | archive | - | rejected option of the feature |
| 009-audio-device-selector-203 | archive | - | rejected option of the feature |
| 009-audio-device-selector-D17 | archive | - | feature design decision |
| 009-audio-device-selector-204 | archive | - | context of this feature |
| 009-audio-device-selector-205 | archive | - | feature history |
| 009-audio-device-selector-206 | archive | - | context of this feature |
| 009-audio-device-selector-207 | archive | - | feature design decision |
| 009-audio-device-selector-208 | archive | - | feature step |
| 009-audio-device-selector-209 | archive | - | feature step |
| 009-audio-device-selector-210 | archive | - | feature-specific number |
| 009-audio-device-selector-211 | archive | - | feature-level requirement |
| 009-audio-device-selector-212 | archive | - | feature-specific number |
| 009-audio-device-selector-213 | archive | - | feature number: BT switch 5 s budget |
| 009-audio-device-selector-214 | archive | - | feature step |
| 009-audio-device-selector-215 | archive | - | feature step |
| 009-audio-device-selector-216 | archive | - | feature design decision |
| 009-audio-device-selector-217 | archive | - | rejected option of the feature |
| 009-audio-device-selector-218 | archive | - | rejected option of the feature |
| 009-audio-device-selector-219 | archive | - | rejected option of the feature |
| 009-audio-device-selector-220 | archive | - | feature design decision |
| 009-audio-device-selector-221 | archive | - | feature design decision |
| 009-audio-device-selector-222 | archive | - | feature design decision |
| 009-audio-device-selector-223 | archive | - | feature design decision |
| 009-audio-device-selector-224 | archive | - | feature design decision |
| 009-audio-device-selector-225 | archive | - | feature design decision |
| 009-audio-device-selector-226 | archive | - | feature design decision |
| 009-audio-device-selector-227 | archive | - | feature design decision |
| 009-audio-device-selector-228 | dropped | - | superseded composite analysis; code uses sample rate only (CoreAudioDeviceProvider) |
| 009-audio-device-selector-229 | archive | - | feature design decision |
| 009-audio-device-selector-230 | archive | - | feature design decision |
| 009-audio-device-selector-231 | archive | - | feature design decision |
| 009-audio-device-selector-232 | archive | - | feature design decision |
| 009-audio-device-selector-233 | archive | - | feature design decision |
| 009-audio-device-selector-234 | archive | - | feature design decision |
| 009-audio-device-selector-235 | archive | - | feature design decision |
| 009-audio-device-selector-236 | archive | - | feature design decision |
| 009-audio-device-selector-237 | archive | - | feature design decision |
| 009-audio-device-selector-238 | archive | - | feature design decision |
| 009-audio-device-selector-239 | archive | - | feature design decision |
| 009-audio-device-selector-240 | archive | - | feature-specific number |
| 009-audio-device-selector-241 | archive | - | context of this feature |
| 009-audio-device-selector-242 | archive | - | feature number: BT switch 5 s budget |
| 009-audio-device-selector-243 | archive | - | context of this feature |
| 009-audio-device-selector-244 | archive | - | context of this feature |
| 009-audio-device-selector-245 | archive | - | context of this feature |
| 009-audio-device-selector-246 | archive | - | feature detail; bookmarks kept though App Sandbox is off (AppSettings.swift) |
| 009-audio-device-selector-247 | archive | - | feature detail: debug-audio write errors never break recording |
| 009-audio-device-selector-248 | archive | - | context of this feature |
| 009-audio-device-selector-249 | archive | - | context of this feature |
| 009-audio-device-selector-250 | archive | - | context of this feature |
| 010-default-audio-device-001 | archive | - | history of the feature |
| 010-default-audio-device-002 | archive | - | design decision of one feature |
| 010-default-audio-device-003 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-004 | archive | - | design decision of one feature |
| 010-default-audio-device-005 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-006 | rule platform/stack: Swift 5.9 or higher | whole (same as constitution rule); Xcode 15+ is the spec's detail | - |
| 010-default-audio-device-007 | rule platform/stack: SwiftUI and native components only | whole (AVFoundation, CoreAudio are system frameworks) | - |
| 010-default-audio-device-008 | rule platform/stack: approved dependencies | whole; code now from 1.3.0 (project.yml) | - |
| 010-default-audio-device-009 | rule platform/stack: approved dependencies | whole | - |
| 010-default-audio-device-010 | rule platform/storage: settings in UserDefaults or AppStorage | whole (same as constitution rule) | - |
| 010-default-audio-device-011 | agents | whole | tests use XCTest and Swift Testing side by side in VerborraTests/ |
| 010-default-audio-device-012 | rule platform/stack: minimum macOS 15 | whole (same as constitution rule) | - |
| 010-default-audio-device-013 | rule platform/stack: support macOS 15, 26 and higher | whole (same as constitution rule) | - |
| 010-default-audio-device-014 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-015 | archive | - | number of one feature |
| 010-default-audio-device-016 | dropped | - | code has no App Sandbox (entitlements); constitution says no App Sandbox, compensating controls |
| 010-default-audio-device-017 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-018 | archive | - | number of one feature |
| 010-default-audio-device-019 | archive | - | number of one feature |
| 010-default-audio-device-020 | archive | - | number of one feature |
| 010-default-audio-device-021 | dropped | - | Constitution Check gate, Spec Kit process |
| 010-default-audio-device-022 | rule platform/storage: settings in UserDefaults or AppStorage | part: 'no new data' is the feature's own check | - |
| 010-default-audio-device-023 | rule quality/code: code is testable and maintainable | part: audio device protocols and mocks are the feature's detail | - |
| 010-default-audio-device-024 | dropped | - | Constitution Check gate, Spec Kit process |
| 010-default-audio-device-025 | dropped | - | Constitution Check gate, Spec Kit process |
| 010-default-audio-device-026 | archive | - | implementation step of the feature |
| 010-default-audio-device-027 | archive | - | implementation step of the feature |
| 010-default-audio-device-028 | archive | - | implementation step of the feature |
| 010-default-audio-device-029 | archive | - | implementation step of the feature |
| 010-default-audio-device-030 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-031 | archive | - | implementation step of the feature |
| 010-default-audio-device-032 | archive | - | verification finding; code has persistent tests only, no session test (AudioDeviceManagerTests.swift) |
| 010-default-audio-device-033 | archive | - | implementation step of the feature |
| 010-default-audio-device-034 | archive | - | design decision of one feature |
| 010-default-audio-device-035 | archive | - | history of the feature |
| 010-default-audio-device-036 | archive | - | history of the feature |
| 010-default-audio-device-037 | archive | - | history of the feature |
| 010-default-audio-device-038 | archive | - | history of the feature |
| 010-default-audio-device-039 | archive | - | history of the feature |
| 010-default-audio-device-040 | archive | - | history of the feature |
| 010-default-audio-device-041 | archive | - | history of the feature |
| 010-default-audio-device-042 | archive | - | history of the feature |
| 010-default-audio-device-043 | archive | - | history of the feature |
| 010-default-audio-device-044 | archive | - | history of the feature |
| 010-default-audio-device-045 | archive | - | history of the feature |
| 010-default-audio-device-046 | archive | - | design decision of one feature |
| 010-default-audio-device-047 | archive | - | design decision of one feature |
| 010-default-audio-device-048 | archive | - | design decision of one feature |
| 010-default-audio-device-049 | archive | - | implementation step of the feature |
| 010-default-audio-device-050 | archive | - | implementation step of the feature |
| 010-default-audio-device-051 | archive | - | implementation step of the feature |
| 010-default-audio-device-052 | archive | - | implementation step of the feature |
| 010-default-audio-device-053 | archive | - | implementation step of the feature |
| 010-default-audio-device-054 | archive | - | implementation step of the feature |
| 010-default-audio-device-055 | archive | - | implementation step of the feature |
| 010-default-audio-device-056 | archive | - | implementation step of the feature |
| 010-default-audio-device-057 | archive | - | implementation step of the feature |
| 010-default-audio-device-058 | archive | - | implementation step of the feature |
| 010-default-audio-device-059 | archive | - | implementation step of the feature |
| 010-default-audio-device-060 | archive | - | implementation step of the feature |
| 010-default-audio-device-061 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-062 | archive | - | history of the feature |
| 010-default-audio-device-063 | archive | - | history of the feature |
| 010-default-audio-device-064 | archive | - | history of the feature |
| 010-default-audio-device-065 | archive | - | history of the feature |
| 010-default-audio-device-D1 | archive | - | design decision of one feature |
| 010-default-audio-device-066 | archive | - | code location note; code now line 95 (AudioDeviceManager.swift) |
| 010-default-audio-device-067 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-068 | archive | - | design decision of one feature |
| 010-default-audio-device-069 | archive | - | rejected option of the feature |
| 010-default-audio-device-070 | archive | - | rejected option of the feature |
| 010-default-audio-device-D2 | archive | - | design decision of one feature |
| 010-default-audio-device-071 | archive | - | code location note; code now ~line 532-557 (RecordingViewModel.swift) |
| 010-default-audio-device-072 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-073 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-D3 | archive | - | design decision of one feature |
| 010-default-audio-device-074 | archive | - | history of the feature |
| 010-default-audio-device-075 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-076 | archive | - | design decision of one feature |
| 010-default-audio-device-D4 | archive | - | design decision of one feature |
| 010-default-audio-device-077 | archive | - | history of the feature |
| 010-default-audio-device-078 | archive | - | history of the feature |
| 010-default-audio-device-079 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-080 | archive | - | history of the feature |
| 010-default-audio-device-081 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-082 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-083 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-084 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-085 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-086 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-087 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-088 | archive | - | requirement or design detail of one feature |
| 010-default-audio-device-089 | archive | - | assumption of the feature; code now has no MicrophoneSelectorButton |
| 010-default-audio-device-090 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-091 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-092 | archive | - | note about the feature or the codebase at the time |
| 010-default-audio-device-093 | archive | - | note about the feature or the codebase at the time |
| 011-language-ui-rework-001 | archive | - | feature scope |
| 011-language-ui-rework-002 | rule platform/stack: Swift 5.9 or higher | whole | - |
| 011-language-ui-rework-003 | archive | - | dependency snapshot of the feature |
| 011-language-ui-rework-004 | archive | - | storage note of the feature |
| 011-language-ui-rework-005 | archive | - | test framework snapshot |
| 011-language-ui-rework-006 | rule platform/stack: minimum macOS 15 | whole | - |
| 011-language-ui-rework-007 | archive | - | project type note |
| 011-language-ui-rework-008 | rule ui/localization: interface language switches instantly without restart | whole | - |
| 011-language-ui-rework-009 | archive | - | feature scale |
| 011-language-ui-rework-010 | archive | - | feature UI choice (popover tooltips) |
| 011-language-ui-rework-011 | archive | - | feature UI choice (sidebar width) |
| 011-language-ui-rework-012 | rule platform/architecture: MVVM with Observation | whole | - |
| 011-language-ui-rework-013 | rule platform/stack: minimal dependencies | part: "no new dependencies" is this feature's claim | - |
| 011-language-ui-rework-014 | rule quality/code: unit tests for business logic | part: names the localizedDisplayName tests | - |
| 011-language-ui-rework-015 | archive | - | feature logging note |
| 011-language-ui-rework-016 | archive | - | feature history |
| 011-language-ui-rework-017 | archive | - | feature structure decision |
| 011-language-ui-rework-018 | archive | - | feature UI detail |
| 011-language-ui-rework-019 | archive | - | feature UI detail |
| 011-language-ui-rework-020 | archive | - | feature detail; code now 240 (SettingsView.swift) |
| 011-language-ui-rework-021 | archive | - | feature detail; code now 240 (SettingsView.swift) |
| 011-language-ui-rework-022 | archive | - | feature work order |
| 011-language-ui-rework-D1 | archive | - | feature design (localizedDisplayName); standard kept as rule (see 048) |
| 011-language-ui-rework-023 | archive | - | feature design detail |
| 011-language-ui-rework-024 | archive | - | feature string count |
| 011-language-ui-rework-025 | archive | - | rejected option of D1 |
| 011-language-ui-rework-026 | archive | - | rejected option of D1 |
| 011-language-ui-rework-D2 | archive | - | feature relabel decision |
| 011-language-ui-rework-027 | archive | - | feature relabel detail (keep localization keys) |
| 011-language-ui-rework-028 | archive | - | rejected option of D2 |
| 011-language-ui-rework-D3 | archive | - | feature UI choice (tooltips) |
| 011-language-ui-rework-029 | archive | - | feature string count |
| 011-language-ui-rework-030 | archive | - | rationale of D3 |
| 011-language-ui-rework-031 | archive | - | rejected option of D3 |
| 011-language-ui-rework-032 | archive | - | rejected option of D3 |
| 011-language-ui-rework-D4 | archive | - | feature detail; code uses own GlobalShortcut joined by spaces (GlobalShortcut.swift) |
| 011-language-ui-rework-033 | archive | - | feature detail; code maps modifiers manually (GlobalShortcut.swift) |
| 011-language-ui-rework-034 | archive | - | alternative not taken |
| 011-language-ui-rework-D5 | archive | - | feature UI change |
| 011-language-ui-rework-035 | archive | - | feature hotkey detail |
| 011-language-ui-rework-036 | archive | - | feature detail; keyCode 20 now used for cyclePrompt (RecordingViewModel.swift) |
| 011-language-ui-rework-037 | archive | - | feature design note |
| 011-language-ui-rework-038 | archive | - | feature note |
| 011-language-ui-rework-039 | archive | - | feature change list |
| 011-language-ui-rework-040 | archive | - | feature change list |
| 011-language-ui-rework-041 | archive | - | feature change list |
| 011-language-ui-rework-042 | archive | - | feature change list |
| 011-language-ui-rework-043 | archive | - | feature change list |
| 011-language-ui-rework-044 | archive | - | feature change list |
| 011-language-ui-rework-045 | archive | - | feature UI detail (Start-Stop button) |
| 011-language-ui-rework-046 | rule ui/texts: shortcut modifiers are shown as symbols separated by spaces | whole | - |
| 011-language-ui-rework-047 | rule ui/texts: no plus sign in shortcut display | whole | - |
| 011-language-ui-rework-048 | rule ui/localization: language names are shown in the interface language | whole | - |
| 011-language-ui-rework-049 | archive | - | feature exception (interface language selector keeps native names) |
| 011-language-ui-rework-050 | archive | - | feature tooltip text requirement |
| 011-language-ui-rework-051 | rule ui/localization: every language has a name in each interface language | whole | - |
| 011-language-ui-rework-052 | archive | - | feature entity description |
| 011-language-ui-rework-053 | archive | - | feature entity description |
| 011-language-ui-rework-054 | archive | - | feature entity description |
| 011-language-ui-rework-055 | archive | - | feature entity description |
| 011-language-ui-rework-056 | archive | - | feature assumption |
| 011-language-ui-rework-057 | archive | - | feature assumption (10 languages) |
| 011-language-ui-rework-058 | rule ui/localization: interface languages are English and Russian | whole | - |
| 011-language-ui-rework-059 | archive | - | feature assumption (tooltip format) |
| 012-vocabularies-001 | archive | - | context of this feature |
| 012-vocabularies-002 | archive | - | feature design decision |
| 012-vocabularies-003 | archive | - | context of this feature |
| 012-vocabularies-004 | archive | - | feature design decision |
| 012-vocabularies-005 | archive | - | feature detail; code now SystemPromptBuilder.build (PromptEnhancer.swift) |
| 012-vocabularies-006 | archive | - | feature design decision |
| 012-vocabularies-007 | rule platform/stack: Swift 5.9 or higher | whole (same as C) | - |
| 012-vocabularies-008 | archive | - | dependency snapshot of the feature; versions live in project.yml |
| 012-vocabularies-009 | archive | - | context of this feature |
| 012-vocabularies-010 | archive | - | context of this feature |
| 012-vocabularies-011 | rule platform/stack: minimum macOS 15 | whole (same as C) | - |
| 012-vocabularies-012 | archive | - | context of this feature |
| 012-vocabularies-013 | archive | - | feature-specific number |
| 012-vocabularies-014 | archive | - | feature-specific number |
| 012-vocabularies-015 | rule platform/storage: no external databases | whole (same as C) | - |
| 012-vocabularies-016 | rule platform/storage: API key in Keychain | whole (same as C) | - |
| 012-vocabularies-017 | archive | - | feature-specific number |
| 012-vocabularies-018 | dropped | - | Spec Kit process (Constitution Check) |
| 012-vocabularies-019 | archive | - | feature detail; code now HStack + trailing transition, no .inspector (VocabulariesSettingsTab.swift) |
| 012-vocabularies-020 | rule platform/architecture: MVVM with Observation | whole (same as C); also restates Swift only and URLSession with async/await | - |
| 012-vocabularies-021 | archive | - | feature's data classification (vocabulary/preferences not secret); API key untouched |
| 012-vocabularies-022 | rule quality/code: unit tests for business logic | whole (same as C); tested type names are feature detail | - |
| 012-vocabularies-023 | rule logging/sinks: one logger category per module | whole; .vocabulary category name is feature detail | - |
| 012-vocabularies-024 | archive | - | context of this feature |
| 012-vocabularies-025 | archive | - | feature detail; code now HStack + trailing transition, no .inspector (VocabulariesSettingsTab.swift) |
| 012-vocabularies-026 | archive | - | feature history |
| 012-vocabularies-027 | archive | - | feature design decision |
| 012-vocabularies-028 | archive | - | feature design decision |
| 012-vocabularies-029 | archive | - | feature design decision |
| 012-vocabularies-030 | archive | - | feature design decision |
| 012-vocabularies-031 | archive | - | feature design decision |
| 012-vocabularies-032 | archive | - | feature detail; code now ## Response Language Override (PromptEnhancer.swift) |
| 012-vocabularies-033 | archive | - | feature detail; code now base, PP, Vocabulary, Response Instruction, Language Override (PromptEnhancer.swift) |
| 012-vocabularies-D1 | archive | - | feature design decision |
| 012-vocabularies-034 | rule platform/storage: app data as JSON files in Application Support with atomic writes | whole; evidence that PromptsStore and VocabularyStore share the pattern | - |
| 012-vocabularies-035 | rule platform/storage: app data as JSON files in Application Support with atomic writes | whole | - |
| 012-vocabularies-036 | archive | - | feature design decision |
| 012-vocabularies-037 | rule platform/storage: no external databases | whole (same as C) | - |
| 012-vocabularies-038 | rule platform/storage: app data as JSON files in Application Support with atomic writes | only the part: UserDefaults for scalars and small settings, not object arrays | - |
| 012-vocabularies-039 | archive | - | rejected option of the feature |
| 012-vocabularies-040 | archive | - | rejected option of the feature |
| 012-vocabularies-041 | archive | - | rejected option of the feature |
| 012-vocabularies-D2 | archive | - | feature design decision |
| 012-vocabularies-042 | archive | - | feature design decision |
| 012-vocabularies-043 | archive | - | feature design decision |
| 012-vocabularies-044 | archive | - | feature design decision |
| 012-vocabularies-045 | archive | - | feature-specific number |
| 012-vocabularies-046 | archive | - | rejected option of the feature |
| 012-vocabularies-047 | archive | - | rejected option of the feature |
| 012-vocabularies-D3 | archive | - | feature detail; code now SystemPromptBuilder.build (PromptEnhancer.swift) |
| 012-vocabularies-048 | archive | - | feature detail; code now SystemPromptBuilder.build (PromptEnhancer.swift) |
| 012-vocabularies-049 | archive | - | feature detail; code now SystemPromptBuilder.build (PromptEnhancer.swift) |
| 012-vocabularies-050 | archive | - | feature history |
| 012-vocabularies-051 | archive | - | feature-level requirement |
| 012-vocabularies-052 | archive | - | rejected option of the feature |
| 012-vocabularies-053 | archive | - | rejected option of the feature |
| 012-vocabularies-054 | archive | - | rejected option of the feature |
| 012-vocabularies-D4 | dropped | - | replaced by spec 014; services take a built systemPrompt, RecordingViewModel calls SystemPromptBuilder |
| 012-vocabularies-055 | dropped | - | replaced by spec 014; services take a built systemPrompt, RecordingViewModel calls SystemPromptBuilder |
| 012-vocabularies-056 | archive | - | feature design decision |
| 012-vocabularies-057 | archive | - | feature design decision |
| 012-vocabularies-058 | archive | - | rejected option of the feature |
| 012-vocabularies-059 | archive | - | rejected option of the feature |
| 012-vocabularies-D5 | dropped | - | replaced by the side drawer (D9); no .sheet editor in code |
| 012-vocabularies-060 | dropped | - | replaced by the side drawer (D9); no .sheet editor in code |
| 012-vocabularies-061 | archive | - | feature detail; code now Apply/Delete buttons (VocabularyEditorDrawer.swift) |
| 012-vocabularies-062 | archive | - | feature design decision |
| 012-vocabularies-063 | archive | - | rejected option of the feature |
| 012-vocabularies-064 | archive | - | rejected option of the feature |
| 012-vocabularies-065 | archive | - | rejected option of the feature |
| 012-vocabularies-D6 | archive | - | feature design decision |
| 012-vocabularies-066 | archive | - | context of this feature |
| 012-vocabularies-067 | archive | - | feature design decision |
| 012-vocabularies-068 | archive | - | feature design decision |
| 012-vocabularies-069 | archive | - | feature design decision |
| 012-vocabularies-070 | archive | - | rejected option of the feature |
| 012-vocabularies-071 | archive | - | rejected option of the feature |
| 012-vocabularies-D7 | archive | - | feature design decision |
| 012-vocabularies-072 | archive | - | context of this feature |
| 012-vocabularies-073 | archive | - | feature design decision |
| 012-vocabularies-074 | rule logging/levels: INFO mode content | whole (same as C); vocabulary events are examples | - |
| 012-vocabularies-075 | rule logging/levels: DEBUG mode content | whole (same as C); vocabulary details are examples | - |
| 012-vocabularies-076 | rule logging/sinks: one logger category per module | whole; logging Personal Preferences under .vocabulary is feature detail | - |
| 012-vocabularies-077 | archive | - | rejected option of the feature |
| 012-vocabularies-078 | archive | - | rejected option of the feature |
| 012-vocabularies-D8 | archive | - | feature design decision |
| 012-vocabularies-079 | archive | - | feature design decision |
| 012-vocabularies-080 | archive | - | feature-specific number |
| 012-vocabularies-081 | archive | - | feature-level requirement |
| 012-vocabularies-082 | archive | - | rejected option of the feature |
| 012-vocabularies-083 | archive | - | rejected option of the feature |
| 012-vocabularies-D9 | archive | - | feature detail; code now HStack + trailing transition, no .inspector (VocabulariesSettingsTab.swift) |
| 012-vocabularies-084 | archive | - | feature detail; code now HStack + trailing transition, no .inspector (VocabulariesSettingsTab.swift) |
| 012-vocabularies-085 | archive | - | feature design decision |
| 012-vocabularies-086 | archive | - | feature design decision |
| 012-vocabularies-087 | archive | - | feature design decision |
| 012-vocabularies-088 | archive | - | rejected option of the feature |
| 012-vocabularies-089 | archive | - | rejected option of the feature |
| 012-vocabularies-090 | archive | - | rejected option of the feature |
| 012-vocabularies-D10 | archive | - | feature design decision |
| 012-vocabularies-091 | rule prompts/system-prompts: each prompt section opens with a MUST instruction | whole; code writes it as [MUST] prefix | - |
| 012-vocabularies-092 | archive | - | feature design decision |
| 012-vocabularies-093 | archive | - | feature design decision |
| 012-vocabularies-094 | archive | - | feature detail; code now base, PP, Vocabulary, Response Instruction, Language Override (PromptEnhancer.swift) |
| 012-vocabularies-095 | archive | - | rejected option of the feature |
| 012-vocabularies-096 | archive | - | rejected option of the feature |
| 012-vocabularies-097 | rule prompts/system-prompts: RFC 2119 obligation keywords in prompt instructions | whole | - |
| 012-vocabularies-098 | rule prompts/system-prompts: RFC 2119 obligation keywords in prompt instructions | whole | - |
| 012-vocabularies-099 | rule prompts/system-prompts: RFC 2119 obligation keywords in prompt instructions | whole | - |
| 012-vocabularies-100 | rule prompts/system-prompts: each prompt section starts with a level-2 Markdown heading | whole | - |
| 012-vocabularies-101 | rule prompts/system-prompts: each prompt section opens with a MUST instruction | whole; code writes it as [MUST] prefix | - |
| 012-vocabularies-102 | rule prompts/system-prompts: directive prompt style without ALL CAPS or bribes | whole | - |
| 012-vocabularies-103 | archive | - | feature-level requirement |
| 012-vocabularies-104 | archive | - | feature-level requirement |
| 012-vocabularies-105 | archive | - | feature-level requirement |
| 012-vocabularies-106 | archive | - | feature-level requirement |
| 012-vocabularies-107 | archive | - | feature-level requirement |
| 012-vocabularies-108 | archive | - | feature-level requirement |
| 012-vocabularies-109 | archive | - | feature-level requirement |
| 012-vocabularies-110 | archive | - | feature-level requirement |
| 012-vocabularies-111 | archive | - | feature-level requirement |
| 012-vocabularies-112 | archive | - | feature-level requirement |
| 012-vocabularies-113 | archive | - | feature detail; code now base, PP, Vocabulary, Response Instruction, Language Override (PromptEnhancer.swift) |
| 012-vocabularies-114 | archive | - | feature detail; code now base, PP, Vocabulary, Response Instruction, Language Override (PromptEnhancer.swift) |
| 012-vocabularies-115 | archive | - | feature-level requirement |
| 012-vocabularies-116 | archive | - | feature detail; code now ## Response Language Override (PromptEnhancer.swift) |
| 012-vocabularies-117 | archive | - | feature-level requirement |
| 012-vocabularies-118 | archive | - | feature-level requirement |
| 012-vocabularies-119 | archive | - | feature-level requirement |
| 012-vocabularies-120 | archive | - | feature-level requirement |
| 012-vocabularies-121 | archive | - | feature design decision |
| 012-vocabularies-122 | archive | - | feature design decision |
| 012-vocabularies-123 | archive | - | feature design decision |
| 012-vocabularies-124 | rule prompts/system-prompts: each prompt section opens with a MUST instruction | whole; Vocabulary/Preferences named as examples | - |
| 012-vocabularies-125 | rule prompts/system-prompts: RFC 2119 obligation keywords in prompt instructions | whole; heading and style parts also in sibling prompt rules | - |
| 012-vocabularies-126 | archive | - | feature-specific number |
| 012-vocabularies-127 | archive | - | feature-level requirement |
| 012-vocabularies-128 | archive | - | feature design decision |
| 012-vocabularies-129 | archive | - | feature design decision |
| 012-vocabularies-130 | archive | - | feature detail; code now Apply/Delete buttons (VocabularyEditorDrawer.swift) |
| 013-dictation-flow-rework-001 | archive | - | history of the feature |
| 013-dictation-flow-rework-002 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-003 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-004 | dropped | - | replaced by spec 014: examples removed, positive [MUST] instead (PromptEnhancer.swift) |
| 013-dictation-flow-rework-005 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-006 | rule prompts/system-prompts: exactly one Response Instruction on the first voice turn only | part: only the no-injection-after-first-turn case | - |
| 013-dictation-flow-rework-007 | rule prompts/system-prompts: continuation turns use a minimal chat-mode system prompt | whole | - |
| 013-dictation-flow-rework-008 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-009 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-010 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-011 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-012 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-013 | archive | - | feature detail; code now currentDataVersion = 4 (PromptsStore.swift) |
| 013-dictation-flow-rework-014 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-015 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-016 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-017 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-018 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-019 | rule platform/stack: minimal dependencies | whole (same as constitution rule) | - |
| 013-dictation-flow-rework-020 | rule quality/code: unit tests for business logic | part: per-FR coverage is this feature's detail | - |
| 013-dictation-flow-rework-021 | rule platform/stack: Swift 5.9 or higher | whole (same as C-019); Xcode 15+ goes to agents | - |
| 013-dictation-flow-rework-022 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-023 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-024 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-025 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-026 | rule platform/storage: app data as JSON files in Application Support with atomic writes | part: file is prompts.json, not system_prompts.json (PromptsStore.swift) | - |
| 013-dictation-flow-rework-027 | rule platform/storage: versioned forward-only prompt data migrations | part: only the promptsDataVersion key; the rest is feature detail | - |
| 013-dictation-flow-rework-028 | rule quality/code: tests use XCTest or Swift Testing | part: test names are feature detail | - |
| 013-dictation-flow-rework-029 | rule platform/stack: support macOS 15, 26 and higher | whole (same as constitution rule) | - |
| 013-dictation-flow-rework-030 | rule platform/architecture: MVVM with Observation | whole (same as C-021) | - |
| 013-dictation-flow-rework-031 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-032 | archive | - | success criterion of 013 |
| 013-dictation-flow-rework-033 | rule platform/stack: Swift only | whole (same as constitution rule) | - |
| 013-dictation-flow-rework-034 | rule platform/architecture: MVVM with Observation | whole (same as C-021) | - |
| 013-dictation-flow-rework-035 | rule platform/storage: API key in Keychain | whole (same as constitution rule) | - |
| 013-dictation-flow-rework-036 | rule platform/stack: minimal dependencies | whole (same as constitution rule) | - |
| 013-dictation-flow-rework-037 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-038 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-039 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-040 | dropped | - | Spec Kit process: Constitution Check gate |
| 013-dictation-flow-rework-041 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-042 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-043 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-044 | rule platform/storage: no external databases | part: no-new-screens half is feature scope | - |
| 013-dictation-flow-rework-045 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-046 | rule security/privacy: chat history in memory only, deleted on window close | part: 'transit to OpenAI as before' is the same as C-037 | - |
| 013-dictation-flow-rework-047 | rule logging/sinks: private values in os_log | whole (same as C-106); code breaks it | - |
| 013-dictation-flow-rework-048 | rule quality/code: unit tests for business logic | part: per-FR coverage is this feature's detail | - |
| 013-dictation-flow-rework-049 | rule quality/code: every PR passes SwiftLint | whole (same as C-067) | - |
| 013-dictation-flow-rework-050 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-051 | rule logging/levels: DEBUG mode content | part: the field list is feature detail | - |
| 013-dictation-flow-rework-052 | rule logging/sinks: private values in os_log | whole (same as constitution rule); code conflicts, see report | - |
| 013-dictation-flow-rework-053 | dropped | - | Spec Kit process (Constitution Check result) |
| 013-dictation-flow-rework-054 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-055 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-056 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-057 | archive | - | feature detail; code now currentDataVersion = 4 (PromptsStore.swift) |
| 013-dictation-flow-rework-058 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-059 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-060 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-061 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-062 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-063 | archive | - | process note of the feature |
| 013-dictation-flow-rework-064 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-065 | dropped | - | Spec Kit process (/speckit.clarify history) |
| 013-dictation-flow-rework-D1 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-066 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-067 | rule platform/storage: versioned forward-only prompt data migrations | part: version kept in UserDefaults promptsDataVersion | - |
| 013-dictation-flow-rework-068 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-069 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-070 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-071 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D2 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-072 | archive | - | feature detail; first-turn flag in RecordingViewModel |
| 013-dictation-flow-rework-073 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-074 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-075 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-076 | archive | - | process note of the feature |
| 013-dictation-flow-rework-077 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-078 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-079 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-080 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-081 | dropped | - | replaced by spec 014: [MUST] only, no MUST NOT (PromptEnhancer.swift) |
| 013-dictation-flow-rework-082 | dropped | - | replaced by spec 014: example/counter-example removed (PromptEnhancer.swift) |
| 013-dictation-flow-rework-083 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-084 | dropped | - | replaced by spec 014: directives English only, no locale tables (PromptEnhancer.swift) |
| 013-dictation-flow-rework-085 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-086 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-087 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-088 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-089 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D3 | archive | - | feature detail; first-turn flag in RecordingViewModel |
| 013-dictation-flow-rework-090 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-091 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-092 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-093 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-094 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-095 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D4 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-096 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-097 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-098 | archive | - | process note of the feature |
| 013-dictation-flow-rework-099 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-100 | archive | - | process note of the feature |
| 013-dictation-flow-rework-101 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-102 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-103 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-104 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D5 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-105 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-106 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-107 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-108 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-109 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-110 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-111 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-112 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-113 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-114 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-115 | dropped | - | replaced by spec 014: toggle user-settable on read-only prompts (SettingsView.swift) |
| 013-dictation-flow-rework-116 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-117 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-118 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-119 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-120 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-121 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-122 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D6 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-123 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-124 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-125 | dropped | - | replaced by spec 014: SystemPromptBuilder.build assembles the prompt |
| 013-dictation-flow-rework-126 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-127 | archive | - | history of the feature |
| 013-dictation-flow-rework-128 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-129 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-130 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-131 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-132 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D7 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-133 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-134 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-135 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-136 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-137 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D8 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-138 | dropped | - | replaced by spec 014: toggle user-settable on read-only prompts (SettingsView.swift) |
| 013-dictation-flow-rework-139 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-140 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-141 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-142 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-143 | rule ui/localization: UI strings live in String Catalogs | whole | - |
| 013-dictation-flow-rework-144 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-145 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-146 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D9 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-147 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-148 | archive | - | feature detail; code now v4 migration logs only language (PromptsStore.swift) |
| 013-dictation-flow-rework-149 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-150 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-151 | rule logging/levels: INFO mode content | part: message and transcription text never at INFO | - |
| 013-dictation-flow-rework-152 | rule logging/sinks: private values in os_log | whole (same as C-106); code breaks it | - |
| 013-dictation-flow-rework-153 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-D10 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-154 | archive | - | process note of the feature |
| 013-dictation-flow-rework-155 | archive | - | process note of the feature |
| 013-dictation-flow-rework-156 | archive | - | process note of the feature |
| 013-dictation-flow-rework-157 | archive | - | process note of the feature |
| 013-dictation-flow-rework-158 | archive | - | test of the feature |
| 013-dictation-flow-rework-159 | archive | - | process note of the feature |
| 013-dictation-flow-rework-160 | archive | - | process note of the feature |
| 013-dictation-flow-rework-161 | archive | - | process note of the feature |
| 013-dictation-flow-rework-162 | archive | - | process note of the feature |
| 013-dictation-flow-rework-163 | rule quality/code: network behind protocols | whole (same as C-065) | - |
| 013-dictation-flow-rework-D11 | rule platform/storage: versioned forward-only prompt data migrations | part: forward-only, rollback-safe | - |
| 013-dictation-flow-rework-164 | rule platform/storage: missing stored fields decode to defaults | part: the rollback note is feature detail | - |
| 013-dictation-flow-rework-165 | archive | - | rollback note of the feature |
| 013-dictation-flow-rework-166 | rule platform/storage: versioned forward-only prompt data migrations | part: forward-only, rollback-safe | - |
| 013-dictation-flow-rework-D12 | rule prompts/system-prompts: continuation turns use a minimal chat-mode system prompt | whole | - |
| 013-dictation-flow-rework-167 | archive | - | rationale of feature decision R-012 |
| 013-dictation-flow-rework-168 | rule prompts/system-prompts: continuation turns use a minimal chat-mode system prompt | part: rationale (language pin, history kept) | - |
| 013-dictation-flow-rework-169 | rule prompts/system-prompts: continuation turns use a minimal chat-mode system prompt | part: rationale (language pin, history kept) | - |
| 013-dictation-flow-rework-170 | rule prompts/system-prompts: continuation turns use a minimal chat-mode system prompt | part: rationale (language pin, history kept) | - |
| 013-dictation-flow-rework-171 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-172 | archive | - | rejected option of feature decision R-012 |
| 013-dictation-flow-rework-173 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-174 | archive | - | history of the feature |
| 013-dictation-flow-rework-175 | archive | - | history of the feature |
| 013-dictation-flow-rework-176 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-177 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-178 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-179 | dropped | - | replaced by spec 014: toggle user-settable on read-only prompts (SettingsView.swift) |
| 013-dictation-flow-rework-180 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-181 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-182 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-183 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-184 | dropped | - | replaced by spec 014: Response Instruction is English-only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-185 | rule prompts/system-prompts: continuation turns use a minimal chat-mode system prompt | whole | - |
| 013-dictation-flow-rework-186 | rule prompts/system-prompts: continuation turns use a minimal chat-mode system prompt | whole | - |
| 013-dictation-flow-rework-187 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-188 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-189 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-190 | archive | - | history of the feature |
| 013-dictation-flow-rework-191 | dropped | - | replaced by spec 014: SystemPromptBuilder, ## Response Instruction, English [MUST] only (PromptEnhancer.swift) |
| 013-dictation-flow-rework-192 | dropped | - | replaced by spec 014: [MUST] Never instead of MUST NOT (PromptEnhancer.swift) |
| 013-dictation-flow-rework-193 | dropped | - | replaced by spec 014: examples removed, positive [MUST] instead (PromptEnhancer.swift) |
| 013-dictation-flow-rework-194 | dropped | - | replaced by spec 014: examples removed, positive [MUST] instead (PromptEnhancer.swift) |
| 013-dictation-flow-rework-195 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-196 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-197 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-198 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-199 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-200 | rule ui/localization: UI strings live in String Catalogs | whole | - |
| 013-dictation-flow-rework-201 | rule platform/storage: missing stored fields decode to defaults | whole | - |
| 013-dictation-flow-rework-202 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-203 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-204 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-205 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-206 | archive | - | out of scope note of the feature |
| 013-dictation-flow-rework-207 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-208 | archive | - | feature detail of spec 013 |
| 013-dictation-flow-rework-209 | archive | - | feature detail of spec 013 |
| 014-voice-level-and-language-001 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-002 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-003 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-004 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-005 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-006 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-007 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-008 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-009 | archive | - | feature detail; code now initialSize 800x200 (OverlayPanel.swift) |
| 014-voice-level-and-language-010 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-011 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-012 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-013 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-014 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-015 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-016 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-017 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-018 | rule prompts/system-prompts: assemble every system prompt in SystemPromptBuilder.build | whole | - |
| 014-voice-level-and-language-019 | agents | whole: SystemPromptBuilder and directive enums live in Verborra/Services/PromptEnhancer.swift (legacy file name) | - |
| 014-voice-level-and-language-020 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-021 | rule prompts/system-prompts: assemble every system prompt in SystemPromptBuilder.build | part: the list of code paths is feature detail | - |
| 014-voice-level-and-language-022 | rule prompts/system-prompts: fixed section order | whole | - |
| 014-voice-level-and-language-023 | rule prompts/system-prompts: formatting services send the assembled prompt unchanged | whole | - |
| 014-voice-level-and-language-024 | rule prompts/system-prompts: directives in English with the target language name interpolated | whole | - |
| 014-voice-level-and-language-025 | rule prompts/system-prompts: [MUST] only, never [MUST NOT] | whole | - |
| 014-voice-level-and-language-026 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-027 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-028 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-029 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-030 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-031 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-032 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-033 | archive | - | process note of the feature |
| 014-voice-level-and-language-034 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-035 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-036 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-037 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-038 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-039 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-040 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-041 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-042 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-043 | archive | - | feature detail; code now English directive with interpolated name (PromptEnhancer.swift) |
| 014-voice-level-and-language-044 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-045 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-046 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-047 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-048 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-049 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-050 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-051 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-052 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-053 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-054 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-055 | archive | - | history of the feature |
| 014-voice-level-and-language-056 | rule prompts/system-prompts: answer mode keeps only the output-language bullet | whole | - |
| 014-voice-level-and-language-057 | rule prompts/system-prompts: answer mode keeps only the output-language bullet | whole | - |
| 014-voice-level-and-language-058 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-059 | rule prompts/system-prompts: exactly one Response Instruction on the first voice turn only | whole | - |
| 014-voice-level-and-language-060 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-061 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-062 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-063 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-064 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-065 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-066 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-067 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-068 | archive | - | history of the feature |
| 014-voice-level-and-language-069 | archive | - | history of the feature |
| 014-voice-level-and-language-070 | archive | - | history of the feature |
| 014-voice-level-and-language-071 | limits: openai-error-body-log-cap | whole (2000 chars) | - |
| 014-voice-level-and-language-072 | limits: streaming-error-body-log-cap | whole (4000 chars) | - |
| 014-voice-level-and-language-073 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-074 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-075 | rule integrations/openai: omit temperature for models that do not support it | whole | - |
| 014-voice-level-and-language-076 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-077 | archive | - | feature detail; code now default gpt-6-luna (LLMModel.swift) |
| 014-voice-level-and-language-078 | archive | - | feature detail; code now migrates implicit legacy default gpt-5.1 (LLMModel.swift, spec 015) |
| 014-voice-level-and-language-079 | archive | - | feature detail; code now catalog of spec 015 (LLMModel.swift) |
| 014-voice-level-and-language-080 | archive | - | feature detail; code now catalog of spec 015 (LLMModel.swift) |
| 014-voice-level-and-language-081 | rule integrations/openai: adding a model updates every per-model table | part: the list of tables now also has reasoningEffort (spec 015) | - |
| 014-voice-level-and-language-082 | rule platform/storage: unknown stored model falls back to default | whole | - |
| 014-voice-level-and-language-083 | rule integrations/openai: retry only on 429 and 5xx | whole | - |
| 014-voice-level-and-language-084 | archive | - | fixed later; code now rethrows 4xx without retry (FormattingService.swift) |
| 014-voice-level-and-language-085 | archive | - | history of the feature |
| 014-voice-level-and-language-086 | dropped | - | Spec Kit process (/speckit.tasks) |
| 014-voice-level-and-language-D1 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-087 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-088 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-089 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-090 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-091 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-092 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-093 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-D2 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-094 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-095 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-096 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-097 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-098 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-D3 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-099 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-100 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-101 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-102 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-103 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-104 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-D4 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-105 | archive | - | feature detail; code now [MUST] bullets in Response Language Override (PromptEnhancer.swift) |
| 014-voice-level-and-language-106 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-107 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-108 | archive | - | feature detail; code now English directive with interpolated name (PromptEnhancer.swift) |
| 014-voice-level-and-language-109 | archive | - | feature detail; code now English directive with interpolated name (PromptEnhancer.swift) |
| 014-voice-level-and-language-110 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-D5 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-111 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-112 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-113 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-114 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-115 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-116 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-117 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-118 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-D6 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-119 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-120 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-121 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-122 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-123 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-124 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-125 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-126 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-127 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-128 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-129 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-130 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-131 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-132 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-133 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-134 | archive | - | history of the feature |
| 014-voice-level-and-language-135 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-136 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-137 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-138 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-139 | rule prompts/system-prompts: no post-hoc language detection or retry | whole | - |
| 014-voice-level-and-language-140 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-141 | archive | - | feature detail; code now continuation gets language-only override (ChatSession.swift) |
| 014-voice-level-and-language-142 | archive | - | feature detail; code now continuation gets language-only override (ChatSession.swift) |
| 014-voice-level-and-language-143 | archive | - | feature detail; code now continuation gets language-only override (ChatSession.swift) |
| 014-voice-level-and-language-144 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-145 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-146 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-147 | archive | - | history of the feature |
| 014-voice-level-and-language-148 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-149 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-150 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-151 | archive | - | history of the feature |
| 014-voice-level-and-language-152 | rule prompts/system-prompts: directives in English with the target language name interpolated | part: the rationale | - |
| 014-voice-level-and-language-153 | rule prompts/system-prompts: directives in English with the target language name interpolated | whole | - |
| 014-voice-level-and-language-154 | rule prompts/system-prompts: base prompt always English | whole | - |
| 014-voice-level-and-language-155 | archive | - | history of the feature |
| 014-voice-level-and-language-156 | rule prompts/system-prompts: Response Language Override always last | whole | - |
| 014-voice-level-and-language-157 | rule prompts/system-prompts: [MUST] only, never [MUST NOT] | whole | - |
| 014-voice-level-and-language-158 | rule prompts/system-prompts: [MUST] only, never [MUST NOT] | part: the list of sections it applies to | - |
| 014-voice-level-and-language-159 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-160 | archive | - | feature detail; code now four [MUST] lines (PromptEnhancer.swift) |
| 014-voice-level-and-language-161 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-162 | rule prompts/system-prompts: base prompt always English | whole | - |
| 014-voice-level-and-language-163 | rule prompts/system-prompts: fixed section order | part: section 2 of the order | - |
| 014-voice-level-and-language-164 | rule prompts/system-prompts: fixed section order | part: section 3 of the order | - |
| 014-voice-level-and-language-165 | rule prompts/system-prompts: fixed section order | part: section 4 of the order | - |
| 014-voice-level-and-language-166 | rule prompts/system-prompts: Response Language Override always last | whole | - |
| 014-voice-level-and-language-167 | rule prompts/system-prompts: assemble every system prompt in SystemPromptBuilder.build | part: the order itself is its own rule | - |
| 014-voice-level-and-language-168 | rule prompts/system-prompts: assemble every system prompt in SystemPromptBuilder.build | whole | - |
| 014-voice-level-and-language-169 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-170 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-171 | rule prompts/system-prompts: formatting services send the assembled prompt unchanged | whole | - |
| 014-voice-level-and-language-172 | rule prompts/system-prompts: assemble every system prompt in SystemPromptBuilder.build | part: caller details are feature detail | - |
| 014-voice-level-and-language-173 | limits: system-prompt-log-cap | whole (4000 chars) | - |
| 014-voice-level-and-language-174 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-175 | dropped | - | gpt-4.1-nano removed from the catalog (LLMModel.swift) |
| 014-voice-level-and-language-176 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-177 | archive | - | history of the feature |
| 014-voice-level-and-language-178 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-179 | archive | - | history of the feature |
| 014-voice-level-and-language-180 | rule prompts/system-prompts: answer mode keeps only the output-language bullet | whole | - |
| 014-voice-level-and-language-181 | rule prompts/system-prompts: answer mode keeps only the output-language bullet | whole | - |
| 014-voice-level-and-language-182 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-183 | rule prompts/system-prompts: exactly one Response Instruction on the first voice turn only | whole | - |
| 014-voice-level-and-language-184 | rule prompts/system-prompts: exactly one Response Instruction on the first voice turn only | part: continuation turns get none | - |
| 014-voice-level-and-language-185 | archive | - | history of the feature |
| 014-voice-level-and-language-186 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-187 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-188 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-189 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-190 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-191 | archive | - | history of the feature |
| 014-voice-level-and-language-192 | archive | - | feature detail; code now catalog of spec 015 (LLMModel.swift) |
| 014-voice-level-and-language-193 | rule integrations/openai: omit temperature for models that do not support it | whole | - |
| 014-voice-level-and-language-194 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-195 | archive | - | history of the feature |
| 014-voice-level-and-language-196 | rule logging/implementation: log the OpenAI error body on every non-200, capped | whole | - |
| 014-voice-level-and-language-197 | limits: openai-error-body-log-cap | whole (2000 chars) | - |
| 014-voice-level-and-language-198 | limits: streaming-error-body-log-cap | whole (4000 chars) | - |
| 014-voice-level-and-language-199 | dropped | - | gpt-5.1 removed from the catalog (LLMModel.swift) |
| 014-voice-level-and-language-200 | archive | - | feature detail; code now default gpt-6-luna (LLMModel.swift) |
| 014-voice-level-and-language-201 | archive | - | feature detail; code now migrates implicit legacy default gpt-5.1 (LLMModel.swift, spec 015) |
| 014-voice-level-and-language-202 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-203 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-204 | archive | - | feature detail of spec 014 |
| 014-voice-level-and-language-205 | archive | - | feature detail; code now catalog of spec 015 (LLMModel.swift) |
| 014-voice-level-and-language-206 | rule platform/storage: unknown stored model falls back to default | part: the default is now gpt-6-luna (LLMModel.swift), not gpt51 | - |
| 014-voice-level-and-language-207 | archive | - | feature detail; code now catalog of spec 015 (LLMModel.swift) |
| 014-voice-level-and-language-208 | archive | - | process note of the feature |
| 014-voice-level-and-language-209 | archive | - | fixed later; code now rethrows 4xx without retry (FormattingService.swift) |
| 014-voice-level-and-language-210 | archive | - | fixed later; code now rethrows 4xx without retry (FormattingService.swift) |
| 014-voice-level-and-language-211 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-212 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-213 | dropped | - | Spec Kit process (verification levels) |
| 014-voice-level-and-language-214 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-215 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-216 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-217 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-218 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-219 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-220 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-221 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-222 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-223 | archive | - | verification finding of 014 |
| 014-voice-level-and-language-224 | archive | - | verification finding of 014 |
| 015-reliability-shortcuts-models-001 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-002 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-003 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-004 | rule platform/login-item: show SMAppService.mainApp.status; stored launchAtLogin is intent only | whole | - |
| 015-reliability-shortcuts-models-005 | rule platform/login-item: reconcile login item intent at launch after onboarding | whole | - |
| 015-reliability-shortcuts-models-006 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-007 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-008 | rule security/app-hardening: ad-hoc signing by default | part: Hardened Runtime is its own rule | - |
| 015-reliability-shortcuts-models-009 | rule audio/capture: all AVAudioEngine and CoreAudio setup runs on the AudioEngineHost serial queue, never main | whole | - |
| 015-reliability-shortcuts-models-010 | rule audio/capture: install the tap with format nil after a stale-node check | whole | - |
| 015-reliability-shortcuts-models-011 | rule audio/capture: wrap installTap, prepare and start in the VBRTryCatch shim | whole | - |
| 015-reliability-shortcuts-models-012 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-013 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-014 | rule audio/capture: never switch microphone automatically | whole | - |
| 015-reliability-shortcuts-models-015 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-016 | rule logging/events: ERROR on every audio setup failure with step, device, formats and reason | whole | - |
| 015-reliability-shortcuts-models-017 | limits: main-thread-stall-threshold | whole | - |
| 015-reliability-shortcuts-models-018 | rule platform/architecture: crash on uncaught exceptions in DEBUG builds only | whole | - |
| 015-reliability-shortcuts-models-019 | rule logging/implementation: log uncaught exceptions at ERROR and flush in all builds | whole | - |
| 015-reliability-shortcuts-models-020 | rule input/shortcuts: detect Fn only from flagsChanged of keyCode 63 | part: the live modifier display is feature detail | - |
| 015-reliability-shortcuts-models-021 | rule input/shortcuts: validate every global shortcut with ShortcutValidator before saving | part: the recorder saving on the first key is feature detail | - |
| 015-reliability-shortcuts-models-022 | rule input/shortcuts: pause the global hotkey while a shortcut is being recorded | whole | - |
| 015-reliability-shortcuts-models-023 | rule input/shortcuts: global shortcuts without Fn register through Carbon via KeyboardShortcuts | whole | - |
| 015-reliability-shortcuts-models-024 | rule input/shortcuts: Fn shortcuts use an active CGEventTap on a dedicated background thread | whole | - |
| 015-reliability-shortcuts-models-025 | rule input/shortcuts: local key monitors handle only events of their own window | part: Settings case is this feature | - |
| 015-reliability-shortcuts-models-026 | rule input/shortcuts: render every shortcut with ShortcutFormatter | whole | - |
| 015-reliability-shortcuts-models-027 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-028 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-029 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-030 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-031 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-032 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-033 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-034 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-035 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | whole | - |
| 015-reliability-shortcuts-models-036 | rule integrations/openai: request options are set per exact model ID in the LLMModel capability table | whole | - |
| 015-reliability-shortcuts-models-037 | rule integrations/openai: transcription language field shape is chosen per model | part: GPT Transcribe languages[] is the instance | - |
| 015-reliability-shortcuts-models-038 | rule integrations/openai: unavailable model raises modelUnavailable naming the model, no retry or fallback | whole | - |
| 015-reliability-shortcuts-models-039 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-040 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-041 | rule audio/capture: reuse the audio host unless one of its calls timed out | whole | - |
| 015-reliability-shortcuts-models-042 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-043 | limits: prompt-name-max-length | whole | - |
| 015-reliability-shortcuts-models-044 | rule prompts/prompt-names: longer stored prompt names are kept and shortened only for display | whole | - |
| 015-reliability-shortcuts-models-045 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-046 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-047 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-048 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-049 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-050 | rule platform/stack: minimal dependencies | part: no new SPM packages in this feature | - |
| 015-reliability-shortcuts-models-051 | rule platform/stack: Objective-C only for system APIs | part: the shim is the instance | - |
| 015-reliability-shortcuts-models-052 | rule platform/stack: Objective-C only for system APIs | part: the shim is the instance | - |
| 015-reliability-shortcuts-models-053 | rule platform/stack: approved dependencies | part: versions are detail | - |
| 015-reliability-shortcuts-models-054 | rule platform/stack: minimal dependencies | part: no new SPM packages in this feature | - |
| 015-reliability-shortcuts-models-055 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | part: the two UserDefaults keys | - |
| 015-reliability-shortcuts-models-056 | rule platform/login-item: show SMAppService.mainApp.status; stored launchAtLogin is intent only | whole | - |
| 015-reliability-shortcuts-models-057 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-058 | rule platform/architecture: crash on uncaught exceptions in DEBUG builds only | part: registered default is the mechanism | - |
| 015-reliability-shortcuts-models-059 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-060 | rule quality/code: tests use XCTest or Swift Testing | part: list of tested logic is feature detail | - |
| 015-reliability-shortcuts-models-061 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-062 | rule platform/stack: support macOS 15, 26 and higher | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-063 | rule platform/stack: add new files to project.pbxproj and keep project.yml in sync | whole | - |
| 015-reliability-shortcuts-models-064 | rule audio/capture: recording start finishes or fails within the deadline | whole; number in limits.md › recording-start-deadline | - |
| 015-reliability-shortcuts-models-065 | rule product/principles: hotkey to recording latency | part: measured median 44 ms is detail | - |
| 015-reliability-shortcuts-models-066 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-067 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-068 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-069 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-070 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-071 | rule integrations/openai: reasoning models send their lowest supported reasoning_effort | part: latency goal | - |
| 015-reliability-shortcuts-models-072 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-073 | rule audio/capture: all AVAudioEngine and CoreAudio setup runs on the AudioEngineHost serial queue, never main | whole | - |
| 015-reliability-shortcuts-models-074 | rule security/input-observers: input observers off the main thread | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-075 | rule logging/implementation: the watchdog never touches main-actor state | whole | - |
| 015-reliability-shortcuts-models-076 | rule audio/capture: never switch microphone automatically | whole | - |
| 015-reliability-shortcuts-models-077 | rule input/shortcuts: Fn shortcuts require Accessibility permission | whole | - |
| 015-reliability-shortcuts-models-078 | rule logging/levels: four log modes | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-079 | rule integrations/openai: only the Chat Completions and Audio Transcriptions APIs | whole | - |
| 015-reliability-shortcuts-models-080 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | part: no fallback model and no UI notice | - |
| 015-reliability-shortcuts-models-081 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-082 | rule security/app-hardening: ad-hoc signing by default | part: build setting values; Hardened Runtime is its own rule | - |
| 015-reliability-shortcuts-models-083 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-084 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-085 | rule quality/code: SwiftLint is development-only | part: Homebrew and repo-root .swiftlint.yml | - |
| 015-reliability-shortcuts-models-086 | rule platform/stack: stack choices | part: Carbon + CGEvent hotkeys are C-119; the recorder NSView is feature detail | - |
| 015-reliability-shortcuts-models-087 | rule platform/stack: Objective-C only for system APIs | part: the shim is the instance | - |
| 015-reliability-shortcuts-models-088 | rule product/principles: minimal interface | part: element count of this feature | - |
| 015-reliability-shortcuts-models-089 | rule security/app-hardening: no App Sandbox, compensating controls | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-090 | rule security/app-hardening: minimal entitlements | part: the current entitlement list is detail | - |
| 015-reliability-shortcuts-models-091 | rule security/input-observers: input observers log only shortcut fired and own state | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-092 | rule input/shortcuts: Fn shortcuts require Accessibility permission | part: revocation display in Settings is feature detail | - |
| 015-reliability-shortcuts-models-093 | rule quality/code: unit tests for business logic | part: protocol names are detail | - |
| 015-reliability-shortcuts-models-094 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-095 | rule quality/code: every PR builds without warnings | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-096 | rule quality/code: SwiftLint is development-only | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-097 | rule quality/code: lint covers changed files | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-098 | rule logging/events: ERROR on every audio setup failure with step, device, formats and reason | part: INFO step timings are feature detail | - |
| 015-reliability-shortcuts-models-099 | rule logging/events: log user actions | part: the events of this feature | - |
| 015-reliability-shortcuts-models-100 | rule logging/levels: WARN severity | part: watchdog is the user; implementation detail | - |
| 015-reliability-shortcuts-models-101 | rule logging/sinks: one logger category per module | part: category names are detail | - |
| 015-reliability-shortcuts-models-102 | rule logging/sinks: no confidential data in logs | part: keystrokes, transcripts and keys named | - |
| 015-reliability-shortcuts-models-103 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-104 | rule integrations/openai: unavailable model raises modelUnavailable naming the model, no retry or fallback | part: ERROR log of modelUnavailable; migration INFO log goes with rule g | - |
| 015-reliability-shortcuts-models-105 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-106 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-107 | rule logging/implementation: the watchdog never touches main-actor state | part: tap logs without key data and no new persistence are covered by other rules | - |
| 015-reliability-shortcuts-models-108 | rule platform/architecture: layering models < services < view models < views | part: Support/ folder for the ObjC shim | - |
| 015-reliability-shortcuts-models-109 | rule audio/capture: wrap installTap, prepare and start in the VBRTryCatch shim | part: justification of the shim | - |
| 015-reliability-shortcuts-models-110 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-111 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-112 | archive | - | loses to C-030 (constitution beats spec): the 300 ms MUST has no recovery-path exception; question 16 |
| 015-reliability-shortcuts-models-113 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-114 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-115 | rule input/shortcuts: global shortcuts without Fn register through Carbon via KeyboardShortcuts | part: the reason (Carbon has no Fn bit) is spec detail | - |
| 015-reliability-shortcuts-models-116 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-117 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-118 | dropped | - | Spec Kit process (tasks.md, /speckit-* steps) |
| 015-reliability-shortcuts-models-119 | dropped | - | Spec Kit process: tasks.md IDs and marks |
| 015-reliability-shortcuts-models-120 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-121 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-122 | rule process/releases: verify every selectable model with a live capability probe before release | part: the probe is a release gate | - |
| 015-reliability-shortcuts-models-123 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-124 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-125 | rule process/releases: verify every selectable model with a live capability probe before release | part: risk handling of a failing model | - |
| 015-reliability-shortcuts-models-126 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-127 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-128 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-129 | dropped | - | Spec Kit process (tasks.md, /speckit-* steps) |
| 015-reliability-shortcuts-models-130 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-D1 | rule platform/login-item: show SMAppService.mainApp.status; stored launchAtLogin is intent only | whole | - |
| 015-reliability-shortcuts-models-131 | rule platform/login-item: all login item calls go through LoginItemService | whole | - |
| 015-reliability-shortcuts-models-132 | rule platform/login-item: show SMAppService.mainApp.status; stored launchAtLogin is intent only | part: refresh moments (Settings appear, app activation) | - |
| 015-reliability-shortcuts-models-133 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-134 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D2 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: placement in applicationDidFinishLaunching | - |
| 015-reliability-shortcuts-models-135 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: one row of the reconcile table | - |
| 015-reliability-shortcuts-models-136 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: one row of the reconcile table | - |
| 015-reliability-shortcuts-models-137 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: one row of the reconcile table | - |
| 015-reliability-shortcuts-models-138 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: one row of the reconcile table | - |
| 015-reliability-shortcuts-models-139 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: one row of the reconcile table | - |
| 015-reliability-shortcuts-models-140 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: missing key counts as intent on | - |
| 015-reliability-shortcuts-models-141 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-142 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-143 | rule platform/login-item: the app never moves its own bundle | whole | - |
| 015-reliability-shortcuts-models-144 | rule platform/login-item: reconcile login item intent at launch after onboarding | part: skipped until onboarding completes | - |
| 015-reliability-shortcuts-models-145 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D3 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-146 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-147 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-148 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D4 | rule security/app-hardening: ad-hoc signing by default | part: build setting values; Hardened Runtime is its own rule | - |
| 015-reliability-shortcuts-models-149 | rule security/app-hardening: detect re-ask of Accessibility and login item re-approval | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-150 | dropped | - | replaced by ad-hoc signing, no team (project.yml) |
| 015-reliability-shortcuts-models-151 | rule platform/stack: add new files to project.pbxproj and keep project.yml in sync | part: project.yml synced with pbxproj | - |
| 015-reliability-shortcuts-models-152 | rule security/app-hardening: Hardened Runtime for release builds | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-153 | agents | whole | - |
| 015-reliability-shortcuts-models-154 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-155 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-156 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-D5 | rule audio/capture: all AVAudioEngine and CoreAudio setup runs on the AudioEngineHost serial queue, never main | part: queue label and QoS are detail | - |
| 015-reliability-shortcuts-models-157 | rule audio/capture: all AVAudioEngine and CoreAudio setup runs on the AudioEngineHost serial queue, never main | part: AudioCaptureService stays the @MainActor facade | - |
| 015-reliability-shortcuts-models-158 | rule audio/capture: all AVAudioEngine and CoreAudio setup runs on the AudioEngineHost serial queue, never main | part: host returns value types only | - |
| 015-reliability-shortcuts-models-159 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-160 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-161 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D6 | rule audio/capture: install the tap with format nil after a stale-node check | part: three-layer plan; the shim goes to its own rule | - |
| 015-reliability-shortcuts-models-162 | rule audio/capture: install the tap with format nil after a stale-node check | part: re-create once, then formatMismatch error | - |
| 015-reliability-shortcuts-models-163 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-164 | rule audio/capture: wrap installTap, prepare and start in the VBRTryCatch shim | part: error type and retry are feature detail | - |
| 015-reliability-shortcuts-models-165 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-166 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-167 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-168 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-169 | rule platform/stack: Objective-C only for system APIs | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-D7 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-170 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-171 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-172 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-173 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-174 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-175 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-176 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-177 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-178 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-179 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-180 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D8 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-181 | rule audio/capture: never switch microphone automatically | part: the removed fallback and onDeviceFallback callback | - |
| 015-reliability-shortcuts-models-182 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-183 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D9 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-184 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-185 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-186 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D10 | rule logging/implementation: MainThreadWatchdog writes WARN on main-thread stalls | part: 0.5 s tick and ManagedAtomic are implementation detail | - |
| 015-reliability-shortcuts-models-187 | rule logging/implementation: MainThreadWatchdog writes WARN on main-thread stalls | part: one WARN per episode plus recovery INFO; threshold goes to limits | - |
| 015-reliability-shortcuts-models-188 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-189 | rule logging/implementation: the watchdog never touches main-actor state | whole | - |
| 015-reliability-shortcuts-models-190 | rule logging/implementation: MainThreadWatchdog writes WARN on main-thread stalls | part: start at launch and suspended while logging is OFF | - |
| 015-reliability-shortcuts-models-191 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-192 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D11 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-193 | rule logging/implementation: log uncaught exceptions at ERROR and flush in all builds | part: handler content (name, reason, call stack) is detail | - |
| 015-reliability-shortcuts-models-194 | rule platform/architecture: crash on uncaught exceptions in DEBUG builds only | whole | - |
| 015-reliability-shortcuts-models-195 | rule platform/architecture: crash on uncaught exceptions in DEBUG builds only | part: release keeps AppKit default | - |
| 015-reliability-shortcuts-models-196 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-197 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D12 | rule logging/levels: WARN severity | part: watchdog is the user; implementation detail | - |
| 015-reliability-shortcuts-models-198 | rule logging/levels: WARN severity | part: LogLevel gets no new case, LogEntry label carries WARN | - |
| 015-reliability-shortcuts-models-199 | rule logging/sinks: one logger category per module | whole (same as constitution rule) | - |
| 015-reliability-shortcuts-models-200 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-201 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D13 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D14 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-202 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-203 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-204 | rule ui/texts: Fn is shown as the globe symbol 🌐︎ | part: finding that KeyboardShortcuts uses the same glyph | - |
| 015-reliability-shortcuts-models-205 | rule input/shortcuts: detect Fn only from flagsChanged of keyCode 63 | part: finding behind the rule | - |
| 015-reliability-shortcuts-models-206 | rule input/shortcuts: KeyboardShortcuts is used only for Carbon registration | part: ShortcutRecorderField replaces Recorder (feature detail) | - |
| 015-reliability-shortcuts-models-207 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-208 | rule input/shortcuts: detect Fn only from flagsChanged of keyCode 63 | whole | - |
| 015-reliability-shortcuts-models-209 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-210 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-211 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-212 | rule input/shortcuts: pause the global hotkey while a shortcut is being recorded | whole | - |
| 015-reliability-shortcuts-models-213 | rule input/shortcuts: global shortcuts without Fn register through Carbon via KeyboardShortcuts | whole | - |
| 015-reliability-shortcuts-models-214 | rule input/shortcuts: Fn shortcuts use an active CGEventTap on a dedicated background thread | part: tap options and mask are implementation detail | - |
| 015-reliability-shortcuts-models-215 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-216 | rule input/shortcuts: the event tap re-enables itself after macOS disables it | whole | - |
| 015-reliability-shortcuts-models-217 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-218 | rule security/app-hardening: no App Sandbox, compensating controls | part: consequence that active event taps are allowed | - |
| 015-reliability-shortcuts-models-219 | rule input/shortcuts: render every shortcut with ShortcutFormatter | part: symbol order is display detail | - |
| 015-reliability-shortcuts-models-220 | rule security/input-observers: input observers off the main thread | part: reason (a blocked main run loop delays all keyboard input) | - |
| 015-reliability-shortcuts-models-221 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-222 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-223 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-224 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-225 | rule input/shortcuts: KeyboardShortcuts is used only for Carbon registration | whole | - |
| 015-reliability-shortcuts-models-226 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D15 | rule input/shortcuts: validate every global shortcut with ShortcutValidator before saving | part: the five-rule order is validator detail | - |
| 015-reliability-shortcuts-models-227 | rule input/shortcuts: a global shortcut needs a regular key and at least one modifier | part: the error case name is detail | - |
| 015-reliability-shortcuts-models-228 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-229 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-230 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-231 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-232 | rule input/shortcuts: validate every global shortcut with ShortcutValidator before saving | part: warning text placement and INFO log are feature detail | - |
| 015-reliability-shortcuts-models-233 | rule logging/events: log user actions | part: the events of this feature | - |
| 015-reliability-shortcuts-models-D16 | rule input/shortcuts: local key monitors handle only events of their own window | part: overlay panel is the instance | - |
| 015-reliability-shortcuts-models-234 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-235 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-236 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D17 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-237 | dropped | - | replaced by R29: 18 mic, 19 language, 20 prompt (RecordingViewModel.swift) |
| 015-reliability-shortcuts-models-238 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-239 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-240 | rule logging/events: log user actions | part: the events of this feature | - |
| 015-reliability-shortcuts-models-241 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-242 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-243 | archive | - | feature detail of spec 015; subject removed as planned |
| 015-reliability-shortcuts-models-244 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-D18 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-245 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-246 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-247 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-248 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-249 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-250 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-251 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-252 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-253 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-254 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D19 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-255 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-256 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-257 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-258 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-259 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-260 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-261 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-262 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-263 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-264 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D20 | rule integrations/openai: reasoning models send their lowest supported reasoning_effort | part: per-model values are catalog detail | - |
| 015-reliability-shortcuts-models-265 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-266 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-267 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-268 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-269 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-270 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-271 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-272 | rule integrations/openai: request options are set per exact model ID in the LLMModel capability table | part: reason (none fails on 6.1 Sol and Astra) | - |
| 015-reliability-shortcuts-models-273 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-274 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D21 | rule integrations/openai: request options are set per exact model ID in the LLMModel capability table | whole | - |
| 015-reliability-shortcuts-models-275 | rule integrations/openai: omit temperature for models that do not support it | part: new models set to false | - |
| 015-reliability-shortcuts-models-276 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-277 | rule integrations/openai: send a request setting only when confirmed for the model | whole | - |
| 015-reliability-shortcuts-models-D22 | rule integrations/openai: transcription language field shape is chosen per model | part: auto sends no language field | - |
| 015-reliability-shortcuts-models-278 | rule integrations/openai: audio upload under the file size limit | part: 25 MB; endpoint and parsing are detail | - |
| 015-reliability-shortcuts-models-279 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-280 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D23 | rule integrations/openai: unavailable model raises modelUnavailable naming the model, no retry or fallback | whole | - |
| 015-reliability-shortcuts-models-281 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-282 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-283 | rule integrations/openai: unavailable model raises modelUnavailable naming the model, no retry or fallback | whole | - |
| 015-reliability-shortcuts-models-D24 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | whole | - |
| 015-reliability-shortcuts-models-284 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-285 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | part: one step of the migrator | - |
| 015-reliability-shortcuts-models-286 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | part: one step of the migrator | - |
| 015-reliability-shortcuts-models-287 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | part: one step of the migrator | - |
| 015-reliability-shortcuts-models-288 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | part: idempotent steps, no version flag | - |
| 015-reliability-shortcuts-models-289 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D25 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-290 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D26 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-291 | rule quality/code: every PR builds without warnings | part: passing build only | - |
| 015-reliability-shortcuts-models-D27 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-292 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-293 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D28 | rule process/releases: verify every selectable model with a live capability probe before release | part: remove a model that fails the probe | - |
| 015-reliability-shortcuts-models-294 | rule process/releases: verify every selectable model with a live capability probe before release | part: a failing default stops and asks the owner | - |
| 015-reliability-shortcuts-models-D29 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-295 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-296 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-297 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-298 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-299 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-300 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D30 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-D31 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-301 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-302 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-303 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-304 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-305 | rule audio/capture: reuse the audio host unless one of its calls timed out | part: code names the flag hostTimedOut, not hostIsStuck (AudioCaptureService.swift) | - |
| 015-reliability-shortcuts-models-306 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-307 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-308 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-309 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-310 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-311 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-312 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-313 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-314 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D32 | rule prompts/prompt-names: prompt names are at most the name limit, counted with String.count | whole | - |
| 015-reliability-shortcuts-models-315 | rule prompts/prompt-names: longer stored prompt names are kept and shortened only for display | part: clamp(new:old:) is the mechanism | - |
| 015-reliability-shortcuts-models-316 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-317 | rule prompts/prompt-names: longer stored prompt names are kept and shortened only for display | part: display(_:) truncation with … | - |
| 015-reliability-shortcuts-models-318 | rule prompts/prompt-names: every built-in prompt name in every language fits the limit | whole | - |
| 015-reliability-shortcuts-models-319 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-320 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D33 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-321 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-322 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-323 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-324 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-325 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D34 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-326 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-327 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-328 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-329 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-330 | archive | - | rejected option of spec 015 |
| 015-reliability-shortcuts-models-D35 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-331 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-332 | rule platform/stack: minimal dependencies | part: system frameworks list is detail | - |
| 015-reliability-shortcuts-models-333 | dropped | - | Spec Kit process: spec stays implementation-agnostic |
| 015-reliability-shortcuts-models-334 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-335 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-336 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-337 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-338 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-339 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-340 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-341 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-342 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-343 | rule logging/implementation: log directory Application Support/Verborra/Logs | part: one investigation finding | - |
| 015-reliability-shortcuts-models-344 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-345 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-346 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-347 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-348 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-349 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-350 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-351 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-352 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-353 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-354 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-355 | archive | - | process note of spec 015 |
| 015-reliability-shortcuts-models-356 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-357 | agents | whole | - |
| 015-reliability-shortcuts-models-358 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-359 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-360 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-361 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-362 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-363 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-364 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-365 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-366 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-367 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-368 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-369 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-370 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-371 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-372 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-373 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-374 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-375 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-376 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-377 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-378 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-379 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-380 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-381 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-382 | rule integrations/openai: request options are set per exact model ID in the LLMModel capability table | whole | - |
| 015-reliability-shortcuts-models-383 | rule process/releases: verify every selectable model with a live capability probe before release | whole | - |
| 015-reliability-shortcuts-models-384 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-385 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-386 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-387 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-388 | rule audio/capture: never switch microphone automatically | part: one automatic retry on the same mic is feature detail | - |
| 015-reliability-shortcuts-models-389 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-390 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-391 | rule ui/texts: Fn is shown as the globe symbol 🌐︎ | whole | - |
| 015-reliability-shortcuts-models-392 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-393 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-394 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-395 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-396 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-397 | archive | - | feature detail of spec 015; subject removed as planned |
| 015-reliability-shortcuts-models-398 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-399 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-400 | rule integrations/openai: removed models are migrated at launch by ModelSelectionMigrator | part: silent, only in the diagnostic log | - |
| 015-reliability-shortcuts-models-401 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-402 | rule integrations/openai: unavailable model raises modelUnavailable naming the model, no retry or fallback | part: GPT Transcribe is the instance | - |
| 015-reliability-shortcuts-models-403 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-404 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-405 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-406 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-407 | rule security/app-hardening: ad-hoc signing by default | part: Hardened Runtime is its own rule | - |
| 015-reliability-shortcuts-models-408 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-409 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-410 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-411 | rule prompts/prompt-names: prompt names are at most the name limit, counted with String.count | part: enforced in create and edit in Settings | - |
| 015-reliability-shortcuts-models-412 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-413 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-414 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-415 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-416 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-417 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-418 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-419 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-420 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-421 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-422 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-423 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-424 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-425 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-426 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-427 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-428 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-429 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-430 | archive | - | feature detail of spec 015; subject removed as planned |
| 015-reliability-shortcuts-models-431 | archive | - | feature detail of spec 015; subject removed as planned |
| 015-reliability-shortcuts-models-432 | rule input/shortcuts: a global shortcut needs a regular key and at least one modifier | whole | - |
| 015-reliability-shortcuts-models-433 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-434 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-435 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-436 | limits: prompt-name-max-length | whole | - |
| 015-reliability-shortcuts-models-437 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-438 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-439 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-440 | archive | - | history of the feature |
| 015-reliability-shortcuts-models-441 | rule platform/stack: SwiftUI and native components only | part: minimalist window is product/principles | - |
| 015-reliability-shortcuts-models-442 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-443 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-444 | rule process/releases: verify every selectable model with a live capability probe before release | part: model data re-confirmed during planning | - |
| 015-reliability-shortcuts-models-445 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-446 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-447 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-448 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-449 | archive | - | feature detail of spec 015 |
| 015-reliability-shortcuts-models-450 | archive | - | feature detail of spec 015 |

## Rule files

All in `docs/rules/`. `Why:` of each rule: the ADR named in its row, else the archive line of its fact
(`docs/speckit_archive/constitution.md:<line>`, `docs/speckit_archive/specs/<NNN-…>/<file>:<line>`).
Expected lines: 8 of header plus 4 a rule (heading, instruction, `Why:`, blank; 5 with `Enforced:`).

| id | paths or always | rules | facts | expected lines |
|---|---|---|---|---|
| audio/capture | paths: ["Verborra/Services/**"] | 10 | 24 | ~48 |
| audio/realtime | paths: ["Verborra/Services/**"] | 12 | 20 | ~56 |
| input/shortcuts | paths: ["Verborra/**"] | 11 | 24 | ~52 |
| integrations/openai | paths: ["Verborra/Services/**", "Verborra/Models/**"] | 13 | 36 | ~60 |
| logging/events | paths: ["Verborra/**"] | 10 | 17 | ~48 |
| logging/implementation | paths: ["Verborra/**"] | 20 | 49 | ~88 |
| logging/levels | paths: ["Verborra/**"] | 11 | 41 | ~52 |
| logging/sinks | paths: ["Verborra/**"] | 10 | 47 | ~48 |
| platform/architecture | paths: ["Verborra/**"] | 7 | 29 | ~36 |
| platform/login-item | paths: ["Verborra/**"] | 4 | 15 | ~24 |
| platform/stack | always: true | 16 | 101 | ~72 |
| platform/storage | always: true | 10 | 49 | ~48 |
| process/governance | always: true | 6 | 6 | ~32 |
| process/releases | always: true | 1 | 6 | ~12 |
| product/principles | always: true | 9 | 25 | ~44 |
| prompts/prompt-names | paths: ["Verborra/**"] | 3 | 6 | ~20 |
| prompts/system-prompts | paths: ["Verborra/**"] | 21 | 57 | ~92 |
| quality/code | always: true | 12 | 41 | ~56 |
| security/app-hardening | always: true | 10 | 28 | ~48 |
| security/input-observers | always: true | 4 | 9 | ~24 |
| security/privacy | always: true | 12 | 29 | ~56 |
| ui/localization | paths: ["Verborra/**"] | 8 | 19 | ~40 |
| ui/texts | paths: ["Verborra/**"] | 8 | 9 | ~40 |

Total: 23 files, 228 rules. The rule names are the `goes to` cells of the table.

## limits.md

| Name | Value | Used by |
|---|---|---|
| hotkey-to-recording | ≤ 300 ms from the hotkey to ready to record (maximum, C-030) | product/principles › hotkey to recording latency |
| idle-memory | < 50 MB RAM idle (goal of 001; nothing measures it) | product/principles › idle memory footprint |
| log-rotation | 1 h (code also rotates at log-file-max-size) | logging/sinks › rotate log files |
| log-retention | 24 h by default, configurable (code allows 1–168 h) | logging/sinks › delete old log files |
| log-file-max-size | 50 MB | logging/implementation › rotate hourly or at the size limit |
| log-flush-interval | 5 s (ERROR flushes at once) | logging/implementation › flush the file immediately on ERROR |
| logging-latency-budget | < 10 ms per logging call on the hotkey → recording path | logging/implementation › logging call never blocks the caller |
| breadcrumb-depth | 20 steps per flow | logging/implementation › breadcrumb trail on ERROR |
| debug-payload-max-chars | 500 characters of an API payload in DEBUG (FormattingService uses 200 for prompt and input) | logging/implementation › cap logged payloads |
| openai-error-body-log-cap | 2000 characters of an OpenAI error body | logging/implementation › cap logged payloads, › log the OpenAI error body on every non-200, capped |
| streaming-error-body-log-cap | 4000 characters (streaming service) | logging/implementation › cap logged payloads |
| system-prompt-log-cap | 4000 characters of the system prompt in DEBUG | logging/implementation › cap logged payloads |
| bluetooth-log-throttle | 100 ms per device | logging/implementation › throttle Bluetooth events per device |
| audio-ring-buffer-capacity | 256 slots | audio/realtime › audio buffers reach the main thread through the SPSC ring buffer |
| audio-drain-interval | 50 ms | audio/realtime › audio buffers reach the main thread through the SPSC ring buffer |
| drain-log-interval | every 50th drain cycle | audio/realtime › log ring buffer stats from the main-thread drain |
| transcription-timeout | 60 s | integrations/openai › request timeouts |
| chat-timeout | 30 s (FormattingService; StreamingFormattingService uses 60 s) | integrations/openai › request timeouts |
| max-recording-file | ≤ 25 MB audio file (maximum) | integrations/openai › audio upload under the file size limit |
| ui-language-switch | < 100 ms to switch the interface language | ui/localization › interface language switches instantly without restart |

## New ADRs

In `docs/adr/` (the project has no ADR folder in git; `.gitignore` ignores only `docs/adr/_index.md`). Status `proposed`.

| Number | Title | Facts |
|---|---|---|
| 0001 | No App Sandbox; compensating controls take its place | C-047, C-062 (the rules C-046, C-048 cite it as `Why: ADR-0001`) |
| 0002 | Ad-hoc signing by default | C-053 (the rule C-052 cites it as `Why: ADR-0002`) |

## AGENTS.md

New file (the project has none). The project line, the commands, these lines, and the pointers of stage 4.

- Verborra: macOS menu-bar voice-input app (Swift/SwiftUI): global hotkey → record → OpenAI transcription and formatting → paste. (C-004, CM-001, 001-001)
- Speech recognition: OpenAI Audio Transcriptions API; text post-processing: OpenAI Chat Completions API. (C-005, C-006)
- Frameworks: SwiftUI, AppKit (NSPanel, NSWindow, NSAlert), AVFoundation, CoreAudio, Security, ServiceManagement, Observation, os.Logger. (CM-003, 005, 007, 008, 010, 014, 016)
- Packages (SPM): swift-markdown 0.4.0+, KeyboardShortcuts 2.0.0+, swift-atomics 1.2.0+ (project.yml pins from 1.3.0). (CM-010, 012, 014, 016)
- Toolchain: Swift 5.9+, Xcode 15+ (old CLAUDE.md); project.yml sets xcodeVersion 16.0, README says Xcode 16+. (CM-007, 008, 010, 012, 014, 016)
- Hotkeys: Carbon RegisterEventHotKey; CGEventTap for Fn on a background thread; one Objective-C NSException shim. (CM-021)
- Storage: UserDefaults/@AppStorage settings; Keychain API key; JSON in ~/Library/Application Support/Verborra/. (CM-004, 006, 011, 013, 018, 022)
- Prompts file is prompts.json (PromptsStore.swift:21); the old CLAUDE.md said system_prompts.json. (CM-015)
- Logs: JSONL in ~/Library/Application Support/Verborra/Logs/; the level lives in UserDefaults. (CM-009)
- Model catalog with per-model request options: Verborra/Models/LLMModel.swift and STTModel.swift. (CM-023)
- Code layout: Verborra/{Models,Services,ViewModels,Views}; logging in Verborra/Services/Logging/. (001-030, 005-025, 007-016, 007-028)
- SystemPromptBuilder lives in Verborra/Services/PromptEnhancer.swift (old file name kept). (014-019)
- NSPanel frames animate only through NSAnimationContext; SwiftUI withAnimation does not move the window. (005-121)
- Tests: XCTest and Swift Testing in VerborraTests. (005-007, 007-014, 008-006, 010-011)
- Ad-hoc signing changes the code identity every build: the login item may need re-approval after an update. (015-153)
- One global hotkey `.toggleOverlay`, default ⌥Space. (015-357)

Commands (from README.md and CONTRIBUTING.md, not facts): `xcodegen generate` after editing project.yml (never edit
Verborra.xcodeproj by hand); `xcodebuild test -project Verborra.xcodeproj -scheme Verborra -destination platform=macOS`;
`swiftlint lint Verborra VerborraTests` (development-only, `brew install swiftlint`).

## CLAUDE.md

`@AGENTS.md` and nothing else: the only text outside the Spec Kit block is the title and the project line (line 3),
which go to AGENTS.md. The block (lines 5–48) goes to `docs/speckit_archive/CLAUDE-speckit-block.md`.

## Plan

Current feature: `specs/015-reliability-shortcuts-models` (inventory `current`, the highest number, 6 open tasks).
Plan file: `docs/plans/2026-11-28-reliability-shortcuts-models.md`, with a link to
`docs/speckit_archive/specs/015-reliability-shortcuts-models/`. Its open tasks (`tasks.md`):

- T067 [US4] Automated suite passes; manual quickstart §4 pending (owner). Run the full test suite and quickstart §4.1–4.9.
- T095 Run the quickstart 5.2 live probe for all 10 text models and `gpt-transcribe`; record error code, `finish_reason`, visible-text length and time under R21.
- T096 Apply the probe results in `Verborra/Models/LLMModel.swift` and the matching T018/T021 test rows.
- T097 Run quickstart §0–§4 on the Release build in `/Applications`, including the one-time removal of stale `com.apeek.Verborra` copies.
- T098 Run quickstart 5.3–5.8 manually on the same build.
- T127 Manual (owner, with T097): quickstart 2.6, 2.9–2.11 and 4.1–4.15 on the Release build; record pass/fail.

### Open tasks of other specs

The owner decides which become issues (none is created by this task).

- 001-voice-input: T045 unit tests for AudioCaptureService (WAV header, 16 kHz mono, 25 MB limit, device fallback, audioLevel); T053 Assets.xcassets menu-bar icon and overlay colours; T054 performance check (overlay < 300 ms, < 50 MB idle, level indicator 60 fps); T055 quickstart validation of the full cycle.
- 007-diagnostic-logging: T062 run quickstart scenarios 1–8; T063 measure logging overhead (< 10 ms on hotkey → recording).
- 008-fix-async-concurrency: T034 recording-operation logging in AudioCaptureService; T035 SPSC ring buffer stats logging; T036 Bluetooth event logging in AudioDeviceManager; T037 CoreAudio callback logging; T038 ErrorContext logging for all errors; T039 debounce logging; T040 FlowTracker breadcrumbs in the recording flow; T032g manual Bluetooth recording test; T033 final clean build without warnings.
- 012-vocabularies: T025 UI string localization; T026 E2E test of vocabulary + Personal Preferences + Response Language; T027 quickstart validation of prompt format and order; T028 prompt size warning in PromptEnhancer.swift.
- 013-dictation-flow-rework: T001 baseline branch and test run; T020 run the 7 quickstart scenarios; T021 full test run; T022 SwiftLint over modified files.
- 014-voice-level-and-language: T010 six manual QA scenarios (Direction 2); T013 manual QA (Direction 1); T040 manual QA, three scenarios; T048 manual QA with a valid API key; T049 known issue in FormattingService.performWithRetry 4xx case (facts say the code now re-throws: likely done); T015 SwiftLint on HEAD (skipped: not installed); T017 end-to-end "Done criteria".

## Delete

Commit 3 (`chore: remove Spec Kit`):

- `.specify/` (20 files; `.specify/memory/constitution.md` moves to the archive first, in commit 2).
- `.claude/skills/speckit-analyze/`, `speckit-checklist/`, `speckit-clarify/`, `speckit-constitution/`, `speckit-converge/`, `speckit-implement/`, `speckit-plan/`, `speckit-specify/`, `speckit-tasks/`, `speckit-taskstoissues/` (manifest skills; no own skills). The sandbox refuses deletes under `.claude/`: `git rm -r --cached`, then `rm -rf .claude/skills/speckit-*` by hand.
- `.gitignore` lines 38–41 (`# spec-kit runtime`, `.specify/cache/`, `.specify/scripts/**/*.log`, `.specify/scripts/**/*.out`); line 42 `*.tmp` stays.

## References

- `.claude/settings.json:5` and lines 34–38: never edited by the agent; see "Steps by hand".
- `.gitignore:3`: the Spec Kit lines go in commit 3 (see Delete).
- `CHANGELOG.md`: kept: release history, not changed (the archive README explains old references).
- `CLAUDE.md:13` (and the whole block, lines 5–48): cut out into `docs/speckit_archive/CLAUDE-speckit-block.md`.
- `.swiftlint.yml:1` "constitution Principle 5": kept: a comment (the archive README maps Principle 5 → `quality/code`).
- Comments in code that name a spec ("spec 015", "T032") are kept: comments.
- No program reads `.specify/` or `specs/` (no CI, no scripts): commit 4 is skipped unless the owner asks for the comment above.

## Steps by hand

- `.claude/settings.json` lines 34–38: remove the five `Bash(… .specify/scripts/** …)` permissions (the agent never edits this file).
- `rm -rf .claude/skills/speckit-*` after commit 3 (the sandbox refuses deletes under `.claude/`).
- Profile `profile.env`: `RULES_AT="target"`, `RULES_DIR="docs/rules"`, `RULES_FORMAT="mangal"`; `ADR_AT="target"`, `ADR_DIR="docs/adr"`, `ADR_FORMAT="mangal"`; `PLANS_DIR="docs/plans"`.
- Accept or reject the new ADRs 0001 and 0002 (they are `proposed`).
- No local `.specify/` outside git to remove (all of it is tracked).
- If the sandbox refuses `CHECK_CMD` (`xcodebuild test …`), run it by hand before `/mangal:ship-pr`.

## Code that breaks a rule

- logging/sinks › private values in os_log (C-106; also 007, 013): `Verborra/Services/Logging/DiagnosticLogger.swift:83`, `:97`, `:136`, `:151` log every message with `privacy: .public`; nothing uses `.private`.
- logging/sinks › no confidential data in logs (C-105, recognized text): `Verborra/Services/TranscriptionService.swift:94` logs `result.prefix(500)` of the recognized text; `SensitiveMasker.maskTranscription` (`Verborra/Services/Logging/SensitiveMasker.swift:17`) is never called.
- platform/stack › stack choices (C-124, CI/CD Xcode Cloud or GitHub Actions) and quality/code › every PR passes SwiftLint / builds without warnings (C-067, C-068): the repo has no CI (`.github/` absent), so nothing checks a PR; SwiftLint runs only by hand.
- audio/realtime › audio tap does not call DispatchQueue.main.async (008): `Verborra/Services/AudioCaptureService.swift:687`, `:697` (auto-stop from the tap).
- audio/realtime › no locks, allocations or actor hops in the audio callback (008): `Verborra/Services/AudioCaptureService.swift:670` writes the debug WAV file from the tap when debug audio is on.
- ui/texts › Russian texts use Russian words, not jargon or Anglicisms (003-172): "промпт" in `settings.tab.prompts`, `settings.prompts.*`, `controlbar.menu.prompt` of `Verborra/Localizable.xcstrings`.
- ui/texts › error texts state only the problem (003-173): `error.modelNotSupported`, `error.modelUnavailable.text`, `error.recordingStartFailed`, `error.silenceDetected` also tell the user what to do.
- ui/texts › technical terms are not translated (003-162): `settings.hotkeys.needsAccessibility` (ru) says "Универсальный доступ", `error.accessibilityNotGranted` keeps "Accessibility".
- quality/code › UI tests recommended for critical scenarios (C-066): there are no UI tests (a recommendation, not a MUST).
- logging/implementation › logging call never blocks the caller / log-file-max-size: `LogFileManager.rotateIfNeeded` reads file attributes on every write (spec 007 wanted an in-memory counter; archived, not a rule).
- product/principles › hotkey to recording latency (C-030, ≤ 300 ms): spec 015 lets the automatic retry and the Bluetooth switch take up to about 5 s (015-112, archived as the loser); the recovery paths exceed the MUST.

## Questions for the owner

1. **os_log privacy (C-106).** The constitution requires `privacy: .private` for confidential values; the code logs everything `.public` and masks with `SensitiveMasker` instead. The rule is kept as written. Fix the code, or change the rule (with an ADR)?
2. **Recognized text in logs (C-105).** The constitution forbids logging recognized text; `TranscriptionService.swift:94` logs its first 500 characters in DEBUG. Spec 007 says both (plan.md:148 "first 500", research.md:106 "length only"). The rule is kept; fix the code?
3. **CI (C-124).** The stack names "Xcode Cloud or GitHub Actions"; there is no CI, so the PR rules (SwiftLint, no warnings) are checked by nobody. Keep the rule as a gap to close, or drop CI from the stack?
4. **Where to justify a dependency or an entitlement (C-025, C-050).** The constitution says "in `research.md` of the feature". The map moves it to "the plan of the feature in `docs/plans/`". Or should it be an ADR?
5. **Bookmarks entitlement (C-049).** `com.apple.security.files.bookmarks.app-scope` came with the App Sandbox (009-101); with no sandbox, is it still needed? (rule `minimal entitlements`)
6. **Debug audio from the audio tap.** `AudioCaptureService.swift:670` writes the WAV file inside the tap. Accept it as the debug-only exception, or move the write off the real-time thread?
7. **App Sandbox in old specs.** 001, 009, 010 say the sandbox is on; constitution 2.0.2 and the entitlements say off. The map follows the constitution and the code (the spec rows are `dropped`). Confirm.
8. **Light theme only (005).** The recording window has a fixed light palette; HIG expects Dark Mode. Archived as a detail of 005. Should it be a rule (or a known gap)?
9. **User-written text in DEBUG logs (012-021).** Vocabulary and Personal Preferences are logged at DEBUG as "non-secret". Archived. Should they count as confidential?
10. **Who changes rules.** C-126 says changes to principles need the explicit approval of the project owner: `docs/rules/README.md` will say "the project owner" in "Who changes rules". Confirm.
11. **New ADRs 0001 and 0002**: accept as `proposed`?
12. **Open tasks of the other specs** (see Plan): which become issues, which are dropped? T049 of 014 looks done.
13. **Branches**: the inventory has no `branch` rows (no remote branch changes `specs/` or `.specify/`). Nothing to merge first.
14. **Spec details kept as rules.** The map makes rules of choices that specs made for the whole project and the code still follows (prompts, logging internals, audio thread, storage, localization, texts, OpenAI requests, global shortcuts, login item, model catalog). Check the rule files list: drop any you see as one feature's detail.
15. **`VerborraTests/Services/LanguageResolutionTests.swift`** still names `PromptEnhancer` / `skipResponseLanguageSection` (014 facts); `CHECK_CMD` in stage 5 will show whether it builds.
16. **Hotkey latency on recovery paths (015-112).** Spec 015 allows more than 300 ms on the retry and Bluetooth paths; the constitution's MUST NOT has no exception. The rule stays as written. Amend C-030 (with an ADR), or treat the recovery paths as a defect?
17. **Hotkey mechanism (C-013 vs C-119).** C-013 says "via the Accessibility API / CGEvent"; the stack (C-119) and the code use Carbon `RegisterEventHotKey` for non-Fn shortcuts. Both rules are kept as written; should C-013 name Carbon?

## Count

Facts: 2968.

By kind: decision 1139, rule 879, number 306, project 293, history 214, process 137.

By `goes to`: archive 2087, rule 687, dropped 129, agents 35, limits 27, adr 3.

## Answers of the owner

Dry run: these answers and the approval come from the agent that runs the rehearsal, not from the owner.

1, 2, 6, 16. Keep each rule as the source says; list the code under "Code that breaks a rule". No code change in this PR.
3. Keep the rule; the missing CI goes under "Code that breaks a rule" and "Steps by hand".
4. The plan of the task in `docs/plans/`, and an ADR when the choice is hard to reverse. Say in the rule that `research.md` of the feature was the old place.
5. Keep the rule and the entitlement; ask in the PR body.
7. Confirmed.
8. Archive it; name it as a known gap in the PR body.
9. Archive.
10. Confirmed.
11. They stay `proposed`; the owner accepts them in review.
12. The owner decides later.
13. Nothing to do.
14. Keep the map as it is.
15. Nothing to do here.
17. Keep both as written; ask in the PR body.
