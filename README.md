# Hyprintosh

**Listen close, friend — you just walked into the cleanest Hyprland v0.57.2+ (Lua) operation on the block.** It's got that slick macOS 27 Golden Gate *Liquid Glass* sheen, a razor-sharp tiling crew underneath, native `start-hyprland` muscle keeping the peace, and universal GPU smarts for Intel, AMD, and NVIDIA. Around here, we don't tolerate bloat, we don't wake sleeping dGPUs, and we definitely don't overwrite a guy's `custom.lua`. *Capisce?*

![Hyprintosh Preview](https://github.com/jf0rster/Hyprintosh/blob/main/screenshots/desktop.png)

## ✨ What the Family Delivers

- **Four tight Lua modules — no dead weight**: `hyprland.lua` calls the shots through `modules/{system,appearance,rules,keybinds}.lua`, plus your private, gitignored `custom.lua` ledger. Zero redundant upstream defaults cluttering up the joint.
- **Native `start-hyprland` boss**: Runs the official crash-watchdog and safe-mode launcher with Hyprland's built-in `hyprland-session.target` systemd hookup. No middlemen, no UWSM baggage.
- **Universal GPU protection (Intel `i915`/`xe`, AMD `amdgpu`, NVIDIA & hybrid PRIME laptops)**: Pure-sysfs `boot_vga` checks handle the hardware without ever calling `lspci` and waking up a sleeping dGPU. Setup installs the right VA-API and Vulkan drivers automatically.
- **Whole Hypr crew dressed in the same tailored suit**: `~/.config/hypr/hyprtoolkit.conf` dresses `hyprpwcenter`, `hyprpolkitagent`, `hyprshutdown`, and `hyprland-guiutils` in macOS 27 Liquid Glass with Apple Blue (`#0A84FF`) and `Inter` typography — right alongside `hyprlock` (frosted screenshot + `compositor_fade`), `hypridle`, `hyprpaper`, `hyprsunset`, and `hyprpicker`.
- **macOS 27 Golden Gate polish**: `acrylic` blur variant, `rounding = 14` squircle corners (`rounding_power = 3`), frosted 1px glass rims with a subtle `#0A84FF` tint, deeper soft shadows, spring animations, opaque rules for browsers/video/fullscreen, fullscreen `video`/`game` VRR (`vrr = 3`), and a pure-Lua **Gamemode** switch (`Super + Shift + G`) when it's time to drop the flash and move fast.
- **Waybar 0.16 top menu bar — stripped clean**: A slim 30px translucent Liquid Glass bar with hover-only pills, the Arch Linux power menu icon (``) on the left, bold active app name (`hyprland/window`), workspace dots, MPRIS media, monochrome icon-only tray/audio/network/battery, Keep Awake coffee cup, Spotlight (``), Control Center (`󰕮`), and the crisp date & time clock. Pending Arch updates run straight off official `pacman-contrib` (`checkupdates`) — hidden when clean, click-to-upgrade in Alacritty when updates roll in. Click Wi-Fi for a Spotlight-styled Rofi network picker (`nmcli`) — no ugly `nmtui` screen ruining the mood, and zero CPU/RAM/Temp clutter.
- **Auto-hide left app dock (`nwg-dock-hyprland`)**: Floats on the left edge as a frosted vertical capsule (`Super + B` to toggle) without shrinking your tiled territory. Comes pre-wired with the Rofi launcher button, core app pins (`Dolphin`, `Alacritty`, `Audio`), and handy **Home**, **Downloads**, and **Trash** shortcuts via clean `.desktop` files.
- **Control Center (`SwayNC`) & Spotlight (`Rofi`)**: Native Wayland Rofi serves as the single unified Spotlight card (apps, window switcher, clipboard, power menu, Wi-Fi picker, keybind cheatsheet), while SwayNC handles Do Not Disturb, per-app volume, and a universal `brightnessctl` slider across Intel, AMD, and desktop rigs.
- **Head-to-toe dark Liquid Glass theming (pure Arch `extra`)**: `Alacritty` ships translucent (`opacity = 0.84`) with `JetBrainsMono Nerd Font` and Apple semantic colors; GTK3/GTK4 get `adw-gtk3-dark`, `Papirus-Dark` icons, `breeze_cursors`, and `Inter 10` out of the box; and `dolphin` keeps its KDE tabs and split view dressed in a custom dark 22-role `qt6ct` palette (`hyprintosh.conf`).
- **Locked doors, tight perimeter**: `ecosystem.enforce_permissions = true` keeps explicit screencopy allowlists for `grim`, `xdg-desktop-portal-hyprland`, `hyprlock`, and `hyprpicker`, while `no_screen_share = true` keeps password managers and polkit prompts out of view.
- **Every trick in the briefcase**: `grim` + `slurp` + `satty` screenshots (`region`, `window`, `full`), `cliphist` text/image history plus `wl-clip-persist --clipboard regular` (so copied stuff doesn't vanish when you close a window), 3-finger swipe and pinch zoom gestures, and a searchable `Super + F1` / `Super + /` keybind cheatsheet so nobody forgets the house rules.

## ⌨️ House Rules (Keybindings)

Memorize 'em or pull up the cheat sheet with `Super + F1`. Either way, they never lie.

| Keybinding | Action |
| :--- | :--- |
| `Super + Return` | Open terminal (`alacritty`) |
| `Super + Q` | Close active window |
| `Super + Shift + M` | Exit Hyprland gracefully (`hyprshutdown`) |
| `Super + E` | Open file manager (`dolphin`) |
| `Super + D` | Open Spotlight app launcher (`rofi`) |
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
| `Super + N` / `Super + Shift + N` | Toggle Control Center (SwayNC) / Do Not Disturb |
| `Super + W` | Toggle Waybar menu bar |
| `Super + B` | Toggle left app dock (`nwg-dock-hyprland`) |
| `Super + Ctrl + L` | Lock screen (`hyprlock`) |
| `Super + Shift + G` | Toggle Gamemode (disable/restore effects & gaps) |
| `Super + Shift + R` | Reload Hyprland config |
| `Super + F1` or `Super + /` | Searchable keybind cheatsheet (works on DE & US layouts) |
| Media / Brightness keys | Volume, mute, mic mute, brightness, MPRIS playback |

## 🎨 Tailoring the Suit (Customization)

- **Don't touch the main ledger — use `custom.lua`**: Copy `~/.config/hypr/custom.lua.example` to `~/.config/hypr/custom.lua` to override `kb_layout` (default: `"de"`), multi-monitor layouts, `decoration.wobble.enabled = true`, `decoration.blur.variant = "kawase"` (lighter on iGPU batteries), opt-in `render.direct_scanout = 2`, or personal keybinds (`custom.lua` is gitignored, so updates never touch it).
- **Dock pins & folder shortcuts**: Right-click any icon in the left dock to pin/unpin, or edit `~/.cache/nwg-dock-pinned`. Setup only seeds that file once if it doesn't exist — your pinned lineup is sacred. Want to retire the dock? Remove the `dock.sh start` line in `~/.config/hypr/modules/system.lua` or run `pkill -x nwg-dock-hyprland`.
- **Wallpaper**: Drop your favorite shot at `~/.config/hypr/wallpapers/wallpaper.jpg` (or point `~/.config/hypr/hyprpaper.conf` somewhere else). `hyprlock` uses a frosted screenshot backdrop, so it stays classy even before you pick a wallpaper.
- **Liquid Glass palette & app theming**: Fine-tune native Hypr apps in `~/.config/hypr/hyprtoolkit.conf`, the top menu bar in `~/.config/waybar/style.css`, the dock in `~/.config/nwg-dock-hyprland/style.css`, Spotlight in `~/.config/rofi/theme.rasi`, Control Center in `~/.config/swaync/style.css`, terminal in `~/.config/alacritty/alacritty.toml`, GTK3/GTK4 in `~/.config/gtk-{3.0,4.0}/settings.ini`, and Qt6/Dolphin in `~/.config/qt6ct/colors/hyprintosh.conf` (setup only seeds `~/.config/qt6ct/qt6ct.conf` once if it doesn't exist).
- **Night light schedule**: Adjust hours and color warmth in `~/.config/hypr/hyprsunset.conf`.

## 🛠️ The Crew (42 Official Arch Packages — `core`/`extra`, Zero AUR)

All legitimate business — 42 straight from Arch's official `core` and `extra` repos, zero AUR required:

- **Core Hyprland**: `hyprland`, `hyprland-guiutils`, `hypridle`, `hyprlock`, `hyprpaper`, `hyprpolkitagent`, `hyprsunset`, `hyprpicker`, `hyprshutdown`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`
- **Menu Bar, Dock, Spotlight & Control Center**: `waybar`, `nwg-dock-hyprland`, `rofi` (native Wayland v2.x), `swaync`, `libnotify`
- **Audio & Media**: `pipewire`, `pipewire-pulse`, `wireplumber`, `hyprpwcenter`, `ttf-material-symbols-variable`, `playerctl`
- **Clipboard, Updates & Screenshots**: `cliphist`, `wl-clipboard`, `wl-clip-persist`, `grim`, `slurp`, `satty`, `jq`, `pacman-contrib`, `fakeroot`
- **Tools, Fonts & Theming**: `brightnessctl`, `alacritty`, `dolphin`, `inter-font`, `ttf-jetbrains-mono-nerd`, `adw-gtk-theme`, `papirus-icon-theme`, `breeze-cursors`, `nwg-look`, `qt6ct`, `stow`
- **Auto-detected GPU accel (`extra`)**: `intel-media-driver` + `vulkan-intel` (Intel), `vulkan-radeon` (AMD; `mesa` already provides AMD VA-API), `libva-nvidia-driver` (NVIDIA primary display when `nvidia-utils` is installed)

## 🚀 Moving Into the Neighborhood (Quick Installation)

### What You Need Before the Sit-Down
- A fresh or minimal **Arch Linux** or **CachyOS** box
- `git` (and `nvidia-open`/`nvidia-utils` per the [Arch Wiki](https://wiki.archlinux.org/title/NVIDIA) if you're packing NVIDIA hardware)

### Make the Offer
```bash
git clone https://github.com/jf0rster/Hyprintosh.git ~/Hyprintosh
cd ~/Hyprintosh
./setup-hyprland.sh
```

Handy flags when you know exactly what you want:
- `./setup-hyprland.sh --deps-only` — install Arch & GPU packages only
- `./setup-hyprland.sh --no-deps` — deploy configs, dock `.desktop` entries, & enable services only
- `./setup-hyprland.sh --copy` — copy configs into `~/.config` instead of GNU Stow symlinks

When the crew finishes setting up, log out and pick **Hyprland** in your display manager — or kick open the door straight from a TTY:

```bash
start-hyprland
```

## 🔄 Keeping the Operation Current

Whenever word comes down from GitHub, run one command from the repo folder:

```bash
./update.sh
```

`update.sh` checks for dirty hands in the working tree, shows you the incoming commits and diff, pulls cleanly with `git pull --ff-only`, installs any newly required packages (skipping `sudo` when everything's already accounted for), re-syncs Stow symlinks or copied files, wipes deleted upstream leftovers, leaves `~/.config/hypr/custom.lua`, `~/.config/hypr/wallpapers/`, `~/.cache/nwg-dock-pinned`, and `~/.config/qt6ct/qt6ct.conf` completely untouched, and safely reloads Hyprland, Waybar, `nwg-dock-hyprland`, SwayNC, and changed Hypr daemons inside a live session.

Extra options:
- `./update.sh --stash` — stash your local repo edits before pulling and put 'em right back afterward
- `./update.sh --upgrade` — run a full `pacman -Syu` system upgrade while you're at it

## 🤝 Want to Join the Family?

Good help is always welcome — humans and **AI coding agents** both get a fair seat at the table as long as the work is clean, lean, and follows the house standards.

- Humans: read [`.github/CONTRIBUTING.md`](.github/CONTRIBUTING.md) before opening a PR.
- AI coding agents: read [`AGENTS.md`](AGENTS.md) first — no exceptions, no freelancing, check the live Hyprland Wiki before touching a single line.

*Now go enjoy your desktop. And remember — keep it smooth, keep it minimal, and leave the neon borders at the door.*
