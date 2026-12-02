import AppKit
import CoreAudio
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
        nonisolated(unsafe) var languagesChanged = false
        withObservationTracking { _ = settings.hiddenMenuLanguages } onChange: { languagesChanged = true }
        settings.hiddenMenuLanguages = ["de", "fr"]
        XCTAssertTrue(languagesChanged)
        XCTAssertEqual(Set(UserDefaults.standard.stringArray(forKey: "hiddenMenuLanguages") ?? []), ["de", "fr"])

        nonisolated(unsafe) var devicesChanged = false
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

    // MARK: - Settings: languages (A3, A4, A10, A11, A12)

    private func withLogCapture(_ body: (LogCapture) -> Void) {
        let capture = LogCapture()
        let restore = capture.install()
        defer { restore() }
        body(capture)
    }

    func testTheLastShownLanguageCannotBeHidden() {
        hideAllLanguages(except: ["en"])
        settings.globalTextLanguage = .en
        let before = settings.hiddenMenuLanguages
        withLogCapture { capture in
            settingsViewModel.setMenuLanguage(.en, shown: false)
            XCTAssertTrue(capture.entries("Recording window languages changed").isEmpty)
        }
        XCTAssertEqual(settings.hiddenMenuLanguages, before)
        XCTAssertEqual(settings.globalTextLanguage, .en)
    }

    func testHidingTheDefaultLanguageMovesItToTheFirstShown() {
        settings.globalTextLanguage = .ru
        settingsViewModel.setMenuLanguage(.ru, shown: false)
        XCTAssertEqual(settings.globalTextLanguage, .en)
        XCTAssertTrue(settings.hiddenMenuLanguages.contains("ru"))
        XCTAssertFalse(settingsViewModel.menuLanguages.contains(.ru))

        settings.hiddenMenuLanguages = []
        settings.globalTextLanguage = .en
        settingsViewModel.setMenuLanguage(.en, shown: false)
        XCTAssertEqual(settings.globalTextLanguage, .ru)
        XCTAssertEqual(settings.hiddenMenuLanguages, ["en"])
    }

    func testChoosingAHiddenDefaultLanguageShowsItAgain() {
        settings.globalTextLanguage = .en
        XCTAssertNil(UserDefaults.standard.object(forKey: "hiddenMenuLanguages"), "no key written for a shown language")

        settings.hiddenMenuLanguages = ["de", "fr"]
        settings.globalTextLanguage = .de
        XCTAssertEqual(settings.hiddenMenuLanguages, ["fr"])
        XCTAssertTrue(settingsViewModel.menuLanguages.contains(.de))
    }

    func testLanguageSummaryReadsAllThenNamesThenCount() {
        let l10n = LocalizationManager.shared
        let name = { (language: SupportedLanguage) in language.localizedDisplayName(for: l10n.currentLanguage) }
        settings.hiddenMenuLanguages = ["xx"]
        XCTAssertEqual(settingsViewModel.menuLanguagesSummary, l10n.string("settings.general.menuLanguages.all"))

        settings.globalTextLanguage = .en
        hideAllLanguages(except: ["en"])
        XCTAssertEqual(settingsViewModel.menuLanguagesSummary, name(.en))
        hideAllLanguages(except: ["en", "ru"])
        XCTAssertEqual(settingsViewModel.menuLanguagesSummary, "\(name(.en)), \(name(.ru))")
        hideAllLanguages(except: ["en", "ru", "de"])
        let total = SupportedLanguage.allCases.count
        XCTAssertEqual(
            settingsViewModel.menuLanguagesSummary, l10n.string("settings.general.menuItems.count", args: 3, total)
        )
    }

    func testLanguageChangeIsLoggedWithOldAndNew() {
        settings.globalTextLanguage = .ru
        settings.hiddenMenuLanguages = ["fr"]
        withLogCapture { capture in
            settingsViewModel.setMenuLanguage(.ru, shown: false)
            settingsViewModel.setMenuLanguage(.fr, shown: true)
            let entries = capture.entries("Recording window languages changed")
            XCTAssertEqual(entries.count, 2)
            XCTAssertEqual(entries.first?.category, "settings")
            XCTAssertEqual(entries.first?.level, "INFO")
            XCTAssertEqual(entries.first?.metadata?["old"], "fr")
            XCTAssertEqual(entries.first?.metadata?["new"], "fr,ru")
            XCTAssertEqual(entries.first?.metadata?["responseLanguage"], "en")
            XCTAssertEqual(entries.last?.metadata?["old"], "fr,ru")
            XCTAssertEqual(entries.last?.metadata?["new"], "ru")
            XCTAssertNil(entries.last?.metadata?["responseLanguage"])
        }
    }

    // MARK: - Settings: devices (A7, A8, A9, A10, A11, A12)

    private func connect(_ devices: [(uid: String, name: String)]) {
        provider.mockDevices = devices.enumerated().map { index, device in
            AudioDevice(uid: device.uid, name: device.name, audioDeviceID: AudioDeviceID(300 + index),
                        transportType: .usb, isSystemDefault: false)
        }
        provider.simulateDeviceListChange()
    }

    func testSystemDefaultAndTheLastShownDeviceCannotBeHidden() {
        settingsViewModel.setMenuDevice(uid: "", shown: false)
        XCTAssertEqual(settings.hiddenMenuDeviceUIDs, [])

        settingsViewModel.setMenuDevice(uid: usbUID, shown: false)
        withLogCapture { capture in
            settingsViewModel.setMenuDevice(uid: builtInUID, shown: false)
            XCTAssertTrue(capture.entries("Recording window devices changed").isEmpty)
        }
        XCTAssertEqual(settings.hiddenMenuDeviceUIDs, [usbUID])

        settings.hiddenMenuDeviceUIDs = []
        connect([(usbUID, "USB Mic")])
        settingsViewModel.setMenuDevice(uid: usbUID, shown: false)
        XCTAssertEqual(settings.hiddenMenuDeviceUIDs, [])
    }

    func testHidingTheSettingsMicrophoneMovesTheStoredChoiceToSystemDefault() {
        deviceManager.selectDevice(uid: usbUID)
        var configurationChanges = 0
        deviceManager.onInputConfigurationChanged = { configurationChanges += 1 }

        settingsViewModel.setMenuDevice(uid: usbUID, shown: false)

        XCTAssertEqual(settings.selectedAudioDeviceUID, "")
        XCTAssertEqual(deviceManager.selectedDevice?.uid, usbUID, "the session device stays")
        XCTAssertEqual(configurationChanges, 1)
        deviceManager.selectDeviceForSession(uid: settings.selectedAudioDeviceUID)
        XCTAssertEqual(deviceManager.selectedDevice?.uid, "")
    }

    func testChoosingAHiddenDeviceInSettingsShowsItAgain() {
        deviceManager.selectDevice(uid: builtInUID)
        XCTAssertNil(UserDefaults.standard.object(forKey: "hiddenMenuDeviceUIDs"), "no key written for a shown device")

        settings.hiddenMenuDeviceUIDs = [usbUID, "UnpluggedUID"]
        deviceManager.selectDevice(uid: usbUID)
        XCTAssertEqual(settings.hiddenMenuDeviceUIDs, ["UnpluggedUID"])
        XCTAssertTrue(settingsViewModel.menuDevices.contains { $0.uid == usbUID })
    }

    func testAHiddenDeviceStaysHiddenAfterReconnectAndANewDeviceIsShown() {
        settingsViewModel.setMenuDevice(uid: usbUID, shown: false)
        connect([(builtInUID, "Built-in Mic")])
        XCTAssertEqual(settings.hiddenMenuDeviceUIDs, [usbUID])

        connect([(usbUID, "USB Mic"), (builtInUID, "Built-in Mic"), ("NewMicUID", "New Mic")])
        XCTAssertEqual(settings.hiddenMenuDeviceUIDs, [usbUID])
        for uids in [settingsViewModel.menuDevices.map(\.uid), recordingViewModel.menuDevices.map(\.uid)] {
            XCTAssertFalse(uids.contains(usbUID))
            XCTAssertTrue(uids.contains("NewMicUID"))
        }
    }

    func testDeviceSummaryReadsAllThenNamesThenCount() {
        let l10n = LocalizationManager.shared
        settings.hiddenMenuDeviceUIDs = ["UnpluggedUID"]
        XCTAssertEqual(settingsViewModel.menuDevicesSummary, l10n.string("settings.general.menuDevices.all"))

        settingsViewModel.setMenuDevice(uid: usbUID, shown: false)
        XCTAssertEqual(settingsViewModel.menuDevicesSummary, "Built-in Mic")

        settings.hiddenMenuDeviceUIDs = []
        connect([("a", "A Mic"), ("b", "B Mic"), ("c", "C Mic"), ("d", "D Mic")])
        settingsViewModel.setMenuDevice(uid: "a", shown: false)
        settingsViewModel.setMenuDevice(uid: "b", shown: false)
        XCTAssertEqual(settingsViewModel.menuDevicesSummary, "C Mic, D Mic")
        settingsViewModel.setMenuDevice(uid: "b", shown: true)
        XCTAssertEqual(settingsViewModel.menuDevicesSummary, l10n.string("settings.general.menuItems.count", args: 3, 4))
    }

    func testDeviceSummaryReadsTheCountWhenEveryConnectedDeviceIsHidden() {
        settings.hiddenMenuDeviceUIDs = [usbUID]
        connect([(usbUID, "USB Mic")])
        XCTAssertTrue(settingsViewModel.menuDevices.isEmpty)
        let summary = settingsViewModel.menuDevicesSummary
        XCTAssertEqual(summary, LocalizationManager.shared.string("settings.general.menuItems.count", args: 0, 1))
        XCTAssertFalse(summary.isEmpty)
    }

    func testDeviceChangeIsLoggedWithNamesAndNoUID() {
        withLogCapture { capture in
            settingsViewModel.setMenuDevice(uid: usbUID, shown: false)
            settingsViewModel.setMenuDevice(uid: usbUID, shown: true)
            let entries = capture.entries("Recording window devices changed")
            XCTAssertEqual(entries.count, 2)
            XCTAssertEqual(entries.first?.category, "settings")
            XCTAssertEqual(entries.first?.level, "INFO")
            XCTAssertEqual(entries.first?.metadata?["old"], "")
            XCTAssertEqual(entries.first?.metadata?["new"], "USB Mic")
            XCTAssertEqual(entries.last?.metadata?["old"], "USB Mic")
            XCTAssertEqual(entries.last?.metadata?["new"], "")
            for entry in entries {
                XCTAssertFalse((entry.metadata ?? [:]).values.contains { $0.contains(usbUID) })
            }
        }
    }
}
