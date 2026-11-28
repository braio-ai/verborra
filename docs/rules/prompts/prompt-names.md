---
description: Length limit, clamping and display truncation of prompt names
paths: ["Verborra/**"]
---

# Prompt names

### Rule: longer stored prompt names are kept and shortened only for display
Keep longer prompt names saved earlier; show them shortened with "…" in the bar via `PromptNameRule.display(_:)`, which returns the name unchanged up to `SystemPrompt.maxNameLength` and `prefix(maxNameLength - 1) + "…"` above; such a name must be shortened before saving, via `PromptNameRule.clamp(new:old:)` in `SettingsViewModel.editingPromptName` `didSet`: if `new` is over the limit and `old` is within it, return `new` cut to the limit, otherwise return `new` unchanged.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:19, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:417-419
Enforced: VerborraTests/Models/PromptNameRuleTests.swift

### Rule: prompt names are at most the name limit, counted with String.count
A prompt name may be at most `SystemPrompt.maxNameLength` user-visible characters, counted with `String.count` (grapheme clusters: emoji, accented letters and CJK each count as 1), enforced when creating and editing in Settings; longer names saved earlier are kept until edited (see limits.md › prompt-name-max-length).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:416, docs/speckit_archive/specs/015-reliability-shortcuts-models/spec.md:59
Enforced: VerborraTests/Models/PromptNameRuleTests.swift

### Rule: every built-in prompt name in every language fits the limit
Keep the unit test that checks every built-in prompt name in every language and the "New prompt" string in en and ru are within the name limit (see limits.md › prompt-name-max-length).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:420
Enforced: VerborraTests/Models/PromptNameRuleTests.swift
