#!/usr/bin/env bash
# ================================================
# Hyprintosh — Native Arch Update Checker (Waybar)
# ================================================
# Uses official pacman-contrib (checkupdates) with zero AUR dependencies.
# Also reports AUR updates if yay or paru happens to be installed.

set -euo pipefail

if [[ "${1:-}" == "--upgrade" ]]; then
    if command -v yay &>/dev/null; then
        cmd="yay -Syu"
    elif command -v paru &>/dev/null; then
        cmd="paru -Syu"
    else
        cmd="sudo pacman -Syu"
    fi
    exec alacritty -e bash -c "${cmd}; pkill -RTMIN+8 -x waybar 2>/dev/null || true; echo; read -rp 'Press Enter to close...'"
fi

emit_hidden() {
    local tip="$1"
    printf '{"text":"","alt":"updated","tooltip":"%s","class":"updated"}\n' "$tip"
}

if ! command -v checkupdates &>/dev/null || ! command -v jq &>/dev/null; then
    emit_hidden "Install pacman-contrib for update checks"
    exit 0
fi

rc=0
official="$(checkupdates 2>/dev/null)" || rc=$?
if [[ "$rc" -ne 0 && "$rc" -ne 2 ]]; then
    emit_hidden "Update check unavailable"
    exit 0
fi

aur=""
for helper in yay paru; do
    if command -v "$helper" &>/dev/null; then
        aur="$("$helper" -Qua 2>/dev/null || true)"
        break
    fi
done

official_count=0
[[ -n "$official" ]] && official_count="$(printf '%s\n' "$official" | wc -l)"
aur_count=0
[[ -n "$aur" ]] && aur_count="$(printf '%s\n' "$aur" | wc -l)"
total=$((official_count + aur_count))

if (( total == 0 )); then
    emit_hidden "System is up to date"
    exit 0
fi

summary="Official: ${official_count}"
(( aur_count > 0 )) && summary+=", AUR: ${aur_count}"

all_updates=""
[[ -n "$official" ]] && all_updates+="${official}"
if [[ -n "$aur" ]]; then
    [[ -n "$all_updates" ]] && all_updates+=$'\n'
    all_updates+="${aur}"
fi

preview="$(printf '%s\n' "$all_updates" | head -n 25)"
tooltip="${summary}"$'\n'"${preview}"
if (( total > 25 )); then
    tooltip+=$'\n'"... and $((total - 25)) more"
fi

jq -nc \
    --arg text "$total" \
    --arg tooltip "$tooltip" \
    '{text: $text, alt: "pending-updates", tooltip: $tooltip, class: "pending-updates"}'
