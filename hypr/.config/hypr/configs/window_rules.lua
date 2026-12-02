-- Match fields: https://wiki.hypr.land/configuring/core/rules/window-rules/
local function rule(name, match, effects)
    effects.name, effects.match = name, match
    hl.window_rule(effects)
end

-- Routing
rule("browser-workspace", { class = "^(google-chrome)$" }, { workspace = "6" })
rule("games-workspace", { class = "^(steam_app_\\d+|gamescope)$" }, { workspace = "5" })

-- Games: tear for the lowest latency (general.allow_tearing), never idle while playing.
rule("games-immediate", { class = "^(steam_app_\\d+|gamescope)$" }, { immediate = true })
rule("games-immediate-content", { content = "game" }, { immediate = true })
rule("idle-inhibit-fullscreen", { class = ".*" }, { idle_inhibit = "fullscreen" })

-- Small utility windows float, centered.
local utilities = table.concat({
    "blueman-manager", "nm-connection-editor", "org\\.gnome\\.Calculator", "qalculate-gtk",
    "nwg-look", "qt5ct", "qt6ct", "kvantummanager", "hyprpolkitagent", "org\\.kde\\.polkit-kde-authentication-agent-1",
    "xdg-desktop-portal-gtk", "xdg-desktop-portal-gnome", "file-roller", "xarchiver", "yad",
}, "|")
rule("float-utilities", { class = "^(" .. utilities .. ")$" }, { float = true, center = true })
rule("float-dialogs",
    { title = "^(Open File.*|Save File.*|Save As.*|Open Folder.*|Select .*|Choose .*|File Operation Progress|Confirm to replace files)$" },
    { float = true, center = true })

-- Screenshot annotation opens centered over the current workspace.
rule("satty", { class = "^(com\\.gabm\\.satty)$" }, { float = true, center = true, size = "80% 80%" })

-- Picture-in-Picture: small, pinned, bottom-right, keeps aspect ratio.
rule("pip", { title = "^(Picture[- ]in[- ][Pp]icture)$" },
    { float = true, pin = true, keep_aspect_ratio = true, size = "640 360",
      move = "monitor_w-window_w-20 monitor_h-window_h-20" })

-- Ignore apps that maximize themselves; tiling decides the size.
rule("suppress-maximize", { class = ".*" }, { suppress_event = "maximize" })

-- Fix XWayland drag-and-drop ghost windows.
rule("fix-xwayland-drags",
    { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    { no_focus = true })
