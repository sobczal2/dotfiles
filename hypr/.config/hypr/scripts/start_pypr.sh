#!/bin/bash
set -eu
config=${XDG_CONFIG_HOME:-$HOME/.config}/hypr/pyprland.toml
exec 9>"${XDG_RUNTIME_DIR:?}/hypr-pypr.lock"
flock -n 9 || exit 0
# Pypr also checks its own socket; do not terminate apps to claim them.
exec pypr --config "$config"
