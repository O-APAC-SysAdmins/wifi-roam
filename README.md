# wifi-roam

Simple bash scripts to auto-roam to the strongest WiFi access point using `nmcli`.

Useful when you have multiple access points with the same SSID and your laptop won't switch to the closer one.

## Scripts

| Script | Description |
|--------|-------------|
| `wifi-roam-all.sh` | Scans and connects to the AP with the strongest signal for your current SSID. |
| `wifi-roam-director.sh` | Same as above, but also shows whether you're connected to a specific room's AP. |

## Usage

```bash
sudo bash wifi-roam-all.sh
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

## Requirements

- Linux with NetworkManager (`nmcli`)
- `sudo` privileges
