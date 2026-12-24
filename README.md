## Overview PureDarwin 2026.12.1 on Proxmox VE

This repository documents an experiment running **PureDarwin 2026.12.1** as a virtual machine on **Proxmox VE**. The guest is deployed from an existing disk image and attached to a tagged VLAN through a Proxmox Linux bridge.

The documentation and screenshots reflect the observed setup. Details not visible in the supplied screenshots are intentionally marked as unknown or left for later validation.

## Virtual machine configuration

The Proxmox hardware view shows the following configuration:

-   **Memory:** 8.00 GiB
-   **Processors:** 1 socket, 4 cores, CPU type `host`
-   **BIOS:** OVMF (UEFI)
-   **Machine:** `q35`
-   **Display:** Standard VGA (`std`)
-   **SCSI controller:** Default LSI 53C895A
-   **System disk:** `sata0`, RAW, approximately 6210 MB
-   **Network device:** VirtIO connected to `vmbr0`, VLAN tag `2374`
-   **EFI disk:** Present
  
## What Is PureDarwin Built From?

<p align="center"><img src="assets/06-puredarwin-logo.webp" width="200"></p>

PureDarwin is **not a modified macOS installation**. It is an independent, community-built operating system assembled from Apple's published open-source Darwin components, other open-source projects, and code written specifically by the PureDarwin contributors.

The PureDarwin 2026.12.1 release shown in this lab is based on **Darwin 25.5.0 / XNU 12377**, the kernel generation used by macOS 26.5. The project combines these components into a bootable system for supported PC and virtual-machine targets.

PureDarwin uses **Darwin technologies and APIs**, but it is not Apple's macOS distribution and does not include Apple's complete proprietary macOS framework stack. Some familiar macOS frameworks are reimplemented or adapted from open-source projects; compatibility with macOS applications is therefore partial and depends on the frameworks an application requires.

<p align="center"><img src="assets/05-main-building-blocks.png"></p>

## Core Component PureDarwin

| Layer | Upstream / project | Role in PureDarwin |
|---|---|---|
| Kernel | Apple **XNU** | Hybrid kernel combining Mach, BSD, and IOKit. Provides core process, memory, system-call, and driver infrastructure. |
| Darwin userland | Apple open-source distributions | Core libraries and services such as Libc, libdispatch, libpthread, Security, SystemConfiguration, IOKit user libraries, `launchd`, and networking utilities. |
| Boot | PureDarwin **xnu-loader** | Project-written bootloader; Apple's macOS bootloader is not open source. |
| System frameworks | **Cocotron**, extended by PureDarwin | Foundation-adjacent Cocoa application frameworks including AppKit, CoreGraphics, CoreText, and CoreData. |
| Runtime and libraries | **NeoDarwin** and Apple sources | Components including `dyld` and corecrypto have lineage from NeoDarwin; PureDarwin also uses Apple's open-source system libraries. |
| Hardware / driver compatibility | **FreeBSD**, **Haiku**, and Linux driver ports | `fbsdkpi` provides compatibility infrastructure for selected FreeBSD/Linux drivers on XNU. The work builds on FreeBSD LinuxKPI and Haiku's FreeBSD network compatibility code. |
| ACPI | **uACPI** | Used as the basis for PureDarwin's ACPI platform support. |
| Desktop | PureDarwin **Argon**, **Wayland**, **neuswc** | Argon is the desktop environment/session; the display stack uses Wayland and the neuswc compositor. |
| Graphics | **Mesa** and ported GPU drivers | Graphics support combines Mesa with selected AMD, Intel, and NVIDIA driver work. Exact acceleration depends on the target hardware and driver. |
| Filesystem | PureDarwin ext4 driver and other filesystem components | PureDarwin includes its own ext4 driver; other filesystem support comes from Apple and ported components. |
| Build system | **Nix** | Reproducible build and image assembly. The project builds its own SDK from open-source headers, so a proprietary Apple SDK is not required. |

## Screenshots

The following screenshots are included in this repository.

### 1. PureDarwin desktop and About window

![PureDarwin desktop and About window](assets/01-puredarwin-desktop-and-about.webp)

### 2. Proxmox VM hardware configuration

![Proxmox VM hardware configuration](assets/02-proxmox-vm-hardware.webp)

### 3. System information and network interface

![PureDarwin system information and network interface](assets/03-system-information-and-network.webp)

### 4. Desktop and system monitor

![PureDarwin desktop and system monitor](assets/04-desktop-and-system-monitor.webp)

These results are limited to the captured test session. They do not establish long-term stability, full hardware compatibility, or network performance.


## Reproducing the VM

The exact disk-import command and source image format have not yet been recorded. The following is the high-level deployment sequence; adapt it to the actual image format and Proxmox storage ID.

1.  Place the existing PureDarwin disk image on the Proxmox host.
2.  Create a VM with OVMF (UEFI) firmware and `q35` machine type.
3.  Configure 1 socket with 4 cores and allocate 8 GiB RAM.
4.  Import or attach the existing disk image.
5.  Attach the system disk using the controller/bus that has been
    validated for this image (the captured VM uses SATA).
6.  Add a VirtIO network interface connected to `vmbr0`.
7.  Set VLAN tag `2374` on the VM network device.
8.  Start the VM and verify the boot process.
9.  Inside PureDarwin, inspect interfaces with `ifconfig` and test
    connectivity with `curl`.

### Example network configuration

The screenshot shows a VirtIO interface on `vmbr0` with VLAN tag `2374`. In Proxmox, configure the bridge and VLAN tag through the VM's Network Device settings. The physical uplink and switch port must carry the relevant VLAN as a tagged VLAN.

Do not copy this topology blindly: confirm that `vmbr0` is VLAN-aware and that the upstream switch configuration permits VLAN 2374.

## Notes and security

-   The screenshots may contain internal infrastructure details such as private IP addresses, VLAN IDs, MAC addresses, hostnames, or management URLs. Review or redact them before publishing this repository publicly.
-   Do not publish credentials, API tokens, private keys, or unredacted management endpoints.
-   This is an independent homelab experiment and is not an official PureDarwin or Proxmox VE project.
-   PureDarwin and Proxmox names and trademarks belong to their respective owners.

## References

-   [PureDarwin](https://www.puredarwin.org/)
-   [Proxmox Virtual Environment](https://www.proxmox.com/en/products/proxmox-virtual-environment/overview)
-   [QEMU](https://www.qemu.org/)
