#!/usr/bin/env bash
set -euo pipefail

VAULT="${AGENT_VAULT:-$HOME/vault}"
PROTOCOL="$VAULT/agent-sync/protocol/session.md"
INDEX="$VAULT/reflection/context/project-index.md"

echo "=== Session starting ==="
echo "Obsidian vault: $VAULT"
echo "Shared protocol: $PROTOCOL"

if [ -f "$INDEX" ]; then
  echo "Active projects:"
  echo "---"
  cat "$INDEX"
  echo "---"
fi

echo "INSTRUCTION: Run the session opener ritual now."
echo "Read $PROTOCOL, then ask the user which project they are working on."
echo "CRITICAL: Present every non-Done project from the index as a numbered list."
echo "Do not proceed with project work until the user has chosen."
