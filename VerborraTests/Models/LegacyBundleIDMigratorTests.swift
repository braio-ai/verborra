import XCTest
@testable import Verborra

// MARK: - LegacyBundleIDMigratorTests (#16)

/// Every test uses UUID suites and mocks: the tests run inside the real app,
/// so the standard defaults domain and the real Keychain belong to the owner.
final class LegacyBundleIDMigratorTests: XCTestCase {
    private var legacyName: String!
    private var newName: String!
    private var legacy: UserDefaults!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        legacyName = "LegacyBundleIDMigratorTests.legacy.\(UUID().uuidString)"
        newName = "LegacyBundleIDMigratorTests.new.\(UUID().uuidString)"
        legacy = UserDefaults(suiteName: legacyName)
        defaults = UserDefaults(suiteName: newName)
    }

    override func tearDown() {
        legacy.removePersistentDomain(forName: legacyName)
        defaults.removePersistentDomain(forName: newName)
        legacy = nil
        defaults = nil
        super.tearDown()
    }

    @discardableResult
    private func migrate() -> LegacyBundleIDMigrator.DefaultsOutcome {
        LegacyBundleIDMigrator.migrateDefaults(from: legacyName, into: defaults)
    }

    private func persistent(_ name: String) -> NSDictionary {
        (defaults.persistentDomain(forName: name) ?? [:]) as NSDictionary
    }

    // MARK: - Settings

    func testCopiesEveryLegacyKeyAndSetsFlag() {
        legacy.set("{\"carbonKeyCode\":49}", forKey: "globalShortcut.v1")
        legacy.set("gpt-5.4", forKey: "selectedLLMModelRawValue")
        legacy.set(true, forKey: "onboardingCompleted")
        legacy.set(2, forKey: "promptsDataVersion")
        legacy.set(true, forKey: "launchAtLogin")

        XCTAssertEqual(migrate(), .copied(5))

        var expected = legacy.persistentDomain(forName: legacyName) ?? [:]
        expected[LegacyBundleIDMigrator.defaultsFlagKey] = true
        XCTAssertEqual(persistent(newName), expected as NSDictionary)
    }

    func testDoesNotCopyAccessibilityPromptFlagOrMigratorFlags() {
        legacy.set(true, forKey: "hasPromptedAccessibility")
        legacy.set(true, forKey: LegacyBundleIDMigrator.apiKeyFlagKey)
        legacy.set(false, forKey: LegacyBundleIDMigrator.defaultsFlagKey)
        legacy.set("info", forKey: "logLevel")

        XCTAssertEqual(migrate(), .copied(1))

        XCTAssertNil(defaults.object(forKey: "hasPromptedAccessibility"))
        XCTAssertNil(defaults.object(forKey: LegacyBundleIDMigrator.apiKeyFlagKey))
        XCTAssertEqual(defaults.object(forKey: LegacyBundleIDMigrator.defaultsFlagKey) as? Bool, true)
        XCTAssertEqual(defaults.string(forKey: "logLevel"), "info")
    }

    func testKeepsValuesAlreadyInNewDomain() {
        legacy.set("gpt-5.4", forKey: "selectedLLMModelRawValue")
        legacy.set("ru", forKey: "uiLanguage")
        defaults.set("gpt-6-luna", forKey: "selectedLLMModelRawValue")

        XCTAssertEqual(migrate(), .copied(1))

        XCTAssertEqual(defaults.string(forKey: "selectedLLMModelRawValue"), "gpt-6-luna")
        XCTAssertEqual(defaults.string(forKey: "uiLanguage"), "ru")
    }

    func testSecondRunCopiesNothing() {
        legacy.set("gpt-5.4", forKey: "selectedLLMModelRawValue")
        let legacyBefore = persistent(legacyName)

        XCTAssertEqual(migrate(), .copied(1))
        legacy.set("gpt-5.2", forKey: "selectedLLMModelRawValue")
        legacy.set(true, forKey: "launchAtLogin")
        let legacyChanged = persistent(legacyName)

        XCTAssertEqual(migrate(), .alreadyMigrated)

        XCTAssertEqual(defaults.string(forKey: "selectedLLMModelRawValue"), "gpt-5.4")
        XCTAssertNil(defaults.object(forKey: "launchAtLogin"))
        XCTAssertEqual(persistent(legacyName), legacyChanged)
        XCTAssertNotEqual(legacyBefore, legacyChanged)
    }

    func testMigrationNeverWritesLegacyDomain() {
        legacy.set("gpt-5.4", forKey: "selectedLLMModelRawValue")
        let legacyBefore = persistent(legacyName)

        migrate()
        migrate()

        XCTAssertEqual(persistent(legacyName), legacyBefore)
    }

    func testNoLegacyDomainSetsFlag() {
        XCTAssertEqual(migrate(), .noLegacySettings)
        XCTAssertEqual(defaults.object(forKey: LegacyBundleIDMigrator.defaultsFlagKey) as? Bool, true)
        XCTAssertEqual(migrate(), .alreadyMigrated)
    }
}
