#!/bin/bash
version=$(LC_ALL=C glxinfo -B 2>/dev/null | sed -n 's/^ *Version: *//p' | head -n1)
printf '%s\nMesa graphics driver: %s\n' "${version:-—}" "${version:-Unavailable}"
