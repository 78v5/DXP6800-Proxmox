# Host management tools

This page records the host-level utilities installed alongside Proxmox VE on the DXP6800 Pro. Run installers as root on the Proxmox node. These are third-party projects, not Proxmox components; review each upstream installer before executing it. See [First steps after installing Proxmox VE](first-steps.md) for the recommended initial setup sequence, and the [ProxMenux field guide](proxmenux.md) for its feature overview. See the [source index](sources.md) for upstream repositories, original installer scripts and documentation.

## ProxMenux

ProxMenux is installed on the documented host. Its installed version was not captured in the host record.

Stable installation:

~~~bash
bash -c "$(wget -qLO - https://raw.githubusercontent.com/MacRimi/ProxMenux/main/install_proxmenux.sh)"
~~~

Launch it from an SSH session or the Proxmox console:

~~~bash
menu
~~~

The installer creates the menu launcher at **/usr/local/bin/menu**, installs its script tree under **/usr/local/share/proxmenux/**, and registers the Monitor service. Stable is the default channel; the beta installer is a separate, explicit choice and is not used by this host record.

**Self-update:** ProxMenux checks for an available update when the menu is launched. Accept the update prompt from SSH or the local console to update in place. No separate CronMaster job is needed for this built-in update flow.

For the feature overview, safe-first-visit suggestions and Monitor component details, see [ProxMenux — the Proxmox Swiss-army-knife](proxmenux.md).

Upstream: [ProxMenux installation and update documentation](https://proxmenux.com/en/docs/installation/).

## ANAS

ANAS is installed on this host at **0.4.6** and is used for Samba/storage management in the Proxmox UI.

For a fresh installation, download the desired release archive from [ANAS Releases](https://github.com/ccebelenski/anas/releases), copy it to the Proxmox node, and run:

~~~bash
tar xzf anas-<version>.tar.gz
cd anas-<version>
./install.sh --install-deps
~~~

The upstream installer requires a Proxmox VE node, Node.js 20 or newer, and ZFS 2.2 or newer. The dependency flag is intended for a fresh node; when those prerequisites are already present, the standard invocation is:

~~~bash
./install.sh
~~~

ANAS is served through the Proxmox web UI at **/anas** on the normal PVE HTTPS endpoint; it does not require a separate public-facing service endpoint.

**Upgrade path:** download the new release archive and re-run its installer with **./install.sh**. The upstream installer performs preflight checks, backs up the existing installation, installs the release, runs a health check, and integrates with the PVE UI; it is designed to roll back if the installation fails.

### Host-specific ANAS / PVE-mods updater

A separate updater was implemented for ANAS and PVE-mods and is invoked through CronMaster. It has check and apply modes. The recorded check/apply run found ANAS **0.4.6** and PVE-mods **2.3.2** already current, so it verified the no-update path only.

No newer release was available during that test. The actual release download/install path and the major-version update policy therefore remain **unverified**. Do not treat the current no-update result as proof that an upgrade has been completed successfully.

The updater's exact host-local path and CronMaster job arguments are not reproduced here because they were not captured in the versioned project files. Do not replace the script or invent a new path based only on this note.

Upstream: [ANAS source and installation instructions](https://github.com/ccebelenski/anas).

## CronMaster

CronMaster is installed on the Proxmox host using the official Proxmox Community Scripts addon installer. It is the central scheduler for host maintenance tasks, including the configured unattended-upgrades workflow.

Installer:

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/addon/cronmaster.sh)"
~~~

The Community Scripts installer deploys CronMaster under **/opt/cronmaster**, creates the **cronmaster.service** systemd unit, and provides its web UI on port **3000** by default. The initial credentials are written to **/root/cronmaster.creds**; keep that file private and never commit or paste its contents into an issue or repository.

Basic service checks:

~~~bash
systemctl status cronmaster
journalctl -u cronmaster -n 100 --no-pager
~~~

### CronMaster self-update

The Community Scripts installer creates this updater:

~~~bash
/usr/local/bin/update_cronmaster
~~~

Running it re-enters the official addon installer in update mode. The updater checks for a newer CronMaster release, backs up the configuration and persistent script/data/snippet directories, deploys the latest prebuilt release, restores the backup, and starts the service again.

Keep port 3000 restricted to trusted management networks. The service runs with root privileges; do not expose it directly to the public internet.

Upstream: [Community Scripts CronMaster installer](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/addon/cronmaster.sh) and [CronMaster project](https://github.com/fccview/cronmaster).

## Community Scripts update helpers

These are separate tools with different scopes. Neither performs a Proxmox VE host upgrade.

### Update LXC guest operating systems

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/update-lxcs.sh)"
~~~

This helper updates OS packages inside selected LXC guests. It is not the application updater and does not upgrade the Proxmox host. The stock helper is interactive; verify its prompts and execution mode before scheduling it as a headless CronMaster task.

### Update supported applications inside LXCs

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/update-apps.sh)"
~~~

This helper runs application update routines inside LXC containers that carry the recognised **community-script** or **proxmox-helper-scripts** tags. It does not update every LXC automatically and does not update Docker Compose stacks just because they run inside a container.

A non-destructive dry run for all running, tagged containers:

~~~bash
var_container=all_running var_skip_confirm=yes var_dry_run=yes bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/update-apps.sh)"
~~~

For an unattended run, explicitly choose the backup storage, container scope, reboot policy, and error handling. Example template (confirm that **local** is a valid backup storage on the node before using it):

~~~bash
var_backup=yes var_backup_storage=local var_container=all_running var_unattended=yes var_skip_confirm=yes var_auto_reboot=no var_continue_on_error=yes bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/update-apps.sh)"
~~~

The options are environment variables so the same command can be used as a CronMaster job. Review the current upstream script before scheduling it; its options and supported-container detection can evolve.

Upstream: [update-lxcs.sh](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/pve/update-lxcs.sh) and [update-apps.sh](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/pve/update-apps.sh).

## Host APT, reboot and CPU governor automation

The host also has a local APT safety guard, a separate automatic-reboot mechanism, and a persistent CPU-governor configuration. Their known scope and the implementation details that still need to be exported are recorded in [Host update and performance automation](host-automation.md). Do not confuse the host reboot mechanism with the `var_auto_reboot` option in `update-apps.sh`, which only applies to LXC guests.

## Keep the update layers separate

- **ProxMenux** updates when its menu is launched and the update is accepted.
- **ANAS** is upgraded by re-running the installer from a downloaded release archive. The custom ANAS/PVE-mods check/apply updater is a separate CronMaster-managed mechanism; its actual upgrade path still needs a successful newer-release test.
- **CronMaster** updates through **/usr/local/bin/update_cronmaster**.
- **update-lxcs.sh** updates guest operating-system packages.
- **update-apps.sh** updates supported Community Scripts-managed applications inside tagged LXCs.
- **Proxmox VE host upgrades** remain a separate, controlled operation. Do not use the LXC/app updaters as a substitute for reviewing a PVE host upgrade.
