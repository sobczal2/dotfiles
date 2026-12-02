#!/bin/bash
# List every Hyprland binding that has a description, in rofi.
set -euo pipefail
pgrep -x rofi >/dev/null && exit 0
hyprctl binds -j | jq -r '
    def has($bit): ((.modmask / $bit | floor) % 2) == 1;
    def keyname:
        if .key != "" then .key
        elif .keycode == 49 then "`"
        elif .keycode == 19 then "0"
        elif .keycode >= 10 and .keycode <= 18 then "\(.keycode - 9)"
        else "code:\(.keycode)" end;
    .[] | select(.description != "") |
    ([ (if has(64) then "SUPER" else empty end), (if has(4) then "CTRL" else empty end),
       (if has(8) then "ALT" else empty end), (if has(1) then "SHIFT" else empty end), keyname ]
     | join(" + ")) as $combo | "\($combo)\t\(.description)"' |
    column -t -s $'\t' |
    rofi -dmenu -i -p keybinds -no-custom >/dev/null || true
