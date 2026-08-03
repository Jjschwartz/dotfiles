#!/usr/bin/env bash
# Runs private SessionStart hooks kept outside the public dotfiles repo.
# Executables in the vault hook directory run in order. Machines without a
# vault or without private hooks exit quietly.
set -euo pipefail

VAULT="${AGENT_VAULT:-$HOME/vault}"
HOOK_DIR="$VAULT/reflection/agent/codex/hooks/session-start"

[ -d "$HOOK_DIR" ] || exit 0

for hook in "$HOOK_DIR"/*; do
  if [ -x "$hook" ]; then
    "$hook"
  fi
done
