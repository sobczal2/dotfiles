local left = "desc:Iiyama North America PL2790QS 1178024901144"
local right = "desc:Iiyama North America PL2770Q 1239942700570"
-- Opt-in trials keep unverified hardware changes out of the default session.
local trial = os.getenv("HYPRLAND_DISPLAY_TRIAL") or "baseline"
assert(trial == "baseline" or trial == "refresh" or trial == "cursor" or trial == "scanout",
    "HYPRLAND_DISPLAY_TRIAL must be baseline, refresh, cursor or scanout")
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = left, mode = "2560x1440@239.95", position = "0x0", scale = 1 })
hl.monitor({ output = right, mode = trial == "baseline" and "2560x1440@59.95" or "2560x1440@180.08", position = "2560x0", scale = 1 })
if trial == "cursor" or trial == "scanout" then hl.config({ cursor = { no_hardware_cursors = 2 } }) end
if trial == "scanout" then hl.config({ render = { direct_scanout = 2 } }) end
for i = 1, 10 do
    local rule = { workspace = tostring(i), monitor = i <= 5 and left or right, persistent = true }
    if i == 1 then
        rule.default_name, rule.default = "coding", true
        rule.on_created_empty = "[workspace 1 silent; fullscreen] ghostty --gtk-single-instance=false -e tmux"
    elseif i == 6 then
        rule.default_name, rule.default = "browser", true
        rule.on_created_empty = "google-chrome-stable"
    end
    hl.workspace_rule(rule)
end
