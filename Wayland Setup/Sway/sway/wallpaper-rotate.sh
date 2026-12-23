#!/usr/bin/env bash
# One process per Sway session; use Sway's native swaybg integration.
set -u
: "${SWAYSOCK:?Run inside Sway}"
exec 9>"${XDG_RUNTIME_DIR:?}/wallpaper-${SWAYSOCK##*/}.lock"
flock -w 15 9 || exit 1

folder=/mnt/HDD/.wp
previous=''

while swaymsg -t get_outputs 9>&- >/dev/null 2>&1; do
    mapfile -d '' -t images < <(
        find "$folder" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0 9>&- 2>/dev/null
    )
    if ((${#images[@]})); then
        candidates=()
        for path in "${images[@]}"; do
            [[ $path == "$previous" ]] || candidates+=("$path")
        done
        ((${#candidates[@]})) || candidates=("${images[@]}")
        if IFS= read -r -d '' image < <(printf '%s\0' "${candidates[@]}" | shuf -z -n 1 9>&-); then
            escaped=${image//\\/\\\\}
            escaped=${escaped//\"/\\\"}
            if swaymsg "output * bg \"$escaped\" fill" 9>&- >/dev/null 2>&1; then
                previous=$image
                sleep 3600 9>&-
                continue
            fi
        fi
    fi
    sleep 60 9>&-
done
