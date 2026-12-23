#!/usr/bin/env bash

# Stop session-specific clients.
for name in gammastep swayidle; do
    while read -r pid; do
        [[ -r /proc/$pid/environ ]] || continue
        if grep -zFxq "SWAYSOCK=$SWAYSOCK" /proc/"$pid"/environ; then
            kill -TERM "$pid" 2>/dev/null
        fi
    done < <(pgrep -u "$UID" -x "$name")
done

# Request asynchronous portal shutdown.
systemctl --user stop --no-block \
    xdg-desktop-portal.service \
    xdg-desktop-portal-gtk.service

exec swaymsg exit
