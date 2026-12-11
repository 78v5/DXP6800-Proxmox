#!/usr/bin/env bash
set -Eeuo pipefail

FILE=/usr/share/pve-manager/js/PveMods_PveNodeStatusView.js
DIVERT="${FILE}.distrib"
VERSION=$(dpkg-query -W -f='${Version}' pve-mods 2>/dev/null || true)

if [[ $EUID -ne 0 ]]; then echo "Run as root." >&2; exit 1; fi
if [[ "$VERSION" != "2.3.2" ]]; then
    echo "This installer is validated only for pve-mods 2.3.2 (found: ${VERSION:-not installed})." >&2
    exit 1
fi
if [[ ! -f "$FILE" ]]; then echo "Renderer not found: $FILE" >&2; exit 1; fi
if ! dpkg-query -S "$FILE" 2>/dev/null | grep -q '^pve-mods:'; then
    echo "Renderer is not owned by pve-mods; refusing to divert." >&2
    exit 1
fi

BACKUP_DIR=/root/dxp6800-pve-mods-backups
install -d -m 0700 "$BACKUP_DIR"

if ! dpkg-divert --list "$FILE" | grep -qF "$FILE"; then
    cp -a "$FILE" "$BACKUP_DIR/PveMods_PveNodeStatusView.js.$(date +%Y%m%d-%H%M%S).original"
    dpkg-divert --local --add --rename --divert "$DIVERT" "$FILE"
fi

if [[ ! -f "$FILE" && -f "$DIVERT" ]]; then cp -a "$DIVERT" "$FILE"; fi

python3 - "$FILE" <<'PY'
import re
import sys
from pathlib import Path

p = Path(sys.argv[1])
s = p.read_text()
if "const sensorAliases = {" in s:
    print("Sensor aliases already present; no edit needed.")
    raise SystemExit(0)

start = s.find("renderer: function(otherInfo)")
if start < 0:
    raise SystemExit("Could not find otherThermals renderer; file unchanged.")
end = s.find("\n        },", start)
if end < 0:
    raise SystemExit("Could not find renderer boundary; file unchanged.")
section = s[start:end]

rows = list(re.finditer(r"(?m)^([ \t]*)let rows = \[\];$", section))
if len(rows) != 1:
    raise SystemExit("Unexpected renderer structure; file unchanged.")
indent = rows[0].group(1)
replacement = f"""{indent}const sensorAliases = {{
{indent}    'acpitz-acpi-0': 'ACPI Thermal Zone',
{indent}    'enp87s0-pci-5800': 'Ethernet Controller (enp87s0)',
{indent}    'enp88s0-pci-5900': 'Ethernet Controller (enp88s0)',
{indent}    'it8613-isa-0a30': 'ITE IT8613E Super I/O',
{indent}}};

{indent}let rows = [];"""
section = section[:rows[0].start()] + replacement + section[rows[0].end():]
old = "? sensorObj.label.trim() : sensorKey;"
new = "? sensorObj.label.trim() : (sensorAliases[sensorKey] || sensorKey);"
if section.count(old) != 1:
    raise SystemExit("Unexpected adapter-label expression; file unchanged.")
section = section.replace(old, new, 1)
s = s[:start] + section + s[end:]

tmp = p.with_suffix(p.suffix + ".tmp")
tmp.write_text(s)
tmp.chmod(p.stat().st_mode)
tmp.replace(p)
print("Added four presentation-only sensor aliases.")
PY

if command -v node >/dev/null 2>&1; then node --check "$FILE"; else echo "Node.js is required to syntax-check the renderer." >&2; exit 1; fi
systemctl restart pveproxy

echo "Aliases installed. Refresh the Proxmox UI with Ctrl+F5."
