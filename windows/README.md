# Windows Driver Setup (Windows 11 / 10 / 8.1 / 8 / 7 — 64-bit)

## Why This Works
HP's legacy `ljP2035-gdi-pnp-win64-en.exe` installer relies on Microsoft **DIFxAPI v2.1** (deprecated in Windows 10 1607 and removed from Windows 11) and legacy INF Co-Installers. However, the underlying 64-bit (`AMD64`) driver binaries (`HP2030SD.DLL`, `HP2030SU.DLL`, `HP2030PP.DLL`, `HP2030LM.DLL`, `HP2030GC.DLL`) and the Microsoft **WHQL-signed** catalog (`HP203064.CAT`) are natively compatible with Windows 7 through Windows 11.

## Automated Installation (Recommended)
1. Connect your HP LaserJet P2035 via USB and power it on (optional—driver can also be pre-staged offline).
2. Right-click **`install.bat`** and select **Run as administrator**.
3. Approve the UAC prompt. The script will:
   - Ensure the Windows **Print Spooler** service is running.
   - Stage `driver/HP2030.INF` + `HP203064.CAT` into the Windows DriverStore via `pnputil`.
   - Register the driver (`PrintManagement` on Windows 8–11, or `printui.dll` fallback on Windows 7).
   - Automatically bind the print queue to the active `USB*` port if detected.

### Installing for HP LaserJet P2035n
Run from an elevated PowerShell prompt:
```powershell
.\install.ps1 -Model "HP LaserJet P2035n"
```

## Manual Installation ("Have Disk")
1. Open **Settings → Bluetooth & devices → Printers & scanners**.
2. Click **Add device** → **Add manually**.
3. Select **Add a local printer or network printer with manual settings**.
4. Choose **Use an existing port**: `USB001 (Virtual printer port for USB)`.
5. Click **Have Disk...**, browse to `windows/driver/HP2030.INF`, and select **HP LaserJet P2035**.

## Uninstallation
Run from an elevated PowerShell prompt:
```powershell
.\uninstall.ps1
```
