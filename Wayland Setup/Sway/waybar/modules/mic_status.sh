#!/bin/bash
case $(LC_ALL=C pactl get-source-mute @DEFAULT_SOURCE@ 2>/dev/null) in
  'Mute: yes') printf '%s\n' '{"text":"🟢","tooltip":"Microphone: Muted\nClick to unmute"}';;
  'Mute: no') printf '%s\n' '{"text":"🎙️","tooltip":"Microphone: Unmuted\nClick to mute"}';;
  *) printf '%s\n' '{"text":"—","tooltip":"Microphone: Status unavailable\nClick to toggle microphone mute"}';;
esac
