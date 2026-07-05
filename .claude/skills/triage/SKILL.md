---
name: triage
description: File a bug report for this project as a GitHub issue. Use when the user says "there's a bug", "file a bug", "triage this", or describes something broken.
metadata:
  author: dyelland@gmail.com
  version: "1.0.0"
  tags: "debugging, workflows"
---

# Triage a bug

Turns a described bug into a scoped issue. Doesn't plan the fix — that's `refine`'s job once this
issue is picked up. See [`docs/board-workflow.md`](../../../docs/board-workflow.md) for the label/board
mapping this feeds.

## Step 1 — Gather the repro

Get from the user: what's wrong, exact repro steps, expected vs. actual behavior. If they mention a
crash or wrong behavior without concrete evidence, pull the relevant logs/traces first (use this
project's log-analysis skill/agent if one exists) — a bug report grounded in an actual error is worth
more than a guess.

## Step 2 — File it

Write the body from `.github/ISSUE_TEMPLATE/bug-report.md` (Describe the bug / Repro steps / Expected
behavior / Evidence), save to a temp file, then:
```bash
bash .claude/skills/triage/scripts/create-bug-issue.sh "<title>" <body-file>
```
This applies `bug` + `needs refinement`. The board's Workflows land it in Backlog; this skill never
touches the project directly.

## Guardrails
- One bug per run.
- Don't propose or start a fix here — that's `refine`/`work`.
- Don't call any `gh project` command — labels + issue state only.
