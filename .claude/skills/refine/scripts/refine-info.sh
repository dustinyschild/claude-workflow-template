#!/usr/bin/env bash
# refine-info.sh <issue-number>
# Prints an issue's title/state/labels/body, whether it's an Epic, and (for non-Epics) a
# SUGGESTED_BRANCH for the draft PR. Aborts if the issue doesn't carry "needs refinement".
set -euo pipefail

NUM="${1:-}"
if [ -z "$NUM" ]; then
  echo "usage: refine-info.sh <issue-number>" >&2
  exit 2
fi

JSON="$(gh issue view "$NUM" --json number,title,state,labels,body,url)"

TITLE="$(printf '%s' "$JSON" | jq -r '.title')"
STATE="$(printf '%s' "$JSON" | jq -r '.state')"
URL="$(printf '%s' "$JSON" | jq -r '.url')"
LABELS="$(printf '%s' "$JSON" | jq -r '[.labels[].name] | join(", ")')"

if ! printf '%s' "$JSON" | jq -e '.labels[] | select(.name == "needs refinement")' >/dev/null; then
  echo "issue #$NUM does not carry 'needs refinement' — nothing to refine" >&2
  exit 1
fi

if printf '%s' "$JSON" | jq -e '.labels[] | select(.name == "epic")' >/dev/null; then
  IS_EPIC="yes"
else
  IS_EPIC="no"
fi

# Suggested branch type from labels/title (feat is the default). Only meaningful for non-Epics.
LOWER_TITLE="$(printf '%s' "$TITLE" | tr '[:upper:]' '[:lower:]')"
if printf '%s' "$JSON" | jq -e '.labels[] | select(.name == "bug")' >/dev/null; then
  BRANCH_TYPE="fix"
elif printf '%s' "$LOWER_TITLE" | grep -q "spike"; then
  BRANCH_TYPE="spike"
elif printf '%s' "$LOWER_TITLE" | grep -Eq "doc|readme"; then
  BRANCH_TYPE="docs"
else
  BRANCH_TYPE="feat"
fi

SLUG="$(printf '%s' "$LOWER_TITLE" \
  | sed -E 's/[^a-z0-9 ]+//g; s/[[:space:]]+/-/g; s/-+/-/g; s/^-//; s/-$//' \
  | cut -d- -f1-6)"

echo "NUMBER=$NUM"
echo "STATE=$STATE"
echo "IS_EPIC=$IS_EPIC"
echo "LABELS=$LABELS"
echo "SUGGESTED_BRANCH=$BRANCH_TYPE/$SLUG"
echo "URL=$URL"
echo "TITLE=$TITLE"
echo "----- BODY -----"
printf '%s\n' "$JSON" | jq -r '.body'
