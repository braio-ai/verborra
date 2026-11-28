---
status: proposed            # proposed | accepted | rejected | deprecated | superseded
date: YYYY-MM-DD
decision-makers: [@name]
areas: []                   # rule file ids this decision shapes, e.g. [backend/migrations]
supersedes:                 # ADR-NNNN or empty
superseded-by:
---

# ADR-NNNN: <short title: problem and chosen solution>

<!-- File name: NNNN-<kebab-title>.md. Write an ADR only for a decision that is hard to
     reverse (more than 1-2 days to roll back) or that binds a contract others depend on.
     Never edit Context or Decision of an accepted ADR: write a new one that supersedes it.
     A rule that follows from it goes in a rule file with the line `Why: ADR-NNNN`. -->

## Context
Why a decision is needed (2-4 sentences, facts and links).

## Options considered
1. <option> — main pro / main con
2. <option> — main pro / main con

## Decision
What we chose, in 1-3 sentences.

## Consequences
- Good:
- Bad:

## Confirmation
How we check it is followed (lint, test, review).
