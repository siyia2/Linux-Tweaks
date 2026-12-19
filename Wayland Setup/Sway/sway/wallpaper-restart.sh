#!/usr/bin/env bash

pkill -TERM -u "$UID" -f '^bash .*/wallpaper-rotate\.sh$' || true
exec "$HOME/.config/sway/wallpaper-rotate.sh"
