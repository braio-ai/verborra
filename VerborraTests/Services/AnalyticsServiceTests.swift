import PostHog
import XCTest
@testable import Verborra

// MARK: - AnalyticsServiceTests (issue #31)

@MainActor
final class AnalyticsServiceTests: XCTestCase {
    // MARK: Info.plist (A12)

    func testInfoPlistDeclaresPostHogKeys() {
        XCTAssertTrue(Bundle.main.infoDictionary?["PostHogProjectKey"] is String)
        XCTAssertTrue(Bundle.main.infoDictionary?["PostHogHost"] is String)
    }

    // MARK: SDK types in a hosted test (task 1.1)

    func testHostedTestCanBuildPostHogConfig() {
        let config = PostHogConfig(projectToken: "phc_test", host: "https://eu.i.posthog.com")
        XCTAssertEqual(config.host.absoluteString, "https://eu.i.posthog.com")
    }
}
