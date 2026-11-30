# ~/.bashrc: bash config. The environment and aliases shared with zsh live in
# ~/.config/shell/ (env.sh and aliases.sh); this file keeps the bash-only parts.

# ---- SHARED ENV ----
# PATH, TMUX_TMPDIR, EDITOR, the ssh-agent socket and the private env. Sourced
# before the interactive check so non-interactive (agent) shells get it too.
[ -f "$HOME/.config/shell/env.sh" ] && . "$HOME/.config/shell/env.sh"
# ---- END SHARED ENV ----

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

[ -f "$HOME/.config/shell/aliases.sh" ] && . "$HOME/.config/shell/aliases.sh"

# Setup direnv hook
# See: https://direnv.net/docs/hook.html
command -v direnv &>/dev/null && eval "$(direnv hook bash)"

# ---- GCLOUD ---
# gcloud comes from the google-cloud-cli snap (/snap/bin is on the system PATH).
if [ -f /snap/google-cloud-cli/current/completion.bash.inc ]; then
    source /snap/google-cloud-cli/current/completion.bash.inc
fi
# ---- GCLOUD ---

# Colorize prompt (simple version)
# For basic colored prompt:
export PS1="\[\033[36m\]\u \W \\$ \[\033[0m\]"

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
command -v starship &>/dev/null && eval "$(starship init bash)"
# ---- END Starship ----

# ---- BASH COMPLETION ----
# MacOS: `brew install bash-completion@2
# linux: `sudo apt install bash-completion`
# Conditionals are to handle cross-platform (linux vs macos)
if [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
elif [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
elif [ -n "${HOMEBREW_PREFIX:-}" ] && [ -f "$HOMEBREW_PREFIX/share/bash-completion/bash_completion" ]; then
    . "$HOMEBREW_PREFIX/share/bash-completion/bash_completion"
fi
# ---- END BASH COMPLETION ----

# ---- UV ----
# Bash completion for uv (the uvrun/uvrunx helpers are in aliases.sh)
if command -v uv &>/dev/null; then
    eval "$(uv generate-shell-completion bash)"
    eval "$(uvx --generate-shell-completion bash)"
fi
# ---- END UV ----

# ---- MISE ----
# Activates tool versions pinned by the nearest mise.toml (e.g. olympus repo).
if command -v mise &>/dev/null; then
    eval "$(mise activate bash)"
fi
# ---- END MISE ----
