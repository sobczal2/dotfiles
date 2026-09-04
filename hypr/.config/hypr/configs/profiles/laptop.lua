hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "1920x1200@60", position = "0x0", scale = 1 })
for i = 1, 10 do
    local rule = { workspace = tostring(i), monitor = "eDP-1", persistent = true }
    if i == 1 then
        rule.default = true
        rule.default_name, rule.on_created_empty = "coding", "[workspace 1 silent; fullscreen] ghostty --gtk-single-instance=false -e tmux"
    elseif i == 6 then
        rule.default_name, rule.on_created_empty = "browser", "google-chrome-stable"
    end
    hl.workspace_rule(rule)
end
