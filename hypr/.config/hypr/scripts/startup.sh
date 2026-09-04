#!/bin/bash
set -u
scripts=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# Atomic session-local guard also protects against accidental manual execution.
exec 9>"${XDG_RUNTIME_DIR:?}/hypr-startup-${HYPRLAND_INSTANCE_SIGNATURE:?}.lock"
flock -n 9 || exit 0
dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
start() {
    local name=$1
    shift
    pgrep -u "$UID" -x "$name" >/dev/null || "$@" 9>&- &
}
start hyprpaper hyprpaper
start waybar waybar
start nm-applet nm-applet --indicator
start mako mako
start blueman-applet blueman-applet
start hypridle hypridle
"$scripts/polkit.sh" 9>&- &
"$scripts/start_pypr.sh" 9>&- &
wait
