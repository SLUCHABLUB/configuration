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

{{#if pam_modules}}
    # The login command is a known command that links PAM.
    login_command="$(command -v login)"
    # You might have multiple PAM sos installed but this is the canonical one.
    pam_library="$(ldd "$login_command" 2>/dev/null |
        while read -r name arrow path address; do
            case "$name" in
            libpam.so.*) echo "$path" ;;
            esac
        done)"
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

{{#if dotter.packages.fstab}}
    # A broken fstab can stop the machine from booting, but it is not deployed from here, so it is only warned about.
    if ! fstab_errors="$(findmnt --verify 2>&1)"
    then
        echo "/etc/fstab has errors:" >&2
        printf '%s\n' "$fstab_errors" >&2
    fi

    findmnt --list --noheadings --output SOURCE,TARGET |
        while read -r source target
        do
            case "$source" in
            /dev/loop*) continue ;;
            /dev/*) ;;
            *) continue ;;
            esac

            case "$target" in
            /run/media/* | /media/*) continue ;;
            esac

            if ! findmnt --fstab --noheadings --mountpoint "$target" >/dev/null
            then
                echo "$target is mounted from $source, but /etc/fstab does not list it" >&2
            fi
        done

    swapon --show=NAME --noheadings |
        while read -r swap
        do
            if ! findmnt --fstab --noheadings --types swap --source "$swap" >/dev/null
            then
                echo "$swap is used as swap, but /etc/fstab does not list it" >&2
            fi
        done
{{/if}}

{{#if (and dotter.packages.grub dotter.packages.systemd)}}
    # The boot enables EFI pstore.
    if ! systemctl is-enabled --quiet systemd-pstore
    then
        echo "grub saves kernel crashes in EFI variables, but systemd-pstore, which moves them to /var/lib/systemd/pstore, is not enabled" >&2
    fi
{{/if}}

if [ "$missing" = true ]
then
    exit 1
fi
