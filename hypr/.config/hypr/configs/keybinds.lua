-- Every binding carries a description: Super+F1 lists them (scripts/keybinds.sh).
local lib = require("configs.lib")
local script, run = lib.script, lib.run
local function bind(keys, action, desc, opts)
    opts = opts or {}
    opts.description = desc
    hl.bind(keys, action, opts)
end

-- Session
bind("SUPER + F1", script("keybinds"), "Show keybindings")
bind("CTRL + ALT + Delete", script("open_power_menu"), "Power menu")
bind("SUPER + P", script("open_power_menu"), "Power menu")
bind("SUPER + L", hl.dsp.exec_cmd("loginctl lock-session"), "Lock screen")
bind("XF86Sleep", hl.dsp.exec_cmd("systemctl suspend"), "Suspend", { locked = true })

-- Apps
bind("SUPER + Return", run(lib.terminal), "Terminal")
bind("SUPER + D", script("open_app_launcher"), "App launcher")
bind("SUPER + B", script("open_browser"), "Browser")
bind("SUPER + E", run("thunar"), "File manager")
bind("SUPER + SHIFT + E", run(lib.terminal .. " -e yazi"), "File manager (yazi)")
bind("SUPER + C", script("clipboard"), "Clipboard history")
bind("SUPER + period", hl.dsp.exec_cmd("rofi -modi emoji -show emoji"), "Emoji picker")
bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("hyprpicker --autocopy --format=hex"), "Color picker")

-- Notifications (swaync) and night light (hyprsunset)
bind("SUPER + N", hl.dsp.exec_cmd("swaync-client --toggle-panel --skip-wait"), "Notification center")
bind("SUPER + SHIFT + N", hl.dsp.exec_cmd("swaync-client --toggle-dnd --skip-wait"), "Toggle do not disturb")
bind("SUPER + F2", script("night_light", "toggle"), "Toggle night light")

-- Audio and media, shown by the SwayOSD on-screen display (work on the lock screen too)
local function osd(args) return hl.dsp.exec_cmd("swayosd-client " .. args) end
bind("XF86AudioRaiseVolume", osd("--output-volume raise"), "Volume up", { locked = true, repeating = true })
bind("XF86AudioLowerVolume", osd("--output-volume lower"), "Volume down", { locked = true, repeating = true })
bind("XF86AudioMute", osd("--output-volume mute-toggle"), "Mute", { locked = true })
bind("XF86AudioMicMute", osd("--input-volume mute-toggle"), "Mute microphone", { locked = true })
for key, cmd in pairs({ XF86AudioPlay = "play-pause", XF86AudioPause = "play-pause",
    XF86AudioNext = "next", XF86AudioPrev = "previous", XF86AudioStop = "stop" }) do
    bind(key, hl.dsp.exec_cmd("playerctl " .. cmd), "Media " .. cmd, { locked = true })
end

-- Screenshots
bind("Print", script("screenshot", "--now"), "Screenshot: all monitors")
bind("SUPER + SHIFT + S", script("screenshot", "--area"), "Screenshot: area")
bind("ALT + Print", script("screenshot", "--active"), "Screenshot: active window")
bind("SUPER + SHIFT + A", script("screenshot", "--annotate"), "Screenshot: area, then annotate")

-- Windows
bind("SUPER + Q", hl.dsp.window.close(), "Close window")
bind("SUPER + SHIFT + Q", hl.dsp.window.kill(), "Kill window")
bind("SUPER + V", hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
bind("SUPER + O", hl.dsp.window.pin(), "Pin floating window on all workspaces")
bind("SUPER + J", hl.dsp.layout("togglesplit"), "Toggle split direction")
bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), "Maximize")
bind("SUPER + CTRL + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), "Fullscreen")
for direction, delta in pairs({ left = { -50, 0 }, right = { 50, 0 }, up = { 0, -50 }, down = { 0, 50 } }) do
    bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }), "Focus " .. direction)
    bind("SUPER + CTRL + " .. direction, hl.dsp.window.move({ direction = direction }), "Move window " .. direction)
    bind("SUPER + SHIFT + " .. direction,
        hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }), "Resize " .. direction,
        { repeating = true })
end
bind("SUPER + mouse:272", hl.dsp.window.drag(), "Drag window", { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })

-- Workspaces (keycodes, so the bindings survive the pl/de layout switch)
for i = 1, 10 do
    local key = "code:" .. (i + 9)
    bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }), "Workspace " .. i)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = true }), "Move window to workspace " .. i)
    bind("SUPER + CTRL + " .. key, hl.dsp.window.move({ workspace = i, follow = false }),
        "Send window to workspace " .. i .. " silently")
end
bind("SUPER + Tab", hl.dsp.focus({ workspace = "m+1" }), "Next workspace on monitor")
bind("SUPER + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }), "Previous workspace on monitor")
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "m+1" }), "Next workspace on monitor")
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "m-1" }), "Previous workspace on monitor")
