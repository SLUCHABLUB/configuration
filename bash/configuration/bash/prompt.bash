eval "$(starship init bash)"

# Readline measures each character on its own, so a joined emoji counts wider than kitty draws it.
# Marking each joiner and the character it joins as invisible makes the widths match.
mark_joined_characters_invisible() {
    local joiner=$'\u200d'
    local rest="$PS1"
    local result=''

    while [[ "$rest" == *"$joiner"* ]]
    do
        result+="${rest%%"$joiner"*}"
        rest="${rest#*"$joiner"}"
        result+="\\[$joiner${rest:0:1}\\]"
        rest="${rest:1}"
    done

    PS1="$result$rest"
}

PROMPT_COMMAND+=('mark_joined_characters_invisible')
