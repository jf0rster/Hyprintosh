#!/bin/bash
# ================================================
# Hyprland Dependencies Installer for CachyOS
# (KDE base + your exact config files)
# ================================================
# This script installs ONLY the packages actually referenced
# in your provided config files (waybar, hyprland, wofi, scripts, keybinds, etc.).
# It uses --needed so already-installed packages are skipped.
# Run it with: bash install-hyprland-deps.sh

set -euo pipefail

echo "🚀 Starting Hyprland dependency installation (CachyOS)..."
echo "📦 Packages required by your configs:"

PACKAGES=(
    # Core Hyprland + your autostart / keybinds
    hyprland
    hypridle
    hyprlock
    hyprpaper
    xdg-desktop-portal-hyprland

    # Waybar + all modules you use
    waybar
    waybar-updates          # custom/pacman module

    # Launcher + power menu
    wofi

    # Notifications
    dunst

    # Audio / Media (pulseaudio module + mpris)
    pavucontrol
    playerctl
    playerctld              # required because you set "player": "playerctld" in mpris

    # Clipboard (your $clipboard in autostart.conf)
    cliphist
    wl-clipboard

    # Brightness keys (XF86MonBrightnessUp/Down in keybinds.conf)
    brightnessctl

    # Terminal + File manager (explicitly set in autostart.conf + keybinds.conf)
    alacritty
    dolphin
)

# Update database first (safe and fast)
echo "🔄 Syncing package databases..."
sudo pacman -Sy --noconfirm

# Install only what's missing
echo "📥 Installing missing dependencies..."
sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"

echo ""
echo "✅ All dependencies from your config files are now installed!"
echo ""
echo "Next steps you should do manually:"
echo "   1. Copy your config files to the right places:"
echo "      ~/.config/waybar/          (config.jsonc, style.css, wofi-power.css, scripts/)"
echo "      ~/.config/hypr/            (all your .conf files)"
echo "   2. Add playerctld to autostart if you want mpris to work perfectly:"
echo "      echo 'exec-once = playerctld' >> ~/.config/hypr/autostart.conf"
echo "   3. Reboot or run: hyprctl reload"
echo ""
echo "Your setup (waybar glassmorphic, power menu, mpris, brightness keys, etc.) is now ready! 🎉"
