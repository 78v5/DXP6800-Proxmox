# UGREEN 6800 ProXMOX

<p align="center">
  <img src="assets/dxp6800-proxmox-banner.svg" alt="UGREEN 6800 ProXMOX — DXP6800 Pro and Proxmox VE homelab notes" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Proxmox%20VE-9.3.1-orange" alt="Proxmox VE 9.3.1">
  <img src="https://img.shields.io/badge/platform-DXP6800%20Pro-16a34a" alt="Platform DXP6800 Pro">
  <img src="https://img.shields.io/badge/license-MIT-0ea5e9" alt="MIT License">
  <img src="https://img.shields.io/badge/status-homelab%20notes-8b5cf6" alt="Homelab notes">
</p>

<p align="center"><strong>UGREEN 6800 Pro</strong> meets <strong>Proxmox</strong>: Tested, Tweaked, Occasionally Regretted.</p>

A practical collection of hardware-tested notes, optional scripts and maintenance tips for running **Proxmox VE on the UGREEN NASync DXP6800 Pro**.

This started with a simple question: "Can we get better hardware monitoring out of this NAS?" Naturally, that led to kernel modules, fan sensors, LED control, update automation and a Jellyfin iGPU deep dive. You know how homelabs go.

The goal is simple: document what actually works on this machine, explain how it was done, and flag anything that is still experimental or waiting for a proper test. No magic tuning recipes. No pretending that a command is safe just because it fits on one line.

> 💡 **Technician's tip:** Tested on real hardware, not just confidently typed into a terminal. The results here come from one DXP6800 Pro, so treat them as a useful starting point—not a universal compatibility guarantee.

> [!CAUTION]
> **Use at your own risk. No warranty, no liability.** Read every script before running it: the tools here are intended for a Proxmox host and may run with root privileges. We like our data intact, our fans spinning, and our weekends boring. If the NAS starts making new noises, stop experimenting and check the logs—do not ask `systemctl restart` to perform CPR.

## What lives in this lab

- **Hardware monitoring:** CPU, NVMe and SATA temperatures, network-interface temperatures, and fan RPM through the ITE IT8613E Super I/O controller.
- **Performance & reliability:** PTM7950 CPU thermal-interface replacement, persistent CPU policy, workload telemetry and repeatable benchmark guidance.
- **Hardware compatibility:** compare UGREEN and third-party NAS models using the i5-1235U and separate transferable platform optimizations from model-specific controller mappings.
- **Proxmox UI tweaks:** friendly sensor labels and hardware readings in the PVE-mods node summary.
- **LED control:** the `ugreenctl` integration and its DXP6800 Pro profile.
- **Host management:** ProxMenux, ANAS, CronMaster and the maintenance/update tools used on this installation.
- **Update automation:** scheduled maintenance, package safeguards, host reboot and CPU-governor configuration, plus separate LXC update routines.
- **Jellyfin:** installation, screenshot-derived QSV settings, AV1 decode and Proxmox-side GPU validation for the DXP6800 Pro.

## Related project: generic Proxmox toolkit

For reusable, hardware-agnostic host maintenance and homelab operations, see the separate **[Proxmox Homelab Toolkit](https://github.com/78v5/Proxmox-Homelab-Toolkit)**.

The toolkit covers general Proxmox host checks, CPU-policy reporting, ZFS health reporting, reboot status, APT simulation and interactive update safeguards, plus backup, networking, security and automation guidance. It does not assume UGREEN-specific hardware.

The two repositories are maintained as siblings:
- **This repository:** DXP6800 Pro hardware-specific tests, sensors, fans, LEDs, thermal changes and host implementation notes.
- **Proxmox Homelab Toolkit:** portable host procedures and scripts intended to be useful across different Proxmox systems.

The generic toolkit is currently private and in early development. Its scripts have passed syntax checks, but real-host compatibility testing is still outstanding.

## How to read these notes

The labels are intentionally simple. They tell you how much confidence to put in a section before you copy a command or change something important.

| Label | Meaning |
|---|---|
| ✅ **Tested on this host** | The behavior was observed or physically tested on this DXP6800 Pro. |
| 💡 **Tech tip** | A practical shortcut, explanation or lesson learned. |
| ⚠️ **Caution** | Read this before proceeding; the operation can affect the host or hardware. |
| 🧪 **Work in progress** | Useful information, but a test, detail or implementation is still incomplete. |

> ✅ **Tested on this host:** the core hardware-monitoring setup has been observed on a DXP6800 Pro running Proxmox VE 9.3.1. The LED integration has also been physically tested by the repository owner on this machine. See the [known-good host record](docs/known-good.md) for the actual test context and the limits of that evidence.

## What has been verified

| Component | Tested result |
|---|---|
| NAS model | DXP6800 Pro, identified by DMI |
| Hypervisor | Proxmox VE 9.3.1 / Debian 13 (Trixie) |
| Tested kernel | `7.0.14-33-pve` |
| `lm-sensors` | Working |
| `coretemp` | CPU package/core readings available |
| `drivetemp` | Readings available for five SATA disks; module loaded and configured to load at boot |
| NVMe hwmon | Three NVMe temperature sources visible |
| NIC hwmon | PHY/MAC temperature readings from two network interfaces |
| ITE controller | IT8613E detected at `0xa30`, revision 12 |
| Extended IT87 driver | DKMS build installed for `7.0.14-33-pve` |
| Fan tachometers | `fan2`, `fan3`, `fan4` readings observed (about 1885, 1650, 1569 RPM at one sample) |
| PVE-mods | Version `2.3.2`; `node_info` sensors and fan-speed display enabled |
| ProxMenux | Installed; exact version not recorded |
| ANAS | Version `0.4.6`; used for Proxmox/Samba storage management |
| CronMaster | Installed through the Proxmox Community Scripts addon; central scheduler |
| Jellyfin | Ubuntu 24.04 LXC from Community Scripts; iHD VA-API driver and Jellyfin FFmpeg 8.1.2-Jellyfin observed; full codec test matrix not recorded |
| LED software | `ugreenctl` LED backend built; DXP6800 Pro profile recognized as `dxp6800pro-legacy` |
| LED hardware | **Owner-confirmed physical test on this DXP6800 Pro: working as expected.** Detailed per-mode/per-LED test matrix not recorded. Upstream profile remains marked experimental. |

> ⚠️ **A quick reality check:** seeing a fan RPM, a render device or an LED profile is not the same as proving every related feature works. The notes call out where physical mapping, full codec coverage or exhaustive testing is still missing.

## Performance & reliability

The CPU thermal interface has been upgraded from the original thermal compound to **PTM7950 phase-change material**. The post-change host snapshot and repeatable measurement plan are documented in the [performance and benchmark report](docs/performance.md). See the [optimization guide](docs/optimization-guide.md) for measurement-first CPU, ZFS, NVMe, network and GPU guidance, and the [hardware compatibility matrix](docs/hardware-compatibility.md) for UGREEN and other NAS platforms using the i5-1235U.

## Quick links

### Getting started and host management
- [First steps after installing Proxmox VE](docs/first-steps.md)
- [ProxMenux — the Proxmox Swiss-army-knife](docs/proxmenux.md)
- [Host management tools and installation](docs/host-management.md)
- [Host update, reboot and CPU governor automation](docs/host-automation.md)
- [Maintenance and update notes](docs/maintenance.md)
- [CronMaster scheduling notes](examples/cronmaster/README.md)

### Remote access
- [Tailscale — private remote management](docs/tailscale.md)

### Hardware and Proxmox UI
- [Known-good host record](docs/known-good.md)
- [Thermal monitoring](docs/thermal-monitoring.md)
- [Fan monitoring and caveats](docs/fan-monitoring.md)
- [LED integration and safety](docs/led-integration.md)
- [PVE-mods labels](docs/pve-mods-labels.md)

### Performance and compatibility
- [Performance and benchmark report](docs/performance.md)
- [Hardware compatibility — NAS platforms using the i5-1235U](docs/hardware-compatibility.md)
- [Host optimization guide](docs/optimization-guide.md)

### Media and references
- [Jellyfin, Intel iGPU and AV1 transcoding optimization](docs/jellyfin.md)
- [Upstream sources and references](docs/sources.md)

## Optional scripts

The scripts are deliberately opt-in. Review them before running as root; this is a NAS, not a disposable sandbox.

| Script | Purpose |
|---|---|
| `scripts/health-check.sh` | Read-only inventory of model, kernel, sensor adapters, fans, DKMS and relevant PVE-mods settings |
| `scripts/configure-drivetemp.sh` | Load in-tree `drivetemp` and make module loading persistent |
| `scripts/install-it87-dkms.sh` | Fetch/build the upstream extended IT87 driver through its DKMS installer |
| `scripts/install-pve-mods-labels.sh` | Add the four friendly sensor aliases to the PVE-mods renderer using a local dpkg diversion |
| `scripts/remove-pve-mods-labels.sh` | Remove the local alias customization and restore the package-managed renderer |

> 💡 **Technician's tip:** Start with the read-only health check. It's much easier to understand what the machine sees before asking it to change anything.

The scripts do **not** configure fan curves or write PWM values. No fan-control daemon is installed. LED control is provided separately by `ugreenctl`; see its own installation and safety notes.

## Updates: automation with a seatbelt

This project documents a self-maintained host with scheduled maintenance—not a "set it and forget it" Proxmox upgrade machine.

CronMaster is used as the central scheduler. The setup also includes self-update paths for management tools, a local APT safety guard intended to block transactions that propose removing critical Proxmox packages, and separate host reboot and CPU-governor automation. LXC operating-system and supported application updates are treated as separate jobs.

> ⚠️ **Do not confuse unattended package updates with a Proxmox VE host upgrade.** `unattended-upgrades` applies updates from configured package origins; it does not replace reviewing a full Proxmox VE host upgrade. Full host upgrades remain a separate, controlled operation. The APT guard is a safety measure, not a substitute for checking repository health and resolver output.

Some host-specific automation is currently documented at behavior level because its local scripts and job definitions have not yet been exported into the repository. Where an exact path or condition is unknown, the docs say so rather than inventing one.

See [Host update and performance automation](docs/host-automation.md) and [Host management tools](docs/host-management.md).

## Safety and scope

- The repository's monitoring scripts are read-only; the separate LED tool can write to hardware.
- Do not run `sensors -s`, write to `pwm*`, or use an experimental forced chip ID as part of normal setup.
- The displayed fan mapping is provisional. The RPM values were observed; the physical identity of each fan channel has not been validated by controlled physical testing.
- The IT87 module is out-of-tree and built by DKMS. Confirm a successful rebuild against every new Proxmox kernel before relying on its readings.
- The DXP6800 Pro LED integration has been physically tested by the repository owner on this host and reported working. The upstream profile is still labelled experimental; retain its `--force --apply`, model, controller-identity, ownership, and locking safeguards. Do not extrapolate this one-host test to other UGREEN models.
- A package/kernel update can change the compatibility picture. Re-run the health check after upgrades.
- Keep host-management tools and update jobs within trusted management networks. Do not commit CronMaster credentials, `/etc/pve`, private IP addresses, disk serials, SMART identifiers, SSH keys, tokens, credentials, or raw host audit reports.

## Compatibility

The only host-level validation currently recorded is the matrix in [known-good.md](docs/known-good.md). The [hardware compatibility matrix](docs/hardware-compatibility.md) identifies other UGREEN models with the same CPU, but their host-level Proxmox compatibility is not certified by this project. The external LED tool has a separate model-specific capability profile; it does not upgrade fan/power hardware support status. Other Proxmox versions, kernels, DXP models, BIOS revisions, and controller revisions are not yet certified.

> 🧪 **Still on the workbench:** fan-channel physical mapping, full LED mode/target coverage, the complete Jellyfin codec/transcoding matrix, and export of host-local automation files and CronMaster job definitions remain incomplete or only partially verified.

## Project status

This is a privately maintained project based on one physical DXP6800 Pro. It is not an official UGREEN, Proxmox, PVE-mods or IT87 project.

The [MIT License](LICENSE) applies to original material in this repository. Upstream projects, third-party tools, trademarks and any bundled or referenced third-party material remain subject to their own licenses and terms. Check the original project before redistributing or modifying third-party components.

---

*Built carefully. Documented honestly. Occasionally negotiated with using a reboot.*
