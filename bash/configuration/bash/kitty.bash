# Sets a user variable of the kitty window, or removes it when no value is given.
set_kitty_variable() {
    if [ "$TERM" != 'xterm-kitty' ]
    then
        return
    fi

    if [ $# -ge 2 ]
    then
        printf '\e]1337;SetUserVar=%s=%s\a' "$1" "$(printf '%s' "$2" | base64 | tr -d '\n')"
    else
        printf '\e]1337;SetUserVar=%s\a' "$1"
    fi
}

PROMPT_COMMAND+=('set_kitty_variable handles clear')
PS0+="\$(set_kitty_variable handles)"

if [ "$TERM" = 'xterm-kitty' ]
then
    alias ssh='kitten ssh'
fi
