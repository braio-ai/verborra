import Foundation
import XCTest
@testable import Verborra

// MARK: - RecordingReportTests (issue #30)

@MainActor
final class RecordingReportTests: XCTestCase {
    private static let airPods = AudioDevice(
        uid: "AA-BB-CC-DD-EE-FF:input", name: "Someone's AirPods Pro", audioDeviceID: 300,
        transportType: .bluetooth, isSystemDefault: true
    )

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
        let provider = MockAudioDeviceProvider()
        provider.mockDevices = [Self.airPods]
        provider.mockDefaultUID = Self.airPods.uid
        let deviceManager = AudioDeviceManager(provider: provider, settings: settings)
        deviceManager.selectDevice(uid: "")
        viewModel = RecordingViewModel(
            audioCaptureService: mockAudio,
            transcriptionService: MockTranscriptionService(),
            formattingService: MockFormattingService(),
            pasteService: MockPasteService(),
            settings: settings,
            promptsStore: PromptsStore(fileURL: FileManager.default.temporaryDirectory
                .appendingPathComponent("test-prompts-\(UUID().uuidString).json")),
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

    // MARK: reportCode

    func testEveryRecordingError_hasACaseNameReportCode() {
        let cases: [(RecordingError, String)] = [
            (.microphoneNotAvailable, "microphoneNotAvailable"),
            (.microphonePermissionDenied, "microphonePermissionDenied"),
            (.apiKeyNotConfigured, "apiKeyNotConfigured"),
            (.networkUnavailable, "networkUnavailable"),
            (.transcriptionFailed("Incorrect API key sk-secret"), "transcriptionFailed"),
            (.formattingFailed("boom: details"), "formattingFailed"),
            (.silenceDetected, "silenceDetected"),
            (.recordingTooLong, "recordingTooLong"),
            (.fileSizeLimitReached, "fileSizeLimitReached"),
            (.accessibilityNotGranted, "accessibilityNotGranted"),
            (.pasteTargetUnavailable, "pasteTargetUnavailable"),
            (.emptyTranscription, "emptyTranscription"),
            (.notRecording, "notRecording"),
            (.deviceDisconnected("Someone's AirPods"), "deviceDisconnected"),
            (.deviceFormatChanged(nil), "deviceFormatChanged"),
            (.deviceNotResponding, "deviceNotResponding"),
            (.deviceUnavailable, "deviceUnavailable"),
            (.recordingStartFailed(.timeout(step: "start"), deviceName: "Someone's AirPods"), "recordingStartFailed"),
            (.modelUnavailable(modelName: "gpt-x", kind: .text), "modelUnavailable"),
            (.outOfCredit, "outOfCredit"),
            (.spendLimitReached, "spendLimitReached"),
            (.regionNotSupported, "regionNotSupported")
        ]
        for (error, code) in cases {
            XCTAssertEqual(error.reportCode, code)
            XCTAssertFalse(error.reportCode.contains { $0 == " " || $0 == ":" || $0 == "(" })
        }
    }

    // MARK: Recording error shown

    func testErrorState_logsOneErrorWithCodeAndStage() {
        viewModel.state = .transcribing
        viewModel.state = .error(.networkUnavailable)
        viewModel.state = .error(.networkUnavailable)

        let shown = capture.entries("Recording error shown")
        XCTAssertEqual(shown.count, 1)
        XCTAssertEqual(shown.first?.level, "ERROR")
        XCTAssertEqual(shown.first?.error?.errorCode, "networkUnavailable")
        XCTAssertEqual(shown.first?.error?.parameters?["stage"], "transcribing")
        XCTAssertEqual(shown.first?.error?.parameters?["mode"], "full")
    }

    // MARK: Microphone type

    func testDeviceReportValues() {
        XCTAssertEqual(Self.airPods.reportFamily, "airpods")
        XCTAssertEqual(Self.airPods.transportType.reportName, "bluetooth")
        let names = ["Beats Studio Buds": "beats", "Someone's iPhone Microphone": "iphone",
                     "MacBook Pro Microphone": "macbook", "Studio Display Microphone": "display",
                     "Blue Yeti": "other"]
        for (name, family) in names {
            let device = AudioDevice(uid: "u", name: name, audioDeviceID: 1, transportType: .usb, isSystemDefault: false)
            XCTAssertEqual(device.reportFamily, family, name)
        }
        XCTAssertEqual(AudioDeviceTransportType.builtIn.reportName, "builtIn")
        XCTAssertEqual(AudioDeviceTransportType.bluetoothLE.reportName, "bluetoothLE")
    }

    func testRecordingReady_holdsTransportAndFamilyWithoutTheName() async throws {
        viewModel.toggleOverlay()
        await waitUntil { !capture.entries("Recording ready").isEmpty }

        let ready = try XCTUnwrap(capture.entries("Recording ready").last?.metadata)
        XCTAssertEqual(ready["transport"], "bluetooth")
        XCTAssertEqual(ready["family"], "airpods")
        XCTAssertFalse(ready["transport"]?.contains("Someone") ?? true)
        XCTAssertFalse(ready["family"]?.contains("Someone") ?? true)
    }
}
