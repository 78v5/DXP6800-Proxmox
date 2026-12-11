# Known-good host record

This document records one physical host, not a general compatibility guarantee.

## Software at time of verification

- UGREEN model: `DXP6800 Pro` (reported by `dmidecode -s system-product-name`)
- Proxmox VE: `9.3.1`
- Debian: `13` / Trixie
- Running kernel: `7.0.14-33-pve`
- PVE-mods: `2.3.2`
- Node.js: `22.23.5-1nodesource1`
- ZFS utilities: `2.4.4-pve1`
- `lm-sensors`: `3.6.2-2`
- DKMS: `3.2.2-1~deb13u1`
- GCC: `14.2.0`

## Observed hardware sensors

- `coretemp-isa-0000`: Intel CPU package and core temperatures.
- Three `nvme-pci-*` adapters: NVMe composite temperatures.
- Five `drivetemp-scsi-*` adapters: SATA drive temperature readings after loading `drivetemp`.
- `enp87s0-pci-5800` and `enp88s0-pci-5900`: NIC PHY/MAC temperatures.
- `acpitz-acpi-0`: ACPI thermal zone.
- `it8613-isa-0a30`: ITE IT8613E, revision 12, detected by the extended IT87 DKMS driver.

## IT8613E observation

One sample showed:

| Channel | Observed RPM |
|---|---:|
| `fan2` | 1885 |
| `fan3` | 1650 |
| `fan4` | 1569 |

These are sample readings, not fixed specifications. The physical mapping of `fan2`, `fan3`, and `fan4` to CPU/system fan positions remains unverified.

## LED software and physical validation

A saved build/test transcript from `/tmp/UGREEN-NAS-Hardware` records:

- The `ugreenctl` binary, `ugreenctl-ledd`, and `ugreen_leds_cli` targets built.
- The model detector matched `dxp6800pro` from the exact DMI product string.
- The listed LED capability was `dxp6800pro-legacy`, marked experimental.
- CTest reported `100% tests passed, 0 tests failed out of 33`; the run included `led`, `led-holder`, `led-cs201x`, LED CLI help, and LED compatibility tests.

**Physical validation was subsequently confirmed by the owner:** the LED integration was tested on this DXP6800 Pro and the owner reports that it is working great. This is host-specific, user-reported physical validation in addition to the software build/test record. The individual LED targets, modes, and exact readback/restore test matrix were not separately recorded, so this note does not claim that every possible feature combination was exhaustively tested.

The upstream project still labels `dxp6800pro-legacy` experimental. Keep the tool's explicit `--force --apply` acknowledgement, model match, I²C identity, ownership, locking, and readback checks. This one-host test does not certify other NAS models or hardware revisions.

The matching upstream project is [UGREEN-NAS-Hardware](https://github.com/BearHero520/UGREEN-NAS-Hardware). Its DXP6800 Pro profile is described in [LED control documentation](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/LED_CONTROL.zh-CN.md); see [the local integration notes](led-integration.md).

## Notes

The sensor output contained implausible voltage thresholds, several `ALARM` flags, an unused-looking `-128°C` channel, and a `MANUAL CONTROL` marker on `pwm5`. Treat these as uncalibrated/unmapped readings. Do not infer a hardware fault or change PWM values based solely on them.
