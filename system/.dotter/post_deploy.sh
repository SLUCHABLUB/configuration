#!/bin/sh
# shellcheck disable=all

set -eu

# True when the output is missing or older than the input.
# The inputs are symlinks into the repository, and -nt follows them.
stale() {
    input="$1"
    output="$2"

    [ -e "$input" ] || return 1
    [ ! -e "$output" ] || [ "$input" -nt "$output" ]
}

{{#if dotter.packages.locale}}
    if stale /etc/locale.gen /usr/lib/locale/locale-archive; then
        echo "Generating locales."
        locale-gen
    fi
{{/if}}

{{#if dotter.packages.mkinitcpio}}
    if stale /etc/mkinitcpio.conf /boot/initramfs-linux.img; then
        echo "Rebuilding the initramfs."
        mkinitcpio -P
    fi
{{/if}}

{{#if dotter.packages.grub}}
    # The kernel command line also depends on the system, such as where the swap file is, so it is compared as well.
    expected_command_line="$(. /etc/default/grub && echo "$GRUB_CMDLINE_LINUX")"

    if stale /etc/default/grub /boot/grub/grub.cfg ||
        ! grep --quiet --fixed-strings -- "$expected_command_line" /boot/grub/grub.cfg; then
        echo "Regenerating the GRUB configuration."
        grub-mkconfig -o /boot/grub/grub.cfg
    fi
{{/if}}

{{#if (or dotter.packages.udev dotter.packages.joycond)}}
    echo "Reloading udev rules."
    udevadm control --reload
{{/if}}

{{#if dotter.packages.sysctl}}
    echo "Applying kernel parameters."
    sysctl --quiet --system
{{/if}}

{{#if dotter.packages.docker}}
    if dinitctl --quiet is-started dockerd; then
        echo "Restarting docker."
        dinitctl restart dockerd
    fi
{{/if}}

{{#if dotter.packages.hostname}}

    {{#if hostname}}
        current_hostname="$(cat /etc/hostname 2>/dev/null || true)"

        if [ "$current_hostname" != "{{hostname}}" ]; then
            echo "Setting the host name from $current_hostname to {{hostname}}."
            echo "{{hostname}}" > /etc/hostname
            echo "{{hostname}}" > /proc/sys/kernel/hostname
        fi
    {{else}}
        echo "No host name is set, so it is left as $(cat /proc/sys/kernel/hostname)." >&2
        echo "Set the 'hostname' variable in local.toml." >&2
    {{/if}}

{{/if}}

{{#if dotter.packages.timezone}}
    zones=/usr/share/zoneinfo
    current_timezone="$(readlink /etc/localtime || true)"
    current_timezone="${current_timezone#*"$zones/"}"

    if [ "$current_timezone" != "{{timezone}}" ]; then
        echo "Setting the timezone from $current_timezone to {{timezone}}."

        if [ ! -f "$zones/{{timezone}}" ]; then
            echo "There is no timezone called {{timezone}}." >&2
            exit 1
        fi

        ln -sfn "$zones/{{timezone}}" /etc/localtime
    fi
{{/if}}

{{#if dotter.packages.librewolf}}
    # This is the path used by the Arch package.
    bundled_policies=/usr/lib/librewolf/distribution/policies.json
    local_policies=/etc/librewolf/policies/local.json
    merged_policies=/etc/librewolf/policies/policies.json

    if stale "$bundled_policies" "$merged_policies" || stale "$local_policies" "$merged_policies"; then
        echo "Merging LibreWolf's policies with the local ones."
        jq --slurp '.[0] * .[1]' "$bundled_policies" "$local_policies" > "$merged_policies"
    fi
{{/if}}

{{#if dotter.packages.users}}
    # Creates the account, with its home directory, if it does not exist yet.
    create_account() {
        account="$1"
        home="$2"

        if getent passwd "$account" >/dev/null; then
            return 0
        fi

        echo "Creating the account $account."
        useradd --create-home --home-dir "$home" "$account"
    }

    # The home directory is only chosen when the account is created, since moving it is up to the user.
    check_home() {
        account="$1"
        home="$2"

        current_home="$(getent passwd "$account" | cut --delimiter=: --fields=6)"

        if [ "$current_home" != "$home" ]; then
            echo "The home directory of $account is $current_home rather than $home, leaving it alone." >&2
        fi
    }

    # chsh is the only supported way to write the shell field of /etc/passwd.
    set_login_shell() {
        account="$1"
        login_shell="$2"

        current_shell="$(getent passwd "$account" | cut --delimiter=: --fields=7)"

        if [ "$current_shell" = "$login_shell" ]; then
            return 0
        fi

        # On some systems, chsh only *warns* on invalid shells.
        if ! grep --quiet --line-regexp --fixed-strings "$login_shell" /etc/shells; then
            echo "$login_shell is not listed in /etc/shells." >&2
            exit 1
        fi

        if [ ! -x "$login_shell" ]; then
            echo "$login_shell is not executable." >&2
            exit 1
        fi

        echo "Changing the login shell for $account from $current_shell to $login_shell."
        chsh --shell "$login_shell" "$account"
    }

    # Succeeds if the account is in the group, either as its primary group or as a supplementary one.
    is_in_group() {
        account="$1"
        group="$2"

        id --name --groups "$account" | tr ' ' '\n' | grep --quiet --line-regexp --fixed-strings "$group"
    }

    # Adds the account to the listed groups, and reports the groups it is in that are not listed.
    # Groups are never removed, since losing one like wheel could lock the user out.
    set_groups() {
        account="$1"
        shift

        for group in "$@"; do
            if ! getent group "$group" >/dev/null; then
                echo "There is no group called $group, so $account is not added to it." >&2
            elif ! is_in_group "$account" "$group"; then
                echo "Adding $account to the group $group."
                usermod --append --groups "$group" "$account"
            fi
        done

        primary_group="$(id --name --group "$account")"

        for group in $(id --name --groups "$account"); do
            case " $primary_group $* " in
            *" $group "*) ;;
            *) echo "$account is in the group $group, which is not listed." >&2 ;;
            esac
        done
    }

    # passwd reports P for a usable password, NP for none and L for a locked one, which new accounts have.
    check_password() {
        account="$1"

        case "$(passwd --status "$account" | cut --delimiter=' ' --fields=2)" in
        NP) echo "$account has no password, so anyone can log in as it. Set one with passwd $account." >&2 ;;
        L) echo "$account has no usable password. Set one with passwd $account." >&2 ;;
        esac
    }

    {{#each users as |user account|}}
        home_directory="{{#if user.home}}{{user.home}}{{else}}/home/{{account}}{{/if}}"

        create_account "{{account}}" "$home_directory"
        check_home "{{account}}" "$home_directory"
        {{#if user.shell}}
            set_login_shell "{{account}}" "{{user.shell}}"
        {{/if}}
        set_groups "{{account}}"{{#if user.groups}}{{#each user.groups}} "{{this}}"{{/each}}{{/if}}
        check_password "{{account}}"
    {{/each}}
{{/if}}
