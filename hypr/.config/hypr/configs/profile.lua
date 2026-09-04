local profile = os.getenv("HYPRLAND_PROFILE") or "auto"
assert(profile == "auto" or profile == "desktop" or profile == "laptop",
    "HYPRLAND_PROFILE must be auto, desktop or laptop")
if profile == "auto" then
    -- Inspect connector existence, not connection state: a closed lid is still a laptop.
    local probe = assert(io.popen([[timeout 1 sh -c 'for p in /sys/class/drm/card*-eDP-*; do
        if [ -e "$p" ]; then printf laptop; exit; fi
    done; printf desktop']]))
    profile = probe:read("*a")
    -- The compositor can reap the subprocess before Lua's pclose does, so
    -- close() is not a reliable success indicator here. Validate its output.
    probe:close()
    assert(profile == "desktop" or profile == "laptop", "Cannot detect display profile; set HYPRLAND_PROFILE")
end
return profile
