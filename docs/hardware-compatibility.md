# NAS platforms using Intel Core i5-1235U

*Same processor does not mean same NAS motherboard.*

This page compares NAS systems from multiple manufacturers that use the Intel Core i5-1235U. It identifies CPU-level guidance that may transfer between systems and highlights the limits of transferring Proxmox configuration or hardware mappings. This is a processor/platform comparison, **not** certification that this repository's scripts, fan maps, LED profiles or Proxmox setup work on every listed model.

## Processor reference

Intel specifies the i5-1235U as a hybrid Alder Lake mobile processor with **2 Performance-cores + 8 Efficient-cores, 10 physical cores and 12 threads**. It supports Intel Quick Sync Video and has two multi-format codec engines. Intel lists 15 W Processor Base Power and 55 W Maximum Turbo Power; these are processor specifications, not the NAS manufacturer's configured sustained power limits or measured wall consumption. Intel's processor specification lists a maximum memory size of 64 GB; a NAS vendor advertising a larger validated platform capacity is a platform-specific claim that must be treated separately.

## Evidence labels

| Label | Meaning |
|---|---|
| **Host-tested** | Observed on the physical DXP6800 Pro documented in this repository. |
| **CPU — vendor specification confirmed** | Manufacturer lists the exact Intel Core i5-1235U, but this repository has not tested that NAS. |
| **Proxmox field report** | A public Proxmox deployment or support discussion identifies the exact model/CPU; this is user-reported evidence, not formal certification. |
| **Related model — different CPU** | Useful for product-family comparison, but not a same-processor match. |

## UGREEN models using the Intel Core i5-1235U

| Model | CPU | Storage layout | Network | Other notable I/O | Evidence here |
|---|---|---|---|---|---|
| **DXP6800 Pro** | i5-1235U · 10 cores / 12 threads | 6 SATA bays + 2 M.2 NVMe | 2 × 10GbE | PCIe x4, 2 × Thunderbolt 4 | **Host-tested** |
| **DXP8800 Plus** | i5-1235U · 10 cores / 12 threads | 8 SATA bays + 2 M.2 NVMe | 2 × 10GbE | PCIe x4, 2 × Thunderbolt 4 | **Same CPU — specifications confirmed** |
| **DXP480T Plus** | i5-1235U · 10 cores / 12 threads | 4 × M.2 NVMe; no SATA bays | 1 × 10GbE | 2 × Thunderbolt 4, built-in Wi-Fi | **Same CPU — specifications confirmed** |

UGREEN lists 8 GB DDR5 as the stock memory configuration and up to 64 GB for these products. The repository's DXP6800 Pro host currently has 64 GB installed. Official maximum capacity does not guarantee that every DIMM kit or memory timing will work; consult the exact model's compatibility information and validate memory on the target unit.

The DXP480T Plus is the most interesting same-CPU comparison for all-flash NVMe behavior. The DXP8800 Plus is the closest comparison for a larger SATA/NVMe storage layout. Their different chassis, motherboard, cooling and port topology still prevent assuming identical hardware behavior.

## Other NAS platforms using the Intel Core i5-1235U

The models below broaden the comparison beyond UGREEN. The CPU has been confirmed from manufacturer specifications. A model is labelled as a Proxmox field report only where a public deployment/support discussion identifies its exact hardware; product specifications or OS compatibility lists alone do not prove that a particular Proxmox configuration works.

| Manufacturer / model | Storage and networking overview | Evidence in public references |
|---|---|---|
| **ZimaSpace ZimaCube Pro** | Six SATA bays, M.2 expansion and multiple Ethernet interfaces | Manufacturer lists i5-1235U and includes Proxmox VE in its compatible-OS information; that is vendor compatibility information, not a validation of this repository's scripts. |
| **TerraMaster F4-424 Max** | Four SATA bays, two M.2 NVMe slots, dual 10GbE | Manufacturer confirms i5-1235U; this repository has no physical test. |
| **TerraMaster F6-424 Max** | Six SATA bays, two M.2 NVMe slots, dual 10GbE | Manufacturer confirms i5-1235U; public Proxmox forum hardware output also identifies this model/CPU. |
| **AOOSTAR WTR MAX Intel 1235U** | Six SATA bays, five M.2 slots, dual 10GbE plus dual 2.5GbE | Manufacturer confirms the Intel 1235U variant; other WTR MAX CPU variants must not be conflated with this one. |

### Memory capacity claims

Intel's generic i5-1235U specification lists up to 64 GB of memory. UGREEN and TerraMaster advertise 64 GB platform limits, while ZimaSpace advertises up to 32 GB for the ZimaCube Pro. AOOSTAR advertises up to 96 GB for its WTR MAX Intel 1235U platform. The AOOSTAR figure exceeds Intel's published processor limit, so it must be reported as an AOOSTAR platform claim rather than a generally supported i5-1235U capability. Validate actual modules, BIOS support and memory stability on the exact device; do not infer a 96 GB guarantee from the CPU model.

### Public Proxmox deployment references

- **DXP6800 Pro:** an independent installation guide documents Proxmox on this exact NAS/CPU, including an alternate NVMe boot/storage arrangement. This is a second user project, not an independent benchmark of the tuning changes in this repository.
- **TerraMaster F6-424 Max:** a Proxmox forum thread includes `lscpu` output showing the i5-1235U, 10 cores and 12 online CPUs, plus a discussion of controller passthrough. Treat the forum as a user report; its discussion also references other TerraMaster models, so do not transfer the reported SATA controller mapping to another model.
- **ZimaCube Pro:** ZimaSpace lists Proxmox VE among compatible operating systems. This is useful vendor-level compatibility evidence but should not be presented as a fully documented independent deployment or benchmark.

The same CPU makes CPU scheduling, HWP/EPP interpretation and media-engine capability useful comparison points. It does **not** make the chassis, PCIe topology, SATA controller, NVMe lane mapping, cooling, NIC or firmware equivalent.

## Related UGREEN models that are not CPU matches

| Model | CPU | Why it is not equivalent |
|---|---|---|
| **DXP4800 Plus** | Intel Pentium Gold 8505 · 5 cores / 6 threads | It is part of the same NASync DXP range, but uses a different processor and iGPU platform. |
| **DXP8800 Pro** | Intel Core i7-1255U | Similar name to the DXP8800 Plus, but a different processor. Do not mix the Pro and Plus model specifications. |

Do not group a NAS model into the same-CPU compatibility set based only on its model number or chassis design. Check the exact model and processor against the manufacturer's specification page.

## What may transfer between same-CPU models

The following are useful **research starting points**, subject to confirming kernel, firmware, driver and workload support on the target host:

- **Hybrid CPU scheduling:** the processor has 2 Performance-cores and 8 Efficient-cores, with 12 threads. Linux's hybrid scheduling support, Intel Hardware P-states (HWP), `intel_pstate` and Hardware Feedback Interface (HFI) are relevant CPU-level references. Kernel version, BIOS/firmware and HWP/HFI exposure still matter; avoid hard-coded CPU-number pinning copied from a different host.
- **CPUFreq and EPP:** the same processor family makes `intel_pstate`/HWP/Energy Performance Preference (EPP) behavior comparable, but BIOS power limits, cooling and platform firmware differ. Record the active driver and policy before changing governors.
- **Proxmox VM CPU model:** the Proxmox `host` CPU type exposes the host CPU feature set to a VM and can be useful on a single-node system where migration portability is not required. A cluster needs a compatible common CPU model across nodes. This is a Proxmox VM configuration choice, not a general i5-1235U tweak.
- **Intel integrated graphics:** the i5-1235U includes Intel Quick Sync Video and two multi-format codec engines. The installed kernel driver, firmware, render-node access and media stack still need to be verified on each host. For Jellyfin in an LXC, render-node device passthrough is a separate path from PCIe VFIO passthrough.

- **Memory pressure and ZFS:** ARC measurement concepts transfer to another Linux/OpenZFS host, but pool layout, installed RAM, VM/CT memory and workload are different.
- **NVMe benchmarking:** file-based fio methods transfer, but PCIe lane allocation, slot wiring, drive cooling and thermal limits are model-specific.
- **Network benchmarking:** iperf3 methodology transfers, but NIC model, port count, driver, switch path and interface names must be checked on the actual NAS.

## What must not be copied blindly

The following are **model- and board-specific**. A shared CPU is not evidence that these are identical:

- ITE Super I/O chip address, silicon revision, fan-header wiring, PWM channel mapping or tachometer mapping.
- Fan control register values, controller ownership, automatic fan curves and any AC-recovery register writes.
- LED MCU type, I²C bus/address, controller identity, LED target map or write sequences.
- Wake-on-LAN NIC mapping, firmware route, BIOS settings or magic-packet behavior.
- PCIe device topology, NVMe slot mapping, NIC PCI IDs, render-device node numbers and Linux interface names.
- BIOS options, power limits, ACPI tables, thermal sensors, fan profiles and kernel boot parameters.

Never use a forced controller ID or a hardware-write command from another model as a discovery method. Identify the exact DMI product string, controller and ownership first. Any hardware write needs a documented safe default, readback and physical validation on that exact model.

## Compatibility status of this repository

| Model | Proxmox installation documented here | Scripts and hardware mappings validated here |
|---|---|---|
| DXP6800 Pro | Yes — see [known-good host record](known-good.md) | Only the DXP6800 Pro observations stated in each guide |
| DXP8800 Plus | Not tested by this repository | No |
| DXP480T Plus | Not tested by this repository | No |
| DXP4800 Plus | Not tested by this repository | No |
| DXP8800 Pro | Not tested by this repository | No |
| ZimaCube Pro | Not tested by this repository | No |
| TerraMaster F4-424 Max | Not tested by this repository | No |
| TerraMaster F6-424 Max | Not tested by this repository | No |
| AOOSTAR WTR MAX Intel 1235U | Not tested by this repository | No |

The known-good record is one physical DXP6800 Pro running Proxmox VE 9.3.1 / Debian 13 with kernel 7.0.14-33-pve at the recorded test point. It is not a general UGREEN compatibility statement.

## Primary references

- [UGREEN DXP6800 Pro specifications](https://ai-eu.ugreen.com/products/ugreen-nasync-dxp6800-pro-nas-storage)
- [UGREEN DXP8800 Plus specifications](https://ai.ugreen.com/products/ugreen-nasync-dxp8800-plus-nas-storage)
- [UGREEN DXP480T Plus specifications](https://ai.ugreen.com/products/ugreen-nasync-dxp480t-plus-nas-storage)
- [UGREEN DXP4800 Plus specifications](https://ai.ugreen.com/products/ugreen-nasync-dxp4800-plus-nas-storage)
- [Intel Core i5-1235U specifications](https://www.intel.com/content/www/us/en/products/sku/226261/intel-core-i51235u-processor-12m-cache-up-to-4-40-ghz/specifications.html)
- [UGREEN-NAS-Hardware support matrix](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/HARDWARE_SUPPORT.md) — useful model-specific reverse-engineering reference; see the caveats above and in [sources](sources.md).

For performance and tuning priorities, see [optimization guide](optimization-guide.md). For measured results and repeatable tests, see [performance and reliability baseline](performance.md).
