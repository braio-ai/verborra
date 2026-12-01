import XCTest
@testable import Verborra

// MARK: - OverlayPresenceTests (issue #5)

/// The window is ordered out only after the hide motion; a reopen during the hide keeps the content and makes
/// the old hide's completion stale.
final class OverlayPresenceTests: XCTestCase {
    func testShowHideFinishOrdersOut() throws {
        var presence = OverlayPresence()
        XCTAssertEqual(presence.phase, .hidden)
        XCTAssertTrue(presence.show(), "first show creates the content")
        XCTAssertEqual(presence.phase, .shown)

        let token = try XCTUnwrap(presence.beginHide())
        XCTAssertEqual(presence.phase, .hiding)
        XCTAssertTrue(presence.finishHide(token))
        XCTAssertEqual(presence.phase, .hidden)
        XCTAssertTrue(presence.show(), "a show after the window was ordered out creates the content again")
    }

    func testReopenDuringHideMakesTheOldCompletionStale() throws {
        var presence = OverlayPresence()
        _ = presence.show()
        let token = try XCTUnwrap(presence.beginHide())

        XCTAssertFalse(presence.show(), "the content still on screen is reused, not recreated")
        XCTAssertEqual(presence.phase, .shown)
        XCTAssertFalse(presence.finishHide(token), "the old hide must not order out the reopened window")
        XCTAssertEqual(presence.phase, .shown)

        let second = try XCTUnwrap(presence.beginHide())
        XCTAssertNotEqual(second, token)
        XCTAssertTrue(presence.finishHide(second))
        XCTAssertEqual(presence.phase, .hidden)
    }

    func testBeginHideWhenHiddenOrHiding() throws {
        var presence = OverlayPresence()
        XCTAssertNil(presence.beginHide())
        _ = presence.show()
        _ = try XCTUnwrap(presence.beginHide())
        XCTAssertNil(presence.beginHide(), "a second close during the hide starts nothing new")
    }

    func testShowWhileShownReusesTheContent() {
        var presence = OverlayPresence()
        _ = presence.show()
        XCTAssertFalse(presence.show())
        XCTAssertEqual(presence.phase, .shown)
    }
}
