#!/bin/sh

# shellcheck disable=all

{{#if dotter.packages.bash}}
    # Bash only reads its configuration from the home directory.
    ln -sfn "${XDG_CONFIG_HOME:-$HOME/.config}/bash/bashrc" "$HOME/.bashrc"
    ln -sfn "${XDG_CONFIG_HOME:-$HOME/.config}/bash/bash_login" "$HOME/.bash_login"
{{else}}
    sh .dotter/remove_bash_links.sh
{{/if}}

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

