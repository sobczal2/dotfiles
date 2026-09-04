package.path = "./?.lua;" .. package.path
local original_getenv, original_popen = os.getenv, io.popen
local requested, detected, succeeded, calls
os.getenv = function(name)
    if name == "HYPRLAND_PROFILE" then return requested end
    return original_getenv(name)
end
io.popen = function(command)
    calls = calls + 1
    assert(command:match("timeout 1") and command:match("/sys/class/drm/card%*%-eDP%-%*"))
    return { read = function() return detected end, close = function() return succeeded end }
end
for _, case in ipairs({
    { "auto", "desktop", true, "desktop", 1 },
    { "auto", "laptop", true, "laptop", 1 },
    { "auto", "desktop", false, "desktop", 1 },
    { "auto", "laptop", false, "laptop", 1 },
    { "desktop", "laptop", true, "desktop", 0 },
    { "laptop", "desktop", true, "laptop", 0 },
    { "invalid", "desktop", true, false, 0 },
    { "auto", "", false, false, 1 },
    { "auto", "unexpected output", true, false, 1 },
}) do
    requested, detected, succeeded, calls = case[1], case[2], case[3], 0
    local ok, result = pcall(dofile, "configs/profile.lua")
    if case[4] then assert(ok and result == case[4]) else assert(not ok) end
    assert(calls == case[5])
end
os.getenv, io.popen = original_getenv, original_popen
print("Profile detection fixtures OK")
