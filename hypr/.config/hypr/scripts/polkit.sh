#!/bin/bash
exec 9>"${XDG_RUNTIME_DIR:?}/hypr-polkit.lock"
flock -n 9 || exit 0
polkit=(
    "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1"
    "/usr/libexec/hyprpolkitagent"
    "/usr/lib/hyprpolkitagent"
    "/usr/lib/polkit-kde-authentication-agent-1"
    "/usr/lib/polkit-gnome-authentication-agent-1"
    "/usr/libexec/polkit-gnome-authentication-agent-1"
    "/usr/libexec/polkit-mate-authentication-agent-1"
    "/usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1"
    "/usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1"
)

for file in "${polkit[@]}"; do
    if [ -e "$file" ]; then
        echo "File $file found, executing command..."
        if [[ "$file" == */hyprpolkitagent ]]; then
            export QT_QUICK_CONTROLS_STYLE=org.hyprland.style
        fi
        exec "$file"
    fi
done

echo "No Polkit authentication agent found" >&2
exit 1
