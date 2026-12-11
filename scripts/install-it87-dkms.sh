#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ${EUID} -ne 0 ]]; then
    echo "Run as root." >&2
    exit 1
fi

KERNEL=$(uname -r)
BUILD_DIR="/usr/src/it87"
REPO="https://github.com/frankcrawford/it87.git"

for cmd in git dkms make gcc; do
    command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done

if [[ ! -f "/lib/modules/$KERNEL/build/Makefile" ]]; then
    echo "Matching kernel headers are missing: /lib/modules/$KERNEL/build/Makefile" >&2
    exit 1
fi

if [[ -e "$BUILD_DIR" ]]; then
    echo "$BUILD_DIR already exists. Review it and update manually; refusing to overwrite." >&2
    exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

git clone "$REPO" "$TMP/it87"
if [[ -n "${IT87_REF:-}" ]]; then
    git -C "$TMP/it87" checkout --detach "$IT87_REF"
fi

if [[ ! -x "$TMP/it87/dkms-install.sh" ]]; then
    echo "Upstream dkms-install.sh is missing or not executable. Inspect upstream instructions." >&2
    exit 1
fi

install -d -m 0755 /usr/src
mv "$TMP/it87" "$BUILD_DIR"

cd "$BUILD_DIR"
./dkms-install.sh

if ! dkms status -m it87 | grep -F "$KERNEL" | grep -q installed; then
    echo "DKMS did not report it87 installed for $KERNEL. Inspect dkms status and build logs." >&2
    exit 1
fi

modprobe it87
printf '%s\n' it87 > /etc/modules-load.d/it87.conf

if ! dmesg | grep -qi 'Found IT8613E'; then
    echo "IT87 module loaded, but IT8613E detection was not confirmed. Inspect dmesg and sensors." >&2
    exit 1
fi

echo "IT87 installed. Review sensors output; do not write PWM controls."
dkms status -m it87
modinfo -n it87
dmesg | grep -iE 'it87|IT8613E' | tail -n 20
