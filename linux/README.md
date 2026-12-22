# Linux Driver Setup (HPLIP & Open-Source `foo2zjs-z1`)

## Hardware & Protocol Overview
- **Device**: HP LaserJet P2035 (`VID: 0x03F0`, `PID: 0x5D17`, `hp_laserjet_p2035`)
- **PDL**: Zenographics ZjStream (`LJZjsMono`) — monochrome, 600 dpi max
- **Firmware download**: Not required

## Automated Installation
```bash
chmod +x linux/install.sh
./linux/install.sh
```
Or pass a flag directly:
- `./linux/install.sh --hplip` (Recommended)
- `./linux/install.sh --foo2zjs` (100% Open-Source)

## Option 1: Official HPLIP (Recommended)
- **Minimum HPLIP version**: `2.8.10`
- **CUPS Driver**: `hpcups`
- **Note**: HPLIP requires HP's proprietary binary plug-in for printing (`>= 2.8.10`), which `hp-setup` (or `hp-plugin`) automatically downloads and installs.
- Official HPLIP device page: [HP LaserJet P2035 on HP Developers](https://developers.hp.com/hp-laserjet-p2035-printer)

## Option 2: Open-Source `foo2zjs-z1`
- Uses `foomatic-rip` with `HP-LaserJet_P2035.ppd` and requires **no proprietary binary plug-in**.
- OpenPrinting entry: [HP LaserJet P2035 on OpenPrinting](https://www.openprinting.org/foomatic/printer/HP/HP-LaserJet_P2035)
- Source repository: [OpenPrinting/foo2zjs](https://github.com/OpenPrinting/foo2zjs)
