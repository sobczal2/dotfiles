-- Exercise configuration behavior without a compositor or launching applications.
package.path = "./?.lua;" .. package.path
local bindings, workspaces, monitors, settings, events, env = {}, {}, {}, {}, {}, {}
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
        assert(not workspaces[rule.workspace], "Duplicate workspace rule")
        workspaces[rule.workspace] = rule
    end,
    monitor = function(spec) monitors[spec.output] = spec end,
    window_rule = function(spec) assert(spec.workspace == "6") end,
    env = function(k, v) env[k] = v end,
    on = function(event, callback) events[event] = callback end,
    exec_cmd = function() error("Startup ran while loading configuration") end,
}
dofile("hyprland.lua")
local profile = require("configs.profile")
for i = 1, 10 do
    assert(workspaces[tostring(i)].persistent)
    local key = "code:" .. (i + 9)
    assert(bindings["SUPER + " .. key].action.args.workspace == i)
    assert(bindings["SUPER + SHIFT + " .. key].action.args.follow == true)
    assert(bindings["SUPER + CTRL + " .. key].action.args.follow == false)
    if profile == "laptop" then assert(workspaces[tostring(i)].monitor == "eDP-1") end
end
assert(workspaces["1"].default_name == "coding")
assert(workspaces["1"].default)
local terminal = workspaces["1"].on_created_empty
assert(terminal:find("workspace 1 silent", 1, true))
assert(terminal:find("fullscreen", 1, true))
assert(terminal:find("--gtk-single-instance=false", 1, true))
assert(terminal:find("-e tmux", 1, true))
assert(not workspaces["2"].on_created_empty)
assert(workspaces["6"].default_name == "browser")
assert(bindings["SUPER + SHIFT + F"].action.args.mode == "maximized")
assert(bindings["SUPER + CTRL + F"].action.args.mode == "fullscreen")
assert(bindings["XF86AudioRaiseVolume"].opts.repeating)
assert(bindings["XF86AudioRaiseVolume"].opts.locked)
assert(bindings["SUPER + mouse:272"].opts.mouse)
assert(settings.cursor.warp_on_change_workspace == 2 and settings.cursor.no_warps)
assert(events["hyprland.start"] and env.QT_QPA_PLATFORMTHEME == "qt6ct")
assert(not env.GDK_SCALE and not env.SDL_VIDEODRIVER and not env.GTK_THEME)
if profile == "desktop" then
    local left, right = workspaces["1"].monitor, workspaces["6"].monitor
    assert(left ~= right and monitors[left].position == "0x0" and monitors[right].position == "2560x0")
    assert(workspaces["1"].persistent and workspaces["6"].persistent)
    local trial = os.getenv("HYPRLAND_DISPLAY_TRIAL") or "baseline"
    assert(monitors[right].mode == (trial == "baseline" and "2560x1440@59.95" or "2560x1440@180.08"))
    assert(settings.render.direct_scanout == (trial == "scanout" and 2 or 0))
end
print("Configuration behavior OK: " .. profile)
