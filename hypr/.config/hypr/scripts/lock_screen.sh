#!/bin/bash
exec 9>"${XDG_RUNTIME_DIR:?}/hypr-lock.lock"
flock -n 9 || exit 0
pgrep -u "$UID" -x hyprlock >/dev/null || hyprlock -q
