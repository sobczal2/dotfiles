local lib = require("configs.lib")
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "1920x1200@60", position = "0x0", scale = 1 })

local named = {
    [1] = { name = "coding", default = true,
            launch = "[workspace 1 silent; fullscreen] " .. lib.app(lib.terminal_new .. " -e tmux new-session -A -s main") },
    [5] = { name = "games" },
    [6] = { name = "browser", launch = lib.app("google-chrome-stable") },
}
for i = 1, 10 do
    local rule = { workspace = tostring(i), monitor = "eDP-1", persistent = true }
    local extra = named[i]
    if extra then
        rule.default_name, rule.default, rule.on_created_empty = extra.name, extra.default, extra.launch
    end
    hl.workspace_rule(rule)
end

-- Laptop-only keys.
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"),
    { locked = true, repeating = true, description = "Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"),
    { locked = true, repeating = true, description = "Brightness down" })
