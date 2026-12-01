#!/usr/bin/env bash
# Run by sync-claude-config.sh after syncing this pack into a repository: prints follow-up warnings.
# Usage: sync-check.sh <repo-path>
repo=$1
name=$(basename "$repo")
if [[ ! -f "$repo/.claude/local/twitch.toml" ]]; then
  echo "$name has no .claude/local/twitch.toml; record the extension client ID, version, views, allowlists and EBS location there, never secrets (template: .claude/skills/twitch-api-lookups/references/local-twitch-template.toml)"
fi
if ! compgen -G "$repo/package.json" >/dev/null && ! compgen -G "$repo/*/package.json" >/dev/null; then
  echo "$name has no package.json at the top level or one folder down; record the frontend and EBS build, lint and test commands in .claude/local/twitch.toml"
fi
if [[ -d "$repo/.git" ]]; then
  for envfile in "$repo/.env" "$repo"/*/.env; do
    [[ -f "$envfile" ]] || continue
    rel=${envfile#"$repo/"}
    if ! git -C "$repo" check-ignore -q "$rel"; then
      echo "$name has $rel that git does not ignore; the extension secret must never be committed"
    fi
  done
fi
