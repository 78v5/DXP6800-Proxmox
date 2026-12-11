# Upstream sources and references

This page records the primary upstream projects, installer scripts, documentation, and technical references used by this repository. The links point to the original maintainers wherever possible; this project is an independent set of host notes and local helper scripts, not an official bundle or endorsement by those projects.

Many source links point to a project's default branch (for example, `main`). Those pages can change after this repository's notes were written. For repeatable installations, prefer a tagged release or a reviewed commit and record the exact version used.

## Proxmox VE platform

- [Proxmox VE documentation](https://pve.proxmox.com/pve-docs/) — official documentation portal.
- [Proxmox VE Administration Guide — package updates](https://pve.proxmox.com/pve-docs/pve-admin-guide.html#sysadmin_package_repositories) — APT repositories and host package update guidance.
- [Proxmox VE package repository documentation](https://git.proxmox.com/?p=pve-docs.git;a=blob_plain;f=pve-package-repos.adoc;hb=master) — repository configuration, APT refresh and package installation/update behavior.

The Proxmox host upgrade procedure is intentionally separate from third-party application updates and LXC guest updates.

- [Community Scripts PVE Post Install documentation](https://community-scripts.org/scripts/post-pve-install) — interactive repository, subscription-nag, HA, update and reboot workflow for a Proxmox VE host.
- [Community Scripts PVE Post Install source](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/pve/post-pve-install.sh) — inspect the current script before execution; it can edit APT sources, install a subscription-nag UI patch, run a full package upgrade and reboot.
- [Debian unattended-upgrades documentation](https://wiki.debian.org/UnattendedUpgrades) — package-origin configuration and optional reboot behavior.
- [Debian `unattended-upgrades(8)` manual](https://manpages.debian.org/trixie/unattended-upgrades/unattended-upgrade.8.en.html) — operation, logging, and periodic execution.
- [APT `apt.conf(5)` manual](https://manpages.debian.org/trixie/apt/apt.conf.5.en.html) — APT configuration fragments and hook directives.

## Host management utilities

### ProxMenux

- [ProxMenux upstream repository](https://github.com/MacRimi/ProxMenux)
- [Official installation and update guide](https://proxmenux.com/en/docs/installation/)
- [Official introduction and feature overview](https://proxmenux.com/en/docs/introduction/)
- [Stable installer source](https://github.com/MacRimi/ProxMenux/blob/main/install_proxmenux.sh)
- [Release history](https://github.com/MacRimi/ProxMenux/releases)

The host guide uses the stable installer. The upstream documentation describes the built-in update prompt shown when `menu` is launched.

### ANAS

- [ANAS upstream repository and README](https://github.com/ccebelenski/anas)
- [ANAS releases](https://github.com/ccebelenski/anas/releases)
- [Packaging and installation documentation](https://github.com/ccebelenski/anas/blob/main/packaging/README.md)
- [Transactional installer source](https://github.com/ccebelenski/anas/blob/main/packaging/install.sh)

The host record shows ANAS **0.4.6**. The upstream packaging guide is the source for the release archive layout, `install.sh` invocation, prerequisite handling, and re-running the installer for upgrades.

### CronMaster

- [CronMaster upstream application](https://github.com/fccview/cronmaster)
- [Community Scripts CronMaster documentation](https://community-scripts.org/docs/tools/addon/cronmaster)
- [Community Scripts CronMaster addon installer source](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/addon/cronmaster.sh)

The Community Scripts installer is the source for the Proxmox-host deployment, systemd unit, credentials-file location, and generated `/usr/local/bin/update_cronmaster` self-update helper.

## Community Scripts update helpers

- [Community Scripts ProxmoxVE repository](https://github.com/community-scripts/ProxmoxVE)
- [Community Scripts core repository](https://github.com/community-scripts/core)

### LXC guest operating-system updates

- [PVE LXC Updater documentation](https://community-scripts.org/docs/tools/pve/update-lxcs)
- [`update-lxcs.sh` source](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/pve/update-lxcs.sh)

This helper updates operating-system packages inside LXC guests. The upstream tool is interactive; it is not a Proxmox host upgrader and does not update applications inside containers.

### Supported LXC application updates

- [PVE LXC Apps Update documentation](https://community-scripts.org/docs/tools/pve/update-apps)
- [`update-apps.sh` source](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/pve/update-apps.sh)

This helper detects supported Community Scripts-managed containers by their tags and runs the corresponding application update routines. Its source documents the available environment variables for backup, container selection, unattended mode, dry-run, reboot behavior, and error handling.

## Jellyfin and Intel media acceleration

- [Jellyfin upstream project](https://github.com/jellyfin/jellyfin)
- [Jellyfin official installation guide](https://jellyfin.org/docs/general/installation/)
- [Proxmox Community Scripts Jellyfin installer](https://github.com/community-scripts/ProxmoxVE/blob/main/ct/jellyfin.sh) — creates the Jellyfin LXC; current script defaults include Ubuntu 24.04, unprivileged container mode, and GPU support enabled.
- [Jellyfin hardware acceleration overview](https://jellyfin.org/docs/general/post-install/transcoding/hardware-acceleration/)
- [Jellyfin Intel GPU guide](https://jellyfin.org/docs/general/post-install/transcoding/hardware-acceleration/intel/) — QSV, VA-API, Proxmox LXC render-device passthrough, codec support and GPU verification.
- [Jellyfin transcoding guide](https://jellyfin.org/docs/general/server/transcoding/) — Direct Play, Direct Stream, transcode stages and resource considerations.
- [UGREEN DXP6800 Pro official specifications](https://ai-eu.ugreen.com/products/ugreen-nasync-dxp6800-pro-nas-storage) — identifies the CPU model as Intel Core i5-1235U and documents the six-SATA/two-M.2, dual-10GbE platform.
- [UGREEN DXP8800 Plus official specifications](https://ai.ugreen.com/products/ugreen-nasync-dxp8800-plus-nas-storage) — confirms the same i5-1235U in the eight-SATA/two-M.2 model.
- [UGREEN DXP480T Plus official specifications](https://ai.ugreen.com/products/ugreen-nasync-dxp480t-plus-nas-storage) — confirms the same i5-1235U in the four-M.2 all-flash model.
- [UGREEN DXP4800 Plus official specifications](https://ai.ugreen.com/products/ugreen-nasync-dxp4800-plus-nas-storage) — useful comparison model, but it uses the Pentium Gold 8505 rather than the i5-1235U.
- [Intel Core i5-1235U specifications](https://www.intel.com/content/www/us/en/products/sku/226261/intel-core-i51235u-processor-12m-cache-up-to-4-40-ghz/specifications.html) — CPU topology, Iris Xe Graphics eligibility, Quick Sync and media-engine specifications.
- [Intel media-driver (iHD) upstream](https://github.com/intel/media-driver) — VA-API driver for Intel integrated graphics, including Alder Lake.

The existing Jellyfin LXC is recorded as Ubuntu 24.04 and uses the Community Scripts installer. The host-specific configuration and performance observations are documented in [the Jellyfin guide](jellyfin.md); no private IP address, Jellyfin credentials, or API tokens are included.

## Remote management with Tailscale

- [Tailscale official Linux installation guide](https://tailscale.com/docs/install/linux) — Debian-based install, authentication and basic verification.
- [Tailscale access control](https://tailscale.com/docs/features/access-control) — policy-based device and resource access.
- [Tailscale grants](https://tailscale.com/docs/features/access-control/grants) — recommended syntax for new least-privilege access policies.

The repository's [Tailscale guide](tailscale.md) documents a host-only remote-management setup. It does not advertise a subnet route or provide access to every LAN device by default.

## Jellyfin Intel Quick Sync / media-engine validation

- [Jellyfin Intel GPU guide](https://jellyfin.org/docs/general/administration/hardware-acceleration/intel/) — QSV, codec generations, AV1 decode/encode, Proxmox LXC render-device passthrough and GuC/HuC / low-power encoder notes.
- [Jellyfin hardware acceleration overview](https://jellyfin.org/docs/general/administration/hardware-acceleration/) — pipeline stages and verification guidance.
- [Intel oneVPL media capability matrix](https://www.intel.com/content/www/us/en/docs/onevpl/developer-reference-media-intel-hardware/1-1/overview.html) — processor-generation codec decode and encode capabilities.
- [Intel media-driver](https://github.com/intel/media-driver) — HuC firmware role in low-power encoding.

## CPU-specific Linux scheduling and Proxmox virtualization

- [Intel Core i5-1235U specifications](https://www.intel.com/content/www/us/en/products/sku/226261/intel-core-i51235u-processor-12m-cache-up-to-4-40-ghz/specifications.html) — hybrid CPU topology, HWP/Speed Shift, Thread Director, Quick Sync and codec engines.
- [Linux kernel CPUFreq documentation](https://docs.kernel.org/admin-guide/pm/cpufreq.html) — CPU frequency scaling drivers, governors, and policy interfaces.
- [Linux kernel intel_pstate documentation](https://docs.kernel.org/admin-guide/pm/intel_pstate.html) — Intel P-state operation, Hardware P-states (HWP), Energy-Performance Preference (EPP), and the meaning of active-mode governor choices.
- [Linux Intel Hardware Feedback Interface (HFI) documentation](https://docs.kernel.org/arch/x86/intel-hfi.html) — how hardware reports per-CPU performance/energy-efficiency capability to help Linux schedule work on hybrid processors.
- [Proxmox VE Administration Guide — QEMU CPU configuration](https://pve.proxmox.com/pve-docs/pve-admin-guide.html#qm_cpu) — virtual CPU models, `host` CPU type and migration compatibility considerations.

## NAS systems using the Intel Core i5-1235U

- [ZimaSpace ZimaCube Pro specifications and compatible OS list](https://www.zimaspace.com/products/cube-personal-cloud/) — the manufacturer lists the i5-1235U and includes Proxmox VE among compatible operating systems.
- [TerraMaster F4-424 Max specifications](https://www.terra-master.com/en-gb/pages/f4-424-max-specification) — manufacturer CPU, memory, SATA/NVMe and network details.
- [TerraMaster F6-424 Max specifications](https://www.terra-master.com/pages/f6-424-max-specification) — manufacturer CPU and storage specifications.
- [AOOSTAR WTR MAX Intel 1235U specifications](https://aoostar.com/collections/mini-gaming-pc/products/aoostar-wtr-max-intel-1235u) — exact Intel 1235U variant; the manufacturer advertises 96 GB memory support, which exceeds Intel's generic 64 GB processor specification and should be treated as a platform-specific claim.
- [Independent DXP6800 Pro Proxmox setup](https://github.com/Davey-80/Ugreen-proxmox-homelab-setup/blob/main/README.md) — a second public installation guide for the same NAS and CPU; not a controlled benchmark.
- [Proxmox forum: TerraMaster F6-424 Max hardware report](https://forum.proxmox.com/threads/unraid-proxmox-f6-424-max-part-1.156320/) — user-posted hardware inventory includes i5-1235U `lscpu` output and discusses Proxmox/controller passthrough. It is a field report, not official compatibility certification.
- [Proxmox forum: DXP6800 Pro Alder Lake-P IOMMU/DMAR and SATA VFIO report](https://forum.proxmox.com/threads/iommu-dmar-regression-pte-write-access-on-alder-lake-p-ugreen-dxp6800-pro-%E2%80%93-6-17-13-2-pve-vs-6-17-9-1-pve.182168/) — kernel-specific user report about SATA-controller VFIO passthrough; see the caveats in [the optimization guide](optimization-guide.md#sata-controller-vfio-passthrough-kernel-version-caution).

## ZFS memory and storage performance

- [OpenZFS module parameters](https://openzfs.readthedocs.io/en/latest/Performance%20and%20Tuning/Module%20Parameters.html) — ARC limits, tunables, defaults and verification methods. Check the documentation matching the installed OpenZFS release before changing a parameter.
- [OpenZFS performance and tuning](https://openzfs.readthedocs.io/en/latest/Performance%20and%20Tuning/index.html) — measurement and tuning guidance for ZFS.

## Network and workload measurement

- [iperf3 documentation](https://iperf.fr/iperf-doc.php) — measuring TCP/UDP throughput between separate endpoints. A wired peer with sufficient capacity is required to test the NAS link meaningfully.

The DXP6800 Pro's local governor configuration is custom host setup. Its exact selected value, script path, and systemd unit still need to be exported before this repository can provide a reproducible installation procedure.

## PVE-mods and sensor monitoring

- [PVE-mods upstream repository](https://github.com/Meliox/PVE-mods) — Debian package that extends the Proxmox web UI with optional modules.
- [PVE-mods `node_info` documentation](https://github.com/Meliox/PVE-mods/blob/main/src/modules/node_info/readme.md) — lm-sensors, NVMe/HDD/CPU temperature, fan RPM, GPU and storage-health collection.
- [lm-sensors upstream project](https://github.com/lm-sensors/lm-sensors) — Linux hardware monitoring utilities, including `sensors`.
- [Linux kernel hwmon documentation](https://docs.kernel.org/hwmon/) — kernel hardware-monitoring subsystem.
- [Linux kernel `drivetemp` documentation](https://docs.kernel.org/hwmon/drivetemp.html) — in-kernel temperature monitoring for SATA drives.
- [Frank Crawford's extended IT87 driver](https://github.com/frankcrawford/it87) — upstream source and README for the out-of-tree DKMS driver, including IT8613E support.
- [IT87 DKMS installer source](https://github.com/frankcrawford/it87/blob/master/dkms-install.sh)

The repository's host-specific PVE-mods sensor-label diversion and four aliases are local customizations, not upstream changes to PVE-mods.

## UGREEN NAS hardware and LED integration

- [UGREEN-NAS-Hardware upstream repository](https://github.com/BearHero520/UGREEN-NAS-Hardware) — source for the `ugreenctl` hardware-management utility.
- [LED control documentation](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/LED_CONTROL.zh-CN.md)
- [Linux deployment documentation](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/LINUX_DEPLOYMENT.zh-CN.md)
- [Hardware support matrix](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/HARDWARE_SUPPORT.md)

The repository owner separately reports that the LED integration works on the documented DXP6800 Pro. That host-specific test result is recorded in this repository; it does not change the upstream project's own support labels or validate other hardware models.

The upstream [hardware support matrix](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/HARDWARE_SUPPORT.md) and its model-specific reverse-engineering notes are useful research references for ITE controller mappings, fan telemetry/control, AC recovery and Wake-on-LAN. The DXP6800 Pro fan/AC-recovery mapping is described as firmware-derived without a physical validation record; its WOL mapping also remains unvalidated. Treat the project as reverse-engineering evidence, not as permission to write to hardware or reuse a profile on a different DXP model.

## This repository's own implementation

The following are maintained in this repository rather than supplied by the upstream projects:

- `scripts/health-check.sh`
- `scripts/configure-drivetemp.sh`
- `scripts/install-it87-dkms.sh`
- `scripts/install-pve-mods-labels.sh`
- `scripts/remove-pve-mods-labels.sh`
- The host-specific ANAS/PVE-mods check/apply updater described in [maintenance notes](maintenance.md).
- The Proxmox APT safety hook, host automatic-reboot mechanism, and CPU-governor persistence configuration described in [host automation notes](host-automation.md); the local implementation files have not yet been exported into this repository.

The host-specific ANAS/PVE-mods updater is not an upstream ANAS or PVE-mods script. Its recorded no-update path passed, but the newer-release download/install path has not yet been validated against an actual newer version. Its host-local script path and CronMaster job arguments are deliberately not reproduced here because they were not captured in the versioned project files.

## Source and security practice

Before running a command that downloads and executes a remote script, inspect the linked source and confirm that the repository owner and path are correct. Prefer pinned releases or commits for production use. Avoid copying credentials, private host configuration, or secrets into source-control history.

The root MIT License applies only to original material in this repository. Upstream projects, third-party tools, trademarks and copied or referenced third-party material remain governed by their own licenses and terms.
