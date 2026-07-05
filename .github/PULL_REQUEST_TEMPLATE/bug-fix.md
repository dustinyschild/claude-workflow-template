## Describe the issue

- **Cause:** what was actually wrong (root cause, not just the symptom).
- **Fix:** brief description of the change.

Fixes #<issue-number>.

## Test instructions

- **Arrange:** setup needed to reproduce (config, inputs, prior state).
- **Act:** steps to trigger the bug path.
- **Assert:** what confirms it's fixed (and what confirms it didn't regress the working case).

## Guardrails checklist

Only check what's relevant — delete rows that don't apply. Customize this list per-project (see
`CLAUDE.md`).

- [ ] Follows this project's conventions (see `CLAUDE.md`).
- [ ] Any new user-facing string added to every locale/translation file this project maintains.
- [ ] No breaking change to a persisted/save/schema format, or an explicit migration note here if so.
- [ ] Validated locally (lint/typecheck/tests/syntax check) before opening for review.
- [ ] Tested end-to-end; no new errors/warnings introduced.
