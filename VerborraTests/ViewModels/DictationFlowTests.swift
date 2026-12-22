import XCTest
@testable import Verborra

// MARK: - DictationFlowTests
//
// Covers behavioural integration of the v0.13 dictation flow:
//   - first voice turn with answerQuestionsInFirstMessage=false
//     injects DoNotAnswerInstruction into the streamed system prompt.
//   - continuation `sendMessage` carries the full session history
//     and does NOT contain DoNotAnswerInstruction.
//   - `sendMessage` is a no-op while the last assistant message is
//     still streaming.
//   - edited `message.content` is reflected in the next `sendMessage`
//     payload.

// MARK: - Mocks (unique class names to avoid collisions with existing test mocks)

private final class DFMockStreamingService: StreamingFormattingServiceProtocol {
    /// Tokens to yield for each `streamChat` invocation.
    var streamChatTokens: [String] = ["ok"]
    /// Tokens to yield for each `streamFormat` invocation.
    var streamFormatTokens: [String] = ["formatted"]
    /// When set, every stream finishes with this error after its tokens.
    var streamError: Error?

    /// Captured payloads, in invocation order.
    var streamChatCalls: [[(role: String, content: String)]] = []
    var streamFormatCalls: [(text: String, systemPrompt: String)] = []
    var formatCalls: Int = 0
    var cancelStreamCalls: Int = 0

    // MARK: FormattingServiceProtocol
    func format(text: String, systemPrompt: String, textLanguage: SupportedLanguage, model: LLMModel) async throws -> String {
        formatCalls += 1
        return "formatted-fallback"
    }

    // MARK: StreamingFormattingServiceProtocol
    func streamFormat(
        text: String,
        systemPrompt: String,
        textLanguage: SupportedLanguage,
        model: LLMModel
    ) -> AsyncThrowingStream<String, Error> {
        streamFormatCalls.append((text, systemPrompt))
        let tokens = streamFormatTokens
        let error = streamError
        return AsyncThrowingStream { continuation in
            for token in tokens { continuation.yield(token) }
            continuation.finish(throwing: error)
        }
    }

    func streamChat(
        messages: [(role: String, content: String)],
        model: LLMModel
    ) -> AsyncThrowingStream<String, Error> {
        streamChatCalls.append(messages)
        let tokens = streamChatTokens
        let error = streamError
        return AsyncThrowingStream { continuation in
            for token in tokens { continuation.yield(token) }
            continuation.finish(throwing: error)
        }
    }

    func cancelStream() { cancelStreamCalls += 1 }
}

private final class DFMockTranscriptionService: TranscriptionServiceProtocol {
    var mockResult: String = "hello?"
    func transcribe(audioData: Data, language: SupportedLanguage?, model: STTModel) async throws -> String {
        return mockResult
    }
}

private final class DFMockFormattingService: FormattingServiceProtocol {
    var formatCalls = 0
    func format(text: String, systemPrompt: String, textLanguage: SupportedLanguage, model: LLMModel) async throws -> String {
        formatCalls += 1
        return "fallback-format"
    }
}

private final class DFMockPasteService: PasteServiceProtocol {
    func pasteText(_ text: String) async throws {}
    func copyToClipboard(_ text: String) {}
    func copyPlainTextToClipboard(_ markdownText: String) {}
    func pastePlainText(_ markdownText: String) async throws {}
}

// MARK: - Test Suite

@MainActor
final class DictationFlowTests: XCTestCase {

    // MARK: - Helpers

    private func makeViewModel(
        streamingService: DFMockStreamingService,
        transcriptionService: DFMockTranscriptionService = DFMockTranscriptionService(),
        formattingService: DFMockFormattingService = DFMockFormattingService()
    ) -> (RecordingViewModel, PromptsStore) {
        let keychain = MockKeychainService()
        try? keychain.save("sk-test", forKey: "openai-api-key")
        let settings = AppSettings(keychainService: keychain)

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("dictation-flow-prompts-\(UUID().uuidString).json")
        let promptsStore = PromptsStore(fileURL: tempURL)

        let provider = MockAudioDeviceProvider()
        provider.mockDevices = []
        let audioDeviceManager = AudioDeviceManager(provider: provider, settings: settings)

        let vm = RecordingViewModel(
            audioCaptureService: MockAudioCaptureService(),
            transcriptionService: transcriptionService,
            formattingService: formattingService,
            pasteService: DFMockPasteService(),
            settings: settings,
            promptsStore: promptsStore,
            audioDeviceManager: audioDeviceManager,
            streamingService: streamingService
        )
        return (vm, promptsStore)
    }

    private func makeSession(
        on vm: RecordingViewModel,
        with prompt: SystemPrompt,
        voice: SupportedLanguage = .en,
        text: SupportedLanguage = .en
    ) -> ChatSession {
        let session = ChatSession(
            systemPrompt: prompt,
            voiceLanguage: voice,
            textLanguage: text
        )
        vm.chatSession = session
        vm.selectedPrompt = prompt
        vm.selectedVoiceLanguage = voice
        vm.selectedTextLanguage = text
        vm.windowPhase = .postProcessing
        return session
    }

    // MARK: - Continuation sendMessage carries full history without injection

    func test_US2_sendMessage_carriesFullHistory_withoutDoNotAnswer() async throws {
        let stream = DFMockStreamingService()
        let (vm, _) = makeViewModel(streamingService: stream)

        let prompt = SystemPrompt(
            name: "Q&A",
            content: "Base",
            answerQuestionsInFirstMessage: true
        )
        let session = makeSession(on: vm, with: prompt, voice: .en, text: .en)

        // Pre-populate a prior voice turn worth of history.
        session.addMessage(ChatMessage(role: .transcription, content: "first voice"))
        session.addMessage(ChatMessage(role: .assistant, content: "first answer"))

        vm.inputText = "follow-up question"
        vm.sendMessage()

        // Await streaming completion.
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(stream.streamChatCalls.count, 1, "Continuation must go through streamChat once")
        let payload = stream.streamChatCalls.first!
        XCTAssertEqual(payload.first?.role, "system")
        XCTAssertFalse(payload.first!.content.contains("## Response Instruction"), "Continuation must NOT inject a Response Instruction")
        // Expected order: [system, transcription→user, assistant, user(new), assistant(placeholder)]
        // Note: the placeholder assistant is also added by sendMessage; it lives at the tail.
        let lastUser = payload.last(where: { $0.role == "user" })?.content
        XCTAssertEqual(lastUser, "follow-up question", "Last user message must be the new send")
        let userContents = payload.filter { $0.role == "user" }.map(\.content)
        XCTAssertTrue(userContents.contains("first voice"), "Full history must include earlier voice turn")
    }

    // MARK: - No parallel send while streaming

    func test_US3_sendMessage_blockedWhileStreaming() async throws {
        let stream = DFMockStreamingService()
        let (vm, _) = makeViewModel(streamingService: stream)
        let prompt = SystemPrompt(name: "P", content: "Base")
        let session = makeSession(on: vm, with: prompt)

        // Inject a streaming assistant message manually.
        let streamingAssistant = ChatMessage(role: .assistant, content: "in-progress", isStreaming: true)
        session.addMessage(streamingAssistant)

        vm.inputText = "second"
        vm.sendMessage()

        // No new streamChat call should have been issued.
        try await Task.sleep(nanoseconds: 20_000_000)
        XCTAssertEqual(stream.streamChatCalls.count, 0, "sendMessage must be a no-op while assistant is streaming")
        // Defensive: inputText should NOT have been cleared by a bypassed send.
        XCTAssertEqual(vm.inputText, "second")
    }

    // MARK: - Edited message content reaches the next payload

    func test_US3_editedMessage_reflectedInNextSendPayload() async throws {
        let stream = DFMockStreamingService()
        let (vm, _) = makeViewModel(streamingService: stream)
        let prompt = SystemPrompt(name: "P", content: "Base")
        let session = makeSession(on: vm, with: prompt)

        let original = ChatMessage(role: .user, content: "remember 42")
        session.addMessage(original)
        session.addMessage(ChatMessage(role: .assistant, content: "ok"))

        // Simulate onConfirmEdit: mutate content in place.
        original.content = "remember 99"

        vm.inputText = "what was it?"
        vm.sendMessage()

        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(stream.streamChatCalls.count, 1)
        let payload = stream.streamChatCalls.first!
        // First non-system message in the payload should be the edited "remember 99"
        let firstUser = payload.first(where: { $0.role == "user" })
        XCTAssertEqual(firstUser?.content, "remember 99", "Edited content must be sent")
    }

    // MARK: - First voice turn injects DoNotAnswer
    //
    // Goes through `stopRecording()`: the mock capture returns audio, the mock
    // transcription returns text, and the first voice turn streams through
    // `streamChat` with the system prompt built by `SystemPromptBuilder`.

    func test_US1_firstVoiceTurn_injectsDoNotAnswerInBasePrompt_english() async throws {
        let stream = DFMockStreamingService()
        let (vm, _) = makeViewModel(streamingService: stream)
        let definition = SystemPromptDefinition.simpleVoiceToText
        let prompt = SystemPrompt(
            name: "Dictation",
            content: definition.content(for: .ru),
            isSystem: true,
            systemId: definition.id
        )
        _ = makeSession(on: vm, with: prompt, voice: .ru, text: .ru)

        vm.state = .recording(duration: 3, remaining: 10)
        vm.stopRecording()

        // Wait on the call itself, not a fixed sleep: the flow crosses several awaits.
        let deadline = Date().addingTimeInterval(5)
        while stream.streamChatCalls.isEmpty && Date() < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }

        XCTAssertEqual(stream.streamChatCalls.count, 1, "First voice turn must stream through streamChat once")
        let system = try XCTUnwrap(stream.streamChatCalls.first?.first)
        XCTAssertEqual(system.role, "system")
        // Personal Preferences and Vocabulary come from the real settings and store, so only
        // prefix, contains and suffix are checked.
        XCTAssertTrue(system.content.hasPrefix(definition.content(for: .en)), "Base prompt must be English")
        XCTAssertTrue(
            system.content.contains(DoNotAnswerInstruction.text),
            "First voice turn with answerQuestionsInFirstMessage=false must inject DoNotAnswerInstruction"
        )
        XCTAssertTrue(
            system.content.hasSuffix(TranslateToTargetInstruction.text(for: .ru)),
            "Response Language Override must be last"
        )
    }

    // MARK: - An account out of credit gets no fallback request (issue #58)

    /// Waits until the pipeline has left the transcribing and formatting states.
    private func waitForPipeline(_ vm: RecordingViewModel) async throws {
        let deadline = Date().addingTimeInterval(5)
        while vm.state == .transcribing || vm.state == .formatting, Date() < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    func test_outOfCredit_onTheFirstVoiceTurn_makesNoFallbackRequest() async throws {
        let stream = DFMockStreamingService()
        stream.streamError = RecordingError.outOfCredit
        let formatting = DFMockFormattingService()
        let (vm, _) = makeViewModel(streamingService: stream, formattingService: formatting)
        _ = makeSession(on: vm, with: SystemPrompt(name: "P", content: "Base"))

        vm.state = .recording(duration: 3, remaining: 10)
        vm.stopRecording()
        try await waitForPipeline(vm)

        XCTAssertEqual(stream.streamChatCalls.count, 1)
        XCTAssertEqual(formatting.formatCalls, 0)
        XCTAssertEqual(vm.state, .error(.outOfCredit))
    }

    func test_outOfCredit_onRetryWithKeptAudio_makesNoFallbackRequest() async throws {
        let stream = DFMockStreamingService()
        stream.streamError = RecordingError.outOfCredit
        let transcription = DFMockTranscriptionService()
        let formatting = DFMockFormattingService()
        let (vm, _) = makeViewModel(
            streamingService: stream, transcriptionService: transcription, formattingService: formatting
        )
        _ = makeSession(on: vm, with: SystemPrompt(name: "P", content: "Base"))

        // An empty transcription keeps the audio, so Retry sends it again through `streamFormat`.
        transcription.mockResult = ""
        vm.state = .recording(duration: 3, remaining: 10)
        vm.stopRecording()
        try await waitForPipeline(vm)
        XCTAssertEqual(vm.state, .error(.emptyTranscription))

        transcription.mockResult = "hello?"
        vm.retryFromError()
        try await waitForPipeline(vm)

        XCTAssertEqual(stream.streamFormatCalls.count, 1)
        XCTAssertEqual(formatting.formatCalls, 0)
        XCTAssertEqual(vm.state, .error(.outOfCredit))
    }

    // MARK: - A blocked region gets no fallback request (issue #56)

    func test_regionNotSupported_onTheFirstVoiceTurn_makesNoFallbackRequest() async throws {
        let stream = DFMockStreamingService()
        stream.streamError = RecordingError.regionNotSupported
        let formatting = DFMockFormattingService()
        let (vm, _) = makeViewModel(streamingService: stream, formattingService: formatting)
        _ = makeSession(on: vm, with: SystemPrompt(name: "P", content: "Base"))

        vm.state = .recording(duration: 3, remaining: 10)
        vm.stopRecording()
        try await waitForPipeline(vm)

        XCTAssertEqual(stream.streamChatCalls.count, 1)
        XCTAssertEqual(formatting.formatCalls, 0)
        XCTAssertEqual(vm.state, .error(.regionNotSupported))
    }

    func test_regionNotSupported_onRetryWithKeptAudio_makesNoFallbackRequest() async throws {
        let stream = DFMockStreamingService()
        stream.streamError = RecordingError.regionNotSupported
        let transcription = DFMockTranscriptionService()
        let formatting = DFMockFormattingService()
        let (vm, _) = makeViewModel(
            streamingService: stream, transcriptionService: transcription, formattingService: formatting
        )
        _ = makeSession(on: vm, with: SystemPrompt(name: "P", content: "Base"))

        // An empty transcription keeps the audio, so Retry sends it again through `streamFormat`.
        transcription.mockResult = ""
        vm.state = .recording(duration: 3, remaining: 10)
        vm.stopRecording()
        try await waitForPipeline(vm)
        XCTAssertEqual(vm.state, .error(.emptyTranscription))

        transcription.mockResult = "hello?"
        vm.retryFromError()
        try await waitForPipeline(vm)

        XCTAssertEqual(stream.streamFormatCalls.count, 1)
        XCTAssertEqual(formatting.formatCalls, 0)
        XCTAssertEqual(vm.state, .error(.regionNotSupported))
    }

    // MARK: - Response-language override is in-memory only

    func test_changeTextLanguage_doesNotPersistToSettings() {
        let stream = DFMockStreamingService()
        let (vm, _) = makeViewModel(streamingService: stream)
        let prompt = SystemPrompt(name: "P", content: "Base")
        let session = makeSession(on: vm, with: prompt)

        let before = vm.settings.globalTextLanguage
        let other: SupportedLanguage = before == .fr ? .de : .fr
        vm.changeTextLanguage(other)

        XCTAssertEqual(vm.selectedTextLanguage, other)
        XCTAssertEqual(session.textLanguage, other)
        XCTAssertEqual(vm.settings.globalTextLanguage, before, "Override must not be written to settings")
    }
}
