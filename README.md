# Dotfiles

My personal Linux workstation configuration for Debian with bspwm tiling window manager.

## Overview

This repository contains my entire system configuration, managed with [GNU Stow](https://www.gnu.org/software/stow/). It includes configs for:

- **Window Manager**: bspwm (Binary Space Partitioning WM)
- **Hotkeys**: sxhkd
- **Status Bar**: polybar
- **Compositor**: picom
- **Launcher**: rofi (with custom themes)
- **Terminals**: alacritty, kitty
- **Editor**: neovim
- **Shell**: zsh

## Structure

Each application has its own directory that mirrors the home directory structure:

```
dotfiles/
├── alacritty/          # Alacritty terminal config
├── bin/                # Custom scripts
├── bspwm/              # bspwm WM config + .xsession
├── gtk/                # GTK theming
├── kitty/              # Kitty terminal config
├── picom/              # Compositor config
├── polybar/            # Status bar config
├── rofi/               # Launcher config + themes
├── sxhkd/              # Hotkey daemon config
├── zsh/                # Shell configs (.zshrc, .zprofile)
├── install.sh          # Installation script
├── packages.sh         # Package installation script
└── README.md           # This file
```

## Fresh Installation

On a fresh Debian-based system:

### 1. Install Git and GNU Stow

```bash
sudo apt update
sudo apt install git stow
```

### 2. Clone this repository

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
```

### 3. Install required packages

```bash
./packages.sh all
```

This will install:
- Core tools (git, zsh, neovim, stow)
- Window manager stack (bspwm, sxhkd, polybar, picom, rofi)
- Terminals (alacritty, kitty)
- Utilities (btop, fastfetch, etc.)

For minimal install (just core tools):
```bash
./packages.sh core
```

### 4. Install dotfiles

```bash
./install.sh install
```

This will:
- Create symlinks for all config files
- Clone the neovim config from GitHub
- Make bin scripts executable

### 5. Change default shell

```bash
chsh -s $(which zsh)
```

### 6. Log out and log back in

Select **bspwm** from your display manager's session menu.

## Selective Installation

Install specific packages:

```bash
./install.sh install bspwm      # Install only bspwm config
./install.sh install rofi       # Install only rofi config
./install.sh install zsh        # Install only shell configs
```

List available packages:

```bash
./install.sh list
```

## Uninstallation

Remove all symlinks:

```bash
./install.sh uninstall
```

Remove specific package:

```bash
./install.sh uninstall rofi
```

## Usage

### Key Bindings (sxhkd)

See `sxhkd/.config/sxhkd/sxhkdrc` for all keybindings. Common ones:

- `Super + Enter` - Launch terminal
- `Super + Space` - Launch rofi
- `Super + q` - Close window
- `Super + [1-9]` - Switch to desktop
- `Super + Shift + [1-9]` - Move window to desktop

### Customization

After installation, configs are symlinked from this repo. To customize:

1. Edit files in the repo (e.g., `~/dotfiles/bspwm/.config/bspwm/bspwmrc`)
2. Changes take effect immediately (or after reloading WM)
3. Commit changes to track them

## Components

### bspwm

Tiling window manager with binary space partitioning. Config: `bspwm/.config/bspwm/bspwmrc`

### sxhkd

Simple X hotkey daemon. All keyboard shortcuts defined in: `sxhkd/.config/sxhkd/sxhkdrc`

### polybar

Status bar showing workspaces, system info, etc. Config: `polybar/.config/polybar/config.ini`

### picom

Compositor for transparency, shadows, animations. Config: `picom/.config/picom/picom.conf`

### rofi

Application launcher with extensive theming. Includes multiple custom themes in `rofi/.config/rofi/themes/`

### neovim

Neovim config is maintained in a separate repo: [nvim-config](https://github.com/soyr-redhat/nvim-config)

Automatically cloned during installation to `~/.config/nvim`

## Updating

To update configs from this repo:

```bash
cd ~/dotfiles
git pull
```

Since configs are symlinked, changes are immediately reflected.

To update packages:

```bash
sudo apt update && sudo apt upgrade
```

## Dependencies

### Required

- GNU Stow
- Git
- Xorg

### Window Manager Stack

- bspwm
- sxhkd
- polybar
- picom
- rofi

### Optional but Recommended

- alacritty or kitty (terminal)
- neovim (editor)
- zsh (shell)
- feh (wallpaper)
- btop (system monitor)
- fastfetch (system info)

## Notes

- The `.xsession` file starts bspwm automatically
- Polybar is launched by bspwm
- Rofi themes are extensive - explore them in `rofi/.config/rofi/themes/`
- Custom scripts in `bin/` will be in your PATH after shell restart

## Troubleshooting

**bspwm doesn't start:**
- Make sure `.xsession` is executable: `chmod +x ~/.xsession`
- Check that bspwm is installed: `which bspwm`
- Check display manager logs

**Polybar doesn't show:**
- Check if it's running: `pgrep polybar`
- Check config: `~/.config/polybar/config.ini`
- Try launching manually: `~/.config/polybar/launch.sh`

**Hotkeys don't work:**
- Check if sxhkd is running: `pgrep sxhkd`
- Check config syntax: `sxhkd -c ~/.config/sxhkd/sxhkdrc`

**Shell configs not loading:**
- Make sure you changed default shell: `echo $SHELL` should show `/usr/bin/zsh`
- Source manually: `source ~/.zshrc`

## License

Feel free to use and modify these configs for your own setup.
