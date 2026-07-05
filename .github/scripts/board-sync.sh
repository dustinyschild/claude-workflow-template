#!/usr/bin/env bash
# board-sync.sh
# Sets the project board's Status field for the issue/PR that triggered this GitHub Actions run.
# Reads the event payload from $GITHUB_EVENT_PATH / $GITHUB_EVENT_NAME (standard Actions env).
# Requires `gh` authenticated (via GH_TOKEN) with a token that has Projects read/write access —
# the default GITHUB_TOKEN does not grant that for a user-owned project.
#
# This only covers what the board's native Workflows panel can't do on its own:
#   - epic/icebox/wontfix label -> swimlane (native "item added" only sets one default status)
#   - Ready vs In progress, decided by whether the draft PR has any diff from its base yet
#   - In review, on PR marked ready for review (no native trigger for this exists)
#   - closed issue -> Done, unless wontfix (Did Not Implement) or icebox (leave at Ice Box)
# Backlog-on-item-added and PR-merged-> Done stay on the native Workflows panel (see docs/board-workflow.md).
#
# Config comes from env vars (set in .github/workflows/board-sync.yml from repo variables/secrets) —
# see README.md#github-project-board-integration for how to obtain these values for a new project.
set -euo pipefail

PROJECT_OWNER="${PROJECT_OWNER:?PROJECT_OWNER not set — see README.md#github-project-board-integration}"
PROJECT_NUMBER="${PROJECT_NUMBER:?PROJECT_NUMBER not set}"
PROJECT_ID="${PROJECT_ID:?PROJECT_ID not set}"
STATUS_FIELD_ID="${STATUS_FIELD_ID:?STATUS_FIELD_ID not set}"

declare -A STATUS_OPTION=(
  ["Epics"]="${STATUS_OPTION_EPICS:?STATUS_OPTION_EPICS not set}"
  ["Backlog"]="${STATUS_OPTION_BACKLOG:?STATUS_OPTION_BACKLOG not set}"
  ["Ready"]="${STATUS_OPTION_READY:?STATUS_OPTION_READY not set}"
  ["In progress"]="${STATUS_OPTION_IN_PROGRESS:?STATUS_OPTION_IN_PROGRESS not set}"
  ["In review"]="${STATUS_OPTION_IN_REVIEW:?STATUS_OPTION_IN_REVIEW not set}"
  ["Done"]="${STATUS_OPTION_DONE:?STATUS_OPTION_DONE not set}"
  ["Ice Box"]="${STATUS_OPTION_ICE_BOX:?STATUS_OPTION_ICE_BOX not set}"
  ["Did Not Implement"]="${STATUS_OPTION_DID_NOT_IMPLEMENT:?STATUS_OPTION_DID_NOT_IMPLEMENT not set}"
)

set_status() {
  local content_url="$1" status_name="$2"
  local option_id="${STATUS_OPTION[$status_name]:-}"
  if [ -z "$option_id" ]; then
    echo "unknown status: $status_name" >&2
    exit 1
  fi
  local item_id
  item_id="$(gh project item-add "$PROJECT_NUMBER" --owner "$PROJECT_OWNER" --url "$content_url" --format json -q '.id')"
  gh project item-edit --id "$item_id" --project-id "$PROJECT_ID" --field-id "$STATUS_FIELD_ID" \
    --single-select-option-id "$option_id" >/dev/null
  echo "board-sync: $content_url -> $status_name"
}

# Given a labels JSON array, returns the swimlane implied by wontfix/icebox/epic — highest-priority
# match wins (an issue shouldn't carry more than one of these three in practice). Empty string if
# none apply, meaning "leave routing to the native default (Backlog)".
label_status() {
  local labels="$1"
  if printf '%s' "$labels" | jq -e '.[] | select(.name=="wontfix")' >/dev/null; then
    echo "Did Not Implement"
  elif printf '%s' "$labels" | jq -e '.[] | select(.name=="icebox")' >/dev/null; then
    echo "Ice Box"
  elif printf '%s' "$labels" | jq -e '.[] | select(.name=="epic")' >/dev/null; then
    echo "Epics"
  else
    echo ""
  fi
}

EVENT_NAME="${GITHUB_EVENT_NAME:?GITHUB_EVENT_NAME not set}"
EVENT_JSON="$(cat "${GITHUB_EVENT_PATH:?GITHUB_EVENT_PATH not set}")"

case "$EVENT_NAME" in
  issues)
    ACTION="$(printf '%s' "$EVENT_JSON" | jq -r '.action')"
    URL="$(printf '%s' "$EVENT_JSON" | jq -r '.issue.html_url')"
    LABELS="$(printf '%s' "$EVENT_JSON" | jq -c '.issue.labels')"

    case "$ACTION" in
      opened|labeled|reopened)
        STATUS="$(label_status "$LABELS")"
        if [ -n "$STATUS" ]; then
          set_status "$URL" "$STATUS"
        else
          echo "board-sync: no epic/icebox/wontfix label, leaving native default routing"
        fi
        ;;
      closed)
        if printf '%s' "$LABELS" | jq -e '.[] | select(.name=="wontfix")' >/dev/null; then
          set_status "$URL" "Did Not Implement"
        elif printf '%s' "$LABELS" | jq -e '.[] | select(.name=="icebox")' >/dev/null; then
          echo "board-sync: icebox issue closed — leaving at Ice Box"
        else
          set_status "$URL" "Done"
        fi
        ;;
      *)
        echo "board-sync: issues.$ACTION — no action"
        ;;
    esac
    ;;

  pull_request)
    ACTION="$(printf '%s' "$EVENT_JSON" | jq -r '.action')"
    URL="$(printf '%s' "$EVENT_JSON" | jq -r '.pull_request.html_url')"
    DRAFT="$(printf '%s' "$EVENT_JSON" | jq -r '.pull_request.draft')"

    case "$ACTION" in
      opened|reopened|synchronize|converted_to_draft)
        if [ "$DRAFT" = "true" ]; then
          BASE_SHA="$(printf '%s' "$EVENT_JSON" | jq -r '.pull_request.base.sha')"
          HEAD_SHA="$(printf '%s' "$EVENT_JSON" | jq -r '.pull_request.head.sha')"
          REPO="$(printf '%s' "$EVENT_JSON" | jq -r '.repository.full_name')"
          FILES_CHANGED="$(gh api "repos/${REPO}/compare/${BASE_SHA}...${HEAD_SHA}" -q '.files | length')"
          if [ "$FILES_CHANGED" -gt 0 ]; then
            set_status "$URL" "In progress"
          else
            set_status "$URL" "Ready"
          fi
        else
          # Opened/reopened not as a draft: it's ready for review from the start.
          set_status "$URL" "In review"
        fi
        ;;
      ready_for_review)
        set_status "$URL" "In review"
        ;;
      *)
        echo "board-sync: pull_request.$ACTION — no action"
        ;;
    esac
    ;;

  *)
    echo "board-sync: unhandled event $EVENT_NAME" >&2
    exit 1
    ;;
esac
