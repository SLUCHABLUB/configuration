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

{{#if fonts}}
    {{#each fonts as |names package|}}
        {{#each names as |font|}}
            if [ -z "$(fc-list ":family={{font}}" family)" ]
            then
                echo "{{package}} needs the font {{font}}, which is not installed" >&2
                missing=true
            fi
        {{/each}}
    {{/each}}
{{/if}}

# Succeeds if a path exists in any of the data directories.
has_data() (
    path="$1"
    IFS=:
    set -o noglob

    for directory in ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
    do
        if [ -e "$directory/$path" ]
        then
            return 0
        fi
    done

    return 1
)

{{#if portals}}
    {{#each portals as |names package|}}
        {{#each names as |portal|}}
            if ! has_data "xdg-desktop-portal/portals/{{portal}}.portal"
            then
                echo "{{package}} needs the {{portal}} portal, which is not installed" >&2
                missing=true
            fi
        {{/each}}
    {{/each}}
{{/if}}

{{#if gtk_themes}}
    {{#each gtk_themes as |names package|}}
        {{#each names as |theme|}}
            if ! has_data "themes/{{theme}}"
            then
                echo "{{package}} needs the GTK theme {{theme}}, which is not installed" >&2
                missing=true
            fi
        {{/each}}
    {{/each}}
{{/if}}

{{#if libraries}}
    # The libraries that the dynamic linker knows about, one name per line.
    known_libraries="$(ldconfig -p | while read -r name rest; do echo "$name"; done)"

    {{#each libraries as |names package|}}
        {{#each names as |library|}}
            if ! printf '%s\n' "$known_libraries" | grep --quiet --line-regexp --fixed-strings "{{library}}"
            then
                echo "{{package}} needs the library {{library}}, which is not installed" >&2
                missing=true
            fi
        {{/each}}
    {{/each}}
{{/if}}

{{#if files}}
    {{#each files as |paths package|}}
        {{#each paths as |path|}}
            if [ ! -e "{{path}}" ]
            then
                echo "{{package}} needs {{path}}, which does not exist" >&2
                missing=true
            fi
        {{/each}}
    {{/each}}
{{/if}}

# Succeeds if a program of this user is running, matched by its file name at the start of a command line.
# The full command line is matched since process names are cut off at 15 characters.
has_process() {
    pgrep -u "$(id -u)" -f "(^|/)$1( |\$)" >/dev/null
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

{{#if sockets}}
    {{#each sockets as |paths package|}}
        {{#each paths as |path|}}
            if [ ! -S "{{path}}" ]
            then
                echo "{{package}} expects a socket at {{path}}, which there is not" >&2
            fi
        {{/each}}
    {{/each}}
{{/if}}

if [ "$missing" = true ]
then
    exit 1
fi
