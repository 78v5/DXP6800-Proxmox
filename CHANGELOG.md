# Changelog

## Unreleased — private project

- Expanded the i5-1235U hardware comparison beyond UGREEN to ZimaSpace ZimaCube Pro, TerraMaster F4-424 Max/F6-424 Max and AOOSTAR WTR MAX Intel 1235U; separated manufacturer specifications from public Proxmox field reports and host-tested results.
- Added cross-platform Proxmox guidance for Alder Lake hybrid P/E-core scheduling, HWP/EPP and HFI, VM CPU model/migration trade-offs, and Quick Sync LXC device access.
- Added a clearly qualified DXP6800 Pro SATA-controller VFIO/IOMMU kernel-version field report, warning against copying an unverified kernel parameter or controller mapping.

- Added a UGREEN hardware compatibility matrix covering the DXP6800 Pro, DXP8800 Plus and DXP480T Plus models that share the Intel Core i5-1235U, while distinguishing the DXP4800 Plus and its Pentium Gold 8505.
- Added a measurement-first optimization guide for CPU frequency/power policy, thermal behavior, ZFS ARC, NVMe, networking, Intel Quick Sync, PCIe power management and model-specific fan/WOL safeguards.
- Expanded the source index with official UGREEN model specifications, Intel processor specifications, Linux CPUFreq/intel_pstate documentation, OpenZFS tuning references and UGREEN hardware reverse-engineering notes.
- Removed the residual Secure Boot status probe from the read-only health-check script. No firmware or host Secure Boot settings were changed.

- Added a performance and reliability report with the owner-provided Proxmox node-summary screenshot, snapshot metrics, PTM7950 thermal-interface upgrade notes, and repeatable CPU/RAM/ZFS ARC/NVMe/network/GPU benchmark procedures.
- Removed the standalone boot-security guide and related status section; retained practical DKMS rebuild checks in the fan-monitoring guide.
- Added the captured Jellyfin QSV configuration profile and a Proxmox host/LXC validation checklist covering i915, render-node access, GuC/HuC, intel_gpu_top and real AV1/HEVC playback transcodes.
- Refined the project wordmark to **UGREEN 6800 ProXMOX**: the UGREEN model's `Pro` stays intact and `XMOX` is appended as the Proxmox wordplay. Reworked the SVG banner with a six-bay NAS illustration, matching green/orange accents and a small homelab mascot.
- Added the MIT License for original repository material, with README clarification that upstream and third-party components retain their own licenses.

## Unreleased — private project

- Added first-steps guidance for a fresh Proxmox installation, including the Community Scripts PVE Post Install helper, repository choices, optional subscription-nag removal, HA, update and reboot cautions.
- Added a ProxMenux guide describing its terminal toolkit, Monitor dashboard, stable installation, first-use workflow and self-update behavior.
- Added a Tailscale guide for private remote access to the Proxmox host, including access-policy and firewall considerations.
- Expanded Jellyfin notes with AV1 decode-versus-encode capabilities and practical AV1-to-H.264/HEVC transcoding guidance for the i5-1235U.
- Added upstream references for the Community Scripts PVE Post Install helper, ProxMenux introduction and Tailscale installation/access controls.

- Refreshed the README with a friendly Proxmox Lab Notes identity, a light technician-style tone, and consistent Tested / Tech tip / Caution / Work in progress labels while preserving measured results and known limitations.

- Added Jellyfin installation and DXP6800 Pro Intel iGPU optimization notes, including the Community Scripts LXC installer, Proxmox render-device passthrough, iHD/QSV/VA-API, codec capabilities, and verification.
- Added upstream references for Jellyfin, the Proxmox Community Scripts Jellyfin installer, UGREEN DXP6800 Pro specifications, Intel Core i5-1235U specifications, and Intel's iHD media driver.
- Documented the host-level APT safety guard, separate automatic-reboot mechanism, and persistent CPU-governor configuration, distinguishing them from LXC guest update/reboot options.
- Added a dedicated host automation page and upstream references for Debian unattended-upgrades, APT hooks, and Linux CPUFreq.
- Recorded that host-local script/unit paths, the reboot trigger, CPU governor value, and CronMaster job arguments still need to be exported before the implementation can be reproduced from Git.
- Added installation and update documentation for ProxMenux, ANAS, CronMaster, and the Community Scripts LXC/application update helpers.
- Recorded CronMaster as the central scheduler for host maintenance and the configured unattended-upgrades workflow.
- Documented ProxMenux's menu-triggered self-update, CronMaster's `update_cronmaster` helper, and ANAS's release-installer upgrade path.
- Clarified that the custom ANAS/PVE-mods updater has only verified the no-update path; its release download/install path and major-version policy remain unverified.
- Separated LXC guest OS updates, supported Community Scripts application updates, and Proxmox VE host upgrades.
- Recorded owner-confirmed physical testing of the DXP6800 Pro LED integration; the owner reports that it works as expected. The upstream profile remains marked experimental, and its safeguards are retained.
- Added documentation for the experimental DXP6800 Pro LED profile provided by `ugreenctl`.
- Recorded the available build/test evidence separately from physical LED hardware validation.
- Documented read-only discovery, explicit write acknowledgement, I²C identity checks, and why the ARM GPIO holder service is not used for this x86 model.
- Documented DXP6800 Pro / Proxmox VE thermal-monitoring setup.
- Recorded observed IT8613E detection and fan tachometer readings.
- Added optional read-only health-check script.
- Added opt-in scripts for `drivetemp`, upstream IT87 DKMS installation, and PVE-mods sensor-label customization with rollback.
- Marked unverified fan-channel mapping, sensor alarms, LED test coverage details, and custom updater apply behavior explicitly.
