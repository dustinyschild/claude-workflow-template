# [Project Name]

## Description

[A short paragraph describing what this project does and why it exists.]

## Features

- [Feature one]
- [Feature two]
- [Feature three]

## Prerequisites

- [Runtime/language version, e.g. Node 20+]
- [Any required tools or accounts]

## Installation

```bash
[clone command]
cd [project-directory]
[install command]
```

## Configuration

[Environment variables, config files, or secrets required to run the project.]

```bash
[example .env or config snippet]
```

## Usage

```bash
[command to run the project]
```

[Brief explanation of common usage or examples.]

## Development

```bash
[command to run in dev mode]
[command to run tests]
[command to lint/format]
```

## Project Structure

```
[key directories/files and what they contain]
```

## GitHub Project Board Integration

This template ships a full issue/PR lifecycle driven off a GitHub Projects (v2) board — the
`idea` → `triage` → `refine` → `work` → `clean-up` skills, `.github/ISSUE_TEMPLATE/`,
`.github/PULL_REQUEST_TEMPLATE/`, and `.github/workflows/board-sync.yml`. See
[`docs/board-workflow.md`](docs/board-workflow.md) for how the pieces fit together. This section is
the one-time setup to wire a **new** repo up to it.

### 1. Create the project board

```bash
gh project create --owner <owner> --title "<Project Name>"
```

Note the project **number** from the output URL (`.../projects/<number>`).

### 2. Add the Status swimlanes

GitHub Projects always creates a default `Status` field with `Todo`/`In Progress`/`Done`. The
skills/automation here expect exactly these eight options instead — **rename/add them by hand**:
open the project → **⚙ Settings → Fields → Status**, and edit the options to:

```
Epics, Backlog, Ready, In progress, In review, Done, Ice Box, Did Not Implement
```

### 3. Create the custom labels

`bug`, `enhancement`, `documentation`, and `wontfix` already exist on a new GitHub repo. Add the two
that don't:

```bash
gh label create "needs refinement" --color FBCA04
gh label create epic --color 5319E7
gh label create icebox --color BFD4F2
```

### 4. Turn on auto-add and the native Workflows

In the project → **⚙ Settings → Workflows**, enable:
- **Auto-add to project** — filter `is:issue,pr is:open`, so every new issue/PR lands on the board.
- **Item added to project** → set Status to **Backlog** (the default landing lane).
- **Pull request merged** → set Status to **Done**.

The rest of the swimlane transitions (Epics/Ice Box/Did Not Implement routing, Ready vs. In progress,
In review, closed-issue → Done) are handled by the `board-sync` Action instead — GitHub's native
Workflows can't inspect diff contents or combine conditions the way that needs.

### 5. Collect the IDs `board-sync.sh` needs

```bash
gh project view <number> --owner <owner> --format json -q '.id'
```

```bash
gh project field-list <number> --owner <owner> --format json
```

From the field-list output, find the `Status` field's `id` (→ `STATUS_FIELD_ID`) and the `id` of each
of the eight options (→ `STATUS_OPTION_*`). Option IDs aren't stable across recreating the field, so
re-run this if the Status field is ever deleted and re-added.

### 6. Create the automation token

The default `GITHUB_TOKEN` can't write to a user-owned Projects v2 board. Create a fine-grained PAT:
**GitHub Settings → Developer settings → Personal access tokens → Fine-grained tokens → New token**,
grant **Account permissions → Projects → Read and write**, scoped to this repo.

```bash
gh secret set PROJECT_AUTOMATION_TOKEN
```

### 7. Set the repo variables

```bash
gh variable set PROJECT_OWNER --body "<owner>"
gh variable set PROJECT_NUMBER --body "<number>"
gh variable set PROJECT_ID --body "<id from step 5>"
gh variable set PROJECT_STATUS_FIELD_ID --body "<Status field id from step 5>"
gh variable set PROJECT_STATUS_OPTION_EPICS --body "<option id>"
gh variable set PROJECT_STATUS_OPTION_BACKLOG --body "<option id>"
gh variable set PROJECT_STATUS_OPTION_READY --body "<option id>"
gh variable set PROJECT_STATUS_OPTION_IN_PROGRESS --body "<option id>"
gh variable set PROJECT_STATUS_OPTION_IN_REVIEW --body "<option id>"
gh variable set PROJECT_STATUS_OPTION_DONE --body "<option id>"
gh variable set PROJECT_STATUS_OPTION_ICE_BOX --body "<option id>"
gh variable set PROJECT_STATUS_OPTION_DID_NOT_IMPLEMENT --body "<option id>"
```

Once all of these are set, opening/labeling/closing issues and opening/updating PRs will move cards
automatically — verify by opening a test issue and watching it land in the right lane.

## License

[License name, e.g. MIT]
