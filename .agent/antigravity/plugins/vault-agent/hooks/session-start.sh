#!/usr/bin/env bash
set -euo pipefail

output="$("$HOME/.agent/claude/hooks/session-start.sh")"
[ -n "$output" ] || { printf '{}\n'; exit 0; }

printf '%s' "$output" | python3 -c '
import json, sys
print(json.dumps({
    "injectSteps": [
        {"systemMessage": {"systemMessage": sys.stdin.read()}}
    ]
}))
'
