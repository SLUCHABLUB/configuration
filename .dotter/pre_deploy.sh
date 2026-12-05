#!/bin/sh

# shellcheck disable=all

missing=false

{{#each commands as |names package|}}
    {{#each names as |command|}}
        {{#unless (is_executable command)}}
            echo "{{package}} needs {{command}}, which is not installed" >&2
            missing=true
        {{/unless}}
    {{/each}}
{{/each}}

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

if [ "$missing" = true ]
then
    exit 1
fi
