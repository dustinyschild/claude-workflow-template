#!/usr/bin/env bash
# open-draft-pr.sh <issue#> <branch> <title> <body-file>
# Branches off fresh main, pushes an empty commit referencing the issue, opens a draft PR carrying
# the implementation plan, and removes "needs refinement" from the issue now that it's scoped.
# Run inside the working copy.
set -euo pipefail

ISSUE="${1:-}"
BRANCH="${2:-}"
TITLE="${3:-}"
BODY_FILE="${4:-}"

if [ -z "$ISSUE" ] || [ -z "$BRANCH" ] || [ -z "$TITLE" ] || [ -z "$BODY_FILE" ]; then
  echo "usage: open-draft-pr.sh <issue#> <branch> <title> <body-file>" >&2
  exit 2
fi
if [ ! -f "$BODY_FILE" ]; then
  echo "body file not found: $BODY_FILE" >&2
  exit 2
fi

git checkout main
git pull --ff-only
git checkout -b "$BRANCH"
git commit --allow-empty -m "start #${ISSUE} — ${TITLE}

Implementation plan in PR body. Closes #${ISSUE}."
git push -u origin "$BRANCH"

gh pr create --draft --base main --title "$TITLE" --body-file "$BODY_FILE"

gh issue edit "$ISSUE" --remove-label "needs refinement"
