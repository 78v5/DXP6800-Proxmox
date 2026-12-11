# LED integration — DXP6800 Pro

## Implementation

The LED integration uses the built-in userspace backend in [UGREEN-NAS-Hardware](https://github.com/BearHero520/UGREEN-NAS-Hardware), exposed through the `ugreenctl` command line.

For the DXP6800 Pro, the profile is named `dxp6800pro-legacy`. It declares these logical LED targets:

- `power`
- `netdev`
- `disk1` through `disk6`

The transport is the legacy I²C block protocol. It is not the ARM GPIO implementation and it is separate from the ITE IT8613E fan-control path. The profile is marked **experimental** by the upstream project. The owner has independently tested the integration on this DXP6800 Pro and reports that it works great; this adds physical, host-specific validation beyond the upstream profile's experimental classification.

The legacy I²C profile expects the controller at address `0x3a` and checks identity register `0x5a` for `0xc5b2`. The tool dynamically discovers the matching bus and rejects ambiguous buses, unexpected identity, and conflicting kernel/vendor/third-party ownership. Do not hard-code an I²C bus number or bypass a failed preflight.

## What has been verified on this host

The saved build transcript for this NAS shows that:

- The `ugreenctl`, `ugreenctl-ledd`, and `ugreen_leds_cli` build targets completed.
- The model detector identified `dxp6800pro` using the host DMI product name.
- The model listing showed `led-profile=dxp6800pro-legacy (experimental)`.
- CTest completed with `33/33` tests passing, including LED CLI, LED backend, LED holder, and LED compatibility tests.

In addition, **the owner confirms that the LED integration has been physically tested on this DXP6800 Pro and is working great.** This is a user-reported successful hardware test on the documented host, not merely a successful build or fixture test. The precise list of targets, modes, and individual readback/restore checks was not recorded, so the documentation does not claim exhaustive testing of every feature combination.

The upstream `dxp6800pro-legacy` profile remains labelled experimental. Keep all existing safeguards and do not assume that this single-host validation certifies other models or hardware revisions.

## Proxmox deployment boundary

Run the tool on the **bare-metal Proxmox host**. Do not infer hardware availability from a VM or LXC; their DMI, I²C device, sysfs and lock views may not represent the physical NAS.

The DXP6800 Pro uses the I²C backend. It does **not** need the ARM GPIO holder `ugreenctl-ledd` running as a systemd service. Although that binary was built as part of the wider project, its persistent GPIO line-holding purpose is for specific ARM GPIO profiles. Do not enable the GPIO holder service for this DXP6800 Pro integration.

The direct I²C backend uses a process lock at `/run/ugreenctl-led-mcu.lock`. It refuses to operate when the target is bound to a driver or another known LED controller is present. It does not load or unload kernel modules. Coordinate with any vendor or third-party LED utility; do not run two LED controllers concurrently.

## Read-only discovery first

After installing a matching release of `ugreenctl`, run these on the Proxmox host:

```bash
sudo ugreenctl led list --json
sudo ugreenctl led status --json
```

- `led list` shows the profile's declared targets and features; it does not access the I²C device.
- `led status` reads the live bus/controller state and is the important hardware preflight.

Stop if the model, bus, controller identity, ownership, or live state is unexpected. Do not try another bus manually or use force to bypass a failed identity/ownership check.

## Preview and write semantics

A write command without `--apply` is a preview. The DXP6800 Pro profile is experimental upstream, so hardware writes require **both** `--force` and `--apply`. `--force` acknowledges the experimental profile; it does not bypass model matching, I²C identity, controller ownership, locking, or readback checks.

Example preview (no hardware write):

```bash
ugreenctl led set disk1 --color blue --brightness 50% --mode on
```

A write example, shown for reference — use only after the preceding read-only status output is understood and you deliberately accept the experimental status:

```bash
sudo ugreenctl led set disk1 --color blue --brightness 50% --mode on --force --apply
```

The same guarded-write requirement applies to `led on`, `led off`, `led identify`, and multi-target commands. Multi-target operations are not hardware-atomic; an error can occur after earlier targets have changed. The tool reports completed operations rather than silently switching protocols.

For drive identification, confirm the physical bay relationship separately. Logical names `disk1`–`disk6` are LED profile targets; they are not proof that a Linux device name such as `/dev/sda` corresponds to a particular bay. Use the project's disk mapping/locate documentation and verify the physical result before relying on it.

## Build and update discipline

The saved host transcript records a successful build and tests, but it does not preserve the exact upstream commit or output hashes. For a reproducible installation, record the upstream commit SHA, release/archive checksum, and installed binary version before upgrading.

Use the upstream project's own release/build instructions rather than copying its binaries or source into this repository. Do not mix a new `ugreenctl` binary with old model profiles or documentation; install a complete, matching release.

Useful upstream references:

- [Project README and release instructions](https://github.com/BearHero520/UGREEN-NAS-Hardware)
- [LED control guide](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/LED_CONTROL.zh-CN.md)
- [Linux deployment guide](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/LINUX_DEPLOYMENT.zh-CN.md)
- [Hardware support matrix](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/HARDWARE_SUPPORT.md)
