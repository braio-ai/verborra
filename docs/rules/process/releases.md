---
description: Release gates - verify every selectable OpenAI model before shipping
always: true
---

# Releases

### Rule: verify every selectable model with a live capability probe before release
Before shipping, verify temperature support and endpoint compatibility of each selectable model; the live capability probe (docs/speckit_archive/specs/015-reliability-shortcuts-models/quickstart.md, section 5.2) is a release gate. During planning, re-confirm model names, IDs, prices, shutdown dates, context size, endpoint compatibility and request settings. If a model fails the probe with its planned request shape (not because of temperature/effort), remove it (enum case, localization key, test rows; its users migrate automatically), record it in the plan of the task in `docs/plans/` (before the migration: `research.md` of the feature) and tell the user. If the failing model is a default (`gpt-6-luna` or `gpt-transcribe`), stop and ask the user instead of choosing a new default.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:227, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:368, docs/speckit_archive/specs/015-reliability-shortcuts-models/spec.md:11
