#!/usr/bin/env bash
# ============================================================================
# HP LaserJet P2035 - Linux Driver Installer
# Supports: Ubuntu/Debian (apt), Fedora/RHEL (dnf), Arch (pacman), openSUSE (zypper)
# Options:
#   --hplip    Install official HP HPLIP + CUPS and launch hp-setup
#   --foo2zjs  Install open-source foo2zjs-z1 driver (no proprietary plug-in)
# ============================================================================
set -euo pipefail

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "[ERROR] This script is intended for Linux only." >&2
    exit 1
fi

MODE="${1:-}"

detect_pkg_mgr() {
    if command -v apt-get >/dev/null 2>&1; then echo "apt"
    elif command -v dnf >/dev/null 2>&1; then echo "dnf"
    elif command -v pacman >/dev/null 2>&1; then echo "pacman"
    elif command -v zypper >/dev/null 2>&1; then echo "zypper"
    else echo "unknown"
    fi
}

PKG_MGR="$(detect_pkg_mgr)"

if [[ -z "${MODE}" ]]; then
    echo "========================================================================"
    echo "  HP LaserJet P2035 - Linux Driver Installer"
    echo "========================================================================"
    echo "Choose installation method:"
    echo "  [1] Official HPLIP + CUPS (Recommended; requires HP proprietary plug-in)"
    echo "  [2] Open-Source foo2zjs-z1 (No proprietary plug-in required)"
    echo ""
    read -r -p "Enter choice [1/2]: " choice
    case "${choice}" in
        1) MODE="--hplip" ;;
        2) MODE="--foo2zjs" ;;
        *) echo "Invalid choice." >&2; exit 1 ;;
    esac
fi

install_hplip() {
    echo "[INFO] Installing HPLIP and CUPS via ${PKG_MGR}..."
    case "${PKG_MGR}" in
        apt)
            sudo apt-get update
            sudo apt-get install -y cups hplip hplip-gui
            ;;
        dnf)
            sudo dnf install -y cups hplip hplip-gui
            ;;
        pacman)
            sudo pacman -Sy --needed --noconfirm cups hplip
            ;;
        zypper)
            sudo zypper install -y cups hplip
            ;;
        *)
            echo "[ERROR] Unsupported package manager. Install 'cups' and 'hplip' manually." >&2
            exit 1
            ;;
    esac

    sudo systemctl enable --now cups

    echo ""
    echo "[INFO] HPLIP installed. Connect your HP LaserJet P2035 via USB and power it on."
    echo "[INFO] Running 'hp-setup' to configure CUPS and download the required HP plug-in..."
    hp-setup -i || hp-setup
}

install_foo2zjs() {
    echo "[INFO] Installing open-source foo2zjs driver and CUPS via ${PKG_MGR}..."
    case "${PKG_MGR}" in
        apt)
            sudo apt-get update
            sudo apt-get install -y cups printer-driver-foo2zjs foomatic-db-compressed-ppds
            ;;
        dnf)
            sudo dnf install -y cups foomatic-db
            echo "[NOTE] Fedora may require building foo2zjs from https://github.com/OpenPrinting/foo2zjs"
            ;;
        pacman)
            sudo pacman -Sy --needed --noconfirm cups foomatic-db foomatic-db-engine
            echo "[NOTE] On Arch Linux, install 'foo2zjs-nightly' from AUR if not in repos."
            ;;
        zypper)
            sudo zypper install -y cups foomatic-filters
            ;;
        *)
            echo "[ERROR] Unsupported package manager. See https://github.com/OpenPrinting/foo2zjs" >&2
            exit 1
            ;;
    esac

    sudo systemctl enable --now cups

    echo ""
    echo "========================================================================"
    echo "  foo2zjs Setup Instructions"
    echo "========================================================================"
    echo "  1. Connect your HP LaserJet P2035 via USB and power it on."
    echo "  2. Open CUPS Web UI in your browser: http://localhost:631"
    echo "  3. Go to Administration -> Add Printer -> Select HP LaserJet P2035."
    echo "  4. Choose the 'HP LaserJet P2035 Foomatic/foo2zjs-z1' driver."
    echo ""
}

case "${MODE}" in
    --hplip) install_hplip ;;
    --foo2zjs) install_foo2zjs ;;
    *)
        echo "Usage: $0 [--hplip | --foo2zjs]" >&2
        exit 1
        ;;
esac
