-- Scratchpads are native special workspaces: no daemon. Opening one the first time
-- launches its app (on_created_empty); afterwards the same key shows/hides it on the
-- focused monitor. Windows tile at dwindle.special_scale_factor of the screen.
local lib = require("configs.lib")
local term = lib.terminal_new

local pads = {
    { key = "Return", name = "term", cmd = term .. " --class=scratch.term -e tmux new-session -A -s scratch",
      class = "^(scratch\\.term)$", desc = "Scratchpad: terminal" },
    { key = "M", name = "music", cmd = "spotify", class = "^([Ss]potify)$", desc = "Scratchpad: Spotify" },
    -- No class rule for 1Password: its Quick Access popup shares the class.
    { key = "P", name = "pass", cmd = "1password", desc = "Scratchpad: 1Password" },
    { key = "V", name = "mixer", cmd = "pwvucontrol", class = "^(com\\.saivert\\.pwvucontrol)$",
      desc = "Scratchpad: volume mixer" },
    { key = "B", name = "monitor", cmd = term .. " --class=scratch.btop -e btop", class = "^(scratch\\.btop)$",
      desc = "Scratchpad: btop" },
}

for _, pad in ipairs(pads) do
    local ws = "special:" .. pad.name
    hl.workspace_rule({ workspace = ws, on_created_empty = lib.app(pad.cmd) })
    hl.bind("SUPER + SHIFT + " .. pad.key, hl.dsp.workspace.toggle_special(pad.name), { description = pad.desc })
    -- Keep the app in its scratchpad even when it is started some other way.
    if pad.class then
        hl.window_rule({ name = "scratchpad-" .. pad.name, match = { class = pad.class },
            workspace = ws .. " silent" })
    end
end

-- Stash: a general-purpose scratchpad to park any window (key left of 1).
hl.bind("SUPER + code:49", hl.dsp.workspace.toggle_special("stash"), { description = "Show/hide stash" })
hl.bind("SUPER + SHIFT + code:49", hl.dsp.window.move({ workspace = "special:stash", follow = false }),
    { description = "Move window to stash" })
