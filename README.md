# Hyprintosh

**A minimal, fast, and native Hyprland v0.57.2+ (Lua) + Waybar setup** — pairing macOS-inspired acrylic glass visuals with native `start-hyprland` session management, unified `hyprtoolkit` theming, and universal Intel/AMD/NVIDIA GPU support.

![Hyprintosh Preview](https://github.com/jf0rster/Hyprintosh/blob/main/screenshots/desktop.png)

## ✨ Features

- **Minimal 4-module Hyprland v0.57.2+ Lua**: `hyprland.lua` loads `modules/{system,appearance,rules,keybinds}.lua` + optional gitignored `custom.lua` overrides — zero redundant upstream defaults
- **Native `start-hyprland` startup**: official crash-watchdog & safe-mode launcher with Hyprland's built-in `hyprland-session.target` systemd integration
- **Universal GPU support (Intel `i915`/`xe`, AMD `amdgpu`, NVIDIA & hybrid PRIME laptops)**: pure-sysfs `boot_vga` detection prevents breaking video decode or waking dGPUs on hybrid laptops; setup auto-installs GPU VA-API/Vulkan packages
- **Unified native Hypr ecosystem**: `~/.config/hypr/hyprtoolkit.conf` themes `hyprpwcenter`, `hyprpolkitagent`, `hyprshutdown`, and `hyprland-guiutils` alongside `hyprlock` (frosted screenshot + `compositor_fade`), `hypridle`, `hyprpaper`, `hyprsunset`, and `hyprpicker`
- **v0.57 macOS-style polish**: `acrylic` blur variant, squircle corners (`rounding_power = 3`), spring animations, opaque rules for browsers/video/fullscreen, fullscreen `video`/`game` VRR (`vrr = 3`), and a pure-Lua **Gamemode toggle** (`Super + Shift + G`)
- **Lean Arch `extra` desktop stack**: **Waybar `0.16.0`** (native Hyprland v0.57 Lua IPC), native Wayland **Rofi** (launcher, window switcher, clipboard, power menu, cheatsheet), and **SwayNC** notification center with DND history *(users seeking an all-in-one turnkey desktop shell instead of a modular native-Hyprland + Waybar stack can look at `noctalia` in Arch `extra`)*
- **Security hardening**: `ecosystem.enforce_permissions = true` with explicit screencopy allowlists for `grim`, `xdg-desktop-portal-hyprland`, `hyprlock`, and `hyprpicker`
- **Screenshots, clipboard & trackpad gestures**: `grim` + `slurp` + `satty` annotation (`region`, `window`, `full`), `cliphist` text/image history, 3-finger swipe/pinch zoom, and searchable `Super + F1` / `Super + /` keybind cheatsheet

## ⌨️ Keybindings

| Keybinding | Action |
| :--- | :--- |
| `Super + Return` | Open terminal (`alacritty`) |
| `Super + Q` | Close active window |
| `Super + Shift + M` | Exit Hyprland gracefully (`hyprshutdown`) |
| `Super + E` | Open file manager (`dolphin`) |
| `Super + D` | Open app launcher (`rofi`) |
| `Super + Tab` | Open window switcher (`rofi`) |
| `Super + Space` | Toggle floating window |
| `Super + F` / `Super + Shift + F` | Toggle fullscreen / maximize |
| `Super + P` / `Super + T` | Toggle pseudotile / split orientation |
| `Super + Shift + P` | Pin floating window |
| `Super + G` / `Super + Alt + Tab` | Toggle tabbed group / cycle group |
| `Super + H/J/K/L` or Arrows | Focus window |
| `Super + Shift + H/J/K/L` or Arrows | Move window |
| `Super + Alt + H/J/K/L` or Arrows | Resize window |
| `Super + 1–0` / `Super + Shift + 1–0` | Switch workspace / move window (1–10) |
| `Super + A` / `Super + Shift + A` | Toggle scratchpad / move window to scratchpad |
| `Super + V` | Clipboard history (`cliphist` + `rofi`) |
| `Super + S` / `Super + Ctrl + S` / `Super + Alt + S` | Screenshot region / window / full (`Print` keys also bound) |
| `Super + C` | Color picker to clipboard (`hyprpicker`) |
| `Super + N` / `Super + Shift + N` | Toggle SwayNC panel / Do Not Disturb |
| `Super + W` | Toggle Waybar |
| `Super + Ctrl + L` | Lock screen (`hyprlock`) |
| `Super + Shift + G` | Toggle Gamemode (disable/restore effects & gaps) |
| `Super + Shift + R` | Reload Hyprland config |
| `Super + F1` or `Super + /` | Searchable keybind cheatsheet (works on DE & US layouts) |
| Media / Brightness keys | Volume, mute, mic mute, brightness, MPRIS playback |

## 🎨 Customization

- **Machine-local overrides**: Copy `~/.config/hypr/custom.lua.example` to `~/.config/hypr/custom.lua` to override `kb_layout` (default: `"de"`), multi-monitor layouts, `decoration.wobble.enabled = true`, `decoration.blur.variant = "kawase"` (iGPU battery saver), opt-in `render.direct_scanout = 2`, or personal binds without git merge conflicts (`custom.lua` is gitignored).
- **Wallpaper**: Place your image at `~/.config/hypr/wallpapers/wallpaper.jpg` (or edit `~/.config/hypr/hyprpaper.conf`). `hyprlock` uses a frosted-glass screenshot backdrop so it always looks right even without a wallpaper file.
- **Colors & glass styling**: Customize native Hyprland apps in `~/.config/hypr/hyprtoolkit.conf`, Waybar in `~/.config/waybar/style.css`, Rofi in `~/.config/rofi/theme.rasi`, and SwayNC in `~/.config/swaync/style.css`.
- **Night light schedule**: Adjust times/temperature in `~/.config/hypr/hyprsunset.conf`.

## 🛠️ Dependencies (Arch `extra` + 1 optional AUR package)

- **Core Hyprland**: `hyprland`, `hyprland-guiutils`, `hypridle`, `hyprlock`, `hyprpaper`, `hyprpolkitagent`, `hyprsunset`, `hyprpicker`, `hyprshutdown`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`
- **Bar, Launcher & Notifications**: `waybar`, `rofi` (native Wayland v2.x), `swaync`, `libnotify`
- **Audio & Media**: `pipewire`, `pipewire-pulse`, `wireplumber`, `hyprpwcenter`, `ttf-material-symbols-variable`, `playerctl`
- **Clipboard & Screenshots**: `cliphist`, `wl-clipboard`, `grim`, `slurp`, `satty`, `jq`
- **Tools & Theming**: `brightnessctl`, `alacritty`, `dolphin`, `ttf-jetbrains-mono-nerd`, `nwg-look`, `qt6ct`, `stow`
- **Auto-detected GPU accel (`extra`)**: `intel-media-driver` + `vulkan-intel` (Intel), `vulkan-radeon` (AMD; `mesa` already provides AMD VA-API), `libva-nvidia-driver` (NVIDIA primary display when `nvidia-utils` is installed)
- **AUR (optional)**: `waybar-updates`

## 🚀 Quick Installation

### Prerequisites
- A fresh or minimal **Arch Linux** or **CachyOS** installation
- `git` (plus `yay` or `paru` for optional `waybar-updates`, and `nvidia-open`/`nvidia-utils` per the [Arch Wiki](https://wiki.archlinux.org/title/NVIDIA) on NVIDIA GPUs)

### Install & Deploy

```bash
git clone https://github.com/jf0rster/Hyprintosh.git ~/Hyprintosh
cd ~/Hyprintosh
./setup-hyprland.sh
```

Useful flags:
- `./setup-hyprland.sh --deps-only` — install Arch & GPU packages only
- `./setup-hyprland.sh --no-deps` — deploy configs & enable services only
- `./setup-hyprland.sh --copy` — copy configs into `~/.config` instead of GNU Stow symlinks

After setup completes, log out and select **Hyprland** in your display manager, or launch from a TTY with:

```bash
start-hyprland
```

## 🔄 Updating

Pull upstream updates safely anytime from the repo directory:

```bash
./update.sh
```

`update.sh` checks for uncommitted edits, previews incoming commits and file diffs, performs a safe fast-forward `git pull --ff-only`, installs any newly added packages (skipping `sudo` when none are missing), re-syncs Stow symlinks or copied configs while cleaning up deleted upstream files, preserves `~/.config/hypr/custom.lua` and `~/.config/hypr/wallpapers/`, and safely reloads Hyprland, Waybar, SwayNC, and changed Hypr daemons inside a live session.

Useful flags:
- `./update.sh --stash` — stash local repo modifications before pulling and restore them afterward
- `./update.sh --upgrade` — also run a full `pacman -Syu` system upgrade during the update

## Contributing

Contributions from humans and **AI agents** are warmly welcome! See [CONTRIBUTING.md](.github/CONTRIBUTING.md) for details. Feel free to open PRs for optimizations, cleanups, or improvements.
