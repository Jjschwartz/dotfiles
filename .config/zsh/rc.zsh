# ~/.config/zsh/rc.zsh: interactive zsh config, sourced from ~/.zshrc.
# Tracked in dotfiles and the same on every device; ~/.zshrc itself is
# machine-owned (dev-VM provisioning writes into it) and only adds to this.
#
# Minimal on purpose: no framework, just starship, fzf, two plugins and a few
# defaults borrowed from Oh My Zsh. Claude Code snapshots this shell's aliases
# and functions, so it must print nothing and never prompt.

# ---- OPTIONS ----
setopt AUTO_CD               # type a directory name to cd into it
setopt INTERACTIVE_COMMENTS  # allow `# comments` in pasted commands
setopt NO_BEEP
# ---- END OPTIONS ----

# ---- HISTORY ----
HISTFILE=$HOME/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY        # save timestamps
setopt SHARE_HISTORY           # share history across open shells and tmux panes
setopt HIST_IGNORE_SPACE       # a leading space keeps a command out of history
setopt HIST_IGNORE_DUPS        # skip immediate repeats
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY             # show `!!` expansions before running them
# ---- END HISTORY ----

# ---- COMPLETION ----
# Homebrew's completions (macOS); apt packages install into the default fpath.
if [[ -n ${HOMEBREW_PREFIX:-} && -d $HOMEBREW_PREFIX/share/zsh/site-functions ]]; then
    fpath=($HOMEBREW_PREFIX/share/zsh/site-functions $fpath)
fi

# Cached compinit: rebuild the dump at most once a day, otherwise load it
# without re-scanning (-C). -i skips insecure directories instead of prompting.
() {
    setopt local_options extended_glob
    local dump=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION
    [[ -d ${dump:h} ]] || mkdir -p ${dump:h}
    autoload -Uz compinit
    if [[ -n $dump(#qN.mh-24) ]]; then
        compinit -C -d $dump
    else
        compinit -i -d $dump
    fi
}

zmodload zsh/complist
zstyle ':completion:*' menu select
# Case-insensitive, then partial-word and substring matching (as in Oh My Zsh).
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compcache
# ---- END COMPLETION ----

# ---- KEYS ----
bindkey -e  # emacs keys, as in bash

# Up and down search history for commands starting with what is typed so far.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
for _key in '^[[A' '^[OA' ${terminfo[kcuu1]-}; do bindkey $_key up-line-or-beginning-search; done
for _key in '^[[B' '^[OB' ${terminfo[kcud1]-}; do bindkey $_key down-line-or-beginning-search; done
unset _key

bindkey '^[[1;5C' forward-word   # Ctrl-Right
bindkey '^[[1;5D' backward-word  # Ctrl-Left
bindkey '^[[3~' delete-char      # Delete
bindkey '^[[H' beginning-of-line # Home
bindkey '^[[F' end-of-line       # End

# Ctrl-X Ctrl-E edits the command line in $EDITOR, as in bash.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line
# ---- END KEYS ----

# make less more friendly for non-text input files, see lesspipe(1)
[[ -x /usr/bin/lesspipe ]] && eval "$(SHELL=/bin/sh lesspipe)"

[[ -r $HOME/.config/shell/aliases.sh ]] && source $HOME/.config/shell/aliases.sh

# ---- TOOL HOOKS ----
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

# gcloud completion: the snap on Linux, the Homebrew cask on macOS.
for _f in /snap/google-cloud-cli/current/completion.zsh.inc \
          ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc}; do
    if [[ -r $_f ]]; then source $_f; break; fi
done
unset _f

if (( $+commands[uv] )); then
    eval "$(uv generate-shell-completion zsh)"
    eval "$(uvx --generate-shell-completion zsh)"
fi

# fzf: Ctrl-R history, Ctrl-T files, Alt-C cd, `**<Tab>` completion.
# `fzf --zsh` needs fzf 0.48+; older apt builds ship the scripts instead.
# Only with a terminal: without one (e.g. Claude Code's `zsh -i` snapshot),
# fzf's option restore prints "can't change option: zle".
if [[ -t 0 ]]; then
    if (( $+commands[fzf] )) && _fzf_init=$(fzf --zsh 2>/dev/null); then
        eval "$_fzf_init"
    else
        for _f in /usr/share/doc/fzf/examples/key-bindings.zsh /usr/share/doc/fzf/examples/completion.zsh; do
            [[ -r $_f ]] && source $_f
        done
    fi
    unset _fzf_init _f
fi

(( $+commands[starship] )) && eval "$(starship init zsh)"

# Activates tool versions pinned by the nearest mise.toml (e.g. olympus repo).
(( $+commands[mise] )) && eval "$(mise activate zsh)"
# ---- END TOOL HOOKS ----

# ---- PLUGINS ----
# From apt (/usr/share) or Homebrew ($HOMEBREW_PREFIX/share). Syntax
# highlighting must load last.
for _p in zsh-autosuggestions zsh-syntax-highlighting; do
    for _d in ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share} /usr/share; do
        if [[ -r $_d/$_p/$_p.zsh ]]; then source $_d/$_p/$_p.zsh; break; fi
    done
done
unset _p _d
# ---- END PLUGINS ----
