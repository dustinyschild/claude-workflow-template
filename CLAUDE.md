# CLAUDE.md — claude-workflow-template

This repo is a **template**, not a running project. It's the starting point copied/forked into new
repos to bootstrap them with a working Claude Code setup — skills, agents, and conventions — instead
of starting from a blank `.claude/`.

## What belongs here

Only things that are genuinely project-agnostic:

- **Skills** (`.claude/skills/`) — reusable across any project, not tied to one repo's domain or
  tech stack. Includes the `idea`/`triage`/`refine`/`work`/`clean-up` lifecycle skills, which drive a
  **generic** GitHub Projects board workflow (see [`docs/board-workflow.md`](docs/board-workflow.md))
  — the swimlane model is the reusable part, not any one project's board.
- **Agents** (`.claude/agents/`) — subagent definitions. Some are drop-in generic (`explore-lite`,
  `pr-check`-adjacent tooling); others (`analyze-logs`, `ui-designer`) are **fill-in-the-blanks
  templates** marked `[TEMPLATE — ...]` in their description — the shape/procedure is reusable but
  need this project's actual log format, file paths, and conventions filled in before they're useful.
- **`.github/`** — issue/PR templates and the `board-sync` Action that implements the board workflow.
  Generic by construction: all project-specific IDs live in repo variables/secrets, set up per
  [`README.md`](README.md#github-project-board-integration), not hardcoded in the workflow.
- **README.md** — a fill-in-the-blanks template (`[Project Name]`, `[Description]`, etc.) for new
  projects to start from.
- General conventions this user wants applied to *every* project by default.

## What doesn't belong here

- Skills/agents hardcoded to a specific repo's domain or file structure in a way that **can't** be
  filled in via placeholders (e.g. logic that only makes sense for one specific data model). Those
  stay in that project's own `.claude/`.
- Anything that only makes sense once a project has real history — architecture docs, roadmaps,
  changelogs.

When adapting a skill or agent from an existing project into this template, strip the project-specific
details (repo names, board names, file paths) down to the general pattern first, and leave a
`[TEMPLATE]`-style marker wherever the next project needs to fill in specifics.

## Using this template

New project setup:
1. Copy this repo's contents into the new project directory.
2. Fill in `README.md`.
3. Fill in the `[TEMPLATE]`-marked agents (`analyze-logs`, `ui-designer`) with this project's actual
   log format / UI conventions, or delete them if not applicable.
4. If using the project-board workflow, follow
   [`README.md`'s board setup section](README.md#github-project-board-integration).
5. Add/remove `.claude/skills/` and `.claude/agents/` entries for anything else this project needs.
