import XCTest
@testable import Verborra

final class LocalizationManagerTests: XCTestCase {

    // MARK: - T029: detectSystemLanguage tests

    func testDetectSystemLanguage_supportedLanguage_returnsMatching() {
        let detected = LocalizationManager.detectSystemLanguage()
        XCTAssertTrue(LocalizationManager.isUILanguage(detected),
                      "Detected language should be a supported UI language")
    }

    func testIsUILanguage_enAndRu_returnsTrue() {
        XCTAssertTrue(LocalizationManager.isUILanguage(.en))
        XCTAssertTrue(LocalizationManager.isUILanguage(.ru))
    }

    func testIsUILanguage_otherLanguages_returnsFalse() {
        XCTAssertFalse(LocalizationManager.isUILanguage(.es))
        XCTAssertFalse(LocalizationManager.isUILanguage(.fr))
        XCTAssertFalse(LocalizationManager.isUILanguage(.de))
        XCTAssertFalse(LocalizationManager.isUILanguage(.zh))
        XCTAssertFalse(LocalizationManager.isUILanguage(.ja))
    }

    // MARK: - T031: Language persistence tests

    func testLanguageChange_updatesUserDefaults() {
        let manager = LocalizationManager.shared
        let originalLanguage = manager.currentLanguage

        manager.currentLanguage = .ru
        XCTAssertEqual(UserDefaults.standard.string(forKey: "uiLanguage"), "ru")

        manager.currentLanguage = .en
        XCTAssertEqual(UserDefaults.standard.string(forKey: "uiLanguage"), "en")

        manager.currentLanguage = originalLanguage
    }

    func testStringMethod_returnsKeyAsFallback() {
        let manager = LocalizationManager(language: .en)
        let result = manager.string("nonexistent.key.for.testing")
        XCTAssertEqual(result, "nonexistent.key.for.testing",
                       "Should return key itself when no translation found")
    }

    // MARK: - T032: UI language independence

    func testUILanguage_independentFromGlobalVoiceTextLanguage() {
        let settings = AppSettings()
        let originalLanguage = settings.uiLanguage
        let originalVoice = settings.globalVoiceLanguage
        let originalText = settings.globalTextLanguage

        // Set known values for voice/text
        settings.globalVoiceLanguage = .es
        settings.globalTextLanguage = .fr

        // Change UI language
        settings.uiLanguage = .en

        // Voice and text languages should remain unchanged
        XCTAssertEqual(settings.globalVoiceLanguage, .es)
        XCTAssertEqual(settings.globalTextLanguage, .fr)

        // Change UI language again
        settings.uiLanguage = .ru

        // Still unchanged
        XCTAssertEqual(settings.globalVoiceLanguage, .es)
        XCTAssertEqual(settings.globalTextLanguage, .fr)

        // Restore
        settings.uiLanguage = originalLanguage
        settings.globalVoiceLanguage = originalVoice
        settings.globalTextLanguage = originalText
    }

    func testUILanguageChange_updatesSystemPromptContent() {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("test-prompts-l10n-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let store = PromptsStore(fileURL: fileURL)
        let systemPrompt = store.prompts.first(where: { $0.isSystem })!

        // Update to English
        store.updateSystemPrompts(for: .en)
        let enPrompt = store.prompts.first(where: { $0.id == systemPrompt.id })!
        XCTAssertEqual(enPrompt.name, SystemPromptDefinition.simpleVoiceToText.name(for: .en))

        // Update to Russian
        store.updateSystemPrompts(for: .ru)
        let ruPrompt = store.prompts.first(where: { $0.id == systemPrompt.id })!
        XCTAssertEqual(ruPrompt.name, SystemPromptDefinition.simpleVoiceToText.name(for: .ru))
    }

    func testUILanguageChange_doesNotAffectUserPrompts() {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("test-prompts-user-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let store = PromptsStore(fileURL: fileURL)
        let userPrompt = SystemPrompt(name: "My Prompt", content: "My content")
        store.addPrompt(userPrompt)

        store.updateSystemPrompts(for: .en)

        let unchanged = store.prompts.first(where: { $0.id == userPrompt.id })!
        XCTAssertEqual(unchanged.name, "My Prompt")
        XCTAssertEqual(unchanged.content, "My content")
    }

    // MARK: - Issue #12: English by default

    private func stringTable(_ table: String, localization: String) -> [String: String] {
        guard let path = Bundle.main.path(forResource: table, ofType: "strings",
                                          inDirectory: nil, forLocalization: localization),
              let dict = NSDictionary(contentsOfFile: path) as? [String: String] else {
            XCTFail("No compiled \(table).strings for \(localization)")
            return [:]
        }
        return dict
    }

    private func hasCyrillic(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x0400...0x04FF).contains($0.value) }
    }

    func testMicrophoneUsageDescription_englishSourceAndRussianTranslation() {
        let key = "NSMicrophoneUsageDescription"
        let english = "Verborra uses the microphone to record your voice and transcribe speech."
        XCTAssertEqual(Bundle.main.infoDictionary?[key] as? String, english)

        let enTable = stringTable("InfoPlist", localization: "en")
        let ruTable = stringTable("InfoPlist", localization: "ru")
        XCTAssertEqual(enTable[key], english)
        XCTAssertTrue(hasCyrillic(ruTable[key] ?? ""), "ru InfoPlist.strings needs a Russian \(key)")
        XCTAssertEqual(Set(enTable.keys), Set(ruTable.keys))
    }

    private func assertFallsBackToEnglish(key: String, read: (AppSettings) -> SupportedLanguage,
                                          file: StaticString = #filePath, line: UInt = #line) {
        let defaults = UserDefaults.standard
        let original = defaults.object(forKey: key)
        defer {
            if let original { defaults.set(original, forKey: key) } else { defaults.removeObject(forKey: key) }
        }

        defaults.removeObject(forKey: key)
        XCTAssertEqual(read(AppSettings()), .en, "nothing stored", file: file, line: line)
        defaults.set("xx", forKey: key)
        XCTAssertEqual(read(AppSettings()), .en, "invalid value stored", file: file, line: line)
        defaults.set("ru", forKey: key)
        XCTAssertEqual(read(AppSettings()), .ru, "stored choice", file: file, line: line)
    }

    func testGlobalTextLanguage_fallsBackToEnglish_keepsStoredValue() {
        assertFallsBackToEnglish(key: "globalTextLanguage") { $0.globalTextLanguage }
    }

    func testGlobalVoiceLanguage_fallsBackToEnglish_keepsStoredValue() {
        assertFallsBackToEnglish(key: "globalVoiceLanguage") { $0.globalVoiceLanguage }
    }

    private func makeSuite() -> UserDefaults {
        let name = "LocalizationManagerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        addTeardownBlock { defaults.removePersistentDomain(forName: name) }
        return defaults
    }

    func testPinLegacyTextLanguage_pinsRussianOnceForExistingUser() {
        let defaults = makeSuite()
        defaults.set(true, forKey: ModelSelectionMigrator.onboardingCompletedKey)

        XCTAssertTrue(AppSettings.pinLegacyLanguages(defaults: defaults))
        XCTAssertEqual(defaults.string(forKey: "globalTextLanguage"), "ru")
        XCTAssertEqual(defaults.string(forKey: "globalVoiceLanguage"), "ru")
        XCTAssertFalse(AppSettings.pinLegacyLanguages(defaults: defaults))

        let invalid = makeSuite()
        invalid.set(true, forKey: ModelSelectionMigrator.onboardingCompletedKey)
        invalid.set("xx", forKey: "globalTextLanguage")
        XCTAssertTrue(AppSettings.pinLegacyLanguages(defaults: invalid))
        XCTAssertEqual(invalid.string(forKey: "globalTextLanguage"), "ru")
    }

    func testPinLegacyTextLanguage_leavesNewUserAndStoredChoice() {
        let newUser = makeSuite()
        XCTAssertFalse(AppSettings.pinLegacyLanguages(defaults: newUser))
        newUser.set(true, forKey: ModelSelectionMigrator.onboardingCompletedKey)
        XCTAssertFalse(AppSettings.pinLegacyLanguages(defaults: newUser))
        XCTAssertNil(newUser.string(forKey: "globalTextLanguage"))
        XCTAssertNil(newUser.string(forKey: "globalVoiceLanguage"))

        let chosen = makeSuite()
        chosen.set(true, forKey: ModelSelectionMigrator.onboardingCompletedKey)
        chosen.set("fr", forKey: "globalTextLanguage")
        chosen.set("fr", forKey: "globalVoiceLanguage")
        XCTAssertFalse(AppSettings.pinLegacyLanguages(defaults: chosen))
        XCTAssertEqual(chosen.string(forKey: "globalTextLanguage"), "fr")
        XCTAssertEqual(chosen.string(forKey: "globalVoiceLanguage"), "fr")

        let textOnly = makeSuite()
        textOnly.set(true, forKey: ModelSelectionMigrator.onboardingCompletedKey)
        textOnly.set("fr", forKey: "globalTextLanguage")
        XCTAssertTrue(AppSettings.pinLegacyLanguages(defaults: textOnly))
        XCTAssertEqual(textOnly.string(forKey: "globalTextLanguage"), "fr")
        XCTAssertEqual(textOnly.string(forKey: "globalVoiceLanguage"), "ru")
    }

    func testStringTables_englishAndRussianHaveSameKeys_englishHasNoCyrillic() {
        let enTable = stringTable("Localizable", localization: "en")
        let ruTable = stringTable("Localizable", localization: "ru")
        XCTAssertFalse(enTable.isEmpty)
        XCTAssertEqual(Set(enTable.keys), Set(ruTable.keys))
        XCTAssertEqual(enTable.filter { hasCyrillic($0.value) }.keys.sorted(), [])
    }
}
