-- ================================================
-- Hyprintosh — Look, Feel, Animations & Input
-- ================================================

hl.config({
    general = {
        gaps_in          = 4,
        gaps_out         = 8,
        border_size      = 1,
        resize_on_border = true,
        col = {
            active_border   = { colors = { "rgba(ffffff55)", "rgba(0a84ff55)" }, angle = 45 },
            inactive_border = "rgba(ffffff18)",
        },
        snap = {
            enabled        = true,
            border_overlap = true,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper    = 0,
        disable_hyprland_logo      = true,
        disable_splash_rendering   = true,
        vrr                        = 3, -- Fullscreen games & video only
        focus_on_activate          = true,
        allow_session_lock_restore = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    decoration = {
        rounding         = 14,
        rounding_power   = 3,    -- Squircle corners
        inactive_opacity = 0.94, -- Browsers/video/fullscreen stay opaque via rules
        shadow = {
            range        = 18,
            render_power = 3,
            color        = "rgba(00000066)",
        },
        blur = {
            variant = "acrylic",
            size    = 5,
            passes  = 2,
            xray    = true,
            acrylic = {
                refraction = 14,
                bulb       = 36,
                clarity    = 0.85,
                aberration = 0.015,
            },
        },
    },

    input = {
        kb_layout                   = "de", -- Override in ~/.config/hypr/custom.lua
        accel_profile               = "flat",
        float_switch_override_focus = 2,
        touchpad = {
            natural_scroll = true,
            scroll_factor  = 0.8,
        },
    },
})

-- ── Curves & Spring Animations ───────────────────────
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 },  { 0.32, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick",        { type = "bezier", points = { { 0.15, 0 },  { 0.1, 1 } } })
hl.curve("macSpring",    { type = "spring", mass = 1, stiffness = 260, damping = 26 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.5,  spring = "macSpring" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "macSpring",    style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 2.0,  bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

-- ── Trackpad Gestures ────────────────────────────────
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "pinch",      action = "cursor_zoom" })
