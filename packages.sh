#!/usr/bin/env bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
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

# Detect package manager and distro
detect_system() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
    elif [ -f /etc/debian_version ]; then
        DISTRO="debian"
    else
        error "Unable to detect distribution"
    fi

    if command -v apt &> /dev/null; then
        PKG_MANAGER="apt"
    elif command -v pacman &> /dev/null; then
        PKG_MANAGER="pacman"
    elif command -v dnf &> /dev/null; then
        PKG_MANAGER="dnf"
    else
        error "Unsupported package manager"
    fi

    info "Detected: $DISTRO with $PKG_MANAGER"
}

# Core packages (required for basic functionality)
CORE_PACKAGES=(
    "stow"          # For dotfile management
    "git"           # Version control
    "zsh"           # Shell
    "neovim"        # Editor
)

# Window manager packages
WM_PACKAGES=(
    "bspwm"         # Binary space partitioning window manager
    "sxhkd"         # Hotkey daemon
    "polybar"       # Status bar
    "picom"         # Compositor
    "rofi"          # Application launcher
    "feh"           # Image viewer (for setting wallpaper)
    "xorg"          # X server
)

# Terminal packages
TERMINAL_PACKAGES=(
    "alacritty"     # GPU-accelerated terminal
    "kitty"         # Another GPU terminal
)

# Utility packages
UTILITY_PACKAGES=(
    "btop"          # System monitor
    "fastfetch"     # System info
    "gnome-keyring" # Password manager
)

# Install packages based on package manager
install_packages_apt() {
    local packages=("$@")
    info "Installing packages with apt..."
    sudo apt update
    sudo apt install -y "${packages[@]}"
}

install_packages_pacman() {
    local packages=("$@")
    info "Installing packages with pacman..."
    sudo pacman -Syu --noconfirm "${packages[@]}"
}

install_packages_dnf() {
    local packages=("$@")
    info "Installing packages with dnf..."
    sudo dnf install -y "${packages[@]}"
}

# Map package names for different distros
map_package_name() {
    local pkg=$1
    local pm=$2

    case "$pkg" in
        "xorg")
            case "$pm" in
                "apt") echo "xorg" ;;
                "pacman") echo "xorg-server xorg-xinit" ;;
                "dnf") echo "xorg-x11-server-Xorg xorg-x11-xinit" ;;
            esac
            ;;
        "neovim")
            echo "neovim"
            ;;
        *)
            echo "$pkg"
            ;;
    esac
}

# Build package list for current system
build_package_list() {
    local packages=()

    for pkg in "${CORE_PACKAGES[@]}" "${WM_PACKAGES[@]}" "${TERMINAL_PACKAGES[@]}" "${UTILITY_PACKAGES[@]}"; do
        mapped=$(map_package_name "$pkg" "$PKG_MANAGER")
        packages+=($mapped)
    done

    echo "${packages[@]}"
}

# Install all packages
install_all() {
    info "This will install packages for a complete bspwm setup"
    echo
    echo "Packages to be installed:"
    echo "  Core: ${CORE_PACKAGES[@]}"
    echo "  Window Manager: ${WM_PACKAGES[@]}"
    echo "  Terminals: ${TERMINAL_PACKAGES[@]}"
    echo "  Utilities: ${UTILITY_PACKAGES[@]}"
    echo
    read -p "Continue? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "Installation cancelled"
        exit 0
    fi

    packages=($(build_package_list))

    case "$PKG_MANAGER" in
        "apt")
            install_packages_apt "${packages[@]}"
            ;;
        "pacman")
            install_packages_pacman "${packages[@]}"
            ;;
        "dnf")
            install_packages_dnf "${packages[@]}"
            ;;
    esac

    success "All packages installed!"
    echo
    echo "Additional steps:"
    echo "  1. Run ./install.sh to install dotfiles"
    echo "  2. Change default shell: chsh -s \$(which zsh)"
    echo "  3. Log out and log back in"
    echo "  4. Select 'bspwm' from your display manager session menu"
}

# Install only core packages
install_core() {
    info "Installing core packages only..."
    packages=()
    for pkg in "${CORE_PACKAGES[@]}"; do
        mapped=$(map_package_name "$pkg" "$PKG_MANAGER")
        packages+=($mapped)
    done

    case "$PKG_MANAGER" in
        "apt") install_packages_apt "${packages[@]}" ;;
        "pacman") install_packages_pacman "${packages[@]}" ;;
        "dnf") install_packages_dnf "${packages[@]}" ;;
    esac

    success "Core packages installed!"
}

# Show usage
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Options:
    all      Install all packages (core + WM + utilities)
    core     Install only core packages (stow, git, zsh, neovim)
    list     List all packages that would be installed
    help     Show this help message

Examples:
    $0 all      # Install everything
    $0 core     # Install only essential packages
    $0 list     # Show what would be installed

EOF
}

# List packages
list_packages() {
    echo "Packages for $DISTRO ($PKG_MANAGER):"
    echo
    echo "Core packages:"
    for pkg in "${CORE_PACKAGES[@]}"; do
        echo "  - $pkg"
    done
    echo
    echo "Window Manager packages:"
    for pkg in "${WM_PACKAGES[@]}"; do
        echo "  - $pkg"
    done
    echo
    echo "Terminal packages:"
    for pkg in "${TERMINAL_PACKAGES[@]}"; do
        echo "  - $pkg"
    done
    echo
    echo "Utility packages:"
    for pkg in "${UTILITY_PACKAGES[@]}"; do
        echo "  - $pkg"
    done
}

# Main
detect_system

case "${1:-}" in
    all)
        install_all
        ;;
    core)
        install_core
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
