#!/usr/bin/env bash
# ================================================
# Hyprintosh — Screenshot Helper (grim + slurp + satty)
# ================================================
# Usage: screenshot.sh [region|window|full]

set -euo pipefail

MODE="${1:-region}"
OUT_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$OUT_DIR"
OUT_FILE="${OUT_DIR}/screenshot-$(date +'%Y-%m-%d_%H-%M-%S').png"

annotate_or_save() {
    local geom="$1"
    if command -v satty &>/dev/null; then
        grim -g "$geom" - | satty \
            --filename - \
            --output-filename "$OUT_FILE" \
            --copy-command wl-copy \
            --early-exit
    else
        grim -g "$geom" "$OUT_FILE"
        wl-copy < "$OUT_FILE"
        command -v notify-send &>/dev/null && \
            notify-send "Screenshot" "Saved & copied: $(basename "$OUT_FILE")"
    fi
}

case "$MODE" in
    region)
        geom="$(slurp 2>/dev/null)" || exit 0
        [[ -z "$geom" ]] && exit 0
        annotate_or_save "$geom"
        ;;
    window)
        geom="$(hyprctl activewindow -j | jq -r 'if .at and .size then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else empty end')"
        if [[ -z "$geom" ]]; then
            command -v notify-send &>/dev/null && \
                notify-send "Screenshot" "No active window to capture"
            exit 1
        fi
        annotate_or_save "$geom"
        ;;
    full)
        grim "$OUT_FILE"
        wl-copy < "$OUT_FILE"
        command -v notify-send &>/dev/null && \
            notify-send "Screenshot" "Saved & copied: $(basename "$OUT_FILE")"
        ;;
    *)
        echo "Usage: $(basename "$0") [region|window|full]" >&2
        exit 1
        ;;
esac
