#!/usr/bin/env bash

battery=$(bluetoothctl info 40:72:18:2B:75:18 | awk -F '[()]' '/Battery Percentage/ {print $2; exit}')
if [[ ! $battery =~ ^[0-9]{1,3}$ ]] || (( 10#$battery > 100 )); then
    printf '%s\n' '{"text":"","tooltip":"Bluetooth battery unavailable\nClick to open Bluetooth Manager","class":"unavailable"}'
    exit 0
fi
battery=$((10#$battery))
if (( battery < 15 )); then
    state=critical
elif (( battery < 40 )); then
    state=low
else
    state=normal
fi
printf '{"text":"%s","tooltip":"Bluetooth battery: %s%%\\nClick to open Bluetooth Manager","class":"%s"}\n' "$battery" "$battery" "$state"
