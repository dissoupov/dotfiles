# ~/dotfiles/zsh/reload.sh
# On-demand `reload` command (zsh & bash) + automatic mtime-based reload in zsh prompts.

sync_tmux_env() {
    command -v tmux >/dev/null 2>&1 || return 0
    tmux list-sessions >/dev/null 2>&1 || return 0
    [ -r "$HOME/.zsh_exports" ] || return 0

    local base_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin"
    if [ -n "${ZSH_VERSION:-}" ]; then
        local entry k v
        while IFS= read -r -d '' entry; do
            k="${entry%%=*}"
            v="${entry#*=}"
            case "$k" in
                ""|_|PWD|OLDPWD|SHLVL|HOME|USER|LOGNAME|TERM|TMUX|TMUX_PANE) ;;
                *) tmux setenv -g "$k" "$v" 2>/dev/null || true ;;
            esac
        done < <(env -i HOME="$HOME" USER="${USER:-}" PATH="$base_path" zsh -f -c '. "$HOME/.zsh_exports" >/dev/null 2>&1; env -0')
    elif [ -n "${BASH_VERSION:-}" ]; then
        local entry k v
        while IFS= read -r -d '' entry; do
            k="${entry%%=*}"
            v="${entry#*=}"
            case "$k" in
                ""|_|PWD|OLDPWD|SHLVL|HOME|USER|LOGNAME|TERM|TMUX|TMUX_PANE) ;;
                *) tmux setenv -g "$k" "$v" 2>/dev/null || true ;;
            esac
        done < <(env -i HOME="$HOME" USER="${USER:-}" PATH="$base_path" bash --noprofile --norc -c '. "$HOME/.zsh_exports" >/dev/null 2>&1; env -0')
    fi
}

reload() {
    local quiet=0
    if [ "${1:-}" = "--quiet" ] || [ "${1:-}" = "-q" ]; then
        quiet=1
    fi

    [ -r "$HOME/.zsh_exports" ] && . "$HOME/.zsh_exports"
    [ -r "$HOME/dotfiles/zsh/aliases.sh" ] && . "$HOME/dotfiles/zsh/aliases.sh"

    if command -v _zsh_record_mtimes >/dev/null 2>&1; then
        _zsh_record_mtimes
    fi

    # Push updated exports to tmux global environment if a tmux server is active
    if command -v tmux >/dev/null 2>&1 && tmux list-sessions >/dev/null 2>&1; then
        sync_tmux_env
    fi

    if [ "$quiet" -eq 0 ]; then
        echo "Reloaded exports (~/.zsh_exports) and aliases (~/dotfiles/zsh/aliases.sh, ~/.zsh_aliases)."
    fi
}

# In interactive zsh, automatically pick up edited exports/aliases across all open
# panes (herdr, tmux, terminals) using zsh's built-in `zstat` (zero subshells).
if [ -n "${ZSH_VERSION:-}" ]; then
    zmodload -F zsh/stat b:zstat 2>/dev/null || true
    typeset -gA _ZSH_RELOAD_MTIMES

    _zsh_record_mtimes() {
        local f
        local -a st
        for f in "$HOME/.zsh_exports" "$HOME/dotfiles/zsh/aliases.sh" "$HOME/.zsh_aliases" "$HOME/.user_aliases"; do
            if [ -r "$f" ] && zstat -A st +mtime -- "$f" 2>/dev/null; then
                _ZSH_RELOAD_MTIMES[$f]="${st[1]}"
            else
                _ZSH_RELOAD_MTIMES[$f]="0"
            fi
        done
    }

    _zsh_auto_reload_hook() {
        [ "${ZSH_AUTO_RELOAD:-1}" = "0" ] && return 0
        local f cur changed=0
        local -a st
        for f in "$HOME/.zsh_exports" "$HOME/dotfiles/zsh/aliases.sh" "$HOME/.zsh_aliases" "$HOME/.user_aliases"; do
            if [ -r "$f" ] && zstat -A st +mtime -- "$f" 2>/dev/null; then
                cur="${st[1]}"
            else
                cur="0"
            fi
            if [ "${_ZSH_RELOAD_MTIMES[$f]:-0}" != "$cur" ]; then
                changed=1
                break
            fi
        done
        if [ "$changed" -eq 1 ]; then
            reload --quiet
        fi
    }

    _zsh_record_mtimes
    typeset -agU precmd_functions
    precmd_functions+=(_zsh_auto_reload_hook)
fi
