#!/bin/bash
read -r value < /sys/class/hwmon/hwmon4/temp1_input || exit 1
[[ $value =~ ^-?[0-9]+$ ]] || exit 1
printf '%d\n' "$(( (value + 500) / 1000 ))"
