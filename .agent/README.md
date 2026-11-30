# Agent Config

This directory contains the portable, public part of the agent setup. It is
tracked by the dotfiles repo as `.agent/` and materializes as `~/.agent/` after
running the dotfiles installer.

The goal is to keep coding-agent configuration agent-neutral where possible,
while letting Claude Code, Codex, and future agents link into the same shared
bootstrap.

## Layout

```text
~/.agent/
├── AGENTS.md                    # shared global bootstrap
├── README.md                    # this file
├── claude/
│   ├── hooks/
│   │   ├── session-start.sh
│   │   └── session-stop.sh
│   └── settings.json            # Claude-specific hooks and permissions
├── codex/
│   ├── hooks/
│   │   ├── session-start-private.sh
│   │   ├── session-start.sh
│   │   └── session-stop.sh
│   └── hooks.json               # Codex-specific hook registration
├── profiles/
│   └── default.md               # portable personal defaults
└── scripts/
    ├── agent-doctor             # verifies links and required vault files
    └── install-agent-config     # installs links into agent-specific paths
```

Runtime-only symlinks such as `~/.agent/default.md`, `~/.agent/profile.md`, and
private profile links under `~/.agent/profiles/` are intentionally ignored by
git.

## Source Of Truth

- Public, portable bootstrap files live in this dotfiles-managed `.agent/`
  directory.
- Shared agent protocol, workflows, and skills live in the private Obsidian
  vault under `~/vault/agent-sync/`.
- Project state lives in the private Obsidian vault under
  `~/vault/reflection/projects/`.
- Machine-specific profiles live outside the public dotfiles repo. The
  installer can link them from `~/vault/reflection/agent/`.

## Installed Links

`~/.agent/scripts/install-agent-config` creates these links:

```text
~/.claude/CLAUDE.md              -> ~/.agent/AGENTS.md
~/.codex/AGENTS.md               -> ~/.agent/AGENTS.md
~/AGENTS.md                      -> ~/.agent/AGENTS.md
~/.config/opencode/AGENTS.md     -> ~/.agent/AGENTS.md
~/.agent/default.md              -> ~/.agent/profiles/default.md
~/.agent/profile.md              -> ~/.agent/profiles/{profile}.md
~/.claude/settings.json          -> ~/.agent/claude/settings.json
~/.claude/hooks/session-start.sh -> ~/.agent/claude/hooks/session-start.sh
~/.claude/hooks/session-stop.sh  -> ~/.agent/claude/hooks/session-stop.sh
~/.codex/hooks.json              -> ~/.agent/codex/hooks.json
~/.codex/hooks/session-start-private.sh -> ~/.agent/codex/hooks/session-start-private.sh
~/.codex/hooks/session-start.sh  -> ~/.agent/codex/hooks/session-start.sh
~/.codex/hooks/session-stop.sh   -> ~/.agent/codex/hooks/session-stop.sh
~/.claude/commands/*.md          -> ~/vault/agent-sync/workflows/*.md
~/.config/opencode/commands/*.md -> ~/vault/agent-sync/workflows/*.md
~/.claude/skills/*               -> ~/vault/agent-sync/skills/*
~/.codex/skills/*                -> ~/vault/agent-sync/skills/*
```

Claude and Codex therefore share the same global bootstrap, the same vault
protocol, and the same portable vault skills.

OpenCode gets the same bootstrap and the vault workflows as commands. It has no
skills link of its own because it already reads skills from `~/.claude/skills`.
It has no hook links because its hooks are TypeScript plugins, not shell
scripts.

## Profiles

There are two profile layers:

1. `~/.agent/default.md` points at `~/.agent/profiles/default.md`. This file is
   portable and safe for public dotfiles.
2. `~/.agent/profile.md` points at the selected machine profile. This may be a
   private vault-backed profile with local repo paths, worktree names,
   infrastructure notes, command preferences, or machine-specific gotchas.

Profile selection order in `install-agent-config`:

1. `AGENT_PROFILE`, if set.
2. First positional argument, if passed.
3. First line of `~/vault/reflection/agent/default-profile`, if present.
4. `default`.

If the selected profile does not exist under `~/.agent/profiles/`, the installer
checks for `~/vault/reflection/agent/{profile}.md` and creates a symlink into
`~/.agent/profiles/`.

## Private Hooks

Hooks with employer- or machine-specific content live outside the public
dotfiles repo, following the same split as profiles. The public
`codex/hooks/session-start-private.sh` dispatcher runs every executable in
`~/vault/reflection/agent/codex/hooks/session-start/`, in order. On machines
without a vault or without private hooks it exits quietly.

Shell config follows the same pattern. `~/.bashrc` sources
`~/vault/reflection/agent/bash/env.sh` before its interactive check, so
non-interactive shells get it too, and `~/.bash_aliases` sources
`~/vault/reflection/agent/bash/aliases.sh`. Both are skipped when absent.

## Install

On a machine with the dotfiles repo and vault synced:

```bash
~/.agent/scripts/install-agent-config
```

To force a profile:

```bash
AGENT_PROFILE=my-machine ~/.agent/scripts/install-agent-config
```

or:

```bash
~/.agent/scripts/install-agent-config my-machine
```

The root dotfiles installer also calls this automatically after checking out the
dotfiles, as long as `~/vault/agent-sync` is present.

## Verify

Run:

```bash
~/.agent/scripts/agent-doctor
```

This checks that required vault files exist, Claude, Codex and OpenCode links
point to the expected targets, and the hook and helper scripts are executable.

## New Machine Flow

1. Clone the dotfiles repo.
2. Sync the Obsidian vault to `~/vault`.
3. If the machine needs a private profile, create
   `~/vault/reflection/agent/{profile}.md` and set
   `~/vault/reflection/agent/default-profile` to that profile name.
4. Run `~/dotfiles/install-dotfiles.sh`.
5. Run `~/.agent/scripts/agent-doctor`.
