#!/bin/bash
# Power Menu mit wofi (Hyprland-Standard)

choice=$(echo -e "⏻  Shutdown\n  Reboot\n  Suspend\n  Hibernate" \
    | wofi --dmenu --prompt "Power Menu" --width 280 --height 180 --style ~/.config/waybar/wofi-power.css 2>/dev/null)

case "$choice" in
    *"Shutdown")  systemctl poweroff ;;
    *"Reboot")    systemctl reboot ;;
    *"Suspend")   systemctl suspend ;;
    *"Hibernate") systemctl hibernate ;;
esac
