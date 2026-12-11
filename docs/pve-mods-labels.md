# Friendly sensor labels in PVE-mods

The tested version was PVE-mods `2.3.2`. The relevant renderer was:

```text
/usr/share/pve-manager/js/PveMods_PveNodeStatusView.js
```

The `otherThermals` renderer creates rows from `otherInfo` sensor adapter keys. It uses `sensorKey` as the adapter heading unless a `sysfs-*` item supplies its own `.label`.

This project adds a presentation-only alias map:

| Original adapter key | Display alias |
|---|---|
| `acpitz-acpi-0` | `ACPI Thermal Zone` |
| `enp87s0-pci-5800` | `Ethernet Controller (enp87s0)` |
| `enp88s0-pci-5900` | `Ethernet Controller (enp88s0)` |
| `it8613-isa-0a30` | `ITE IT8613E Super I/O` |

The raw adapter identifiers remain unchanged in the sensor payload and are used as fallback labels. This changes only the rendered heading; it does not change `lm-sensors`, thresholds, readings, fan channels, or hardware controls.

## Package diversion

The host implementation used a local `dpkg-divert` for the renderer so that package upgrades can install the upstream renderer as `.distrib` while the custom renderer remains at the original path. This is a local maintenance customization, not an upstream PVE-mods feature.

Use the installer/remover scripts in `scripts/`. The installer currently guards PVE-mods `2.3.2` and checks the expected renderer structure before changing it. Review and adapt the script before using it with other PVE-mods versions.

After a PVE-mods update, reconcile the local renderer with the new `.distrib` file rather than blindly copying the old renderer over the new one. The alias insertion should be re-applied to the new renderer after checking that its structure is compatible.
