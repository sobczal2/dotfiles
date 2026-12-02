#!/bin/bash
# Waybar custom/gpu: NVIDIA utilisation and temperature. Hidden when there is no NVIDIA GPU.
command -v nvidia-smi >/dev/null || exit 0
IFS=', ' read -r util temp mem_used mem_total < <(nvidia-smi \
    --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits) || exit 0
temp=${temp%.*}
class=normal
(( temp >= 80 )) && class=hot
printf '{"text":"%s%% %s°C","tooltip":"VRAM %s / %s MiB","class":"%s"}\n' "$util" "$temp" "$mem_used" "$mem_total" "$class"
