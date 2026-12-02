-- Exercise configuration behavior without a compositor or launching applications.
package.path = "./?.lua;" .. package.path
local bindings, workspaces, monitors, settings, rules = {}, {}, {}, {}, {}
local function dispatcher(name)
    return setmetatable({}, {
        __index = function(_, key) return dispatcher(name .. "." .. key) end,
        __call = function(_, args) return { name = name, args = args } end,
    })
end
hl = {
    dsp = dispatcher("hl.dsp"),
    config = function(opts)
        for category, values in pairs(opts) do
            settings[category] = settings[category] or {}
            for key, value in pairs(values) do settings[category][key] = value end
        end
    end,
    bind = function(key, action, opts)
        assert(not bindings[key], "Duplicate binding: " .. key)
        bindings[key] = { action = action, opts = opts or {} }
    end,
    workspace_rule = function(rule)
        assert(not workspaces[rule.workspace], "Duplicate workspace rule: " .. rule.workspace)
        workspaces[rule.workspace] = rule
    end,
    window_rule = function(spec)
        assert(spec.name and not rules[spec.name], "Window rules need unique names")
        rules[spec.name] = spec
    end,
    monitor = function(spec) monitors[spec.output] = spec end,
    layer_rule = function() end, curve = function() end, animation = function() end,
    env = function() error("Environment belongs in ~/.config/uwsm/env") end,
    on = function() error("Startup belongs in systemd user services") end,
    exec_cmd = function() error("Something ran while loading configuration") end,
}
dofile("hyprland.lua")
local profile = require("configs.profile")

for key, bind in pairs(bindings) do
    assert(bind.opts.description, "Binding without description: " .. key)
end
for i = 1, 10 do
    assert(workspaces[tostring(i)].persistent)
    local key = "code:" .. (i + 9)
    assert(bindings["SUPER + " .. key].action.args.workspace == i)
    assert(bindings["SUPER + SHIFT + " .. key].action.args.follow == true)
    assert(bindings["SUPER + CTRL + " .. key].action.args.follow == false)
    if profile == "laptop" then assert(workspaces[tostring(i)].monitor == "eDP-1") end
end
assert(workspaces["1"].default_name == "coding" and workspaces["1"].default)
local terminal = workspaces["1"].on_created_empty
for _, part in ipairs({ "workspace 1 silent", "fullscreen", "uwsm app -- ", "--gtk-single-instance=false", "tmux" }) do
    assert(terminal:find(part, 1, true), "coding terminal lacks " .. part)
end
assert(not workspaces["2"].on_created_empty)
assert(workspaces["6"].default_name == "browser")

-- Scratchpads: native special workspaces, each launching its app on first open.
for key, name in pairs({ Return = "term", M = "music", P = "pass", V = "mixer", B = "monitor" }) do
    local bind = bindings["SUPER + SHIFT + " .. key]
    assert(bind and bind.action.name == "hl.dsp.workspace.toggle_special" and bind.action.args == name)
    assert(workspaces["special:" .. name].on_created_empty:find("uwsm app -- ", 1, true))
end
assert(bindings["SUPER + code:49"].action.args == "stash")
assert(bindings["SUPER + SHIFT + code:49"].action.args.workspace == "special:stash")
assert(bindings["SUPER + O"].action.name == "hl.dsp.window.pin")
assert(bindings["XF86AudioRaiseVolume"].action.args:find("swayosd-client", 1, true))
assert(bindings["SUPER + N"].action.args:find("swaync-client", 1, true))
assert(bindings["SUPER + SHIFT + A"].action.args:find("--annotate", 1, true))

assert(bindings["SUPER + SHIFT + F"].action.args.mode == "maximized")
assert(bindings["SUPER + CTRL + F"].action.args.mode == "fullscreen")
assert(bindings["XF86AudioRaiseVolume"].opts.repeating and bindings["XF86AudioRaiseVolume"].opts.locked)
assert(bindings["SUPER + mouse:272"].opts.mouse)
assert(settings.cursor.warp_on_change_workspace == 2 and settings.cursor.no_warps)
assert(settings.general.allow_tearing and rules["games-immediate"].immediate)
assert(rules["idle-inhibit-fullscreen"].idle_inhibit == "fullscreen")

if profile == "desktop" then
    local left, right = workspaces["1"].monitor, workspaces["6"].monitor
    assert(left ~= right and monitors[left].position == "0x0" and monitors[right].position == "2560x0")
    assert(monitors[left].mode == "2560x1440@239.95" and monitors[right].mode == "2560x1440@180.08")
    assert(workspaces["5"].monitor == left, "games workspace belongs on the 240 Hz monitor")
end
print("Configuration behavior OK: " .. profile)
