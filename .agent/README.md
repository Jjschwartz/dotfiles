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
├── antigravity/
│   ├── skills.json              # points Antigravity at ~/vault/agent-sync/skills
│   └── plugins/vault-agent/
│       ├── hooks.json           # registers SessionStart wrapper
│       ├── hooks/
│       │   └── session-start.sh # wraps claude/hooks/session-start.sh as protojson
│       ├── plugin.json
│       └── skills/*/SKILL.md    # thin wrappers for vault workflows
├── claude/
│   ├── hooks/
│   │   ├── session-start.sh
│   │   └── session-stop.sh
│   ├── settings.json            # Claude settings (work VM, the default)
│   └── settings.personal-mac.json  # Claude settings for the personal Mac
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
    ├── lib.sh                   # profile and settings lookup shared by both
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
- Project state lives in the private Obsidian vault under two project roots:
  `~/vault/reflection/projects/` (work) and `~/vault/life/projects/`
  (personal). A machine profile picks its default root with a line
  `default_project_root: life` (otherwise `reflection`).
- Machine-specific profiles live outside the public dotfiles repo, in
  `~/vault/reflection/agent/` (work machines) or `~/vault/life/agent/`
  (personal machines).

## Installed Links

`~/.agent/scripts/install-agent-config` creates these links:

```text
~/.claude/CLAUDE.md              -> ~/.agent/AGENTS.md
~/.codex/AGENTS.md               -> ~/.agent/AGENTS.md
~/AGENTS.md                      -> ~/.agent/AGENTS.md
~/.config/opencode/AGENTS.md     -> ~/.agent/AGENTS.md
~/.agent/default.md              -> ~/.agent/profiles/default.md
~/.agent/profile.md              -> ~/.agent/profiles/{profile}.md
~/.agent/private                 -> ~/vault/{reflection,life}/agent   (if the profile is private)
~/.claude/settings.json          -> ~/.agent/claude/settings[.{profile}].json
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
~/.gemini/config/skills.json     -> ~/.agent/antigravity/skills.json  (written directly if AGENT_VAULT != ~/vault)
~/.gemini/config/plugins/vault-agent/plugin.json     -> ~/.agent/antigravity/plugins/vault-agent/plugin.json
~/.gemini/config/plugins/vault-agent/hooks.json      -> ~/.agent/antigravity/plugins/vault-agent/hooks.json
~/.gemini/config/plugins/vault-agent/rules/AGENTS.md -> ~/.agent/AGENTS.md
~/.gemini/config/plugins/vault-agent/skills/*        -> ~/.agent/antigravity/plugins/vault-agent/skills/*
```

Claude and Codex therefore share the same global bootstrap, the same vault
protocol, and the same portable vault skills.

OpenCode gets the same bootstrap and the vault workflows as commands. It has no
skills link of its own because it already reads skills from `~/.claude/skills`.
It has no hook links because its hooks are TypeScript plugins, not shell
scripts.

Antigravity gets `~/.gemini/config/skills.json` pointing at
`~/vault/agent-sync/skills` (so existing and new vault skills load without
per-skill links) and a minimal `vault-agent` plugin that loads the shared
`AGENTS.md` globally, wraps the plain-Markdown vault workflows with the YAML
frontmatter Antigravity requires, and registers a `SessionStart` hook wrapper
around `claude/hooks/session-start.sh` (emitting Antigravity's protojson
format; no private or stop hooks).

## Profiles

There are two profile layers:

1. `~/.agent/default.md` points at `~/.agent/profiles/default.md`. This file is
   portable and safe for public dotfiles.
2. `~/.agent/profile.md` points at the selected machine profile. This may be a
   private vault-backed profile with local repo paths, worktree names,
   infrastructure notes, command preferences, or machine-specific gotchas.

Profile selection order (shared by `install-agent-config` and `agent-doctor`
through `scripts/lib.sh`):

1. `AGENT_PROFILE`, if set.
2. First positional argument, if passed.
3. `~/.agent/machine-profile`, if present. The installer writes this file, so
   each machine remembers its own profile. It is not tracked by git.
4. First line of `~/vault/reflection/agent/default-profile`, if present
   (legacy; the vault syncs to every machine, so this cannot differ per machine).
5. `default`.

The installer looks for `{profile}.md` in `~/vault/reflection/agent/`, then
`~/vault/life/agent/`. When it finds one, it links the profile into
`~/.agent/profiles/` and links `~/.agent/private` to that directory.

## Claude Settings

`~/.claude/settings.json` links to `claude/settings.{profile}.json` when that
file exists, and to `claude/settings.json` otherwise. The base file is the work
VM's settings; `settings.personal-mac.json` is the personal Mac's. Settings
files stay public, so keep employer details out of new ones.

## Private Hooks

Hooks with employer- or machine-specific content live outside the public
dotfiles repo, following the same split as profiles. The public
`codex/hooks/session-start-private.sh` dispatcher runs every executable in
`~/.agent/private/codex/hooks/session-start/`, in order. On machines
without a vault or without private hooks it exits quietly.

Shell config follows the same pattern. `.config/shell/env.sh` sources
`~/.agent/private/bash/env.sh`, and `.config/shell/aliases.sh` sources
`~/.agent/private/bash/aliases.sh`, for both bash and zsh. Both are skipped
when absent, so a machine only loads its own private shell files.

Obsidian Sync skips non-Markdown files unless "Sync all other types" is
enabled. Turn it on if private hooks and shell scripts should sync between
machines.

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

This checks that required vault files exist, Claude, Codex, OpenCode and
Antigravity links point to the expected targets, `~/.agent/machine-profile` and
`~/.agent/private` match the profile, and the hook and helper scripts are
executable.

## New Machine Flow

1. Clone the dotfiles repo.
2. Sync the Obsidian vault to `~/vault`.
3. If the machine needs a private profile, create
   `~/vault/reflection/agent/{profile}.md` (work) or
   `~/vault/life/agent/{profile}.md` (personal). Optionally add
   `claude/settings.{profile}.json` here.
4. Run `AGENT_PROFILE={profile} ~/dotfiles/install-dotfiles.sh`, or run
   `~/.agent/scripts/install-agent-config {profile}` after it. Later runs
   reuse the profile from `~/.agent/machine-profile`.
5. Run `~/.agent/scripts/agent-doctor`.
