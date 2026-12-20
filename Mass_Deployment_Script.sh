#!/usr/bin/env bash
set -u
set -o pipefail

# Resolve once, independently of the caller's working directory.
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
OPT="$ROOT/Optimizations"
CONFIG=${XDG_CONFIG_HOME:-$HOME/.config}
[[ $CONFIG = /* ]] || { echo 'XDG_CONFIG_HOME must be absolute' >&2; exit 1; }

report() {
    if "$@"; then printf 'Completed successfully.\n';
    else printf 'Failed; some changes may already have been applied.\n' >&2; fi
}

# Copy only repository entries, never arbitrary paths. Preserve overwritten files.
deploy_entry() {
    local source=$1 target=$2
    mkdir -p -- "$(dirname -- "$target")" || return
    cp -R --backup=numbered -- "$source" "$target"
}

deploy_configs() {
    local name target
    local -a names
    if [[ $# = 1 && $1 = A ]]; then
        names=(); for name in "$ROOT/Configs/"*; do names+=("${name##*/}"); done
    else names=("$@"); fi
    for name in "${names[@]}"; do
        [[ $name != .* && $name != */* && -e "$ROOT/Configs/$name" ]] || {
            printf 'Unknown configuration: %s\n' "$name" >&2; return 1;
        }
    done
    for name in "${names[@]}"; do
        case $name in
            .zshrc|.rtorrent.rc) target="$HOME/$name" ;;
            *) target="$CONFIG/$name" ;;
        esac
        # Copy into parent to merge existing directories without nesting them.
        if [[ -d "$ROOT/Configs/$name" ]]; then
            mkdir -p -- "$CONFIG" || return
            cp -R --backup=numbered -- "$ROOT/Configs/$name" "$CONFIG/" || return
        else deploy_entry "$ROOT/Configs/$name" "$target" || return; fi
    done
}

deploy_wayland() {
    local entry
    mkdir -p -- "$CONFIG" || return
    for entry in "$ROOT/Wayland Setup/$1/"*; do
        cp -R --backup=numbered -- "$entry" "$CONFIG/" || return
    done
    if [[ $1 = Sway ]]; then
        chmod +x -- "$CONFIG/sway/wallpaper-rotate.sh" "$CONFIG/waybar/modules/"*.sh \
            "$CONFIG/waybar/modules/arc_gpu_usage" "$CONFIG/waybar/modules/arc_vram_usage" || return
    fi
}

root_install() {
    sudo install -D -b --backup=numbered -o root -g root -m "$1" -- "$2" "$3"
}

io_cache() {
    local profile=$1 dir="$OPT/IO-Schedulers-Cache-Configs"
    root_install 644 "$dir/60-ioschedulers.rules" /etc/udev/rules.d/60-ioschedulers.rules &&
    root_install 644 "$dir/$profile" /etc/sysctl.d/90-linux-tweaks.conf &&
    sudo sysctl -p /etc/sysctl.d/90-linux-tweaks.conf &&
    sudo udevadm control --reload-rules || return
    echo 'Scheduler rules apply to new devices and at reboot.'
    echo 'Check for older conflicting settings in /etc/sysctl.d/99-sysctl.conf and 61-nvme.rules.'
}

install_service() {
    local dir=$1 name=$2
    if [[ $name = zram ]] && sudo systemctl is-active --quiet zram.service; then
        echo "Stop the existing zram service safely before replacing it." >&2; return 1
    fi
    root_install 755 "$OPT/$dir/$name" "/usr/local/sbin/linux-tweaks-$name" &&
    root_install 644 "$OPT/$dir/$name.service" "/etc/systemd/system/$name.service" &&
    sudo systemctl daemon-reload &&
    sudo systemctl enable --now "$name.service"
}

if (( EUID == 0 )); then
    echo 'Run as your regular user; root operations use sudo.' >&2
    exit 1
fi
while true; do
    printf '\nLinux Tweaks\n1. User configurations\n2. Wayland desktop\n3. I/O and cache\n4. MGLRU\n5. ZRAM\n6. Exit\n'
    read -rp 'Choice: ' choice || exit 0
    case $choice in
        1) printf '%s\n' "$ROOT/Configs/"* | sed 's|.*/||'
           read -ra names -p 'Names separated by spaces, A for all, Enter to return: ' || exit 0
           ((${#names[@]})) && report deploy_configs "${names[@]}" ;;
        2) read -rp '1. Hyprland  2. Sway: ' desktop || exit 0
           case $desktop in 1) report deploy_wayland Hyprland;; 2) report deploy_wayland Sway;; esac ;;
        3) read -rp '1. Regular  2. Low RAM (with swap): ' profile || exit 0
           case $profile in 1) report io_cache sysctl.conf;; 2) report io_cache sysctl_low_ram.conf;; esac ;;
        4) report install_service MGLRU mglru ;;
        5) report install_service Zram zram ;;
        6|q|'') exit 0 ;;
        *) echo 'Invalid choice.' ;;
    esac
done
