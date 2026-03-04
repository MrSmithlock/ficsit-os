export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git zsh-autosuggestions zsh-syntax-highlighting z sudo systemd colored-man-pages)
source $ZSH/oh-my-zsh.sh 2>/dev/null || true
eval "$(starship init zsh)"
alias ls='eza --icons --color=always'
alias ll='eza -la --icons --color=always'
alias cat='bat --theme=base16'
alias grep='rg'
alias pioneer='fastfetch'
alias factory='kitty -e yazi'
alias radio='kitty --class sdr++ -e sdr++'
alias mesh='kitty --title meshtastic -e meshtastic-tui'
alias music='kew'
alias update='ficsit-update'
alias install-ficsit='sudo ficsit-install'
export PATH="$HOME/.local/bin:$PATH"
if [[ $- == *i* ]]; then
    echo -e "\033[0;33m⬡ FICSIT OS | Pioneer Terminal Online\033[0m"
fi
