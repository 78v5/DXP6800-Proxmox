# Tailscale — private remote management

*Manage the Proxmox host while away without putting the Proxmox login page on the public internet.*

Tailscale creates a private network between approved devices. Installing it directly on the Proxmox host allows an authenticated device in the same tailnet to reach the host's management services over its Tailscale address.

This guide covers **remote access to the Proxmox host itself**. It does not automatically make every VM, LXC or LAN device reachable.

## Install on the Proxmox host

The documented host runs Debian 13 (Trixie). Tailscale's official Linux installer supports Debian-based distributions.

Run on the Proxmox host:

~~~bash
curl -fsSL https://tailscale.com/install.sh | sh
~~~

Then authenticate the node to your tailnet:

~~~bash
tailscale up
~~~

Open the authentication URL shown in the terminal and approve the device using your Tailscale identity provider.

Official instructions: [Install Tailscale on Linux](https://tailscale.com/docs/install/linux).

## Verify and connect

Check the service and tailnet status:

~~~bash
systemctl status tailscaled
tailscale status
tailscale ip -4
~~~

The last command shows the host's Tailscale IPv4 address. From an approved device with Tailscale connected, open:

~~~text
https://<PROXMOX-TAILSCALE-IP>:8006
~~~

SSH can also use the same address if SSH is enabled and permitted by the host firewall:

~~~bash
ssh root@<PROXMOX-TAILSCALE-IP>
~~~

The Proxmox web UI may show a certificate warning when accessed by a Tailscale IP because the default node certificate is not automatically issued for that address. Do not treat an untrusted certificate as proof of identity; use a certificate whose name matches the address/name you use if you want browser-trusted HTTPS.

MagicDNS can provide a stable tailnet hostname instead of remembering an address. The exact hostname depends on the device name and tailnet DNS configuration.

## Keep access narrow

- Restrict TCP **8006** to your own administrator devices/users in the Tailscale access policy.
- Restrict SSH separately; do not assume everyone who can join the tailnet should have shell access to the Proxmox host.
- Review the local Proxmox firewall rules as well as Tailscale grants/ACLs. Both layers must permit the connection.
- Use Tailscale's current **grants** policy syntax for new access rules; ACLs remain supported for existing configurations.
- Keep Proxmox two-factor authentication enabled. Tailscale protects the network path; it does not replace Proxmox account authentication or authorization.

> ⚠️ **Do not publish the Proxmox UI.** Avoid router port forwarding for TCP 8006 and do not put the Proxmox login UI behind a public Cloudflare Tunnel. Use the tailnet for private administration.

See [Tailscale access control](https://tailscale.com/docs/features/access-control) and [grants](https://tailscale.com/docs/features/access-control/grants).

## Host access versus full-LAN access

Installing Tailscale on the Proxmox host gives tailnet devices a route to that host's Tailscale address. It does **not** automatically route traffic to every machine on the home LAN.

To access additional LAN devices remotely, configure a dedicated subnet router and explicitly approve the advertised LAN route. This is a separate network design step; do not add `--advertise-routes` just to reach the Proxmox web UI.

A separate small LXC can be a cleaner place for subnet-router duties if you later decide to provide remote access to the wider LAN. Document the route, firewall behavior and access policy before enabling it.

## Useful checks

~~~bash
tailscale status
tailscale netcheck
journalctl -u tailscaled -n 50 --no-pager
~~~

Never commit Tailscale auth keys, reusable auth URLs, device keys or private tailnet policy data to this repository.
