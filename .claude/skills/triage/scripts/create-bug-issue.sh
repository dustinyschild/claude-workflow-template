#!/usr/bin/env bash
# create-bug-issue.sh <title> <body-file>
# Files a bug report issue, labeled bug + needs refinement so it flows through the refine skill.
set -euo pipefail

TITLE="${1:-}"
BODY_FILE="${2:-}"

if [ -z "$TITLE" ] || [ -z "$BODY_FILE" ]; then
  echo "usage: create-bug-issue.sh <title> <body-file>" >&2
  exit 2
fi
if [ ! -f "$BODY_FILE" ]; then
  echo "body file not found: $BODY_FILE" >&2
  exit 2
fi

gh issue create --title "$TITLE" --body-file "$BODY_FILE" --label bug --label "needs refinement"
