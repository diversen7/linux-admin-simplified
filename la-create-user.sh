#!/bin/sh
set -eu

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    echo "Usage: $0 USERNAME" >&2
    exit 2
fi

username=$1
printf 'Ny brugerkonto: %s\n' "$username"
printf '%s\n' '1) Opret med hjemmemappe og adgangskode.' \
    '2) Opret med hjemmemappe og låst adgangskodelogin.'
printf 'Vælg 1 eller 2, eller tryk Enter for at annullere: '
IFS= read -r choice || exit 1

case $choice in
    1|2) useradd -m -s /bin/bash -- "$username" ;;
    '') echo 'Annulleret.'; exit 0 ;;
    *) echo 'Ugyldigt valg. Annulleret.' >&2; exit 2 ;;
esac

if [ "$choice" = 1 ]; then
    printf 'Kontoen er oprettet. Sæt adgangskoden nu eller senere med sudo passwd -- %s\n' "$username"
    exec passwd -- "$username"
fi
echo 'Kontoen er oprettet med låst adgangskodelogin.'
