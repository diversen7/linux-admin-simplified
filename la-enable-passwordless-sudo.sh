#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 USERNAME" >&2
    exit 2
fi
username=$1
# Keep the username literal in sudoers and the drop-in filename.
case $username in
    ''|[!a-z_]*|*[!a-z0-9_-]*)
        echo 'Use a lowercase username containing letters, digits, underscores or hyphens.' >&2
        exit 2 ;;
esac
if [ "$(id -u)" != 0 ]; then
    echo 'Run this command as root.' >&2
    exit 1
fi
id -- "$username" >/dev/null

directory=/etc/sudoers.d
rule=$directory/$username
if [ -e "$rule" ] || [ -L "$rule" ]; then
    printf '%s already exists. Aborting.\n' "$rule" >&2
    exit 1
fi
temp=$(mktemp "$directory/.la-nopasswd.XXXXXXXX")
trap 'rm -f -- "$temp"' EXIT
trap 'exit 1' HUP INT TERM

printf '%s ALL=(ALL:ALL) NOPASSWD: ALL\n' "$username" > "$temp"
chown root:root "$temp"
chmod 0440 "$temp"
visudo -cf "$temp" >/dev/null
# Publish the checked file atomically, preserving any conflicting local rule.
ln -T -- "$temp" "$rule"
printf 'Passwordless sudo rule for %s installed at %s.\n' "$username" "$rule"
