---
description: Privacy of audio, API key, network, telemetry, clipboard and dictation or chat history
always: true
---

# Privacy

### Rule: maximum protection for audio and keys
Audio data and API keys MUST be handled with maximum protection.
Why: docs/speckit_archive/constitution.md:94-95

### Rule: audio goes directly to OpenAI
The audio recording MUST be transmitted directly to the OpenAI API.
Why: docs/speckit_archive/constitution.md:97

### Rule: no audio on disk
The audio recording MUST NOT be saved to disk (in-memory buffer only); the only exception is debug audio the user has enabled (see the rules below).
Why: docs/speckit_archive/constitution.md:97-98

### Rule: debug audio only when the user enables it
Exception: for debugging purposes, audio MAY be saved to disk in WAV format, if the user has explicitly enabled this option in Advanced Settings.
Why: docs/speckit_archive/constitution.md:99-101
Enforced: VerborraTests/AudioFileWriterTests.swift

### Rule: debug audio off by default
By default, debug audio saving MUST be disabled.
Why: docs/speckit_archive/constitution.md:102

### Rule: no API key in UserDefaults, plist or plain text
Storing the API key in UserDefaults, plist, or plain text is PROHIBITED.
Why: docs/speckit_archive/constitution.md:104

### Rule: HTTPS with TLS 1.2 or higher
Network requests MUST use HTTPS (TLS 1.2+).
Why: docs/speckit_archive/constitution.md:108

### Rule: no telemetry without consent
The application MUST NOT collect telemetry or analytics without the user's explicit consent. One exception: anonymous usage statistics (rule `logging/analytics`) are on by default, are announced on the last onboarding step, in the release notes and in Settings › Advanced, and send nothing on a new install until onboarding ends with them ticked.
Why: docs/speckit_archive/constitution.md:109-110, ADR-0008

### Rule: error reports only after consent, never content
Send crash and error reports to Sentry only after the user opted in, and never with audio, dictated or selected text, transcripts, LLM output, prompts, vocabulary, clipboard content, API keys, device names or the user's name; rule `logging/error-reporting` says how.
Why: ADR-0007
Enforced: VerborraTests/Logging/ErrorReportScrubberTests.swift

### Rule: usage statistics are anonymous and never content
Usage statistics carry only the fixed events and values of `AnalyticsEvent` and a random install ID; never audio, dictated or selected text, transcripts, LLM output, chat text, prompt names or text, vocabulary, clipboard content, API keys, file paths, device or microphone names, the user's name or the time zone, and no person profile; rule `logging/analytics` says how.
Why: ADR-0008
Enforced: VerborraTests/Services/AnalyticsServiceTests.swift, VerborraTests/Models/AnalyticsEventTests.swift

### Rule: restore the user's clipboard after paste
Restore the user's clipboard after paste: snapshot, paste, wait 200 ms, then restore, with a `changeCount` check.
Why: docs/speckit_archive/specs/001-voice-input/research.md:186

### Rule: no dictation history stored
Store no recording history: each recording is one-time, and after insertion or closing the overlay the text is deleted.
Why: docs/speckit_archive/specs/001-voice-input/spec.md:27, docs/speckit_archive/specs/001-voice-input/spec.md:578

### Rule: chat history in memory only, deleted on window close
Keep the chat history of `ChatSession` in memory only, for the session's lifecycle from opening to closing the window; on close delete the entire history and never preserve it between sessions.
Why: docs/speckit_archive/specs/005-recording-window-redesign/spec.md:286, docs/speckit_archive/specs/005-recording-window-redesign/spec.md:322, docs/speckit_archive/specs/013-dictation-flow-rework/plan.md:38
Enforced: VerborraTests/Models/ChatSessionTests.swift

### Rule: debug audio only to a user-selected folder
Write debug audio files only to the folder selected by the user.
Why: docs/speckit_archive/specs/009-audio-device-selector/research.md:213
