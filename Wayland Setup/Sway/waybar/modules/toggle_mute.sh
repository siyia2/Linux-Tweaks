#!/bin/bash

# Toggle output mute and always mute the current default microphone.
pactl set-sink-mute @DEFAULT_SINK@ toggle || exit 1
pactl set-source-mute @DEFAULT_SOURCE@ 1
