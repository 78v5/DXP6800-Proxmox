# Performance and reliability baseline

*Real measurements from the DXP6800 Pro—not benchmark numbers invented for a nice-looking README.*

This page records the current monitoring snapshot and the optimizations applied to the host. It also provides a repeatable test plan for CPU, memory, ZFS ARC, NVMe, network and Intel GPU performance. For interpretation and safe tuning priorities, see the [host optimization guide](optimization-guide.md); for CPU-sharing UGREEN models and the limits of cross-model transfer, see [hardware compatibility](hardware-compatibility.md).

## Captured Proxmox node summary

The original dashboard image is omitted from this public copy because the image asset in the private draft does not decode as a valid WebP, so its contents could not be visually checked for private host identifiers. The transcribed snapshot values below are retained; the private draft remains unchanged.

This is a point-in-time dashboard snapshot, not a synthetic stress test. It shows a lightly loaded host at the moment of capture.

### Primary metrics

| Metric | Captured value |
|---|---:|
| CPU utilization | 10.08% of 12 logical CPUs |
| Memory use | 30.04 GiB / 62.53 GiB (48.03%) |
| Root filesystem usage | 509.12 GiB / 930.51 GiB (54.71%) |
| KSM shared memory | 0 B |
| Swap | N/A |
| Volumes and drives | OK |

### CPU, GPU and I/O

| Metric | Captured value |
|---|---:|
| CPU | Intel Core i5-1235U, 10 sensors |
| CPU load average | 2.71, 2.69, 2.34 |
| CPU I/O delay | 8.33% |
| CPU sensor range | 45°C minimum / 47°C average / 48°C maximum |
| GPU | Intel Alder Lake-P (Gen12) |
| GPU render engine | 0% at capture |
| GPU video engine | 0% at capture |

The GPU readings were idle at the time of this screenshot. They are not a Jellyfin transcoding result; use the [Jellyfin QSV validation procedure](jellyfin.md#prove-a-real-qsv-transcode) while a forced transcode is running.

### Drive and controller temperatures

| Device / sensor | Temperature |
|---|---:|
| Samsung SSD 850 (SATA) | 29°C |
| HUH721212ALE601 (SATA) | 37°C |
| ST12000NM0127 (SATA) | 39°C |
| ST12000NE0008-2J (SATA) | 38°C |
| WDC WD121KRYZ-01 (SATA) | 37°C |
| Samsung 970 EVO Plus 1TB (NVMe) | 41.9°C |
| XPG GAMMIX S5 (NVMe) | 42.9°C |
| WDC PC SN730 (NVMe) | 41.9°C |
| ACPI thermal zone | 27.8°C |
| Ethernet controller enp87s0 PHY / MAC | 51°C / 51°C |
| Ethernet controller enp88s0 PHY / MAC | 44°C / 44°C |
| ITE IT8613E Super I/O | 50.0°C / 32.0°C |

These are sensor readings from this capture, not component limits or guaranteed operating temperatures. In particular, do not infer a physical fan mapping from the tachometer channels alone; see [fan monitoring](fan-monitoring.md).

## Cooling improvement: PTM7950

The original CPU thermal compound was replaced with **PTM7950 phase-change thermal-interface material**. The owner reports this as the cooling improvement applied to the DXP6800 Pro.

The screenshot above was captured after that change and records a CPU sensor average of **47°C**, with a range of **45–48°C**, while CPU utilization was **10.08%**. This gives us a useful post-change reference.

There is no matched pre-change capture in the repository with the same ambient temperature, fan policy, workload and sensor sampling interval. We therefore do **not** claim a precise temperature reduction or a quantified performance gain. To measure the delta properly, repeat the same workload and logging procedure before and after any future cooling change.

> 💡 **Technician's tip:** PTM7950 is a phase-change thermal interface, not ordinary thermal paste. The important part for the lab notes is that the stock CPU thermal interface was replaced and the post-change readings are now recorded.

## Optimizations already applied

| Area | Applied change | Evidence / qualification |
|---|---|---|
| CPU cooling | Replaced the original CPU thermal compound with PTM7950 | Owner-reported cooling improvement; post-change snapshot recorded, matched before/after delta not measured |
| CPU power/performance policy | Persistent CPU governor configuration | Implemented; exact selected governor and its measured impact have not yet been exported |
| Hardware monitoring | Exposed CPU, NVMe, SATA, NIC and ITE IT8613E sensor readings | Recorded in [thermal monitoring](thermal-monitoring.md) |
| Fan telemetry | Exposed fan RPM readings through the IT87 DKMS driver | Read-only monitoring; physical fan-channel mapping remains unverified |
| Proxmox dashboard | Added friendly PVE-mods sensor labels | Local renderer customization with install and rollback scripts |
| Jellyfin | Intel iGPU passthrough and QSV/VA-API acceleration configuration | Configured profile documented; validate live decode/encode using the [Jellyfin test](jellyfin.md#prove-a-real-qsv-transcode) |
| Host reliability | APT package safety guard and scheduled maintenance workflow | Guard is intended to block transactions that remove core Proxmox packages; full PVE upgrades remain controlled |

## Repeatable benchmark procedure

The dashboard screenshot is a useful health snapshot, but it does not measure storage or network throughput. The following tests are a baseline procedure to run under controlled conditions. Their results have **not** yet been recorded in this repository.

### 1. CPU

Record the CPU model, topology and live per-core load:

~~~bash
lscpu
mpstat -P ALL 1 10
~~~

For a repeatable CPU throughput score, install `sysbench` and run the same thread count and duration each time:

~~~bash
sysbench cpu --threads=12 --time=60 run
~~~

Run this outside busy backup or storage-maintenance windows. Monitor temperatures while testing; stop if cooling or fan behavior is abnormal. Record the sysbench version, thread count, total events and events per second.

### 2. RAM and memory pressure

~~~bash
free -h
vmstat 1 10
~~~

Record total/available memory, cache, swap use and whether the system is actively reclaiming or swapping. Do not use the single 30.04 GiB screenshot reading as a fixed RAM requirement; VM/LXC allocations and cache usage change with workload.

### 3. ZFS ARC

Capture ARC size, hit/miss behavior and configured maximum:

~~~bash
arc_summary
arcstat 1 10
cat /sys/module/zfs/parameters/zfs_arc_max
~~~

Record the workload during sampling. ARC hit rate during a warm repeated read workload is not directly comparable with a cold-cache scan. No ARC tuning result is claimed by this page; use the captured values before deciding whether to change the ARC limit.

### 4. NVMe throughput

Use a **test file on the target filesystem**, not a raw device. Choose a dataset that is actually backed by the NVMe storage you intend to measure. Install `fio` if needed.

Example sequential write then read test:

~~~bash
fio --name=nvme-seq-write --filename=/path/on/test-dataset/proxmox-fio-test.bin --size=4G --rw=write --bs=1M --iodepth=16 --direct=1 --ioengine=libaio --group_reporting
fio --name=nvme-seq-read --filename=/path/on/test-dataset/proxmox-fio-test.bin --size=4G --rw=read --bs=1M --iodepth=16 --direct=1 --ioengine=libaio --group_reporting
~~~

Replace the placeholder with a directory on the intended dataset. The write command creates/overwrites that named test file; check that it does not already contain anything important. Remove only the test file after the test:

~~~bash
rm -- /path/on/test-dataset/proxmox-fio-test.bin
~~~

Do not point `fio` at `/dev/nvme*`, a ZFS member disk, or a live VM virtual disk. Record dataset, pool layout, compression, record size, fio version, block size, queue depth, throughput and latency.

### 5. Network throughput

Run an `iperf3` server on another wired machine connected to the same network path:

~~~bash
iperf3 -s
~~~

From the Proxmox host, test in the forward and reverse directions:

~~~bash
iperf3 -c <LAN-peer-IP> -P 4 -t 30
iperf3 -c <LAN-peer-IP> -P 4 -t 30 -R
~~~

Use a peer with sufficient network capacity. Record which NAS interface is used, negotiated link speed, MTU, peer hardware and throughput. A loopback test or a test through a slower 1 GbE client does not measure the NAS's 10 GbE capability.

### 6. Intel GPU utilization

Use the host-side procedure in the [Jellyfin guide](jellyfin.md#proxmox-host-validation). In brief:

~~~bash
intel_gpu_top
~~~

Keep it open while a deliberately forced Jellyfin video transcode is running. Record the source codec/bit depth, output codec, FFmpeg encoder/decoder path and Video/Render engine activity. The 0% values in the supplied dashboard screenshot are an idle-time observation.

### Benchmark record template

| Area | Record |
|---|---|
| CPU | sysbench version, threads, events/sec, average/max temperature |
| Memory | total/available, cache, swap, vmstat observations |
| ZFS ARC | ARC size, max, hit ratio, workload |
| NVMe | dataset, sequential read/write MiB/s, latency |
| Network | interface, link speed, MTU, forward/reverse Gbit/s |
| GPU | source → output codec, QSV path, Video/Render activity |

For comparisons, keep the Proxmox kernel, BIOS, workload, ambient temperature, power policy, storage state and test duration consistent. Record the exact test date and avoid presenting results from different conditions as a direct before/after comparison.

## Known limitations

- The screenshot is one post-PTM7950 monitoring snapshot, not a controlled thermal benchmark.
- No matched pre-PTM7950 thermal log is currently recorded.
- CPU governor implementation is present, but its exact selected value and impact still need exporting and benchmarking.
- No repeatable NVMe throughput or 10 GbE iperf3 result is recorded here yet.
- ZFS ARC behavior and hit ratio need to be sampled under a named workload before making an ARC tuning claim.
- The GPU was idle in the screenshot; live Jellyfin QSV validation must be done separately.
- Fan tachometer channels are visible, but their physical mapping and fan-control behavior are not validated by these monitoring results.
