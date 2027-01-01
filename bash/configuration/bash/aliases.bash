alias ..='cd ..'
alias cat='bat --paging=never'
alias cdtmp='cd "$(mktemp -d)"'
alias du='dust'
alias fetch='fastfetch'
alias icat='kitten icat'
alias ide='zeditor'
alias grep='grep --color=auto'
alias ls='eza'
alias open='xdg-open'
alias rg='rg -S'

# If niri is not run as a session, it will not tell D-Bus about itself and then e.g. the portals will break.
# niri-session is not used since it needs a dinit service for niri, which would run it outside of the login session.
niri() {
    if [ $# -eq 0 ] && [ -z "${NIRI_SOCKET-}" ]
    then
        if [ ! -S "${XDG_RUNTIME_DIR-}/bus" ]
        then
            echo "There is no session bus, is the user's dinit running?" >&2
            return 1
        fi

        command niri --session
    else
        command niri "$@"
    fi
}

# Evil aliases

alias la='ls -A'
alias ll='ls -lh'
alias lla='ls -lhA'
alias py='python3'

# Safety aliases

alias cp='cp -i'
alias mv='mv -i'
alias rm='sl'

# Fun aliases

# like `sl` but for `cd`
alias cs='cowsay'
