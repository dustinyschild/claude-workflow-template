#!/usr/bin/env bash
# create-child-issue.sh <parent#> <title> <body-file> [extra label]...
# Creates a child issue under an Epic breakdown, labeled "needs refinement", linked as a native
# GitHub sub-issue of the parent (not just a body-text reference).
set -euo pipefail

PARENT="${1:-}"
TITLE="${2:-}"
BODY_FILE="${3:-}"
shift 3 || true
EXTRA_LABELS=("$@")

if [ -z "$PARENT" ] || [ -z "$TITLE" ] || [ -z "$BODY_FILE" ]; then
  echo "usage: create-child-issue.sh <parent#> <title> <body-file> [extra label]..." >&2
  exit 2
fi
if [ ! -f "$BODY_FILE" ]; then
  echo "body file not found: $BODY_FILE" >&2
  exit 2
fi

REPO="$(gh repo view --json owner,name -q '.owner.login + "/" + .name')"

LABEL_ARGS=(--label "needs refinement")
for l in "${EXTRA_LABELS[@]}"; do
  LABEL_ARGS+=(--label "$l")
done

CHILD_URL="$(gh issue create --title "$TITLE" --body-file "$BODY_FILE" "${LABEL_ARGS[@]}")"
CHILD_NUM="${CHILD_URL##*/}"

SID="$(gh api "repos/${REPO}/issues/${CHILD_NUM}" -q '.id')"
gh api "repos/${REPO}/issues/${PARENT}/sub_issues" -X POST -F sub_issue_id="$SID" >/dev/null

echo "CHILD_NUMBER=$CHILD_NUM"
echo "CHILD_URL=$CHILD_URL"
