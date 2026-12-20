#!/usr/bin/env bash
# ================================================
# Hyprintosh — Spotlight-Style Wi-Fi Menu (Rofi)
# ================================================

set -euo pipefail

notify() {
    command -v notify-send &>/dev/null && notify-send "Wi-Fi" "$1" || true
}

if ! command -v nmcli &>/dev/null; then
    notify "nmcli (NetworkManager) is required."
    exit 1
fi

rofi_menu() {
    local prompt="$1" lines="$2"
    rofi -dmenu -i -p "$prompt" \
        -theme-str "window { width: 440px; } listview { lines: ${lines}; }" 2>/dev/null
}

wifi_state="$(nmcli -t -f WIFI general 2>/dev/null || echo "disabled")"

if [[ "$wifi_state" != "enabled" ]]; then
    choice="$(printf '󰤨  Enable Wi-Fi\n' | rofi_menu "Wi-Fi" 1)" || exit 0
    if [[ "$choice" == *"Enable Wi-Fi"* ]]; then
        nmcli radio wifi on && notify "Wi-Fi enabled." || notify "Failed to enable Wi-Fi."
    fi
    exit 0
fi

declare -A seen_ssid=() ssid_map=() sec_map=() active_map=()
menu_lines=("󰤭  Disable Wi-Fi" "󰑐  Rescan Networks")

# Parse nmcli terse output keeping colons inside SSIDs intact (escaped as \:).
# Sort active first, then highest signal descending.
while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    in_use="${line%%:*}"; rest="${line#*:}"
    security="${rest%%:*}"; rest="${rest#*:}"
    signal="${rest%%:*}"; ssid_raw="${rest#*:}"
    ssid="${ssid_raw//\\:/:}"
    [[ -n "$ssid" ]] || continue
    [[ -n "${seen_ssid[$ssid]:-}" ]] && continue

    if [[ "$in_use" == "*" ]]; then
        mark="✓"
    else
        mark=" "
    fi

    if [[ -n "$security" && "$security" != "--" ]]; then
        lock="󰌾"
    else
        lock=" "
    fi

    label="$(printf '%s %s %3s%%  %s' "$mark" "$lock" "$signal" "$ssid")"
    seen_ssid["$ssid"]=1
    sec_map["$label"]="$security"
    active_map["$label"]="$in_use"
    ssid_map["$label"]="$ssid"
    menu_lines+=("$label")
done < <(nmcli -t -f IN-USE,SECURITY,SIGNAL,SSID device wifi list 2>/dev/null | sort -t: -k1,1r -k3,3nr)

choice="$(printf '%s\n' "${menu_lines[@]}" | rofi_menu "Wi-Fi" 10)" || exit 0
[[ -n "$choice" ]] || exit 0

case "$choice" in
    *"Disable Wi-Fi"*)
        nmcli radio wifi off && notify "Wi-Fi disabled." || notify "Failed to disable Wi-Fi."
        exit 0
        ;;
    *"Rescan Networks"*)
        nmcli device wifi rescan 2>/dev/null || true
        exec "$0"
        ;;
esac

ssid="${ssid_map[$choice]:-}"
[[ -n "$ssid" ]] || exit 0
security="${sec_map[$choice]:-}"
in_use="${active_map[$choice]:-}"

if [[ "$in_use" == "*" ]]; then
    notify "Already connected to $ssid."
    exit 0
fi

if nmcli -t -f NAME connection show 2>/dev/null | grep -Fxq "$ssid"; then
    if nmcli connection up id "$ssid" >/dev/null 2>&1; then
        notify "Connected to $ssid."
    else
        notify "Failed to connect to $ssid."
        exit 1
    fi
    exit 0
fi

if [[ -z "$security" || "$security" == "--" ]]; then
    if nmcli device wifi connect "$ssid" >/dev/null 2>&1; then
        notify "Connected to $ssid."
    else
        notify "Failed to connect to $ssid."
        exit 1
    fi
    exit 0
fi

pass="$(printf '' | rofi -dmenu -password -p "Password ($ssid)" \
    -theme-str 'window { width: 420px; } listview { lines: 0; }' 2>/dev/null)" || exit 0
[[ -n "$pass" ]] || exit 0

if nmcli device wifi connect "$ssid" password "$pass" >/dev/null 2>&1; then
    notify "Connected to $ssid."
else
    notify "Failed to connect to $ssid."
    exit 1
fi
