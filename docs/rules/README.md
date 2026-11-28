# Rules

A rule says how we build here: one instruction an agent or a person must follow.
A decision and its reasons go in an ADR, not here. Test: how we build → a rule; why we chose → an ADR.

## Files
- One file per area: `<group>/<area>.md`, both names in kebab-case, for example `backend/migrations.md`.
  The id of the file is that path without `.md`.
- Reserved names in this folder, not rule files: `README.md`, `limits.md`, `INDEX.md`, `_template.md`.
- Shared numbers (sizes, timeouts, limits) go in `limits.md`; a rule links to it instead of repeating them.
- `INDEX.md` is generated. Never edit it by hand: run `knowledge-index` (`.mangal/bin/knowledge-index` in a project from the template).

## When a rule file applies
- `always: true`: in every task.
- `paths: ["src/api/**", "db/**"]`: when a task changes a matching file. Write the list on one line.
- only `description`: when the description fits the task.

## Format
Copy `_template.md`. A file has the header (`description` is required; only `description`, `paths` and `always` are allowed),
one `# <title>`, then one or more `### Rule: <name>` sections with unique names. The first line of a section is the instruction.
Optional lines after it: `Why: ADR-NNNN` (the decision behind the rule) and `Enforced: <check>` (the lint, test or CI step).
A file has at most 100 lines.

## Who changes rules
- Changes to rules require the explicit approval of the project owner, in a reviewed PR, with the change and its reason described in an ADR in `docs/adr/`
  (see `process/governance`).
- An agent proposes a new rule or a change in its PR or in its notes; it never weakens a rule to make its own task pass.
- The same mistake twice → a rule, a lint or a test, the same day.
