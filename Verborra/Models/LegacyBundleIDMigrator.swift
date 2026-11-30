import Foundation

// MARK: - LegacyBundleIDMigrator (#16)

/// Carries settings and the API key over from the old bundle ID once.
/// Settings are copied at launch before anything reads them; the API key moves on the first key read,
/// because reading a Keychain item another signature created can show a system prompt (ADR-0004).
enum LegacyBundleIDMigrator {
    static let legacyBundleID = "com.apeek.Verborra"
    static let defaultsFlagKey = "migratedFromLegacyBundleID"
    static let apiKeyFlagKey = "migratedLegacyAPIKey"

    /// Not copied: under the new bundle ID macOS has never asked for Accessibility (R4).
    private static let excludedKeys: Set<String> = ["hasPromptedAccessibility", defaultsFlagKey, apiKeyFlagKey]

    enum DefaultsOutcome: Equatable {
        case alreadyMigrated
        case noLegacySettings
        case copied(Int)
    }

    /// Copies every legacy key the new domain does not have yet. Never writes the legacy domain.
    @discardableResult
    static func migrateDefaults(
        from legacyDomain: String = legacyBundleID,
        into defaults: UserDefaults = .standard
    ) -> DefaultsOutcome {
        guard !defaults.bool(forKey: defaultsFlagKey) else { return .alreadyMigrated }
        defer { defaults.set(true, forKey: defaultsFlagKey) }

        // persistentDomain reads only that domain; dictionaryRepresentation would add the global domain.
        guard let legacy = defaults.persistentDomain(forName: legacyDomain), !legacy.isEmpty else {
            return .noLegacySettings
        }
        var count = 0
        for (key, value) in legacy where !excludedKeys.contains(key) && defaults.object(forKey: key) == nil {
            defaults.set(value, forKey: key)
            count += 1
        }
        return .copied(count)
    }
}
