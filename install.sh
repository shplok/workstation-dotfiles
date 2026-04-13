#!/usr/bin/env bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
error() {
    echo -e "${RED}Error: $1${NC}" >&2
    exit 1
}

success() {
    echo -e "${GREEN}✓ $1${NC}"
}

info() {
    echo -e "${YELLOW}→ $1${NC}"
}

# Check if stow is installed
check_stow() {
    if ! command -v stow &> /dev/null; then
        error "GNU Stow is not installed. Please install it first:
  Debian/Ubuntu: sudo apt install stow
  Arch: sudo pacman -S stow
  Fedora: sudo dnf install stow
  macOS: brew install stow"
    fi
}

# List of packages that can be stowed
PACKAGES=(
    "alacritty"
    "bin"
    "bspwm"
    "gtk"
    "kitty"
    "picom"
    "polybar"
    "rofi"
    "sxhkd"
    "zsh"
)

# Clone nvim config from GitHub
install_nvim() {
    info "Installing nvim config..."
    if [ -d "$HOME/.config/nvim" ]; then
        echo "nvim config already exists at ~/.config/nvim"
        read -p "Do you want to backup and replace it? [y/N] " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            mv "$HOME/.config/nvim" "$HOME/.config/nvim.backup.$(date +%s)"
            success "Backed up existing nvim config"
        else
            info "Skipping nvim config"
            return
        fi
    fi

    git clone https://github.com/soyr-redhat/nvim-config "$HOME/.config/nvim"
    success "Installed nvim config"
}

# Make bin scripts executable
make_scripts_executable() {
    if [ -d "$HOME/bin" ]; then
        chmod +x "$HOME/bin"/*
        success "Made bin scripts executable"
    fi
}

# Stow a specific package
stow_package() {
    local pkg=$1
    info "Stowing $pkg..."
    stow -v "$pkg"
    success "Stowed $pkg"
}

# Unstow a specific package
unstow_package() {
    local pkg=$1
    info "Unstowing $pkg..."
    stow -D -v "$pkg"
    success "Unstowed $pkg"
}

# Main installation
install_all() {
    info "Installing all dotfiles..."

    for pkg in "${PACKAGES[@]}"; do
        stow_package "$pkg"
    done

    install_nvim
    make_scripts_executable

    success "All dotfiles installed!"
    echo
    echo "You may need to:"
    echo "  - Restart your shell or run: source ~/.zshrc"
    echo "  - Log out and log back in for display manager changes"
    echo "  - Run ./packages.sh to install required packages (if on a fresh system)"
}

# Uninstall all
uninstall_all() {
    info "Uninstalling all dotfiles..."

    for pkg in "${PACKAGES[@]}"; do
        unstow_package "$pkg"
    done

    success "All dotfiles uninstalled!"
}

# Show usage
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Options:
    install [PACKAGE]    Install all packages or specific package
    uninstall [PACKAGE]  Uninstall all packages or specific package
    list                 List available packages
    help                 Show this help message

Examples:
    $0 install           # Install everything
    $0 install bspwm     # Install only bspwm
    $0 uninstall rofi    # Uninstall only rofi
    $0 list              # List all packages

EOF
}

# List available packages
list_packages() {
    echo "Available packages:"
    for pkg in "${PACKAGES[@]}"; do
        echo "  - $pkg"
    done
    echo "  - nvim (special: cloned from GitHub)"
}

# Change to dotfiles directory
cd "$(dirname "$0")" || error "Failed to change to dotfiles directory"

# Check for stow
check_stow

# Parse command line arguments
case "${1:-}" in
    install)
        if [ -n "${2:-}" ]; then
            if [[ " ${PACKAGES[@]} " =~ " ${2} " ]]; then
                stow_package "$2"
                [ "$2" = "bin" ] && make_scripts_executable
            elif [ "$2" = "nvim" ]; then
                install_nvim
            else
                error "Unknown package: $2"
            fi
        else
            install_all
        fi
        ;;
    uninstall)
        if [ -n "${2:-}" ]; then
            if [[ " ${PACKAGES[@]} " =~ " ${2} " ]]; then
                unstow_package "$2"
            else
                error "Unknown package: $2"
            fi
        else
            uninstall_all
        fi
        ;;
    list)
        list_packages
        ;;
    help|--help|-h)
        usage
        ;;
    *)
        usage
        exit 1
        ;;
esac
