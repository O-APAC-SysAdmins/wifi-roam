#!/bin/bash

SSID="Odoo"
ROOM_BSSID="22:74:8D:10:EF:C3"

# Extract a field value from nmcli multiline output block
get_field() {
    echo "$1" | sed -n "s/^${2}:[[:space:]]*//p"
}

show_connection() {
    local block bssid ssid chan signal band

    block=$(nmcli -m multiline -f IN-USE,BSSID,SSID,CHAN,SIGNAL dev wifi list | \
        awk '/^IN-USE:.*\*/{found=1} found{print} found && /^SIGNAL:/{exit}')

    [[ -z "$block" ]] && { echo "Not connected."; return; }

    bssid=$(get_field "$block" "BSSID")
    ssid=$(get_field "$block" "SSID")
    chan=$(get_field "$block" "CHAN")
    signal=$(get_field "$block" "SIGNAL")

    [[ "$chan" -le 14 ]] && band="2.4 GHz" || band="5 GHz"

    echo "--- Current Connection ---"
    printf "%-20s %-16s %-6s %-8s %s\n" "BSSID" "SSID" "CHAN" "BAND" "SIGNAL"
    printf "%-20s %-16s %-6s %-8s %s\n" "$bssid" "$ssid" "$chan" "$band" "${signal}/100"

    echo ""
    if [[ "$bssid" == "$ROOM_BSSID" ]]; then
        echo "✅ You are connected to the Director's room AP."
    else
        echo "⚠️  You are NOT on the Director's room AP (expected $ROOM_BSSID)."
        echo "   If you're in the room but got a different AP, try running this script again."
    fi
}

echo "Hi! Having WiFi issues? Let's fix that."
echo ""
echo "Looking for the best signal around you, please wait..."

# Verify WiFi is connected
CURRENT_SSID=$(nmcli -t -f ACTIVE,SSID dev wifi | grep "^yes:" | cut -d: -f2-)

if [[ -z "$CURRENT_SSID" ]]; then
    echo "You don't seem to be connected to any WiFi. Please connect first."
    exit 1
fi

nmcli dev wifi rescan 2>/dev/null
sleep 2

# Find the AP with the strongest signal for our SSID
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