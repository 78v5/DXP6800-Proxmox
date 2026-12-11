#!/usr/bin/env bash
set -Eeuo pipefail

FILE=/usr/share/pve-manager/js/PveMods_PveNodeStatusView.js
DIVERT="${FILE}.distrib"
BACKUP_DIR=/root/dxp6800-pve-mods-backups

if [[ $EUID -ne 0 ]]; then echo "Run as root." >&2; exit 1; fi
if ! dpkg-divert --list "$FILE" | grep -qF "$FILE"; then
    echo "No local diversion found for $FILE."; exit 0
fi
if [[ ! -f "$DIVERT" ]]; then
    echo "Diverted package file is missing: $DIVERT. Refusing to remove diversion." >&2
    exit 1
fi

install -d -m 0700 "$BACKUP_DIR"
if [[ -f "$FILE" ]]; then
    cp -a "$FILE" "$BACKUP_DIR/PveMods_PveNodeStatusView.js.custom.$(date +%Y%m%d-%H%M%S)"
    rm -f "$FILE"
fi

dpkg-divert --local --remove --rename --divert "$DIVERT" "$FILE"
node --check "$FILE"
systemctl restart pveproxy

echo "Restored package-managed renderer. Custom version saved under $BACKUP_DIR."
