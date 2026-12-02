import AppKit
import Observation
import XCTest
@testable import Verborra

// MARK: - MenuVisibilityTests (issues #34, #37)

/// Settings › General hides languages and devices from the recording window's menus and the 1 · 2 keys.
@MainActor
final class MenuVisibilityTests: XCTestCase {
    private let keys = ["hiddenMenuLanguages", "hiddenMenuDeviceUIDs", "globalTextLanguage", "selectedAudioDeviceUID"]
    private var originals: [String: Any] = [:]

    private let usbUID = "USBMicUID"
    private let builtInUID = "BuiltInMicUID"

    private var settings: AppSettings!
    private var provider: MockAudioDeviceProvider!
    private var deviceManager: AudioDeviceManager!
    private var settingsViewModel: SettingsViewModel!
    private var recordingViewModel: RecordingViewModel!

    override func setUp() {
        super.setUp()
        for key in keys {
            if let value = UserDefaults.standard.object(forKey: key) { originals[key] = value }
            UserDefaults.standard.removeObject(forKey: key)
        }
        settings = AppSettings(keychainService: MockKeychainService())
        provider = MockAudioDeviceProvider()
        provider.mockDevices = [
            AudioDevice(uid: usbUID, name: "USB Mic", audioDeviceID: 200, transportType: .usb, isSystemDefault: false),
            AudioDevice(uid: builtInUID, name: "Built-in Mic", audioDeviceID: 201, transportType: .builtIn,
                        isSystemDefault: false)
        ]
        deviceManager = AudioDeviceManager(provider: provider, settings: settings)
        let temp = FileManager.default.temporaryDirectory
        let prompts = PromptsStore(fileURL: temp.appendingPathComponent("test-prompts-\(UUID().uuidString).json"))
        settingsViewModel = SettingsViewModel(
            settings: settings, promptsStore: prompts,
            vocabularyStore: VocabularyStore(fileURL: temp.appendingPathComponent("test-vocab-\(UUID().uuidString).json")),
            audioDeviceManager: deviceManager
        )
        recordingViewModel = RecordingViewModel(
            audioCaptureService: MockAudioCaptureService(),
            transcriptionService: MockTranscriptionService(),
            formattingService: MockFormattingService(),
            pasteService: MockPasteService(),
            settings: settings,
            promptsStore: prompts,
            audioDeviceManager: deviceManager
        )
    }

    override func tearDown() {
        recordingViewModel = nil
        settingsViewModel = nil
        deviceManager = nil
        for key in keys {
            if let value = originals[key] {
                UserDefaults.standard.set(value, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        originals = [:]
        super.tearDown()
    }

    // MARK: - Storage (A1, A2, A6)

    func testNothingIsHiddenByDefault() {
        XCTAssertEqual(settings.hiddenMenuLanguages, [])
        XCTAssertEqual(settings.hiddenMenuDeviceUIDs, [])
    }

    func testHiddenSetsAreStoredAndObserved() {
        var languagesChanged = false
        withObservationTracking { _ = settings.hiddenMenuLanguages } onChange: { languagesChanged = true }
        settings.hiddenMenuLanguages = ["de", "fr"]
        XCTAssertTrue(languagesChanged)
        XCTAssertEqual(Set(UserDefaults.standard.stringArray(forKey: "hiddenMenuLanguages") ?? []), ["de", "fr"])

        var devicesChanged = false
        withObservationTracking { _ = settings.hiddenMenuDeviceUIDs } onChange: { devicesChanged = true }
        settings.hiddenMenuDeviceUIDs = [usbUID]
        XCTAssertTrue(devicesChanged)
        XCTAssertEqual(UserDefaults.standard.stringArray(forKey: "hiddenMenuDeviceUIDs"), [usbUID])

        let other = AppSettings(keychainService: MockKeychainService())
        XCTAssertEqual(other.hiddenMenuLanguages, ["de", "fr"])
        XCTAssertEqual(other.hiddenMenuDeviceUIDs, [usbUID])
    }
}
