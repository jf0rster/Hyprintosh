#!/usr/bin/env bash
# ================================================
# Hyprintosh — Power Menu (Rofi Wayland)
# ================================================

set -euo pipefail

graceful_exit() {
    local label="$1"
    shift
    if command -v hyprshutdown &>/dev/null; then
        if [[ $# -gt 0 ]]; then
            hyprctl dispatch "hl.dsp.exec_cmd(\"hyprshutdown -t '${label}' --post-cmd '$*'\")"
        else
            hyprctl dispatch "hl.dsp.exec_cmd(\"hyprshutdown -t '${label}'\")"
        fi
    elif [[ $# -gt 0 ]]; then
        "$@"
    else
        hyprctl dispatch 'hl.dsp.exit()'
    fi
}

choice=$(printf "󰌾  Lock\n󰍃  Logout\n⏻  Shutdown\n  Reboot\n  Suspend\n  Hibernate\n" \
    | rofi -dmenu -i -p "Power Menu" \
        -theme-str 'window { width: 280px; } listview { lines: 6; }' 2>/dev/null) || exit 0

case "$choice" in
    *"Lock")      loginctl lock-session ;;
    *"Logout")    graceful_exit "Logging out..." ;;
    *"Shutdown")  graceful_exit "Shutting down..." systemctl poweroff ;;
    *"Reboot")    graceful_exit "Rebooting..." systemctl reboot ;;
    *"Suspend")   systemctl suspend ;;
    *"Hibernate") systemctl hibernate ;;
esac
