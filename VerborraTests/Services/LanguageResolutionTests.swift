import XCTest
@testable import Verborra

// MARK: - Language Resolution Tests (014)
//
// Covers `SystemPromptBuilder.build(_:)`, the single place that assembles the
// first-voice-turn system prompt: section order with the Response Language
// Override last, `[MUST]`-only rules, skipped empty sections and exactly one
// Response Instruction.

final class LanguageResolutionTests: XCTestCase {

    private let base = "Base prompt."

    private func build(
        preferences: String = "Be concise.",
        vocabulary: [VocabularyEntry] = [VocabularyEntry(targetWord: "OpenAI", alternatives: ["open ai"])],
        injectDoNotAnswer: Bool = true,
        injectAnswerQuestion: Bool = false
    ) -> String {
        SystemPromptBuilder.build(.init(
            basePrompt: base,
            targetLanguage: .fr,
            personalPreferences: preferences,
            vocabularyEntries: vocabulary,
            injectDoNotAnswer: injectDoNotAnswer,
            injectAnswerQuestion: injectAnswerQuestion
        ))
    }

    func testSectionOrderEndsWithResponseLanguageOverride() throws {
        let result = build()
        XCTAssertTrue(result.hasPrefix(base))
        let headings = [
            "## Personal Preferences",
            "## Vocabulary Replacements",
            "## Response Instruction",
            "## Response Language Override"
        ]
        let positions = try headings.map { heading in
            try XCTUnwrap(result.range(of: heading)?.lowerBound, "Missing \(heading)")
        }
        XCTAssertEqual(positions, positions.sorted(), "Sections are out of order")
        XCTAssertTrue(result.hasSuffix(TranslateToTargetInstruction.text(for: .fr)))
    }

    func testEverySectionUsesMustOnly() {
        let sections = build().components(separatedBy: "\n## ").dropFirst()
        XCTAssertEqual(sections.count, 4)
        for section in sections {
            XCTAssertTrue(section.contains("[MUST]"), "No [MUST] in section: \(section.prefix(40))")
            XCTAssertFalse(section.contains("[MUST NOT]"), "[MUST NOT] in section: \(section.prefix(40))")
        }
    }

    func testEmptySectionsAreSkipped() {
        let result = build(preferences: "  \n\t ", vocabulary: [])
        XCTAssertFalse(result.contains("## Personal Preferences"))
        XCTAssertFalse(result.contains("## Vocabulary Replacements"))
    }

    func testExactlyOneResponseInstruction() {
        let both = build(injectDoNotAnswer: true, injectAnswerQuestion: true)
        XCTAssertTrue(both.contains(DoNotAnswerInstruction.text))
        XCTAssertFalse(both.contains(AnswerQuestionInstruction.text))
        XCTAssertEqual(both.components(separatedBy: "## Response Instruction").count, 2)

        let answer = build(injectDoNotAnswer: false, injectAnswerQuestion: true)
        XCTAssertTrue(answer.contains(AnswerQuestionInstruction.text))
        XCTAssertFalse(answer.contains(DoNotAnswerInstruction.text))

        let neither = build(injectDoNotAnswer: false, injectAnswerQuestion: false)
        XCTAssertFalse(neither.contains("## Response Instruction"))
    }

    func testAnswerModeEndsWithOutputLanguageRuleOnly() {
        let result = build(injectDoNotAnswer: false)
        XCTAssertTrue(result.hasSuffix(TranslateToTargetInstruction.text(for: .fr, allowAnswering: true)))
    }
}
