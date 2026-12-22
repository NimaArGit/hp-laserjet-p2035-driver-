# macOS Driver Setup (macOS 12 Monterey – macOS 15 Sequoia)

## Technical Background
The HP LaserJet P2035 uses the host-based **Zenographics ZjStream** protocol over USB (`VID: 0x03F0`, `PID: 0x5D17`) and **does not support AirPrint or PCL5e/6**. Consequently, macOS's built-in **Generic PCL** and **Gutenprint** drivers will not work.

Apple's official [HP Printer Drivers v5.1.1](https://support.apple.com/en-us/106385) `.pkg` installer refuses to run on macOS 12 and newer due to an OS version check, even though the underlying CUPS driver files work cleanly when deployed to `/Library/Printers` (with **Rosetta 2** on Apple Silicon).

## Automated Installation (Intel & Apple Silicon)
```bash
chmod +x macos/install.sh
./macos/install.sh
```

What the script does (without disabling SIP):
1. Checks CPU architecture; on Apple Silicon (`arm64`), installs **Rosetta 2** if not already present.
2. Downloads the official Apple HP Printer Software 5.1.1 DMG (with HP's official FTP mirror as fallback).
3. Expands the `.pkg` payload via `pkgutil --expand-full` and copies `/Library/Printers` using `sudo ditto`.
4. Restarts `org.cups.cupsd`.

## Adding the Printer in System Settings
1. Connect the HP LaserJet P2035 via USB and turn it on (click **Allow** if macOS asks to allow the USB accessory).
2. Open **System Settings → Printers & Scanners → Add Printer, Scanner, or Fax...**.
3. Select **HP LaserJet P2035**.
4. In the **Use:** dropdown, choose **Select Software...** and select **HP LaserJet P2035**.
