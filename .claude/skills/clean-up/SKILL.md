---
name: clean-up
description: Merge and release a finished PR for this project — the feature is implemented, tested, and all edge cases/questions are resolved. Use when the user says "clean up #N" or "ship #N".
metadata:
  author: dyelland@gmail.com
  version: "1.0.0"
  tags: "prs, workflows, deployment"
---

# Clean up a PR

Purely mechanical: the feature is done, tested, and the user has said so. Merges, fast-forwards
`main`, and (if this project has one) runs its release/deploy step. See
[`docs/board-workflow.md`](../../../docs/board-workflow.md) for how this fits the board.

## Step 0 — Confirm it's actually done

Don't run this on a PR you haven't seen the user confirm as tested and resolved in this conversation
(or very recently). If there's any doubt, ask before merging — this is the one irreversible step in
the whole lifecycle.

## Step 1 — Merge, fast-forward, clean branch

```bash
bash .claude/skills/clean-up/scripts/merge-and-release.sh <PR#>
```
This merges (`--merge --delete-branch`), fast-forwards local `main`, and deletes the local feature
branch if present. The linked issue auto-closes via the PR's existing "Closes #N"/"Part of #N" text —
no extra step needed. The board's Workflows move both the PR and its issue to Done from the merge
event; this skill never touches the project directly.

## Step 2 — Release (if applicable)

If this project has a build/pack/deploy skill for cutting a release, invoke it against `main` now so
the shipped artifact reflects the merge.

## Guardrails
- One PR per run.
- Never merge without the user's explicit go-ahead that testing is complete.
- Don't call any `gh project` command — merge + issue auto-close only.
