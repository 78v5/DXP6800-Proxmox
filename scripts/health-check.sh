#!/usr/bin/env bash
set -u

section() { printf '\n===== %s =====\n' "$1"; }

section 'SYSTEM'
printf 'Model: '; dmidecode -s system-product-name 2>/dev/null || true
printf 'Kernel: '; uname -r
pveversion -v 2>/dev/null | head -n 8 || true

section 'SENSOR PACKAGE'
dpkg-query -W -f='${binary:Package} ${Version}\n' lm-sensors 2>/dev/null || true
command -v sensors || true

section 'HWMON ADAPTERS'
for h in /sys/class/hwmon/hwmon*; do
    [[ -r "$h/name" ]] || continue
    printf '%s: %s\n' "$h" "$(cat "$h/name")"
    for f in "$h"/fan*_input; do
        [[ -r "$f" ]] || continue
        printf '  %s=%s RPM\n' "$(basename "$f")" "$(cat "$f")"
    done
done

section 'SENSORS'
if command -v sensors >/dev/null 2>&1; then sensors; else echo 'sensors command unavailable'; fi

section 'DRIVETEMP'
modinfo -n drivetemp 2>/dev/null || true
lsmod | grep '^drivetemp' || true

section 'IT87 DKMS'
dkms status -m it87 2>/dev/null || true
modinfo -n it87 2>/dev/null || true
lsmod | grep '^it87' || true

section 'PVE-MODS'
dpkg-query -W -f='${Version}\n' pve-mods 2>/dev/null || true
CONF=/etc/pve-mods/conf.d/node_info.conf
if [[ -r "$CONF" ]]; then
    grep -E '^enable_(cpu|hdd_temp|nvme_temp|other_temp|fan_speed)=' "$CONF" || true
fi
