#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
repo="$tmp/targets/demo"
mkdir -p "$repo/.git" "$tmp/packs"/{first,second,empty}
cp "$root/sync-claude-config.sh" "$tmp/"
cp -a "$root/core" "$tmp/"
echo '{"mcpServers":{"shared":{"args":["old"],"env":{"path":"@TARGET_REPO@"}},"gone":{"command":"gone"}}}' >"$tmp/packs/first/.mcp.json"
echo '{"mcpServers":{"shared":{"args":["a","a","b"]}}}' >"$tmp/packs/second/.mcp.json"
echo '{"extra":true,"mcpServers":{"shared":{"args":["legacy"]},"mine":{"args":["x","x"]}}}' >"$repo/.mcp.json"
fixture_sync() {
  bash "$tmp/sync-claude-config.sh" --yes --no-backup "$@" "$tmp/targets" demo
}
fixture_sync --pack first --pack second
jq -e --arg repo "$repo" '.mcpServers.shared == {args:["a","a","b"],env:{path:$repo}} and .mcpServers.gone.command == "gone"' "$repo/.mcp.json"
cp -a "$repo" "$tmp/before"
fixture_sync --dry-run --pack second >"$tmp/report"
grep -F '~ .mcp.json' "$tmp/report"
diff -r "$tmp/before" "$repo"
fixture_sync --pack second
jq -e '.mcpServers | keys == ["mine","shared"]' "$repo/.mcp.json"
fixture_sync --pack empty
jq -e '. == {extra:true,mcpServers:{mine:{args:["x","x"]}}}' "$repo/.mcp.json"
cp -a "$repo" "$tmp/after"
fixture_sync --pack empty
diff -r "$tmp/after" "$repo"
