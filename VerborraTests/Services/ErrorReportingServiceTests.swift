import Sentry
import XCTest
@testable import Verborra

// MARK: - ErrorReportingServiceTests (issue #30)

@MainActor
final class ErrorReportingServiceTests: XCTestCase {

    // MARK: Info.plist (A10)

    func testInfoPlistDeclaresSentryDSN() {
        XCTAssertTrue(Bundle.main.infoDictionary?["SentryDSN"] is String)
    }

    // MARK: SDK types in a hosted test (task 1.3, R6)

    func testHostedTestCanBuildSentryEvent() {
        let event = Event(level: .error)
        event.serverName = "host"
        XCTAssertEqual(event.serverName, "host")
    }
}
