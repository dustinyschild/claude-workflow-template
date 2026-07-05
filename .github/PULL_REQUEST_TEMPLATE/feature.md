## Feature implementation

- **What & why:** what did we build, and what problem/roadmap item does it address.
- **Approach:** brief explanation of the changes made (files/functions touched, any design
  trade-offs).

Closes #<issue-number>.

## Test instructions

- **Arrange:** setup needed (config, inputs, prior state).
- **Act:** steps to exercise the new feature.
- **Assert:** what confirms it works, including relevant edge cases (not just the golden path).

## Guardrails checklist

Only check what's relevant — delete rows that don't apply. Customize this list per-project (see
`CLAUDE.md`).

- [ ] Follows this project's conventions (see `CLAUDE.md`).
- [ ] New user-facing string(s) added to every locale/translation file this project maintains.
- [ ] No breaking change to a persisted/save/schema format, or an explicit migration note here if so.
- [ ] Architecture docs updated if this changes a core data model or file responsibilities.
- [ ] Validated locally (lint/typecheck/tests/syntax check) before opening for review.
- [ ] Tested end-to-end, including edge cases; no new errors/warnings introduced.
