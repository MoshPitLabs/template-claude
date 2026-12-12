#!/usr/bin/env bash
set -euo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
compgen -G "$dir/../config/verify-gate.*.conf" >/dev/null || exit 0
exec python3 -I "$dir/verification.py" record
