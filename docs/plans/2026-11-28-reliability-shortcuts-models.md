# Plan: reliability, shortcuts and models (open tasks of spec 015)

Started 2026-11-28 from the open tasks of `tasks.md` of spec 015 when the project left Spec Kit.
The spec: `docs/speckit_archive/specs/015-reliability-shortcuts-models/` (read only).

## Open tasks

- [ ] T067 [US4] The automated suite passes; manual quickstart §4 is pending (owner). Run the full test suite and quickstart §4.1–4.9.
- [ ] T095 Run the quickstart 5.2 live probe for all 10 text models and `gpt-transcribe`; record the error code, `finish_reason`, visible-text length and time under R21.
- [ ] T096 Apply the probe results in `Verborra/Models/LLMModel.swift` and the matching T018/T021 test rows.
- [ ] T097 Run quickstart §0–§4 on the Release build in `/Applications`, including the one-time removal of stale `com.apeek.Verborra` copies.
- [ ] T098 Run quickstart 5.3–5.8 manually on the same build.
- [ ] T127 Manual (owner, with T097): quickstart 2.6, 2.9–2.11 and 4.1–4.15 on the Release build; record pass or fail.

The quickstart is `docs/speckit_archive/specs/015-reliability-shortcuts-models/quickstart.md`.
