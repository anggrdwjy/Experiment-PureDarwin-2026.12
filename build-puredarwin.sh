
#!/bin/bash

set -euo pipefail

# ==========================================
# CONFIGURATION
# ==========================================

VMID=99999
VMNAME="puredarwin-2026121"

IMAGE="/var/lib/vz/template/iso/puredarwin-2026121.img"
STORAGE="local"

# ==========================================
# CREATE VM
# ==========================================

qm create "$VMID" \
    --name "$VMNAME" \
    --memory 8192 \
    --cores 4 \
    --cpu host \
    --bios ovmf \
    --machine q35 \
    --scsihw lsi

# ==========================================
# NETWORK
# ==========================================

qm set "$VMID" \
    --net0 virtio,bridge=vmbr0,firewall=1,tag=2374

# ==========================================
# IMPORT DISK
# ==========================================

qm importdisk "$VMID" "$IMAGE" "$STORAGE" --format raw

# ==========================================
# ATTACH IMPORTED DISK
# ==========================================

DISK=$(qm config "$VMID" | awk -F': ' '/^unused0:/ {print $2; exit}')

if [[ -z "$DISK" ]]; then
    echo "[ERROR] Imported disk not found!"
    exit 1
fi

qm set "$VMID" --sata0 "$DISK"

# ==========================================
# EFI DISK
# ==========================================

qm set "$VMID" \
    --efidisk0 "${STORAGE}:1,efitype=4m,pre-enrolled-keys=0"

# ==========================================
# BOOT ORDER
# ==========================================

qm set "$VMID" --boot order=sata0

# ==========================================
# RESIZE DISK
# ==========================================

qm disk resize "$VMID" sata0 +50G

# ==========================================
# START VM
# ==========================================

qm start "$VMID"

# ==========================================
# VERIFICATION
# ==========================================

echo "=========================================="
echo " PureDarwin VM Deployment Completed"
echo "=========================================="

qm status "$VMID"
qm config "$VMID"
