-- ================================================
-- Hyprintosh — System, Permissions, Env & Startup
-- ================================================

local M = {
    mainMod        = "SUPER",
    terminal       = "alacritty",
    fileManager    = "dolphin",
    menu           = "rofi -show drun",
    windowSwitcher = "rofi -show window",
    clipboard      = [[cliphist list | rofi -dmenu -display-columns 2 -p "Clipboard" | cliphist decode | wl-copy]],
    dock           = "~/.config/nwg-dock-hyprland/dock.sh",
}

-- ── Security Permissions (require restart to apply) ──
hl.config({
    ecosystem = {
        enforce_permissions = true,
        no_update_news      = true,
    },
})

hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
hl.permission("/usr/(bin|local/bin)/hyprlock", "screencopy", "allow")
hl.permission("/usr/(bin|local/bin)/hyprpicker", "screencopy", "allow")
hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "ask")
hl.permission("/usr/(bin|local/bin)/hyprctl", "plugin", "deny")

-- ── Pure-Sysfs GPU Primary Detection (zero-fork) ─────
local function read_trimmed(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local val = f:read("*a")
    f:close()
    return val and val:match("^%s*(.-)%s*$")
end

local function is_nvidia_primary()
    local nvidia_boot, nvidia_count, other_count = false, 0, 0
    for i = 0, 7 do
        local dev = "/sys/class/drm/card" .. i .. "/device/"
        local vendor = read_trimmed(dev .. "vendor")
        if vendor then
            if vendor:lower() == "0x10de" then
                nvidia_count = nvidia_count + 1
                if read_trimmed(dev .. "boot_vga") == "1" then nvidia_boot = true end
            else
                other_count = other_count + 1
            end
        end
    end
    return nvidia_boot or (nvidia_count > 0 and other_count == 0)
end

-- ── Environment Variables ────────────────────────────
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "breeze_cursors")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "breeze_cursors")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")

-- Set NVIDIA GLX/VA-API vars only when NVIDIA drives the primary display
-- (avoids breaking video decode or waking dGPU on Intel/AMD + NVIDIA PRIME laptops).
if is_nvidia_primary() then
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    local va = io.open("/usr/lib/dri/nvidia_drv_video.so", "r")
    if va then
        va:close()
        hl.env("LIBVA_DRIVER_NAME", "nvidia")
        hl.env("NVD_BACKEND", "direct")
    end
end

-- ── Monitors (override per machine in custom.lua) ────
hl.monitor({ output = "" })

-- ── Autostart ────────────────────────────────────────
local function ensure_service(unit, proc, cmd)
    hl.exec_cmd(string.format(
        "systemctl --user is-active --quiet %s 2>/dev/null || pgrep -x %s >/dev/null || %s",
        unit, proc, cmd
    ))
end

hl.on("hyprland.start", function()
    hl.exec_cmd("pgrep -f 'wl-paste.*--type text.*cliphist' >/dev/null || wl-paste --type text --watch cliphist store")
    hl.exec_cmd("pgrep -f 'wl-paste.*--type image.*cliphist' >/dev/null || wl-paste --type image --watch cliphist store")
    hl.exec_cmd("pgrep -x wl-clip-persist >/dev/null || wl-clip-persist --clipboard regular")
    hl.exec_cmd("pgrep -x playerctld >/dev/null || playerctld daemon")
    hl.exec_cmd("pgrep -x swaync >/dev/null || swaync")
    hl.exec_cmd("pgrep -x waybar >/dev/null || waybar")
    hl.exec_cmd(M.dock .. " start")

    ensure_service("hyprpolkitagent.service", "hyprpolkitagent", "systemctl --user start hyprpolkitagent.service || /usr/lib/hyprpolkitagent/hyprpolkitagent")
    ensure_service("hyprpaper.service",       "hyprpaper",       "hyprpaper")
    ensure_service("hypridle.service",        "hypridle",        "hypridle")
    ensure_service("hyprsunset.service",      "hyprsunset",      "hyprsunset")
end)

return M
