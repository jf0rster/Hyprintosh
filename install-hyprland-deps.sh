#!/bin/bash

# ================================================
# Hyprland Dependencies Installer for Arch/CachyOS
# ================================================
# Installs all packages required by Hyprintosh configs.
# Uses --needed so already-installed packages are skipped.
# Run with: bash install-hyprland-deps.sh

set -euo pipefail

# ── Colors ──────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
log()   { echo -e "${GREEN}[✓] $1${NC}"; }
warn()  { echo -e "${YELLOW}[!] $1${NC}"; }
error() { echo -e "${RED}[✗] $1${NC}"; exit 1; }

# ── Root check ──────────────────────────────────
[[ $EUID -eq 0 ]] && error "Run as a normal user, not root."

# ── AUR helper detection ─────────────────────────
AUR_HELPER=""
for helper in yay paru; do
    if command -v "$helper" &>/dev/null; then
        AUR_HELPER="$helper"
        break
    fi
done
[[ -z "$AUR_HELPER" ]] && warn "No AUR helper (yay/paru) found. AUR packages will be skipped."

# ── Official repo packages ───────────────────────
PACKAGES=(
    # Core Hyprland stack
    hyprland
    hypridle
    hyprlock
    hyprpaper
    xdg-desktop-portal-hyprland

    # Waybar
    waybar

    # Launcher + power menu
    wofi

    # Notifications
    dunst

    # Audio
    pipewire
    pipewire-pulse
    wireplumber
    pavucontrol

    # Media / MPRIS
    playerctl   # includes playerctld — no separate package needed

    # Clipboard
    cliphist
    wl-clipboard

    # Screenshot tools (keybinds.conf: Super+S)
    grim
    slurp

    # Brightness (keybinds.conf: XF86MonBrightness*)
    brightnessctl

    # Terminal + file manager (autostart / keybinds)
    alacritty
    dolphin

    # Fonts
    ttf-jetbrains-mono-nerd

    # Theming
    nwg-look

    # Polkit agent (needed for privilege prompts under Hyprland)
    polkit-kde-agent
)

# ── AUR-only packages ────────────────────────────
AUR_PACKAGES=(
    waybar-updates   # custom pacman module for Waybar
)

echo "🚀 Starting Hyprland dependency installation..."

# Full sync + upgrade in one shot (safe on Arch — never -Sy alone)
log "Syncing package databases and upgrading system..."
sudo pacman -Syu --noconfirm

log "Installing official packages (skipping already-installed)..."
sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"

if [[ -n "$AUR_HELPER" ]]; then
    log "Installing AUR packages via $AUR_HELPER..."
    "$AUR_HELPER" -S --needed --noconfirm "${AUR_PACKAGES[@]}"
else
    warn "Skipping AUR packages (${AUR_PACKAGES[*]}) — install an AUR helper first."
fi

echo ""
log "All dependencies installed!"
echo ""
echo "Next steps:"
echo "  1. Copy configs:  cp -r .config/* ~/.config/"
echo "     Or run:        ./setup-hyprland.sh  (handles this automatically)"
echo "  2. Reload/start:  hyprctl reload  OR  Hyprland"
echo ""
echo "🎉 Done!"
