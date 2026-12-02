-- Monitors are matched by model/serial, not by connector (DP-1/DP-2 can swap).
local lib = require("configs.lib")
local left = "desc:iiyama Corporation PL2790QS 1178024901144"   -- 240 Hz, workspaces 1-5
local right = "desc:iiyama Corporation PL2770Q 1239942700570"   -- 180 Hz, workspaces 6-10
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = left, mode = "2560x1440@239.95", position = "0x0", scale = 1 })
hl.monitor({ output = right, mode = "2560x1440@180.08", position = "2560x0", scale = 1 })

local named = {
    [1] = { name = "coding", default = true,
            launch = "[workspace 1 silent; fullscreen] " .. lib.app(lib.terminal_new .. " -e tmux new-session -A -s main") },
    [5] = { name = "games" },
    [6] = { name = "browser", default = true, launch = lib.app("google-chrome-stable") },
}
for i = 1, 10 do
    local rule = { workspace = tostring(i), monitor = i <= 5 and left or right, persistent = true }
    local extra = named[i]
    if extra then
        rule.default_name, rule.default, rule.on_created_empty = extra.name, extra.default, extra.launch
    end
    hl.workspace_rule(rule)
end
