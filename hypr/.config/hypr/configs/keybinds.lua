local scripts = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/hypr/scripts/"
local function script(name, args)
    return hl.dsp.exec_cmd(string.format("%q", scripts .. name .. ".sh") .. (args and " " .. args or ""))
end
hl.bind("CTRL + ALT + Delete", script("open_power_menu"))
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.kill())
hl.bind("SUPER + L", script("lock_screen"))
hl.bind("SUPER + P", script("open_power_menu"))
hl.bind("XF86AudioRaiseVolume", script("volume_control", "--inc"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", script("volume_control", "--dec"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", script("volume_control", "--toggle-mic"), { locked = true })
hl.bind("XF86AudioMute", script("volume_control", "--toggle"), { locked = true })
hl.bind("XF86Sleep", hl.dsp.exec_cmd("systemctl suspend"), { locked = true })
for key, arg in pairs({ XF86AudioPause = "--pause",
    XF86AudioPlay = "--pause", XF86AudioNext = "--next", XF86AudioPrev = "--previous", XF86AudioStop = "--stop" }) do
    hl.bind(key, script("media_control", arg), { locked = true })
end
hl.bind("Print", script("screenshot", "--now"))
hl.bind("SUPER + SHIFT + S", script("screenshot", "--area"))
hl.bind("ALT + Print", script("screenshot", "--active"))
for direction, delta in pairs({ left = {-50, 0}, right = {50, 0}, up = {0, -50}, down = {0, 50} }) do
    hl.bind("SUPER + SHIFT + " .. direction, hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }), { repeating = true })
    hl.bind("SUPER + CTRL + " .. direction, hl.dsp.window.move({ direction = direction }))
    hl.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }))
end
hl.bind("SUPER + Tab", hl.dsp.focus({ workspace = "m+1" }))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))
for i = 1, 10 do
    local key = "code:" .. (i + 9)
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = true }))
    hl.bind("SUPER + CTRL + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + D", script("open_app_launcher"))
hl.bind("SUPER + B", script("open_browser"))
hl.bind("SUPER + Return", hl.dsp.exec_cmd("ghostty"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("thunar"))
hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind("SUPER + CTRL + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
for key, name in pairs({ Return = "term", M = "spotify", P = "1password", V = "volume" }) do
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.exec_cmd("pypr toggle " .. name))
end
