import Foundation
import os
import XCTest
@testable import Verborra

// MARK: - LogCapture

/// Collects log entries written through `DiagnosticLogger.testEntrySink`.
final class LogCapture: @unchecked Sendable {
    private let lock = OSAllocatedUnfairLock<[LogEntry]>(initialState: [])

    var entries: [LogEntry] { lock.withLock { $0 } }

    func append(_ entry: LogEntry) {
        lock.withLock { $0.append(entry) }
    }

    func entries(_ message: String) -> [LogEntry] {
        entries.filter { $0.message == message }
    }

    /// Installs the sink at INFO and returns a function that restores the logger.
    func install() -> () -> Void {
        let savedSnapshot = DiagnosticLogger.filterSnapshot.withLock { $0 }
        DiagnosticLogger.filterSnapshot.withLock { $0 = LogFilterSnapshot(level: .info, isRecordingActive: false) }
        DiagnosticLogger.testEntrySink.withLock { $0 = { [weak self] in self?.append($0) } }
        return {
            DiagnosticLogger.testEntrySink.withLock { $0 = nil }
            DiagnosticLogger.filterSnapshot.withLock { $0 = savedSnapshot }
        }
    }
}

// MARK: - StartTimingLogTests (issue #28, A5)

/// The start times in the log are measured from the shortcut, on one clock.
@MainActor
final class StartTimingLogTests: XCTestCase {
    private var viewModel: RecordingViewModel!
    private var mockAudio: MockAudioCaptureService!
    private var capture: LogCapture!
    private var restoreLogger: (() -> Void)?

    override func setUp() {
        super.setUp()
        mockAudio = MockAudioCaptureService()
        let keychain = MockKeychainService()
        try? keychain.save("sk-test", forKey: "openai-api-key")
        let settings = AppSettings(keychainService: keychain)
        settings.isOnboardingCompleted = true
        let prompts = PromptsStore(fileURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("test-prompts-\(UUID().uuidString).json"))
        let deviceManager = AudioDeviceManager(provider: MockAudioDeviceProvider(), settings: settings)
        viewModel = RecordingViewModel(
            audioCaptureService: mockAudio,
            transcriptionService: MockTranscriptionService(),
            formattingService: MockFormattingService(),
            pasteService: MockPasteService(),
            settings: settings,
            promptsStore: prompts,
            audioDeviceManager: deviceManager
        )
        capture = LogCapture()
        restoreLogger = capture.install()
    }

    override func tearDown() {
        viewModel.dismissOverlay()
        restoreLogger?()
        super.tearDown()
    }

    private func waitUntil(timeout: TimeInterval = 3, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    private var isRecording: Bool {
        if case .recording = viewModel.state { return true }
        return false
    }

    func testHotkeyStartLogsTimesFromTheShortcut() async throws {
        mockAudio.startDelay = .milliseconds(30)
        viewModel.toggleOverlay()
        await waitUntil { isRecording && !capture.entries("Recording ready").isEmpty }

        let ready = try XCTUnwrap(capture.entries("Recording ready").last?.metadata)
        XCTAssertEqual(ready["origin"], "hotkey")
        let hotkeyMs = try XCTUnwrap(Double(ready["hotkeyToRecordingMs"] ?? ""), "\(ready)")
        let startMs = try XCTUnwrap(Double(ready["startToRecordingMs"] ?? ""), "\(ready)")
        XCTAssertGreaterThanOrEqual(hotkeyMs, startMs)
        XCTAssertGreaterThanOrEqual(hotkeyMs, 30)
        XCTAssertNil(ready["hotkeyToReadyMs"])
        XCTAssertEqual(ready["selection"], "default")
        XCTAssertEqual(ready["bluetooth"], "false")
        XCTAssertEqual(ready["warm"], "false")
        XCTAssertNotNil(capture.entries("Overlay shown").last?.metadata?["hotkeyToWindowMs"])
    }

    func testRetryHasNoShortcutTime() async throws {
        viewModel.state = .error(.silenceDetected)
        viewModel.retryFromError()
        await waitUntil { isRecording && !capture.entries("Recording ready").isEmpty }

        let ready = try XCTUnwrap(capture.entries("Recording ready").last?.metadata)
        XCTAssertEqual(ready["origin"], "retry")
        XCTAssertEqual(ready["hotkeyToRecordingMs"], "")
        XCTAssertNotNil(Double(ready["startToRecordingMs"] ?? ""))
    }

    func testFirstBufferIsLoggedOnce() async throws {
        mockAudio.lastStart = StartInfo(usedWarmEngine: true, isBluetooth: false, engineStartUptimeNs: 1_000_000)
        viewModel.toggleOverlay()
        await waitUntil { isRecording }
        mockAudio.firstBufferUptimeNs = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        // The level timer ticks every 50 ms; several ticks must still give one entry.
        try await Task.sleep(for: .milliseconds(300))

        let entries = capture.entries("First audio buffer")
        XCTAssertEqual(entries.count, 1)
        let metadata = try XCTUnwrap(entries.first?.metadata)
        XCTAssertEqual(metadata["origin"], "hotkey")
        XCTAssertEqual(metadata["selection"], "default")
        XCTAssertEqual(metadata["bluetooth"], "false")
        XCTAssertEqual(metadata["warm"], "true")
        XCTAssertNotNil(Double(metadata["hotkeyToFirstBufferMs"] ?? ""), "\(metadata)")
        XCTAssertNotNil(Double(metadata["engineStartToFirstBufferMs"] ?? ""), "\(metadata)")
    }
}
