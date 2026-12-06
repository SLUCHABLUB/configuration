#!/bin/sh

# shellcheck disable=all

missing=false

{{#if commands}}
    {{#each commands as |names package|}}
        {{#each names as |command|}}
            {{#unless (is_executable command)}}
                echo "{{package}} needs {{command}}, which is not installed" >&2
                missing=true
            {{/unless}}
        {{/each}}
    {{/each}}
{{/if}}

{{#if pam_modules}}
    # The login command is a known command that links PAM.
    login_command="$(command -v login)"
    # You might have multiple PAM sos installed but this is the canonical one.
    pam_library="$(ldd "$login_command" 2>/dev/null | sed -n 's/^.*libpam\.so\.[0-9]* => \(.*\) (.*$/\1/p')"
    pam_module_directory="$(dirname "$pam_library")/security"

    if [ -z "$pam_library" ]
    then
        echo "Cannot find the directory of PAM's modules, since login does not load libpam" >&2
        missing=true
    fi

    {{#each pam_modules as |names package|}}
        {{#each names as |module|}}
            if [ -n "$pam_library" ] && [ ! -e "$pam_module_directory/{{module}}" ]
            then
                echo "{{package}} needs the PAM module {{module}}, which is not installed" >&2
                missing=true
            fi
        {{/each}}
    {{/each}}
{{/if}}

# Succeeds if a program is running, matched by its file name at the start of a command line.
# The full command line is matched since process names are cut off at 15 characters.
has_process() {
    pgrep -f "(^|/)$1( |\$)" >/dev/null
}

{{#if processes}}
    {{#each processes as |names package|}}
        {{#each names as |process|}}
            if ! has_process "{{process}}"
            then
                echo "{{package}} expects {{process}} to be running, which it is not" >&2
            fi
        {{/each}}
    {{/each}}
{{/if}}

if [ "$missing" = true ]
then
    exit 1
fi
