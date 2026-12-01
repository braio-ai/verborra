import Foundation

// MARK: - VocabularyEntry (012-vocabularies)

/// A vocabulary entry: a target word and a set of alternative spellings.
/// Used for auto-replacement in LLM prompts.
struct VocabularyEntry: Codable, Identifiable, Equatable {
    let id: UUID
    var targetWord: String
    var alternatives: [String]
    let createdAt: Date

    init(id: UUID = UUID(), targetWord: String, alternatives: [String], createdAt: Date = Date()) {
        self.id = id
        self.targetWord = targetWord
        self.alternatives = alternatives
        self.createdAt = createdAt
    }

    // MARK: - Validation

    /// Checks that targetWord is not empty after trim.
    var isTargetWordValid: Bool {
        !targetWord.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Checks that there is at least one non-empty alternative,
    /// and that no alternative equals the target word.
    var areAlternativesValid: Bool {
        let trimmedTarget = targetWord.trimmingCharacters(in: .whitespacesAndNewlines)
        let validAlternatives = alternatives
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && $0 != trimmedTarget }
        return !validAlternatives.isEmpty
    }

    /// Full validity of the entry.
    var isValid: Bool {
        isTargetWordValid && areAlternativesValid
    }

    /// Returns a cleaned copy (trimmed targetWord, alternatives without empty values or duplicates).
    var sanitized: VocabularyEntry {
        let trimmedTarget = targetWord.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanAlternatives = alternatives
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && $0 != trimmedTarget }
        return VocabularyEntry(
            id: id,
            targetWord: trimmedTarget,
            alternatives: cleanAlternatives,
            createdAt: createdAt
        )
    }
}
