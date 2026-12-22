#!/usr/bin/env bash
# ============================================================================
# HP LaserJet P2035 - macOS (12 Monterey - 15 Sequoia) Driver Installer
# Supports Intel (x86_64) and Apple Silicon (arm64 via Rosetta 2)
# Method: Extracts official Apple HP Printer Software 5.1.1 payload without
# disabling System Integrity Protection (SIP).
# ============================================================================
set -euo pipefail

APPLE_DMG_URL="https://updates.cdn-apple.com/2021/macos/071-46903-20211101-0BD2764A-901C-41BA-9573-C17B8FDC4D90/HewlettPackardPrinterDrivers.dmg"
HP_FALLBACK_URL="https://ftp.hp.com/pub/softlib/software12/HP_Quick_Start/osx/Applications/ASU/HewlettPackardPrinterDrivers.dmg"

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "[ERROR] This script is intended for macOS (Darwin) only." >&2
    exit 1
fi

ARCH="$(uname -m)"
MACOS_VER="$(sw_vers -productVersion)"
echo "========================================================================"
echo "  HP LaserJet P2035 - macOS Driver Installer"
echo "  macOS: ${MACOS_VER} | Architecture: ${ARCH}"
echo "========================================================================"

# 1. Install Rosetta 2 on Apple Silicon (HP 5.1.1 CUPS filters are x86_64)
if [[ "${ARCH}" == "arm64" ]]; then
    if [[ ! -f "/Library/Apple/usr/share/rosetta/rosetta" ]]; then
        echo "[1/5] Apple Silicon detected. Installing Rosetta 2..."
        sudo softwareupdate --install-rosetta --agree-to-license
    else
        echo "[1/5] Rosetta 2 is already installed."
    fi
else
    echo "[1/5] Intel Mac detected (Rosetta 2 not required)."
fi

WORK_DIR="$(mktemp -d /tmp/hp-p2035-macos.XXXXXX)"
MOUNT_POINT="${WORK_DIR}/mnt"
EXPAND_DIR="${WORK_DIR}/expanded"
DMG_PATH="${WORK_DIR}/HewlettPackardPrinterDrivers.dmg"

cleanup() {
    if [[ -d "${MOUNT_POINT}" ]] && mount | grep -q "${MOUNT_POINT}"; then
        hdiutil detach "${MOUNT_POINT}" -quiet || true
    fi
    rm -rf "${WORK_DIR}"
}
trap cleanup EXIT

# 2. Download official Apple HP Printer Drivers 5.1.1 DMG
echo "[2/5] Downloading official HP Printer Software 5.1.1 DMG..."
if ! curl -fL --retry 3 --connect-timeout 20 -o "${DMG_PATH}" "${APPLE_DMG_URL}"; then
    echo "[WARN] Apple CDN download failed; trying official HP mirror..."
    curl -fL --retry 3 --connect-timeout 20 -o "${DMG_PATH}" "${HP_FALLBACK_URL}"
fi

# 3. Mount DMG and expand pkg payload (bypasses macOS 12+ installer OS-version gate)
echo "[3/5] Mounting DMG and expanding package payload..."
mkdir -p "${MOUNT_POINT}"
hdiutil attach "${DMG_PATH}" -mountpoint "${MOUNT_POINT}" -nobrowse -readonly -quiet

PKG_PATH="$(find "${MOUNT_POINT}" -maxdepth 2 -name "*.pkg" | head -n 1)"
if [[ -z "${PKG_PATH}" ]]; then
    echo "[ERROR] Could not locate .pkg inside mounted DMG." >&2
    exit 1
fi

pkgutil --expand-full "${PKG_PATH}" "${EXPAND_DIR}"

# 4. Copy driver payload into /Library/Printers (no SIP disable required)
echo "[4/5] Deploying HP printer drivers to /Library/Printers..."
PAYLOAD_PRINTERS="$(find "${EXPAND_DIR}" -type d -path "*/Payload/Library/Printers" | head -n 1)"
if [[ -z "${PAYLOAD_PRINTERS}" ]]; then
    echo "[ERROR] Could not locate Payload/Library/Printers in expanded package." >&2
    exit 1
fi

sudo ditto "${PAYLOAD_PRINTERS}" "/Library/Printers"
sudo chown -R root:admin "/Library/Printers/hp" 2>/dev/null || true

# 5. Restart CUPS daemon
echo "[5/5] Restarting macOS CUPS printing service..."
sudo launchctl kickstart -k system/org.cups.cupsd 2>/dev/null || {
    sudo launchctl stop org.cups.cupsd 2>/dev/null || true
    sudo launchctl start org.cups.cupsd 2>/dev/null || true
}

echo ""
echo "========================================================================"
echo "  Installation Complete!"
echo "========================================================================"
echo "Next steps:"
echo "  1. Connect your HP LaserJet P2035 via USB and power it on."
echo "     (Allow USB accessory access if macOS prompts you.)"
echo "  2. Open System Settings -> Printers & Scanners -> Add Printer..."
echo "  3. Select 'HP LaserJet P2035'."
echo "  4. In the 'Use:' dropdown, choose 'Select Software...' and pick:"
echo "     'HP LaserJet P2035' (do NOT use Generic PCL)."
echo ""
