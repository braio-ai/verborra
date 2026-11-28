---
description: OpenAI transcription and chat requests, per-model request options, model errors and model selection migration
paths: ["Verborra/Services/**", "Verborra/Models/**"]
---

# OpenAI integration

### Rule: audio upload under the file size limit
Keep the recording file sent for transcription within 25 MB (`AudioCaptureService.maxFileSize`) (see limits.md › max-recording-file).
Why: docs/speckit_archive/specs/001-voice-input/plan.md:19, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:315
Enforced: VerborraTests/Services/TranscriptionServiceTests.swift

### Rule: transcription uses response_format json
The code MUST use `response_format: "json"` for compatibility with all transcription models (gpt-4o-mini-transcribe and gpt-4o-transcribe accept only json or text; srt, verbose_json and vtt are not supported).
Why: docs/speckit_archive/specs/001-voice-input/research.md:321, docs/speckit_archive/specs/001-voice-input/research.md:118
Enforced: VerborraTests/Services/TranscriptionServiceTests.swift

### Rule: request timeouts
Use a 60 s timeout for transcription requests (see limits.md › transcription-timeout) and the chat timeout for formatting requests (see limits.md › chat-timeout).
Why: docs/speckit_archive/specs/001-voice-input/verification/issues.md:124
Enforced: VerborraTests/Services/TranscriptionServiceTests.swift

### Rule: retry only on 429 and 5xx
Retry transcription and formatting (`FormattingService.performWithRetry`) requests only on `429` and `5xx` (`500...599`); other 4xx errors should not be retried.
Why: docs/speckit_archive/specs/001-voice-input/verification/issues.md:124, docs/speckit_archive/specs/014-voice-level-and-language/plan.md:163
Enforced: VerborraTests/Services/TranscriptionServiceTests.swift

### Rule: omit temperature for models that do not support it
Both request builders (`StreamingFormattingService.buildRequest`, `FormattingService.format`) omit the `temperature` key from the JSON body entirely when `LLMModel.supportsTemperature` is `false`; new models get `supportsTemperature = false` while temperature support is not confirmed.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:78, docs/speckit_archive/specs/014-voice-level-and-language/plan.md:157
Enforced: VerborraTests/LLMModelTests.swift, VerborraTests/Services/StreamingFormattingServiceTests.swift

### Rule: adding a model updates every per-model table
When adding a model, update every per-model place: the enum, `displayName`, `infoDescription`, `supportsTemperature`, `reasoningEffort`, `TokenEstimator.contextLimit(for:)`, and `Localizable.xcstrings` (`en` + `ru`, with inline pricing where OpenAI publishes it).
Why: docs/speckit_archive/specs/014-voice-level-and-language/plan.md:161
Enforced: VerborraTests/LLMModelTests.swift

### Rule: removed models are migrated at launch by ModelSelectionMigrator
A one-shot `ModelSelectionMigrator` runs at launch, before any UI or request reads the settings, over UserDefaults `selectedSTTModelRawValue` / `selectedLLMModelRawValue`: (1) saved value present but not a current case → write the new default and log `Model selection migrated` at INFO (old → new, reason `removed`); (2) no saved value but `onboardingCompleted` saved → write the new default and log it (old = `gpt-4o-mini-transcribe` / `gpt-5.1`, reason `inheritedDefault`); (3) fresh install (no keys) → write nothing. Steps 1–2 are idempotent, so no version flag. The switch is silent: told to the user only in the diagnostic log, with no fallback model and no UI notice.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:337-342, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:16
Enforced: VerborraTests/Models/ModelSelectionMigratorTests.swift

### Rule: request options are set per exact model ID in the LLMModel capability table
Set request options per model in the `LLMModel` capability table keyed by exact model ID (`supportsTemperature`, `reasoningEffort`), not by a model-family heuristic: each new reasoning model sends its lowest supported `reasoning_effort` and omits `temperature`; reasoning effort must be per model because sending `none` to 6.1 Sol or Astra fails.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:307, docs/speckit_archive/specs/015-reliability-shortcuts-models/spec.md:11
Enforced: VerborraTests/LLMModelTests.swift, VerborraTests/Services/FormattingServiceTests.swift

### Rule: transcription language field shape is chosen per model
Choose the shape of the transcription language field per model (`STTModel.languageField`): GPT Transcribe sends `languages[]` instead of `language`; with "auto", send no language field.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:317, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:16
Enforced: VerborraTests/Services/TranscriptionServiceTests.swift

### Rule: unavailable model raises modelUnavailable naming the model, no retry or fallback
Raise `RecordingError.modelUnavailable(modelName: String, kind: .speechToText | .text)`, naming the model, when OpenAI returns 404, or 400/403 with `error.code` `model_not_found` or `model_not_available`; do not retry and do not fall back to another model (if OpenAI rejects GPT Transcribe for an account, show the usual error only); log it at ERROR with method, model ID, code and OpenAI's message.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:327, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:331
Enforced: VerborraTests/Services/FormattingServiceTests.swift, VerborraTests/Services/TranscriptionServiceTests.swift

### Rule: reasoning models send their lowest supported reasoning_effort
Each new text model sends an explicit `reasoning_effort` set to its lowest supported value, so formatting latency on the new models stays in line with today's.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:297, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:38
Enforced: VerborraTests/LLMModelTests.swift

### Rule: only the Chat Completions and Audio Transcriptions APIs
Use only the OpenAI Chat Completions and Audio Transcriptions APIs.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:40

### Rule: send a request setting only when confirmed for the model
Send a request setting only when it is confirmed for the model (FR-035), so omitting it never causes a 400.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:311
Enforced: VerborraTests/Services/FormattingServiceTests.swift
