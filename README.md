# wifi-roam

Simple bash script to auto-roam to the strongest WiFi access point using `nmcli`.

Useful when you have multiple access points with the same SSID and your laptop won't switch to the closer one.

## Scripts

| Script | Description |
|--------|-------------|
| `wifi-roam.sh` | Scans and connects to the AP with the strongest signal for your current SSID. Works for everyone — no BSSID restriction. |
| `wifi-roam-director.sh` | Same as above, but hardcoded to the "Odoo" SSID and shows whether you're on the Director's room AP (6th Floor). |

## Usage

```bash
sudo bash wifi-roam.sh
```

Example output:

```
Hi! Having WiFi issues? Let's fix that.

Looking for the best signal around you, please wait...
Done! Connected to the strongest signal available.

--- Current Connection ---
BSSID                SSID             CHAN   BAND     SIGNAL
A2:82:3D:78:18:7B    Odoo             161    5 GHz    90/100
```

## Quick Setup (One-Time)

```bash
# Download the script
curl -O https://raw.githubusercontent.com/O-APAC-SysAdmins/wifi-roam/main/wifi-roam-all.sh

# Make it executable
chmod +x wifi-roam.sh

# Run it
sudo bash wifi-roam.sh
```

## Requirements

- Linux with NetworkManager (`nmcli`)
- `sudo` privileges
