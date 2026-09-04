-- Hyprland >= 0.56. See README.md for validation, trials and rollback.
local profile = require("configs.profile")
require("configs.env")
require("configs.decoration")
require("configs.settings")
require("configs.keybinds")
-- Hyprland's require reports a failed module and can return a table. Avoid a
-- second error, and keep shared bindings/startup available for recovery.
if profile == "desktop" or profile == "laptop" then
    require("configs.profiles." .. profile)
end
require("configs.window_rules")
require("configs.startup_apps")
