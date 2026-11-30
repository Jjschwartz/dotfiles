# ~/.config/shell/env.sh: environment shared by bash and zsh (POSIX sh).
#
# Sourced by ~/.bashrc (before its interactive check) and by ~/.zshenv and
# ~/.zprofile (through `emulate sh -c`), so every shell gets it: login,
# interactive, and the non-interactive `$SHELL -c` shells that agents run.
# It runs for every shell, sometimes twice, so keep it quiet, fast and
# idempotent. Machine-specific settings go in the private env file below.

# ---- PATH ----
# Move a directory to the front of PATH (adding it if missing), if it exists.
# Moving, not just adding, matters: /etc/profile and macOS path_helper put
# system directories first, and login shells source this file again after them.
_shenv_path_front() {
    [ -d "$1" ] || return 0
    _shenv_p=":$PATH:"
    while :; do
        case "$_shenv_p" in
            *":$1:"*) _shenv_p="${_shenv_p%%":$1:"*}:${_shenv_p#*":$1:"}" ;;
            *) break ;;
        esac
    done
    _shenv_p="${_shenv_p#:}"
    _shenv_p="${_shenv_p%:}"
    PATH="$1${_shenv_p:+:$_shenv_p}"
    unset _shenv_p
}

# Homebrew (macOS). The PATH part of `brew shellenv`, without running brew.
if [ -x /opt/homebrew/bin/brew ]; then
    export HOMEBREW_PREFIX=/opt/homebrew
    export HOMEBREW_CELLAR=/opt/homebrew/Cellar
    export HOMEBREW_REPOSITORY=/opt/homebrew
    _shenv_path_front /opt/homebrew/sbin
    _shenv_path_front /opt/homebrew/bin
fi

# Last one added comes first: mise shims, then ~/.local/bin (native Claude
# Code, uv, mise), then cargo. Interactive shells also run `mise activate`,
# which puts the exact tool versions ahead of the shims.
_shenv_path_front "$HOME/.cargo/bin"
_shenv_path_front "$HOME/.local/bin"
_shenv_path_front "$HOME/.local/share/mise/shims"
export PATH
unset -f _shenv_path_front
# ---- END PATH ----

# ---- TMUX ----
# Keep tmux sockets out of /tmp, where systemd-tmpfiles age cleanup deletes them.
export TMUX_TMPDIR="$HOME/.tmux/tmp"
[ -d "$TMUX_TMPDIR" ] || mkdir -p "$TMUX_TMPDIR"
# ---- END TMUX ----

export EDITOR=nvim
export VISUAL=nvim

# ---- SSH AGENT ----
# Use the persistent ssh-agent run by the systemd user service, where there is
# one (Linux). macOS sets SSH_AUTH_SOCK itself, so leave it alone there.
# Daemons started over Tailscale SSH (e.g. the Claude remote server) have no
# XDG_RUNTIME_DIR, so fall back to the standard systemd path.
_shenv_rt="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ -S "$_shenv_rt/ssh-agent.socket" ]; then
    export SSH_AUTH_SOCK="$_shenv_rt/ssh-agent.socket"
fi
unset _shenv_rt
# ---- END SSH AGENT ----

# ---- PRIVATE ENV ----
# Employer- or machine-specific environment kept outside this repo.
[ -f "$HOME/vault/reflection/agent/bash/env.sh" ] && . "$HOME/vault/reflection/agent/bash/env.sh"
# ---- END PRIVATE ENV ----

# Leave a zero exit status for the shell that sourced this file.
:
