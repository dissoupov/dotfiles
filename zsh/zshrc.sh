# ~/dotfiles/zsh/zshrc.sh
# Interactive zsh configuration — safe and idempotent on re-source.

HISTFILE="$HOME/.zsh_history"
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[ -d "$ZSH_CACHE_DIR" ] || mkdir -p "$ZSH_CACHE_DIR"

# For vim mappings (only when stdin is a terminal)
[[ -t 0 ]] && stty -ixon

ZSH_THEME=af-magic

# Load plugins and ZLE widgets only once per shell session to prevent
# double-wrapping ZLE widgets when ~/.zshrc or zshrc.sh is re-sourced.
if [[ -z "${_ZSH_PLUGINS_LOADED:-}" ]]; then
    _ZSH_PLUGINS_LOADED=1

    autoload -Uz compinit
    compinit -C -d "$ZSH_CACHE_DIR/zcompdump"

    source "$HOME/dotfiles/zsh/plugins/oh-my-zsh/lib/history.zsh"
    source "$HOME/dotfiles/zsh/plugins/oh-my-zsh/lib/completion.zsh"
    source "$HOME/dotfiles/zsh/plugins/vi-mode.plugin.zsh"
    source "$HOME/dotfiles/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"

    # Keybindings (must load before zsh-syntax-highlighting)
    source "$HOME/dotfiles/zsh/plugins/oh-my-zsh/lib/key-bindings.zsh"
    source "$HOME/dotfiles/zsh/keybindings.sh"

    # Fix for arrow-key history prefix searching
    if [[ "${terminfo[kcuu1]}" != "" ]]; then
        autoload -U up-line-or-beginning-search
        zle -N up-line-or-beginning-search
        bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
    fi
    if [[ "${terminfo[kcud1]}" != "" ]]; then
        autoload -U down-line-or-beginning-search
        zle -N down-line-or-beginning-search
        bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
    fi

    # Syntax highlighting must be sourced after all custom ZLE widgets
    source "$HOME/dotfiles/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

source "$HOME/dotfiles/zsh/plugins/fixls.zsh"
source "$HOME/dotfiles/zsh/aliases.sh"
source "$HOME/dotfiles/zsh/prompt.sh"
source "$HOME/dotfiles/zsh/reload.sh"

unsetopt nomatch
