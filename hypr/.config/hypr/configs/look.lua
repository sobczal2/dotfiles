-- Catppuccin Mocha palette.
local c = {
    mauve = "rgba(cba6f7ff)", blue = "rgba(89b4faff)", peach = "rgba(fab387ff)",
    surface1 = "rgba(45475aaa)", crust = "rgba(11111bee)",
}

hl.config({
    general = {
        layout = "dwindle", gaps_in = 5, gaps_out = 10, border_size = 2,
        col = {
            active_border = { colors = { c.mauve, c.blue }, angle = 45 },
            inactive_border = c.surface1,
        },
        -- Tearing is only used by windows with the `immediate` rule (games).
        allow_tearing = true,
    },
    decoration = {
        rounding = 10, rounding_power = 2,
        inactive_opacity = 0.95,
        dim_special = 0.3,
        shadow = { enabled = true, range = 12, render_power = 3, color = c.crust },
        blur = { enabled = true, size = 6, passes = 2, vibrancy = 0.17, new_optimizations = true },
    },
    animations = { enabled = true },
})

-- Short and snappy: nothing slower than ~250 ms.
hl.curve("snap", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("smooth", { type = "bezier", points = { { 0.25, 1 }, { 0.5, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "snap" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "snap", style = "popin 85%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "smooth", style = "popin 85%" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "smooth" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "smooth" })
hl.animation({ leaf = "layers", enabled = true, speed = 2.5, bezier = "smooth", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "smooth", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.5, bezier = "smooth", style = "slidevert" })

-- Blur behind the translucent bar, launcher and notifications.
hl.layer_rule({ name = "blur-shell", match = { namespace = "^(waybar|rofi|swaync-control-center|swaync-notification-window|swayosd|logout_dialog)$" },
    blur = true, ignore_alpha = 0.2 })

-- Smart gaps: a lone tiled window (or a fullscreen one) gets no gaps, border or rounding.
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
hl.window_rule({ name = "smart-gaps-single", match = { float = false, workspace = "w[tv1]" },
    border_size = 0, rounding = 0 })
hl.window_rule({ name = "smart-gaps-fullscreen", match = { float = false, workspace = "f[1]" },
    border_size = 0, rounding = 0 })
