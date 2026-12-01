import XCTest
@testable import Verborra

// MARK: - CountingTranscriptionService

/// Counts calls and throws a scripted error.
private final class CountingTranscriptionService: TranscriptionServiceProtocol {
    var error: Error?
    private(set) var calls = 0

    func transcribe(audioData: Data, language: SupportedLanguage?, model: STTModel) async throws -> String {
        calls += 1
        if let error { throw error }
        return "text"
    }
}

// MARK: - AlwaysRecordTests (issue #28, A1–A4)

/// The window always records when it opens; there is no Start, and nothing ends in a dead end.
@MainActor
final class AlwaysRecordTests: XCTestCase {
    private var viewModel: RecordingViewModel!
    private var mockAudio: MockAudioCaptureService!
    private var transcription: CountingTranscriptionService!

    override func setUp() {
        super.setUp()
        mockAudio = MockAudioCaptureService()
        transcription = CountingTranscriptionService()
        let keychain = MockKeychainService()
        try? keychain.save("sk-test", forKey: "openai-api-key")
        let settings = AppSettings(keychainService: keychain)
        settings.isOnboardingCompleted = true
        let prompts = PromptsStore(fileURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("test-prompts-\(UUID().uuidString).json"))
        let deviceManager = AudioDeviceManager(provider: MockAudioDeviceProvider(), settings: settings)
        viewModel = RecordingViewModel(
            audioCaptureService: mockAudio,
            transcriptionService: transcription,
            formattingService: MockFormattingService(),
            pasteService: MockPasteService(),
            settings: settings,
            promptsStore: prompts,
            audioDeviceManager: deviceManager
        )
    }

    override func tearDown() {
        viewModel.dismissOverlay()
        super.tearDown()
    }

    private func waitUntil(timeout: TimeInterval = 3, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    func testShowOverlayStartsRecording() async {
        viewModel.showOverlay()
        XCTAssertEqual(viewModel.state, .starting(attempt: 1))
        await waitUntil { mockAudio.startRecordingCalled }
        XCTAssertTrue(mockAudio.startRecordingCalled)
    }

    /// Q5: while the microphone connects, the shortcut cancels and closes, like Esc.
    func testShortcutWhileConnectingClosesTheWindow() async {
        mockAudio.startResults = [.hang]
        viewModel.showOverlay()
        XCTAssertEqual(viewModel.state, .starting(attempt: 1))

        viewModel.handleRecordingKey()

        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertEqual(mockAudio.cancelStartCalls, 1)
        XCTAssertNil(viewModel.currentFlowId)
        XCTAssertEqual(transcription.calls, 0)
    }

    /// Q4: Cancel while processing drops the recording and records again.
    func testCancelProcessingAndRestartStartsANewRecording() async {
        viewModel.state = .transcribing

        viewModel.cancelProcessingAndRestart()

        XCTAssertEqual(viewModel.state, .starting(attempt: 1))
        await waitUntil { mockAudio.startRecordingCalled }
        XCTAssertTrue(mockAudio.startRecordingCalled)
    }

    func testCancelProcessingAndRestartOutsideProcessingChangesNothing() async {
        viewModel.state = .idle

        viewModel.cancelProcessingAndRestart()

        XCTAssertEqual(viewModel.state, .idle)
        try? await Task.sleep(for: .milliseconds(50))
        XCTAssertFalse(mockAudio.startRecordingCalled)
    }

    // MARK: - Capture before the window (A6, R14)

    func testStartIsRequestedBeforeTheWindowIsPresented() async {
        mockAudio.startResults = [.hang]
        viewModel.showOverlay()

        XCTAssertEqual(viewModel.state, .starting(attempt: 1))
        XCTAssertFalse(viewModel.overlayManager.isVisible)
        await waitUntil { viewModel.overlayManager.isVisible }
        XCTAssertTrue(viewModel.overlayManager.isVisible)
    }

    func testCloseBeforePresentShowsNothing() async {
        let capture = LogCapture()
        let restore = capture.install()
        defer { restore() }
        mockAudio.startResults = [.hang]
        viewModel.showOverlay()
        viewModel.dismissOverlay()

        try? await Task.sleep(for: .milliseconds(100))
        XCTAssertFalse(viewModel.overlayManager.isVisible)
        XCTAssertTrue(capture.entries("Overlay shown").isEmpty)
        XCTAssertNil(viewModel.currentFlowId)
        XCTAssertEqual(viewModel.state, .idle)
    }

    func testTwoTogglesLeaveOneWindowAndOneStart() async {
        mockAudio.startResults = [.hang]
        viewModel.toggleOverlay()
        viewModel.toggleOverlay()

        await waitUntil { viewModel.overlayManager.isVisible }
        try? await Task.sleep(for: .milliseconds(50))
        XCTAssertTrue(viewModel.overlayManager.isVisible)
        XCTAssertNotNil(viewModel.currentFlowId)
        XCTAssertEqual(mockAudio.calls.filter { $0 == "start" }.count, 1)
        XCTAssertEqual(viewModel.state, .starting(attempt: 1))
    }

    /// A4: a 413 keeps the file; Retry must start a new recording instead of sending it again.
    func testRetryAfterTooLargeStartsANewRecording() async {
        transcription.error = RecordingError.fileSizeLimitReached
        viewModel.state = .recording(duration: 3, remaining: 57)
        viewModel.stopRecording()
        await waitUntil { viewModel.state == .error(.fileSizeLimitReached) }
        XCTAssertEqual(viewModel.state, .error(.fileSizeLimitReached))
        XCTAssertEqual(transcription.calls, 1)

        viewModel.retryFromError()

        XCTAssertEqual(viewModel.state, .starting(attempt: 1))
        await waitUntil { mockAudio.startRecordingCalled }
        XCTAssertTrue(mockAudio.startRecordingCalled)
        XCTAssertEqual(transcription.calls, 1)
    }

    // MARK: - Engine built ahead (A7)

    /// Every input change asks for a build, always for the microphone chosen in Settings.
    func testInputChangesRequestABuild() {
        let savedUID = UserDefaults.standard.object(forKey: "selectedAudioDeviceUID")
        defer { UserDefaults.standard.set(savedUID, forKey: "selectedAudioDeviceUID") }
        let audio = MockAudioCaptureService()
        let keychain = MockKeychainService()
        let settings = AppSettings(keychainService: keychain)
        settings.selectedAudioDeviceUID = "USBMicUID"
        let provider = MockAudioDeviceProvider()
        provider.mockDevices = [
            AudioDevice(uid: "USBMicUID", name: "USB Mic", audioDeviceID: 200, transportType: .usb, isSystemDefault: false)
        ]
        let manager = AudioDeviceManager(provider: provider, settings: settings)
        let model = RecordingViewModel(
            audioCaptureService: audio,
            transcriptionService: MockTranscriptionService(),
            formattingService: MockFormattingService(),
            pasteService: MockPasteService(),
            settings: settings,
            promptsStore: PromptsStore(fileURL: FileManager.default.temporaryDirectory
                .appendingPathComponent("test-prompts-\(UUID().uuidString).json")),
            audioDeviceManager: manager
        )
        // A session pick in the window is not a Settings choice and asks for nothing.
        manager.selectDeviceForSession(uid: "")

        provider.deviceListChangeHandler?()
        provider.defaultInputChangeHandler?()
        manager.selectDevice(uid: "USBMicUID")
        model.prewarmMicrophone()

        XCTAssertEqual(audio.prewarmDeviceIDs, ["200", "200", "200", "200"])
    }
}
