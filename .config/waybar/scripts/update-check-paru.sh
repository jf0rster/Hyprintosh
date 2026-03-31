#!/bin/bash
# ~/.config/waybar/scripts/updates.sh

updates=$(checkupdates 2>/dev/null | wc -l)

if [ "$updates" -eq 0 ]; then
    echo '{"text": "", "tooltip": "System ist auf dem neuesten Stand", "class": "success"}'
else
    echo "{\"text\": \" ${updates}\", \"tooltip\": \"${updates} Updates verfügbar\", \"class\": \"warning\"}"
fi