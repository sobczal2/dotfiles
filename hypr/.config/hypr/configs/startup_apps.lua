local scripts = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/hypr/scripts/"
hl.on("hyprland.start", function()
    hl.exec_cmd(string.format("%q", scripts .. "startup.sh"))
end)
