# Installation and verification

Run commands as `root` on the Proxmox host. Review scripts before execution. These instructions describe the tested setup; they are not a promise that every future kernel or upstream driver release will work.

For a fresh Proxmox node, start with [First steps after installing Proxmox VE](first-steps.md) before adding hardware-monitoring drivers.

For the host-level management tools installed on this node — ProxMenux, ANAS and CronMaster — see [Host management tools](host-management.md). That guide also records their respective self-update paths and the Community Scripts LXC update helpers.

## 1. Install/read `lm-sensors`

The tested host already had `lm-sensors` installed. If absent:

~~~bash
apt-get update
apt-get install lm-sensors
sensors
~~~

Start with `sensors` before installing any extra driver. It should show whatever the in-tree kernel drivers expose.

## 2. Enable SATA drive temperatures with `drivetemp`

The tested Proxmox kernel shipped `drivetemp.ko` in-tree. Verify it exists:

~~~bash
modinfo drivetemp
~~~

Load it and persist it across boots:

~~~bash
modprobe drivetemp
echo drivetemp > /etc/modules-load.d/drivetemp.conf
sensors
~~~

`scripts/configure-drivetemp.sh` performs these steps with basic preflight checks.

## 3. Install extended IT87 support for IT8613E

The built-in kernel `it87` module did not expose the DXP6800 Pro's IT8613E fan sensor channels in the tested setup. The external upstream driver was installed using its DKMS installer:

~~~bash
apt-get install dkms build-essential git "proxmox-headers-$(uname -r)"
cd /usr/src
git clone https://github.com/frankcrawford/it87.git
cd /usr/src/it87
./dkms-install.sh
~~~

After installation, verify:

~~~bash
dkms status -m it87
modinfo -n it87
dmesg -T | grep -iE 'it87|IT8613E' | tail -n 30
sensors
~~~

The tested output included `Found IT8613E chip at 0xa30, revision 12` and readings for `fan2`, `fan3`, and `fan4`.

Persist module loading:

~~~bash
echo it87 > /etc/modules-load.d/it87.conf
~~~

Alternatively, use `scripts/install-it87-dkms.sh`. By default it clones the current upstream default branch; use `IT87_REF` to choose a reviewed tag/commit. For reproducible deployments, pin a commit after validating it on the target kernel.

## 4. Enable PVE-mods node-info metrics

The tested PVE-mods `node_info` configuration used:

~~~ini
[lm_sensors]
enabled=1
enable_cpu=1
enable_ram_temp=0
enable_hdd_temp=1
enable_nvme_temp=1
enable_other_temp=1
enable_fan_speed=1
display_zero_speed_fans=0
~~~

Only set `enable_hdd_temp=1` after confirming `drivetemp` sensors exist. Only set `enable_fan_speed=1` after confirming real tachometer readings in `sensors`.

After configuration changes, restart the Proxmox proxy if the PVE-mods instructions require it:

~~~bash
systemctl restart pveproxy
~~~
