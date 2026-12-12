#!/usr/bin/env bash
set -euo pipefail
source_dir="$(cd "$(dirname "$0")/.." && pwd)"
name=claude
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
repo="$tmp/target"
base="$repo/.$name"
manifest="$base/.template-manifest"
prefix=agents
[[ "$name" == claude ]] || prefix=.codex/agents
mkdir -p "$repo/.git" "$base/agents/empty" "$tmp/outside"
echo keep >"$tmp/outside/file"
echo keep >"$base/owned"
echo old >"$base/agents/old"
ln -s "$tmp/outside" "$base/agents/link"
ln -s "$tmp/outside/file" "$base/agents/leaf"
sync_fixture() {
  bash "$source_dir/sync-$name-config.sh" --yes "$@" "$tmp" target >"$tmp/log" 2>&1
}
reject() {
  sync_fixture "$@" || true
  grep -q 'Unsafe template manifest' "$tmp/log" || { cat "$tmp/log"; exit 1; }
  [[ -f "$base/agents/old" && -f "$base/owned" && -f "$tmp/outside/file" ]]
  [[ -L "$base/agents/leaf" ]]
  ! compgen -G "$repo/.$name.backup.*" >/dev/null || exit 1
}
for bad in owned "$prefix/../owned" "$prefix/./old" "$prefix//old" "$prefix/link/file" "$prefix/leaf" "$tmp/outside/file" "$prefix"; do
  printf '%s\n' "$prefix/old" "$bad" >"$manifest"
  reject
done
printf '%s/old\0\n' "$prefix" >"$manifest"
reject --no-backup
mv "$manifest" "$tmp/other"
ln -s "$tmp/other" "$manifest"
reject --dry-run
unlink "$manifest"
mv "$base" "$tmp/moved"
ln -s "$tmp/moved" "$base"
reject --no-backup
unlink "$base"
mv "$tmp/moved" "$base"
printf '%s\n' "$prefix/old" >"$manifest"
sync_fixture
[[ ! -e "$base/agents/old" && -d "$base/agents/empty" ]]
grep -qx old "$repo/.$name.backup."*/"$prefix/old"
echo "$name manifest containment passed"
