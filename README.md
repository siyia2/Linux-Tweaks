# Linux-Tweaks

Hello, this repository aims in trying to help people (and hopefully myself too) config and optimize their linux systems mostly for daily desktop usage. I am doing my best to describe each config in simple layman's terms with instructions, so that the average user understands how to setup helpful configs for their desktop system. This repo also serves as a personal backup for my config files and systems setup.

# Current Topics:

* Configuration files


* Laptop quirks

* Optimizations

* General quirks

* Templates for scripts & services

* Utility tools

* Wayland desktop setup (currently only under Sway & Hyprland)

* Mass Deployment Script for configs | optimizations | wayland desktops


## Deployment

Run `bash /path/to/Linux-Tweaks-main/Mass_Deployment_Script.sh` as your regular user. Root operations use sudo. Existing overwritten files receive numbered backups; deployment merges configuration directories and is not transactional. Review personal configuration values before deploying, particularly paths, network settings and desktop commands. Applications must already be installed.

Optimization profiles are optional starting points, not benchmark-proven universal improvements. On upgrades, review old sysctl and udev files and stop any existing zram service before replacing it. Do not use multiple zram managers. Reboot after removing obsolete kernel settings. Local services are installed under `/etc/systemd/system` and helpers under `/usr/local/sbin`.

### Sway desktop
The Sway profile includes the Arch-inspired Waybar palette, hourly wallpaper rotation, hardware status indicators and Breeze-Dark with Adwaita Sans 11. Install the dependencies listed in `Wayland Setup/Sway/.Instructions`. The Ghostty configuration uses explicit Inconsolata family and style settings to avoid font fallback.
