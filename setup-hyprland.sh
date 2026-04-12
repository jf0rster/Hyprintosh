#!/bin/bash

# =============================================
# Hyprintosh — Minimal Hyprland Setup Script
# =============================================
# Installs dependencies and deploys dotfiles.
# Run with: bash setup-hyprland.sh

set -euo pipefail

# ── Colors ──────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; PURPLE='\033[0;35m'; CYAN='\033[0;36m'; NC='\033[0m'

print_header() {
    echo -e "${PURPLE}"
    echo "╔════════════════════════════════════════════════╗"
    echo "║         Hyprintosh Setup                       ║"
    echo "║   Minimal Hyprland + Waybar Experience         ║"
    echo "╚════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

log()   { echo -e "${GREEN}[✓] $1${NC}"; }
warn()  { echo -e "${YELLOW}[!] $1${NC}"; }
error() { echo -e "${RED}[✗] $1${NC}"; exit 1; }

# ── Sanity checks ───────────────────────────────
[[ $EUID -eq 0 ]] && error "Run as a normal user, not root."

# Resolve repo root regardless of where the script is called from
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_header

echo -e "${CYAN}This script will install dependencies and deploy Hyprintosh dotfiles.${NC}"
read -rp "Continue? (y/N): " confirm
[[ "$confirm" =~ ^[Yy]$ ]] || { echo "Setup cancelled."; exit 0; }

# ── AUR helper detection ─────────────────────────
AUR_HELPER=""
for helper in yay paru; do
    if command -v "$helper" &>/dev/null; then
        AUR_HELPER="$helper"
        break
    fi
done
[[ -z "$AUR_HELPER" ]] && warn "No AUR helper found — AUR packages (waybar-updates) will be skipped."

# ── 1. Install official packages ─────────────────
log "Installing Hyprland and core dependencies..."
sudo pacman -S --needed --noconfirm \
    hyprland waybar hyprpaper hyprlock hypridle \
    wofi dunst wl-clipboard cliphist \
    pipewire pipewire-pulse wireplumber pavucontrol \
    playerctl \
    brightnessctl grim slurp \
    ttf-jetbrains-mono-nerd \
    xdg-desktop-portal-hyprland \
    polkit-gnome \
    nwg-look \
    alacritty dolphin

# ── 2. AUR packages ──────────────────────────────
if [[ -n "$AUR_HELPER" ]]; then
    log "Installing AUR packages via $AUR_HELPER..."
    "$AUR_HELPER" -S --needed --noconfirm waybar-updates
else
    warn "Skipping 'waybar-updates' (AUR). Install yay or paru, then run: yay -S waybar-updates"
fi

# ── 3. Create config directories ─────────────────
log "Creating config directories..."
mkdir -p \
    ~/.config/hypr \
    ~/.config/waybar \
    ~/.config/dunst \
    ~/.config/wofi \
    ~/.config/hyprlock

# ── 4. Deploy dotfiles ───────────────────────────
if command -v stow &>/dev/null; then
    log "GNU Stow detected — symlinking dotfiles..."
    cd "$REPO_DIR"
    # Stow from repo root, targeting $HOME — this correctly maps .config/* → ~/.config/*
    stow --no-folding -R -t "$HOME" -d "$REPO_DIR" . \
        --ignore='.git' \
        --ignore='*.sh' \
        --ignore='README.md' \
        --ignore='screenshots' \
        || warn "Some symlinks may conflict. Review with: stow --simulate -t \$HOME -d $REPO_DIR ."
else
    log "GNU Stow not found — copying configs directly..."
    if [[ -d "$REPO_DIR/.config" ]]; then
        cp -r "$REPO_DIR/.config/"* ~/.config/
        log "Configs copied to ~/.config/"
    else
        warn "No .config directory found in repo. Nothing copied."
    fi
    warn "Consider installing 'stow' for cleaner dotfile management: sudo pacman -S stow"
fi

# ── 5. Make scripts executable ───────────────────
if [[ -d "$REPO_DIR/scripts" ]]; then
    find "$REPO_DIR/scripts" -name "*.sh" -exec chmod +x {} \;
    log "Helper scripts marked executable."
fi

# ── 6. Enable user services ──────────────────────
log "Enabling user services..."
for svc in pipewire pipewire-pulse wireplumber; do
    if systemctl --user list-unit-files "$svc.service" &>/dev/null; then
        systemctl --user enable --now "$svc" 2>/dev/null \
            && log "  $svc enabled" \
            || warn "  $svc already running or failed — check: systemctl --user status $svc"
    fi
done

# hypridle: enable only, don't start — Hyprland will launch it via autostart
systemctl --user enable hypridle 2>/dev/null || true

# ── Done ─────────────────────────────────────────
echo ""
log "Setup complete! 🎉"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "  1. Log out and select 'Hyprland' from your display manager"
echo "     OR start it directly with:  Hyprland"
echo ""
echo -e "${CYAN}Enjoy your minimal Hyprland experience!${NC}"
echo ""
echo -e "${YELLOW}Quick tips:${NC}"
echo "  Super + D          → Launcher (wofi)"
echo "  Super + Enter      → Terminal (alacritty)"
echo "  Super + S          → Screenshot (region)"
echo "  Super + V          → Clipboard history"
echo "  Super + Shift + R  → Reload Hyprland config"
echo "  Customize in:      ~/.config/hypr/"
