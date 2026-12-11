# Host update and performance automation

This page records the additional host-level automation implemented on the DXP6800 Pro. These tasks are distinct from the Community Scripts helpers that update LXC guests. CronMaster is the central scheduler for the host maintenance tasks recorded here.

> **Implementation note:** the exact host-local filenames, systemd unit names, CronMaster arguments, governor value, and reboot trigger conditions were not included in the versioned repository or the saved command captures available when this page was written. This page documents the known behavior and safety boundaries, but it is not yet a reproducible installation guide for those local scripts. Export the actual files and job definitions before treating them as source-controlled code.

## 1. Host APT updates and unattended upgrades

The host's `unattended-upgrades` workflow is managed through CronMaster rather than treated as a general-purpose Proxmox full-upgrade job. Debian's `unattended-upgrades` is intended for configured package origins (commonly security updates); it is not a substitute for reviewing a Proxmox VE distribution/host upgrade. See [Debian's unattended-upgrades documentation](https://wiki.debian.org/UnattendedUpgrades).

### Proxmox package safety guard

A local APT safety hook was implemented after a simulated package upgrade proposed removing core packages, including `proxmox-ve` and `pve-manager`. The guard is intended to abort a transaction that proposes removing Proxmox VE core packages rather than allowing an unattended or routine update to leave the host without its management stack.

The recorded resolver output demonstrated why this protection matters: an APT simulation proposed removing `proxmox-ve`, `pve-manager`, `polkitd`, `udisks2`, and `modemmanager` while attempting to resolve package dependencies. Do not remove or bypass the safety hook to force an upgrade. Review repository consistency and dependency resolution first.

APT supports hook directives in its configuration fragments; see the [APT configuration reference](https://manpages.debian.org/trixie/apt/apt.conf.5.en.html). The actual local hook file and executable path have not yet been exported into this repository.

## 2. Automatic host reboot

A separate automatic-reboot mechanism was also implemented as part of the host maintenance/update setup. It must be treated separately from the LXC container reboot option in `update-apps.sh`.

The exact reboot predicate, schedule, delay/grace period, and CronMaster command are not captured in the current repository snapshot. Therefore this guide does **not** claim a particular reboot condition or provide a guessed command. Before source-controlling or recreating it, export:

- The reboot script or systemd unit and any companion configuration.
- The condition that authorises a reboot (for example, whether it is gated by a reboot-required marker).
- Its CronMaster job arguments and schedule.
- Any checks that avoid rebooting during active VM/container workloads or backup jobs.

Do not infer that the host will reboot simply because `unattended-upgrades` installed packages. Debian's unattended-upgrades reboot behavior is separately configurable; see the [Debian unattended-upgrades reference](https://wiki.debian.org/UnattendedUpgrades).

## 3. CPU frequency governor persistence

A separate CPU-governor configuration was implemented for the Proxmox host. This is a persistent performance/power policy applied at host startup; it is **not** an update script and it is separate from thermal monitoring or fan control.

The exact governor selected, script path, systemd unit name, and CPUFreq driver observed on the live DXP6800 Pro were not captured in the files available for this repository update. This page therefore records the presence of the local setup without guessing whether the target policy is `performance`, `powersave`, or another supported governor.

The Linux kernel exposes CPU frequency scaling through CPUFreq drivers, governors, and policy interfaces. The available governors depend on the active driver and platform. See the [Linux kernel CPUFreq documentation](https://docs.kernel.org/admin-guide/pm/cpufreq.html).

For a complete host record, capture the live values and service definition from the node and add them here. At minimum, record the active CPUFreq driver, the available and selected governor for each policy, the persistent configuration/script, and its systemd unit or boot integration. Do not apply a generic governor value blindly to another CPU or kernel.

## 4. LXC application auto-reboot is a different setting

The Community Scripts `update-apps.sh` helper has a `var_auto_reboot` option. It controls whether an **LXC container** is automatically rebooted when its application update requires it; it does not reboot the Proxmox host.

The example in [the host management guide](host-management.md) deliberately sets:

~~~bash
var_auto_reboot=no
~~~

This keeps guest restarts explicit in the example. Change it to `yes` only after deciding that automatic reboots of the selected containers are acceptable. The exact supported options are documented in the [upstream `update-apps.sh` source](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/pve/update-apps.sh).

## 5. Separate update layers

| Mechanism | Scope |
|---|---|
| CronMaster-managed `unattended-upgrades` | Configured Debian/Proxmox package origins; not a reviewed full PVE upgrade |
| Local APT safety hook | Blocks unsafe package transactions proposing removal of protected Proxmox core packages |
| Host automatic-reboot automation | Proxmox host; exact trigger and schedule still need to be recorded |
| CPU governor persistence | CPU frequency policy applied at host startup; not an update |
| Community Scripts `update-lxcs.sh` | Operating-system package updates inside selected LXC guests |
| Community Scripts `update-apps.sh` | Application-specific updates inside tagged/supported LXC guests; optional guest auto-reboot |
| Proxmox VE host upgrade | Separate manual/reviewed maintenance operation |

## 6. What remains to be committed as source

The current repository contains the documentation and upstream references, but it does not yet contain the host-local implementation files for the automatic reboot mechanism, CPU governor persistence, APT safety hook, or CronMaster job definitions. Keep credentials and secrets out of Git; export only the executable scripts, non-secret unit/config files, and redacted job definitions.

Once those local files are checked in, add exact paths, invocation examples, rollback behavior, test results, and the relevant host-specific settings to this page.
