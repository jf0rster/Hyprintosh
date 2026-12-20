#!/usr/bin/env bash
# ================================================
# Hyprintosh — nwg-dock-hyprland Launcher & Helpers
# ================================================

set -euo pipefail

DOCK_ARGS=(-p left -d -lp start -i 36 -ml 8 -c "rofi -show drun")

case "${1:-start}" in
    start)
        command -v nwg-dock-hyprland >/dev/null 2>&1 || exit 0
        pgrep -x nwg-dock-hyprland >/dev/null && exit 0
        exec nwg-dock-hyprland "${DOCK_ARGS[@]}"
        ;;
    toggle)
        if pgrep -x nwg-dock-hyprland >/dev/null; then
            pkill -RTMIN+1 -x nwg-dock-hyprland
        elif command -v nwg-dock-hyprland >/dev/null 2>&1; then
            exec nwg-dock-hyprland "${DOCK_ARGS[@]}"
        fi
        ;;
    restart)
        pkill -x nwg-dock-hyprland 2>/dev/null || true
        sleep 0.2
        if command -v nwg-dock-hyprland >/dev/null 2>&1; then
            nohup nwg-dock-hyprland "${DOCK_ARGS[@]}" </dev/null >/dev/null 2>&1 &
        fi
        ;;
    open)
        target="${2:-home}"
        case "$target" in
            home)
                exec dolphin "$HOME"
                ;;
            downloads)
                dir="$(xdg-user-dir DOWNLOAD 2>/dev/null || echo "$HOME/Downloads")"
                mkdir -p "$dir"
                exec dolphin "$dir"
                ;;
            trash)
                exec dolphin "trash:/"
                ;;
            *)
                echo "Unknown dock target: $target (expected: home, downloads, trash)" >&2
                exit 1
                ;;
        esac
        ;;
    *)
        echo "Usage: $(basename "$0") {start|toggle|restart|open <home|downloads|trash>}" >&2
        exit 1
        ;;
esac
