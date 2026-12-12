#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
cd "$fixture"
mkdir -p .claude/hooks
cp "$root"/core/hooks/*.sh .claude/hooks/
export CLAUDE_PROJECT_DIR="$fixture"

check() {
  local expected=$1 command=$2 role=${3:-scout} result
  result=$(jq -n --arg cwd "$PWD" --arg cmd "$command" --arg role "$role" \
    '{cwd:$cwd,agent_type:$role,tool_name:"Bash",tool_input:{command:$cmd}}' |
    bash .claude/hooks/role-guard.sh)
  if [[ "$expected" == deny ]]; then
    jq -e '.hookSpecificOutput.permissionDecision == "deny"' <<<"${result:-null}" >/dev/null || {
      echo "Expected denial for $command" >&2; exit 1;
    }
  elif [[ -n "$result" ]]; then
    echo "Unexpected denial for $command: $result" >&2; exit 1
  fi
}

for cmd in 'git branch' 'git branch --show-current' 'git branch -avv' \
  "git branch --list 'feature/*'" 'git branch -r --contains HEAD' \
  'git branch --merged' 'git branch --no-merged origin/main' \
  'git branch --sort=-committerdate --format="%(refname:short)"' \
  'git status && git branch -a | grep "a|b"' 'git log -1'; do
  check allow "$cmd"
done
for cmd in 'git branch topic' 'git branch "topic"' 'git branch -D old' \
  'git branch -m old new' 'git branch -c copy' 'git branch --edit-description' \
  'git branch --unset-upstream' 'git branch --set-upstream-to=origin/main' \
  'git branch --list "-D" old' 'git branch --list "$option"' \
  'git branch --list "-D"a' 'git branch --list --delete old' 'git branch -avD old' 'git branch -- topic' 'git status && git branch -f topic'; do
  check deny "$cmd"
done
check deny 'git branch topic' team-lead
check deny 'git branch topic' staff-engineer
check allow 'git branch topic' senior-engineer
