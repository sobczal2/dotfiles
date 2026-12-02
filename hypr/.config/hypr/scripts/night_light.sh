#!/bin/bash
# Night light via hyprsunset's IPC: on | off | toggle | status (prints true/false).
set -euo pipefail
warm=4500
current() { hyprctl hyprsunset temperature 2>/dev/null | grep -oE '[0-9]+' | head -1; }
is_on() { local t; t=$(current) || return 1; [[ -n $t && $t -lt 6000 ]]; }
case "${1:-toggle}" in
    on) hyprctl hyprsunset temperature "$warm" >/dev/null ;;
    off) hyprctl hyprsunset identity >/dev/null ;;
    toggle) if is_on; then "$0" off; else "$0" on; fi ;;
    status) is_on && echo true || echo false ;;
    *) echo "Usage: $0 [on|off|toggle|status]" >&2; exit 2 ;;
esac
