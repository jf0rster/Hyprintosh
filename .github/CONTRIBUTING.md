# Contributing to Hyprintosh

Thank you for helping improve **Hyprintosh** — a minimal, native Hyprland v0.57.2+ (Lua) desktop pairing macOS 27 Liquid Glass aesthetics with Arch `extra` simplicity and universal Intel/AMD/NVIDIA GPU support.

Contributions from both **humans** and **AI coding agents** are explicitly welcome. We judge pull requests on clarity, correctness, restraint, and adherence to repository standards.

## AI Coding Agents

Before making any edits, **read [`AGENTS.md`](../AGENTS.md) in full**. It contains mandatory rules covering:
- Checking the live [Hyprland Wiki](https://wiki.hypr.land/) and current Arch `extra` releases before changing configs or flags.
- Staying on Hyprland v0.57.2+ Lua (`hl.*`) — no legacy `.conf` Hyprland files, `windowrulev2`, or UWSM.
- Avoiding redundant upstream defaults and keeping the native Hypr ecosystem lean.
- Pure-sysfs GPU detection (never `lspci`), universal `brightnessctl` usage, and preserving user state (`custom.lua`, `wallpapers/`, `nwg-dock-pinned`).
- Maintaining macOS 27 Liquid Glass visual cohesion and keeping `setup-hyprland.sh`, `update.sh`, and `README.md` synchronized.

When opening a PR, mentioning which AI agent or tool assisted is optional but appreciated.

## How to Contribute

1. **Fork** the repository and create a focused branch from `main` (e.g., `git checkout -b fix/waybar-hover-pill`).
2. **Check upstream first** if touching Hyprland, Waybar, `nwg-dock-hyprland`, SwayNC, Rofi, or companion `hypr*.conf` files:
   - [Hyprland Wiki](https://wiki.hypr.land/)
   - Arch `extra` package versions, man pages, and defaults.
3. **Keep changes minimal and cohesive**:
   - Do not set options that already match upstream defaults.
   - Stick to official Arch repos (`core`/`extra`) — Hyprintosh has zero AUR dependencies. Do not add AUR packages without explicit maintainer justification.
   - Preserve user-owned files (`~/.config/hypr/custom.lua`, `~/.config/hypr/wallpapers/`, `~/.cache/nwg-dock-pinned`, `~/.config/qt6ct/qt6ct.conf`).
   - Keep every `hl.bind` annotated with `description` so the live keybind cheatsheet stays accurate.
   - Update `setup-hyprland.sh`, `update.sh`, and `README.md` whenever packages, files, scripts, or keybindings change.
4. **Verify your changes** before opening the PR:
   - Lua syntax: `luac -p .config/hypr/hyprland.lua .config/hypr/modules/*.lua`
   - Shell syntax & lint: `bash -n` and `shellcheck` on `setup-hyprland.sh`, `update.sh`, `.config/hypr/scripts/*.sh`, `.config/waybar/scripts/*.sh`, and `.config/nwg-dock-hyprland/dock.sh`
   - Executable permissions: ensure all 8 `.sh` scripts stay mode `100755` in git
   - Config validity: check `.config/swaync/config.json` with `jq empty`, `.config/waybar/config.jsonc` after stripping `//` comments, `.config/alacritty/alacritty.toml` (TOML), and GTK/Qt `.ini`/`.conf` files
   - GPU/setup checks: `./setup-hyprland.sh --help` and `./setup-hyprland.sh --print-gpu-pkgs`
   - Live session (on Arch/CachyOS): run `hyprctl reload && hyprctl configerrors` and test Waybar, `nwg-dock-hyprland`, SwayNC, Rofi, Alacritty, and Dolphin visually
5. **Use conventional commit messages** (e.g., `feat: ...`, `fix: ...`, `perf: ...`, `docs: ...`, `refactor: ...`).
6. **Open a pull request** summarizing:
   - What problem the change solves
   - Why this approach is minimal and aligned with upstream Hyprland / Arch `extra`
   - Any hardware (Intel/AMD/NVIDIA/hybrid PRIME), Waybar, or dock compatibility impact
   - Which verification commands you ran (and any you could not run)

## Good PRs

- Fixes verified against the current Hyprland Wiki or upstream package releases.
- Cleanups that remove redundant defaults, dead config lines, or unnecessary forks.
- Focused improvements to macOS 27 Liquid Glass polish across Waybar, `nwg-dock-hyprland`, SwayNC, Rofi, `hyprtoolkit.conf`, or `hyprlock.conf`.
- GPU compatibility, hybrid PRIME safety, multi-monitor, or HiDPI improvements.
- Safer idempotent logic in `setup-hyprland.sh` or `update.sh`.

## What May Be Closed Without Merging

- Large, unrelated feature dumps or heavy desktop-shell rewrites.
- Changes that reintroduce legacy `.conf` Hyprland configs, deprecated `windowrulev2`, UWSM, or `lspci`-based GPU checks.
- Unnecessary AUR dependencies or redundant upstream defaults.
- Edits that overwrite user-owned state (`custom.lua`, `wallpapers/`, `nwg-dock-pinned`).
- PRs with broken syntax, non-executable scripts, no description, or mismatched docs.

## Questions or Ideas?

Open an issue first if you are unsure whether a change fits Hyprintosh's design direction. Thanks for keeping the desktop fast, clean, and sharp!
