# This is a mix of my own local .bashrc and the one generated via the ansible script

# ---- TMUX ----
# Keep tmux sockets out of /tmp, where systemd-tmpfiles age cleanup deletes
# them. Set before the interactive check so non-interactive shells match.
export TMUX_TMPDIR="$HOME/.tmux/tmp"
[ -d "$TMUX_TMPDIR" ] || mkdir -p "$TMUX_TMPDIR"
# ---- END TMUX ----

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# Homebrew - setup PATH and other env vars
# Includes adding updated bash version
if [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Setup direnv hook
# See: https://direnv.net/docs/hook.html
eval "$(direnv hook bash)"

# ---- GCLOUD ---
# Google cloud sdk (if available)
if [ -f $HOME/google-cloud-sdk/bin ]; then
    export PATH=$PATH:$HOME/google-cloud-sdk/bin
fi

# gcloud completions
# linux: look in snap dirs
if [ -f /snap/google-cloud-cli/current/completion.bash.inc ]; then
    source /snap/google-cloud-cli/current/completion.bash.inc
fi

if [ -f /snap/google-cloud-sdk/current/path.bash.inc ]; then
    source /snap/google-cloud-sdk/current/path.bash.inc
fi
# ---- GCLOUD ---

# Colorize prompt (simple version)
# For basic colored prompt:
export PS1="\[\033[36m\]\u \W \\$ \[\033[0m\]"

# ---- NVM (disabled 2026-07-14) -----
# nvm was a second Node manager that conflicted with mise (which pins Node per
# the nearest mise.toml, e.g. the Olympus repo). Having both meant Codex kept
# drifting between Node installs. Node is now managed solely by mise; the ~/.nvm
# directory is left on disk so this can be re-enabled by uncommenting.
# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
#
# load-nvmrc() {
#   local nvmrc_path nvmrc_node_version
#   nvmrc_path="$(nvm_find_nvmrc)"
#
#   if [ -n "$nvmrc_path" ]; then
#     nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")
#
#     if [ "$nvmrc_node_version" = "N/A" ]; then
#       nvm install
#     elif [ "$nvmrc_node_version" != "$(nvm version)" ]; then
#       nvm use
#     fi
#   elif [ -n "$(PWD=$OLDPWD nvm_find_nvmrc)" ] && [ "$(nvm version)" != "$(nvm version default)" ]; then
#     echo "Reverting to nvm default version"
#     nvm use default
#   fi
# }
#
# load-nvmrc
# ---- END NVM ----

# ---- FZF -----
# Set up fzf key bindings and fuzzy completion
[ -f ~/.fzf.bash ] && source ~/.fzf.bash
if fzf --bash &>/dev/null 2>&1; then
    eval "$(fzf --bash)"
elif [ -f /usr/share/doc/fzf/examples/key-bindings.bash ]; then
    source /usr/share/doc/fzf/examples/key-bindings.bash
fi
# ---- END FZF -----

# ---- Starship ----
# Installation:
# Linux: `curl -sS https://starship.rs/install.sh | sh`
# MacOS: `brew install starship`
eval "$(starship init bash)"
# ---- END Starship ----

# ---- BASH COMPLETION ----
# MacOS: `brew install bash-completion@2
# linux: `sudo apt install bash-completion`
# Conditionals are to handle cross-platform (linux vs macos)
if [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
elif [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
elif [ -f $(brew --prefix 2>/dev/null)/share/bash-completion/bash_completion ]; then
    . $(brew --prefix)/share/bash-completion/bash_completion
fi
# ---- END BASH COMPLETION ----

# ---- PATH ----
export PATH="$HOME/.local/bin:$PATH"
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
# ---- END PATH ----

# ---- UV ----
# NOTE: needs to be placed after PATH update so uv can be found
# Bash completion for uv
if command -v uv &>/dev/null; then
    eval "$(uv generate-shell-completion bash)"
    eval "$(uvx --generate-shell-completion bash)"
fi

# Helper functions
function uvrun() {
    uv run "$@"
}

function uvrunx() {
    uvx "$@"
}
# ---- END UV ----

# ---- MISE ----
# Activates tool versions pinned by the nearest mise.toml (e.g. olympus repo).
if [ -x "$HOME/.local/bin/mise" ]; then
    eval "$($HOME/.local/bin/mise activate bash)"
fi
# ---- END MISE ----

export PATH=$PATH:"/home/jonathon/.temporalio/bin"
export PATH=/usr/local/go/bin:$HOME/go/bin:$PATH

# ---- SSH AGENT ----
# Point to the persistent ssh-agent run by the systemd user service.
# (Does not start a new agent — just sets the socket path.)
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
# ---- END SSH AGENT ----

. "$HOME/.cargo/env"
