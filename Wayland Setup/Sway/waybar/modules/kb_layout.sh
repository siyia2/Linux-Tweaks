#!/bin/bash

get_layout() {
    local inputs
    inputs=$(swaymsg -t get_inputs 2>/dev/null) || return 1
    printf '%s\n' "$inputs" |
        grep 'xkb_active_layout_name' |
        head -n1 |
        sed 's/.*: "\([^"]*\)".*/\1/'
}

layout=""
while true; do
    new_layout=$(get_layout) || exit 0

    if [ "$new_layout" != "$layout" ]; then
        layout=$new_layout
        case "$layout" in
            English*) printf '%s\n' '{"text":"EN","tooltip":"Keyboard layout: English (US)\nClick or Alt+Shift: Switch"}' ;;
            Greek*) printf '%s\n' '{"text":"GR","tooltip":"Keyboard layout: Greek\nClick or Alt+Shift: Switch"}' ;;
            *) printf '%s\n' '{"text":"--","tooltip":"Keyboard layout: Unknown\nClick or Alt+Shift: Switch"}' ;;
        esac
    fi

    sleep 0.5
done
