# CronMaster integration

CronMaster is installed on the Proxmox host using the official [Community Scripts addon](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/addon/cronmaster.sh). It is used as the central scheduler for host maintenance tasks, including the configured unattended-upgrades workflow.

## Installation

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/addon/cronmaster.sh)"
~~~

The installer creates the `cronmaster.service` systemd service, deploys the application under `/opt/cronmaster`, and creates the self-update helper `/usr/local/bin/update_cronmaster`. The default web UI port is 3000. The initial credentials are saved in `/root/cronmaster.creds`; never copy that file into this repository or share its contents.

## CronMaster self-update

~~~bash
/usr/local/bin/update_cronmaster
~~~

The helper re-runs the official addon installer in update mode. The update path checks for a newer upstream CronMaster release, backs up the configuration and persistent data/script/snippet directories, deploys the latest prebuilt release, restores the backup, and starts the service.

The service runs as root. Restrict its web UI to trusted management networks and do not expose it directly to the public internet.

## Scheduled update tasks

The host uses CronMaster as the central scheduler. The exact task definitions, command arguments, and schedules live in the host's CronMaster configuration and are not exported here.

### ANAS / PVE-mods updater

A custom check/apply updater for ANAS and PVE-mods is managed from CronMaster. The recorded check/apply run found ANAS **0.4.6** and PVE-mods **2.3.2** already current, confirming only the no-update path. The download/install path and major-version update policy still need validation against an actual newer release.

The custom script's host-local path and exact job arguments were not captured in the versioned files; this example therefore records the integration without inventing a command or moving the script into the repository.

### Community Scripts LXC updates

For interactive LXC guest OS package updates:

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/update-lxcs.sh)"
~~~

For an application-update dry run against all running tagged containers:

~~~bash
var_container=all_running var_skip_confirm=yes var_dry_run=yes bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/update-apps.sh)"
~~~

The application updater recognises containers tagged `community-script` or `proxmox-helper-scripts` by default. It does not update every LXC or Docker Compose stack.

An unattended application update can be parameterised with environment variables. Example template — confirm that `local` is a valid backup storage on the node before use:

~~~bash
var_backup=yes var_backup_storage=local var_container=all_running var_unattended=yes var_skip_confirm=yes var_auto_reboot=no var_continue_on_error=yes bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/update-apps.sh)"
~~~

Use the current upstream script's help and configuration options before scheduling it. Start with a dry run; define backup storage, container scope, reboot behavior, and error handling deliberately.

The stock `update-lxcs.sh` helper is interactive. Validate how it behaves when launched by a non-interactive CronMaster job before scheduling it unattended.

## Host update guard, reboot and CPU governor

The host's unattended-upgrades workflow is managed by CronMaster. A local APT safety hook was implemented to stop transactions that propose removing core Proxmox packages (including `proxmox-ve` and `pve-manager`). A separate host auto-reboot mechanism and a persistent CPU-governor configuration were also implemented. Their exact host-local script/unit paths, reboot trigger, governor value, and job arguments have not yet been exported into this repository; see [Host update and performance automation](../../docs/host-automation.md).

The `var_auto_reboot` setting in the Community Scripts app updater applies to **LXC containers**, not the Proxmox host. The example above sets it to `no` deliberately. Keep guest reboots and host reboots as different jobs with different safeguards.

## Scheduling and separation

Keep these jobs conceptually separate:

- CronMaster's own update: `/usr/local/bin/update_cronmaster`.
- ProxMenux self-update: launch `menu` and accept its update prompt.
- ANAS/PVE-mods: custom check/apply updater; apply path remains unverified.
- LXC guest OS packages: `update-lxcs.sh`.
- Supported LXC application updates: `update-apps.sh`.
- Proxmox VE host upgrades: a separate, controlled maintenance task, not part of the LXC/application update helpers.

Do not store CronMaster credentials, exported secrets, or host-specific network details in Git.
