import AppKit
import SwiftUI
import XCTest
@testable import Verborra

// MARK: - OverlayMenuPanelTests (issue #5, R19)

/// A real overlay panel in the test host: opening a menu adds a key child panel 8 pt above the pill, the arrows and
/// Return choose through it, Esc closes only the menu and gives the keys back to the overlay.
@MainActor
final class OverlayMenuPanelTests: XCTestCase {
    private var manager: OverlayManager?
    private let pill = CGRect(x: 100, y: 150, width: 40, height: 28)

    override func tearDown() {
        MainActor.assumeIsolated {
            manager?.dismiss()
            pump(OverlayMotion.standard.hideDuration + 0.2)
            manager = nil
        }
        super.tearDown()
    }

    func testMenuOpensAboveThePillAndEscClosesOnlyTheMenu() throws {
        let (manager, panel) = try showOverlay()
        var overlayKeys = 0
        manager.installKeyMonitor { _ in
            overlayKeys += 1
            return true
        }
        var chosen: [String] = []
        manager.menus.toggle(model(), anchor: pill) { chosen.append($0) }
        pump(0.3)

        let menu = try XCTUnwrap(panel.childWindows?.first as? OverlayMenuPanel)
        XCTAssertEqual(manager.menus.openKind, .language)
        XCTAssertTrue(menu.isKeyWindow)
        let content = try XCTUnwrap(panel.contentView)
        // The anchor is in SwiftUI's global space: top-left origin in the hosting view.
        let local = content.isFlipped
            ? pill : CGRect(x: pill.minX, y: content.bounds.height - pill.maxY, width: pill.width, height: pill.height)
        let pillOnScreen = panel.convertToScreen(content.convert(local, to: nil))
        let margin = OverlayMenuLayout.shadowMargin
        let menuRect = menu.frame.insetBy(dx: margin, dy: margin)
        XCTAssertEqual(menuRect.width, OverlayMenuLayout.width, accuracy: 0.5)
        XCTAssertEqual(menuRect.minX, pillOnScreen.minX, accuracy: 0.5)
        if let visible = panel.screen?.visibleFrame, pillOnScreen.maxY + 8 + menuRect.height <= visible.maxY {
            XCTAssertEqual(menuRect.minY, pillOnScreen.maxY + 8, accuracy: 0.5)
        }
        XCTAssertGreaterThan(menuRect.height, 34 * 3, "a header and three rows")

        send(125, to: menu)   // Down: the first item
        send(125, to: menu)   // Down: the second
        send(18, to: menu)    // "1" while the menu is open: not an overlay key
        XCTAssertEqual(overlayKeys, 0)
        send(36, to: menu)    // Return
        XCTAssertEqual(chosen, ["ru"])
        XCTAssertNil(manager.menus.openKind)

        manager.menus.toggle(model(), anchor: pill) { chosen.append($0) }
        pump(0.3)
        let second = try XCTUnwrap(panel.childWindows?.first as? OverlayMenuPanel)
        send(53, to: second)  // Esc
        XCTAssertNil(manager.menus.openKind)
        XCTAssertEqual(overlayKeys, 0, "Esc closes the menu, not the overlay")
        pump(0.3)
        XCTAssertTrue(panel.childWindows?.isEmpty ?? true)
        XCTAssertTrue(panel.isKeyWindow, "the overlay takes the keys again")
        XCTAssertEqual(chosen, ["ru"])
    }

    func testTogglingAndPhaseChangeClose() throws {
        let (manager, _) = try showOverlay()
        manager.menus.toggle(model(), anchor: pill) { _ in }
        XCTAssertEqual(manager.menus.openKind, .language)
        manager.menus.toggle(model(), anchor: pill) { _ in }
        XCTAssertNil(manager.menus.openKind, "a second click on the pill closes its menu")

        manager.menus.toggle(model(), anchor: pill) { _ in }
        manager.menus.toggle(OverlayMenuModel(kind: .prompt, title: "Using prompt", rows: []), anchor: pill) { _ in }
        XCTAssertEqual(manager.menus.openKind, .prompt, "opening one menu closes the other")

        manager.setPhase(.postProcessing)
        XCTAssertNil(manager.menus.openKind)

        manager.menus.toggle(model(), anchor: pill) { _ in }
        manager.dismiss()
        XCTAssertNil(manager.menus.openKind, "the hide closes the menu")
    }

    // MARK: Helpers

    private func model() -> OverlayMenuModel {
        .language(title: "Output language", selected: .en) { $0.rawValue }
    }

    private func showOverlay() throws -> (OverlayManager, OverlayPanel) {
        let manager = OverlayManager()
        self.manager = manager
        let before = Set(NSApp.windows.map(ObjectIdentifier.init))
        manager.show(with: Color.blue.frame(maxWidth: .infinity, maxHeight: .infinity))
        let panel = try XCTUnwrap(
            NSApp.windows.first { $0 is OverlayPanel && !before.contains(ObjectIdentifier($0)) } as? OverlayPanel
        )
        if let screen = panel.screen ?? NSScreen.main {
            panel.setFrameOrigin(CGPoint(x: screen.visibleFrame.midX - panel.frame.width / 2, y: screen.visibleFrame.midY))
        }
        pump(0.3)
        return (manager, panel)
    }

    private func send(_ keyCode: UInt16, to window: NSWindow) {
        guard let event = NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber,
            context: nil, characters: "", charactersIgnoringModifiers: "", isARepeat: false, keyCode: keyCode
        ) else { return XCTFail("no event") }
        NSApp.sendEvent(event)
    }

    private func pump(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }
}
