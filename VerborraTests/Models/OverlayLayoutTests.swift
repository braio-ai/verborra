import XCTest
@testable import Verborra

// MARK: - OverlayLayoutTests (issue #5)

/// The panel is a transparent canvas around the glass shell; its frame changes only at show and at
/// compact → chat, keeping the bottom edge and the horizontal centre.
final class OverlayLayoutTests: XCTestCase {
    private let screen = CGRect(x: 0, y: 40, width: 1440, height: 860)

    func testSizes() {
        XCTAssertEqual(OverlayLayout.compactSize, CGSize(width: 440, height: 114))
        XCTAssertEqual(OverlayLayout.chatSize, CGSize(width: 520, height: 492))
        XCTAssertEqual(OverlayLayout.cornerRadius, 22)
        XCTAssertEqual(OverlayLayout.seedSize, CGSize(width: 24, height: 24))
        XCTAssertEqual(OverlayLayout.seedCornerRadius, 12)
        XCTAssertEqual(OverlayLayout.shellSize(for: .preProcessing, visibleFrame: screen), OverlayLayout.compactSize)
        XCTAssertEqual(OverlayLayout.shellSize(for: .postProcessing, visibleFrame: screen), OverlayLayout.chatSize)
    }

    func testInitialFrameIsCentredAndTwoPercentAboveTheBottom() {
        let frame = OverlayLayout.initialPanelFrame(visibleFrame: screen)
        let margin = OverlayLayout.canvasMargin
        XCTAssertEqual(frame.size.width, 440 + 2 * margin)
        XCTAssertEqual(frame.size.height, 114 + 2 * margin)
        XCTAssertEqual(frame.midX, screen.midX, accuracy: 0.001)
        // The shell's bottom edge sits 2 % of the visible height above the bottom of the visible frame.
        XCTAssertEqual(frame.minY + margin, screen.minY + screen.height * 0.02, accuracy: 0.001)
    }

    func testChatFrameKeepsBottomEdgeAndCentre() {
        let compact = OverlayLayout.initialPanelFrame(visibleFrame: screen)
        let chat = OverlayLayout.panelFrame(for: .postProcessing, from: compact, visibleFrame: screen)
        XCTAssertEqual(chat.minY, compact.minY, accuracy: 0.001)
        XCTAssertEqual(chat.midX, compact.midX, accuracy: 0.001)
        XCTAssertEqual(chat.size.width, 520 + 2 * OverlayLayout.canvasMargin)
        XCTAssertEqual(chat.size.height, 492 + 2 * OverlayLayout.canvasMargin)

        let back = OverlayLayout.panelFrame(for: .preProcessing, from: chat, visibleFrame: screen)
        XCTAssertEqual(back, compact)
    }

    func testChatShrinksOnAShortScreen() {
        let short = CGRect(x: 0, y: 0, width: 1000, height: 500)
        let size = OverlayLayout.shellSize(for: .postProcessing, visibleFrame: short)
        XCTAssertEqual(size.width, 520)
        XCTAssertLessThan(size.height, 492)
        XCTAssertGreaterThanOrEqual(size.height, OverlayLayout.compactSize.height)

        // The whole canvas still fits under the top of the visible frame.
        let chat = OverlayLayout.panelFrame(
            for: .postProcessing,
            from: OverlayLayout.initialPanelFrame(visibleFrame: short),
            visibleFrame: short
        )
        XCTAssertLessThanOrEqual(chat.maxY, short.maxY + 0.001)
    }
}
