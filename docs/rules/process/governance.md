---
description: How the rules are followed and changed; these rules come from the project constitution, and "the owner" means the project owner
always: true
---

# Governance

### Rule: follow the rules
All architecture and implementation decisions MUST conform to the rules.
Why: docs/speckit_archive/constitution.md:17-18

### Rule: deviation only by changing the rule
Deviations are permitted ONLY through the amendment procedure: a change of the rule file approved by the owner.
Why: docs/speckit_archive/constitution.md:18-19

### Rule: record decisions as ADRs
The amendment author MUST describe the proposed change and rationale in ADR (Architecture Decision Record) format in `docs/adr/`.
Why: docs/speckit_archive/constitution.md:304-305

### Rule: owner approves rule changes
Changes to the rules require explicit approval from the project owner.
Why: docs/speckit_archive/constitution.md:306-307

### Rule: check dependent docs after a rule change
After an amendment, all dependent artifacts (other rule files, ADRs, AGENTS.md) MUST be checked for compatibility.
Why: docs/speckit_archive/constitution.md:310-311

### Rule: undocumented deviation is a defect
Violations of the rules not documented in the plan of the task in `docs/plans/` are considered defects.
Why: docs/speckit_archive/constitution.md:327-328
