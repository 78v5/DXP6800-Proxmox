# First steps after installing Proxmox VE

*The host is installed. The fun—and the configuration choices—start now.*

This is a practical starting sequence for a fresh Proxmox VE node before adding storage pools, hardware tweaks, containers or application stacks. It is written around the DXP6800 Pro's Proxmox VE 9 / Debian 13 environment, but the principles apply more broadly.

> 💡 **Technician's tip:** Get basic access, repositories, backups and remote recovery sorted before installing ten helper tools. Future-you will appreciate the boring bits.

## 0. Before running post-install scripts

- Confirm you can reach the Proxmox web UI and local console/SSH.
- Record the management address and hostname. A DHCP reservation on the router is often easier to maintain than an undocumented static address inside the host.
- Confirm hostname resolution and system time.
- Make sure any existing custom APT repository files are backed up and understood.
- Keep a way to reach the machine locally in case a network change cuts off remote access.

Do not run host network changes over your only remote session unless you have console access available.

## 1. Community Scripts — PVE Post Install

The Community Scripts **PVE Post Install** helper provides an interactive workflow for repository configuration, optional subscription-nag removal, optional HA changes, a Proxmox update and a reboot.

Run it in the Proxmox host shell:

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/post-pve-install.sh)"
~~~

Upstream: [PVE Post Install documentation](https://community-scripts.org/scripts/post-pve-install) · [script source](https://github.com/community-scripts/ProxmoxVE/blob/main/tools/pve/post-pve-install.sh).

### What to choose

The helper changes real APT configuration and can run a full package upgrade. Read each prompt instead of treating the wizard as a "yes to everything" button.

| Prompt / action | Practical guidance |
|---|---|
| Migrate Proxmox VE 9 sources to deb822 | Appropriate for a standard PVE 9 / Debian 13 installation. Review custom sources first: the helper can disable legacy `.list` entries and replace repository files. |
| Enterprise repository | Keep it enabled if you have a valid Proxmox subscription. Without one, disable the Enterprise repository to avoid subscription-authentication errors. |
| No-Subscription repository | For a non-subscription home/lab node, enable the PVE no-subscription repository. It provides updates, but packages are less extensively validated than the Enterprise channel; it is not the preferred channel for production-critical systems. |
| Ceph repositories | Configure them only when this node is actually using Ceph. A standalone ZFS/local-storage host does not need Ceph repositories just because the wizard offers them. |
| PVE Test repository | Leave it disabled unless you deliberately want to test packages before they are generally available. |
| Subscription nag | Optional cosmetic choice. See the note below. |
| High Availability | Do not enable HA on a standalone single-node host. HA is for a properly configured cluster with the required quorum and storage/network design. |
| Update Proxmox VE now | Prefer **No** on the first pass. Review repository configuration and the proposed package transaction separately before upgrading. |
| Reboot | Reboot later in a planned maintenance window, after checking running VMs/CTs and backups. |

The script's PVE 9 path can migrate sources to deb822 format and disable/rename legacy source files. If you have third-party repositories or local source customizations, inspect and back them up before accepting that change.

### About the subscription banner

The **subscription nag** is the reminder shown in the Proxmox web interface when the node does not have a paid subscription. The helper offers an optional way to hide it.

This is a UI modification, not a subscription, license or repository setting. In the current helper, opting in installs a local script and an APT post-invoke hook so the UI patch is reapplied after package operations. Proxmox may change the web UI in a future update, so this cosmetic patch can need maintenance.

> 💡 **Technician's tip:** If you choose to hide the nag, hard-refresh the browser afterwards with **Ctrl+Shift+R**. Clearing the browser cache is also recommended by the helper.

A paid subscription is the supported way to use the Enterprise repository and receive Proxmox subscription support. The no-subscription repository is a separate option; hiding the reminder does not turn one into the other.

### Update and reboot are separate decisions

The helper's update option runs `apt update` followed by `apt -y dist-upgrade`. Its reboot option reboots the host. These are not harmless cosmetic steps.

For this project, keep the same rule used elsewhere in the docs: review the APT resolver output, make sure backups are current, and stop if a transaction proposes removing `proxmox-ve`, `pve-manager` or another critical package. See [Host update and performance automation](host-automation.md).

## 2. ProxMenux — the Swiss-army-knife-style toolkit

[ProxMenux](proxmenux.md) is a menu-driven toolbox for common Proxmox host, VM, LXC, storage, network, security and maintenance tasks. It also includes an optional self-hosted monitoring dashboard.

Install the stable version, review the available workflows, and use its Post-Install section only after you understand which changes the Community Scripts helper has already made.

> ⚠️ **Avoid double-tweaking:** Community Scripts PVE Post Install and ProxMenux Post-Install Optimizations overlap in some areas. Don't apply both sets of repository, kernel, network or performance changes blindly. Choose the options you need, one change at a time, and keep a recovery path.

## 3. Set up backups before experimenting

Before installing hardware drivers or changing storage/network configuration:

- Add backup storage that is independent of the host's main system disk where possible.
- Configure scheduled VM/CT backups and retention.
- Run at least one test backup and verify that it can be browsed/restored.
- Keep a separate copy of essential host configuration and notes.

A snapshot is useful for some rollbacks, but it is not a substitute for an independent backup.

## 4. Secure the management plane

- Create named administrator accounts with only the required Proxmox permissions.
- Enable two-factor authentication for interactive administrators.
- Keep the management interface on a trusted network.
- Use [Tailscale](tailscale.md) or another private VPN for remote administration rather than publishing TCP 8006 directly to the internet.
- Review Proxmox firewall and Tailscale access rules together. A VPN connection should not automatically mean every tailnet device gets unrestricted root-level access.

## 5. Confirm the node is healthy

Useful baseline commands:

~~~bash
pveversion -v
ip -br addr
timedatectl
systemctl --failed
pvesm status
~~~

If using ZFS, also inspect:

~~~bash
zpool status
zpool list
~~~

Save the baseline output somewhere private. Remove hostnames, addresses, serials and other identifiers before sharing diagnostic output publicly.

## 6. Continue with hardware-specific setup

Once the baseline is stable, continue with:

- [Installation and hardware verification](installation.md)
- [Thermal monitoring](thermal-monitoring.md)
- [Fan monitoring and caveats](fan-monitoring.md)
- [Host management and update tools](host-management.md)
- [Jellyfin and Intel iGPU optimization](jellyfin.md)

The point is to create a stable baseline before adding optional tweaks. If something breaks later, you want to know which change did it—not have to interrogate twelve scripts and a suspiciously quiet NAS.
