#!/usr/bin/env bash
# Run by sync-claude-config.sh after syncing this pack into a repository: prints follow-up warnings.
# Usage: sync-check.sh <repo-path>
repo=$1
name=$(basename "$repo")
pin="$repo/.claude/local/eve.toml"
if [[ ! -f "$pin" ]]; then
  echo "$name has no .claude/local/eve.toml; record the client ID, callback URL, scopes, compatibility date and User-Agent there (template: .claude/skills/eve-api-lookups/references/local-eve-template.toml)"
elif grep -qiE '^[[:space:]]*(client_secret|secret|refresh_token|access_token)[[:space:]]*=' "$pin"; then
  echo "$name: .claude/local/eve.toml holds a secret or token key; move it to the secret store the app uses and keep only its location in the pin"
fi
if [[ -d "$repo/.git" ]] && [[ -f "$repo/.env" ]] && ! git -C "$repo" check-ignore -q .env; then
  echo "$name has a .env file that git does not ignore; add it to .gitignore before it is committed with the SSO client secret"
fi
