# Global Agent Bootstrap

This file is the shared global bootstrap for coding agents. It is intended to be
symlinked into agent-specific locations, for example:

- Claude Code: `~/.claude/CLAUDE.md`
- Codex: `~/.codex/AGENTS.md` and `~/AGENTS.md`

## Startup

Read `~/vault/agent-sync/protocol/session.md` before beginning a meaningful work
session.

Then read `~/.agent/default.md` if it exists, followed by
`~/.agent/profile.md` if it exists. The default profile contains portable personal
preferences. The machine profile may add local repo, worktree, command,
permission, or infrastructure details. It overrides the shared vault protocol
only for machine-local tool and repo details.

## Source Of Truth

- Shared project workflow lives in `~/vault/agent-sync/protocol/`.
- Shared project state lives in `~/vault/reflection/projects/`.
- Shared workflows live in `~/vault/agent-sync/workflows/`.
- Portable skills live in `~/vault/agent-sync/skills/`.
- Portable personal defaults live in `~/.agent/default.md`.
- Machine-specific instructions live in `~/.agent/profile.md`.

Do not infer the active project from the repo name. Follow the vault session
opener protocol.
