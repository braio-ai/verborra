import XCTest
@testable import Verborra

// MARK: - UpdateServiceTests (issue #3)

@MainActor
final class UpdateServiceTests: XCTestCase {

    // MARK: Info.plist (A1)

    func testInfoPlist_hasUpdateKeys() throws {
        let info = try XCTUnwrap(Bundle.main.infoDictionary)
        XCTAssertEqual(
            info["SUFeedURL"] as? String,
            "https://github.com/dbknv/verborra/releases/latest/download/appcast.xml"
        )
        XCTAssertEqual((info["SUScheduledCheckInterval"] as? NSNumber)?.intValue, 86400)
        XCTAssertEqual(info["SUEnableAutomaticChecks"] as? Bool, true)
        XCTAssertEqual(info["SUAutomaticallyUpdate"] as? Bool, true)
        XCTAssertEqual(info["SUVerifyUpdateBeforeExtraction"] as? Bool, true)
        XCTAssertTrue(info["SUPublicEDKey"] is String, "SUPublicEDKey must be a String")
    }
}
