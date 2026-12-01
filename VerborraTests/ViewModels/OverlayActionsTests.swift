import XCTest
@testable import Verborra

// MARK: - OverlayActionsTests (issue #5)
//
// Cancel during processing returns the window to Ready; closing the window stops the pipeline;
// a notice's OK clears the error.

// MARK: - Mocks (unique names, as in DictationFlowTests)

/// Transcription that waits until the test releases it.
private final class OAGatedTranscription: TranscriptionServiceProtocol {
    var result: Result<String, Error> = .success("hello there")
    var suspends = true
    private(set) var calls = 0
    private var continuation: CheckedContinuation<Void, Never>?
    var isWaiting: Bool { continuation != nil }

    func transcribe(audioData: Data, language: SupportedLanguage?, model: STTModel) async throws -> String {
        calls += 1
        if suspends {
            await withCheckedContinuation { continuation = $0 }
        }
        return try result.get()
    }

    func release() {
        continuation?.resume()
        continuation = nil
    }
}

/// Streaming whose first `streamChat` call yields nothing until `cancelStream()` or `release()`.
private final class OAGatedStreaming: StreamingFormattingServiceProtocol {
    var suspendFirstChat = true
    private(set) var streamChatCalls: [[(role: String, content: String)]] = []
    private(set) var formatCalls = 0
    private var pending: AsyncThrowingStream<String, Error>.Continuation?
    var isWaiting: Bool { pending != nil }

    func format(text: String, systemPrompt: String, textLanguage: SupportedLanguage, model: LLMModel) async throws -> String {
        formatCalls += 1
        return "fallback"
    }

    func streamFormat(
        text: String, systemPrompt: String, textLanguage: SupportedLanguage, model: LLMModel
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            continuation.yield("formatted")
            continuation.finish()
        }
    }

    func streamChat(messages: [(role: String, content: String)], model: LLMModel) -> AsyncThrowingStream<String, Error> {
        streamChatCalls.append(messages)
        let suspend = suspendFirstChat && streamChatCalls.count == 1
        return AsyncThrowingStream { continuation in
            if suspend {
                self.pending = continuation
            } else {
                continuation.yield("ok")
                continuation.finish()
            }
        }
    }

    /// Like the real service: a cancelled request ends the stream with an error.
    func cancelStream() {
        pending?.finish(throwing: URLError(.cancelled))
        pending = nil
    }

    func release() {
        pending?.yield("late reply")
        pending?.finish()
        pending = nil
    }
}

private final class OAFormatting: FormattingServiceProtocol {
    func format(text: String, systemPrompt: String, textLanguage: SupportedLanguage, model: LLMModel) async throws -> String {
        "fallback"
    }
}

private final class OAPaste: PasteServiceProtocol {
    func pasteText(_ text: String) async throws {}
    func copyToClipboard(_ text: String) {}
    func copyPlainTextToClipboard(_ markdownText: String) {}
    func pastePlainText(_ markdownText: String) async throws {}
}

// MARK: - Tests

@MainActor
final class OverlayActionsTests: XCTestCase {
    private var capture: MockAudioCaptureService!

    private func makeViewModel(
        transcription: OAGatedTranscription,
        streaming: OAGatedStreaming
    ) -> RecordingViewModel {
        let keychain = MockKeychainService()
        try? keychain.save("sk-test", forKey: "openai-api-key")
        let settings = AppSettings(keychainService: keychain)
        let prompts = PromptsStore(fileURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("overlay-actions-prompts-\(UUID().uuidString).json"))
        let provider = MockAudioDeviceProvider()
        provider.mockDevices = []
        capture = MockAudioCaptureService()
        let viewModel = RecordingViewModel(
            audioCaptureService: capture,
            transcriptionService: transcription,
            formattingService: OAFormatting(),
            pasteService: OAPaste(),
            settings: settings,
            promptsStore: prompts,
            audioDeviceManager: AudioDeviceManager(provider: provider, settings: settings),
            streamingService: streaming
        )
        let definition = SystemPromptDefinition.simpleVoiceToText
        let prompt = SystemPrompt(
            name: "Dictation", content: definition.content(for: .en), isSystem: true, systemId: definition.id
        )
        viewModel.selectedPrompt = prompt
        viewModel.chatSession = ChatSession(systemPrompt: prompt, voiceLanguage: .en, textLanguage: .en)
        return viewModel
    }

    private func waitUntil(_ condition: () -> Bool, file: StaticString = #filePath, line: UInt = #line) async throws {
        let deadline = Date().addingTimeInterval(5)
        while !condition() && Date() < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertTrue(condition(), "timed out", file: file, line: line)
    }

    /// Lets the cancelled pipeline run to its end.
    private func settle() async throws {
        for _ in 0..<20 {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    // MARK: cancelProcessing

    func testCancelWhileTranscribingReturnsToReady() async throws {
        let transcription = OAGatedTranscription()
        let streaming = OAGatedStreaming()
        let viewModel = makeViewModel(transcription: transcription, streaming: streaming)

        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.stopRecording()
        try await waitUntil { transcription.isWaiting }
        XCTAssertEqual(viewModel.state, .transcribing)

        viewModel.cancelProcessing()
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertEqual(viewModel.chatSession?.messages.count, 0)
        XCTAssertEqual(viewModel.windowPhase, .preProcessing)

        // A late result changes nothing.
        transcription.release()
        try await settle()
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertEqual(viewModel.chatSession?.messages.count, 0)
        XCTAssertEqual(viewModel.windowPhase, .preProcessing)
        XCTAssertTrue(streaming.streamChatCalls.isEmpty)
    }

    func testCancelledTranscriptionErrorIsNotShown() async throws {
        let transcription = OAGatedTranscription()
        transcription.result = .failure(RecordingError.networkUnavailable)
        let viewModel = makeViewModel(transcription: transcription, streaming: OAGatedStreaming())

        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.stopRecording()
        try await waitUntil { transcription.isWaiting }
        viewModel.cancelProcessing()

        transcription.release()
        try await settle()
        XCTAssertEqual(viewModel.state, .idle)
    }

    /// FR-013: the cancel starts a new session, so the next dictation is again a first voice turn.
    func testCancelWhileFormattingRestartsTheFirstVoiceTurn() async throws {
        let transcription = OAGatedTranscription()
        transcription.suspends = false
        let streaming = OAGatedStreaming()
        let viewModel = makeViewModel(transcription: transcription, streaming: streaming)

        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.stopRecording()
        try await waitUntil { streaming.isWaiting }
        XCTAssertEqual(viewModel.state, .formatting)

        viewModel.cancelProcessing()
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertEqual(viewModel.chatSession?.messages.count, 0)
        try await settle()
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertEqual(viewModel.windowPhase, .preProcessing)
        XCTAssertEqual(streaming.formatCalls, 0, "a cancelled stream must not fall back to a second request")

        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.stopRecording()
        try await waitUntil { streaming.streamChatCalls.count == 2 }
        let system = try XCTUnwrap(streaming.streamChatCalls.last?.first)
        XCTAssertEqual(system.role, "system")
        XCTAssertTrue(system.content.contains(DoNotAnswerInstruction.text))
        try await waitUntil { viewModel.windowPhase == .postProcessing }
    }

    func testCancelOutsideProcessingChangesNothing() {
        let viewModel = makeViewModel(transcription: OAGatedTranscription(), streaming: OAGatedStreaming())
        let session = viewModel.chatSession

        viewModel.cancelProcessing()
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertTrue(viewModel.chatSession === session)

        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.cancelProcessing()
        XCTAssertEqual(viewModel.state, .recording(duration: 3, remaining: 57))
        XCTAssertTrue(viewModel.chatSession === session)
    }

    // MARK: dismissOverlay

    /// A result that arrives after the window closed never reaches the next session.
    func testDismissStopsThePipeline() async throws {
        let transcription = OAGatedTranscription()
        let viewModel = makeViewModel(transcription: transcription, streaming: OAGatedStreaming())

        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.stopRecording()
        try await waitUntil { transcription.isWaiting }

        viewModel.dismissOverlay()
        let next = ChatSession(systemPrompt: viewModel.selectedPrompt, voiceLanguage: .en, textLanguage: .en)
        viewModel.chatSession = next

        transcription.release()
        try await settle()
        XCTAssertEqual(next.messages.count, 0)
        XCTAssertEqual(viewModel.windowPhase, .preProcessing)
        XCTAssertEqual(viewModel.state, .idle)
    }

    // MARK: clearError

    func testClearErrorReturnsToReady() {
        let viewModel = makeViewModel(transcription: OAGatedTranscription(), streaming: OAGatedStreaming())
        viewModel.state = .error(.pasteTargetUnavailable)
        viewModel.clearError()
        XCTAssertEqual(viewModel.state, .idle)

        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.clearError()
        XCTAssertEqual(viewModel.state, .recording(duration: 3, remaining: 57))
    }

    /// A device error stops the input timers but leaves voice input at `.recording`; OK frees it.
    func testClearErrorFreesAStuckVoiceInput() {
        let viewModel = makeViewModel(transcription: OAGatedTranscription(), streaming: OAGatedStreaming())
        viewModel.windowPhase = .postProcessing
        viewModel.inputRecordingState = .recording(duration: 4, remaining: 56)
        viewModel.state = .error(.deviceDisconnected("USB Mic"))

        viewModel.clearError()
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertEqual(viewModel.inputRecordingState, .idle)
        XCTAssertTrue(capture.resetRecordingCalled)
    }
}
