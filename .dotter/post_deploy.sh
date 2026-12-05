#!/bin/sh

# shellcheck disable=all

{{#if dotter.packages.bat}}
bat cache --build
{{/if}}

{{#if dotter.packages.kitty}}
# Kitty's terminfo leaves out clearing the scrollback (E3), so that clear keeps it.
# The description is renamed to mark the copy, and because tic warns about one-word descriptions.
{
    env -u TERMINFO infocmp -x xterm-kitty |
        sed 's/^\(xterm-kitty|.*\),$/\1 with scrollback clearing,/'
    printf '\tE3=\\E[3J,\n'
} | tic -x -o "${XDG_DATA_HOME:-$HOME/.local/share}/terminfo" /dev/stdin
{{/if}}
