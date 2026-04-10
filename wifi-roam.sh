#!/bin/bash

# Extract a field value from nmcli multiline output block
# Usage: get_field "$block" "FIELD_NAME"
get_field() {
    echo "$1" | sed -n "s/^${2}:[[:space:]]*//p"
}

# Detect floor based on SSID
get_floor() {
    case "$1" in
        Odoo)   echo "6th Floor" ;;
        Odoo-2) echo "2nd Floor" ;;
        *)      echo "Unknown"   ;;
    esac
}

show_connection() {
    local block bssid ssid chan signal band floor

    block=$(nmcli -m multiline -f IN-USE,BSSID,SSID,CHAN,SIGNAL dev wifi list | \
        awk '/^IN-USE:.*\*/{found=1} found{print} found && /^SIGNAL:/{exit}')

    [[ -z "$block" ]] && { echo "Not connected."; return; }

    bssid=$(get_field "$block" "BSSID")
    ssid=$(get_field "$block" "SSID")
    chan=$(get_field "$block" "CHAN")
    signal=$(get_field "$block" "SIGNAL")
    floor=$(get_floor "$ssid")

    [[ "$chan" -le 14 ]] && band="2.4 GHz" || band="5 GHz"

    echo "--- Current Connection ---"
    printf "%-20s %-16s %-6s %-8s %s\n" "BSSID" "SSID" "CHAN" "BAND" "SIGNAL"
    printf "%-20s %-16s %-6s %-8s %s\n" "$bssid" "$ssid" "$chan" "$band" "${signal}/100"

    echo ""
    if [[ "$floor" != "Unknown" ]]; then
        echo "📍 You are on the $floor (SSID: $ssid)"
    else
        echo "📍 SSID: $ssid (floor not recognized)"
    fi
}

echo "Hi! Having WiFi issues? Let's fix that."
echo ""
echo "Looking for the best signal around you, please wait..."

# Get currently active SSID
SSID=$(nmcli -t -f ACTIVE,SSID dev wifi | grep "^yes:" | cut -d: -f2-)

if [[ -z "$SSID" ]]; then
    echo "You don't seem to be connected to any WiFi. Please connect first."
    exit 1
fi

if [[ "$SSID" != "Odoo" && "$SSID" != "Odoo-2" ]]; then
    echo "This script only works with office WiFi (Odoo or Odoo-2)."
    echo "You are currently connected to: $SSID"
    exit 1
fi

nmcli dev wifi rescan 2>/dev/null
sleep 2

# Find the AP with the strongest signal for our SSID (no BSSID restriction)
BEST_BSSID=$(nmcli -m multiline -f BSSID,SSID,SIGNAL dev wifi list | \
    awk -v ssid="$SSID" '
        /^BSSID:/  { sub(/^BSSID:[[:space:]]*/, ""); bssid=$0 }
        /^SSID:/   { sub(/^SSID:[[:space:]]*/, ""); current_ssid=$0 }
        /^SIGNAL:/ { sub(/^SIGNAL:[[:space:]]*/, ""); if (current_ssid==ssid) print $0" "bssid }
    ' | sort -rn | head -1 | awk '{print $2}')

if [[ -z "$BEST_BSSID" ]]; then
    echo "Couldn't find a better access point. Try again in a moment."
    exit 1
fi

nmcli dev wifi connect "$SSID" bssid "$BEST_BSSID" > /dev/null 2>&1
echo "Done! Connected to the strongest signal available."
echo ""
show_connection
