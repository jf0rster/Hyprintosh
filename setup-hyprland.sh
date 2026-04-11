
**Tips for the README**:
- Replace the placeholder image with real screenshots (highly recommended — they make dotfiles repos stand out).
- Add a badge row at the top if you want (e.g., Arch Linux, Hyprland).
- Commit some nice wallpapers or a `wallpapers/` folder.

### 2. `setup-hyprland.sh`

This script is safe, idempotent where possible, colorful, and user-friendly.

```bash
#!/bin/bash
# =============================================
# Hyprintosh - Minimal Hyprland Setup Script
# Beautiful, safe, and minimal by design
# =============================================

set -euo pipefail

# Colors for beautiful output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${PURPLE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                  Hyprintosh Setup                          ║"
    echo "║           Minimal Hyprland + Waybar Experience             ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

log() { echo -e "${GREEN}[✓] $1${NC}"; }
warn() { echo -e "${YELLOW}[!] $1${NC}"; }
error() { echo -e "${RED}[✗] $1${NC}"; exit 1; }

# Check if running as root (only for package installation)
if [[ $EUID -eq 0 ]]; then
    error "Please run this script as a normal user, not root."
fi

print_header

echo -e "${CYAN}This script will install dependencies and set up Hyprintosh dotfiles.${NC}"
read -p "Continue? (y/N): " confirm
[[ "$confirm" =~ ^[Yy]$ ]] || { echo "Setup cancelled."; exit 0; }

# 1. Update system
log "Updating system packages..."
sudo pacman -Syu --noconfirm

# 2. Install core dependencies
log "Installing Hyprland and essential packages..."
sudo pacman -S --noconfirm \
    hyprland waybar hyprpaper hyprlock hypridle \
    wofi dunst wl-clipboard cliphist \
    pipewire pipewire-pulse wireplumber pavucontrol \
    brightnessctl grim slurp swappy \
    ttf-jetbrains-mono-nerd \
    xdg-desktop-portal-hyprland \
    polkit-gnome networkmanager blueman \
    nwg-look

# Optional but highly recommended for a complete minimal setup
log "Installing useful quality-of-life tools..."
sudo pacman -S --noconfirm \
    foot foot-terminfo \
    hyprshot || true  # hyprshot if available, otherwise fallback

# 3. Create necessary directories
log "Creating config directories..."
mkdir -p ~/.config/hypr ~/.config/waybar ~/.config/dunst ~/.config/wofi ~/.config/hyprlock

# 4. Stow / Symlink dotfiles (preferred modern way)
if command -v stow >/dev/null 2>&1; then
    log "GNU Stow detected. Using symlinks for dotfiles..."
    cd "$(dirname "$0")"
    stow -R -t ~ .config || warn "Some files may already exist. Review conflicts."
else
    log "GNU Stow not found. Copying configs instead..."
    cp -r .config/* ~/.config/ 2>/dev/null || true
    warn "Consider installing 'stow' for better dotfile management in the future."
fi

# 5. Make scripts executable
if [ -d scripts ]; then
    chmod +x scripts/*.sh 2>/dev/null || true
    log "Made helper scripts executable."
fi

# 6. Final touches
log "Enabling services (if needed)..."
systemctl --user enable --now pipewire pipewire-pulse wireplumber hypridle 2>/dev/null || true

log "Setup completed successfully! 🎉"

echo -e "\n${BLUE}Next steps:${NC}"
echo "1. Log out and select 'Hyprland' from your display manager"
echo "2. Or start manually with: Hyprland"
echo ""
echo -e "${CYAN}Enjoy your clean and fast Hyprland experience!${NC}"
echo -e "Made with ❤️  for the minimalism enthusiasts."

# Optional: Print key tips
echo -e "\n${YELLOW}Quick tips:${NC}"
echo "• Super + D → Launcher"
echo "• Super + Enter → Terminal"
echo "• Super + Shift + R → Reload config"
echo "• Customize further in ~/.config/hypr/"
