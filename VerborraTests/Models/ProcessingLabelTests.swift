import XCTest
@testable import Verborra

// MARK: - ProcessingLabelTests (issue #36)

/// The shimmer label in both windows says what the app is doing, in English and Russian.
final class ProcessingLabelTests: XCTestCase {
    func testCaptionsInEnglishAndRussian() throws {
        let expected: [SupportedLanguage: (transcribing: String, formatting: String)] = [
            .en: ("Transcribing…", "Rewriting…"),
            .ru: ("Распознавание…", "Переписывание…")
        ]
        for (language, captions) in expected {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"))
            let l10n = LocalizationManager(language: language, bundle: try XCTUnwrap(Bundle(path: path)))
            XCTAssertEqual(l10n.string("recording.transcribing"), captions.transcribing, "\(language)")
            XCTAssertEqual(l10n.string("recording.formatting"), captions.formatting, "\(language)")
        }
    }
}
