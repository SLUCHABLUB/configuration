completions_file='/usr/share/bash-completion/bash_completion'

if [[ ! ${BASH_COMPLETION_VERSINFO:-} && -f "$completions_file" ]]
then
    # shellcheck source=/dev/null
    source "$completions_file"
fi

unset completions_file
