---
description: Built-in system prompts, their storage and translations, and how the LLM system prompt is assembled
paths: ["Verborra/**"]
---

# System prompts

### Rule: response-language override is in-memory only
The floating-window response-language override is in-memory only on `RecordingViewModel`.
Why: docs/speckit_archive/CLAUDE-speckit-block.md:44
Enforced: VerborraTests/ViewModels/DictationFlowTests.swift
### Rule: system prompts cannot be edited or deleted
System prompts MUST be protected from editing and deletion.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:20
Enforced: VerborraTests/SystemPromptTests.swift
### Rule: system prompt texts are hardcoded in Swift, not in String Catalogs
Store system prompt content and its translations into all 10 supported languages (en, ru, es, fr, de, pt, zh, ja, ko, it) in a hardcoded Swift dictionary in application code, not in localization or resource files, and switch it programmatically when the language changes.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:224, docs/speckit_archive/specs/003-multilanguage-support/plan.md:93
Enforced: VerborraTests/SystemPromptTests.swift
### Rule: system prompts are registered in SystemPromptRegistry
The architecture must support adding other system prompts: define each as a `SystemPromptDefinition` struct registered in the enum registry `SystemPromptRegistry`.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:226, docs/speckit_archive/specs/003-multilanguage-support/research.md:43
Enforced: VerborraTests/SystemPromptTests.swift
### Rule: user prompts are never translated or rewritten
Never translate user-created prompts after an update: they remain as-is; only the interface is translated.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:146
Enforced: VerborraTests/Services/PromptsStoreTests.swift
### Rule: system prompts are translated into every interface language
When a new interface language is added, translations for it MUST be added to all system prompts.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:149
Enforced: VerborraTests/SystemPromptTests.swift
### Rule: each prompt section opens with a MUST instruction
Every instruction section added to the system prompt (Personal Preferences, Vocabulary Replacements, Response Language) MUST contain an introductory instruction with the keyword MUST (the code writes it as a `[MUST]` prefix), in a consistent style across sections.
Why: docs/speckit_archive/specs/012-vocabularies/spec.md:39, docs/speckit_archive/specs/012-vocabularies/research.md:139
Enforced: VerborraTests/Services/LanguageResolutionTests.swift
### Rule: RFC 2119 obligation keywords in prompt instructions
All instructions added to the LLM system prompt (from Vocabularies and Personal Preferences) MUST use a single obligation standard based on RFC 2119 and the OpenAI GPT-4.1 Prompting Guide: MUST / MUST NOT is a mandatory requirement the model cannot ignore; SHOULD / SHOULD NOT is a recommendation that allows deviation when there is a compelling reason. In the sections named by `[MUST] only, never [MUST NOT]` (spec 014, later) only `[MUST]` is used.
Why: docs/speckit_archive/specs/012-vocabularies/spec.md:32-35, docs/speckit_archive/specs/012-vocabularies/spec.md:335
Enforced: VerborraTests/Services/LanguageResolutionTests.swift
### Rule: each prompt section starts with a level-2 Markdown heading
Every instruction section in the system prompt MUST begin with a level-2 Markdown heading (`##`).
Why: docs/speckit_archive/specs/012-vocabularies/spec.md:38
Enforced: VerborraTests/Services/LanguageResolutionTests.swift
### Rule: directive prompt style without ALL CAPS or bribes
Every instruction section MUST use a consistent style: clear, directive sentences without excessive wording, no ALL CAPS and no "bribe" tricks (per the OpenAI GPT-4.1 Prompting Guide).
Why: docs/speckit_archive/specs/012-vocabularies/spec.md:40
### Rule: exactly one Response Instruction on the first voice turn only
On first voice turns, exactly one of `DoNotAnswerInstruction` (toggle OFF) or `AnswerQuestionInstruction` (toggle ON) fires as section 4, never both, never neither; enforce the exclusion inside `build(_:)` with `if / else if`, checking `injectDoNotAnswer` first. Continuation turns get no section 4 and no "do not answer" instruction.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:69, docs/speckit_archive/specs/014-voice-level-and-language/plan.md:139
Enforced: VerborraTests/Models/ChatSessionTests.swift (ChatSessionPayloadTests: testInjection_whenFirstVoiceTurnAndAnswerOff_addsDoNotAnswer, testInjection_whenAnswerOn_doesNotAddInstruction, testInjection_whenNotFirstVoiceTurn_doesNotAddInstruction)
### Rule: continuation turns use a minimal chat-mode system prompt
For every message after the first voice turn (`isFirstVoiceTurn == false`, always for `sendMessage`), `ChatSession.prepareMessagesForLLM` MUST NOT send the user's dictation prompt and substitutes the minimal chat-mode system message `"You are a helpful assistant. Respond in <textLanguage.displayName>."`, keeping the `Respond in <lang>` pin so the model does not switch to the chat input's language; pass the whole dialogue history (original transcription and first formatted reply) unchanged as regular chat history.
Why: docs/speckit_archive/specs/013-dictation-flow-rework/research.md:195, docs/speckit_archive/specs/013-dictation-flow-rework/spec.md:17
Enforced: VerborraTests/Models/ChatSessionTests.swift (ChatSessionPayloadTests: testContinuation_dropsDictationPrompt_keepsChatMode)
### Rule: assemble every system prompt in SystemPromptBuilder.build
`SystemPromptBuilder.build(_: Input) -> String` is the only place that assembles a dictation-style system prompt, with the same shape and section order for every formatting call on every code path; every caller funnels through it, calling `build(...)` first and passing the result to the service as `systemPrompt`; never patch the prompt per call outside the builder.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:56-58, docs/speckit_archive/specs/014-voice-level-and-language/plan.md:13
### Rule: fixed section order
Assemble the prompt in this fixed order: base prompt (always English) → `## Personal Preferences` (only if non-empty) → `## Vocabulary Replacements` (only if entries exist) → `## Response Instruction` (only on the first voice turn; the plan's "only if `injectDoNotAnswer`" was amended by spec 014, see "exactly one Response Instruction on the first voice turn only") → `## Response Language Override` (always last).
Why: docs/speckit_archive/specs/014-voice-level-and-language/plan.md:13, docs/speckit_archive/specs/014-voice-level-and-language/spec.md:51-53
### Rule: formatting services send the assembled prompt unchanged
`FormattingService` and `StreamingFormattingService` accept an already-assembled system prompt and send it unchanged, fully decoupled from prompt assembly: `format(text:systemPrompt:textLanguage:model:)` and `streamFormat(text:systemPrompt:textLanguage:model:)`, with no `vocabularyEntries`, `personalPreferences` or `skipResponseLanguageSection` parameters.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:58, docs/speckit_archive/specs/014-voice-level-and-language/plan.md:13
Enforced: VerborraTests/Services/FormattingServiceTests.swift
### Rule: directives in English with the target language name interpolated
Write the directive strings of `TranslateToTargetInstruction` and `DoNotAnswerInstruction` in English only, with no per-locale `translations` tables; communicate the target language by interpolating its English name (e.g. "Spanish", "Russian", "Japanese"), because behavioural rules are most reliably followed when phrased in English.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:45, docs/speckit_archive/specs/014-voice-level-and-language/plan.md:13
Enforced: VerborraTests/Models/TranslateToTargetInstructionTests.swift
### Rule: [MUST] only, never [MUST NOT]
System-prompt rules in Personal Preferences, Vocabulary Replacements, Response Instruction and Response Language Override use `[MUST]` only, never `[MUST NOT]`; rewrite each former `[MUST NOT]` as `[MUST]` with "never", "strictly", "only" or "without exception".
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:47
### Rule: answer mode keeps only the output-language bullet
`TranslateToTargetInstruction.text(for:allowAnswering:)` with `allowAnswering = !input.injectDoNotAnswer` (derived by the builder): when `true` (toggle ON, or a chat continuation) emit only the first bullet "[MUST] Return the response text in `<TARGET>`" and drop the echo/translate bullet; when `false` (echo mode) emit both bullets.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:67, docs/speckit_archive/specs/014-voice-level-and-language/plan.md:137
Enforced: VerborraTests/Models/TranslateToTargetInstructionTests.swift
### Rule: no post-hoc language detection or retry
If the LLM ignores the language directive, accept the output as-is; the system MUST NOT perform post-hoc language detection, retry, or warn the user.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:31
### Rule: base prompt always English
Section 1 is the base prompt, always the English locale: on the first voice turn use `selectedPrompt.contentForLanguage(.en)` regardless of the resolved target language.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:46, docs/speckit_archive/specs/014-voice-level-and-language/spec.md:50
Enforced: VerborraTests/ViewModels/DictationFlowTests.swift
### Rule: Response Language Override always last
Enforce the output language solely by the trailing `## Response Language Override` section, always last (section 5) for maximum LLM weight on small models.
Why: docs/speckit_archive/specs/014-voice-level-and-language/spec.md:54
Enforced: VerborraTests/Services/LanguageResolutionTests.swift
