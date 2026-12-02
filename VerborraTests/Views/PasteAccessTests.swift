import AppKit
import SwiftUI
import XCTest
@testable import Verborra

// MARK: - PasteAccessTests (issues #35, #36)

/// Paste without Accessibility access: the tooltip with a **Settings** button and the click routing of the
/// tooltip layer. Hover cannot be synthesised in the test host, so the request is injected through
/// `OverlayTooltipKey` and the plate's rect comes from the layer's own placement function.
@MainActor
final class PasteAccessTests: XCTestCase {
    private let size = CGSize(width: 400, height: 200)
    /// The control the tooltip belongs to, in the probe's top-left coordinates.
    private let anchor = CGRect(x: 180, y: 150, width: 40, height: 30)
    private var panel: OverlayPanel?

    override func tearDown() {
        MainActor.assumeIsolated {
            panel?.removeContent()
            panel = nil
        }
        super.tearDown()
    }

    // MARK: Tooltip with an action

    func testLayerGivesClicksToTheActionPlateOnly() throws {
        let counter = ClickCounter()
        let action = OverlayTooltipAction(title: "Settings") { counter.action += 1 }
        let plate = try showProbe(counter: counter, action: action)

        click(CGPoint(x: plate.maxX - 12, y: plate.midY))
        XCTAssertEqual(counter.action, 1, "a click on the plate's button fires the action once")
        XCTAssertEqual(counter.below, 0, "the control under the plate gets nothing")

        click(CGPoint(x: 20, y: 20))
        XCTAssertEqual(counter.below, 1, "a click away from the plate reaches the control below")
        XCTAssertEqual(counter.action, 1)

        let plain = ClickCounter()
        let plainPlate = try showProbe(counter: plain, action: nil)
        click(CGPoint(x: plainPlate.midX, y: plainPlate.midY))
        XCTAssertEqual(plain.below, 1, "a tooltip without an action takes no clicks")
    }

    func testActionPlateIsWiderThanThePlainPlate() {
        let title = "Needs Accessibility access"
        let action = OverlayTooltipAction(title: "Settings") {}
        let plain = NSHostingView(rootView: OverlayTooltipPlate(title: title, keycaps: []).fixedSize()).fittingSize
        let withAction = NSHostingView(
            rootView: OverlayTooltipPlate(title: title, keycaps: [], action: action).fixedSize()
        ).fittingSize
        XCTAssertGreaterThan(withAction.width, plain.width + 30, "the plate makes room for the button")
    }

    // MARK: Paste without access

    func testPasteTipTable() {
        let granted = ControlBarView.pasteTip(hasAccessibility: true, isInputRecording: false)
        XCTAssertEqual(granted.key, "overlay.tip.paste")
        XCTAssertEqual(granted.keycaps, ["⌥", "V"])
        XCTAssertFalse(granted.offersSettings)

        let missing = ControlBarView.pasteTip(hasAccessibility: false, isInputRecording: false)
        XCTAssertEqual(missing.key, "overlay.tip.pasteNoAccess")
        XCTAssertEqual(missing.keycaps, [], "⌥ V does not paste without access")
        XCTAssertTrue(missing.offersSettings)

        let recording = ControlBarView.pasteTip(hasAccessibility: false, isInputRecording: true)
        XCTAssertEqual(recording.key, "overlay.tip.pasteNoAccess")
        XCTAssertEqual(recording.keycaps, [])
        XCTAssertFalse(recording.offersSettings, "no way out of a voice input from a tooltip")
    }

    func testSettingsFromPasteKeepsTheChat() {
        let viewModel = makeViewModel()
        var opened: [String?] = []
        viewModel.settingsOpener = { opened.append($0) }
        viewModel.windowPhase = .postProcessing
        viewModel.chatSession = ChatSession(systemPrompt: viewModel.selectedPrompt, voiceLanguage: .en, textLanguage: .ru)

        viewModel.openSettings(tab: "general", keepsOverlay: true)
        XCTAssertEqual(opened, ["general"])
        XCTAssertEqual(viewModel.windowPhase, .postProcessing, "the window stays")
        XCTAssertNotNil(viewModel.chatSession, "the chat stays")

        viewModel.openSettings()
        XCTAssertEqual(opened, ["general", nil])
        XCTAssertNil(viewModel.chatSession, "the notices' Settings still closes the window")
        XCTAssertEqual(viewModel.windowPhase, .preProcessing)
    }

    func testGeneralIsASettingsTab() {
        XCTAssertEqual(SettingsTab(rawValue: "general"), .general)
    }

    func testPasteNoAccessLabelIsLocalized() throws {
        for language in [SupportedLanguage.en, .ru] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"))
            let l10n = LocalizationManager(language: language, bundle: try XCTUnwrap(Bundle(path: path)))
            let label = l10n.string("overlay.a11y.pasteNoAccess")
            if language == .en {
                XCTAssertEqual(label, "Paste, unavailable: needs Accessibility access")
            } else {
                XCTAssertNotNil(label.range(of: "\\p{Cyrillic}", options: .regularExpression), label)
            }
        }
    }

    // MARK: Helpers

    private func makeViewModel() -> RecordingViewModel {
        let settings = AppSettings(keychainService: MockKeychainService())
        return RecordingViewModel(
            audioCaptureService: MockAudioCaptureService(),
            transcriptionService: MockTranscriptionService(),
            formattingService: MockFormattingService(),
            pasteService: MockPasteService(),
            settings: settings,
            promptsStore: PromptsStore(fileURL: FileManager.default.temporaryDirectory
                .appendingPathComponent("test-prompts-\(UUID().uuidString).json")),
            audioDeviceManager: AudioDeviceManager(provider: MockAudioDeviceProvider(), settings: settings)
        )
    }

    /// Shows the probe in a real panel and returns the plate's rect in the probe's top-left coordinates.
    private func showProbe(counter: ClickCounter, action: OverlayTooltipAction?) throws -> CGRect {
        panel?.removeContent()
        let panel = OverlayPanel()
        panel.setContent(TooltipProbe(counter: counter, action: action, anchor: anchor))
        let screen = try XCTUnwrap(NSScreen.main)
        panel.present(frame: CGRect(
            x: screen.frame.midX - size.width / 2, y: screen.frame.midY, width: size.width, height: size.height
        ))
        self.panel = panel
        pump(0.5)
        let plateSize = NSHostingView(
            rootView: OverlayTooltipPlate(title: TooltipProbe.title, keycaps: [], action: action).fixedSize()
        ).fittingSize
        return OverlayTooltipRequest.plateFrame(size: plateSize, anchor: anchor, alignment: .center)
    }

    /// A left click at `point` (top-left coordinates of the probe).
    private func click(_ point: CGPoint) {
        guard let panel else { return XCTFail("no panel") }
        let location = CGPoint(x: point.x, y: size.height - point.y)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            guard let event = NSEvent.mouseEvent(
                with: type, location: location, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: panel.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            ) else { return XCTFail("no event") }
            panel.sendEvent(event)
        }
        pump(0.2)
    }

    private func pump(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }
}

private final class ClickCounter {
    var below = 0
    var action = 0
}

/// A full-size button with a tooltip request at `anchor`, under the tooltip layer.
private struct TooltipProbe: View {
    static let title = "Needs Accessibility access"
    let counter: ClickCounter
    let action: OverlayTooltipAction?
    let anchor: CGRect

    var body: some View {
        Button { counter.below += 1 } label: {
            Color.blue.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topLeading) {
            Color.clear
                .frame(width: anchor.width, height: anchor.height)
                .anchorPreference(key: OverlayTooltipKey.self, value: .bounds) {
                    [OverlayTooltipRequest(title: Self.title, keycaps: [], alignment: .center, anchor: $0, action: action)]
                }
                .padding(.leading, anchor.minX)
                .padding(.top, anchor.minY)
                .allowsHitTesting(false)
        }
        .overlayTooltipLayer()
    }
}
