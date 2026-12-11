# ProxMenux — the Proxmox Swiss-army-knife

*One menu, a lot fewer browser tabs.*

[ProxMenux](https://github.com/MacRimi/ProxMenux) is an open-source, menu-driven toolkit for Proxmox VE. It brings many common host, VM, LXC, storage, networking, security and maintenance workflows into a terminal menu, and also deploys an optional self-hosted monitoring dashboard.

Think of it as a Swiss-army-knife-style toolbox for Proxmox—not a replacement for understanding what a command changes.

> 💡 **Technician's tip:** Great for discovering tools and saving keystrokes. Still read the action before confirming it. A menu does not make a disk wipe less permanent.

## What it includes

The upstream project currently has two components:

### ProxMenux Scripts

Launch the terminal interface with `menu`. Its menu areas include post-install optimizations, VM and LXC creation, GPU/Coral TPU passthrough, disk and storage management, network diagnostics, security tools, utilities, host backup/restore and a curated command reference.

### ProxMenux Monitor

The installer also registers the ProxMenux Monitor service. The dashboard provides host metrics and health monitoring, notifications, an integrated web terminal and a REST API. It is a separate component from the terminal menu and can be managed from **Settings → ProxMenux Monitor** inside ProxMenux.

See the [official introduction](https://proxmenux.com/en/docs/introduction/) for the current feature overview.

## Install the stable version

Run on the Proxmox host as root:

~~~bash
bash -c "$(wget -qLO - https://raw.githubusercontent.com/MacRimi/ProxMenux/main/install_proxmenux.sh)"
~~~

The installer handles its dependencies, places the script tree under `/usr/local/share/proxmenux/`, creates the launcher at `/usr/local/bin/menu`, and registers `proxmenux-monitor.service`.

Stable is the default channel. Beta is a separate opt-in installer; do not use it on the production host unless you specifically want to test pre-release changes.

First launch:

~~~bash
menu
~~~

On first launch, select the preferred language and explore the main menu.

## A sensible first visit

1. Open **Post-Install** to review available baseline options, but compare them with the actions already taken using [Community Scripts PVE Post Install](first-steps.md).
2. Browse the **Network** and **Storage** sections to understand what the toolkit can inspect or change.
3. Use the VM/LXC and GPU passthrough wizards when you need those workflows; check the underlying Proxmox configuration before changing an existing guest.
4. Open **Settings → ProxMenux Monitor** if you want to manage or enable the monitoring dashboard.
5. Keep the official Proxmox UI and shell access available as your recovery path.

Some workflows can alter APT sources, kernels, network interfaces, storage, guest configuration or security settings. Review prompts, create backups, and avoid batching unrelated optimizations.

## Updates

ProxMenux checks for updates when `menu` is launched. If a new release is available, the stable installer can update the installed files in place after confirmation. No separate CronMaster job is needed for this built-in update flow.

If the update prompt appears inside the Monitor's WebSocket terminal, follow the message and run the installer from a normal SSH session or the Proxmox console.

## Service checks

The Monitor service is registered as:

~~~bash
systemctl status proxmenux-monitor
journalctl -u proxmenux-monitor -n 50 --no-pager
~~~

Do not expose an administrative dashboard or integrated terminal to the public internet. Keep access within a trusted management network or a properly restricted private VPN.

## Uninstall

The upstream uninstall workflow is available through **Settings → Uninstall ProxMenux** in the menu. Review the removal options before confirming; the installer may offer to remove selected dependencies as well.

## On this DXP6800 Pro

ProxMenux is installed on the documented host, but its exact installed version was not captured in the host record. The existing [host management guide](host-management.md) also documents its installation command and self-update behavior.

Upstream references: [ProxMenux repository](https://github.com/MacRimi/ProxMenux) · [installation guide](https://proxmenux.com/en/docs/installation/) · [introduction](https://proxmenux.com/en/docs/introduction/).
