import Carbon.HIToolbox
import XCTest
@testable import Verborra

// MARK: - ShortcutSpeechTests (issue #5)

/// Tooltips show the shortcut as keycaps; accessibility labels speak it in words.
final class ShortcutSpeechTests: XCTestCase {
    private let optionSpace = GlobalShortcut(keyCode: UInt16(kVK_Space), modifiers: [.option])
    private let fnCommandShiftR = GlobalShortcut(keyCode: UInt16(kVK_ANSI_R), modifiers: [.fn, .command, .shift])

    private func manager(_ language: SupportedLanguage) throws -> LocalizationManager {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"))
        return LocalizationManager(language: language, bundle: try XCTUnwrap(Bundle(path: path)))
    }

    func testKeycapsAreTheFormatterGlyphs() {
        XCTAssertEqual(ShortcutFormatter.keycaps(optionSpace), ["⌥", "␣"])
        XCTAssertEqual(ShortcutFormatter.keycaps(optionSpace).joined(separator: " "), ShortcutFormatter.string(optionSpace))
        XCTAssertEqual(ShortcutFormatter.keycaps(fnCommandShiftR), [ShortcutFormatter.fnSymbol, "⇧", "⌘", "R"])
        XCTAssertEqual(
            ShortcutFormatter.keycaps(fnCommandShiftR).joined(separator: " "), ShortcutFormatter.string(fnCommandShiftR)
        )
    }

    func testSpokenNameInEnglish() throws {
        let english = try manager(.en)
        let spoken = ShortcutFormatter.spoken(optionSpace, l10n: english)
        XCTAssertEqual(spoken, "Option Space")
        for glyph in ["⌥", "␣", "⌘", "⇧", "⌃", ShortcutFormatter.fnSymbol] {
            XCTAssertFalse(spoken.contains(glyph))
        }
        XCTAssertEqual(ShortcutFormatter.spoken(fnCommandShiftR, l10n: english), "Fn Shift Command R")
        let control = GlobalShortcut(keyCode: UInt16(kVK_Space), modifiers: [.control])
        XCTAssertEqual(ShortcutFormatter.spoken(control, l10n: english), "Control Space")
    }

    func testSpokenNameInRussianHasNoKeys() throws {
        let russian = try manager(.ru)
        let spoken = ShortcutFormatter.spoken(optionSpace, l10n: russian)
        XCTAssertFalse(spoken.contains("shortcut."), spoken)
        XCTAssertFalse(spoken.contains("␣"), spoken)
        XCTAssertNotEqual(spoken, "Option Space")
    }
}
