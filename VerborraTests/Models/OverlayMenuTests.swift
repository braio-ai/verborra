import CoreGraphics
import Foundation
import Testing
@testable import Verborra

// MARK: - OverlayMenuModelTests (issue #5, R19)

struct OverlayMenuModelTests {
    private static func device(_ uid: String, _ name: String, _ transport: AudioDeviceTransportType) -> AudioDevice {
        AudioDevice(uid: uid, name: name, audioDeviceID: 0, transportType: transport, isSystemDefault: false)
    }

    private static let devices = [
        device("", "System Default", .unknown),
        device("a", "AirPods", .bluetooth),
        device("b", "MacBook Microphone", .builtIn)
    ]

    private static func ids(_ model: OverlayMenuModel) -> [String] {
        model.rows.compactMap { if case .item(let item) = $0 { item.id } else { nil } }
    }

    @Test func microphoneRowsAreHeaderSystemDefaultDividerDevices() {
        let model = OverlayMenuModel.microphone(title: "Input device", devices: Self.devices, selectedUID: "a")
        #expect(model.kind == .microphone)
        #expect(model.rows.first == .header("Input device"))
        #expect(model.rows[2] == .divider)
        #expect(Self.ids(model) == ["", "a", "b"])
        let selected = model.rows.compactMap { if case .item(let item) = $0, item.isSelected { item.id } else { nil } }
        #expect(selected == ["a"])
        #expect(model.rows[3] == .item(OverlayMenuItem(
            id: "a", title: "AirPods", isSelected: true, trailing: .icon("headphones", tinted: false)
        )))
    }

    @Test func microphoneWithoutSelectionChecksSystemDefaultAndOmitsALoneDivider() {
        let model = OverlayMenuModel.microphone(title: "Input device", devices: [Self.devices[0]], selectedUID: nil)
        #expect(!model.rows.contains(.divider))
        #expect(model.rows.last == .item(OverlayMenuItem(
            id: "", title: "System Default", isSelected: true, trailing: .icon("mic", tinted: false)
        )))
    }

    @Test func languageRowsCarryTheCodeOnTheRight() {
        let model = OverlayMenuModel.language(title: "Output language", selected: .ru) { $0.rawValue.uppercased() + "!" }
        #expect(Self.ids(model) == SupportedLanguage.allCases.map(\.rawValue))
        #expect(model.rows.first == .header("Output language"))
        #expect(model.rows.contains(.item(OverlayMenuItem(id: "ru", title: "RU!", isSelected: true, trailing: .code("RU")))))
    }

    @Test func promptRowsTintEveryPromptButSpeechToText() {
        let speech = SystemPrompt(
            name: "Speech To Text", content: "", isSystem: true, systemId: SystemPromptDefinition.simpleVoiceToText.id
        )
        let custom = SystemPrompt(name: "Email reply", content: "x")
        let model = OverlayMenuModel.prompt(title: "Using prompt", prompts: [speech, custom], selectedID: custom.id)
        #expect(model.rows[1] == .item(OverlayMenuItem(
            id: speech.id.uuidString, title: speech.name, isSelected: false, trailing: .icon("text.alignleft", tinted: false)
        )))
        #expect(model.rows[2] == .item(OverlayMenuItem(
            id: custom.id.uuidString, title: "Email reply", isSelected: true, trailing: .icon("sparkles", tinted: true)
        )))
    }

    @Test func arrowsSkipHeadersAndDividersAndWrap() {
        var model = OverlayMenuModel.microphone(title: "Input device", devices: Self.devices, selectedUID: nil)
        #expect(model.highlightedItem == nil)
        model.moveHighlight(by: 1)
        #expect(model.highlightedItem?.id == "")
        model.moveHighlight(by: 1)
        #expect(model.highlightedItem?.id == "a")
        model.moveHighlight(by: 1)
        model.moveHighlight(by: 1)
        #expect(model.highlightedItem?.id == "", "Down from the last item wraps to the first")
        model.moveHighlight(by: -1)
        #expect(model.highlightedItem?.id == "b", "Up from the first item wraps to the last")
    }

    @Test func upFromNoHighlightTakesTheLastItem() {
        var model = OverlayMenuModel.microphone(title: "Input device", devices: Self.devices, selectedUID: nil)
        model.moveHighlight(by: -1)
        #expect(model.highlightedItem?.id == "b")
    }

    @Test func hoverHighlightsAnItemAndLeavingClearsIt() {
        var model = OverlayMenuModel.microphone(title: "Input device", devices: Self.devices, selectedUID: nil)
        model.highlight(id: "a")
        #expect(model.highlightedItem?.id == "a")
        model.moveHighlight(by: 1)
        #expect(model.highlightedItem?.id == "b", "the arrows continue from the hovered row")
        model.highlight(id: nil)
        #expect(model.highlighted == nil)
    }

    @Test func aMenuWithoutItemsKeepsNoHighlight() {
        var model = OverlayMenuModel(kind: .prompt, title: "Using prompt", rows: [.header("Using prompt")])
        model.moveHighlight(by: 1)
        #expect(model.highlighted == nil)
    }
}

// MARK: - OverlayMenuLayoutTests (issue #5, R19)

struct OverlayMenuLayoutTests {
    private let visible = CGRect(x: 0, y: 40, width: 1440, height: 820)
    private let size = CGSize(width: 232, height: 360)

    @Test func opensEightPointsAboveAlignedToTheLeadingEdge() {
        let pill = CGRect(x: 500, y: 100, width: 40, height: 28)
        let frame = OverlayMenuLayout.menuFrame(size: size, anchor: pill, visibleFrame: visible)
        #expect(frame == CGRect(x: 500, y: 136, width: 232, height: 360))
    }

    @Test func flipsBelowWhenThereIsNoRoomAbove() {
        let pill = CGRect(x: 500, y: 700, width: 40, height: 28)
        let frame = OverlayMenuLayout.menuFrame(size: size, anchor: pill, visibleFrame: visible)
        #expect(frame == CGRect(x: 500, y: 700 - 8 - 360, width: 232, height: 360))
    }

    @Test func staysOnTheSideWithMoreRoomAndInsideTheScreenWhenNeitherFits() {
        let pill = CGRect(x: 500, y: 300, width: 40, height: 28)
        let tall = CGSize(width: 232, height: 700)
        let frame = OverlayMenuLayout.menuFrame(size: tall, anchor: pill, visibleFrame: visible)
        #expect(frame.maxY == visible.maxY, "above has more room: the menu stays above, pushed down into the screen")
        let low = OverlayMenuLayout.menuFrame(
            size: tall, anchor: CGRect(x: 500, y: 600, width: 40, height: 28), visibleFrame: visible
        )
        #expect(low.minY == visible.minY, "below has more room: the menu opens below, pushed up into the screen")
    }

    @Test func clampsToTheLeftAndRightEdges() {
        let right = OverlayMenuLayout.menuFrame(
            size: size, anchor: CGRect(x: 1400, y: 100, width: 40, height: 28), visibleFrame: visible
        )
        #expect(right.maxX == visible.maxX)
        let left = OverlayMenuLayout.menuFrame(
            size: size, anchor: CGRect(x: -20, y: 100, width: 40, height: 28), visibleFrame: visible
        )
        #expect(left.minX == visible.minX)
    }
}
