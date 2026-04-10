# 📶 wifi-roam

Simple bash script to auto-roam to the strongest WiFi access point using `nmcli`.

Your laptop often "holds on" to a farther access point instead of switching to the stronger one nearby. This script fixes that — it automatically scans and connects you to the best available AP.

## Scripts

| Script | Description |
|--------|-------------|
| `wifi-roam.sh` | Scans and connects to the AP with the strongest signal for your current SSID (`Odoo` or `Odoo-2`). Works for everyone — no BSSID restriction. |
| `wifi-roam-director.sh` | Hardcoded to the `Odoo` SSID. Connects to the strongest AP and shows whether you're on the Director's room AP (6th Floor). |

## ⚠️ Important: WiFi Will Disconnect Briefly

When the script runs, your WiFi will cut out for a few seconds, then automatically reconnect to a stronger access point. This is completely normal.

**If you're in an online meeting (Google Meet, Zoom, etc.), run this script before or after your meeting — not during.**

## Quick Setup

**Step 1 — Open Terminal:**
Press `Ctrl + Alt + T` on your keyboard.

**Step 2 — One-time setup (do this once):**
Copy and paste this line into the terminal, then press Enter:

```bash
curl -O https://raw.githubusercontent.com/O-APAC-SysAdmins/wifi-roam/main/wifi-roam.sh
```

**Step 3 — Run it** (whenever your WiFi feels slow, you're unsure about your signal, or just before a meeting):

```bash
bash wifi-roam.sh
```

> **Note:** No `sudo` required! Just `bash wifi-roam.sh`.

### Example Output

```
Hi! Having WiFi issues? Let's fix that.

Looking for the best signal around you, please wait...
Done! Connected to the strongest signal available.

--- Current Connection ---
BSSID                SSID             CHAN   BAND     SIGNAL
A2:82:3D:78:18:7B    Odoo             161    5 GHz    90/100

📍 You are on the 6th Floor (SSID: Odoo)
```

## How It Works

1. **Detects** your currently connected SSID (`Odoo` or `Odoo-2`)
2. **Scans** for all available access points broadcasting that SSID
3. **Picks** the AP with the strongest signal
4. **Reconnects** you to that AP automatically
5. **Shows** your new connection details (BSSID, channel, band, signal strength, floor)

## Floor Detection

| SSID | Floor |
|------|-------|
| `Odoo` | 6th Floor |
| `Odoo-2` | 2nd Floor |

## Still Having Issues?

Before reaching out, run these two quick checks:

1. **Test your speed** — open your browser and go to:
   - https://speed.cloudflare.com
   - https://fast.com

2. **Run a connection trace** — open Terminal and type:
   ```bash
   mtr google.com
   ```
   Let it run for 3–5 minutes, then take a screenshot.

Once you have those, DM me on Discord and I'll take a look!

## Requirements

- Linux with **NetworkManager** (`nmcli` command available)
- Connected to an office WiFi network (`Odoo` or `Odoo-2`)
- No `sudo` or root privileges needed

## License

Internal use — O-APAC SysAdmins.
