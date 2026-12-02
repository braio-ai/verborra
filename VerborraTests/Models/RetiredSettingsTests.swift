import XCTest
@testable import Verborra

// MARK: - RetiredSettingsTests (issue #28, A1)

/// The window always records when it opens; the old "record on open" setting is deleted at launch.
final class RetiredSettingsTests: XCTestCase {
    func testStoredAutoRecordIsRemoved() throws {
        let suite = "RetiredSettingsTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: "autoRecord")

        AppSettings.removeRetiredAutoRecord(defaults: defaults)

        XCTAssertNil(defaults.object(forKey: "autoRecord"))
    }
}
