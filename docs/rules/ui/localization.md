---
description: Localization mechanism, interface languages, English defaults, string lookup and fallback
paths: ["Verborra/**"]
---

# Localization

### Rule: UI strings live in String Catalogs
Localize with the standard Apple mechanism, String Catalogs (.xcstrings), compiled into .strings/.stringsdict; add new localization strings to `Localizable.xcstrings`, reusing the existing localization mechanism.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:219, docs/speckit_archive/specs/003-multilanguage-support/plan.md:27, docs/speckit_archive/specs/003-multilanguage-support/plan.md:82, docs/speckit_archive/specs/003-multilanguage-support/research.md:13

### Rule: interface language switches instantly without restart
Switching the interface language does NOT require a restart: the UI MUST update instantly, through the custom `LocalizationManager` with String Catalogs as the source of strings (see limits.md › ui-language-switch).
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:13, docs/speckit_archive/specs/003-multilanguage-support/research.md:8
Enforced: VerborraTests/LocalizationManagerTests.swift

### Rule: look up UI strings via l10n.string
Use the `l10n.string("key")` pattern in all Views.
Why: docs/speckit_archive/specs/003-multilanguage-support/research.md:15

### Rule: English fallback for missing translations
Fall back to English when a translation is missing, or when the localization file is corrupted or missing.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:145, docs/speckit_archive/specs/003-multilanguage-support/research.md:15
Enforced: VerborraTests/LocalizationManagerTests.swift

### Rule: every user-facing string is localized
All user-facing strings (errors, model descriptions, durations) MUST be localized via `LocalizationManager`.
Why: docs/speckit_archive/specs/003-multilanguage-support/research.md:137

### Rule: interface languages are English and Russian
Only two interface languages are supported: English and Russian.
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:218
Enforced: VerborraTests/LocalizationManagerTests.swift

### Rule: language names are shown in the interface language
Show language names in the Voice/Text Language lists in the interface language, NOT in their original language (not "Español").
Why: docs/speckit_archive/specs/011-language-ui-rework/spec.md:50
Enforced: VerborraTests/Models/TranslateToTargetInstructionTests.swift

### Rule: every language has a name in each interface language
When a new language is added, its name must be defined for both interface languages (Russian and English).
Why: docs/speckit_archive/specs/011-language-ui-rework/spec.md:151

### Rule: English is the default interface, response and speech language
With nothing stored, the interface is English unless Russian comes before English in the system's preferred languages, and the response and speech languages are English (also for an invalid stored value); a stored choice is never overwritten, and `AppSettings.pinLegacyLanguages` keeps Russian once for users from before the change.
Why: issue #12
Enforced: VerborraTests/LocalizationManagerTests.swift

### Rule: source strings and code comments are English
`Info.plist` values, the `en` entries of both String Catalogs, comments and doc comments are English, and every source string has a Russian translation; Cyrillic stays only as data: system prompt translations, language names, the legacy prompt name in the `PromptsStore` migration, `ru` catalog entries and test fixtures.
Why: issue #12
Enforced: VerborraTests/LocalizationManagerTests.swift
