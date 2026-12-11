# Maintenance and update notes

## After Proxmox kernel updates

1. Confirm matching headers are installed for the new running kernel.
2. Check `dkms status -m it87` for the new kernel version.
3. Check `modinfo -n it87` and confirm whether it resolves to `updates/dkms/it87.ko`.
4. Check `dmesg` for IT8613E detection and run `sensors`.
5. Confirm `drivetemp` and `it87` are in `/etc/modules-load.d/`.

Example:

~~~bash
uname -r
dkms status -m it87
modinfo -n it87
cat /etc/modules-load.d/drivetemp.conf
cat /etc/modules-load.d/it87.conf
dmesg -T | grep -iE 'it87|IT8613E' | tail -n 30
sensors
~~~

## PVE-mods updates

The local sensor-label diversion must be considered when upgrading PVE-mods. Check both the active renderer and `.distrib` after an update. Reconcile the alias map against upstream changes; don't overwrite a new package renderer blindly.

## Host update, reboot and CPU governor automation

The host's configured `unattended-upgrades` workflow is managed through CronMaster. A local APT safety guard was also implemented to abort package transactions that propose removing critical Proxmox packages such as `proxmox-ve` and `pve-manager`. A separate host auto-reboot mechanism and persistent CPU-governor setup were implemented as well. The exact local filenames, governor value, reboot conditions, and CronMaster job arguments were not present in the saved project files, so they are documented separately without guessed commands in [Host update and performance automation](host-automation.md).

Keep three things distinct: unattended package installation, the host reboot policy, and the CPU frequency policy applied at boot. The latter is not an update task.

## Host tool self-updates

The host uses different update mechanisms for its management tools:

| Tool | Update method |
|---|---|
| ProxMenux | Launch `menu`; accept its built-in update prompt when a release is offered. |
| ANAS | Download the new release archive and re-run its installer. |
| CronMaster | Run `/usr/local/bin/update_cronmaster`, created by the Community Scripts installer. |
| Community LXC OS helper | Fetch and run the current `update-lxcs.sh` from Community Scripts. |
| Community LXC app helper | Fetch and run the current `update-apps.sh` from Community Scripts. |

See [Host management tools](host-management.md) for install commands, details, and the scope of each updater.

## ANAS and PVE-mods automation

A custom ANAS/PVE-mods updater was implemented and is managed through CronMaster. Its check/apply path was run while ANAS **0.4.6** and PVE-mods **2.3.2** were already current. That verifies the no-update result; it does **not** verify downloading or installing a newer release.

The actual release installation path and major-version update policy remain unverified until an update is available and the apply path is tested against it. Do not treat the no-update test as a completed upgrade test. The script's exact host-local path and CronMaster job arguments are not currently stored in this repository.

## CronMaster and scheduled work

CronMaster was installed through the Proxmox Community Scripts addon and is used as the central scheduler. The host's unattended-upgrades workflow was moved under CronMaster management. Exact job definitions and schedules remain in the host's CronMaster configuration; do not copy credentials or host-specific settings into this repository.

CronMaster itself is updated with `/usr/local/bin/update_cronmaster`. ProxMenux has its own update prompt when `menu` starts. Neither requires a separate generic container-updater job.

## Guest and application updates

Keep the two Community Scripts update helpers distinct:

- `update-lxcs.sh` updates guest OS packages inside selected LXC containers. It does not update applications and does not upgrade the Proxmox host.
- `update-apps.sh` runs application-specific update routines only inside LXCs with recognised Community Scripts tags (by default `community-script` or `proxmox-helper-scripts`). It is not a general Docker Compose updater.

For unattended `update-apps.sh` runs, define the container scope, backup policy/storage, confirmation behavior, reboot policy, and error handling explicitly. Its `var_auto_reboot` flag controls LXC guest reboots only; it does not reboot the Proxmox host. Start with a dry run and review the current upstream helper before creating or changing CronMaster jobs. The stock `update-lxcs.sh` helper is interactive; don't assume it is suitable for a headless scheduled run without validating its execution mode.

## Proxmox VE host upgrades

Keep full Proxmox VE host upgrades separate from ANAS/PVE-mods maintenance and LXC/application update jobs. Retain the Proxmox APT safety hook and abort any transaction proposing removal of `proxmox-ve`, `pve-manager`, or other core packages. Review resolver output before proceeding.
