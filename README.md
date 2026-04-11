# Hyprintosh

**A minimal, performant, and clean Hyprland + Waybar setup** — designed for speed, simplicity, and daily use.

![Hyprintosh Preview](https://github.com/jf0rster/Hyprintosh/blob/main/screenshots/desktop.png)  

## ✨ Features

- Extremely lightweight and fast
- Clean Waybar with essential modules
- hyprpaper for wallpapers
- hyprlock + hypridle for security and power management
- wofi launcher + dunst notifications
- Full clipboard history with cliphist
- Proper xdg-desktop-portal support
- JetBrainsMono Nerd Font included in dependencies
- Modular Hyprland config (ready for easy extension)

Perfect for users who want a beautiful yet distraction-free Hyprland experience without bloat.

## ⚙️ Keybindings (excerpt)

|Keybinding|Action|
|---|---|
|Super + Enter|Open terminal|
|Super + Q|Close window|
|Super + D|Open wofi launcher|
|Super + S|Screenshot (region)|
|Super + V|Clipboard history|
|Super + Shift + R|Reload Hyprland|

## 🎨 Customization

Edit colors and styles in ~/.config/waybar/style.css
Add your wallpapers to ~/.config/hypr/wallpapers/ and update hyprpaper.conf
Modular Hyprland config allows easy sourcing of additional files

## 🛠️ Dependencies (installed automatically)

Core: hyprland, waybar, hyprpaper, hyprlock, hypridle
Utils: wofi, dunst, wl-clipboard, cliphist, brightnessctl, pipewire + wireplumber, slurp, grim (for screenshots)
Fonts & Theming: ttf-jetbrains-mono-nerd, nwg-look

## 🚀 Quick Installation

### Prerequisites
- A fresh or minimal **Arch Linux** installation (or Arch-based distro)
- `git` and `curl` installed

### One-command install (recommended)

```bash
git clone https://github.com/jf0rster/Hyprintosh.git ~/Hyprintosh
cd ~/Hyprintosh
chmod +x setup-hyprland.sh
./setup-hyprland.sh


## Contributing

Contributions from humans and **AI agents** are warmly welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for details. Feel free to open PRs for optimizations, cleanups, or improvements.
