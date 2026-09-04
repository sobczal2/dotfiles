local vars = {
    EDITOR = "nvim",
    GDK_BACKEND = "wayland,x11", QT_QPA_PLATFORM = "wayland;xcb",
    XDG_CURRENT_DESKTOP = "Hyprland", XDG_SESSION_DESKTOP = "Hyprland", XDG_SESSION_TYPE = "wayland",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1", QT_QPA_PLATFORMTHEME = "qt6ct",
    HYPRCURSOR_THEME = "Bibata-Modern-Ice", HYPRCURSOR_SIZE = "24",
    XCURSOR_THEME = "Bibata-Modern-Ice", XCURSOR_SIZE = "24",
}
local runtime = os.getenv("XDG_RUNTIME_DIR")
if runtime then vars.SSH_AUTH_SOCK = runtime .. "/ssh-agent.socket" end
for name, value in pairs(vars) do hl.env(name, value) end
-- Scaling and backend overrides are intentionally not inherited from old config files.
-- Restart the session after migration; reloading cannot clean an inherited environment.
