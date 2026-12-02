#!/bin/bash
# Static checks: Lua/shell syntax, config behavior with a mocked `hl`, helper
# scripts with mocked tools, and Hyprland's own parser for every profile.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
for file in hyprland.lua configs/*.lua configs/profiles/*.lua; do luac -p "$file"; done
for file in scripts/*.sh; do bash -n "$file"; done
lua tests/profile.lua
python3 tests/test_helpers.py
for profile in auto desktop laptop; do
    HYPRLAND_PROFILE=$profile lua tests/config.lua
    HYPRLAND_PROFILE=$profile Hyprland --verify-config -c "$PWD/hyprland.lua" 2>&1 |
        sed -n '/parsing result/,$p' | grep -qx 'config ok' ||
        { echo "Hyprland rejected the config ($profile)" >&2; exit 1; }
    echo "Hyprland parser OK: $profile"
done
