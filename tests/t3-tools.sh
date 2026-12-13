#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT

for variant in default combined; do
  args=()
  if [[ $variant == combined ]]; then args=(--pack arma --pack linear); fi
  bash "$root/sync-claude-config.sh" "${args[@]}" --render "$fixture/$variant"
  agents="$fixture/$variant/.claude/agents"
  test -f "$agents/team-lead.md"
  for agent in "$agents"/*.md; do
    awk '/^---$/ { if (++n == 2) exit } /^tools:/ { tools=1; next }
         /^[^ ]/ { tools=0 }
         tools && $0 == "  - mcp__t3-code__*" { found=1 }
         END { exit !found }' "$agent" || {
      echo "Missing T3 Code wildcard in $agent" >&2
      exit 1
    }
  done
done
