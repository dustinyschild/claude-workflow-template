# Board-driven lifecycle

Everything routed through a **GitHub Projects (v2)** board instead of working raw issues.
Issues/PRs auto-import into the project; the board's own **Settings → Workflows** automation
(label- and PR-state-driven, configured by hand in the browser) moves cards between Status
swimlanes. **No skill edits the board/project directly** — each skill only applies labels and
drives GitHub issue/PR state; the Workflows do the rest.

See [`README.md`](../README.md#github-project-board-integration) for how to set the board and its
automation up from scratch.

## Swimlanes → skills

| Status swimlane | Meaning | Landed here by |
|---|---|---|
| Epics | Large feature sets, to be broken down | `idea` |
| Backlog | Scoped issues/bugs, not yet planned | `idea`, `triage` |
| Ready | Draft PR opened, implementation not started | `refine` |
| In progress | PR actively being worked | `work` |
| In review | PR marked ready for review | `work` |
| Done | Merged PRs / closed issues | `clean-up` (via merge) |
| Ice Box | Deferred | `idea` |
| Did Not Implement | Not feasible / out of scope / abandoned | `idea` |

## Label taxonomy

Standard GitHub labels (unchanged): `bug`, `enhancement`, `documentation`, `wontfix`.

New labels to create: `needs refinement` (lowercase), `epic`, `icebox`.

| Outcome | Label(s) applied |
|---|---|
| Epics | `epic` + `needs refinement` |
| Backlog | `needs refinement` (add `bug` too if it's a Triage bug report) |
| Ice Box | `icebox` |
| Did Not Implement | `wontfix` |
| Refine hand-off (Epics or Backlog) | `needs refinement` — removed by `refine` once scope is agreed |

`needs refinement` is the explicit signal that an issue is waiting on a `refine` pass, for both Epics
and Backlog items — it's not dropped once an issue has a label placing it in a swimlane, since e.g. an
Epic keeps the `epic` label permanently but only carries `needs refinement` until it's broken down.

## Board automation: native Workflows + `board-sync` Action

Swimlane transitions are split across two systems, since GitHub's native per-project Workflows
(Settings → Workflows panel — no `gh` CLI or `.github/`-based equivalent exists for configuring them)
can't inspect diff contents or combine "closed AND no conflicting label":

**Native (configure once, by hand, in the project's Settings → Workflows panel):**
- [ ] Item added to project → default → **Backlog**
- [ ] Pull request merged → **Done**

**Custom (`.github/workflows/board-sync.yml` + `.github/scripts/board-sync.sh`, runs in Actions):**
- Issue opened/labeled/reopened with `epic` → **Epics**, `icebox` → **Ice Box**, `wontfix` →
  **Did Not Implement** (else left alone — native default routing to Backlog stands).
- Issue closed → **Done**, unless labeled `wontfix` (→ **Did Not Implement**) or `icebox` (left at
  **Ice Box** — closing an iceboxed issue isn't "shipped").
- Draft PR opened/reopened/synced/converted-to-draft → diff against base checked via the compare
  API: no files changed yet → **Ready**; some diff exists → **In progress**.
- PR opened non-draft, or marked ready for review → **In review** (no native trigger covers "ready
  for review" as its own event).

The Action needs a token with Projects read/write — the default `GITHUB_TOKEN` can't write to a
user-owned Projects v2 board. Store a fine-grained PAT (Account permissions → Projects → Read and
write) as the repo secret `PROJECT_AUTOMATION_TOKEN`.

**Known edge case, not handled**: a PR closed without merging doesn't get moved anywhere automatically
— leave it wherever it was, or move it manually (e.g. to Did Not Implement) if that happens.

## Reference: native sub-issues API

Used by `refine` when a breakdown is test-shaped (`.github/ISSUE_TEMPLATE/{test-suite,test-case}.md`):

```bash
sid=$(gh api repos/<owner>/<repo>/issues/<child#> -q '.id')
gh api repos/<owner>/<repo>/issues/<parent#>/sub_issues -X POST -F sub_issue_id="$sid"
```

`-F`, not `-f` — the endpoint rejects a string id.
