#!/usr/bin/env bash
# Does this repo actually merge PRs tagged with the agent opt-in marker?
# Usage: ./agent-tagged-merge-rate.sh owner/repo [owner/repo ...]
# Requires: gh (authenticated), jq. ~1s per repo, core quota (not search).
set -euo pipefail
for R in "$@"; do
  OUT=$(gh api "repos/$R/pulls?state=closed&per_page=100" 2>/dev/null | jq -r '
    [.[] | select(.title | test("🤖"))] |
    "tagged=\(length) merged=\([.[] | select(.merged_at != null)] | length) last=\([.[] | select(.merged_at != null) | .merged_at] | max // "none")"' \
    || echo "tagged=? merged=? last=error")
  printf '%-45s %s\n' "$R" "$OUT"
done
