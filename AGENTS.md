# AGENTS.md — AI Coding Agent Guidelines for Hyprintosh

This file defines mandatory engineering rules for AI coding agents working in this repository. Keep all code, configs, and technical documentation minimal, accurate, and aligned with current upstream Hyprland and Arch Linux practices.

## Repository Map

| Path | Responsibility |
| :--- | :--- |
| `.config/hypr/hyprland.lua` | Entry point; loads the 4 modules + optional gitignored `custom.lua` |
| `.config/hypr/modules/system.lua` | App vars, `ecosystem.enforce_permissions`, `hl.permission`, sysfs GPU detection, env vars (`breeze_cursors`), monitor default, autostart (`cliphist`, `wl-clip-persist --clipboard regular`, dock) |
| `.config/hypr/modules/appearance.lua` | Minimal non-default `general`, `dwindle`, `misc`, `xwayland`, `decoration` (acrylic blur, squircle rounding), `input`, curves, springs, gestures |
| `.config/hypr/modules/rules.lua` | `hl.window_rule` and `hl.layer_rule` (opaque media/browsers/fullscreen, PiP, dialogs, privacy, blur rules) |
| `.config/hypr/modules/keybinds.lua` | All `hl.bind` entries (each with `description` for the live Rofi cheatsheet) + pure-Lua Gamemode toggle |
| `.config/hypr/custom.lua.example` | Documented template for machine-local gitignored `~/.config/hypr/custom.lua` overrides |
| `.config/hypr/hypr*.conf` | Companion Hypr ecosystem configs: `hyprtoolkit.conf`, `hyprlock.conf`, `hypridle.conf`, `hyprpaper.conf`, `hyprsunset.conf` |
| `.config/hypr/scripts/` | `screenshot.sh`, `keybinds_cheatsheet.sh` |
| `.config/waybar/` | `config.jsonc`, `style.css` (minimal macOS 27 Golden Gate Liquid Glass menu bar), `scripts/power_menu.sh`, `scripts/wifi_menu.sh`, `scripts/check_updates.sh` |
| `.config/nwg-dock-hyprland/` | `dock.sh` (auto-hide left dock + Home/Downloads/Trash helpers) and `style.css` |
| `.config/swaync/` | `config.json` and `style.css` — macOS 27 Control Center (DND, volume, universal `brightnessctl` slider, MPRIS, notifications) |
| `.config/rofi/` | `config.rasi` and `theme.rasi` — Spotlight-style Liquid Glass launcher & unified menu engine |
| `.config/alacritty/alacritty.toml` | Minimal Liquid Glass Alacritty v0.17 config (`opacity = 0.84`, `JetBrainsMono Nerd Font`, macOS palette) |
| `.config/gtk-{3.0,4.0}/settings.ini` | Dark `adw-gtk3-dark`, `Papirus-Dark` icons, `breeze_cursors`, `Inter 10` UI font |
| `.config/qt6ct/colors/hyprintosh.conf` | Dark 22-role Qt 6.6+ Liquid Glass + Apple Blue color palette for `dolphin` and Qt6 apps |
| `setup-hyprland.sh` | Single source of truth for official Arch packages (42: `core`/`extra`, zero AUR), sysfs GPU packages, legacy migration, Stow/copy deploy, dock `.desktop` entries & pin seeding, `qt6ct.conf` seeding & `gsettings` dark defaults, systemd user services |
| `update.sh` | Safe fast-forward updater invoking `setup-hyprland.sh --sync` and reloading changed live-session components |

## Mandatory Rules

### 1. Verify Against the Live Hyprland Wiki & Upstream Releases
- Before modifying Hyprland config keys, Lua API calls, dispatchers, window/layer rules, animations, or companion `hypr*.conf` files, **check the live [Hyprland Wiki](https://wiki.hypr.land/)** and current Arch `core`/`extra` package versions.
- Stay strictly on **Hyprland v0.57.2+ Lua configuration (`hl.*`)**:
  - Do **not** reintroduce legacy `.conf` Hyprland configs (`hyprland.conf`, `monitors.conf`, etc.).
  - Do **not** use deprecated directives such as `windowrulev2`, legacy dispatcher strings outside `hyprctl dispatch 'hl.dsp.*'`, or `uwsm` wrappers (use native `start-hyprland` and Hyprland's built-in `hyprland-session.target`).
- Always verify CLI flags, CSS selectors, JSON/TOML/INI schemas, and `.desktop` filenames against upstream documentation or source before writing them.

### 2. Minimalism & Zero Redundant Defaults
- **Never set options that already equal upstream defaults** unless explicitly overriding a behavior or documenting why a non-default is needed.
- Keep Hyprland config consolidated in `hyprland.lua` + the 4 modules (`system.lua`, `appearance.lua`, `rules.lua`, `keybinds.lua`). Do not fragment config back into 10+ tiny files.
- Keep every `hl.bind` annotated with a concise `description` so `.config/hypr/scripts/keybinds_cheatsheet.sh` stays automatically accurate.
- Avoid speculative bloat, unused scripts, extra daemons, or unrequested framework migrations.

### 3. Native Hypr Ecosystem & Official Arch Repos (`core`/`extra`, Zero AUR)
- Prefer official Hyprland tools over third-party replacements: `start-hyprland`, `hyprtoolkit.conf`, `hyprlock`, `hypridle`, `hyprpaper`, `hyprsunset`, `hyprpicker`, `hyprshutdown`, `hyprpwcenter`, `hyprpolkitagent`, `hyprland-guiutils`.
- Target **42 official Arch `core`/`extra` packages and zero AUR dependencies**. Do not introduce AUR dependencies or require `yay`/`paru` without explicit maintainer approval.
- Keep `wl-clip-persist --clipboard regular` (never `--clipboard both`, which causes unwanted primary-selection side effects in GTK apps).

### 4. Universal GPU & Hardware Safety
- Support **Intel (`i915`/`xe`), AMD (`amdgpu`), NVIDIA, and hybrid PRIME laptops** cleanly:
  - Always use **pure-sysfs `boot_vga` detection** (see `system.lua` and `setup-hyprland.sh`).
  - **Never invoke `lspci`** in startup or setup paths — it wakes suspended dGPUs on hybrid laptops.
  - **Never set NVIDIA GLX/VA-API env vars** (`__GLX_VENDOR_LIBRARY_NAME`, `LIBVA_DRIVER_NAME`, `NVD_BACKEND`) unconditionally; gate them strictly on NVIDIA driving the primary display (`boot_vga == 1` or NVIDIA-only).
  - **Never hardcode backlight devices** such as `intel_backlight`; use `brightnessctl` so Intel, AMD (`amdgpu_bl*`), and desktops without backlights work safely without errors.

### 5. macOS 27 Liquid Glass Visual Consistency
- Keep all UI surfaces visually cohesive around translucent Liquid Glass, frosted rims, Apple Blue (`#0A84FF`), Apple semantic colors (`#30D158`, `#FFD60A`, `#FF453A`), and the `Inter` / `SF Pro` UI font stack with `JetBrainsMono Nerd Font` monospace fallback:
  - Hyprland borders (`border_size = 1`, frosted rim + subtle `#0A84FF` tint), `rounding = 14`, `rounding_power = 3`, `acrylic` blur.
  - Waybar: slim 30px top bar, transparent items with hover-only pills, Arch logo power menu on left, bold active app name (`hyprland/window`), workspace dots, icon-only status items, Spotlight, Control Center, date/time clock. Do not re-add CPU/RAM/Temp inline widgets or revert Wi-Fi to `nmtui`.
  - `nwg-dock-hyprland`: floating frosted vertical capsule on left edge (`-d` auto-hide), Rofi launcher button, Home/Downloads/Trash helpers.
  - SwayNC: translucent Control Center with DND, `volume`, universal `slider#brightness`, `mpris`, and `notifications`.
  - Rofi: single unified Spotlight-style glass card with Apple Blue selected row (apps, windows, clipboard, power menu, Wi-Fi picker, cheatsheet).
  - Alacritty, GTK3/4 (`adw-gtk3-dark` + `Papirus-Dark` + `breeze_cursors`), Qt6 (`hyprintosh.conf`), `hyprtoolkit.conf`, & `hyprlock.conf`: aligned dark surfaces, rounding, Apple Blue accent, and `Inter` / `JetBrainsMono Nerd Font`.
- Preserve the **Waybar 0.16 hover workaround (`#5460`)**: every `#custom-<name>:hover` rule must also include `*:hover > #custom-<name>`.

### 6. Single Source of Truth, Tool Quirks & User Data Preservation
- Whenever packages, config files, directories, or scripts change, update **all** affected places together:
  - `setup-hyprland.sh` (`PACKAGES`, `prune_dangling_symlinks`, `mkdir -p`, `ensure_executable_scripts`, `is_preserved_user_path`, `migrate_legacy`, quick tips).
  - `update.sh` (live-session reload logic when a component's config changes).
  - `README.md` (package counts, keybindings table, feature summary, customization notes).
- **Never overwrite user-owned state**:
  - `~/.config/hypr/custom.lua`
  - `~/.config/hypr/wallpapers/`
  - `~/.cache/nwg-dock-pinned` (seed only when the file does not exist!)
  - `~/.config/qt6ct/qt6ct.conf` (seed only when the file does not exist!)
- Respect **`nwg-dock-hyprland` implementation constraints**:
  - Its `Exec=` parser splits on spaces (`strings.Split(command, " ")`), so desktop entries used by the dock must have no quoted arguments or shell pipelines/operators in `Exec=`.
  - Its layer-shell namespaces are `nwg-dock` (dock window) and `hotspot` (invisible hover strip) — blur rules must match `^nwg-dock$` only, never `^hotspot$`.
- Respect **`qt6ct` `color_scheme_path` constraint**:
  - `qt6ct` resolves `color_scheme_path` literally via `QSettings` with **no `~` expansion**. Do not commit `.config/qt6ct/qt6ct.conf` with `~/...`; let `setup-hyprland.sh` seed it with the resolved `$CONFIG_DIR/qt6ct/colors/hyprintosh.conf` path.
- Remember Stow behavior: `.config/` is stowed with `--no-folding`, and `custom.lua` / `wallpapers` are ignored.

### 7. Security Hardening
- Keep `ecosystem.enforce_permissions = true` in `system.lua` with explicit screencopy allowlists (`grim`, `xdg-desktop-portal-hyprland`, `hyprlock`, `hyprpicker`) and plugin restrictions (`hyprpm` ask, `hyprctl` deny).
- Keep `no_screen_share = true` for password managers and `hyprpolkitagent`.
- Never embed tokens, secrets, or hardcoded user-specific paths in committed configs or scripts.

## Pre-PR Verification Checklist

Run these checks before committing or opening a PR:

1. **Lua syntax** (on a system with Lua installed):
   ```bash
   luac -p .config/hypr/hyprland.lua .config/hypr/modules/*.lua
   ```
2. **Shell syntax & lint**:
   ```bash
   bash -n setup-hyprland.sh update.sh .config/hypr/scripts/*.sh .config/waybar/scripts/*.sh .config/nwg-dock-hyprland/dock.sh
   shellcheck setup-hyprland.sh update.sh .config/hypr/scripts/*.sh .config/waybar/scripts/*.sh .config/nwg-dock-hyprland/dock.sh
   ```
3. **Executable permissions** (all 8 must be mode `100755` in git index):
   - `setup-hyprland.sh`
   - `update.sh`
   - `.config/hypr/scripts/keybinds_cheatsheet.sh`
   - `.config/hypr/scripts/screenshot.sh`
   - `.config/waybar/scripts/power_menu.sh`
   - `.config/waybar/scripts/wifi_menu.sh`
   - `.config/waybar/scripts/check_updates.sh`
   - `.config/nwg-dock-hyprland/dock.sh`
4. **Config validity**:
   - `.config/waybar/config.jsonc` parses cleanly after stripping `//` comments.
   - `.config/swaync/config.json` passes `jq empty`.
   - `.config/alacritty/alacritty.toml` parses cleanly with `tomllib`.
   - `.config/gtk-3.0/settings.ini`, `.config/gtk-4.0/settings.ini`, and `.config/qt6ct/colors/hyprintosh.conf` parse cleanly with `configparser` (22 `#AARRGGBB` roles per group in `hyprintosh.conf`).
5. **GPU detection & setup sanity**:
   - `./setup-hyprland.sh --help` exits 0.
   - `./setup-hyprland.sh --print-gpu-pkgs` works with mock `SYSFS_PCI_DIR` fixtures for Intel, AMD, NVIDIA primary, and hybrid PRIME laptops.
6. **Live Hyprland validation** (when running on Arch/CachyOS):
   ```bash
   hyprctl reload && hyprctl configerrors
   ```
7. **Docs & consistency**:
   - Confirm no stale references to `uwsm`, legacy `.conf` Hyprland configs, removed Waybar modules (`cpu`/`memory`/`temperature`), `nmtui`, `waybar-updates` (or `yay`/`paru` as required prerequisites), or old neon accents (`#33ccff`/`#00ff99`).
   - Confirm `README.md` matches actual keybinds, flags, and package counts.
   - Use conventional commits (`feat:`, `fix:`, `perf:`, `docs:`, `refactor:`).
