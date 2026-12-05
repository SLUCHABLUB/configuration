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

{{#if pam_modules}}
# PAM loads its modules from the security directory next to its own library.
# Asking which libpam login loads, rather than the library cache, picks the one of the right architecture.
pam_library="$(ldd "$(command -v login)" 2>/dev/null | sed -n 's/^.*libpam\.so\.[0-9]* => \(.*\) (.*$/\1/p')"
pam_module_directory="$(dirname "$pam_library")/security"

if [ -z "$pam_library" ]
then
    echo "Cannot find the directory of PAM's modules, since login does not load libpam" >&2
    missing=true
fi
{{/if}}

{{#each pam_modules as |names package|}}
{{#each names as |module|}}
if [ -n "$pam_library" ] && [ ! -e "$pam_module_directory/{{module}}" ]
then
    echo "{{package}} needs the PAM module {{module}}, which is not installed" >&2
    missing=true
fi
{{/each}}
{{/each}}

if [ "$missing" = true ]
then
    exit 1
fi
