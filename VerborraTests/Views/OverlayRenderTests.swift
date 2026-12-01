import AppKit
import SwiftUI
import XCTest
@testable import Verborra

// MARK: - ChatBubbleLayoutTests (issue #5)

/// The chat rows are measured by SwiftUI as it lays them out in the 496 pt list: a long bubble's row is as tall
/// as the wrapped bubble (no overlap with the next row), a short bubble keeps the 200 pt minimum width.
@MainActor
final class ChatBubbleLayoutTests: XCTestCase {
    private let listWidth: CGFloat = 496
    private let maxWidth = ChatView.UIConstants.bubbleMaxWidth
    private let longText = String(
        repeating: "This is a long reply that must wrap over several lines in the bubble. ", count: 7
    )

    func testLongBubbleRowIsAsTallAsTheWrappedBubble() {
        XCTAssertGreaterThan(longText.count, 470)
        for role in [ChatMessageRole.assistant, .user] {
            let message = ChatMessage(role: role, content: longText)
            let row = Self.chat(message).row(for: message)
            let rowHeight = Self.size(of: row, width: listWidth).height
            let bubbleHeight = Self.size(of: Self.bubble(message).frame(width: maxWidth), width: maxWidth).height

            XCTAssertGreaterThan(bubbleHeight, 100, "\(role): the long text wraps over several lines")
            XCTAssertEqual(rowHeight, bubbleHeight, accuracy: 0.5, "\(role): the row must hold the wrapped bubble")
        }
    }

    func testShortBubbleKeepsTheMinimumWidth() {
        for role in [ChatMessageRole.assistant, .user] {
            let message = ChatMessage(role: role, content: "Short.")
            let row = Self.chat(message).row(for: message)
            let width = NSHostingView(rootView: row.fixedSize()).fittingSize.width
            XCTAssertEqual(width, ChatView.UIConstants.bubbleMinWidth, accuracy: 0.5, "\(role)")
        }
    }

    private static func chat(_ message: ChatMessage) -> ChatView {
        ChatView(messages: [message], onToggleCollapse: { _ in }, onCopyMessage: { _ in })
    }

    private static func bubble(_ message: ChatMessage) -> ChatBubbleView {
        ChatBubbleView(message: message, isLastAssistant: true, onToggleCollapse: {}, onCopy: {})
    }

    private static func size(of view: some View, width: CGFloat) -> CGSize {
        NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: 10_000))
    }
}

// MARK: - OverlayShellRenderTests (issue #5)

/// Draws the shell in a window of the test host and records the size its content gets in every frame: width and
/// height must run on their own springs (boards 2.3 and 2.4), not jump to the final size or share one spring.
@MainActor
final class OverlayShellRenderTests: XCTestCase {
    private let compact = OverlayLayout.compactSize
    private let chat = OverlayLayout.chatSize
    private var window: NSWindow?

    override func tearDown() {
        MainActor.assumeIsolated {
            window?.orderOut(nil)
            window = nil
        }
        super.tearDown()
    }

    func testMorphGrowsWidthBeforeHeight() {
        let model = ShellProbeModel(presented: true)
        let recorder = host(model)
        pump(1.5)

        recorder.reset()
        model.phase = .postProcessing
        pump(1.5)

        let frames = recorder.frames
        XCTAssertTrue(
            frames.contains { $0.size.width > compact.width && $0.size.width < chat.width },
            "the width passes through values between the compact and the chat width"
        )
        XCTAssertTrue(
            frames.contains { $0.size.height > compact.height && $0.size.height < chat.height },
            "the height passes through values between the compact and the chat height"
        )
        guard let width = frames.max(by: { $0.size.width < $1.size.width }),
              let height = frames.max(by: { $0.size.height < $1.size.height })
        else { return XCTFail("nothing was drawn") }
        XCTAssertGreaterThan(width.size.width, chat.width, "the width spring overshoots")
        XCTAssertGreaterThan(height.size.height, chat.height, "the height spring overshoots")
        XCTAssertLessThanOrEqual(width.time + 0.04, height.time, "the width peaks before the height")
    }

    func testAppearGrowsHeightBeforeWidth() {
        let model = ShellProbeModel(presented: false)
        let recorder = host(model)
        pump(0.3)
        XCTAssertEqual(recorder.frames.last?.size, OverlayLayout.seedSize, "the shell waits as the seed")

        recorder.reset()
        model.presented = true
        pump(1.5)

        let frames = recorder.frames
        XCTAssertTrue(
            frames.contains { $0.size.width < compact.width / 2 && $0.size.height < compact.height / 2 },
            "the shell grows from the seed"
        )
        guard let width = frames.max(by: { $0.size.width < $1.size.width }),
              let height = frames.max(by: { $0.size.height < $1.size.height })
        else { return XCTFail("nothing was drawn") }
        XCTAssertGreaterThan(height.size.height, compact.height, "the height spring overshoots")
        XCTAssertGreaterThan(width.size.width, compact.width, "the width spring overshoots")
        XCTAssertLessThanOrEqual(height.time + 0.04, width.time, "the height peaks before the width")
        XCTAssertLessThanOrEqual(
            width.size.width, compact.width + 2 * OverlayLayout.canvasMargin + 2, "the shell stays inside the canvas"
        )
    }

    private func host(_ model: ShellProbeModel) -> ShapeRecorder {
        let recorder = ShapeRecorder()
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 800),
            styleMask: [.borderless], backing: .buffered, defer: false
        )
        window.contentView = NSHostingView(rootView: ShellProbe(model: model, recorder: recorder))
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

@Observable
private final class ShellProbeModel {
    var presented: Bool
    var phase = WindowPhase.preProcessing

    init(presented: Bool) {
        self.presented = presented
    }
}

private struct ShellProbe: View {
    let model: ShellProbeModel
    let recorder: ShapeRecorder

    var body: some View {
        let size = model.phase == .postProcessing ? OverlayLayout.chatSize : OverlayLayout.compactSize
        OverlayShellContainer(
            size: size, presented: model.presented, phase: model.phase, motion: .standard,
            fill: .glass(tintOpacity: 0.4)
        ) {
            RecordingShape(recorder: recorder).fill(.blue)
        }
        .padding(OverlayLayout.canvasMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

/// Every rect SwiftUI draws the content in, with the time.
private final class ShapeRecorder: @unchecked Sendable {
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

private struct RecordingShape: Shape {
    let recorder: ShapeRecorder

    func path(in rect: CGRect) -> Path {
        recorder.record(rect)
        return Path(rect)
    }
}
