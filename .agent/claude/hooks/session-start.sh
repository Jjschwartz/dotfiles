#!/usr/bin/env bash
set -euo pipefail

VAULT="${AGENT_VAULT:-$HOME/vault}"
PROTOCOL="$VAULT/agent-sync/protocol/session.md"
PROFILE_MD="$HOME/.agent/profile.md"

ROOT="reflection"
if [ -f "$PROFILE_MD" ]; then
  root="$(sed -n 's/^[[:space:]]*`\{0,1\}default_project_root:[[:space:]]*\([A-Za-z_-]*\).*/\1/p' "$PROFILE_MD" | head -n 1)"
  case "$root" in
    reflection | life) ROOT="$root" ;;
  esac
fi
INDEX="$VAULT/$ROOT/context/project-index.md"

echo "=== Session starting ==="
echo "Obsidian vault: $VAULT"
echo "Shared protocol: $PROTOCOL"
echo "Default project root: $ROOT"

if [ -f "$INDEX" ]; then
  echo "Active $ROOT projects:"
  echo "---"
  cat "$INDEX"
  echo "---"
fi

echo "INSTRUCTION: Run the session opener ritual now."
echo "Read $PROTOCOL, then ask the user which project they are working on."
echo "CRITICAL: Present every non-Done, non-Archived project from the $ROOT index as a numbered list,"
echo "with the option to switch to the other project root."
echo "Do not proceed with project work until the user has chosen."
