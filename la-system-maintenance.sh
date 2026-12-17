#!/bin/sh
# Install locally on each server and run from root's crontab.
set -eu
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
export DEBIAN_FRONTEND=noninteractive
umask 022

case "$#:${1:-}" in
    0:|1:--check|1:--reboot) ;;
    *) echo "Usage: $0 [--check | --reboot]" >&2; exit 2 ;;
esac
mode=${1:-upgrade}

log() {
    printf '%s %s\n' "$(date -u +%FT%TZ)" "$*"
}

step=setup
trap 'rc=$?; if [ "$rc" -ne 0 ]; then log "FAILED step=$step exit=$rc" >&2; fi' EXIT
log "START mode=$mode"
[ "$(id -u)" = 0 ] || { log "Run as root"; exit 1; }

step=lock
exec 9>/run/system-maintenance.lock
flock -n 9 || { log "Maintenance already running or lock unavailable"; exit 1; }

audit_packages() {
    step=dpkg-audit
    # dpkg can report incomplete packages with exit status zero.
    report=$(dpkg --audit)
    if [ -n "$report" ]; then
        printf '%s\n' "$report" >&2
        exit 1
    fi
}

step=disk
df -h / /var /boot
audit_packages

if [ "$mode" = --check ]; then
    step=simulation
    apt-get --simulate upgrade
    if [ -f /run/reboot-required ]; then log "Reboot required"; fi
    log "OK check only"
    exit 0
fi

step=update
attempt=1
while :; do
    log "Update package lists attempt=$attempt"
    if apt-get --error-on=any -o Acquire::Retries=3 update; then
        break
    else
        rc=$?
    fi
    [ "$attempt" -lt 3 ] || exit "$rc"
    sleep 60
    attempt=$((attempt + 1))
done

run_apt() {
    step=$1
    log "Running $step"
    apt-get -y -o DPkg::Lock::Timeout=300 \
        -o Dpkg::Options::=--force-confdef \
        -o Dpkg::Options::=--force-confold "$step"
}

run_apt upgrade
run_apt autoremove
audit_packages

if [ ! -f /run/reboot-required ]; then
    log "OK no reboot required"
elif [ "$mode" = --reboot ]; then
    step=reboot
    log "Maintenance complete, requesting reboot"
    /usr/sbin/reboot
    log "OK reboot requested"
else
    log "OK reboot required but deferred"
fi
