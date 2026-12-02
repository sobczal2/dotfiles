-- Hyprland >= 0.57, started by uwsm (session environment: ~/.config/uwsm/env*).
-- Daemons (waybar, swaync, swayosd, hypridle, hyprpaper, hyprsunset, polkit, cliphist)
-- are systemd user services, not started from here. See README.md.
local profile = require("configs.profile")
require("configs.look")
require("configs.settings")
require("configs.keybinds")
require("configs.scratchpads")
-- Hyprland's require reports a failed module and can return a table. Avoid a
-- second error, and keep shared bindings available for recovery.
if profile == "desktop" or profile == "laptop" then
    require("configs.profiles." .. profile)
end
require("configs.window_rules")
