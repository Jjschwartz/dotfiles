# ~/.config/shell/aliases.sh: aliases and small functions shared by bash and zsh.
# Sourced by interactive shells only (~/.bashrc and ~/.config/zsh/rc.zsh).

# Force color output and group directories first
alias ls='ls --color=auto'
# List in long format with readable file sizes (KB, MB, GB)
alias ll='ls -lh'
# List all files, including hidden ones (dotfiles)
alias la='ls -A'
# The "everything" command: long format, human-readable, showing hidden files
alias lla='ls -larth'

# Git commands
# General utility aliases
alias gs="git status"
alias gd="git diff"
alias ga="git add"
alias gcm="git commit -m"
alias gsw="git switch"
alias gstashpull="git add .; git stash; git pull; git stash pop"

# GNU timeout on macOS (coreutils installs it as gtimeout). Linux has timeout.
command -v gtimeout >/dev/null 2>&1 && alias timeout="gtimeout"

# Alias for dotfiles bare repo
alias dotf='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree $HOME'

# ---- NVIM ----
alias vi='nvim'  # Use 'nvim' (Neovim) when typing 'vi'
alias vim='nvim'  # Use 'nvim' when typing 'vim'
# ---- END NVIM ----

alias gcslogin='gcloud auth login --update-adc'
alias claudey='claude --dangerously-skip-permissions'
alias codex-remote='codex --remote unix:// -C "$PWD"'
alias pythonolympus='./.venv/bin/python'

# ---- UV ----
uvrun() {
    uv run "$@"
}

uvrunx() {
    uvx "$@"
}
# ---- END UV ----

# ---- PRIVATE ----
# Employer- or machine-specific aliases kept outside this public repo.
[ -f "$HOME/vault/reflection/agent/bash/aliases.sh" ] && . "$HOME/vault/reflection/agent/bash/aliases.sh"
# ---- END PRIVATE ----
