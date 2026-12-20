-- ================================================
-- Hyprintosh — Keybindings & Gamemode Toggle
-- ================================================
-- All binds carry a `description` so the live Rofi cheatsheet
-- (SUPER + F1 / SUPER + slash) stays automatically in sync.

local apps = require("modules.system")
local mod  = apps.mainMod

local exit_cmd = "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown -t 'Logging out...' || hyprctl dispatch 'hl.dsp.exit()'"

-- ── Pure-Lua Gamemode / Performance Toggle ──────
local gamemode_active = false

local function toggle_gamemode()
    if gamemode_active then
        hl.notification.create({ text = "Gamemode OFF — visual polish restored", duration = 2500, icon = "info" })
        hl.dispatch(hl.dsp.reload_config())
        return
    end

    hl.config({
        animations = { enabled = false },
        decoration = { rounding = 0, inactive_opacity = 1.0, shadow = { enabled = false }, blur = { enabled = false } },
        general    = { gaps_in = 0, gaps_out = 0, border_size = 1 },
    })
    gamemode_active = true
    hl.notification.create({ text = "Gamemode ON — effects disabled for max performance", duration = 2500, icon = "info" })
end

-- ── Core Apps & Window Actions ──────────────────
hl.bind(mod .. " + Return",    hl.dsp.exec_cmd(apps.terminal),                        { description = "Open terminal" })
hl.bind(mod .. " + Q",         hl.dsp.window.close(),                                 { description = "Close active window" })
hl.bind(mod .. " + SHIFT + M", hl.dsp.exec_cmd(exit_cmd),                             { description = "Exit Hyprland gracefully" })
hl.bind(mod .. " + E",         hl.dsp.exec_cmd(apps.fileManager),                     { description = "Open file manager" })
hl.bind(mod .. " + D",         hl.dsp.exec_cmd(apps.menu),                            { description = "Open app launcher" })
hl.bind(mod .. " + Tab",       hl.dsp.exec_cmd(apps.windowSwitcher),                  { description = "Open window switcher" })
hl.bind(mod .. " + Space",     hl.dsp.window.float(),                                 { description = "Toggle floating window" })
hl.bind(mod .. " + F",         hl.dsp.window.fullscreen(),                            { description = "Toggle fullscreen" })
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }),      { description = "Toggle maximize" })
hl.bind(mod .. " + P",         hl.dsp.window.pseudo(),                                { description = "Toggle pseudotile" })
hl.bind(mod .. " + T",         hl.dsp.layout("togglesplit"),                          { description = "Toggle split orientation" })
hl.bind(mod .. " + SHIFT + P", hl.dsp.window.pin(),                                   { description = "Pin floating window" })
hl.bind(mod .. " + G",         hl.dsp.group.toggle(),                                 { description = "Toggle tabbed group" })
hl.bind(mod .. " + ALT + Tab", hl.dsp.group.next(),                                   { description = "Cycle window in group" })

-- ── Shell, Clipboard, Lock & Utilities ──────────
hl.bind(mod .. " + V",         hl.dsp.exec_cmd(apps.clipboard),                                   { description = "Clipboard history" })
hl.bind(mod .. " + CTRL + L",  hl.dsp.exec_cmd("loginctl lock-session"),                          { description = "Lock screen" })
hl.bind(mod .. " + W",         hl.dsp.exec_cmd("pkill -x waybar || waybar"),                      { description = "Toggle Waybar" })
hl.bind(mod .. " + B",         hl.dsp.exec_cmd("~/.config/nwg-dock-hyprland/dock.sh toggle"),       { description = "Toggle app dock" })
hl.bind(mod .. " + N",         hl.dsp.exec_cmd("swaync-client -t -sw"),                           { description = "Toggle notification center" })
hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -d -sw"),                           { description = "Toggle Do Not Disturb" })
hl.bind(mod .. " + C",         hl.dsp.exec_cmd("hyprpicker -a"),                                  { description = "Pick color to clipboard" })
hl.bind(mod .. " + SHIFT + R", hl.dsp.reload_config(),                                            { description = "Reload Hyprland config" })
hl.bind(mod .. " + SHIFT + G", toggle_gamemode,                                                   { description = "Toggle Gamemode (perf mode)" })
hl.bind(mod .. " + F1",        hl.dsp.exec_cmd("~/.config/hypr/scripts/keybinds_cheatsheet.sh"),  { description = "Show keybind cheatsheet" })
hl.bind(mod .. " + slash",     hl.dsp.exec_cmd("~/.config/hypr/scripts/keybinds_cheatsheet.sh"),  { description = "Show keybind cheatsheet" })

-- ── Screenshots (grim + slurp + satty) ──────────
hl.bind(mod .. " + S",        hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh region"), { description = "Screenshot (region)" })
hl.bind(mod .. " + CTRL + S", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh window"), { description = "Screenshot (active window)" })
hl.bind(mod .. " + ALT + S",  hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh full"),   { description = "Screenshot (full screen)" })
hl.bind("Print",              hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh full"),   { description = "Screenshot (full screen)" })
hl.bind("SHIFT + Print",      hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh region"), { description = "Screenshot (region)" })
hl.bind(mod .. " + Print",    hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh window"), { description = "Screenshot (active window)" })

-- ── Focus, Move & Resize (Arrows + Vim HJKL) ────
local directions = {
    { keys = { "left",  "H" }, dir = "left",  dx = -40, dy = 0 },
    { keys = { "right", "L" }, dir = "right", dx = 40,  dy = 0 },
    { keys = { "up",    "K" }, dir = "up",    dx = 0,   dy = -40 },
    { keys = { "down",  "J" }, dir = "down",  dx = 0,   dy = 40 },
}

for _, d in ipairs(directions) do
    for _, key in ipairs(d.keys) do
        hl.bind(mod .. " + " .. key,         hl.dsp.focus({ direction = d.dir }), { description = "Focus " .. d.dir })
        hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = d.dir }), { description = "Move window " .. d.dir })
        -- ALT (not CTRL) avoids colliding with SUPER + CTRL + L lock screen
        hl.bind(mod .. " + ALT + " .. key,   hl.dsp.window.resize({ x = d.dx, y = d.dy, relative = true }), { repeating = true, description = "Resize window " .. d.dir })
    end
end

-- ── Workspaces (1–10) & Scratchpad ──────────────
for i = 1, 10 do
    local key = tostring(i % 10) -- 10 maps to key 0
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }),       { description = "Switch to workspace " .. i })
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), { description = "Move window to workspace " .. i })
end

hl.bind(mod .. " + A",         hl.dsp.workspace.toggle_special("magic"),            { description = "Toggle scratchpad" })
hl.bind(mod .. " + SHIFT + A", hl.dsp.window.move({ workspace = "special:magic" }), { description = "Move window to scratchpad" })

-- ── Mouse Bindings ──────────────────────────────
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })
hl.bind(mod .. " + mouse:272",  hl.dsp.window.drag(),                { mouse = true })
hl.bind(mod .. " + mouse:273",  hl.dsp.window.resize(),              { mouse = true })

-- ── Media & Brightness Keys ─────────────────────
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true, description = "Volume down" })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, description = "Mute audio" })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, description = "Mute microphone" })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true, description = "Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true, description = "Brightness down" })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),                           { locked = true, description = "Play / pause media" })
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("playerctl play-pause"),                           { locked = true, description = "Play / pause media" })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                                 { locked = true, description = "Next track" })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),                             { locked = true, description = "Previous track" })
