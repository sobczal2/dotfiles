hl.config({
    dwindle = { preserve_split = true, special_scale_factor = 0.85 },
    master = { new_status = "master", new_on_top = true, mfact = 0.5 },
    input = {
        kb_layout = "pl,de", kb_options = "grp:win_space_toggle",
        repeat_rate = 50, repeat_delay = 300, sensitivity = -0.6,
        numlock_by_default = true, left_handed = false, follow_mouse = 1,
        float_switch_override_focus = 0, touchpad = { natural_scroll = true },
    },
    misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true,
        vrr = 2, mouse_move_enables_dpms = true, key_press_enables_dpms = true,
        enable_swallow = true,
        font_family = "JetBrainsMono Nerd Font",
        swallow_regex = "^(com\\.mitchellh\\.ghostty)$",
        focus_on_activate = false, initial_workspace_tracking = 0, middle_click_paste = false,
        -- Closing the last window of a scratchpad hides it instead of leaving an empty overlay.
        close_special_on_empty = true,
    },
    binds = { workspace_back_and_forth = true, allow_workspace_cycles = true, pass_mouse_when_bound = false },
    xwayland = { enabled = true, force_zero_scaling = true },
    render = { direct_scanout = 0 },
    cursor = {
        -- 2 = automatic: hardware cursors, software while a game window tears.
        no_hardware_cursors = 2, use_cpu_buffer = 2,
        sync_gsettings_theme = true, enable_hyprcursor = true,
        warp_on_change_workspace = 2, no_warps = true,
    },
})
