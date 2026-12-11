# Host optimization guide

*Measure first. Change one thing. Measure again.*

This guide collects safe optimization areas for the DXP6800 Pro running Proxmox VE. It separates changes already recorded on this host from investigations that still need measurements. It is not a generic post-install script and does not recommend applying every possible tweak.

For model comparisons, see [hardware compatibility](hardware-compatibility.md). For the actual snapshot, benchmark commands and result template, see [performance and reliability](performance.md).

## Ground rules

1. Capture the current state before changing it.
2. Keep the kernel, BIOS, workload, ambient temperature, power policy and storage layout constant when comparing results.
3. Change one variable at a time and retain a rollback path.
4. Prefer kernel-supported interfaces and read-only diagnostics.
5. Never use raw disks as fio targets. Use a disposable test file on the intended filesystem.
6. Do not copy BIOS, fan, LED, WOL, PCIe or Super I/O settings from another UGREEN model without model-specific validation.

## Existing host changes and evidence

| Area | Recorded state | What remains to prove |
|---|---|---|
| CPU cooling | Original thermal compound replaced with Honeywell PTM7950 phase-change material | No matched pre-change thermal log; do not claim a quantified temperature reduction |
| CPU frequency policy | A persistent CPU governor configuration was implemented | Exact selected governor, CPUFreq driver, HWP/EPP state and measured effect have not yet been exported |
| Hardware monitoring | CPU, SATA, NVMe, NIC and IT8613E sensors are exposed | Sensor limits and all channel mappings are not calibrated |
| Fan telemetry | IT87 DKMS driver exposes fan tachometer readings | Physical fan-to-header mapping remains unverified; repository does not control PWM |
| Intel iGPU | Jellyfin QSV/VA-API profile and render-device passthrough are documented | Validate a forced real transcode with FFmpeg logs and intel_gpu_top |
| Host reliability | APT package safety guard and scheduled maintenance workflow are documented | Export redacted implementation files/job definitions to make the setup reproducible |

## 1. CPU frequency, power and sustained performance

The Intel Core i5-1235U has 2 Performance-cores and 8 Efficient-cores, with 12 threads. Intel lists 15 W Processor Base Power and 55 W Maximum Turbo Power. These are processor specification values, **not** measurements of this NAS's sustained package power or wall power. Cooling, BIOS policy, firmware limits and workload affect what the chassis can sustain.

### Capture the active policy

Run read-only checks on the Proxmox host:

~~~bash
lscpu
cpupower frequency-info 2>/dev/null || true

for policy in /sys/devices/system/cpu/cpufreq/policy*; do
    [ -d "$policy" ] || continue
    echo "===== $policy ====="
    for item in scaling_driver scaling_governor scaling_available_governors \
                scaling_min_freq scaling_max_freq energy_performance_preference \
                energy_performance_available_preferences; do
        [ -r "$policy/$item" ] && printf '%s: %s\n' "$item" "$(cat "$policy/$item")"
    done
done
~~~

If available, capture temperature, frequency, C-state and package-power observations during idle and a consistent sustained workload with turbostat:

~~~bash
turbostat --interval 1
~~~

Record the installed kernel, CPUFreq driver, policy count, governor, minimum/maximum frequencies, EPP where exposed, workload duration, average throughput and thermal behavior. A frequency reading alone is not a performance result.

### Hybrid P-core / E-core scheduling

The i5-1235U is not a homogeneous 10-core CPU: it has two Performance-cores with Hyper-Threading and eight Efficient-cores, for 12 logical CPUs. Supported Linux kernels use Intel's hybrid scheduling support and hardware feedback information to help place work according to CPU capacity and efficiency. The exact behavior depends on kernel support, firmware and whether HWP/HFI information is exposed.

Inspect the topology instead of assuming CPU-number assignments:

~~~bash
lscpu -e=CPU,CORE,SOCKET,NODE,ONLINE,MAXMHZ
dmesg -T | grep -iE 'hfi|hardware feedback' || true
~~~

The kernel-log query is only a quick diagnostic; HFI details may not be logged and any sysfs/debugfs exposure is kernel- and firmware-dependent. Use `lscpu`, kernel logs and the Linux HFI documentation as the inspection path. Do not pin Proxmox services, VMs or containers to presumed P-core CPU IDs based on another NAS. Start with the normal scheduler; consider affinity only after observing a reproducible contention or latency problem and confirming the CPU topology on that host.

### Proxmox VM CPU model

For a standalone Proxmox node, the `host` virtual CPU type can expose the host's supported CPU flags to a VM. This may be useful for software that benefits from newer instruction sets, but it couples the VM configuration to the underlying host CPU and can make live migration to a different CPU model impossible. In a cluster, choose a compatible common CPU model for all nodes instead of setting `host` indiscriminately. CPU type does not allocate P-cores or guarantee a performance improvement; vCPU count, host scheduling, guest workload and memory/storage limits still matter.

Use the setting as an explicit compatibility/performance decision for each VM, not as a global optimization to apply blindly.

### Interpret Intel P-state behavior correctly

Do not interpret the governor label in isolation. With the intel_pstate driver in active mode and Hardware P-states (HWP) enabled, the CPU selects its own P-states and the driver supplies performance/energy hints. In this mode, the performance governor requests a strongly performance-focused EPP/EPB value; powersave uses the current or firmware-provided energy-performance preference. Platform power and thermal limits still apply.

Therefore, changing from powersave to performance is not automatically a free performance improvement, and powersave does not necessarily mean a fixed low clock. Confirm the driver mode, HWP and EPP state before changing policy. The exact governor configured by this host's local persistence mechanism is not yet recorded in Git; do not guess it or overwrite it.

### Safe investigation sequence

1. Record the current CPUFreq policy and live CPU temperature.
2. Run the same CPU workload at a fixed thread count and duration.
3. Record throughput, average/max temperature and package power if available.
4. Inspect the active driver/HWP/EPP behavior.
5. Only then consider a controlled policy comparison, with the original setting recorded for rollback.

Do not force PL1/PL2, undervolting, unsupported MSR values or extra kernel boot parameters as a first step. If total NAS power matters, use a calibrated external power meter; CPU package power is not whole-system power.

## CPU-specific virtualization and media notes

### Intel Quick Sync in an LXC

The i5-1235U's integrated GPU and Quick Sync Video are CPU-level capabilities, but the GPU driver and media stack are still provided by the host kernel and the guest/container user space. For Jellyfin in an LXC, the usual design is to expose the host's `/dev/dri/renderD*` device with correct group permissions, not to pass the entire iGPU through to a VM with VFIO. Validate a forced real transcode with the FFmpeg log and `intel_gpu_top`; do not treat a visible render node as proof of hardware processing. See [the Jellyfin guide](jellyfin.md) for the DXP6800 Pro implementation.

For Alder Lake-P, do not copy old `i915.enable_guc=2` recipes without checking the current kernel and firmware state. Jellyfin's current Intel guidance notes GuC/HuC defaults for this platform; this repository already documents the host-specific validation steps in [Jellyfin's Proxmox host section](jellyfin.md#proxmox-host-validation).

### SATA-controller VFIO passthrough: kernel-version caution

A Proxmox forum report for the **DXP6800 Pro with the i5-1235U** described recurring Intel IOMMU/DMAR PTE write faults during SATA-controller VFIO passthrough under I/O load with kernel `6.17.13-2-pve`. The user reported that `6.17.9-1-pve` had been stable in their earlier test. A later update described successful testing on a subsequent 7.x kernel after adding `intel_iommu=sp_off`, but this remains one user's report; another participant raised the possibility of a hardware/controller fault.

This is not evidence of a universal i5-1235U or Proxmox regression, and it is **not** a recommendation to add `intel_iommu=sp_off`. The report concerns PCIe/SATA controller VFIO passthrough, not ordinary ZFS storage access or Intel iGPU render-node passthrough into an LXC.

If passing a SATA controller through to a storage VM, test after each kernel update with controlled host/guest I/O, monitor `dmesg` for DMAR/IOMMU faults, check guest disk integrity and perform a ZFS scrub where appropriate. Keep backups and a known-good kernel available. Confirm PCI IDs and controller groups on the exact NAS; never copy SATA controller mappings from a different model.

## 2. Cooling and thermal behavior

The owner replaced the original CPU thermal compound with Honeywell PTM7950. The supplied 11 December 2026 dashboard capture is a post-change snapshot: CPU sensor average 47°C, range 45–48°C, at 10.08% CPU utilization. It is not a controlled thermal benchmark and there is no matched pre-change run.

For a useful thermal comparison, repeat a named workload for the same duration with similar ambient temperature, fan mode, drive activity and background services. Record CPU package/core readings, frequency, package power where available and any thermal-throttling indicators.

Also monitor NVMe, SATA and NIC temperatures during sustained storage/network workloads. A single idle snapshot does not prove that the drives or NICs remain below their thermal limits under load. Use the manufacturer and drive-vendor limits for each component rather than inventing a universal threshold.

## 3. RAM and ZFS ARC

The host has 64 GB RAM. Capture actual memory pressure and ARC behavior before considering a cap:

~~~bash
free -h
vmstat 1 10
arc_summary
arcstat 1 10
cat /sys/module/zfs/parameters/zfs_arc_max
~~~

Record the workload while sampling. ARC hit ratio depends on the workload and cache temperature: a warm repeated-read workload is not directly comparable with a cold scan. Distinguish application memory, guest allocations, Linux page cache and ARC.

Do not set zfs_arc_max to an arbitrary percentage solely because a forum post used it. OpenZFS defaults and behavior can vary with OpenZFS version and operating system. Check the documentation for the installed release, review the live ARC maximum and observe whether the host experiences memory pressure, reclaim or swapping. Any ARC change must be measured against VM/LXC memory headroom and the actual storage workload.

## 4. NVMe and ZFS storage

Begin with read-only health and pool checks:

~~~bash
zpool status -v
zpool list
zpool iostat -v 1
nvme list
~~~

Use nvme smart-log or smartctl to inspect the specific controller and drive health. Redact serial numbers, EUI/NGUID values and other device identifiers before sharing output.

For throughput and IOPS, follow the file-based fio method in [performance.md](performance.md). Put a named temporary test file on a dataset backed by the drive/pool being measured. Never point fio at a raw /dev/nvme device, a ZFS member disk or a live VM virtual disk. Include pool topology, compression, record size, fio parameters, throughput, IOPS and latency in the result.

Check NVMe temperature before, during and after longer tests. Compare the drive's reported thermal-warning/throttling indicators with its own datasheet; do not treat the dashboard temperature as a universal pass/fail threshold.

## 5. Network performance and stability

Identify the interface, driver and negotiated link before tuning:

~~~bash
ip -br link
ip -s link
ethtool -i <interface>
ethtool <interface>
ethtool -k <interface>
~~~

Use a separate wired peer with sufficient capacity and iperf3 in both directions. Record the NAS interface, peer NIC, switch path, link speed, MTU, test duration, stream count and results. Then compare a real file transfer to determine whether the storage stack or network path is the bottleneck.

Keep MTU consistent end-to-end before testing jumbo frames. Leave checksum, segmentation and receive offloads at driver defaults unless measurements identify a specific issue. Disabling offloads, forcing link modes or changing IRQ affinity without evidence can reduce throughput or cause instability.

Interface names can depend on PCI topology, firmware and udev naming. After hardware or firmware changes, identify each NIC by MAC address, PCI device and driver rather than assuming an old interface name still maps to the same physical port.

## 6. Intel iGPU and Quick Sync

The i5-1235U includes Intel Quick Sync Video. This is useful for Jellyfin, but GPU visibility alone does not prove a media pipeline is accelerated.

Use the detailed [Jellyfin guide](jellyfin.md) to verify the i915 driver, render-node passthrough, iHD/QSV support, FFmpeg command and a forced playback transcode. On the host, run:

~~~bash
intel_gpu_top
~~~

Correlate Video/Render engine activity with the exact Jellyfin session. The 0% GPU readings in the supplied dashboard screenshot were idle-time observations only. The processor's generation supports AV1 hardware decoding but not hardware AV1 encoding; use H.264 or HEVC as the practical accelerated output targets and validate the actual session.

## 7. PCIe power management and idle consumption

PCIe ASPM and device power states may affect idle consumption, latency and device compatibility. Treat this as an investigation, not a recommended tweak.

Record the current PCIe link capabilities/status and system idle power first. Tools such as lspci -vv and powertop can help inspect link and power-state behavior where the hardware exposes it. Compare idle and active power with the same attached devices and workload.

Do not add pcie_aspm=force, disable ASPM globally or change runtime power-control sysfs values as a generic optimization. A power-saving state that is not correctly supported by a device or firmware can cause link errors, device resets or unreliable storage/network operation.

## 8. Fan telemetry, fan control and Wake-on-LAN

This repository's fan setup is deliberately read-only. The IT87 DKMS driver exposes tachometer readings from the DXP6800 Pro's IT8613E controller, but the physical mapping of fan channels is not yet verified. Do not run sensors -s, write to pwm* files or use forced chip IDs.

The UGREEN-NAS-Hardware project contains useful reverse-engineering notes for DXP6800 Pro and other models. Its support matrix describes some fan/AC-recovery mappings as firmware-derived without a physical validation record, and its WOL mappings also require further physical validation. Treat those details as research evidence only. Do not copy register values, model profiles or write commands into this project without an exact-model test plan, controller-ownership checks, readback and physical validation.

The same restriction applies to LED MCU/I²C operations and AC-recovery settings. The DXP6800 Pro LED integration already documented in this repository has its own safeguards; those safeguards do not certify another NAS model.

## 9. Recommended investigation order

| Priority | Investigation | Evidence to collect before changing anything |
|---|---|---|
| 1 | CPUFreq and governor persistence | CPUFreq driver/mode, HWP, EPP, selected policy and local service/configuration |
| 2 | CPU and thermal baseline | Repeatable CPU workload, temperature, frequency and package power |
| 3 | ZFS ARC and memory pressure | ARC size/hit ratio, available RAM, reclaim/swap and guest workload |
| 4 | NVMe and pool performance | SMART health, temperatures, pool topology and file-based fio results |
| 5 | 10GbE performance | Interface/driver, peer path, iperf3 forward/reverse results and real file copies |
| 6 | Jellyfin hardware transcode | Forced codec tests, FFmpeg logs and intel_gpu_top activity |
| 7 | Idle power and ASPM | Repeated wall-power readings and PCIe/device-state observations |
| 8 | VFIO/controller passthrough stability | Exact PCI IDs/IOMMU groups, kernel version, DMAR logs, controlled I/O and guest pool integrity |
| 9 | Fan/AC/WOL reverse engineering | Exact DMI, controller identity, safe readback and physical validation plan |

Do not perform all changes at once. Keep the last known-good configuration, record the exact change and test one variable at a time.

## References

- [Intel Core i5-1235U specifications](https://www.intel.com/content/www/us/en/products/sku/226261/intel-core-i51235u-processor-12m-cache-up-to-4-40-ghz/specifications.html)
- [Linux CPUFreq documentation](https://docs.kernel.org/admin-guide/pm/cpufreq.html)
- [Linux intel_pstate documentation](https://docs.kernel.org/admin-guide/pm/intel_pstate.html)
- [Linux Intel Hardware Feedback Interface (HFI) documentation](https://docs.kernel.org/arch/x86/intel-hfi.html)
- [Proxmox VE Administration Guide — QEMU CPU configuration](https://pve.proxmox.com/pve-docs/pve-admin-guide.html#qm_cpu)
- [OpenZFS performance and tuning](https://openzfs.readthedocs.io/en/latest/Performance%20and%20Tuning/index.html)
- [OpenZFS module parameters](https://openzfs.readthedocs.io/en/latest/Performance%20and%20Tuning/Module%20Parameters.html)
- [iperf3 documentation](https://iperf.fr/iperf-doc.php)
- [UGREEN hardware support matrix](https://github.com/BearHero520/UGREEN-NAS-Hardware/blob/main/docs/HARDWARE_SUPPORT.md)
- [Proxmox forum: DXP6800 Pro Alder Lake-P IOMMU/DMAR and SATA VFIO report](https://forum.proxmox.com/threads/iommu-dmar-regression-pte-write-access-on-alder-lake-p-ugreen-dxp6800-pro-%E2%80%93-6-17-13-2-pve-vs-6-17-9-1-pve.182168/)
