#!/usr/bin/env bash
# Stop session clients before disconnecting the compositor.
for name in waybar gammastep swayidle; do
    while read -r pid; do
        [[ -r /proc/$pid/environ ]] || continue
        if grep -zFxq "SWAYSOCK=$SWAYSOCK" /proc/"$pid"/environ; then
            kill -TERM "$pid" 2>/dev/null || continue
            for ((i=0; i<20; i++)); do
                kill -0 "$pid" 2>/dev/null || break
                sleep 0.05
            done
        fi
    done < <(pgrep -u "$UID" -x "$name")
done
systemctl --user stop xdg-desktop-portal.service \
    xdg-desktop-portal-gtk.service
exec swaymsg exit
