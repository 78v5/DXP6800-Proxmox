# Jellyfin on the DXP6800 Pro

This guide records the existing Jellyfin deployment and the hardware-acceleration approach for the UGREEN DXP6800 Pro. Jellyfin runs in its own Proxmox LXC, separate from the Proxmox host and its hardware-monitoring stack.

## Processor and media engine

UGREEN lists the DXP6800 Pro with an **Intel Core i5-1235U**. Intel specifies a 12th-generation Alder Lake mobile processor with 10 cores (2 Performance-cores + 8 Efficient-cores), 12 threads, and Intel Iris Xe Graphics eligibility. The processor includes Intel Quick Sync Video and two multi-format codec engines.

The iGPU is the key Jellyfin resource. Use it for supported video decode, encode and processing rather than expecting the CPU cores to software-transcode every 4K stream. Hardware acceleration is only applied to stages that the GPU, driver and current media pipeline can support.

| Format | Relevant Intel media capability |
|---|---|
| H.264 / AVC | Hardware decode and encode |
| HEVC / H.265 8-bit | Hardware decode and encode |
| HEVC / H.265 Main 10 | Hardware decode and encode |
| AV1 8/10-bit | Hardware decode; no hardware AV1 encode on the i5-1235U generation |

This is a codec-capability guide, not a simultaneous-stream benchmark. Actual playback depends on resolution, bit depth, frame rate, tone mapping, subtitles, audio conversion and client support.

## Installation

The existing server was deployed as an Ubuntu 24.04 LXC using the Proxmox Community Scripts Jellyfin helper.

Run this on the Proxmox host:

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/ct/jellyfin.sh)"
~~~

The current helper defaults include Ubuntu 24.04, an unprivileged container, GPU support enabled, 2 vCPU, 2 GiB RAM and a 16 GiB root disk. These are **installer defaults**, not a record of the final resource allocation on this host; review and adjust the CT resources to suit the server and expected workload.

After creation, Jellyfin listens on TCP port **8096**. Keep the service on the trusted LAN or behind the established private access path. Do not expose the container's management surface directly to the internet without a deliberate reverse-proxy and authentication design.

## Intel GPU device passthrough to the LXC

Jellyfin accesses the Intel iGPU through the Linux DRI render device. A common device path is **/dev/dri/renderD128**; check the actual device name on the host rather than assuming it.

On the Proxmox host, inspect the device and its group:

~~~bash
ls -l /dev/dri
stat -c '%n group-id=%g mode=%a' /dev/dri/renderD128
getent group render
~~~

In Proxmox VE 8/9, open the Jellyfin CT's **Resources** tab and add a **Device Passthrough** for the render device. Use the advanced GID option and the matching render-group ID for the container. The GID must match the group mapping on this host/container; do not copy a numeric GID from an unrelated example.

After restarting the CT, check inside it:

~~~bash
ls -l /dev/dri
getent group render
id jellyfin
~~~

Make sure the Jellyfin service account belongs to the group that owns the render device (usually `render`; verify the actual device group first). For the usual render group:

~~~bash
usermod -aG render jellyfin
systemctl restart jellyfin
~~~

The Community Scripts helper has GPU support enabled by default. Check the existing CT configuration before adding another device or duplicate passthrough entry. Do not run Jellyfin as root to work around device permissions.

## Intel driver and Jellyfin FFmpeg

The existing deployment diagnostics recorded the Intel **iHD** VA-API driver. This is Intel's modern media driver and supports Alder Lake. The observed Jellyfin FFmpeg package was **8.1.2-Jellyfin**, built with VA-API and Intel VPL support.

Keep Jellyfin's packaged `jellyfin-ffmpeg` binary selected in the server configuration. Replacing it with an arbitrary system FFmpeg build can result in missing or partial hardware acceleration.

Check the render device and VA-API driver from inside the LXC:

~~~bash
/usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128
~~~

The output should identify the Intel iHD driver and list codec profiles/entry points. If the device is missing, permissions are denied, or `vainfo` cannot open the driver, fix the LXC device passthrough, group ownership, or host driver first.

Jellyfin's Debian/Ubuntu packages include the Intel user-mode media driver needed for normal QSV/VA-API acceleration. OpenCL is a separate requirement for OpenCL-based tone mapping; do not install extra Intel runtime packages without a specific processing path that needs them.

## Hardware-acceleration settings

Jellyfin supports both Intel QSV (Quick Sync Video) and VA-API on Linux:

- **QSV** is the preferred starting point in Jellyfin's current Intel guidance for mainstream Intel GPUs, with additional pipeline control.
- **VA-API** is broadly compatible and is the iHD path recorded in the existing diagnostics.

For this Alder Lake system, benchmark QSV against the already observed VA-API path rather than assuming a change is automatically faster. Keep the method that produces reliable hardware decode and encode in a real playback test.

In **Dashboard → Playback → Transcoding**, use the screenshot-derived [QSV profile below](#qsv-profile-recorded-from-the-jellyfin-dashboard). The important distinction is to enable AV1 **decoding**, not AV1 hardware encoding, and to validate the selected decode/encode path with a forced playback session. Keep tone mapping off until its own test has been completed.

H.264 10-bit is not supported by mainstream Intel/NVIDIA/AMD hardware decoders and falls back to software. Do not force a transcode for media the playback client can Direct Play.

### QSV profile recorded from the Jellyfin dashboard

The supplied dashboard screenshots show this configuration on the DXP6800 Pro. Treat this as the **configured profile**, not proof that every enabled codec is accelerated in a live session.

| Setting | Recorded selection | Notes |
|---|---|---|
| Hardware acceleration | **Intel Quick Sync (QSV)** | QSV is Jellyfin's preferred Linux method for mainstream Intel GPUs. |
| QSV Device | Blank | Correct for this single-iGPU host; leave auto-selection enabled unless another GPU is added or QSV selects the wrong device. |
| H.264 decode | Enabled | Supported on this iGPU. |
| HEVC decode | Enabled | Includes 8-bit and Main 10. |
| MPEG-2 decode | Enabled | Hardware decode option selected. |
| VC-1 decode | Enabled | Hardware decode option selected. |
| VP9 decode | Enabled | Includes VP9 10-bit. |
| AV1 decode | Enabled | Alder Lake supports AV1 8/10-bit hardware decode. |
| HEVC 10-bit decode | Enabled | Useful for the library's UHD Main 10 media. |
| HEVC RExt 8/10-bit and 12-bit decode | Enabled | Keep enabled as shown, but treat unusual RExt profiles as capability-dependent; confirm the exact profile with `vainfo` and a real sample. |
| VP8 decode | Disabled | Deliberately left off; it is not listed as a hardware decode capability for this Intel generation. |
| Prefer OS-native DXVA / VA-API decoders | Enabled | Jellyfin documents this as the switch to prefer native VA-API decoding; it is also required for its Dolby Vision path. |
| Hardware encoding | Enabled | Allows QSV hardware encoders when the selected output format is supported. |
| Intel Low-Power H.264 encoder | Enabled | Validate HuC firmware and the actual encoder invocation before relying on LP mode. |
| Intel Low-Power HEVC encoder | Enabled | Same HuC/LP validation applies. |
| Allow HEVC output encoding | Disabled | H.264 remains the default output. HEVC output can be enabled later and tested separately. |
| Allow AV1 output encoding | Disabled | Correct for the i5-1235U: its iGPU can decode AV1 but cannot hardware-encode AV1. |
| VPP tone mapping | Disabled | Keep off for the initial QSV validation. |
| General tone mapping | Disabled | OpenCL/GPGPU tone mapping is not part of this initial profile. |
| VPP brightness / contrast | 16 / 1 | Dashboard values shown; they have no effect while VPP tone mapping is disabled. |

The screenshot profile deliberately enables several decoder choices at once. A tick in Jellyfin only permits that path to be used; it does not guarantee that the iGPU, driver and FFmpeg build support every variant of every profile. In particular, check HEVC RExt variants against the runtime's reported profiles and actual playback logs.

> 💡 **Technician's tip:** The QSV Device field is not a magic performance knob. On a single-GPU system, blank is normally the least surprising choice. We want the right render node selected automatically—not a made-up device path typed in for decoration.

### Proxmox host validation

The Proxmox host owns the Intel kernel driver and the physical GPU. Run these checks **on the Proxmox host**, not inside the Jellyfin LXC.

#### 1. Confirm the Intel GPU and kernel driver

~~~bash
lspci -nnk | grep -A3 -Ei 'VGA|Display'
ls -l /dev/dri
readlink -f /sys/class/drm/renderD128/device/driver
stat -c '%n owner=%U group=%G gid=%g mode=%a' /dev/dri/renderD128
getent group render
~~~

Expected on this host: the Intel Alder Lake integrated graphics controller, the `i915` kernel driver, and a DRI render node such as `/dev/dri/renderD128`. Use the actual render-node name and group from the output; do not assume the numeric GID is the same inside every LXC.

A missing `/dev/dri` node is a host-driver problem. Do not try to solve it by installing a second graphics driver inside the container.

#### 2. Install the Intel GPU monitor on the host

~~~bash
apt update
apt install intel-gpu-tools
intel_gpu_top
~~~

Leave `intel_gpu_top` running in a Proxmox root shell while a test transcode is active. At idle, media-engine activity should be low. During a forced video transcode, look for activity on the **Video** engine (and, depending on the driver/tool version, VideoEnhance or separate Video instances).

This is the most useful live host-side cross-check. The `intel-gpu-tools` package is a diagnostic tool; installing it does not configure Jellyfin or change the LXC passthrough.

#### 3. Check kernel messages and GuC/HuC firmware

~~~bash
dmesg -T | grep -Ei 'i915|guc|huc|firmware'
~~~

The Intel Low-Power (LP) H.264/HEVC encoder path uses HuC firmware. If the kernel exposes debugfs status files, inspect them too:

~~~bash
mountpoint -q /sys/kernel/debug || mount -t debugfs debugfs /sys/kernel/debug
find /sys/kernel/debug/dri -type f \( -name guc_info -o -name huc_info \) -exec sh -c 'echo "--- $1"; cat "$1"' _ {} \;
~~~

Look for GuC/HuC firmware loaded/authenticated successfully, not a missing-firmware or authentication failure. If the status files are absent, use the kernel log and firmware package state; debugfs layout varies between kernel versions.

**Important for this 12th-generation Alder Lake iGPU:** Jellyfin's current Intel instructions say GuC/HuC loading is enabled by default on ADL-P. Do not blindly add `options i915 enable_guc=2` or change kernel parameters just because an older guide mentions it. First inspect the running kernel's status. On this generation, overriding the default may disable features that are already enabled.

If HuC is genuinely missing, check whether the Proxmox host has the Debian `firmware-intel-graphics` package and the relevant firmware files before changing driver parameters. Apply host firmware/kernel changes only as a planned maintenance operation, then repeat the checks after reboot.

### Check the Jellyfin LXC

GPU passthrough is configured on the Proxmox host, while Jellyfin's user-space media libraries run inside the container. Check both ends.

On the Proxmox host, inspect the existing CT configuration (replace the placeholder with the Jellyfin container ID):

~~~bash
pct config <CTID> | grep -E 'dev[0-9]+|lxc\.mount\.entry|lxc\.cgroup2\.devices\.allow'
~~~

In the Proxmox UI, open the Jellyfin CT → **Resources** and confirm the actual `/dev/dri/renderD*` device is passed through. The Community Scripts helper may already have configured GPU support; do not add a duplicate device mapping.

Enter the container:

~~~bash
pct enter <CTID>
~~~

Then run inside the LXC:

~~~bash
ls -l /dev/dri
stat -c '%n owner=%U group=%G gid=%g mode=%a' /dev/dri/renderD128
getent group render
id jellyfin
runuser -u jellyfin -- /usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128
~~~

The Jellyfin service account must be able to open the render node. If the device is owned by the `render` group, add the Jellyfin account to the matching in-container group (after confirming the numeric mapping and passthrough GID):

~~~bash
usermod -aG render jellyfin
systemctl restart jellyfin
~~~

If `render` does not match the device's owning group in this container, do not blindly use that command—resolve the group/GID mapping first. Do not run Jellyfin as root to bypass permissions.

Inspect what the bundled FFmpeg build exposes:

~~~bash
/usr/lib/jellyfin-ffmpeg/ffmpeg -hide_banner -hwaccels
/usr/lib/jellyfin-ffmpeg/ffmpeg -hide_banner -decoders | grep -E 'av1|h264|hevc|vp9'
/usr/lib/jellyfin-ffmpeg/ffmpeg -hide_banner -encoders | grep -E 'h264_qsv|hevc_qsv'
~~~

These commands confirm which acceleration APIs and codec implementations were compiled into the binary. They do **not** prove that the GPU can open the device or that a live Jellyfin session will use them.

For the VA-API profile list, inspect the `vainfo` output. AV1, HEVC Main 10 and VP9 profile entries should be present if the driver exposes them. The exact RExt profiles should be checked there rather than inferred from the dashboard checkboxes.

### Prove a real QSV transcode

Run this as a controlled playback test, not just a configuration-page check.

1. Open `intel_gpu_top` on the Proxmox host and leave it visible.
2. In Jellyfin, choose a known AV1 file. Start playback on a client that supports H.264 but request a lower resolution or bitrate so that Jellyfin must transcode the video.
3. Confirm the active Jellyfin session reports video transcoding. Open the FFmpeg log linked from that session.
4. Check the FFmpeg command for a hardware decode path (QSV or VA-API, depending on the selected decoder path) and a QSV H.264 encoder such as `h264_qsv`. A software encoder such as `libx264` means the output encode is not using QSV.
5. At the same time, check the Proxmox host's `intel_gpu_top`: Video engine activity should rise during the transcode and fall when playback stops.

For an AV1 source, this test checks the useful path on this processor: **hardware AV1 decode → hardware H.264 encode**. It does not test AV1 encoding.

Also test one HEVC Main 10 source transcoded to H.264. This exercises the 10-bit HEVC input path and a broadly compatible output path. Test HEVC output only after deliberately enabling **Allow encoding in HEVC format**; it is currently off in the supplied screenshots.

| Test | What it proves | Expected result |
|---|---|---|
| H.264 source → lower-bitrate H.264 | Basic hardware decode/encode | QSV/VA-API decode path, `h264_qsv` encoder, Video engine activity |
| HEVC Main 10 source → H.264 | 10-bit HEVC decode and H.264 encode | Hardware decode path, `h264_qsv` encoder, Video engine activity |
| AV1 source → H.264 | AV1 hardware decode and H.264 encode | AV1 hardware decode path, `h264_qsv` encoder, Video engine activity |
| HEVC output (optional) | HEVC hardware encoder | Enable HEVC output first; look for `hevc_qsv` and Video engine activity |
| HDR10/Dolby Vision → SDR | Tone-mapping path | Separate later test; tone mapping is disabled in the screenshot profile |

Do not use a Direct Play session as evidence of transcoding. It is good for playback efficiency, but it does not exercise the media engine.

#### Low-Power encoder validation

The screenshots have Intel Low-Power H.264 and HEVC encoding enabled. On Alder Lake, the platform supports LP encoding, but verify the HuC status before relying on it. During a forced H.264/HEVC transcode, inspect the FFmpeg log for the QSV encoder and its low-power option (where emitted by the Jellyfin FFmpeg version), and correlate it with the host's Video engine activity.

If the QSV session fails only with LP encoding enabled, temporarily disable the relevant Low-Power checkbox and repeat the same test. This is a diagnostic comparison, not a reason to leave HuC misconfigured. Record which mode actually works with the installed kernel, firmware and FFmpeg build.

#### What a successful validation looks like

- The Proxmox host uses the Intel `i915` driver and exposes a render node.
- The Jellyfin LXC sees that same render node, and the Jellyfin service account can open it.
- `vainfo` lists the expected decode profiles; FFmpeg exposes QSV encoders.
- A forced test session's FFmpeg log shows hardware decode and QSV encode rather than `libx264`/`libx265`.
- `intel_gpu_top` shows media-engine activity during that exact session.

A render node, a successful `vainfo`, or an FFmpeg build listing `h264_qsv` alone is not enough. Keep a test record containing source codec/bit depth, target output, Jellyfin FFmpeg log, CPU load and the observed Intel GPU engines. Redact paths, usernames, IP addresses and media filenames before publishing logs.

> 💡 **Technician's tip:** If the CPU is doing all the heavy lifting while `intel_gpu_top` stays asleep, the GPU is probably just there for moral support. Check the FFmpeg log before declaring victory.

### AV1 transcoding on the Core i5-1235U

The Alder Lake iGPU in this system can **decode AV1 in hardware**, including 8-bit and 10-bit streams. It does **not** provide the hardware AV1 encoder needed to create AV1 output streams in real time.

Jellyfin's Intel guide lists AV1 decoding from 11th Gen Core / Tiger Lake onward, while AV1 hardware encoding starts with newer graphics generations such as DG2 / Arc and Meteor Lake. The DXP6800 Pro's i5-1235U is Alder Lake, so treat it as an AV1 **decoder**, not an AV1 **encoder**.

| Playback / transcode scenario | Expected path | Recommendation |
|---|---|---|
| AV1 source → AV1-capable client | Direct Play, when container/audio/subtitles are also supported | Best option: no video transcode is needed. |
| AV1 source → client needs H.264 or HEVC | Hardware AV1 decode + hardware H.264/HEVC encode, when QSV/VA-API and the selected profile are working | A useful accelerated transcode path for this iGPU. Verify the actual session. |
| H.264/HEVC source → AV1 output | AV1 encoding would fall back to software or be unavailable in the selected pipeline | Avoid as a real-time server transcode target on this CPU. |

Recommended configuration:

1. Select **QSV** as the first test, or keep VA-API if it is the more reliable method on the installed driver.
2. Enable **AV1 hardware decoding** if Jellyfin exposes it for the selected acceleration method.
3. Enable hardware encoding for **H.264** and **HEVC** output. Those are the useful targets when an AV1 source must be converted for an older client.
4. Do not enable or expect **AV1 hardware encoding** on this processor. The presence of an AV1 encoder name in an FFmpeg build does not mean the iGPU contains a supported AV1 encode engine.
5. Prefer Direct Play for AV1-capable clients. Check client codec, container, audio and subtitle compatibility before forcing a transcode.

Check whether the Intel driver exposes AV1 decode profiles:

~~~bash
/usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128 | grep -i av1
~~~

Then force a test playback transcode from an AV1 file to a client-compatible H.264/HEVC format. Inspect the FFmpeg command/session and watch GPU activity with `intel_gpu_top`. Confirm that AV1 decoding and the target encoder use QSV/VA-API; do not infer acceleration solely from the iGPU being visible.

> 💡 **Technician's tip:** The win here is *AV1 in, H.264/HEVC out* using the iGPU. Trying to create AV1 output is asking an Alder Lake media engine to do a job it was not built for.

Reference: [Jellyfin Intel GPU guide — AV1 decode and encode generation support](https://jellyfin.org/docs/general/administration/hardware-acceleration/intel/).

### HDR and Dolby Vision

The Intel iGPU supports HEVC 10-bit processing and Jellyfin supports Intel hardware tone mapping. Intel QSV VPP is a lower-power hardware processing path; OpenCL provides other tone-mapping options but requires a working OpenCL runtime. Support depends on the source format and Dolby Vision profile.

The library includes 4K HEVC Main 10 and Dolby Vision Profile 8.1/HDR10-compatible files. Prefer Direct Play on clients that support the video format and HDR mode. Test HDR/Dolby Vision-to-SDR conversion with the actual client before treating a profile as fully hardware accelerated.

### Avoid unnecessary video transcoding

Direct Play has the lowest server workload. Direct Stream can convert an audio stream or remux the container while leaving the video untouched. Full video transcoding is the most expensive path.

When a client cannot handle the original audio, subtitles, or container, check whether only audio conversion or remuxing is needed. Subtitle burn-in can force video processing and increase CPU/GPU load; text subtitles such as SRT are generally lighter than bitmap or complex styled subtitles when supported by the client.

## Verify real GPU use

A visible `/dev/dri/renderD128`, an installed iHD driver and an FFmpeg build with VA-API support do **not** prove that a particular playback session uses the GPU.

1. Start playback and deliberately lower the client's playback bitrate/resolution to force a video transcode.
2. Check the Jellyfin Dashboard's active session and the FFmpeg log/command. Look for QSV/VA-API decode and encode stages, not only a software encoder such as `libx264`.
3. On the Proxmox host, install `intel-gpu-tools` if needed and run:

   ~~~bash
   intel_gpu_top
   ~~~

   Video/VideoEnhance engine activity during the test is evidence that the iGPU is processing the workload.

The captured FFmpeg record included one software `libx264` encode with a `tonemapx` filter for a 4K HEVC Main 10 / Dolby Vision Profile 8.1 source. That specific command was a software encode/tone-map path; it is not evidence that every Jellyfin playback transcode used software or that the GPU was unavailable. Check the actual command for each workload type.

## CPU, memory and transcode-cache sizing

The Community Scripts installer's defaults are modest (2 vCPU / 2 GiB RAM). In the captured Jellyfin service sample, memory use was **2.1 GiB with a 2.6 GiB peak**. For this plugin-heavy workload, **4 GiB RAM is a sensible starting allocation**, then adjust based on measured peaks and available host memory. Consider 4 vCPU if background analysis and streaming are expected to overlap; this is a starting point, not a benchmarked optimum. Leave headroom for Proxmox, ZFS and the other LXCs.

The observed transcode cache path was `/var/cache/jellyfin/transcodes`. Keep the cache on fast local SSD-backed storage where possible. A RAM disk is optional and should only be used after sizing it for the number and bitrate of simultaneous transcodes; otherwise it can compete with memory available to the host and other containers.

## Recorded deployment state and validation limits

| Item | Recorded state |
|---|---|
| LXC source | Proxmox Community Scripts Jellyfin helper |
| Container OS | Ubuntu 24.04 |
| Service | `jellyfin.service`, enabled and running in the captured status |
| Media mount | Library paths visible under `/mnt/media` |
| FFmpeg | `/usr/lib/jellyfin-ffmpeg/ffmpeg`, observed build 8.1.2-Jellyfin |
| Intel driver | iHD VA-API driver recorded in prior diagnostics |
| HWA verification | Driver and FFmpeg build support recorded; complete per-codec playback/transcode test matrix not recorded |

This is a deployment record and tuning guide, not a benchmark certification for every codec, tone-mapping profile, subtitle format, or playback client.
