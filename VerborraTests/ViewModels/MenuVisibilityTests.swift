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

    // MARK: - Recording window (A1, A2, A6, A10)

    private func key(_ keyCode: UInt16, _ characters: String) -> NSEvent {
        NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0,
            context: nil, characters: characters, charactersIgnoringModifiers: characters,
            isARepeat: false, keyCode: keyCode
        )!
    }

    private func ids(_ model: OverlayMenuModel) -> [String] {
        model.rows.compactMap { if case .item(let item) = $0 { item.id } else { nil } }
    }

    private func selectedIDs(_ model: OverlayMenuModel) -> [String] {
        model.rows.compactMap { if case .item(let item) = $0, item.isSelected { item.id } else { nil } }
    }

    private func hideAllLanguages(except shown: Set<String>) {
        settings.hiddenMenuLanguages = Set(SupportedLanguage.allCases.map(\.rawValue)).subtracting(shown)
    }

    func testByDefaultTheMenusListEverything() {
        XCTAssertEqual(recordingViewModel.menuLanguages, SupportedLanguage.allCases)
        XCTAssertEqual(recordingViewModel.menuDevices, deviceManager.devices)
    }

    func testLanguageMenuAndKeyTwoUseOnlyShownLanguages() {
        hideAllLanguages(except: ["en", "ru"])
        recordingViewModel.changeTextLanguage(.en)
        XCTAssertEqual(ids(OverlayMenuController.model(.language, viewModel: recordingViewModel)), ["en", "ru"])

        XCTAssertTrue(recordingViewModel.handleKeyDown(key(19, "2")))
        XCTAssertEqual(recordingViewModel.selectedTextLanguage, .ru)
        XCTAssertTrue(recordingViewModel.handleKeyDown(key(19, "2")))
        XCTAssertEqual(recordingViewModel.selectedTextLanguage, .en)
    }

    func testMicrophoneMenuAndKeyOneUseOnlyShownDevices() {
        settings.hiddenMenuDeviceUIDs = [usbUID]
        deviceManager.selectDeviceForSession(uid: "")
        XCTAssertEqual(ids(OverlayMenuController.model(.microphone, viewModel: recordingViewModel)), ["", builtInUID])

        for _ in 0..<3 {
            XCTAssertTrue(recordingViewModel.handleKeyDown(key(18, "1")))
            XCTAssertNotEqual(deviceManager.selectedDevice?.uid, usbUID)
        }

        settings.hiddenMenuDeviceUIDs = [usbUID, builtInUID]
        deviceManager.selectDeviceForSession(uid: "")
        let model = OverlayMenuController.model(.microphone, viewModel: recordingViewModel)
        XCTAssertEqual(ids(model), [""])
        XCTAssertFalse(model.rows.contains(.divider))
    }

    func testAHiddenSelectedValueStaysInTheMenuAndTheCycle() {
        settings.hiddenMenuLanguages = ["de"]
        recordingViewModel.changeTextLanguage(.de)
        let languageModel = OverlayMenuController.model(.language, viewModel: recordingViewModel)
        XCTAssertTrue(ids(languageModel).contains("de"))
        XCTAssertEqual(selectedIDs(languageModel), ["de"])
        XCTAssertTrue(recordingViewModel.handleKeyDown(key(19, "2")))
        XCTAssertNotEqual(recordingViewModel.selectedTextLanguage, .de)
        XCTAssertFalse(recordingViewModel.menuLanguages.contains(.de))

        settings.hiddenMenuDeviceUIDs = [usbUID]
        deviceManager.selectDeviceForSession(uid: usbUID)
        let microphoneModel = OverlayMenuController.model(.microphone, viewModel: recordingViewModel)
        XCTAssertTrue(ids(microphoneModel).contains(usbUID))
        XCTAssertEqual(selectedIDs(microphoneModel), [usbUID])
        XCTAssertTrue(recordingViewModel.handleKeyDown(key(18, "1")))
        XCTAssertNotEqual(deviceManager.selectedDevice?.uid, usbUID)
        XCTAssertFalse(recordingViewModel.menuDevices.contains { $0.uid == usbUID })
    }

    func testKeyTwoWithOneShownLanguageChangesNothing() {
        hideAllLanguages(except: ["en"])
        recordingViewModel.changeTextLanguage(.en)
        XCTAssertTrue(recordingViewModel.handleKeyDown(key(19, "2")))
        XCTAssertEqual(recordingViewModel.selectedTextLanguage, .en)
    }
}
