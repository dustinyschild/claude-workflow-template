#!/usr/bin/env bash
# mark-ready.sh <PR#>
# Marks a draft PR ready for review. Never merges.
set -euo pipefail

PR="${1:-}"
if [ -z "$PR" ]; then
  echo "usage: mark-ready.sh <PR#>" >&2
  exit 2
fi

gh pr ready "$PR"
