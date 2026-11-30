# ~/.config/zsh/env.zsh: sourced from ~/.zshenv, so every zsh reads it: login,
# interactive, and the non-interactive `zsh -c` shells that Claude Code and
# other agents run. Tracked in dotfiles; ~/.zshenv itself is machine-owned
# (dev-VM provisioning writes into it) and only holds the line sourcing this.
# Keep it quiet and fast.

# Ubuntu's /etc/zsh/zshrc runs a plain compinit unless this is set. rc.zsh
# runs its own, cached and without the insecure-directory prompt.
skip_global_compinit=1

# The environment shared with bash (PATH, EDITOR, TMUX_TMPDIR, private env).
[[ -r $HOME/.config/shell/env.sh ]] && emulate sh -c '. "$HOME/.config/shell/env.sh"'
