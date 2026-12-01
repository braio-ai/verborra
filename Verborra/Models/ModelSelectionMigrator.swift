import Foundation

// MARK: - ModelSelectionMigrator (spec 015, T030)

/// Moves users off removed models to the new default values (FR-037).
/// Silent, no UI (FR-038): only a log entry. Idempotent: running it again changes nothing.
/// Called once per launch, before anything reads the model settings.
enum ModelSelectionMigrator {
    enum Kind: String, Equatable {
        case stt
        case llm
    }

    enum Reason: String, Equatable {
        /// A stored value that no longer exists (a removed or unknown model).
        case removed
        /// Nothing stored, but the user has already finished onboarding:
        /// they implicitly used the old default value.
        case inheritedDefault
    }

    struct Migration: Equatable {
        let kind: Kind
        let old: String
        let new: String
        let reason: Reason
    }

    static let sttKey = "selectedSTTModelRawValue"
    static let llmKey = "selectedLLMModelRawValue"
    static let onboardingCompletedKey = "onboardingCompleted"

    @discardableResult
    static func run(
        defaults: UserDefaults = .standard,
        log: DiagnosticLogger? = DiagnosticLogger.logger(for: .lifecycle)
    ) -> [Migration] {
        let isExistingUser = defaults.object(forKey: onboardingCompletedKey) != nil
        let selections = [
            Selection(kind: .stt, key: sttKey, isCurrent: { STTModel(rawValue: $0) != nil },
                      newDefault: STTModel.default.rawValue, legacyDefault: STTModel.legacyDefaultRawValue),
            Selection(kind: .llm, key: llmKey, isCurrent: { LLMModel(rawValue: $0) != nil },
                      newDefault: LLMModel.default.rawValue, legacyDefault: LLMModel.legacyDefaultRawValue)
        ]
        let migrations = selections.compactMap {
            migrate($0, isExistingUser: isExistingUser, defaults: defaults)
        }

        for migration in migrations {
            log?.info("Model selection migrated", metadata: [
                "kind": migration.kind.rawValue,
                "old": migration.old,
                "new": migration.new,
                "reason": migration.reason.rawValue
            ])
        }
        return migrations
    }

    // MARK: - Private

    /// One saved model selection and its current catalog.
    private struct Selection {
        let kind: Kind
        let key: String
        let isCurrent: (String) -> Bool
        let newDefault: String
        let legacyDefault: String
    }

    private static func migrate(_ selection: Selection, isExistingUser: Bool, defaults: UserDefaults) -> Migration? {
        if let saved = defaults.string(forKey: selection.key) {
            guard !selection.isCurrent(saved) else { return nil }
            defaults.set(selection.newDefault, forKey: selection.key)
            return Migration(kind: selection.kind, old: saved, new: selection.newDefault, reason: .removed)
        }
        guard isExistingUser else { return nil }
        defaults.set(selection.newDefault, forKey: selection.key)
        return Migration(kind: selection.kind, old: selection.legacyDefault, new: selection.newDefault, reason: .inheritedDefault)
    }
}
