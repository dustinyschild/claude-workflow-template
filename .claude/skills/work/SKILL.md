---
name: work
description: Implement against an open draft PR for this project — the plan is already in the PR body from "refine". Use when the user says "work on #N" or "continue #N" naming a PR.
metadata:
  author: dyelland@gmail.com
  version: "1.0.0"
  tags: "coding, prs, workflows"
---

# Work a draft PR

Executes the implementation plan already agreed in a draft PR's body. Doesn't re-plan or re-litigate
scope — that already happened in `refine`. See [`docs/board-workflow.md`](../../../docs/board-workflow.md)
for how this fits the board.

## Step 1 — Identify the PR

If the user named a number, use it. Otherwise:
```bash
gh pr list --state open --draft --limit 50
```
Pull the plan and check out the branch:
```bash
gh pr view <N> --json title,body,headRefName,url
git fetch origin
git checkout <headRefName>
```

## Step 2 — Implement

Follow the plan in the PR body and this project's `CLAUDE.md` conventions (coding style, architecture
patterns, anything it flags as a hard constraint — e.g. how state mutations are supposed to flow, or
what needs updating alongside a schema/API change).

If the plan turns out to be wrong once you're in the code, say so and adjust with the user rather than
silently deviating — update the PR body if the approach materially changes.

## Step 3 — Validate, iterate

Run this project's build/test/lint/deploy step for every round of verification (use its dedicated
skill if one exists). Keep iterating with the user until they confirm it works, including edge cases —
not just the golden path.

Fill in the PR's guardrails checklist and actual test outcome (under "Test instructions") as things get
verified.

## Step 4 — Mark ready

Once implemented, validated, and the user has confirmed it works:
```bash
bash .claude/skills/work/scripts/mark-ready.sh <N>
```
Stop here. **Never merge** — that's `clean-up`, only after the user explicitly says the feature is
done. The board's Workflows move the card to In review from the ready-for-review state; this skill
never touches the project directly.

## Guardrails
- One PR per run.
- Don't skip validation/testing before marking ready.
- Don't merge, ever, in this skill.
- Don't call any `gh project` command — PR state only.
