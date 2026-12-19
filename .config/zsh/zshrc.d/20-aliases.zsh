alias_if_exists() {
    command -v "$1" &>/dev/null && alias $1="${${@:2}}"
}

alias_alt() {
    command -v "$2" &>/dev/null && alias $1="${${@:2}}"
}

ls --color=auto >/dev/null 2>&1 && alias ls='ls --color=auto'
alias_alt ls exa --sort Filename --group-directories-first
alias_alt ls eza --sort Filename --group-directories-first
alias la='ls -a'
alias ll='ls -l'
alias lla='ls -la'
alias llg='ls -lg'
alias llt='ls -l --sort time'
alias lsa='ls -ld .*'
alias lsd='ls -ld *(-/DN)'
alias lst='ls --sort time'

alias cp='nocorrect cp'
alias make='nocorrect make'
alias mkdir='nocorrect mkdir'
alias mv='nocorrect mv'
alias rm='nocorrect rm'

alias g=fghq
alias o='handlr open'
alias picocom='picocom -e \\'
alias vimdiff='vim +next "+execute \"DirDiff\" argv(0) argv(1)"'
alias_alt vimdiff nvim -d
alias zj=zellij

if command -v systemd-run &>/dev/null; then
    alias tmux='systemd-run -q --user --scope tmux'
    alias tmuxp='systemd-run -q --user --scope tmuxp'
    alias zellij='systemd-run -q --user --scope zellij'
fi

command -v jq &>/dev/null &&
jq() {
    if [[ -t 1 ]]; then
        command jq -C "$@" | less -RMFXKS
    else
        command jq "$@"
    fi
}

command -v rg &>/dev/null &&
rg() {
    if command -v rg &>/dev/null; then
        if [[ -t 1 ]]; then
            command rg -S --color=always "$@" | less -RMFXKS
        else
            command rg -S "$@"
        fi
    fi
}

alias_alt fd fdfind
alias_alt mutt neomutt
alias_alt top htop
alias_alt top btm
alias_alt vi vim
alias_alt vi nvim
alias_alt vim nvim

command -v procs &>/dev/null && procs --help 2>&1 | grep -q -- --smart &&
    alias procs='procs --smart'

alias din='din ${DIN_OPTS[@]}'

cpr() {
    rsync -a -hh --partial --info=stats1,progress2 --modify-window=1 "$@"
}

mvr() {
    rsync -a -hh --partial --info=stats1,progress2 --modify-window=1 --remove-source-files "$@"
}

command -v rifle &>/dev/null &&
rifle()
{
    command rifle "${@:-.}"
}

if [ "$(tmux -V | awk 'NR==1 {print ($2+0 < 3.1)}')" = 1 ]; then
    alias tmux="tmux -f ~/.config/tmux/tmux.conf"
fi

tmux-rename-wrapper() {
    if [[ -t 1 ]]; then
        local pane=$(tmux display-message -p '#{pane_id}')
        local auto=$(tmux show-option -t "$pane" -wqv automatic-rename)
        local name=$(tmux display-message -t "$pane" -p '#W')
        tmux rename-window -t "$pane" "${(@)argv[$#]/.*/}"
        {
            "$@"
        } always {
            (( $? != 0 )) && reset
            tmux rename-window -t "$pane" "$name"
            if [[ $auto ]];then
                tmux set-option -t "$pane" -wq automatic-rename "$auto"
            else
                tmux set-option -t "$pane" -wuq automatic-rename
            fi
        }
    else
        "$@"
    fi
}

sr() {
    tmux-rename-wrapper command s "$@"
}

sshr() {
    tmux-rename-wrapper command ssh "$@"
}

waypiper() {
    if [[ $1 == ssh && $# == 2 ]]; then
        tmux-rename-wrapper command waypipe "$@"
    else
        command waypipe "$@"
    fi
}

st() {
    if [[ -t 1 ]]; then
        tmux new-window -n "${(@)argv[$#]/.*/}" \
            "GPG_TTY=\$(tty) command s $(printf "%q " "${@}")"
    else
        command s "$@"
    fi
}

ssht() {
    if [[ -t 1 ]]; then
        tmux new-window -n "${(@)argv[$#]/.*/}" \
            "GPG_TTY=\$(tty) command ssh $(printf "%q " "${@}")"
    else
        command ssh "$@"
    fi
}

waypipet() {
    if [[ -t 1 && $1 == ssh && $# == 2 ]]; then
        tmux new-window -n "${(@)argv[$#]/.*/}" \
            "GPG_TTY=\$(tty) command waypipe $(printf "%q " "${@}")"
    else
        command waypipe "$@"
    fi
}

if [[ -n "${TMUX}" ]]; then
    alias s=sr
    alias ssh=sshr
    alias waypipe=waypiper
fi

# In Neovim's :terminal, hide tmux from Claude Code: it would wrap OSC 52 in
# tmux passthrough, which the terminal cannot parse and prints on the screen.
if [[ -n "${NVIM}" && -n "${TMUX}" ]]; then
    alias claude='env -u TMUX -u TMUX_PANE claude'
fi

# Global aliases
alias -g C='|tclip'
alias -g G='|rg'
alias -g H='|head'
alias -g I='|iconv'
alias -g L='|less'
alias -g LL='2>&1|less'
alias -g V='|vi -'
alias -g M='|vi +"setlocal ft=markdown" -'
alias -g S='|sort'
alias -g T='|tail'
alias -g W='|wc'
alias -g X0='|xargs -0'
alias -g X='|xargs'
alias -g N='>/dev/null'
alias -g NN='>/dev/null 2>&1'
