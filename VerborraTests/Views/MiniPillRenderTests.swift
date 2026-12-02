import AppKit
import SwiftUI
import XCTest
@testable import Verborra

// MARK: - MiniPillRenderTests (issue #4)

/// Draws a pill piece in a window of the test host and records the size it gets in every frame: the piece grows
/// from its seed with width and height on their own springs (board 1.3) and shrinks back on hide.
@MainActor
final class MiniPillRenderTests: XCTestCase {
    private let status = OverlayLayout.miniPieceFrames()[3].size
    private var window: NSWindow?
    private var viewModel: RecordingViewModel?

    override func tearDown() {
        MainActor.assumeIsolated {
            window?.orderOut(nil)
            window = nil
            viewModel?.dismissOverlay()
            if viewModel != nil { pump(OverlayMotion.standard.hideDuration + 0.2) }
            viewModel = nil
        }
        super.tearDown()
    }

    func testStatusPieceInflatesFromTheSeed() {
        let model = MPProbeModel(presented: false)
        let recorder = host(model)
        pump(0.3)
        XCTAssertEqual(recorder.frames.last?.size, OverlayLayout.miniCapsuleSeed, "the piece waits as the seed")

        recorder.reset()
        model.presented = true
        pump(1.5)

        let frames = recorder.frames
        guard let first = frames.first,
              let width = frames.max(by: { $0.size.width < $1.size.width }),
              let height = frames.max(by: { $0.size.height < $1.size.height })
        else { return XCTFail("nothing was drawn") }
        XCTAssertLessThan(first.size.width, 150, "the piece grows from the seed")
        XCTAssertGreaterThan(width.size.width, status.width, "the width spring overshoots")
        XCTAssertGreaterThan(height.size.height, status.height, "the height spring overshoots")
        XCTAssertLessThanOrEqual(height.time + 0.04, width.time, "the height peaks before the width")
        XCTAssertEqual(frames.last?.size, status, "the piece rests at its slot size")
    }

    func testPiecesReturnToTheSeedOnHide() {
        let model = MPProbeModel(presented: true)
        let recorder = host(model)
        pump(1.5)
        XCTAssertEqual(recorder.frames.last?.size, status)

        model.presented = false
        pump(0.8)

        XCTAssertEqual(recorder.frames.last?.size, OverlayLayout.miniCapsuleSeed, "the piece is back at the seed")
    }

    func testReducedMotionKeepsThePiecesAtRestSize() {
        let model = MPProbeModel(presented: false)
        let recorder = host(model, motion: .reduced)
        pump(0.3)
        model.presented = true
        pump(0.6)
        model.presented = false
        pump(0.4)

        let sizes = Set(recorder.frames.map { "\($0.size)" })
        XCTAssertEqual(sizes, ["\(status)"], "no grow or shrink, only the cross-fade")
    }

    func testPillKeepsItsSizeInEveryState() {
        let viewModel = makeViewModel()
        let margin = OverlayLayout.canvasMargin
        let expected = CGSize(
            width: OverlayLayout.miniSize.width + 2 * margin, height: OverlayLayout.miniSize.height + 2 * margin
        )
        let states: [RecordingState] = [
            .starting(attempt: 1), .recording(duration: 3, remaining: 57), .transcribing, .formatting,
            .error(.apiKeyNotConfigured)
        ]
        for state in states {
            viewModel.state = state
            let size = NSHostingView(rootView: MiniPillView(viewModel: viewModel)).fittingSize
            XCTAssertEqual(size.width, expected.width, accuracy: 0.5, "\(state)")
            XCTAssertEqual(size.height, expected.height, accuracy: 0.5, "\(state)")
        }
    }

    func testBubbleOpensTheSharedMenu() async throws {
        let viewModel = makeViewModel()
        self.viewModel = viewModel
        viewModel.toggleCompact()
        let deadline = Date().addingTimeInterval(3)
        while !viewModel.overlayManager.isVisible, Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? OverlayPanel }.first { $0.isVisible })
        let menus = viewModel.overlayManager.menus

        menus.toggle(.language, anchor: CGRect(x: 150, y: 60, width: 48, height: 48), viewModel: viewModel)
        pump(0.3)

        XCTAssertEqual(menus.openKind, .language)
        XCTAssertNotNil(panel.childWindows?.first as? OverlayMenuPanel)
        let current = viewModel.selectedTextLanguage
        let other = try XCTUnwrap(SupportedLanguage.allCases.first { $0 != current })
        menus.select(other.rawValue)
        XCTAssertEqual(viewModel.selectedTextLanguage, other)
        XCTAssertNil(menus.openKind)
    }

    // MARK: - Helpers

    private func makeViewModel() -> RecordingViewModel {
        let keychain = MockKeychainService()
        try? keychain.save("sk-test", forKey: "openai-api-key")
        let settings = AppSettings(keychainService: keychain)
        settings.isOnboardingCompleted = true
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

    private func host(_ model: MPProbeModel, motion: OverlayMotion = .standard) -> MPShapeRecorder {
        let recorder = MPShapeRecorder()
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 240),
            styleMask: [.borderless], backing: .buffered, defer: false
        )
        window.contentView = NSHostingView(rootView: MPPieceProbe(model: model, recorder: recorder, motion: motion))
        window.alphaValue = 0.02
        window.ignoresMouseEvents = true
        window.orderFrontRegardless()
        self.window = window
        return recorder
    }

    private func pump(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }
}

// MARK: - Probes

@Observable
private final class MPProbeModel {
    var presented: Bool

    init(presented: Bool) {
        self.presented = presented
    }
}

/// The status piece (index 3) with content that fills it and records its rect.
private struct MPPieceProbe: View {
    let model: MPProbeModel
    let recorder: MPShapeRecorder
    let motion: OverlayMotion

    var body: some View {
        MPRecordingShape(recorder: recorder)
            .fill(.blue)
            .modifier(MiniPillPiece(index: 3, presented: model.presented, fill: .opaque))
            .environment(\.overlayMotion, motion)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private final class MPShapeRecorder: @unchecked Sendable {
    struct Frame {
        let size: CGSize
        let time: TimeInterval
    }

    private let lock = NSLock()
    private var start = CACurrentMediaTime()
    private var recorded: [Frame] = []

    var frames: [Frame] { lock.withLock { recorded } }

    func reset() {
        lock.withLock {
            recorded = []
            start = CACurrentMediaTime()
        }
    }

    func record(_ rect: CGRect) {
        lock.withLock { recorded.append(Frame(size: rect.size, time: CACurrentMediaTime() - start)) }
    }
}

private struct MPRecordingShape: Shape {
    let recorder: MPShapeRecorder

    func path(in rect: CGRect) -> Path {
        recorder.record(rect)
        return Path(rect)
    }
}
