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

{{#if dotter.packages.librewolf}}
    # The interface's style has to be in each profile's chrome directory, and profiles have random names,
    # so every profile links to the shared one.
    for profile in "${XDG_CONFIG_HOME:-$HOME/.config}"/librewolf/librewolf/*/
    do
        if [ -e "$profile/prefs.js" ] && [ ! -e "$profile/chrome" ]
        then
            ln -s ../chrome "$profile/chrome"
        elif [ -e "$profile/prefs.js" ] && [ ! -L "$profile/chrome" ]
        then
            echo "$profile/chrome already exists, so it is left alone" >&2
        fi
    done
{{/if}}
