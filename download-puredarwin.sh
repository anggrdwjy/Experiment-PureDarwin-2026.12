
#!/bin/bash

set -euo pipefail

# ==========================================
# CONFIGURATION
# ==========================================

DIRECTORY="/var/lib/vz/template/iso"

URL="https://github.com/PureDarwin/PureDarwin/releases/download/v2026.12/puredarwin-wayland-2026.12.20261212.1945.24f0058-x86_64.img.zst"

ARCHIVE="puredarwin-wayland-2026.12.20261212.1945.24f0058-x86_64.img.zst"

OUTPUT="puredarwin-2026121.img"

# ==========================================
# CHECK ROOT
# ==========================================

if [[ $EUID -ne 0 ]]; then
    echo "[ERROR] Please run as root."
    exit 1
fi

# ==========================================
# CHECK DEPENDENCIES
# ==========================================

for CMD in wget zstd; do
    if ! command -v "$CMD" >/dev/null 2>&1; then
        echo "[ERROR] Installing $CMD..."
        apt-get update
        apt-get install -y "$CMD"
    fi
done

# ==========================================
# DOWNLOAD
# ==========================================

mkdir -p "$DIRECTORY"
cd "$DIRECTORY"

echo "[INFO] Downloading PureDarwin 2026..."

wget -c "$URL" -O "$ARCHIVE"

# ==========================================
# EXTRACT
# ==========================================

echo "[INFO] Extracting image..."

zstd -t "$ARCHIVE"

zstd -d -f "$ARCHIVE" -o "$OUTPUT"

# ==========================================
# VERIFY
# ==========================================

echo ""
echo "=========================================="
echo " PureDarwin Image Ready"
echo "=========================================="

ls -lh "$ARCHIVE" "$OUTPUT"

file "$OUTPUT"

echo ""
echo "Image location:"
echo "$DIRECTORY/$OUTPUT"
