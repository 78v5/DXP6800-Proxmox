# Thermal monitoring

## Confirmed sensor adapters

| Adapter | Meaning | Evidence |
|---|---|---|
| `coretemp-isa-0000` | Intel CPU package/core temperatures | `sensors` output |
| `nvme-pci-0100` | NVMe controller temperature | `sensors` output |
| `nvme-pci-5600` | NVMe controller temperature | `sensors` output |
| `nvme-pci-5700` | NVMe controller temperature | `sensors` output |
| `drivetemp-scsi-*` | SATA drive temperature sources | `sensors` output after `modprobe drivetemp` |
| `enp87s0-pci-5800` | Network controller PHY/MAC temperature | `sensors` output |
| `enp88s0-pci-5900` | Network controller PHY/MAC temperature | `sensors` output |
| `acpitz-acpi-0` | ACPI thermal-zone reading | `sensors` output |
| `it8613-isa-0a30` | ITE IT8613E Super I/O sensor chip | extended IT87 driver `dmesg` and `sensors` output |

Adapter IDs are useful for diagnostics. They can change with PCI topology, BIOS, kernel, or hardware changes; do not assume they are universally stable across all DXP6800 Pro systems.

## Sample readings

At one point, CPU package temperature was around 46°C, NVMe composite readings around 41°C, SATA drive readings around 29–37°C, and NIC PHY readings around 42–49°C. These are snapshots under the workload at that time, not limits or guaranteed operating temperatures.

## Unusual values

The IT8613E output included voltage channels with implausible min/max thresholds, `ALARM` flags, a `-128°C` temperature channel, and `pwm5` marked `MANUAL CONTROL`. These may be unconfigured or unmapped channels. Do not treat them as calibrated measurements without a board-specific validated mapping.
