# Hyprland configuration

Requires Hyprland 0.56 or newer. `hyprland.lua` is the only compositor
entrypoint. Legacy compositor files have been removed. Hypridle, hyprlock,
hyprpaper and Pypr keep their own configuration formats.

## Activation and profiles

Log out and back in to switch from hyprlang to Lua. `hyprctl reload` cannot
switch languages, and existing applications retain their old environment.
Do not start a second compositor inside the existing session to activate this.

`HYPRLAND_PROFILE=auto` (default) detects eDP hardware even with a closed lid.
Set it to `desktop` or `laptop` in the environment used to launch your session
to override detection. Unknown values are errors. Profile modules use a
preferred-mode fallback for unknown monitors; laptop workspaces stay on eDP-1.

Desktop monitor identities use the observed model/serial descriptions rather
than cable connector numbers. Left: PL2790QS, workspaces 1–5; right: PL2770Q,
workspaces 6–10. Both retain scale 1 and their original positions.

Workspace 1 is the default on the coding monitor (or laptop panel); desktop
workspace 6 is the browser monitor's default. All ten workspaces are persistent,
and Waybar reads their monitor assignments from Hyprland. Mako follows the
focused monitor instead of targeting the laptop panel.

The coding workspace launches Ghostty with an explicit workspace 1/fullscreen
rule and `--gtk-single-instance=false`, so an existing Ghostty process cannot
consume the launch and lose its rules. Ordinary terminals keep single-instance
behavior. Startup placement needs a fresh login to verify; reload does not
recreate existing workspaces.

## Display trials

The default `HYPRLAND_DISPLAY_TRIAL=baseline` keeps 239.95/59.95 Hz, software
cursors and disabled direct scanout until hardware acceptance is complete.
The following **desktop-only, cumulative** trials are implemented:

| Value | Change from previous stage |
| --- | --- |
| `refresh` | Right display uses 2560×1440 at 180.08 Hz |
| `cursor` | Automatic hardware cursors; automatic NVIDIA CPU-buffer handling |
| `scanout` | Automatic direct scanout for game content |

Set the variable in the session launch environment, then log in. Validate one
stage before advancing. Once accepted, keep that value in the launcher environment;
return to the last passing value if a later stage fails. Leave laptop rendering
at its baseline until tested on the laptop.

For each stage check display modes/positions, cursor visibility and display
crossings, fullscreen enter/exit, video and game playback, screenshots, screen
sharing, lock/unlock, monitor disconnect/reconnect and three suspend/resume cycles.
Use `hyprctl -j monitors` to check `refreshRate`, `hardwareCursorsInUse`, and
`directScanoutTo`/`directScanoutBlockedBy`. Scanout requires an eligible fullscreen
game; a parser pass does not establish that it activates.

Black screens, artifacts, unreliable resume, missing cursors or broken capture
are failures: restore the previous stage. If no eligible workload establishes
an actual benefit, keep baseline rendering. Do not enable tearing or change VRR
as part of these trials.

## Startup, apps and themes

Startup runs only on `hyprland.start`, with guarded launchers for daemons,
Polkit, Pypr and the lockscreen. Spotify and 1Password are never killed to claim
scratchpads. Pypr loads `pyprland.toml` explicitly; scratchpads start lazily:

| Shortcut | Scratchpad |
| --- | --- |
| Super+Shift+Return | Ghostty (`com.mitchellh.ghostty.scratchpad`) |
| Super+Shift+M | Spotify (`Spotify`) |
| Super+Shift+P | 1Password (`1password`) |
| Super+Shift+V | Pavucontrol (`org.pulseaudio.pavucontrol`) |

The dedicated Ghostty instance is excluded from ordinary terminal swallowing.
If an application's build exposes a different class, compare `hyprctl -j clients`
with the table and update its single Pypr definition. Test both fresh and
already-running singleton apps, and show/hide across monitors. Pypr's installed
backend still uses legacy IPC commands: recheck it before upgrading to 0.57.

The sibling `desktop-theme` dotfiles package owns imported GTK3, Qt5/Qt6 and
Kvantum preferences. GTK uses adw-gtk3-dark; Qt uses Kvantum Catppuccin Mocha.
Original local files were backed up under `~/.local/state/hypr-theme-backups/`.
GTK theme/dark preference is synchronized through GSettings at session start.
Qt5 desktop-launcher exceptions use `QT_QPA_PLATFORMTHEME=qt5ct`; the session
default is qt6ct. Window geometry was excluded from the imported Qt settings.

Global SDL/Clutter/Firefox/Electron backend and forced scaling overrides are
removed. GTK and Qt retain Wayland-to-X11 fallback; XWayland zero scaling remains.
Check GTK3, GTK4/libadwaita, Qt5, Qt6, Electron, browser file dialogs and portal
dark preference after a fresh login. If a particular application needs a removed
override, add it only to its launcher and record the application version and
observed regression here. Native libadwaita styling is retained in dark mode.

Required helpers include bash, coreutils, util-linux (flock), procps-ng, dbus,
GSettings, ghostty, tmux, thunar, Chrome, rofi, wlogout, hyprpaper, waybar, mako,
nm-applet, blueman-applet, hypridle, hyprlock, Pypr, Spotify, 1Password,
pavucontrol, pamixer, playerctl, grim, slurp, jq, wl-clipboard and notify-send.
Install an authentication agent supported by `scripts/polkit.sh`.

## Idle behavior

At 600 seconds since last activity, request a lock; at 630 seconds turn displays
off. Activity and resume turn displays on unconditionally. Media/Wayland/systemd
inhibitors are respected and suspend waits for locking through hypridle's auto
inhibition mode. There is no automatic suspend. Manual locking does not start
a separate 30-second display-off timer.

## Checks and rollout status

Run `scripts/check_config.sh` from any directory. It checks Lua/shell syntax,
profile-detection fixtures, configuration behavior, Pypr schema, mocked
helper scenarios, and Hyprland's parser for automatic detection, both explicit profiles and all three trials.
It does not launch startup applications or change the running session.

Verified on the installed 0.56.2 parser: automatic detection, desktop, laptop,
and all display trials. The running Lua session has also been reloaded with
zero configuration errors after fixing profile detection. Remaining runtime checks: daemon counts,
both keyboard layouts, workspace movement/follow/silent bindings, Chrome routing,
swallowing, scratchpad toggles, themed applications and idle/lock/resume behavior.
The laptop and NVIDIA display trials require the hardware checks above.

After successful login and reload, `hyprctl configerrors` must be empty; startup
daemons must each have only one instance. Recheck released 0.57's parser and Pypr
integration before upgrading. No compatibility claim is made for an unreleased
compositor version.

### Recovery

Legacy compositor files and the old selector symlink have been removed.
Use Git history to recover the pre-migration configuration if needed on 0.56.2;
restore its included files together with the entrypoint. Do not use the legacy
format on 0.57. Theme originals remain in the timestamped backup directory above.

The automatic profile detector validates the subprocess output rather than its
close status: the compositor may reap the child before Lua closes the pipe.
Tests cover valid output with a failed close status, invalid/empty output, and
explicit profile overrides. Shared configuration continues loading if Hyprland
reports a profile module error, avoiding a second concatenation error.
