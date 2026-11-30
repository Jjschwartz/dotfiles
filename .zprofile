# ~/.zprofile: login zsh shells (terminals, SSH, tmux panes, `zsh -l`).
# Runs after ~/.zshenv and before ~/.zshrc. Tracked in dotfiles and the same on
# every device. Non-login shells, such as the `zsh -c` shells Claude Code runs,
# never read this file, so anything they need belongs in ~/.config/shell/env.sh.

# zsh skips /etc/profile. On Linux it sets the locale fix, CUDA, /snap/bin, TLS
# bundles and NCCL through /etc/profile.d, and bash login shells read it, so do
# the same. (macOS zsh runs its own /etc/zprofile before this file.)
if [[ $OSTYPE == linux* && -r /etc/profile ]]; then
    emulate sh -c '. /etc/profile'
fi

# /etc/profile (Linux) and path_helper in /etc/zprofile (macOS) put system
# directories first, and /etc/profile.d can set variables the private env
# unsets. Apply the shared env again so it wins.
[[ -r $HOME/.config/shell/env.sh ]] && emulate sh -c '. "$HOME/.config/shell/env.sh"'
