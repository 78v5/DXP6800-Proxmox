#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ${EUID} -ne 0 ]]; then
    echo "Run as root." >&2
    exit 1
fi

if ! modinfo drivetemp >/dev/null 2>&1; then
    echo "The running kernel does not provide drivetemp." >&2
    exit 1
fi

modprobe drivetemp
install -d -m 0755 /etc/modules-load.d
printf '%s\n' drivetemp > /etc/modules-load.d/drivetemp.conf

if ! sensors | grep -q '^drivetemp-'; then
    echo "drivetemp loaded, but no drivetemp sensor adapter appeared. Check drive/controller support." >&2
    exit 1
fi

echo "drivetemp loaded and configured for boot-time loading."
sensors | grep -A4 '^drivetemp-'
