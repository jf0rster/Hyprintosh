-- ================================================
-- Hyprintosh — Hyprland Config (v0.57.2+ Lua)
-- ================================================

require("modules.system")
require("modules.appearance")
require("modules.rules")
require("modules.keybinds")

-- Optional machine-local overrides (~/.config/hypr/custom.lua)
pcall(require, "custom")
