# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load
ZSH_THEME="robbyrussell"

# Which plugins would you like to load?
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# User configuration

export PATH="$HOME/.local/bin:$PATH"

# Set-up icons for files/directories in terminal using lsd
alias ls='lsd'
alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'

# Custom aliases
alias nv="nvim"
alias py3="python3"

# Display Pokemon-colorscripts (if installed)
if command -v pokemon-colorscripts &> /dev/null; then
    if command -v fastfetch &> /dev/null; then
        pokemon-colorscripts --no-title -s -r | fastfetch -c $HOME/.config/fastfetch/config-pokemon.jsonc --logo-type file-raw --logo-height 10 --logo-width 5 --logo -
    else
        pokemon-colorscripts --no-title -s -r
    fi
fi

# bspwm keybindings help
alias bspwm-help='cat ~/bspwm-keybindings.md'
alias keys='cat ~/bspwm-keybindings.md'
