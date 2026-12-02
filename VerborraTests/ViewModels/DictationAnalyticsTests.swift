import os
import XCTest
@testable import Verborra

// MARK: - Mocks (private, DA prefix)

/// Returns its text; while `isGated` is set, waits until the test releases it.
private final class DATranscriptionService: TranscriptionServiceProtocol {
    var result = "meet me at the station"
    var errors: [Error] = []
    var isGated = false
    private(set) var calls = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func transcribe(audioData: Data, language: SupportedLanguage?, model: STTModel) async throws -> String {
        calls += 1
        if isGated {
            await withCheckedContinuation { waiters.append($0) }
        }
        if !errors.isEmpty { throw errors.removeFirst() }
        return result
    }

    func release() {
        isGated = false
        waiters.forEach { $0.resume() }
        waiters = []
    }
}

private final class DAFormattingService: FormattingServiceProtocol {
    func format(text: String, systemPrompt: String, textLanguage: SupportedLanguage, model: LLMModel) async throws -> String {
        "Meet me at the station."
    }
}

private final class DAPasteService: PasteServiceProtocol {
    var pasteError: Error?
    func pasteText(_ text: String) async throws {
        if let pasteError { throw pasteError }
    }
    func copyToClipboard(_ text: String) {}
    func copyPlainTextToClipboard(_ markdownText: String) {}
    func pastePlainText(_ markdownText: String) async throws {
        if let pasteError { throw pasteError }
    }
}

// MARK: - DictationAnalyticsTests (issue #31, A9, A10)

@MainActor
final class DictationAnalyticsTests: XCTestCase {
    private var viewModel: RecordingViewModel!
    private var mockAudio: MockAudioCaptureService!
    private var transcription: DATranscriptionService!
    private var paste: DAPasteService!
    private var settings: AppSettings!
    private let recorded = OSAllocatedUnfairLock<[AnalyticsEvent]>(initialState: [])

    private var events: [AnalyticsEvent] { recorded.withLock { $0 } }
    private var names: [String] { events.map(\.name) }

    override func setUp() {
        super.setUp()
        mockAudio = MockAudioCaptureService()
        mockAudio.mockAudioData = Data([0x52, 0x49, 0x46, 0x46])
        transcription = DATranscriptionService()
        paste = DAPasteService()
        let keychain = MockKeychainService()
        try? keychain.save("sk-test", forKey: "openai-api-key")
        settings = AppSettings(keychainService: keychain)
        settings.isOnboardingCompleted = true
        let prompts = PromptsStore(fileURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("test-prompts-\(UUID().uuidString).json"))
        viewModel = RecordingViewModel(
            audioCaptureService: mockAudio,
            transcriptionService: transcription,
            formattingService: DAFormattingService(),
            pasteService: paste,
            settings: settings,
            promptsStore: prompts,
            audioDeviceManager: AudioDeviceManager(provider: MockAudioDeviceProvider(), settings: settings)
        )
        let recorded = self.recorded
        Analytics.sink.withLock { $0 = { event in recorded.withLock { $0.append(event) } } }
    }

    override func tearDown() async throws {
        viewModel.dismissOverlay()
        await waitUntil { viewModel.overlayManager.isHidden }
        Analytics.sink.withLock { $0 = nil }
        try await super.tearDown()
    }

    private func waitUntil(timeout: TimeInterval = 3, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    private func open(_ mode: DictationMode) {
        if mode == .compact { viewModel.toggleCompact() } else { viewModel.toggleOverlay() }
    }

    private func waitForRecording() async {
        await waitUntil {
            if case .recording = viewModel.state { return viewModel.overlayManager.isVisible }
            return false
        }
    }

    /// Opens the window of `mode`, waits for the recording, runs `beforeStop` and stops after the 2 s minimum.
    private func recordAndStop(_ mode: DictationMode = .compact, beforeStop: () -> Void = {}) async {
        open(mode)
        await waitForRecording()
        beforeStop()
        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.stopRecording()
    }

    private func close() async {
        viewModel.dismissOverlay()
        await waitUntil { viewModel.overlayManager.isHidden }
        // A close before the window appeared leaves the pending present for one main-actor turn.
        try? await Task.sleep(for: .milliseconds(50))
    }

    private func properties(_ name: String) -> [String: String]? {
        events.first { $0.name == name }?.properties
    }

    func testCompactSuccess_sendsStartedCompletedDelivered() async throws {
        await recordAndStop()
        await waitUntil { viewModel.overlayManager.isHidden }
        try? await Task.sleep(for: .milliseconds(50))

        XCTAssertEqual(names, ["dictation_started", "dictation_completed", "result_delivered"])
        XCTAssertEqual(properties("dictation_started"), ["mode": "compact", "origin": "hotkey"])
        let completed = try XCTUnwrap(properties("dictation_completed"))
        XCTAssertEqual(completed["mode"], "compact")
        XCTAssertEqual(completed["stt_model"], settings.selectedSTTModel.rawValue)
        XCTAssertEqual(completed["llm_model"], settings.selectedLLMModel.rawValue)
        XCTAssertEqual(completed["prompt"], "simple-voice-to-text")
        XCTAssertEqual(completed["duration_bucket"], "lt5s")
        XCTAssertNotNil(completed["processing_bucket"])
        XCTAssertNotNil(completed["voice_language"])
        XCTAssertNotNil(completed["text_language"])
        XCTAssertEqual(properties("result_delivered"),
                       ["mode": "compact", "action": "paste", "format": "plain", "outcome": "pasted"])
        for value in events.flatMap(\.properties.values) {
            XCTAssertFalse(value.lowercased().contains("station"), value)
        }
    }

    func testCustomPrompt_sendsCustom() async throws {
        await recordAndStop {
            viewModel.changePrompt(SystemPrompt(name: "Letter to Anna", content: "Write a letter"))
        }
        await waitUntil { viewModel.overlayManager.isHidden }
        XCTAssertEqual(properties("dictation_completed")?["prompt"], "custom")
        XCTAssertTrue(events.contains(.featureUsed(.promptChanged)))
    }

    func testPasteFallback_sendsCopied() async {
        paste.pasteError = PasteError.accessibilityNotGranted
        await recordAndStop()
        await waitUntil { viewModel.overlayManager.isHidden }
        XCTAssertEqual(properties("result_delivered"),
                       ["mode": "compact", "action": "paste", "format": "plain", "outcome": "copied"])
    }

    func testTranscriptionError_sendsErrorShownWithReportCode() async {
        let error = RecordingError.transcriptionFailed("Mock error")
        transcription.errors = [error]
        await recordAndStop()
        await waitUntil { viewModel.state == .error(error) }
        await close()

        XCTAssertEqual(names, ["dictation_started", "error_shown"])
        XCTAssertEqual(properties("error_shown"),
                       ["mode": "compact", "stage": "transcribing", "error": error.reportCode])
    }

    func testCancelIsSentOncePerDictation() async {
        // While starting: the close cancels the start.
        open(.compact)
        XCTAssertEqual(viewModel.state, .starting(attempt: 1))
        await close()

        // While recording.
        open(.compact)
        await waitForRecording()
        await close()

        // While transcribing, by the Cancel button; the close afterwards adds nothing.
        transcription.isGated = true
        await recordAndStop()
        await waitUntil { transcription.calls == 1 }
        viewModel.cancelProcessing()
        transcription.release()
        await close()

        // A completed dictation in the full window: the close is no cancel.
        await recordAndStop(.full)
        await waitUntil { viewModel.windowPhase == .postProcessing }
        await close()

        let cancels = events.filter { $0.name == "dictation_cancelled" }.map(\.properties)
        XCTAssertEqual(cancels, [
            ["mode": "compact", "stage": "starting"],
            ["mode": "compact", "stage": "recording"],
            ["mode": "compact", "stage": "transcribing"]
        ])
        XCTAssertEqual(names.filter { $0 == "dictation_started" }.count, 4)
        XCTAssertEqual(names.last, "dictation_completed")
    }

    func testChatMessageAndPromptChange_sendFeatureUsed() async {
        await recordAndStop(.full)
        await waitUntil { viewModel.windowPhase == .postProcessing }
        viewModel.inputText = "and bring the tickets"
        viewModel.sendMessage()
        viewModel.changePrompt(SystemPrompt(name: "Other", content: "x"))
        viewModel.changeTextLanguage(.de)
        viewModel.changeVoiceLanguage(.de)

        XCTAssertEqual(events.filter { $0.name == "feature_used" }, [
            .featureUsed(.chatMessage), .featureUsed(.promptChanged), .featureUsed(.languageChanged),
            .featureUsed(.languageChanged)
        ])
    }
}
