#!/bin/bash
# Pick an entry from the cliphist history (cliphist.service records it) and copy it.
set -euo pipefail
pgrep -x rofi >/dev/null && exit 0
choice=$(cliphist list | rofi -dmenu -p clipboard -display-columns 2) || exit 0
cliphist decode <<<"$choice" | wl-copy
