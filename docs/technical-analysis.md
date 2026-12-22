# Technical Analysis: Why the Legacy HP LaserJet P2035 Installer Fails on Modern OSes

## 1. Windows (`ljP2035-gdi-pnp-win64-en.exe`, 2012)
Disassembly and inspection of the official HP Webpack (`7zS.sfx`) archive reveals why the legacy installer fails on Windows 11 (and modern Windows 10 builds) while the underlying driver works cleanly:

| Component | Details | Windows 11 Status |
| :--- | :--- | :--- |
| `Setup.exe` / `ProductInst.exe` | 2012 HP Webpack installer | **Broken** — relies on deprecated DIFxAPI |
| `DIFxAPI.dll` (v2.1, 2010) | Calls `DriverPackagePreinstallW` / `DriverPackageInstallW` | **Deprecated** (since Win 10 1607; unsupported in Win 11) |
| `[HP2030.NTamd64.CoInstallers]` | References `HPMCoSetup.DLL,CoSetupEx` in `HP2030.INF` | **Blocked/Restricted** by modern Windows driver policy |
| PnP Wait Loop | `CMP_WaitNoPendingInstallEvents` for `vid_03f0&pid_5d17` | **Hangs** on modern USBPRINT stack |
| `*.swf` Status Assets | Adobe Flash status animations | **Obsolete** (Flash removed from Windows) |
| `drv64.CAB` DLLs | `HP2030SD.DLL`, `HP2030SU.DLL`, `HP2030PP.DLL`, `HP2030LM.DLL`, `HP2030GC.DLL` | **100% Compatible** native `AMD64` binaries |
| `HP203064.CAT` | Microsoft Windows Hardware Compatibility Publisher (WHQL) | **Valid Authenticode Signature** |

### Solution
Bypass the 2012 `DIFxAPI` wrapper completely and stage `HP2030.INF` + `HP203064.CAT` directly into the Windows DriverStore using `pnputil.exe`, then register the print queue via `PrintManagement` (or `printui.dll` on Windows 7).

---

## 2. Protocol Architecture: Zenographics ZjStream (Host-Based GDI)
The HP LaserJet P2035 (`USB\VID_03F0&PID_5D17`) is a **host-based** printer using Zenographics **ZjStream** (`LJZjsMono`). It does **not** include a hardware PostScript or AirPrint interpreter:
- **Windows**: Uses the native `HP2030SD.DLL` GDI rendering engine.
- **macOS**: Generic PCL and Gutenprint cannot drive ZjStream; Apple's legacy HP Printer Software v5.1.1 (`HewlettPackardPrinterDrivers.dmg`) contains the required CUPS filters (`x86_64` binaries, requiring **Rosetta 2** on Apple Silicon). Its `.pkg` OS-version gate blocks macOS 12+, which is bypassed cleanly by expanding the payload with `pkgutil --expand-full` and deploying `/Library/Printers` with `ditto` without disabling SIP.
- **Linux**: Supported via official **HPLIP** (`>= 2.8.10`, `hpcups` + HP proprietary plug-in) or the open-source **`foo2zjs-z1`** filter (`HP-LaserJet_P2035.ppd`, no proprietary plug-in needed).
