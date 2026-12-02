#!/bin/bash
set -euo pipefail
mode=${1:---now}
geometry=
case "$mode" in
    --now) ;;
    --area|--annotate) geometry=$(slurp) || exit 0; [[ -n "$geometry" ]] || exit 0 ;;
    --active)
        geometry=$(hyprctl -j activewindow | jq -er '
            select(.mapped == true and .size[0] > 0 and .size[1] > 0) |
            "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"') || exit 1 ;;
    *) echo "Usage: $0 [--now|--area|--active|--annotate]" >&2; exit 2 ;;
esac
pictures=$(xdg-user-dir PICTURES)
[[ -n "$pictures" ]] || { echo "Pictures directory unavailable" >&2; exit 1; }
mkdir -p -- "$pictures/Screenshots"
if [[ "$mode" == --annotate ]]; then
    # Edit in satty; Enter copies and saves, Esc discards.
    grim -g "$geometry" - | satty --filename - --copy-command wl-copy \
        --output-filename "$pictures/Screenshots/screenshot_%Y-%m-%d_%H-%M-%S.png" \
        --actions-on-enter save-to-clipboard --actions-on-enter save-to-file --early-exit
    exit
fi
file=$(mktemp "$pictures/Screenshots/screenshot_$(date +%Y-%m-%d_%H-%M-%S)_XXXXXX.png")
trap 'rm -f -- "$file"' EXIT
if [[ -n "$geometry" ]]; then grim -g "$geometry" "$file"; else grim "$file"; fi
trap - EXIT
wl-copy --type image/png < "$file"
action=$(timeout 5 notify-send -t 5000 -A open=Open \
    -h string:x-canonical-private-synchronous:shot-notify \
    --app-name=Screenshot "Screenshot taken" "$file") || action=
if [[ "$action" == open ]]; then xdg-open "$file"; fi
