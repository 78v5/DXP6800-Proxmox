# Fan monitoring (read-only)

## Verified detection

The extended Frank Crawford IT87 driver was installed via DKMS for kernel `7.0.14-33-pve`. The driver logged:

```text
it87: Found IT8613E chip at 0xa30, revision 12
```

The `sensors` output exposed:

| Channel | Sample reading |
|---|---:|
| `fan2` | 1885 RPM |
| `fan3` | 1650 RPM |
| `fan4` | 1569 RPM |

These are sample tachometer values. The physical assignment of each channel to CPU/system fan headers is not verified. Do not label them as CPU fan or chassis fan without physical or manufacturer-backed validation.

## Safety boundary

This project enables read-only RPM display. It does not configure fan curves or control outputs. Do not run `sensors -s`, write to `/sys/class/hwmon/*/pwm*`, or run scripts that change PWM duty cycles. The observed `pwm5` value was already marked `MANUAL CONTROL`; this project did not change it.

## DKMS maintenance

The external driver is built against the target Proxmox kernel and its matching headers. Kernel upgrades require a successful DKMS rebuild for the new kernel. After each kernel update, verify the module status and loaded path before assuming the IT8613E readings remain available:

~~~bash
uname -r
dkms status -m it87
modinfo -n it87
dmesg -T | grep -iE 'it87|IT8613E' | tail -n 30
sensors
~~~
