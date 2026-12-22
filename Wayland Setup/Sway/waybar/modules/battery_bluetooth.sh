#!/usr/bin/env bash

info=$(bluetoothctl info 40:72:18:2B:75:18)
battery=$(printf '%s\n' "$info" | awk -F '[()]' '/Battery Percentage/ {print $2; exit}')
if [[ ! $battery =~ ^[0-9]{1,3}$ ]] || (( 10#$battery > 100 )); then
    printf '%s\n' '{"text":"-","tooltip":"Bluetooth battery unavailable\nClick to open Bluetooth Manager","class":"unavailable"}'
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
name=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*Alias: //p' | head -n 1)
if [[ -z $name ]]; then
    name=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*Name: //p' | head -n 1)
fi
name=${name:-Bluetooth device}
# Escape device names for JSON and Pango markup without extra dependencies.
name=${name//&/\&amp;}
name=${name//</\&lt;}
name=${name//>/\&gt;}
name=${name//\\/\\\\}
name=${name//\"/\\\"}
name=${name//$'\t'/\\t}
name=${name//$'\r'/\\r}
printf '{"text":"%s%%","tooltip":"%s\\nBluetooth battery: %s%%\\nClick to open Bluetooth Manager","class":"%s"}\n' "$battery" "$name" "$battery" "$state"
