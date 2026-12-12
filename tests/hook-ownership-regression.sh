#!/usr/bin/env bash
name=claude
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
mkdir -p "$HOME" "$tmp/repo/.git"
dir="$tmp/repo/.$name"
file="$dir/hooks.json"
[[ "$name" != claude ]] || file="$dir/settings.json"
install_pack() {
  bash "$root/sync-$name-config.sh" --no-backup --pack "$1" "$tmp" repo </dev/null
}
for mode in tracked legacy; do
  mkdir -p "$dir"
  jq -n --arg cmd "./.$name/hooks/first.sh" '{hooks:{Stop:[{hooks:[{type:"command",command:$cmd}]}]}}' >"$file"
  install_pack arma
  [[ "$mode" != legacy ]] || rm "$dir/.template-hooks.json"
  jq --arg cmd "./.$name/hooks/custom.sh" '
    .custom = true
    | .hooks.PreToolUse |= map(if any(.hooks[]; .command | contains("wb-launch-guard"))
      then .hooks += [{type:"command",command:$cmd}] else . end)
    | .hooks.SessionStart = [{hooks:[{type:"prompt",prompt:"keep"}]}]
  ' "$file" >"$tmp/input"
  mv "$tmp/input" "$file"
  install_pack linear
  jq -e --arg cmd "./.$name/hooks/custom.sh" '
    .custom and (.hooks.Stop[0].hooks[0].command | endswith("/first.sh")) and .hooks.SessionStart[0].hooks[0].prompt == "keep"
    and ([.hooks.PreToolUse[].hooks[].command] |
      (map(select(. == $cmd)) | length == 1) and
      (map(select(contains("role-guard"))) | length == 1) and
      all(.[]; contains("wb-launch-guard") | not))
  ' "$file"
  cp "$file" "$tmp/expected"
  install_pack linear
  cmp "$file" "$tmp/expected"
  # Start the next migration case with a clean fixture.
  rm -rf "$dir"
done
