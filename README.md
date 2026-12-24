# PureDarwin 2026.12.1 on Proxmox VE

```{=html}
<p align="center">
```
`<strong>`{=html}PureDarwin running as a KVM/QEMU virtual machine on
Proxmox VE`</strong>`{=html}`<br>`{=html} Homelab experiment ·
Virtualization · VLAN networking
```{=html}
</p>
```
> **Project status:** Experimental --- the guest boots to a graphical
> desktop and basic network connectivity has been observed.

## Overview

This repository documents an experiment running **PureDarwin 2026.12.1**
as a virtual machine on **Proxmox VE**. The guest is deployed from an
existing disk image and attached to a tagged VLAN through a Proxmox
Linux bridge.

The documentation and screenshots reflect the observed setup. Details
not visible in the supplied screenshots are intentionally marked as
unknown or left for later validation.

## Environment

  -----------------------------------------------------------------------
  Item                                Observed configuration
  ----------------------------------- -----------------------------------
  Guest OS                            PureDarwin 2026.12.1 (25F74)

  Kernel                              Darwin 25.5.0 (`xnu-12377`)

  Hypervisor                          Proxmox VE

  Virtualization                      KVM/QEMU

  Deployment method                   Existing virtual disk image

  vCPU                                4 cores, 1 socket

  CPU model                           `host` --- Intel Core i5-9400
                                      reported by guest

  Memory                              8 GiB

  VM machine type                     `q35`

  Firmware                            OVMF (UEFI)

  Display                             Standard VGA

  Disk                                SATA (`sata0`), RAW image,
                                      approximately 6.0 GiB

  Proxmox bridge                      `vmbr0`

  VLAN tag                            `2374`

  Virtual NIC                         VirtIO

  Guest interface                     `en0`

  Guest IPv4                          `172.23.74.127/24` (as shown during
                                      this test)

  Proxmox storage                     The hardware screenshot displays
                                      `local`; the operator initially
                                      described the target storage as
                                      `local-ssd`. Confirm the actual
                                      storage ID before reproducing.
  -----------------------------------------------------------------------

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

### Network topology

``` text
                    Proxmox VE host
                          |
                       vmbr0
                    VLAN-aware bridge
                          |
                  VLAN tag: 2374
                          |
                    VirtIO vNIC
                          |
                 PureDarwin 2026.12.1
                          |
                    Interface: en0
                    IPv4: 172.23.74.127/24
```

The guest's `ifconfig` output shows `en0` as active and configured with
an IPv4 address. A `curl https://google.com` test returned an HTTP
`301 Moved` response containing a redirect to Google. This demonstrates
that the request reached an HTTP endpoint and received a redirect; it is
not a complete application or throughput test.

## Screenshots

The following screenshots are included in this repository.

### 1. PureDarwin desktop and About window

![PureDarwin desktop and About
window](assets/01-puredarwin-desktop-and-about.webp)

### 2. Proxmox VM hardware configuration

![Proxmox VM hardware configuration](assets/02-proxmox-vm-hardware.webp)

### 3. System information and network interface

![PureDarwin system information and network
interface](assets/03-system-information-and-network.webp)

### 4. Desktop and system monitor

![PureDarwin desktop and system
monitor](assets/04-desktop-and-system-monitor.webp)

## Initial validation

  -----------------------------------------------------------------------
  Test                                Result
  ----------------------------------- -----------------------------------
  VM boots to graphical desktop       Passed

  PureDarwin About window visible     Passed

  Guest reports 4 CPU cores           Passed

  Guest reports 8 GB memory           Passed

  Guest detects `en0`                 Passed

  `en0` reports an IPv4 address       Passed

  HTTPS `curl` request receives HTTP  Passed (basic connectivity
  redirect                            indication)

  `htop` available by default         Not available in the captured shell

  `brew` available by default         Not available in the captured shell

  Linux `ip` command available        Not available; `ifconfig` was used
  -----------------------------------------------------------------------

These results are limited to the captured test session. They do not
establish long-term stability, full hardware compatibility, or network
performance.

## Reproducing the VM

The exact disk-import command and source image format have not yet been
recorded. The following is the high-level deployment sequence; adapt it
to the actual image format and Proxmox storage ID.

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

The screenshot shows a VirtIO interface on `vmbr0` with VLAN tag `2374`.
In Proxmox, configure the bridge and VLAN tag through the VM's Network
Device settings. The physical uplink and switch port must carry the
relevant VLAN as a tagged VLAN.

Do not copy this topology blindly: confirm that `vmbr0` is VLAN-aware
and that the upstream switch configuration permits VLAN 2374.

## Follow-up work

-   [ ] Record Proxmox VE version and host kernel version
-   [ ] Record the exact source disk image format and origin
-   [ ] Confirm whether the VM disk resides on `local` or `local-ssd`
-   [ ] Record the final Proxmox VM configuration (`qm config <VMID>`)
-   [ ] Validate DNS resolution separately
-   [ ] Test outbound HTTPS and package/repository access
-   [ ] Test inbound connectivity if required
-   [ ] Check reboot and shutdown behavior
-   [ ] Check time synchronization
-   [ ] Evaluate VirtIO network and disk performance
-   [ ] Document any required guest-side drivers or workarounds

## Notes and security

-   The screenshots may contain internal infrastructure details such as
    private IP addresses, VLAN IDs, MAC addresses, hostnames, or
    management URLs. Review or redact them before publishing this
    repository publicly.
-   Do not publish credentials, API tokens, private keys, or unredacted
    management endpoints.
-   This is an independent homelab experiment and is not an official
    PureDarwin or Proxmox VE project.
-   PureDarwin and Proxmox names and trademarks belong to their
    respective owners.

## References

-   [PureDarwin](https://www.puredarwin.org/)
-   [Proxmox Virtual
    Environment](https://www.proxmox.com/en/products/proxmox-virtual-environment/overview)
-   [QEMU](https://www.qemu.org/)
