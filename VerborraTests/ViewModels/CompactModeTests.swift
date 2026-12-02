import XCTest
@testable import Verborra

// MARK: - Mocks (private, CM prefix)

/// Returns its text; while `gate` is set, waits until the test releases it.
private final class CMTranscriptionService: TranscriptionServiceProtocol {
    var result = "raw text"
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

private final class CMFormattingService: FormattingServiceProtocol {
    var result = "Formatted text."

    func format(text: String, systemPrompt: String, textLanguage: SupportedLanguage, model: LLMModel) async throws -> String {
        result
    }
}

/// Records paste and copy calls; can throw or suspend the paste.
private final class CMPasteService: PasteServiceProtocol {
    var pasteError: Error?
    var isPasteGated = false
    private(set) var pastedPlain: [String] = []
    private(set) var copiedPlain: [String] = []
    private(set) var otherCalls = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func pasteText(_ text: String) async throws { otherCalls += 1 }
    func copyToClipboard(_ text: String) { otherCalls += 1 }

    func copyPlainTextToClipboard(_ markdownText: String) {
        copiedPlain.append(markdownText)
    }

    func pastePlainText(_ markdownText: String) async throws {
        if isPasteGated {
            await withCheckedContinuation { waiters.append($0) }
        }
        if let pasteError { throw pasteError }
        pastedPlain.append(markdownText)
    }

    func releasePaste() {
        isPasteGated = false
        waiters.forEach { $0.resume() }
        waiters = []
    }
}

// MARK: - CompactModeTests (issue #4)

/// The compact shortcut opens the pill, records, and on stop pastes the formatted text and closes.
@MainActor
final class CompactModeTests: XCTestCase {
    private var viewModel: RecordingViewModel!
    private var mockAudio: MockAudioCaptureService!
    private var transcription: CMTranscriptionService!
    private var paste: CMPasteService!
    private var settings: AppSettings!

    override func setUp() {
        super.setUp()
        mockAudio = MockAudioCaptureService()
        mockAudio.mockAudioData = Data([0x52, 0x49, 0x46, 0x46])
        transcription = CMTranscriptionService()
        paste = CMPasteService()
        let keychain = MockKeychainService()
        try? keychain.save("sk-test", forKey: "openai-api-key")
        settings = AppSettings(keychainService: keychain)
        settings.isOnboardingCompleted = true
        viewModel = makeViewModel(settings: settings)
    }

    override func tearDown() async throws {
        viewModel.dismissOverlay()
        await waitUntil { viewModel.overlayManager.isHidden }
        try await super.tearDown()
    }

    private func makeViewModel(settings: AppSettings) -> RecordingViewModel {
        let prompts = PromptsStore(fileURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("test-prompts-\(UUID().uuidString).json"))
        let deviceManager = AudioDeviceManager(provider: MockAudioDeviceProvider(), settings: settings)
        return RecordingViewModel(
            audioCaptureService: mockAudio,
            transcriptionService: transcription,
            formattingService: CMFormattingService(),
            pasteService: paste,
            settings: settings,
            promptsStore: prompts,
            audioDeviceManager: deviceManager
        )
    }

    private func waitUntil(timeout: TimeInterval = 3, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    private var startCount: Int { mockAudio.calls.filter { $0 == "start" }.count }

    private var visiblePanel: OverlayPanel? {
        NSApp.windows.compactMap { $0 as? OverlayPanel }.first { $0.isVisible }
    }

    // MARK: - Task 3: open, one window at a time, logs (A4, A9, A11)

    func testCompactShortcutOpensThePillAndStartsRecording() async {
        viewModel.toggleCompact()

        XCTAssertEqual(viewModel.mode, .compact)
        XCTAssertEqual(viewModel.state, .starting(attempt: 1))
        XCTAssertFalse(viewModel.overlayManager.isVisible)
        await waitUntil { viewModel.overlayManager.isVisible }
        XCTAssertTrue(viewModel.overlayManager.isVisible)
        let frame = try? XCTUnwrap(visiblePanel).frame
        let expected = OverlayLayout.miniPanelFrame(visibleFrame: viewModel.overlayManager.visibleFrame)
        // AppKit rounds the origin to whole points.
        XCTAssertEqual(frame?.size, expected.size)
        XCTAssertEqual(frame?.minX ?? 0, expected.minX, accuracy: 1)
        XCTAssertEqual(frame?.minY ?? 0, expected.minY, accuracy: 1)
    }

    func testOtherModeShortcutIsIgnoredWhileOpenOpeningOrHiding() async {
        let capture = LogCapture()
        let restore = capture.install()
        defer { restore() }

        // Compact open: the full window's shortcut in the present gap, while open and during the hide.
        viewModel.toggleCompact()
        viewModel.toggleOverlay()
        await waitUntil { viewModel.overlayManager.isVisible }
        viewModel.toggleOverlay()
        viewModel.dismissOverlay()
        viewModel.toggleOverlay()
        XCTAssertEqual(viewModel.mode, .compact)
        XCTAssertEqual(startCount, 1)
        XCTAssertEqual(capture.entries("Hotkey ignored").count, 3)
        await waitUntil { viewModel.overlayManager.isHidden }

        // Full window open: the compact shortcut in the same three moments.
        viewModel.toggleOverlay()
        viewModel.toggleCompact()
        await waitUntil { viewModel.overlayManager.isVisible }
        viewModel.toggleCompact()
        viewModel.dismissOverlay()
        viewModel.toggleCompact()
        XCTAssertEqual(viewModel.mode, .full)
        XCTAssertEqual(startCount, 2)
        let ignored = capture.entries("Hotkey ignored")
        XCTAssertEqual(ignored.count, 6)
        XCTAssertEqual(ignored.last?.metadata?["requested"], "compact")
        XCTAssertEqual(ignored.last?.metadata?["open"], "full")
    }

    func testSameShortcutDuringTheHideReopensThePill() async {
        viewModel.toggleCompact()
        await waitUntil { viewModel.overlayManager.isVisible }
        viewModel.dismissOverlay()
        XCTAssertFalse(viewModel.overlayManager.isVisible)

        viewModel.toggleCompact()

        await waitUntil { viewModel.overlayManager.isVisible }
        XCTAssertTrue(viewModel.overlayManager.isVisible)
        XCTAssertEqual(viewModel.mode, .compact)
        XCTAssertEqual(startCount, 2)
        XCTAssertNotNil(viewModel.currentFlowId)
    }

    func testModeIsLogged() async {
        let capture = LogCapture()
        let restore = capture.install()
        defer { restore() }

        viewModel.toggleCompact()
        await waitUntil { !capture.entries("Overlay shown").isEmpty && !capture.entries("Recording ready").isEmpty }
        XCTAssertEqual(capture.entries("Overlay shown").first?.metadata?["mode"], "compact")
        XCTAssertEqual(capture.entries("Recording ready").first?.metadata?["mode"], "compact")

        viewModel.dismissOverlay()
        await waitUntil { viewModel.overlayManager.isHidden }
        viewModel.toggleOverlay()
        await waitUntil { capture.entries("Overlay shown").count == 2 && capture.entries("Recording ready").count == 2 }
        XCTAssertEqual(capture.entries("Overlay shown").last?.metadata?["mode"], "full")
        XCTAssertEqual(capture.entries("Recording ready").last?.metadata?["mode"], "full")
    }

    func testMiniPanelFrameIsCentredAtTheWindowsBottomOffset() {
        let visible = CGRect(x: 100, y: 40, width: 1440, height: 860)
        let frame = OverlayLayout.miniPanelFrame(visibleFrame: visible)
        let margin = OverlayLayout.canvasMargin
        XCTAssertEqual(frame.width, OverlayLayout.miniSize.width + 2 * margin)
        XCTAssertEqual(frame.height, OverlayLayout.miniSize.height + 2 * margin)
        XCTAssertEqual(OverlayLayout.miniSize, CGSize(width: 420, height: 48))
        XCTAssertEqual(frame.midX, visible.midX)
        XCTAssertEqual(frame.minY, OverlayLayout.initialPanelFrame(visibleFrame: visible).minY)
    }
}
