---
description: Wording of interface texts in English and Russian, error texts and shortcut display
paths: ["Verborra/**"]
---

# Interface texts

### Rule: Russian texts read as written by a native speaker
Russian translation quality must be at native-speaker level (original strings come from the current code).
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:220

### Rule: technical terms are not translated
Do not translate technical terms (API, OpenAI, LLM, STT, Accessibility, Markdown).
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:221

### Rule: informational style without word abbreviations
All interface texts MUST be written in an informational style without word abbreviations (e.g. "Maximum duration" not "Max. duration", "seconds" not "sec", "By default" not "Def.").
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:228

### Rule: Russian texts use Russian words, not jargon or Anglicisms
Jargon and English terms in Russian localization MUST be replaced with clear Russian equivalents (a native phrase for "shortcut", not a transliteration of "hotkey"; a native phrase for "recording window", not a transliteration of "overlay").
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:230

### Rule: error texts state only the problem
Error texts MUST be concise: only the essence of the problem, no instructions on how to fix it (e.g. "OpenAI API key is not configured", not "... Set it in settings.").
Why: docs/speckit_archive/specs/003-multilanguage-support/spec.md:231

### Rule: shortcut modifiers are shown as symbols separated by spaces
Show shortcut modifiers in the container as short symbolic icons separated only by a space (e.g. "⌥ ␣", "⌥ ⌘ ⇧ ␣"); the Space key is shown as the open-box symbol ␣ (U+2423).
Why: docs/speckit_archive/specs/011-language-ui-rework/spec.md:198
Enforced: VerborraTests/Models/GlobalShortcutTests.swift

### Rule: no plus sign in shortcut display
Do NOT use the "+" sign in the shortcut display.
Why: docs/speckit_archive/specs/011-language-ui-rework/spec.md:198
Enforced: VerborraTests/Models/GlobalShortcutTests.swift

### Rule: Fn is shown as the globe symbol 🌐︎
Show Fn as the globe symbol 🌐︎ (`"🌐\u{FE0E}"`, as macOS menus show it and the same glyph KeyboardShortcuts uses), e.g. "🌐︎ ⌥ ␣".
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/spec.md:30, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:170
Enforced: VerborraTests/Models/GlobalShortcutTests.swift
