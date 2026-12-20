time_out () { perl -e 'alarm shift; exec @ARGV' "$@"; }

source "$HOME/dotfiles/zsh/zshrc.sh"
