#!/usr/bin/env bash
# ================================================
# Hyprintosh — Live Keybind Cheatsheet (Rofi)
# ================================================
# Queries Hyprland directly so shortcuts stay in sync with keybinds.lua.

set -euo pipefail

if ! command -v hyprctl &>/dev/null || ! command -v jq &>/dev/null; then
    echo "Requires hyprctl and jq." >&2
    exit 1
fi

hyprctl binds -j | jq -r '
    def mods($m):
        [
            (if ($m % 128) >= 64 then "SUPER" else empty end),
            (if ($m % 16)  >= 8  then "ALT"   else empty end),
            (if ($m % 8)   >= 4  then "CTRL"  else empty end),
            (if ($m % 2)   >= 1  then "SHIFT" else empty end)
        ];
    map(select((.description // "") != ""))
    | unique_by([.modmask, .key, .description])
    | sort_by(.description)
    | .[]
    | (mods(.modmask) + [.key] | join(" + ")) as $combo
    | ($combo + (" " * (([28 - ($combo | length), 2] | max)))) + "→  " + .description
' | rofi -dmenu -i -p "Keybinds" -no-custom -theme-str 'window { width: 640px; } listview { lines: 16; }' >/dev/null || true
