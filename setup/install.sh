#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
mode=${1---system}
if [ "$#" -gt 1 ]; then
    echo "Usage: $0 [--system|--user]" >&2
    exit 2
fi
case $mode in
    --system|--user) ;;
    *) echo "Usage: $0 [--system|--user]" >&2; exit 2 ;;
esac
if [ "$mode" = --system ]; then
    if [ "$(id -u)" != 0 ]; then
        echo 'Run the system installation with sudo.' >&2
        exit 1
    fi
    bin_dir=/usr/local/bin
    mkdir -p -- "$bin_dir"
    install -o root -g root -m 755 -- "$project_dir"/la-*.sh "$bin_dir/"
    printf 'Installed commands in %s.\n' "$bin_dir"
    exit 0
fi

: "${HOME:?Set HOME to the target user's home directory}"
bin_dir=$HOME/bin
mkdir -p -- "$bin_dir"
for script in "$project_dir"/*.sh; do
    install -m 755 -- "$script" "$bin_dir/"
done

profile=$HOME/.profile
login_shell=${SHELL:-/bin/sh}
case ${login_shell##*/} in
    bash)
        for name in .bash_profile .bash_login; do
            if [ -f "$HOME/$name" ]; then
                profile=$HOME/$name
                break
            fi
        done
        ;;
    zsh) profile=${ZDOTDIR:-$HOME}/.zprofile ;;
esac

marker='# linux-admin-simplified: user commands'
if ! grep -qxF "$marker" "$profile" 2>/dev/null; then
    printf '\n%s\n' "$marker" >> "$profile"
    cat >> "$profile" <<'PROFILE'
case ":${PATH-}:" in
    *:"$HOME/bin":*) ;;
    *) export PATH="$HOME/bin${PATH:+:$PATH}" ;;
esac
PROFILE
fi

printf 'Installed commands in %s. Log in again to load %s.\n' "$bin_dir" "$profile"
