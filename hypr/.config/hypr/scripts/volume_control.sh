#!/bin/bash
set -euo pipefail
source_args=()
label=Volume
case "${1:---get}" in
    --toggle-mic|--mic-inc|--mic-dec|--get-mic) source_args=(--default-source); label=Microphone ;;
esac
notify_volume() {
    local volume muted
    volume=$(pamixer "${source_args[@]}" --get-volume)
    muted=$(pamixer "${source_args[@]}" --get-mute)
    if [[ "$muted" == true ]]; then
        notify-send -e --app-name="Volume control" -u low \
            -h "string:x-canonical-private-synchronous:${label}_notif" "$label" Muted
    else
        notify-send -e --app-name="Volume control" -u low \
            -h "string:x-canonical-private-synchronous:${label}_notif" \
            -h "int:value:$volume" "$label" "$volume %"
    fi
}
case "${1:---get}" in
    --get|--get-mic)
        if [[ $(pamixer "${source_args[@]}" --get-mute) == true ]]; then echo Muted
        else printf '%s %%\n' "$(pamixer "${source_args[@]}" --get-volume)"; fi
        exit ;;
    --toggle|--toggle-mic) pamixer "${source_args[@]}" -t ;;
    --inc|--mic-inc|--dec|--mic-dec)
        if [[ $(pamixer "${source_args[@]}" --get-mute) == true ]]; then
            pamixer "${source_args[@]}" -u
        else
            case "$1" in
                --inc) pamixer -i 5 --allow-boost ;;
                --mic-inc) pamixer --default-source -i 5 ;;
                *) pamixer "${source_args[@]}" -d 5 ;;
            esac
        fi ;;
    *) echo "Unknown volume action: $1" >&2; exit 2 ;;
esac
notify_volume
