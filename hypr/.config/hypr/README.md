# Hyprland configuration

Requires Hyprland 0.57 or newer, started by **uwsm** (`uwsm start hyprland.desktop`,
launched by greetd/tuigreet). `hyprland.lua` is the entrypoint. hypridle, hyprlock and
hyprpaper keep their own formats.

| File | Contents |
| --- | --- |
| `configs/profile.lua` | Picks `desktop` or `laptop` (eDP connector present ⇒ laptop). Override with `HYPRLAND_PROFILE` |
| `configs/profiles/*.lua` | Monitors, workspace→monitor rules, workspaces 1 (coding), 5 (games), 6 (browser) |
| `configs/look.lua` | Borders, rounding, shadows, blur, animations, smart gaps, layer blur |
| `configs/settings.lua` | Input, layouts, misc, cursor, render |
| `configs/keybinds.lua` | Every bind has a description; `Super+F1` lists them (`scripts/keybinds.sh`) |
| `configs/scratchpads.lua` | Scratchpads as native special workspaces, plus the stash |
| `configs/window_rules.lua` | Routing, floating utilities/dialogs, PiP, games (tearing, idle inhibit) |
| `configs/lib.lua` | `app()` wraps commands in `uwsm app --`, script helpers |

## Session and daemons

Nothing is autostarted from the compositor. uwsm activates `graphical-session.target`,
and these packaged **user services** come up with it (enabled by `bootstrap.sh`):
`waybar`, `swaync` (notifications + notification center), `swayosd` (volume/brightness OSD),
`hypridle`, `hyprpaper`, `hyprsunset` (night light, see `hyprsunset.conf`), `hyprpolkitagent`, `cliphist`. Inspect them with
`systemctl --user status <name>` and restart one with `systemctl --user restart waybar`.
nm-applet and blueman come from XDG autostart.

Environment variables live in `~/.config/uwsm/env` (all sessions) and `env-hyprland`, not
in `hl.env`, so systemd services see them too. Apps started from bindings, rofi
and waybar go through `uwsm app --`, which gives each one its own systemd scope.

## Scratchpads

Each scratchpad is a special workspace with an `on_created_empty` rule: the first toggle
launches the app, and the same key hides or shows it on the focused monitor. Windows tile at 85%
of the screen (`dwindle.special_scale_factor`). Closing the app's last window hides the
scratchpad (`misc.close_special_on_empty`). Window rules move Spotify, pwvucontrol and the
scratch terminals into their scratchpad even when they are started some other way. 1Password is
the exception, because its Quick Access popup has the same class.

To add one, append an entry to `pads` in `configs/scratchpads.lua`. If an app's class doesn't
match, compare it with `hyprctl -j clients`.

## Displays

Desktop monitors are matched by model/serial description, so cable/connector order does
not matter. Left PL2790QS at 239.95 Hz, right PL2770Q at 180.08 Hz, both scale 1.
Hardware cursors are on automatic (`cursor.no_hardware_cursors = 2`), falling back to software
while a game tears. Direct scanout stays off. If the right monitor flickers at 180 Hz, set its mode
to `2560x1440@59.95` in `configs/profiles/desktop.lua`.

## Idle

The screen locks after 10 min and the displays turn off 30 s later. Media, Wayland and systemd
inhibitors are respected, and fullscreen windows inhibit idle (window rule). Locking runs before
suspend. There is no automatic suspend.

## Checks

`scripts/check_config.sh` checks Lua and shell syntax, profile detection, config behavior against a
mocked `hl` (unique binds with descriptions, scratchpads, workspaces, monitors), the volume and screenshot
scripts against mocked tools, and Hyprland's own parser (`--verify-config`) for every profile.
It does not touch the running session. After logging in, `hyprctl configerrors` should be empty.
