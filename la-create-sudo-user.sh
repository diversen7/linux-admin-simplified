#!/bin/sh
set -eu

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ] || [ -z "$1" ]; then
    echo "Usage: $0 USERNAME [PUBLIC_KEY]" >&2
    exit 2
fi
username=$1
case $username in
    */*|.|..) echo 'Ugyldigt brugernavn.' >&2; exit 2 ;;
esac
if [ "$(id -u)" != 0 ]; then
    echo 'Kør kommandoen som root.' >&2
    exit 1
fi
if ! command -v sudo >/dev/null || ! getent group sudo >/dev/null; then
    echo 'Kommandoen kræver sudo og gruppen sudo.' >&2
    exit 1
fi
base=$(useradd -D | sed -n 's/^HOME=//p')
case $base in
    /*) ;;
    *) echo 'Kunne ikke finde standardplaceringen for hjemmemapper.' >&2; exit 1 ;;
esac
user_home=$base/$username
if id -- "$username" >/dev/null 2>&1 || [ -e "$user_home" ] || [ -L "$user_home" ]; then
    echo 'Brugeren eller hjemmemappen findes allerede.' >&2
    exit 1
fi

if [ "$#" -eq 2 ]; then
    key=$2
else
    printf 'Indsæt én offentlig OpenSSH-nøgle for %s: ' "$username"
    IFS= read -r key || exit 1
fi
case $key in
    *'
'*|*"$(printf '\r')"*) echo 'Angiv nøglen på én linje.' >&2; exit 2 ;;
esac
# Validate only the key type and blob so authorized_keys options cannot be supplied.
public_key=$(printf '%s\n' "$key" | awk 'NF >= 2 { print $1, $2 }')
if ! printf '%s\n' "$public_key" | ssh-keygen -lf /dev/stdin; then
    echo 'Ugyldig offentlig nøgle.' >&2
    exit 2
fi

printf '%s\n' '1) Opret med adgangskode.' \
    '2) Opret uden adgangskode. Hvis sudo kræver adgangskode, kan brugeren ikke bruge sudo endnu.'
printf 'Vælg 1 eller 2, eller tryk Enter for at annullere: '
IFS= read -r choice || exit 1
case $choice in
    1|2) ;;
    '') echo 'Annulleret.'; exit 0 ;;
    *) echo 'Ugyldigt valg. Annulleret.' >&2; exit 2 ;;
esac

useradd -m -d "$user_home" -s /bin/bash -- "$username"
trap 'echo "Opsætningen blev afbrudt. Kontoen $username er oprettet. Kontrollér den før næste forsøg." >&2' EXIT
# Write as the account owner so home-directory paths are never followed as root.
printf '%s\n' "$key" | runuser -u "$username" -- sh -ec '
    umask 077
    cd -- "$1"
    if [ ! -d .ssh ]; then mkdir .ssh; fi
    [ ! -L .ssh ]
    chmod 700 .ssh
    set -C
    [ ! -e .ssh/authorized_keys ] && [ ! -L .ssh/authorized_keys ] || exit 1
    cat > .ssh/authorized_keys
' sh "$user_home"
if [ "$choice" = 1 ]; then
    passwd -- "$username"
fi
usermod -aG sudo -- "$username"
trap - EXIT
printf 'Brugeren %s er oprettet med SSH-nøgle og tilføjet til gruppen sudo.\n' "$username"
