# Source .bashrc if it exists. It sources ~/.config/shell/env.sh, which also
# covers the uv (~/.local/bin) and cargo PATH lines that installers add here.
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi

# Disable annoying apple using .zshrc warning
export BASH_SILENCE_DEPRECATION_WARNING=1
