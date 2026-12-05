#!/usr/bin/env bash

[[ $- != *i* ]] && return

# The terminal driver turns some keys into actions before programs get them.
# Only interrupting, quitting, end of file (control + e) and the deletions are kept.
# Kitty sends ^C for control + i, ^\ for control + shift + e and ^W for alt + backspace.
if [ -t 0 ]
then
    stty \
        intr '^C'   `# 'End of Text', the universal interrupt byte.` \
        quit "^\\"  `# control + shift + e` \
        eof '^E'    `# control + e` \
        erase '^?'  `# backspace` \
        werase '^W' `# alt + backspace` \
        kill '^H'   `# control + backspace` \
        start undef \
        stop undef \
        susp undef \
        rprnt undef \
        lnext undef \
        discard undef \
        -ixon
fi

eval "$(starship init bash)"

# Sets a user variable of the kitty window, or removes it when no value is given.
set_kitty_variable() {
    if [ "$TERM" != 'xterm-kitty' ]
    then
        return
    fi

    if [ $# -ge 2 ]
    then
        printf '\e]1337;SetUserVar=%s=%s\a' "$1" "$(printf '%s' "$2" | base64 --wrap=0)"
    else
        printf '\e]1337;SetUserVar=%s\a' "$1"
    fi
}

PROMPT_COMMAND+=('set_kitty_variable handles clear')
PS0+="\$(set_kitty_variable handles)"

# Readline cannot exit the shell by itself.
bind -x '"\C-q": exit'

if [[ ! ${BASH_COMPLETION_VERSINFO:-} &&
     -f /usr/share/bash-completion/bash_completion ]]
then
    source /usr/share/bash-completion/bash_completion
fi

# Set up history

# Remove duplicates from the history.
HISTCONTROL=ignoredups:erasedups
# Append history when exiting the shell.
shopt -s histappend

# Aliases

alias ..='cd ..'
alias cat='bat --paging=never'
alias du='dust'
alias fetch='fastfetch'
alias icat='kitten icat'
alias ide='zeditor'
alias grep='grep --color=auto'
alias ls='eza'
alias open='xdg-open'
alias rg='rg -S'

[ "$TERM" = 'xterm-kitty' ] && alias ssh='kitten ssh'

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

# Ensure a success status
:
