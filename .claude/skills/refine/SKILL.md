---
name: refine
description: Refine an issue labeled "needs refinement" for this project — break an Epic into child issues, or turn a Backlog item into an implementation plan carried by a draft PR. Use when the user says "refine #N".
metadata:
  author: dyelland@gmail.com
  version: "1.0.0"
  tags: "workflows, documentation, coding"
---

# Refine an issue

Turns a fuzzy issue into either a breakdown (Epics) or a scoped, buildable plan carried by a draft PR
(Backlog). **Never writes feature code** — that's `work`'s job once the PR exists. See
[`docs/board-workflow.md`](../../../docs/board-workflow.md) for the label/board mapping this feeds.

## Step 0 — Identify the issue

If the user named a number, use it. Otherwise:
```bash
gh issue list --state open --label "needs refinement" --limit 50
```
One issue per invocation.

## Step 1 — Pull issue info + route

```bash
bash .claude/skills/refine/scripts/refine-info.sh <N>
```
Aborts if the issue doesn't carry `needs refinement`. Prints `IS_EPIC=yes/no` and, for non-Epics, a
`SUGGESTED_BRANCH`.

Always start from an up-to-date `main`:
```bash
git checkout main && git pull --ff-only
```

---

## Path A — Epic (`IS_EPIC=yes`)

Goal: break a large feature set into scoped Backlog issues.

1. **Read + explore.** Read the issue fully. Explore the relevant code so the breakdown is grounded in
   what actually exists. Check `.claude/plans/`, any architecture docs, and `CLAUDE.md` for prior
   decisions, and recall related memory.
2. **Surface the real decisions.** Identify genuine forks (design trade-offs, scope boundaries). Use
   `AskUserQuestion` for calls only the user can make — this is a planning conversation.
3. **Break it down.**
   - **Testing work** (labeled `testing`, or the breakdown is fundamentally a test plan): rewrite the
     parent's body from `.github/ISSUE_TEMPLATE/test-suite.md` (scope + permutation table) via
     `gh issue edit <N> --body-file`, then create one child per permutation from `test-case.md`:
     ```bash
     bash .claude/skills/refine/scripts/create-child-issue.sh <N> "<child title>" <body-file> testing
     ```
   - **Everything else:** post the breakdown as a comment, and create child issues:
     ```bash
     gh issue comment <N> --body "<refined scope + task list>"
     bash .claude/skills/refine/scripts/create-child-issue.sh <N> "<child title>" <body-file>
     ```
4. **Close refinement.** Once scope is agreed:
   ```bash
   gh issue edit <N> --remove-label "needs refinement"
   ```
   The `epic` label stays — it's still an Epic, just decomposed now. Offer to continue into refining
   the first child issue.

---

## Path B — Backlog item (`IS_EPIC=no`)

Goal: a concrete implementation plan, carried by a draft PR, ready for `work` to pick up.

1. **Write the implementation plan.** Approach, files/functions touched, any architectural or
   compatibility impacts, and how it'll be verified. For a large or research-y issue, also drop a plan
   doc in `.claude/plans/` if that convention exists in this project. Be honest about unknowns.
2. **Fill the matching PR template** — `.github/PULL_REQUEST_TEMPLATE/bug-fix.md` if the issue is
   labeled `bug`, otherwise `feature.md`. Keep the section headers; the plan fills "describe the
   issue/feature" and the *planned* verification under "Test instructions" (guardrails checklist and
   actual outcome get filled in later by `work`). Save to a temp file.
3. **Open the draft PR** (branches, pushes, opens PR, removes the label):
   ```bash
   bash .claude/skills/refine/scripts/open-draft-pr.sh <N> <SUGGESTED_BRANCH> "<title>" <body-file>
   ```
   Stop here — **no implementation**. The board's Workflows move the card to Ready from the draft PR;
   this skill never touches the project directly.

---

## Guardrails
- One issue per run; never start a second in the same invocation.
- Never writes feature code — Path B stops at the draft PR.
- Branch from a freshly pulled `main`.
- Removing `needs refinement` is a deliberate "this is scoped now" signal — only after the user agrees.
- Don't call any `gh project` command — labels + issue/PR state only.
