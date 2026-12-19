#!/bin/bash
kind=$1
shift
"$@" | while IFS= read -r value; do
    if [[ $value =~ ^([0-9]+)(%?)$ ]]; then
        number=$((10#${BASH_REMATCH[1]}))
        if (( number >= 90 )); then
            printf "<span foreground='#F87171'>%s</span>\n" "$value"
        elif { [[ $kind == memory ]] && (( number > 75 )); } || { [[ $kind == temperature ]] && (( number >= 80 )); }; then
            printf "<span foreground='#D4A72C'>%s</span>\n" "$value"
        else
            printf '%s\n' "$value"
        fi
    else
        printf '%s\n' "$value"
    fi
done
