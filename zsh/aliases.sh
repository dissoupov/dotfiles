# ~/dotfiles/zsh/aliases.sh
# Idempotent interactive aliases and navigation helpers (zsh & bash compatible).
# Safe to source repeatedly without cyclic alias expansion.

case "$(uname -s)" in
    Darwin)
        alias v="vim -p"
        alias vi="vim -p"
        ;;
    Linux)
        if command -v vimx >/dev/null 2>&1; then
            alias v="vimx -p"
            alias vi="vimx -p"
            alias vim="vimx -p"
        else
            alias v="vim -p"
            alias vi="vim -p"
        fi
        ;;
esac

# Enable color support for ls and grep
if [ -x /usr/bin/dircolors ]; then
    if [ -r "$HOME/.dircolors" ]; then
        eval "$(dircolors -b "$HOME/.dircolors")"
    else
        eval "$(dircolors -b)"
    fi
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

alias cls="clear"
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias rd='rm -rf'
alias k='kubectl'
alias kx='kubectx'
alias kn='kubens'
alias cur='cursor --classic'

# Custom cd + ls: unalias first and use `builtin cd` so re-sourcing never
# expands `cd` to `c` inside `c()` (preventing cyclic infinite recursion).
unalias cd 2>/dev/null || true
c() {
    builtin cd "$@" && ls
}
alias cd="c"

# Machine-local aliases (outside dotfiles git repo)
if [ -r "$HOME/.zsh_aliases" ]; then
    . "$HOME/.zsh_aliases"
fi

# Optional legacy user aliases override
if [ -r "$HOME/.user_aliases" ]; then
    . "$HOME/.user_aliases"
fi
