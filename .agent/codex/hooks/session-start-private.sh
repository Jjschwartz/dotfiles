#!/usr/bin/env bash
# Runs private SessionStart hooks kept outside the public dotfiles repo.
# Executables in ~/.agent/private/codex/hooks/session-start run in order;
# ~/.agent/private links to this machine's private vault directory. Machines without a
# vault or without private hooks exit quietly.
set -euo pipefail

HOOK_DIR="$HOME/.agent/private/codex/hooks/session-start"

[ -d "$HOOK_DIR" ] || exit 0

for hook in "$HOOK_DIR"/*; do
  if [ -x "$hook" ]; then
    "$hook"
  fi
done
