import Foundation
import Testing
@testable import Verborra

// MARK: - OverlayMenuFilterTests (issues #34, #37)

/// The one filter behind the recording window's language and microphone menus and the 1 · 2 keys.
struct OverlayMenuFilterTests {
    private static func device(_ uid: String) -> AudioDevice {
        AudioDevice(uid: uid, name: uid.isEmpty ? "System Default" : uid.uppercased(), audioDeviceID: 0,
                    transportType: .unknown, isSystemDefault: false)
    }

    private static func ids(_ model: OverlayMenuModel) -> [String] {
        model.rows.compactMap { if case .item(let item) = $0 { item.id } else { nil } }
    }

    @Test func languagesKeepOnlyTheShownOnesInOrder() {
        let hidden = Set(SupportedLanguage.allCases.map(\.rawValue)).subtracting(["en", "ru"])
        #expect(OverlayMenuFilter.languages(hidden: hidden, selected: nil) == [.en, .ru])
    }

    @Test func aLanguageNotInTheHiddenSetIsShown() {
        #expect(OverlayMenuFilter.languages(hidden: ["es"], selected: nil, from: [.en, .ru, .es]) == [.en, .ru])
        #expect(OverlayMenuFilter.languages(hidden: ["es"], selected: nil, from: [.en, .ru, .es, .fr]) == [.en, .ru, .fr])
    }

    @Test func theSelectedLanguageStaysWhenEverythingIsHidden() {
        let hidden = Set(SupportedLanguage.allCases.map(\.rawValue))
        #expect(OverlayMenuFilter.languages(hidden: hidden, selected: .de) == [.de])
    }

    @Test func devicesKeepSystemDefaultTheShownOnesAndTheSelectedOne() {
        let devices = ["", "a", "b"].map(Self.device)
        #expect(OverlayMenuFilter.devices(devices, hidden: ["a", "b"], selectedUID: "b").map(\.uid) == ["", "b"])
        #expect(OverlayMenuFilter.devices(devices, hidden: [""], selectedUID: nil).map(\.uid) == ["", "a", "b"])
        let withNew = ["", "a", "c"].map(Self.device)
        #expect(OverlayMenuFilter.devices(withNew, hidden: ["a"], selectedUID: nil).map(\.uid) == ["", "c"])
    }

    @Test func languageModelListsOnlyTheGivenLanguages() {
        let model = OverlayMenuModel.language(title: "Output language", languages: [.en, .ru], selected: .en) {
            $0.rawValue
        }
        #expect(Self.ids(model) == ["en", "ru"])
    }

    @Test func microphoneModelFilteredToSystemDefaultHasNoDivider() {
        let devices = OverlayMenuFilter.devices(["", "a", "b"].map(Self.device), hidden: ["a", "b"], selectedUID: "")
        let model = OverlayMenuModel.microphone(title: "Input device", devices: devices, selectedUID: "")
        #expect(Self.ids(model) == [""])
        #expect(!model.rows.contains(.divider))
    }
}
