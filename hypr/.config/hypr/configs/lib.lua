-- Small helpers shared by the other modules.
local M = {}

M.scripts = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/hypr/scripts/"

-- Launch an application in its own systemd scope so it is tracked (and cleaned
-- up) by the uwsm-managed session instead of being a child of the compositor.
function M.app(cmd)
    return "uwsm app -- " .. cmd
end

function M.script(name, args)
    return hl.dsp.exec_cmd(string.format("%q", M.scripts .. name .. ".sh") .. (args and " " .. args or ""))
end

function M.run(cmd)
    return hl.dsp.exec_cmd(M.app(cmd))
end

M.terminal = "ghostty"
-- A separate Ghostty process: an existing single-instance Ghostty would otherwise
-- open the window itself and lose the exec rules (workspace, fullscreen).
M.terminal_new = "ghostty --gtk-single-instance=false"

return M
