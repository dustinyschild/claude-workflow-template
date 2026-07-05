---
name: idea
description: Chat through a new idea for this project and land it on the project board — Epics, Backlog, Ice Box, or Did Not Implement. Use when the user says "I have an idea", "let's talk through an idea", "new idea", or wants to explore something before committing to it.
metadata:
  author: dyelland@gmail.com
  version: "1.0.0"
  tags: "workflows, documentation"
---

# Explore an idea

A conversation, not a form. Always ends with a real GitHub issue — even ideas that land in Ice Box or
Did Not Implement get filed, so there's a searchable record of what was considered. See
[`docs/board-workflow.md`](../../../docs/board-workflow.md) for the swimlane/label mapping this feeds.

## Step 1 — Talk it through

Explore the idea with the user: what problem it solves, how it'd fit the existing architecture
(check this project's `CLAUDE.md` and any architecture docs), rough scope, and any obvious blockers or
prior art (check related memory and `.claude/plans/` if present). This is the part that can't be
scripted — hold an actual discussion, don't just paraphrase the idea back.

## Step 2 — Decide the outcome

Once discussed enough to have a real opinion, use `AskUserQuestion` to force the call:
- **Epics** — big, needs breaking down before anyone can start it.
- **Backlog** — scoped enough to plan directly once picked up.
- **Ice Box** — worth doing, not now.
- **Did Not Implement** — not feasible, out of scope, or otherwise a pass.

## Step 3 — File it

Write the issue body from `.github/ISSUE_TEMPLATE/idea.md` (Idea / Discussion / Outcome sections),
save it to a temp file, then:
```bash
bash .claude/skills/idea/scripts/create-idea-issue.sh <epic|backlog|icebox|wontfix> "<title>" <body-file>
```
The script applies the right label(s) for the outcome (`epic`+`needs refinement`, `needs refinement`,
`icebox`, or `wontfix`) — nothing else to do. The board's own Workflows move the card into the right
swimlane from there; this skill never touches the project directly.

## Guardrails
- One idea per run.
- Always creates an issue, regardless of outcome.
- Don't set Priority/Size — left for manual board triage.
- Don't call any `gh project` command — labels + issue state only.
