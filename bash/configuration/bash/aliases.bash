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

# If niri is not run as a session, it will not start D-Bus and then e.g. idle inhibition will break.
# niri-session also starts the service manager's graphical session, which e.g. the GNOME portal requires.
niri() {
    if [ $# -eq 0 ] && [ -z "${NIRI_SOCKET-}" ]
    then
        command niri-session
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
