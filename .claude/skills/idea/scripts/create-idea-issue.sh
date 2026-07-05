#!/usr/bin/env bash
# create-idea-issue.sh <epic|backlog|icebox|wontfix> <title> <body-file>
# Creates a GitHub issue for an explored idea, labeled per the chosen board outcome.
# See docs/board-workflow.md for the label taxonomy.
set -euo pipefail

OUTCOME="${1:-}"
TITLE="${2:-}"
BODY_FILE="${3:-}"

if [ -z "$OUTCOME" ] || [ -z "$TITLE" ] || [ -z "$BODY_FILE" ]; then
  echo "usage: create-idea-issue.sh <epic|backlog|icebox|wontfix> <title> <body-file>" >&2
  exit 2
fi
if [ ! -f "$BODY_FILE" ]; then
  echo "body file not found: $BODY_FILE" >&2
  exit 2
fi

case "$OUTCOME" in
  epic)
    LABELS=(--label epic --label "needs refinement")
    ;;
  backlog)
    LABELS=(--label "needs refinement")
    ;;
  icebox)
    LABELS=(--label icebox)
    ;;
  wontfix)
    LABELS=(--label wontfix)
    ;;
  *)
    echo "unknown outcome: $OUTCOME (expected epic|backlog|icebox|wontfix)" >&2
    exit 2
    ;;
esac

gh issue create --title "$TITLE" --body-file "$BODY_FILE" "${LABELS[@]}"
