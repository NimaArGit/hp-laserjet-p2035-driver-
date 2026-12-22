<div align="center">

# HP LaserJet P2035 / P2035n — Cross-Platform Driver Toolkit

[![Windows](https://img.shields.io/badge/Windows-7%20%7C%208%20%7C%2010%20%7C%2011%20(x64)-0078D6?logo=windows&logoColor=white)](windows/README.md)
[![macOS](https://img.shields.io/badge/macOS-12%20--%2015%20(Intel%20%26%20Apple%20Silicon)-000000?logo=apple&logoColor=white)](macos/README.md)
[![Linux](https://img.shields.io/badge/Linux-Ubuntu%20%7C%20Fedora%20%7C%20Arch%20%7C%20openSUSE-FCC624?logo=linux&logoColor=black)](linux/README.md)
[![Release](https://img.shields.io/github/v/release/NimaArGit/hp-laserjet-p2035-driver-?include_prereleases&label=Download)](https://github.com/NimaArGit/hp-laserjet-p2035-driver-/releases/latest)
[![CI](https://github.com/NimaArGit/hp-laserjet-p2035-driver-/actions/workflows/ci.yml/badge.svg)](https://github.com/NimaArGit/hp-laserjet-p2035-driver-/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**English** | **[فارسی (Persian)](README.fa.md)**

*Modern, zero-bloat driver deployment toolkit for the **HP LaserJet P2035 / P2035n** on Windows 11/10/8/7, macOS (Monterey–Sequoia), and Linux.*

</div>

---

## Why This Repository Exists

The HP LaserJet P2035 (`USB\VID_03F0&PID_5D17`) is a rock-solid laser printer, but HP's official 2012 installer (`ljP2035-gdi-pnp-win64-en.exe`) fails on **Windows 11** because it relies on Microsoft's deprecated **DIFxAPI v2.1** framework and legacy INF Co-Installers—even though the underlying 64-bit (`AMD64`) driver binaries and **Microsoft WHQL** digital signature (`HP203064.CAT`) are 100% compatible.

Similarly, on **macOS 12+**, Apple's HP Printer Software v5.1.1 `.pkg` refuses to install due to an OS-version check, and Generic PCL does not work because the P2035 uses **Zenographics ZjStream**.

This repository replaces broken legacy installers with clean, auditable, one-command deployment scripts across **Windows**, **macOS**, and **Linux**.

---

## Downloads

Grab the latest pre-packaged archives directly from **[GitHub Releases](https://github.com/NimaArGit/hp-laserjet-p2035-driver-/releases/latest)**:

| Platform | Package | Contents |
| :--- | :--- | :--- |
| **Windows (x64)** | `hp-p2035-windows-x64.zip` | WHQL-signed driver (`HP2030.INF` + `HP203064.CAT` + `drv64.CAB`) + `install.bat` / `install.ps1` / `uninstall.ps1` |
| **macOS (12–15)** | `hp-p2035-macos.tar.gz` | `macos/install.sh` (Apple HP 5.1.1 payload extractor + Rosetta 2 support) |
| **Linux** | `hp-p2035-linux.tar.gz` | `linux/install.sh` (HPLIP + open-source `foo2zjs-z1` support) |
| **Checksums** | `SHA256SUMS.txt` | SHA-256 verification hashes for all Windows WHQL driver files |

---

## OS Compatibility Matrix

| Operating System | Architecture | Method Used | Status |
| :--- | :--- | :--- | :--- |
| **Windows 11 / 10 / 8.1 / 8** | x64 (`AMD64`) | Native WHQL DriverStore (`pnputil` + `Add-PrinterDriver`) | Supported |
| **Windows 7 SP1** | x64 (`AMD64`) | Native WHQL DriverStore (`pnputil` + `printui.dll`) | Supported |
| **macOS 12 – 15 (Monterey–Sequoia)** | Apple Silicon (`arm64`) & Intel (`x86_64`) | Apple HP 5.1.1 Payload + Rosetta 2 (no SIP disable) | Supported |
| **Linux (Ubuntu/Debian/Fedora/Arch/openSUSE)** | x86_64 / arm64 | Official **HPLIP** (`hpcups`) or Open-Source **`foo2zjs-z1`** | Supported |

---

## Quick Start

### Windows (11 / 10 / 8.1 / 8 / 7 — 64-bit)
1. Download and extract `hp-p2035-windows-x64.zip` (or clone this repo).
2. Right-click **`windows/install.bat`** → **Run as administrator**.
3. Connect your HP LaserJet P2035 via USB and power it on.

> Need P2035n or manual "Have Disk" instructions? See [windows/README.md](windows/README.md).

### macOS (12 Monterey – 15 Sequoia, Intel & Apple Silicon)
```bash
chmod +x macos/install.sh
./macos/install.sh
```
Then open **System Settings → Printers & Scanners → Add Printer**, select **HP LaserJet P2035**, and under **Use:** pick **Select Software... → HP LaserJet P2035** (do not use Generic PCL). See [macos/README.md](macos/README.md).

### Linux (Ubuntu, Debian, Fedora, Arch, openSUSE)
```bash
chmod +x linux/install.sh
./linux/install.sh
```
Choose **[1] Official HPLIP + CUPS** (recommended) or **[2] Open-Source `foo2zjs-z1`** (no proprietary plug-in). See [linux/README.md](linux/README.md).

---

## Security & Verification
- Every Windows driver file is unmodified and covered by Microsoft's WHQL catalog (`HP203064.CAT`).
- Verify file integrity anytime using `SHA256SUMS.txt` (instructions in [SECURITY.md](SECURITY.md)).
- Deep-dive root cause analysis is available in [docs/technical-analysis.md](docs/technical-analysis.md).

---

## License & Disclaimer
- All installation scripts and documentation in this repository are licensed under the **[MIT License](LICENSE)**.
- The Windows WHQL driver binaries in `windows/driver/` remain the property of **Hewlett-Packard Development Company, L.P.** and **Marvell Semiconductor, Inc.**
- This project is an independent community maintenance toolkit and is not affiliated with HP Inc.
