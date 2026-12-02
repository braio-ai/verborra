import CoreGraphics

// MARK: - OverlayLayout (issue #5)

/// Sizes of the floating window's glass shell and of the transparent panel canvas around it.
/// The panel frame changes only at show and at compact → chat, never animated; the shell moves inside it.
enum OverlayLayout {
    static let compactSize = CGSize(width: 440, height: 114)
    static let chatSize = CGSize(width: 520, height: 492)
    static let cornerRadius: CGFloat = 22
    /// The shell appears from, and hides into, this small circle at the centre of the compact frame.
    static let seedSize = CGSize(width: 24, height: 24)
    static let seedCornerRadius: CGFloat = 12
    /// Transparent room around the shell for its shadow and the spring overshoot.
    static let canvasMargin: CGFloat = 48
    /// The shell's bottom edge sits this share of the visible height above the bottom of the screen.
    static let bottomOffsetRatio: CGFloat = 0.02
    /// The compact mode's pill (issue #4); the same size in every state.
    static let miniSize = CGSize(width: 420, height: 48)
    /// Microphone, language, prompt and action bubbles are circles of this size.
    static let miniBubble: CGFloat = 48
    static let miniBubbleGap: CGFloat = 6
    /// The gap on each side of the status capsule.
    static let miniStatusGap: CGFloat = 8
    static let miniStatusWidth: CGFloat = 200
    /// The pieces grow from, and hide into, these blobs at the centre of the pill.
    static let miniCapsuleSeed = CGSize(width: 110, height: 28)
    static let miniBubbleSeed = CGSize(width: 18, height: 18)

    /// Rest frames of the five pieces in pill coordinates: microphone, language, prompt, status, action.
    static func miniPieceFrames() -> [CGRect] {
        let widths = [miniBubble, miniBubble, miniBubble, miniStatusWidth, miniBubble]
        let gaps = [0, miniBubbleGap, miniBubbleGap, miniStatusGap, miniStatusGap]
        var x: CGFloat = 0
        return zip(widths, gaps).map { width, gap in
            x += gap
            defer { x += width }
            return CGRect(x: x, y: 0, width: width, height: miniSize.height)
        }
    }

    static func shellSize(for phase: WindowPhase, visibleFrame: CGRect) -> CGSize {
        switch phase {
        case .preProcessing:
            return compactSize
        case .postProcessing:
            // Shorter only when the canvas would not fit under the top of the screen.
            let room = visibleFrame.height * (1 - bottomOffsetRatio) - canvasMargin
            return CGSize(width: chatSize.width, height: max(compactSize.height, min(chatSize.height, room)))
        }
    }

    static func initialPanelFrame(visibleFrame: CGRect) -> CGRect {
        let size = canvasSize(for: shellSize(for: .preProcessing, visibleFrame: visibleFrame))
        let shellBottom = visibleFrame.minY + visibleFrame.height * bottomOffsetRatio
        return CGRect(
            x: visibleFrame.midX - size.width / 2,
            y: shellBottom - canvasMargin,
            width: size.width,
            height: size.height
        )
    }

    /// The pill's canvas: centred, with the pill's bottom edge where the full window's shell has its own.
    static func miniPanelFrame(visibleFrame: CGRect) -> CGRect {
        let size = canvasSize(for: miniSize)
        let shellBottom = visibleFrame.minY + visibleFrame.height * bottomOffsetRatio
        return CGRect(x: visibleFrame.midX - size.width / 2, y: shellBottom - canvasMargin, width: size.width, height: size.height)
    }

    /// The canvas for `phase`, keeping the bottom edge and the horizontal centre of `current`.
    static func panelFrame(for phase: WindowPhase, from current: CGRect, visibleFrame: CGRect) -> CGRect {
        let size = canvasSize(for: shellSize(for: phase, visibleFrame: visibleFrame))
        return CGRect(x: current.midX - size.width / 2, y: current.minY, width: size.width, height: size.height)
    }

    private static func canvasSize(for shell: CGSize) -> CGSize {
        CGSize(width: shell.width + 2 * canvasMargin, height: shell.height + 2 * canvasMargin)
    }
}
