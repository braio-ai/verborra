---
description: Where Verborra stores settings, secrets and app data, Keychain attributes, and how stored data is migrated
always: true
---

# Storage

### Rule: settings in UserDefaults or AppStorage
Configuration MUST be stored via `UserDefaults` or `@AppStorage`.
Why: docs/speckit_archive/constitution.md:83-84

### Rule: no external databases
Using external DBs is PROHIBITED.
Why: docs/speckit_archive/constitution.md:84

### Rule: API key in Keychain
The OpenAI API key MUST be stored in the macOS Keychain.
Why: docs/speckit_archive/constitution.md:85, docs/speckit_archive/constitution.md:103
Enforced: VerborraTests/Services/KeychainServiceTests.swift

### Rule: app data as JSON files in Application Support with atomic writes
Store app data that is not a simple setting (such as named prompts, which hold long Markdown text) as JSON files in the app's Application Support directory (`~/Library/Application Support/Verborra/`), serialized with Swift Codable (`JSONEncoder`/`JSONDecoder`) and written atomically (`Data.write(to:options: .atomic)`), following the `PromptsStore` pattern (`prompts.json`) that `VocabularyStore` also uses. `UserDefaults` is suitable only for scalars and small settings, not for an array of complex objects.
Why: docs/speckit_archive/specs/001-voice-input/research.md:253-259, docs/speckit_archive/specs/012-vocabularies/research.md:11-14

### Rule: Keychain item attributes
Store the API key as a Keychain item with `kSecClass` = `kSecClassGenericPassword`, `kSecAttrService` = the bundle ID (`ai.braio.verborra`), `kSecAttrAccount` = `"openai-api-key"`, and `kSecAttrAccessibleAfterFirstUnlock`, so there is no password prompt on every access.
Why: docs/speckit_archive/specs/001-voice-input/research.md:213, docs/speckit_archive/specs/001-voice-input/spec.md:20
Enforced: VerborraTests/Services/KeychainServiceTests.swift

### Rule: no kSecUseDataProtectionKeychain
`kSecUseDataProtectionKeychain` must NOT be used: it requires a special entitlement and causes save errors without it.
Why: docs/speckit_archive/specs/001-voice-input/spec.md:20

### Rule: versioned forward-only data migrations
Version data migrations with the `UserDefaults` key `promptsDataVersion` and run them in `PromptsStore.init()`: perform a migration only if the stored data version is below its target version, and skip it otherwise.
Why: docs/speckit_archive/specs/003-multilanguage-support/research.md:71-77
Enforced: VerborraTests/Services/PromptsStoreTests.swift

### Rule: legacy bundle ID migration
Settings are copied once from the legacy defaults domain `com.apeek.Verborra` before anything reads settings (`LegacyBundleIDMigrator.migrateDefaults` is the first stored property of `AppDelegate`); keys the new domain already has are kept, the legacy domain is never written, and the flag is `migratedFromLegacyBundleID`. `hasPromptedAccessibility` is not copied. The API key moves from Keychain service `com.apeek.Verborra` on the first key read, never at launch; the old item is deleted only after the save under the new service succeeded, and the flag is `migratedLegacyAPIKey`. No value is logged.
Why: ADR-0004
Enforced: VerborraTests/Models/LegacyBundleIDMigratorTests.swift

### Rule: versioned forward-only prompt data migrations
Prompt data migrations (`PromptsStore.currentDataVersion`, stored in `UserDefaults` as `promptsDataVersion`) are strictly forward-only, so the schema can change without data loss and rolling back to the previous build is safe.
Why: docs/speckit_archive/specs/013-dictation-flow-rework/research.md:15, docs/speckit_archive/specs/013-dictation-flow-rework/research.md:188-189

### Rule: missing stored fields decode to defaults
When the storage format gains a field, a missing field decodes to its default value (`decodeIfPresent` in `init(from:)`), without force-rewriting the file until the user edits the item.
Why: docs/speckit_archive/specs/013-dictation-flow-rework/spec.md:162
Enforced: VerborraTests/SystemPromptTests.swift (testDecode_v2WithoutField_defaultsToFalse)

### Rule: unknown stored model falls back to default
A persisted model identifier of a removed model falls back silently to the default (`LLMModel.default`, now `.gpt6Luna`) via the `?? .default` clause in `AppSettings`. This is the read-time safety net; at launch `ModelSelectionMigrator` rewrites removed models first (see integrations/openai › removed models are migrated at launch by ModelSelectionMigrator).
Why: docs/speckit_archive/specs/014-voice-level-and-language/plan.md:161, docs/speckit_archive/specs/014-voice-level-and-language/spec.md:82, Verborra/VerborraApp.swift:95
