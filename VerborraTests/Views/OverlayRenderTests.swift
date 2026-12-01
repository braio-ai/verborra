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

    /// Board 2.3: the compact content stays still and the shell opens around it, and closes around it on hide.
    func testCompactContentStaysCentredThroughAppearAndHide() {
        let model = ShellProbeModel(presented: false)
        let recorder = MidYRecorder()
        show(CompactContentProbe(model: model, recorder: recorder))
        pump(0.3)
        guard let start = recorder.values.last else { return XCTFail("nothing was laid out") }

        model.presented = true
        pump(1.5)
        model.presented = false
        pump(1.0)

        let values = recorder.values
        XCTAssertGreaterThan(values.count, 1, "the content was laid out")
        let drift = values.map { abs($0 - start) }.max() ?? 0
        XCTAssertLessThanOrEqual(drift, 1, "the content's centre does not move")
    }

    /// Fixed-size content (the real compact view is 440 x 114) must not hold the clip and the glass at its size:
    /// the shell starts from the seed and shrinks well below the content on hide.
    func testFixedContentIsClippedToTheShellSize() {
        let model = ShellProbeModel(presented: false)
        let host = NSHostingView(rootView: FixedContentProbe(model: model))
        show(host, size: CGSize(width: 640, height: compact.height + 2 * OverlayLayout.canvasMargin))
        pump(0.3)

        model.presented = true
        var appear: [CGFloat] = []
        let start = CACurrentMediaTime()
        while CACurrentMediaTime() - start < 0.15 {
            pump(0.01)
            appear.append(Self.inkWidth(host))
        }
        pump(1.5)
        XCTAssertEqual(Self.inkWidth(host), compact.width, accuracy: 4, "at rest the shell shows the whole content")

        model.presented = false
        var hide: [CGFloat] = []
        let hideStart = CACurrentMediaTime()
        while CACurrentMediaTime() - hideStart < OverlayMotion.standard.hide.total {
            pump(0.01)
            hide.append(Self.inkWidth(host))
        }

        let firstDrawn = appear.filter { $0 > 0 }.min() ?? .infinity
        // The old frame never drew it below 220 pt (440 at the 0.5 start scale).
        XCTAssertLessThan(firstDrawn, 5 * OverlayLayout.seedSize.width, "the appear starts near the seed")
        let smallest = hide.filter { $0 > 0 }.min() ?? .infinity
        XCTAssertLessThan(smallest, 100, "the hide shrinks the shell below the content")
    }

    /// The width of the drawn content (pure blue) across the middle of the canvas, in points.
    private static func inkWidth(_ view: NSView) -> CGFloat {
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds), let data = rep.bitmapData
        else { return 0 }
        view.cacheDisplay(in: view.bounds, to: rep)
        let scale = CGFloat(rep.pixelsWide) / view.bounds.width
        var minX = Int.max
        var maxX = Int.min
        for row in rep.pixelsHigh / 2 - 2...rep.pixelsHigh / 2 + 2 {
            for column in 0..<rep.pixelsWide {
                let pixel = row * rep.bytesPerRow + column * rep.samplesPerPixel
                guard Int(data[pixel + 2]) - Int(data[pixel]) > 16 else { continue }
                minX = min(minX, column)
                maxX = max(maxX, column)
            }
        }
        return minX > maxX ? 0 : CGFloat(maxX - minX + 1) / scale
    }

    private func host(_ model: ShellProbeModel) -> ShapeRecorder {
        let recorder = ShapeRecorder()
        show(ShellProbe(model: model, recorder: recorder))
        return recorder
    }

    private func show(_ view: some View) {
        show(NSHostingView(rootView: view))
    }

    private func show(_ contentView: NSView, size: CGSize = CGSize(width: 800, height: 800)) {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless], backing: .buffered, defer: false
        )
        window.contentView = contentView
        window.alphaValue = 0.02
        window.ignoresMouseEvents = true
        window.orderFrontRegardless()
        self.window = window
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

private struct CompactContentProbe: View {
    let model: ShellProbeModel
    let recorder: MidYRecorder

    var body: some View {
        let size = OverlayLayout.compactSize
        OverlayShellContainer(
            size: size, presented: model.presented, phase: .preProcessing, motion: .standard,
            fill: .glass(tintOpacity: 0.4)
        ) {
            Color.blue
                .frame(width: size.width, height: size.height)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).midY } action: { recorder.record($0) }
        }
        .padding(OverlayLayout.canvasMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

/// The opaque shell around fixed 440 x 114 content, in a canvas just large enough for the shell.
private struct FixedContentProbe: View {
    let model: ShellProbeModel

    var body: some View {
        let size = OverlayLayout.compactSize
        OverlayShellContainer(
            size: size, presented: model.presented, phase: .preProcessing, motion: .standard, fill: .opaque
        ) {
            Color(.sRGB, red: 0, green: 0, blue: 1).frame(width: size.width, height: size.height)
        }
        .padding(OverlayLayout.canvasMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

/// The content's vertical centre in the window at every layout pass.
private final class MidYRecorder {
    private(set) var values: [CGFloat] = []

    func record(_ value: CGFloat) {
        values.append(value)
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

// MARK: - OverlayPanelInputTests (issue #5)

/// The transparent canvas margin around the shell passes clicks to the app behind; the shell takes them. From the
/// start of the hide until the next show the panel drops mouse events instead (R18).
@MainActor
final class OverlayPanelInputTests: XCTestCase {
    private let margin = OverlayLayout.canvasMargin
    private let compact = OverlayLayout.compactSize
    private var manager: OverlayManager?

    override func tearDown() {
        MainActor.assumeIsolated {
            manager?.dismiss()
            pump(OverlayMotion.standard.hideDuration + 0.2)
            manager = nil
        }
        super.tearDown()
    }

    func testMarginPassesClicksAndHideDropsThem() throws {
        let recorder = MouseDownRecorder()
        let manager = OverlayManager()
        self.manager = manager
        let before = Set(NSApp.windows.map(ObjectIdentifier.init))
        manager.show(with: content(recorder))
        let panel = try XCTUnwrap(
            NSApp.windows.first { $0 is OverlayPanel && !before.contains(ObjectIdentifier($0)) }
        )
        center(panel)
        pump(0.5)
        assertHits(panel, "first show")
        assertMouseDown(panel, recorder, reaches: true, "first show")

        manager.dismiss()
        assertMouseDown(panel, recorder, reaches: false, "during the hide")
        pump(OverlayMotion.standard.hideDuration + 0.2)
        manager.show(with: content(recorder))
        center(panel)
        pump(0.5)
        assertHits(panel, "show after a hide")
        assertMouseDown(panel, recorder, reaches: true, "show after a hide")

        manager.dismiss()
        pump(0.1)
        assertMouseDown(panel, recorder, reaches: false, "early in the hide")
        manager.show(with: content(recorder))
        center(panel)
        pump(0.5)
        assertHits(panel, "show during the hide")
        assertMouseDown(panel, recorder, reaches: true, "show during the hide")
    }

    /// Away from the Dock, which may cover the bottom of the screen in the test host.
    private func center(_ panel: NSWindow) {
        guard let screen = panel.screen ?? NSScreen.main else { return }
        panel.setFrameOrigin(CGPoint(x: screen.frame.midX - panel.frame.width / 2, y: screen.frame.midY))
    }

    private func content(_ recorder: MouseDownRecorder) -> some View {
        MouseDownView(recorder: recorder)
            .frame(width: compact.width, height: compact.height)
            .padding(margin)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

    /// The shell in screen coordinates: bottom-aligned in the canvas, inset by the margin.
    private func shell(of panel: NSWindow) -> CGRect {
        CGRect(
            x: panel.frame.minX + margin, y: panel.frame.minY + margin, width: compact.width, height: compact.height
        )
    }

    private func assertHits(_ panel: NSWindow, _ context: String) {
        let shell = shell(of: panel)
        // Start below the windows above the panel (a lock screen covers everything) so the hit is the panel or
        // what lies behind it.
        let above = CGWindowListCopyWindowInfo(.optionOnScreenAboveWindow, CGWindowID(panel.windowNumber))
            as? [[String: Any]] ?? []
        let start = above.last?[kCGWindowNumber as String] as? Int ?? 0
        let hit = { NSWindow.windowNumber(at: $0, belowWindowWithWindowNumber: start) }
        XCTAssertEqual(hit(CGPoint(x: shell.midX, y: shell.midY)), panel.windowNumber, "\(context): shell centre")
        let margins = [
            ("left", CGPoint(x: shell.minX - 10, y: shell.midY)),
            ("above", CGPoint(x: shell.midX, y: shell.maxY + 10)),
            ("below", CGPoint(x: shell.midX, y: shell.minY - 10))
        ]
        for (name, point) in margins {
            XCTAssertNotEqual(hit(point), panel.windowNumber, "\(context): 10 pt \(name) of the shell passes through")
        }
    }

    private func assertMouseDown(
        _ panel: NSWindow, _ recorder: MouseDownRecorder, reaches: Bool, _ context: String
    ) {
        let shell = shell(of: panel)
        let location = panel.convertPoint(fromScreen: CGPoint(x: shell.midX, y: shell.midY))
        let count = recorder.count
        guard let event = NSEvent.mouseEvent(
            with: .leftMouseDown, location: location, modifierFlags: [], timestamp: 0,
            windowNumber: panel.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
        ) else { return XCTFail("no event") }
        panel.sendEvent(event)
        XCTAssertEqual(recorder.count, count + (reaches ? 1 : 0), "\(context): mouse-down reaches the content")
    }

    private func pump(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }
}

private final class MouseDownRecorder {
    var count = 0
}

/// An opaque view that counts mouse-downs and never starts a window drag.
private struct MouseDownView: NSViewRepresentable {
    let recorder: MouseDownRecorder

    final class View: NSView {
        var recorder: MouseDownRecorder?
        override var mouseDownCanMoveWindow: Bool { false }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) { recorder?.count += 1 }
    }

    func makeNSView(context: Context) -> View {
        let view = View()
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.systemBlue.cgColor
        view.recorder = recorder
        return view
    }

    func updateNSView(_ view: View, context: Context) {
        view.recorder = recorder
    }
}
