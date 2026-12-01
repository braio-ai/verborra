import AppKit
import XCTest
@testable import Verborra

// MARK: - AppIconTests (issue #2)

final class AppIconTests: XCTestCase {
    /// Finder, Get Info, Login Items and the permission prompts read the icon through this key.
    func testBundle_declaresVerborraAppIcon() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "CFBundleIconName") as? String, "VerborraAppIcon")
    }
}
