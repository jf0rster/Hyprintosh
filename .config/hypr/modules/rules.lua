-- ================================================
-- Hyprintosh — Window & Layer Rules (v0.57+)
-- ================================================

-- ── Window Rules ────────────────────────────────

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Keep browsers and video players fully opaque and blur-free for performance & clarity
hl.window_rule({
    name    = "opaque-media-browsers",
    match   = { class = "^(firefox|zen|brave-browser|brave|chromium|google-chrome|mpv|vlc)$" },
    opaque  = true,
    no_blur = true,
})

hl.window_rule({
    name    = "opaque-fullscreen",
    match   = { fullscreen = true },
    opaque  = true,
    no_blur = true,
})

-- Picture-in-Picture floating pinned overlay
hl.window_rule({
    name              = "picture-in-picture",
    match             = { title = "^(Picture-in-Picture|Bild im Bild)$" },
    float             = true,
    pin               = true,
    keep_aspect_ratio = true,
    opaque            = true,
    size              = { "monitor_w * 0.25", "monitor_h * 0.25" },
    move              = { "monitor_w - window_w - 20", "monitor_h - window_h - 20" },
})

-- Common file/confirmation dialogs (EN + DE)
hl.window_rule({
    name   = "common-dialogs",
    match  = { title = "^(Open|Save|Save As|Confirm|File Operation|Authentication Required|Choose Files|Öffnen|Speichern).*$" },
    float  = true,
    center = true,
})

-- System utility popups and annotation tools
hl.window_rule({
    name   = "utility-popups",
    match  = { class = "^(hyprpwcenter|nm-connection-editor|blueman-manager|nwg-look|hyprpolkitagent|xdg-desktop-portal-gtk|com\\.gabm\\.satty|satty)$" },
    float  = true,
    center = true,
})

-- Privacy: block password managers and polkit prompts from screen sharing / recording
hl.window_rule({
    name            = "privacy-no-screenshare",
    match           = { class = "^(Bitwarden|org\\.keepassxc\\.KeePassXC|KeePassXC|1Password|hyprpolkitagent)$" },
    no_screen_share = true,
})

-- ── Layer Rules ─────────────────────────────────

hl.layer_rule({
    name         = "waybar-blur",
    match        = { namespace = "^waybar$" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "nwg-dock-blur",
    match        = { namespace = "^nwg-dock$" },
    blur         = true,
    ignore_alpha = 0.2,
    animation    = "slide left",
})

hl.layer_rule({
    name         = "rofi-blur",
    match        = { namespace = "^rofi$" },
    blur         = true,
    ignore_alpha = 0.3,
    animation    = "popin 85%",
})

hl.layer_rule({
    name         = "swaync-panel-blur",
    match        = { namespace = "^swaync-control-center$" },
    blur         = true,
    ignore_alpha = 0.3,
    animation    = "slide right",
})

hl.layer_rule({
    name         = "swaync-notif-blur",
    match        = { namespace = "^swaync-notification-window$" },
    blur         = true,
    ignore_alpha = 0.3,
})
