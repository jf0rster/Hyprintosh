#!/usr/bin/env bash
# ================================================
# Hyprintosh — Hyprland v0.57.2+ Setup Script
# ================================================
# Single source of truth for dependencies, sysfs GPU accel packages,
# legacy config migration, Stow/copy deployment, and systemd user services.

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; PURPLE='\033[0;35m'; CYAN='\033[0;36m'; NC='\033[0m'

log()   { echo -e "${GREEN}[✓] $1${NC}"; }
warn()  { echo -e "${YELLOW}[!] $1${NC}"; }
error() { echo -e "${RED}[✗] $1${NC}" >&2; exit 1; }

usage() {
    cat <<'EOF'
Usage: ./setup-hyprland.sh [OPTIONS]

Options:
  --deps-only       Install Arch & GPU dependencies only
  --no-deps         Deploy configs & enable services only
  --stow            Deploy dotfiles via GNU Stow symlinks (default)
  --copy            Deploy dotfiles by copying into ~/.config
  --sync            Idempotent sync mode (used by update.sh; skips sudo if up to date)
  --old-head <sha>  Previous commit SHA for deleted-file cleanup during --sync
  --upgrade         Force full pacman -Syu even in --sync when no pkgs are missing
  --print-gpu-pkgs  Print detected GPU acceleration packages and exit
  -y, --yes         Skip confirmation prompt
  -h, --help        Show this help message
EOF
}

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_REAL="$(readlink -f "$REPO_DIR")"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/hyprintosh"
MODE_FILE="$STATE_DIR/mode"
MANIFEST_FILE="$STATE_DIR/manifest"
BACKUP_DIR="$STATE_DIR/backups/$(date +'%Y%m%d-%H%M%S')"
BACKED_UP=0

DEPS_ONLY=false; NO_DEPS=false; SYNC_MODE=false; UPGRADE=false
ASSUME_YES=false; PRINT_GPU_PKGS=false; EXPLICIT_MODE=""; OLD_HEAD=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --deps-only)      DEPS_ONLY=true ;;
        --no-deps)        NO_DEPS=true ;;
        --stow)           EXPLICIT_MODE="stow" ;;
        --copy)           EXPLICIT_MODE="copy" ;;
        --sync)           SYNC_MODE=true; ASSUME_YES=true ;;
        --old-head)       [[ $# -ge 2 ]] || error "--old-head requires a commit SHA."; OLD_HEAD="$2"; shift ;;
        --upgrade)        UPGRADE=true ;;
        --print-gpu-pkgs) PRINT_GPU_PKGS=true ;;
        -y|--yes)         ASSUME_YES=true ;;
        -h|--help)        usage; exit 0 ;;
        *)                error "Unknown option: $1 (see --help)" ;;
    esac
    shift
done

[[ "$DEPS_ONLY" == true && "$NO_DEPS" == true ]] && error "Cannot combine --deps-only and --no-deps."

# ── Arch extra packages (40) + optional AUR (1) ─
PACKAGES=(
    hyprland hyprland-guiutils hypridle hyprlock hyprpaper hyprpolkitagent
    hyprsunset hyprpicker hyprshutdown xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    waybar nwg-dock-hyprland rofi swaync libnotify
    pipewire pipewire-pulse wireplumber hyprpwcenter ttf-material-symbols-variable playerctl
    cliphist wl-clipboard wl-clip-persist grim slurp satty jq
    brightnessctl alacritty dolphin
    inter-font ttf-jetbrains-mono-nerd adw-gtk-theme papirus-icon-theme breeze-cursors nwg-look qt6ct stow
)
AUR_PACKAGES=(waybar-updates)

# ── Pure-sysfs GPU acceleration package detection ─
# Reads cached sysfs attributes only (never lspci, which wakes suspended dGPUs).
GPU_PKGS=()
NVIDIA_MISSING_UTILS=false

detect_gpu_packages() {
    GPU_PKGS=()
    NVIDIA_MISSING_UTILS=false
    local pci_dir="${SYSFS_PCI_DIR:-/sys/bus/pci/devices}"
    local has_intel=0 has_amd=0 nvidia_count=0 other_count=0 nvidia_boot=0
    local dev cls vendor boot_vga saved_nullglob
    saved_nullglob="$(shopt -p nullglob || true)"
    shopt -s nullglob

    if [[ -d "$pci_dir" ]]; then
        for dev in "$pci_dir"/*; do
            [[ -r "$dev/class" && -r "$dev/vendor" ]] || continue
            cls="$(< "$dev/class")"; cls="${cls//[[:space:]]/}"
            [[ "${cls,,}" == 0x03* ]] || continue
            vendor="$(< "$dev/vendor")"; vendor="${vendor//[[:space:]]/}"; vendor="${vendor,,}"
            boot_vga="0"
            if [[ -r "$dev/boot_vga" ]]; then
                boot_vga="$(< "$dev/boot_vga")"; boot_vga="${boot_vga//[[:space:]]/}"
            fi
            case "$vendor" in
                0x8086) has_intel=1; other_count=$((other_count + 1)) ;;
                0x1002) has_amd=1; other_count=$((other_count + 1)) ;;
                0x10de) nvidia_count=$((nvidia_count + 1)); [[ "$boot_vga" == "1" ]] && nvidia_boot=1 ;;
                *)      other_count=$((other_count + 1)) ;;
            esac
        done
    fi
    eval "$saved_nullglob"

    (( has_intel == 1 )) && GPU_PKGS+=(intel-media-driver vulkan-intel)
    (( has_amd == 1 ))   && GPU_PKGS+=(vulkan-radeon)

    if (( nvidia_count > 0 )); then
        local has_nv_utils=0
        if [[ "${MOCK_NVIDIA_UTILS:-}" == "1" ]]; then
            has_nv_utils=1
        elif [[ "${MOCK_NVIDIA_UTILS:-}" != "0" ]] && command -v pacman &>/dev/null && pacman -Q nvidia-utils &>/dev/null; then
            has_nv_utils=1
        fi
        if (( has_nv_utils == 0 )); then
            NVIDIA_MISSING_UTILS=true
        elif (( nvidia_boot == 1 || other_count == 0 )); then
            # Only add NVIDIA VA-API bridge when NVIDIA drives the primary display
            GPU_PKGS+=(libva-nvidia-driver)
        fi
    fi
}

if [[ "$PRINT_GPU_PKGS" == true ]]; then
    detect_gpu_packages
    if (( ${#GPU_PKGS[@]} > 0 )); then printf '%s\n' "${GPU_PKGS[@]}"; fi
    exit 0
fi

[[ $EUID -eq 0 ]] && error "Run as a normal user, not root."

# ── Deployment & backup helpers ─────────────────
is_repo_symlink() {
    [[ -L "$1" ]] || return 1
    local resolved
    resolved="$(readlink -m "$1" 2>/dev/null || true)"
    [[ "$resolved" == "$REPO_REAL/"* ]]
}

backup_file() {
    local target="$1" rel
    if [[ "$target" == "$CONFIG_DIR/"* ]]; then
        rel="${target#"$CONFIG_DIR/"}"
    else
        rel="$(basename "$target")"
    fi
    mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
    mv "$target" "$BACKUP_DIR/$rel"
    BACKED_UP=1
}

is_preserved_user_path() {
    [[ "$1" == "hypr/custom.lua" || "$1" == "hypr/wallpapers" || "$1" == hypr/wallpapers/* || "$1" == "qt6ct/qt6ct.conf" ]]
}

list_repo_config_files() {
    [[ -d "$REPO_DIR/.config" ]] || return 0
    ( cd "$REPO_DIR/.config" && find . -type f | sed 's|^\./||' | sort ) | while IFS= read -r rel; do
        is_preserved_user_path "$rel" && continue
        printf '%s\n' "$rel"
    done
}

resolve_deploy_mode() {
    if [[ -n "$EXPLICIT_MODE" ]]; then
        printf '%s\n' "$EXPLICIT_MODE"
    elif [[ -f "$MODE_FILE" ]]; then
        local saved; saved="$(< "$MODE_FILE")"
        [[ "$saved" == "copy" ]] && printf 'copy\n' || printf 'stow\n'
    elif is_repo_symlink "$CONFIG_DIR/hypr/hyprland.lua" || command -v stow &>/dev/null; then
        printf 'stow\n'
    else
        printf 'copy\n'
    fi
}

# ── 1. Dependencies ─────────────────────────────
install_dependencies() {
    detect_gpu_packages
    if [[ "$NVIDIA_MISSING_UTILS" == true ]]; then
        warn "NVIDIA GPU detected without nvidia-utils. Install nvidia-open (or nvidia-open-dkms) + nvidia-utils per https://wiki.archlinux.org/title/NVIDIA"
    fi

    local all_pkgs=("${PACKAGES[@]}" "${GPU_PKGS[@]}")
    if (( ${#GPU_PKGS[@]} > 0 )); then
        log "Detected GPU acceleration packages: ${GPU_PKGS[*]}"
    fi

    if [[ "$SYNC_MODE" == true && "$UPGRADE" == false ]]; then
        local missing
        missing="$(pacman -T "${all_pkgs[@]}" 2>/dev/null || true)"
        if [[ -n "$missing" ]]; then
            log "Installing newly required official packages..."
            sudo pacman -Syu --needed --noconfirm "${all_pkgs[@]}"
        else
            log "All official packages already installed (skipping pacman)."
        fi
    else
        log "Syncing system and installing Arch official packages..."
        sudo pacman -Syu --needed --noconfirm "${all_pkgs[@]}"
    fi

    local aur_helper="" helper pkg missing_aur=()
    for helper in yay paru; do
        if command -v "$helper" &>/dev/null; then aur_helper="$helper"; break; fi
    done
    for pkg in "${AUR_PACKAGES[@]}"; do
        pacman -Q "$pkg" &>/dev/null || missing_aur+=("$pkg")
    done

    if (( ${#missing_aur[@]} > 0 )); then
        if [[ -n "$aur_helper" ]]; then
            log "Installing AUR packages via $aur_helper: ${missing_aur[*]}..."
            "$aur_helper" -S --needed --noconfirm "${missing_aur[@]}"
        else
            warn "No AUR helper (yay/paru) found — skipping optional AUR packages (${missing_aur[*]})."
        fi
    elif [[ "$SYNC_MODE" == true ]]; then
        log "Optional AUR packages already installed."
    fi
}

# ── 2. Legacy migration ─────────────────────────
# Unlinks old repo symlinks or backs up regular files for removed pre-v0.57
# .conf files, split Lua modules, obsolete waybar files, and uwsm env files.
# Never touches custom.lua, wallpapers/, or active companion hypr*.conf files.
migrate_legacy() {
    local legacy_files=(
        hypr/hyprland.conf hypr/animations.conf hypr/autostart.conf hypr/decorations.conf
        hypr/environment.conf hypr/general.conf hypr/input.conf hypr/keybinds.conf
        hypr/misc.conf hypr/monitors.conf hypr/windowrules.conf
        hypr/modules/vars.lua hypr/modules/permissions.lua hypr/modules/env.lua
        hypr/modules/monitors.lua hypr/modules/general.lua hypr/modules/decorations.lua
        hypr/modules/animations.lua hypr/modules/input.lua hypr/modules/autostart.lua
        waybar/wofi-power.css waybar/scripts/test.sh
        uwsm/env uwsm/env-hyprland
    )

    local rel target migrated=0
    for rel in "${legacy_files[@]}"; do
        [[ -e "$REPO_DIR/.config/$rel" ]] && continue
        target="$CONFIG_DIR/$rel"
        [[ -e "$target" || -L "$target" ]] || continue
        if is_repo_symlink "$target"; then rm -f "$target"; else backup_file "$target"; fi
        migrated=$((migrated + 1))
    done

    rmdir "$CONFIG_DIR/uwsm" 2>/dev/null || true
    if (( migrated > 0 )); then log "Cleaned up $migrated legacy config file(s)."; fi
}

# ── 3. Stow & Copy deployment ───────────────────
prune_dangling_symlinks() {
    local sub link pruned=0
    for sub in hypr waybar rofi swaync nwg-dock-hyprland alacritty gtk-3.0 gtk-4.0 qt6ct uwsm; do
        [[ -d "$CONFIG_DIR/$sub" ]] || continue
        while IFS= read -r -d '' link; do
            if [[ ! -e "$link" ]] && is_repo_symlink "$link"; then
                rm -f "$link"; pruned=$((pruned + 1))
            fi
        done < <(find "$CONFIG_DIR/$sub" -type l -print0)
    done
    rmdir "$CONFIG_DIR/uwsm" 2>/dev/null || true
    if (( pruned > 0 )); then log "Pruned $pruned dangling repo symlink(s)."; fi
}

deploy_stow() {
    if ! command -v stow &>/dev/null; then
        warn "GNU Stow not found — falling back to copy mode."
        DEPLOY_MODE="copy"; deploy_copy; return
    fi

    local rel dest
    while IFS= read -r rel; do
        dest="$CONFIG_DIR/$rel"
        if [[ -e "$dest" || -L "$dest" ]] && ! is_repo_symlink "$dest"; then
            backup_file "$dest"
        fi
    done < <(list_repo_config_files)

    log "Deploying dotfiles via GNU Stow into $CONFIG_DIR..."
    stow --no-folding -R -d "$REPO_DIR" -t "$CONFIG_DIR" .config \
        --ignore='(^|/)custom\.lua$' \
        --ignore='(^|/)wallpapers$'
    prune_dangling_symlinks
}

deploy_copy() {
    log "Deploying dotfiles via copy mode into $CONFIG_DIR..."
    local -A current_map=() stale_candidates=()
    local current_files=() rel dest removed=0

    while IFS= read -r rel; do
        current_files+=("$rel"); current_map["$rel"]=1
    done < <(list_repo_config_files)

    if [[ -f "$MANIFEST_FILE" ]]; then
        while IFS= read -r rel; do [[ -n "$rel" ]] && stale_candidates["$rel"]=1; done < "$MANIFEST_FILE"
    fi
    if [[ -n "$OLD_HEAD" ]] && git -C "$REPO_DIR" rev-parse --verify "${OLD_HEAD}^{commit}" &>/dev/null; then
        while IFS= read -r rel; do
            rel="${rel#.config/}"; [[ -n "$rel" ]] && stale_candidates["$rel"]=1
        done < <(git -C "$REPO_DIR" diff --diff-filter=D --name-only "$OLD_HEAD..HEAD" -- .config/ 2>/dev/null || true)
    fi

    for rel in "${!stale_candidates[@]}"; do
        is_preserved_user_path "$rel" && continue
        [[ -n "${current_map[$rel]:-}" ]] && continue
        dest="$CONFIG_DIR/$rel"
        [[ -e "$dest" || -L "$dest" ]] || continue
        if is_repo_symlink "$dest"; then rm -f "$dest"; else backup_file "$dest"; fi
        removed=$((removed + 1))
    done
    if (( removed > 0 )); then log "Backed up & removed $removed deleted upstream file(s)."; fi

    for rel in "${current_files[@]}"; do
        dest="$CONFIG_DIR/$rel"
        mkdir -p "$(dirname "$dest")"
        [[ -L "$dest" ]] && rm -f "$dest"
        cp -f "$REPO_DIR/.config/$rel" "$dest"
    done

    mkdir -p "$STATE_DIR"
    printf '%s\n' "${current_files[@]}" > "$MANIFEST_FILE"
    log "Copied ${#current_files[@]} config file(s) (manifest updated)."
}

ensure_executable_scripts() {
    local base="$REPO_DIR/.config" dir
    [[ "$DEPLOY_MODE" == "copy" ]] && base="$CONFIG_DIR"
    for dir in "$base/hypr/scripts" "$base/waybar/scripts" "$base/nwg-dock-hyprland"; do
        [[ -d "$dir" ]] && find "$dir" -maxdepth 1 -type f -name "*.sh" -exec chmod +x {} +
    done
    log "Helper scripts marked executable."
}

deploy_dock_entries() {
    local apps_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
    local dock_cmd="$CONFIG_DIR/nwg-dock-hyprland/dock.sh"
    local dock_pins="${XDG_CACHE_HOME:-$HOME/.cache}/nwg-dock-pinned"

    mkdir -p "$apps_dir" "$(dirname "$dock_pins")"

    cat > "$apps_dir/hyprintosh-home.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Home
Icon=user-home
Exec=$dock_cmd open home
NoDisplay=true
EOF

    cat > "$apps_dir/hyprintosh-downloads.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Downloads
Icon=folder-download
Exec=$dock_cmd open downloads
NoDisplay=true
EOF

    cat > "$apps_dir/hyprintosh-trash.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Trash
Icon=user-trash
Exec=$dock_cmd open trash
NoDisplay=true
EOF

    if [[ ! -f "$dock_pins" ]]; then
        cat > "$dock_pins" <<'EOF'
org.kde.dolphin
Alacritty
hyprpwcenter
hyprintosh-home
hyprintosh-downloads
hyprintosh-trash
EOF
        log "Seeded initial dock pins at $dock_pins."
    fi
}

configure_theming() {
    local qt6ct_conf="$CONFIG_DIR/qt6ct/qt6ct.conf"
    if [[ ! -f "$qt6ct_conf" ]]; then
        mkdir -p "$(dirname "$qt6ct_conf")"
        cat > "$qt6ct_conf" <<EOF
[Appearance]
color_scheme_path=$CONFIG_DIR/qt6ct/colors/hyprintosh.conf
custom_palette=true
icon_theme=Papirus-Dark
standard_dialogs=xdgdesktopportal
style=Fusion

[Fonts]
fixed="JetBrainsMono Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
general="Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
EOF
        log "Seeded dark qt6ct config at $qt6ct_conf."
    fi

    if command -v gsettings &>/dev/null && gsettings list-schemas 2>/dev/null | grep -qx 'org.gnome.desktop.interface'; then
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface cursor-theme 'breeze_cursors' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface font-name 'Inter 10' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10' 2>/dev/null || true
        log "Applied GTK/portal dark theme defaults via gsettings."
    fi
}

# ── 4. Systemd user services ────────────────────
enable_services() {
    if ! command -v systemctl &>/dev/null || ! systemctl --user show-environment &>/dev/null; then
        warn "No active systemd user session — skipping user service setup."
        return 0
    fi

    systemctl --user daemon-reload 2>/dev/null || true

    local svc
    for svc in pipewire pipewire-pulse wireplumber; do
        systemctl --user cat "${svc}.service" &>/dev/null || continue
        if [[ "$SYNC_MODE" == true ]] && systemctl --user is-enabled --quiet "${svc}.service" 2>/dev/null \
            && systemctl --user is-active --quiet "${svc}.service" 2>/dev/null; then continue; fi
        systemctl --user enable --now "${svc}.service" 2>/dev/null \
            && log "Enabled & started ${svc}.service" \
            || warn "Could not enable/start ${svc}.service — check: systemctl --user status ${svc}"
    done

    for svc in hyprpolkitagent hypridle hyprpaper hyprsunset; do
        systemctl --user cat "${svc}.service" &>/dev/null || continue
        if [[ "$SYNC_MODE" == true ]] && systemctl --user is-enabled --quiet "${svc}.service" 2>/dev/null; then continue; fi
        systemctl --user enable "${svc}.service" 2>/dev/null \
            && log "Enabled ${svc}.service (activated on next login)" \
            || warn "Could not enable ${svc}.service — autostart fallback will handle it."
    done
}

# ── Main ────────────────────────────────────────
if [[ "$SYNC_MODE" == false ]]; then
    echo -e "${PURPLE}"
    echo "╔════════════════════════════════════════════════╗"
    echo "║         Hyprintosh Setup                       ║"
    echo "║   Hyprland v0.57.2+ Lua + Native Hypr Stack    ║"
    echo "╚════════════════════════════════════════════════╝"
    echo -e "${NC}"
    if [[ "$ASSUME_YES" == false ]]; then
        echo -e "${CYAN}This script will install dependencies, deploy Hyprintosh dotfiles, and enable user services.${NC}"
        read -rp "Continue? (y/N): " confirm
        [[ "$confirm" =~ ^[Yy]$ ]] || { echo "Setup cancelled."; exit 0; }
    fi
fi

if [[ "$NO_DEPS" == false ]]; then install_dependencies; fi

if [[ "$DEPS_ONLY" == true ]]; then
    log "Dependencies installed! Next: run ./setup-hyprland.sh --no-deps to deploy configs."
    exit 0
fi

mkdir -p "$CONFIG_DIR/hypr/wallpapers" "$CONFIG_DIR/waybar" "$CONFIG_DIR/nwg-dock-hyprland" \
    "$CONFIG_DIR/rofi" "$CONFIG_DIR/swaync" "$CONFIG_DIR/alacritty" \
    "$CONFIG_DIR/gtk-3.0" "$CONFIG_DIR/gtk-4.0" "$CONFIG_DIR/qt6ct/colors" \
    "$HOME/Pictures/Screenshots" "$STATE_DIR"

DEPLOY_MODE="$(resolve_deploy_mode)"
migrate_legacy
if [[ "$DEPLOY_MODE" == "copy" ]]; then deploy_copy; else deploy_stow; fi
printf '%s\n' "$DEPLOY_MODE" > "$MODE_FILE"
ensure_executable_scripts
deploy_dock_entries
configure_theming
enable_services

if (( BACKED_UP == 1 )); then warn "Previous conflicting/legacy files backed up to: $BACKUP_DIR"; fi

if [[ "$SYNC_MODE" == false ]]; then
    echo ""
    log "Setup complete! (deploy mode: $DEPLOY_MODE)"
    echo -e "\n${BLUE}Next steps:${NC}"
    echo "  1. (Optional) Put a wallpaper at: ~/.config/hypr/wallpapers/wallpaper.jpg"
    echo "  2. (Optional) Copy ~/.config/hypr/custom.lua.example → ~/.config/hypr/custom.lua"
    echo "  3. Log out and choose 'Hyprland' in your display manager, or run: start-hyprland"
    echo "  4. Pull future updates anytime with: ./update.sh"
    echo -e "\n${CYAN}Quick tips:${NC}"
    echo "  Super + Return / Q / D / E  → Terminal / Close / Spotlight / Files"
    echo "  Super + B / W / N / Ctrl+L  → Dock / Menu Bar / Control Center / Lock"
    echo "  Super + V / S / C           → Clipboard / Screenshot / Color Picker"
    echo "  Super + Shift + G / R / F1  → Gamemode / Reload / Keybind cheatsheet"
fi
