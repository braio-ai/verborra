import XCTest
@testable import Verborra

// MARK: - OverlayReduceMotionSettingTests (issue #5)

/// Settings › General › Reduce motion: off by default, stored in UserDefaults.
final class OverlayReduceMotionSettingTests: XCTestCase {
    private let key = "overlayReduceMotion"
    private var original: Any?

    override func setUp() {
        super.setUp()
        original = UserDefaults.standard.object(forKey: key)
        UserDefaults.standard.removeObject(forKey: key)
    }

    override func tearDown() {
        if let original {
            UserDefaults.standard.set(original, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
        super.tearDown()
    }

    func testOffByDefault() {
        XCTAssertFalse(AppSettings(keychainService: MockKeychainService()).overlayReduceMotion)
    }

    func testValueIsStored() {
        let settings = AppSettings(keychainService: MockKeychainService())
        settings.overlayReduceMotion = true
        XCTAssertEqual(UserDefaults.standard.object(forKey: key) as? Bool, true)
        XCTAssertTrue(AppSettings(keychainService: MockKeychainService()).overlayReduceMotion)
    }
}
