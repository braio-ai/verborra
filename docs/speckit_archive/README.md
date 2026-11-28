# Spec Kit archive (read only)

Verborra built features with GitHub Spec Kit v1.2.0 until 2026-11-28. This folder keeps what Spec Kit left: the
constitution, the feature specs and the Spec Kit block of the old `CLAUDE.md`. Nothing here binds work by itself:
the rules now live in `docs/rules/`, the decisions in `docs/adr/`, the plans in `docs/plans/`.

- `constitution.md`: constitution 2.0.2, moved from `.specify/memory/constitution.md` (line numbers unchanged).
- `specs/NNN-…/`: the feature specs, moved from `specs/` (line numbers unchanged).
- `CLAUDE-speckit-block.md`: lines 5–48 of the old `CLAUDE.md`, at the same line numbers.
- `MAP.md`: the approved migration map: where every fact of these files went, and why.

A `Why:` line of a rule that points here (`docs/speckit_archive/<file>:<line>`) names the source of that rule.
Old references in comments of the code (`spec 015`, `T032`, "constitution Principle 5") and in `CHANGELOG.md` were
kept: use the table below.

## Old reference → new place

| Old reference | New place |
|---|---|
| Constitution, Preamble | `process/governance`; project lines in `AGENTS.md` |
| Principle 1: Native macOS experience | `product/principles`, `platform/stack`, `platform/architecture` |
| Principle 2: Swift-first development | `platform/stack`, `platform/architecture` |
| Principle 3: Minimalism and simplicity | `product/principles`, `platform/storage`; limits `hotkey-to-recording` |
| Principle 4: Security and privacy | `security/privacy`, `security/app-hardening`, `security/input-observers`, `platform/storage`; ADR-0001, ADR-0002 |
| Principle 5: Code quality and testing | `quality/code` |
| Principle 6: Logging and observability (levels and output, level configuration) | `logging/levels` |
| Principle 6: File logging, logging security | `logging/sinks` |
| Principle 6: Event categories | `logging/events` |
| Technical stack | `platform/stack`, `platform/architecture`, `quality/code`; stack lines in `AGENTS.md` |
| Governance: amendment procedure | `process/governance` (the `/speckit-*` commands are gone) |
| Governance: versioning, compliance check | dropped: Spec Kit process (see `MAP.md`) |
| `.specify/memory/constitution.md` | `docs/speckit_archive/constitution.md` |
| `CLAUDE.md` Spec Kit block ("Active Technologies") | `AGENTS.md`, `platform/stack`; text in `CLAUDE-speckit-block.md` |
| `specs/001-voice-input/` | `docs/speckit_archive/specs/001-voice-input/` |
| `specs/002-app-settings-onboarding/` | `docs/speckit_archive/specs/002-app-settings-onboarding/` |
| `specs/003-multilanguage-support/` | `docs/speckit_archive/specs/003-multilanguage-support/` |
| `specs/004-permissions-rework/` | `docs/speckit_archive/specs/004-permissions-rework/` |
| `specs/005-recording-window-redesign/` | `docs/speckit_archive/specs/005-recording-window-redesign/` |
| `specs/007-diagnostic-logging/` | `docs/speckit_archive/specs/007-diagnostic-logging/` |
| `specs/008-fix-async-concurrency/` | `docs/speckit_archive/specs/008-fix-async-concurrency/` |
| `specs/009-audio-device-selector/` | `docs/speckit_archive/specs/009-audio-device-selector/` |
| `specs/010-default-audio-device/` | `docs/speckit_archive/specs/010-default-audio-device/` |
| `specs/011-language-ui-rework/` | `docs/speckit_archive/specs/011-language-ui-rework/` |
| `specs/012-vocabularies/` | `docs/speckit_archive/specs/012-vocabularies/` |
| `specs/013-dictation-flow-rework/` | `docs/speckit_archive/specs/013-dictation-flow-rework/` |
| `specs/014-voice-level-and-language/` | `docs/speckit_archive/specs/014-voice-level-and-language/` |
| `specs/015-reliability-shortcuts-models/` | `docs/speckit_archive/specs/015-reliability-shortcuts-models/`; open tasks in `docs/plans/2026-11-28-reliability-shortcuts-models.md` |
