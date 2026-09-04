#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
for file in hyprland.lua configs/*.lua configs/profiles/*.lua; do luac -p "$file"; done
for file in scripts/*.sh; do bash -n "$file"; done
lua tests/profile.lua
python3 tests/test_helpers.py
python3 - <<'PY'
import tomllib
from pathlib import Path
from pyprland.plugins.scratchpads import Extension
config = tomllib.loads(Path('pyprland.toml').read_text())
errors = Extension.validate_config_static('scratchpads', config['scratchpads'])
assert not errors, errors
print('Pypr schema OK')
PY
for profile in auto desktop laptop; do
    HYPRLAND_PROFILE=$profile lua tests/config.lua
    HYPRLAND_PROFILE=$profile Hyprland --verify-config -c "$PWD/hyprland.lua"
done
for trial in refresh cursor scanout; do
    HYPRLAND_PROFILE=desktop HYPRLAND_DISPLAY_TRIAL=$trial lua tests/config.lua
    HYPRLAND_PROFILE=desktop HYPRLAND_DISPLAY_TRIAL=$trial Hyprland --verify-config -c "$PWD/hyprland.lua"
done
