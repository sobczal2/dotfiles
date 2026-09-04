hl.config({
    dwindle = { preserve_split = true, special_scale_factor = 0.8 },
    master = { new_status = "master", new_on_top = true, mfact = 0.5 },
    input = {
        kb_layout = "pl,de", kb_options = "grp:win_space_toggle",
        repeat_rate = 50, repeat_delay = 300, sensitivity = -0.6,
        numlock_by_default = true, left_handed = false, follow_mouse = 1,
        float_switch_override_focus = 0, touchpad = { natural_scroll = true },
    },
    misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true,
        vrr = 2, mouse_move_enables_dpms = true, enable_swallow = true,
        font_family = "JetBrainsMono Nerd Font",
        swallow_regex = "^(com\\.mitchellh\\.ghostty)$",
        focus_on_activate = false, initial_workspace_tracking = 0, middle_click_paste = false,
    },
    binds = { workspace_back_and_forth = true, allow_workspace_cycles = true, pass_mouse_when_bound = false },
    xwayland = { enabled = true, force_zero_scaling = true },
    render = { direct_scanout = 0 },
    cursor = {
        sync_gsettings_theme = true, no_hardware_cursors = 1, enable_hyprcursor = true,
        use_cpu_buffer = 2, warp_on_change_workspace = 2, no_warps = true,
    },
})
