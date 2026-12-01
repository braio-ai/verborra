import XCTest
@testable import Verborra

// MARK: - OverlayGlassSettingTests (issue #5)

/// Settings › General › Glass transparency: a tint opacity 0…1 over the system glass.
final class OverlayGlassSettingTests: XCTestCase {
    private let key = "overlayGlassOpacity"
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

    private func makeSettings() -> AppSettings {
        AppSettings(keychainService: MockKeychainService())
    }

    func testDefault() {
        XCTAssertEqual(AppSettings.defaultOverlayGlassOpacity, 0.08)
        XCTAssertEqual(makeSettings().overlayGlassOpacity, 0.08)
    }

    func testValuesAreClampedAndStored() {
        let settings = makeSettings()
        settings.overlayGlassOpacity = -0.5
        XCTAssertEqual(settings.overlayGlassOpacity, 0)
        settings.overlayGlassOpacity = 1.7
        XCTAssertEqual(settings.overlayGlassOpacity, 1)
        settings.overlayGlassOpacity = 0.65
        XCTAssertEqual(UserDefaults.standard.double(forKey: key), 0.65, accuracy: 1e-9)
        XCTAssertEqual(makeSettings().overlayGlassOpacity, 0.65, accuracy: 1e-9)
    }

    func testReduceTransparencyMakesTheShellOpaque() {
        XCTAssertEqual(OverlayShellFill.resolve(opacity: 0.4, reduceTransparency: false), .glass(tintOpacity: 0.4))
        XCTAssertEqual(OverlayShellFill.resolve(opacity: 0, reduceTransparency: false), .glass(tintOpacity: 0))
        XCTAssertEqual(OverlayShellFill.resolve(opacity: 0, reduceTransparency: true), .opaque)
        XCTAssertEqual(OverlayShellFill.resolve(opacity: 1, reduceTransparency: true), .opaque)
    }
}
