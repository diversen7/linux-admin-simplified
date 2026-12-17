#!/bin/sh
set -eu

if [ "$#" -ne 0 ]; then
    echo "Usage: $0" >&2
    exit 2
fi
if [ "$(id -u)" != 0 ]; then
    echo 'Run this command as root.' >&2
    exit 1
fi

directory=/etc/ssh/sshd_config.d
config=$directory/00-local.conf
if [ -e "$config" ] || [ -L "$config" ]; then
    printf 'Warning: %s already exists. No changes made.\n' "$config" >&2
    exit 1
fi

temp=$(mktemp "$directory/.la-ssh.XXXXXXXX")
trap 'rm -f -- "$temp"' EXIT
trap 'exit 1' HUP INT TERM
cat > "$temp" <<'EOF'
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
EOF

# Publish the complete file without replacing a path created in the meantime.
ln -T -- "$temp" "$config"
printf 'Created %s. SSH has not been reloaded.\n' "$config"
echo 'Verify SSH key access for a non-root sudo user before reloading SSH.'
echo 'To validate and reload, run sudo sshd -t && sudo systemctl reload ssh'
