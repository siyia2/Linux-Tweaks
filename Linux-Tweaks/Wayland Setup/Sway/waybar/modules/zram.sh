#!/bin/bash
awk '/^SwapTotal:/ {t=$2} /^SwapFree:/ {f=$2} END {if(t>0) printf "%d%%\n",100*(t-f)/t; else print "0%"}' /proc/meminfo
