import AppKit
import SwiftUI
import XCTest
@testable import Verborra

// MARK: - MiniPillMotionParityTests (issue #4, task 7, R12)

/// The control stage of the compact pill: it must move like the full window (same tokens, same modifiers) and put
/// every tooltip and menu where it belongs. Frame recorders as `OverlayShellRenderTests`; a real `OverlayPanel` for
/// the menus. Hover cannot be synthesised in the test host (AppKit's tracking areas follow the real cursor), so the
/// tooltip rects come from the layer's own placement function at the pieces' rest frames (R15).
@MainActor
final class MiniPillMotionParityTests: XCTestCase {
    private let margin = OverlayLayout.canvasMargin
    private let pieces = OverlayLayout.miniPieceFrames()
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

    // MARK: Motion

    func testMiniGeometryUsesTheFullWindowSprings() {
        // The pill has no geometry spring or hide timing of its own: only its content scale is a spring.
        let springs = Mirror(reflecting: OverlayMotion.Mini()).children
            .filter { $0.value is SpringSpec }.compactMap(\.label)
        XCTAssertEqual(springs, ["contentScale"])
        for motion in [OverlayMotion.standard, .calm, .reduced] {
            XCTAssertEqual(motion.appear.width, OverlayMotion.standard.appear.width)
            XCTAssertEqual(motion.appear.height, OverlayMotion.standard.appear.height)
            XCTAssertEqual(motion.hide, OverlayMotion.standard.hide)
        }

        // Drawn side by side: the status piece (no delay) and the full window's shell peak at the same moments.
        let model = MPPProbeModel(presented: false)
        let mini = (0..<5).map { _ in MPPShapeRecorder() }
        let shell = MPPShapeRecorder()
        show(HStack(spacing: 0) {
            MPPPiecesProbe(model: model, recorders: mini, motion: .standard)
            MPPShellProbe(model: model, recorder: shell, motion: .standard)
        }, size: CGSize(width: 1200, height: 300))
        pump(0.3)
        (mini + [shell]).forEach { $0.reset() }
        model.presented = true
        pump(1.5)

        let status = mini[3].frames
        guard let miniWidth = status.max(by: { $0.size.width < $1.size.width }),
              let miniHeight = status.max(by: { $0.size.height < $1.size.height }),
              let shellWidth = shell.frames.max(by: { $0.size.width < $1.size.width }),
              let shellHeight = shell.frames.max(by: { $0.size.height < $1.size.height })
        else { return XCTFail("nothing was drawn") }
        XCTAssertEqual(miniWidth.time, shellWidth.time, accuracy: 0.05, "the width runs on the full window's spring")
        XCTAssertEqual(miniHeight.time, shellHeight.time, accuracy: 0.05, "the height runs on the full window's spring")
        XCTAssertLessThan(miniHeight.time, miniWidth.time, "height before width, as the full window")

        mini[3].reset()
        model.presented = false
        pump(0.8)
        let hide = OverlayMotion.standard.hide
        guard let atSeed = mini[3].frames.first(where: { $0.size == OverlayLayout.miniCapsuleSeed })
        else { return XCTFail("the piece never reached its seed") }
        // Owner's call: the pill collapses faster than the full window, ending in a point, not easing out at the seed.
        XCTAssertEqual(atSeed.time, OverlayMotion.standard.mini.hideDuration, accuracy: 0.06, "the pill's own quick hide")
        XCTAssertLessThan(OverlayMotion.standard.mini.hideDuration, hide.widthDuration)
        XCTAssertLessThanOrEqual(atSeed.time, hide.total + 0.03, "back at the seed before the panel is ordered out")
    }

    func testBubbleJellyIsTheFullWindowPillJelly() {
        let swap = OverlayMotion.standard.swap
        // `overlayJelly(trigger:motion:)` is the full window's pill jelly; the pill's bubbles call that same helper.
        let steps = JellyKeyframe.steps(swap.jelly, duration: swap.jellyDuration, delay: 0)
        XCTAssertEqual(steps.map(\.x), [1.2, 0.92, 1.04, 1])
        XCTAssertEqual(steps.reduce(0) { $0 + $1.duration }, swap.jellyDuration, accuracy: 0.001)

        let mini = OverlayMotion.standard.mini
        let capsule = JellyKeyframe.steps(mini.capsuleJelly, duration: mini.capsuleJellyDuration, delay: 0)
        XCTAssertFalse(capsule.isEmpty)
        XCTAssertTrue(capsule.allSatisfy { $0.duration > 0 }, "a zero-length keyframe gives NaN scales")
        XCTAssertLessThan(capsule.map(\.x).max() ?? 0, steps.map(\.x).max() ?? 0, "the capsule squashes less")
    }

    func testPiecesAppearInTheirOrderAndContentFollows() {
        let model = MPPProbeModel(presented: false)
        let recorders = (0..<5).map { _ in MPPShapeRecorder() }
        show(MPPPiecesProbe(model: model, recorders: recorders, motion: .standard))
        pump(0.3)
        recorders.forEach { $0.reset() }
        model.presented = true
        pump(1.5)

        let growth = recorders.enumerated().map { index, recorder in
            let seed = index == 3 ? OverlayLayout.miniCapsuleSeed : OverlayLayout.miniBubbleSeed
            return recorder.frames.first { $0.size.width > seed.width + 1 }?.time ?? .infinity
        }
        // Status first, then prompt and action, language, microphone (board 1.3 delays).
        XCTAssertLessThan(growth[3], growth[2])
        XCTAssertEqual(growth[2], growth[4], accuracy: 0.02, "prompt and action start together")
        XCTAssertLessThan(growth[2], growth[1])
        XCTAssertLessThan(growth[1], growth[0])
        for (index, recorder) in recorders.enumerated() {
            XCTAssertEqual(recorder.frames.last?.size, pieces[index].size, "piece \(index) rests at its slot")
        }
        let mini = OverlayMotion.standard.mini
        for index in 0..<5 {
            XCTAssertGreaterThan(mini.contentDelays[index], mini.pieceDelays[index], "content of \(index) follows its piece")
        }
    }

    /// The error outline belongs to the status piece: it grows, shrinks and fades with it.
    func testErrorOutlineFollowsTheStatusPiece() {
        let model = MPPProbeModel(presented: true)
        let host = NSHostingView(rootView: MPPPiecesProbe(
            model: model, recorders: (0..<5).map { _ in MPPShapeRecorder() }, motion: .standard, outline: .blue
        ))
        show(host)
        pump(1.5)
        XCTAssertEqual(Self.inkWidth(host), pieces[3].width, accuracy: 4, "the outline at rest")

        model.presented = false
        pump(OverlayMotion.standard.hide.total + 0.2)
        XCTAssertLessThan(Self.inkWidth(host), 2, "no outline is left after the hide")
    }

    // MARK: Tooltips

    func testEveryTooltipSitsAboveItsPieceInsideTheCanvas() {
        let l10n = LocalizationManager.shared
        let compactKeys = ShortcutFormatter.keycaps(GlobalShortcutStore.compact.current)
        // As `MiniPillView` asks for them.
        let tips: [MPPTip] = [
            MPPTip(piece: 0, title: l10n.string("overlay.control.microphone"), keycaps: ["1"], alignment: .leading),
            MPPTip(piece: 1, title: l10n.string("overlay.control.language"), keycaps: ["2"], alignment: .center),
            MPPTip(piece: 2, title: l10n.string("overlay.control.prompt"), keycaps: ["3"], alignment: .center),
            MPPTip(piece: 4, title: l10n.string("overlay.tip.done"), keycaps: compactKeys, alignment: .trailing),
            MPPTip(piece: 4, title: l10n.string("overlay.tip.cancelProcessing"), keycaps: [], alignment: .trailing),
            MPPTip(piece: 4, title: l10n.string("recording.error.retry"), keycaps: compactKeys, alignment: .trailing),
            MPPTip(piece: 4, title: l10n.string("recording.noMicAccess.openSettings"), keycaps: [], alignment: .trailing),
            MPPTip(piece: 4, title: l10n.string("overlay.notice.ok"), keycaps: [], alignment: .trailing)
        ]
        let canvas = CGRect(
            x: 0, y: 0, width: OverlayLayout.miniSize.width + 2 * margin, height: OverlayLayout.miniSize.height + 2 * margin
        )
        // Top-left coordinates: the pill sits at the bottom of the canvas, inset by the margin.
        let rects = pieces.map { $0.offsetBy(dx: margin, dy: canvas.height - margin - $0.height) }
        for tip in tips {
            let title = tip.title
            let size = NSHostingView(rootView: OverlayTooltipPlate(title: title, keycaps: tip.keycaps).fixedSize()).fittingSize
            let anchor = rects[tip.piece]
            let plate = OverlayTooltipRequest.plateFrame(size: size, anchor: anchor, alignment: tip.alignment)
            XCTAssertEqual(plate.maxY + 8, anchor.minY, accuracy: 0.5, "\(title): 8 pt above its piece")
            switch tip.alignment {
            case .leading: XCTAssertEqual(plate.minX, anchor.minX, accuracy: 0.5, title)
            case .trailing: XCTAssertEqual(plate.maxX, anchor.maxX, accuracy: 0.5, title)
            default: XCTAssertEqual(plate.midX, anchor.midX, accuracy: 0.5, title)
            }
            XCTAssertTrue(canvas.contains(plate), "\(title) \(plate) stays inside the canvas")
            XCTAssertFalse(rects.contains { $0.intersects(plate) }, "\(title) covers no piece")
            XCTAssertNotEqual(plate.origin, .zero, "\(title) is not at the canvas origin")
        }
    }

    func testTooltipWaitsForHoverDelayAndShowsAtOnceOnFocus() {
        // Both windows use `overlayTooltip`, whose hover delay is this token and whose focus path has none.
        for motion in [OverlayMotion.standard, .calm, .reduced] {
            XCTAssertEqual(motion.press.tooltipDelay, OverlayMotion.standard.press.tooltipDelay)
            XCTAssertEqual(motion.press.hoverFade, OverlayMotion.standard.press.hoverFade)
        }
        XCTAssertGreaterThan(OverlayMotion.standard.press.tooltipDelay, 0)
    }

    // MARK: Menus

    func testEachMenuOpensAboveItsBubbleOnThePillsScreen() throws {
        let (viewModel, panel) = try showPill()
        let menus = viewModel.overlayManager.menus
        let visible = try XCTUnwrap(panel.screen?.visibleFrame)

        for (index, kind) in [(0, OverlayMenuKind.microphone), (1, .language), (2, .prompt)] {
            click(panel, piece: index)
            pump(0.3)
            XCTAssertEqual(menus.openKind, kind)
            XCTAssertEqual(panel.childWindows?.count, 1, "one menu at a time")
            try assertMenu(of: panel, abovePiece: index, in: visible, kind)
        }

        // Near the right and the left edge of the screen the menu stays fully visible.
        menus.close(animated: false)
        panel.setFrameOrigin(CGPoint(x: visible.maxX - margin - pieces[2].minX - 100, y: panel.frame.minY))
        click(panel, piece: 2)
        pump(0.3)
        try assertMenu(of: panel, abovePiece: 2, in: visible, "prompt at the right edge")
        menus.close(animated: false)
        panel.setFrameOrigin(CGPoint(x: visible.minX - margin - 20, y: panel.frame.minY))
        click(panel, piece: 0)
        pump(0.3)
        try assertMenu(of: panel, abovePiece: 0, in: visible, "microphone at the left edge")

        viewModel.dismissOverlay()
        XCTAssertNil(menus.openKind, "hiding the pill closes the menu")
    }

    // MARK: Reduce Motion

    func testReducedMotionMatchesTheFullWindow() {
        XCTAssertEqual(OverlayMotion.resolve(reduceMotion: true, appSetting: false), .reduced)
        XCTAssertEqual(OverlayMotion.resolve(reduceMotion: false, appSetting: true), .calm)
        for motion in [OverlayMotion.reduced, .calm] {
            XCTAssertTrue(JellyKeyframe.steps(motion.swap.jelly, duration: 1, delay: 0).isEmpty)
            XCTAssertTrue(JellyKeyframe.steps(motion.mini.capsuleJelly, duration: 1, delay: 0).isEmpty)
            XCTAssertEqual(motion.mini.seedBlur, 0)
            XCTAssertEqual(motion.mini.contentBlur, 0)
            XCTAssertEqual(motion.mini.contentStartScale, 1)
            XCTAssertEqual(motion.hideDuration, motion.crossFade, "the same cross-fade as the full window")

            let model = MPPProbeModel(presented: false)
            let mini = (0..<5).map { _ in MPPShapeRecorder() }
            let shell = MPPShapeRecorder()
            show(HStack(spacing: 0) {
                MPPPiecesProbe(model: model, recorders: mini, motion: motion)
                MPPShellProbe(model: model, recorder: shell, motion: motion)
            }, size: CGSize(width: 1200, height: 300))
            pump(0.3)
            model.presented = true
            pump(0.5)
            model.presented = false
            pump(0.4)
            for (index, recorder) in mini.enumerated() {
                XCTAssertEqual(Set(recorder.frames.map(\.size.width)), [pieces[index].width], "piece \(index) keeps its size")
            }
            XCTAssertEqual(Set(shell.frames.map(\.size)).count, 1, "the full window keeps its size too")
            window?.orderOut(nil)
        }
    }

    // MARK: Fast input

    func testFastInputLeavesNoStuckPiece() throws {
        // The appear interrupted by a hide and the hide by an appear: every piece ends at its rest frame.
        let model = MPPProbeModel(presented: false)
        let recorders = (0..<5).map { _ in MPPShapeRecorder() }
        show(MPPPiecesProbe(model: model, recorders: recorders, motion: .standard))
        pump(0.3)
        for presented in [true, false, true, false, true] {
            model.presented = presented
            pump(0.05)
        }
        pump(1.5)
        for (index, recorder) in recorders.enumerated() {
            XCTAssertEqual(recorder.frames.last?.size, pieces[index].size, "piece \(index) rests")
            XCTAssertFalse(recorder.frames.contains { $0.size.width.isNaN || $0.size.height.isNaN }, "no NaN frame")
        }
        window?.orderOut(nil)

        // A menu opened during the appear opens at the bubble's rest place, not where the bubble flies by.
        let (viewModel, panel) = try showPill(settle: 0.25)
        click(panel, piece: 1)
        pump(0.3)
        let visible = try XCTUnwrap(panel.screen?.visibleFrame)
        XCTAssertEqual(viewModel.overlayManager.menus.openKind, .language)
        try assertMenu(of: panel, abovePiece: 1, in: visible, "menu during the appear")

        // A status change and the other mode's shortcut during the hide: the pill closes, no second window.
        viewModel.dismissOverlay()
        viewModel.state = .transcribing
        viewModel.toggleOverlay()
        pump(OverlayMotion.standard.hideDuration + 0.3)
        XCTAssertTrue(viewModel.overlayManager.isHidden)
        XCTAssertEqual(viewModel.mode, .compact, "the full window's shortcut is ignored during the hide")
        XCTAssertFalse(NSApp.windows.contains { $0 is OverlayPanel && $0.isVisible })

        // The compact shortcut twice within the appear, then Esc during the next appear.
        viewModel.toggleCompact()
        pump(0.05)
        viewModel.toggleCompact()
        pump(1.0)
        XCTAssertLessThanOrEqual(NSApp.windows.filter { $0 is OverlayPanel && $0.isVisible }.count, 1)
        if viewModel.overlayManager.isHidden { viewModel.toggleCompact() }
        pump(0.1)
        viewModel.dismissOverlay()
        pump(OverlayMotion.standard.hideDuration + 0.3)
        XCTAssertTrue(viewModel.overlayManager.isHidden)
        XCTAssertFalse(NSApp.windows.contains { $0 is OverlayPanel && $0.isVisible })
    }

    // MARK: Helpers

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

    /// The real pill in a real panel, recording, so its bubbles are enabled.
    private func showPill(settle: TimeInterval = 1.2) throws -> (RecordingViewModel, OverlayPanel) {
        let viewModel = makeViewModel()
        self.viewModel = viewModel
        viewModel.toggleCompact()
        viewModel.state = .recording(duration: 3, remaining: 57)
        let deadline = Date().addingTimeInterval(3)
        while !viewModel.overlayManager.isVisible, Date() < deadline { pump(0.01) }
        let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? OverlayPanel }.first { $0.isVisible })
        viewModel.state = .recording(duration: 3, remaining: 57)
        pump(settle)
        return (viewModel, panel)
    }

    /// The rest frame of `piece` on screen.
    private func screenRect(of panel: NSWindow, piece: Int) -> CGRect {
        pieces[piece].offsetBy(dx: panel.frame.minX + margin, dy: panel.frame.minY + margin)
    }

    private func click(_ panel: NSWindow, piece: Int) {
        let rect = pieces[piece]
        let point = CGPoint(x: margin + rect.midX, y: margin + rect.midY)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            guard let event = NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: panel.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            ) else { return XCTFail("no event") }
            panel.sendEvent(event)
        }
    }

    private func assertMenu(
        of panel: NSWindow, abovePiece piece: Int, in visible: CGRect, _ context: Any,
        file: StaticString = #filePath, line: UInt = #line
    ) throws {
        let menuPanel = try XCTUnwrap(panel.childWindows?.first as? OverlayMenuPanel, "\(context)", file: file, line: line)
        let menu = menuPanel.frame.insetBy(dx: OverlayMenuLayout.shadowMargin, dy: OverlayMenuLayout.shadowMargin)
        let bubble = screenRect(of: panel, piece: piece)
        XCTAssertEqual(menu.minY, bubble.maxY + OverlayMenuLayout.gap, accuracy: 0.5, "\(context): above", file: file, line: line)
        let anchoredX = max(visible.minX, min(bubble.minX, visible.maxX - menu.width))
        XCTAssertEqual(menu.minX, anchoredX, accuracy: 0.5, "\(context): on its bubble", file: file, line: line)
        XCTAssertTrue(visible.insetBy(dx: -0.5, dy: -0.5).contains(menu), "\(context): \(menu) on screen", file: file, line: line)
        XCTAssertEqual(menuPanel.screen, panel.screen, "\(context): the pill's screen", file: file, line: line)
    }

    private func show(_ view: some View, size: CGSize = CGSize(width: 640, height: 240)) {
        show(NSHostingView(rootView: view), size: size)
    }

    private func show(_ contentView: NSView, size: CGSize = CGSize(width: 640, height: 240)) {
        window?.orderOut(nil)
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false
        )
        window.contentView = contentView
        window.alphaValue = 0.02
        window.ignoresMouseEvents = true
        window.orderFrontRegardless()
        self.window = window
    }

    /// The width of the drawn ink (pure blue) across the middle of the view, in points.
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

    private func pump(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }
}

// MARK: - Probes

private struct MPPTip {
    let piece: Int
    let title: String
    let keycaps: [String]
    let alignment: HorizontalAlignment
}

@Observable
private final class MPPProbeModel {
    var presented: Bool

    init(presented: Bool) {
        self.presented = presented
    }
}

/// The pill's five pieces with content that fills each piece and records its rect.
private struct MPPPiecesProbe: View {
    let model: MPPProbeModel
    let recorders: [MPPShapeRecorder]
    let motion: OverlayMotion
    var outline: Color?

    var body: some View {
        let frames = OverlayLayout.miniPieceFrames()
        HStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { index in
                if index > 0 {
                    Color.clear.frame(width: frames[index].minX - frames[index - 1].maxX)
                }
                MPPRecordingShape(recorder: recorders[index])
                    .fill(.red)
                    .modifier(MiniPillPiece(
                        index: index, presented: model.presented, fill: .opaque, outline: index == 3 ? outline : nil
                    ))
            }
        }
        .frame(width: OverlayLayout.miniSize.width, height: OverlayLayout.miniSize.height)
        .environment(\.overlayMotion, motion)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// The full window's shell at the compact size.
private struct MPPShellProbe: View {
    let model: MPPProbeModel
    let recorder: MPPShapeRecorder
    let motion: OverlayMotion

    var body: some View {
        OverlayShellContainer(
            size: OverlayLayout.compactSize, presented: model.presented, phase: .preProcessing, motion: motion, fill: .opaque
        ) {
            MPPRecordingShape(recorder: recorder).fill(.red)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private final class MPPShapeRecorder: @unchecked Sendable {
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

private struct MPPRecordingShape: Shape {
    let recorder: MPPShapeRecorder

    func path(in rect: CGRect) -> Path {
        recorder.record(rect)
        return Path(rect)
    }
}
