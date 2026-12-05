#!/bin/sh

# Removes the links in the home directory that the post-deploy hook makes for bash.
# Links that point anywhere else are left alone, in case they were replaced by hand.

configuration="${XDG_CONFIG_HOME:-$HOME/.config}/bash"

for name in bashrc bash_login
do
    link="$HOME/.$name"

    if [ -L "$link" ] && [ "$(readlink "$link")" = "$configuration/$name" ]
    then
        rm "$link"
    fi
done
