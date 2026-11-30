#!/usr/bin/env bash
#
# Personal Dotfiles & Environment Setup Script
# =============================================
#
# Installs dotfiles and dev tools on macOS or Linux (Debian/Ubuntu).
#
# INSTALLS:
#   Homebrew (macOS), bash, bash-completion, zsh (Linux; macOS ships it),
#   zsh-autosuggestions, zsh-syntax-highlighting, starship, bat, fzf, direnv,
#   git-delta, tmux, TPM (tmux plugin manager), neovim (AppImage on Linux),
#   python3-pip + python3-venv (Linux, required by Mason for Python LSP tools),
#   lazygit, mactop (macOS), Claude Code, dotfiles
#
# ============================================================================
# SETUP INSTRUCTIONS
# ============================================================================
#
# --- macOS (editable, with SSH) ---
#
#   # 1. Set up SSH key (copy existing or generate new)
#   ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_jjschwartz
#
#   # 2. Add key to GitHub: https://github.com/settings/keys
#   cat ~/.ssh/id_ed25519_jjschwartz.pub
#
#   # 3. Configure SSH host alias
#   mkdir -p ~/.ssh && cat >> ~/.ssh/config << 'EOF'
#   Host github.com-jjschwartz
#     HostName github.com
#     AddKeysToAgent yes
#     IdentityFile ~/.ssh/id_ed25519_jjschwartz
#   EOF
#
#   # 4. Run install script
#   curl -fsSL https://raw.githubusercontent.com/jjschwartz/dotfiles/main/install-dotfiles.sh | bash
#
# --- Linux (editable, with SSH) ---
#
#   # 1. Set up SSH key and add to GitHub (as above)
#
#   # 2. Run install script (requires root or sudo)
#   curl -fsSL https://raw.githubusercontent.com/jjschwartz/dotfiles/main/install-dotfiles.sh | bash
#
# --- Ephemeral server (read-only, no SSH required) ---
#
#   curl -fsSL https://raw.githubusercontent.com/jjschwartz/dotfiles/main/install-dotfiles.sh | DOTFILES_MODE=https bash
#
# ============================================================================
#
# ENVIRONMENT VARIABLES:
#   DOTFILES_MODE  - "ssh" (default, editable) or "https" (read-only)
#
# ============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    printf "${GREEN}[INFO]${NC} %s\n" "$1"
}

log_warn() {
    printf "${YELLOW}[WARN]${NC} %s\n" "$1"
}

log_error() {
    printf "${RED}[ERROR]${NC} %s\n" "$1"
}

log_section() {
    echo ""
    printf "${BLUE}===${NC} %s ${BLUE}===${NC}\n" "$1"
}

command_exists() {
    command -v "$1" &> /dev/null
}

# Run command with sudo if needed (handles running as root or without sudo)
run_privileged() {
    if [[ $EUID -eq 0 ]]; then
        "$@"
    elif command_exists sudo; then
        sudo "$@"
    else
        log_error "Need root privileges but sudo is not available"
        exit 1
    fi
}

# Detect OS
detect_os() {
    case "$(uname -s)" in
        Darwin)
            OS="macos"
            ;;
        Linux)
            OS="linux"
            ;;
        *)
            log_error "Unsupported operating system: $(uname -s)"
            exit 1
            ;;
    esac
    log_info "Detected OS: $OS"
}

# macOS: Install Homebrew if not present
install_homebrew() {
    if [[ "$OS" != "macos" ]]; then
        return 0
    fi

    log_section "Homebrew"

    if command_exists brew; then
        log_info "Homebrew is already installed: $(brew --version | head -n1)"
        return 0
    fi

    log_info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add Homebrew to PATH for Apple Silicon
    if [[ -f "/opt/homebrew/bin/brew" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    log_info "Homebrew installed successfully"
}

# Install a package using the appropriate package manager
install_package() {
    local package="$1"
    local brew_name="${2:-$1}"  # Optional different name for brew

    if [[ "$OS" == "macos" ]]; then
        if brew list "$brew_name" &> /dev/null; then
            log_info "$brew_name is already installed"
        else
            log_info "Installing $brew_name..."
            brew install "$brew_name"
        fi
    else
        if dpkg -l "$package" &> /dev/null 2>&1; then
            log_info "$package is already installed"
        else
            log_info "Installing $package..."
            # Keep config files already on disk (e.g. a provisioned
            # /etc/zsh/zshenv) instead of stopping to ask.
            run_privileged apt-get install -y \
                -o Dpkg::Options::=--force-confdef \
                -o Dpkg::Options::=--force-confold \
                "$package"
        fi
    fi
}

# Install CLI tools
install_cli_tools() {
    log_section "CLI Tools"

    if [[ "$OS" == "linux" ]]; then
        log_info "Updating apt package list..."
        run_privileged apt-get update
    fi

    # bash (macOS only - Linux already has bash)
    if [[ "$OS" == "macos" ]]; then
        install_package "bash" "bash"
    fi

    # bash-completion
    if [[ "$OS" == "macos" ]]; then
        install_package "bash-completion" "bash-completion@2"
    else
        install_package "bash-completion"
    fi

    # zsh and its two plugins (macOS ships zsh; the plugin names match on
    # apt and brew). ~/.config/zsh/rc.zsh loads the plugins from either place.
    if [[ "$OS" == "linux" ]]; then
        install_package "zsh"
    fi
    install_package "zsh-autosuggestions"
    install_package "zsh-syntax-highlighting"

    # starship prompt
    if command_exists starship; then
        log_info "starship is already installed"
    else
        log_info "Installing starship..."
        if [[ "$OS" == "macos" ]]; then
            brew install starship
        else
            curl -sS https://starship.rs/install.sh | sh -s -- -y
        fi
    fi

    # bat (better cat)
    if [[ "$OS" == "macos" ]]; then
        install_package "bat"
    else
        install_package "bat"
        # On Debian/Ubuntu, bat is installed as 'batcat'
        if command_exists batcat && ! command_exists bat; then
            log_info "Creating bat symlink for batcat..."
            run_privileged ln -sf "$(which batcat)" /usr/local/bin/bat 2>/dev/null || true
        fi
    fi

    # fzf (fuzzy finder)
    install_package "fzf"

    # direnv
    install_package "direnv"

    # git-delta (better diffs)
    if [[ "$OS" == "macos" ]]; then
        install_package "delta" "git-delta"
    else
        if command_exists delta; then
            log_info "delta is already installed"
        else
            log_info "Installing delta..."
            # Download latest release for Linux
            local delta_version
            delta_version=$(curl -s https://api.github.com/repos/dandavison/delta/releases/latest | grep '"tag_name"' | sed -E 's/.*"([^"]+)".*/\1/')
            curl -fsSL "https://github.com/dandavison/delta/releases/download/${delta_version}/git-delta_${delta_version}_amd64.deb" -o /tmp/delta.deb
            run_privileged dpkg -i /tmp/delta.deb
            rm /tmp/delta.deb
        fi
    fi

    # tmux
    install_package "tmux"

    # tmux plugin manager (TPM)
    if [[ -d "$HOME/.tmux/plugins/tpm" ]]; then
        log_info "TPM is already installed"
    else
        log_info "Installing TPM (Tmux Plugin Manager)..."
        git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    fi

    # neovim
    if [[ "$OS" == "macos" ]]; then
        install_package "neovim"
    else
        # Python tooling required by Mason to install ruff/basedpyright
        log_info "Installing Python tooling for Mason..."
        run_privileged apt-get install -y python3-pip
        local py_ver
        py_ver=$(python3 -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
        run_privileged apt-get install -y "python${py_ver}-venv" || \
            run_privileged apt-get install -y python3-venv

        # Check for AppImage specifically — an apt-installed nvim at /usr/bin/nvim
        # is likely too old (< 0.11) and would be shadowed by /usr/local/bin/nvim anyway.
        if [[ -f "/usr/local/bin/nvim" ]]; then
            log_info "neovim AppImage is already installed"
        else
            log_info "Installing neovim..."
            local arch
            arch=$(uname -m)
            if [[ "$arch" == "aarch64" ]]; then
                arch="arm64"
            fi
            curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${arch}.appimage" -o /tmp/nvim.appimage
            chmod +x /tmp/nvim.appimage
            run_privileged mv /tmp/nvim.appimage /usr/local/bin/nvim
        fi
    fi

    # lazygit
    if [[ "$OS" == "macos" ]]; then
        install_package "lazygit"
    else
        if command_exists lazygit; then
            log_info "lazygit is already installed"
        else
            log_info "Installing lazygit..."
            local lazygit_version
            lazygit_version=$(curl -s https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep '"tag_name"' | sed -E 's/.*"v([^"]+)".*/\1/')
            curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v${lazygit_version}/lazygit_${lazygit_version}_Linux_x86_64.tar.gz" -o /tmp/lazygit.tar.gz
            tar -xzf /tmp/lazygit.tar.gz -C /tmp lazygit
            run_privileged mv /tmp/lazygit /usr/local/bin/
            rm /tmp/lazygit.tar.gz
        fi
    fi

    # mactop (macOS only - Apple Silicon monitor)
    if [[ "$OS" == "macos" ]]; then
        install_package "mactop"
    fi
}

# Install Claude Code
install_claude_code() {
    log_section "Claude Code"

    if command_exists claude; then
        log_info "Claude Code is already installed: $(claude --version 2>/dev/null || echo 'installed')"
        return 0
    fi

    log_info "Installing Claude Code..."
    curl -fsSL https://claude.ai/install.sh | bash

    # Ensure ~/.local/bin is in PATH
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        export PATH="$HOME/.local/bin:$PATH"
    fi

    log_info "Claude Code installed successfully"
}

# Setup dotfiles using bare git repo
setup_dotfiles() {
    log_section "Dotfiles"

    local dotfiles_dir="$HOME/.dotfiles"
    local dotfiles_alias='alias dotf="/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME"'

    # Define the alias for this session
    alias dotf='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'

    if [[ -d "$dotfiles_dir" ]]; then
        log_info "Dotfiles directory already exists at $dotfiles_dir"
        log_info "Pulling latest changes..."
        /usr/bin/git --git-dir="$dotfiles_dir" --work-tree="$HOME" pull || log_warn "Failed to pull, may need manual intervention"
        return 0
    fi

    # Determine clone URL based on DOTFILES_MODE
    local clone_url
    local mode="${DOTFILES_MODE:-ssh}"

    if [[ "$mode" == "https" ]]; then
        clone_url="https://github.com/jjschwartz/dotfiles.git"
        log_info "Cloning dotfiles via HTTPS (read-only)..."
    else
        # SSH mode - determine host based on OS
        local git_host
        git_host="github.com-jjschwartz"
        clone_url="git@${git_host}:jjschwartz/dotfiles.git"
        log_info "Cloning dotfiles via SSH (editable)..."
    fi

    git clone --bare "$clone_url" "$dotfiles_dir"

    # Checkout dotfiles, backing up any conflicts
    log_info "Checking out dotfiles..."
    if /usr/bin/git --git-dir="$dotfiles_dir" --work-tree="$HOME" checkout 2>/dev/null; then
        log_info "Dotfiles checked out successfully"
    else
        log_warn "Backing up pre-existing dotfiles to ~/.dotfiles-backup..."
        mkdir -p "$HOME/.dotfiles-backup"
        /usr/bin/git --git-dir="$dotfiles_dir" --work-tree="$HOME" checkout 2>&1 \
            | grep -E "^\s+" \
            | awk '{print $1}' \
            | while IFS= read -r file; do
                mkdir -p "$HOME/.dotfiles-backup/$(dirname "$file")"
                mv "$HOME/$file" "$HOME/.dotfiles-backup/$file"
            done
        /usr/bin/git --git-dir="$dotfiles_dir" --work-tree="$HOME" checkout
        log_info "Dotfiles checked out successfully (conflicts backed up)"
    fi

    # Hide untracked files
    /usr/bin/git --git-dir="$dotfiles_dir" --work-tree="$HOME" config --local status.showUntrackedFiles no

    log_info "Dotfiles setup complete ($mode mode)"
    if [[ "$mode" == "https" ]]; then
        log_warn "Read-only mode: use 'dotf pull' to update, but cannot push changes"
    fi
    log_info "Add the following alias to your shell config:"
    log_info "  $dotfiles_alias"
}

# Point ~/.zshenv and ~/.zshrc at the tracked zsh config.
# Both files stay untracked: dev-VM provisioning and installers write into
# them, so each machine owns them and this only adds one line to each.
setup_zsh_stubs() {
    log_section "zsh"

    local zshenv="$HOME/.zshenv"
    local zshrc="$HOME/.zshrc"
    local env_line='[[ -r $HOME/.config/zsh/env.zsh ]] && source $HOME/.config/zsh/env.zsh'
    local rc_line='[[ -r $HOME/.config/zsh/rc.zsh ]] && source $HOME/.config/zsh/rc.zsh'

    # First in ~/.zshenv, so it runs before anything provisioning appends.
    if grep -qF '.config/zsh/env.zsh' "$zshenv" 2>/dev/null; then
        log_info "~/.zshenv already sources ~/.config/zsh/env.zsh"
    else
        log_info "Adding the env.zsh line to the top of ~/.zshenv..."
        {
            echo "# Shared zsh environment from dotfiles. Keep this first."
            echo "$env_line"
            if [[ -s "$zshenv" ]]; then
                echo ""
                cat "$zshenv"
            fi
        } > "$zshenv.dotfiles-tmp"
        mv "$zshenv.dotfiles-tmp" "$zshenv"
    fi

    # Last in ~/.zshrc, so the plugins load after everything else.
    if grep -qF '.config/zsh/rc.zsh' "$zshrc" 2>/dev/null; then
        log_info "~/.zshrc already sources ~/.config/zsh/rc.zsh"
    else
        log_info "Adding the rc.zsh line to the end of ~/.zshrc..."
        {
            [[ -s "$zshrc" ]] && echo ""
            echo "# Interactive zsh config from dotfiles."
            echo "$rc_line"
        } >> "$zshrc"
    fi
}

# Install agent runtime symlinks after dotfiles are checked out.
install_agent_config() {
    log_section "Agent Config"

    local agent_installer="$HOME/.agent/scripts/install-agent-config"
    local profile="${AGENT_PROFILE:-}"
    local installer_args=()

    if [[ -n "$profile" ]]; then
        installer_args=("$profile")
    fi

    if [[ ! -x "$agent_installer" ]]; then
        log_warn "Agent installer not found at $agent_installer; skipping agent config"
        return 0
    fi

    if [[ ! -d "$HOME/vault/agent-sync" ]]; then
        log_warn "Vault agent-sync directory not found; skipping agent config"
        log_warn "Run '$agent_installer${profile:+ $profile}' after Obsidian sync is available"
        return 0
    fi

    if [[ -n "$profile" ]]; then
        log_info "Installing agent config with profile: $profile"
    else
        log_info "Installing agent config"
    fi

    if "$agent_installer" "${installer_args[@]}"; then
        log_info "Agent config installed successfully"
    else
        log_warn "Agent config install failed; run '$agent_installer${profile:+ $profile}' manually"
    fi
}

# Main
main() {
    echo ""
    log_info "=========================================="
    log_info "  Personal Dotfiles & Environment Setup"
    log_info "=========================================="
    echo ""

    detect_os

    install_homebrew
    install_cli_tools
    install_claude_code
    setup_dotfiles
    setup_zsh_stubs
    install_agent_config

    log_section "Setup Complete!"
    echo ""
    log_info "Installed tools:"
    log_info "  - bash, bash-completion"
    log_info "  - zsh, zsh-autosuggestions, zsh-syntax-highlighting"
    log_info "  - starship (prompt)"
    log_info "  - bat (better cat)"
    log_info "  - fzf (fuzzy finder)"
    log_info "  - direnv"
    log_info "  - delta (better diffs)"
    log_info "  - tmux + TPM (plugin manager)"
    log_info "  - neovim"
    log_info "  - lazygit"
    [[ "$OS" == "macos" ]] && log_info "  - mactop (Apple Silicon monitor)"
    log_info "  - Claude Code"
    log_info "  - Dotfiles (bare repo)"
    log_info "  - Agent config"
    echo ""
    log_info "To install tmux plugins, open tmux and press: Prefix + I"
    log_info ""
    if [[ "$(basename "${SHELL:-}")" != "zsh" ]]; then
        log_info "To make zsh your login shell, run:"
        log_info "  chsh -s $(command -v zsh || echo /bin/zsh)"
        log_info "then open a new terminal. bash keeps working as a fallback."
    else
        log_info "Open a new terminal, or run: exec zsh -l"
    fi
    echo ""
}

main "$@"
