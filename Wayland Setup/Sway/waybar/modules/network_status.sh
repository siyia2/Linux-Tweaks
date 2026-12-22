#!/usr/bin/env bash
export LC_ALL=C
iface=enp5s0
base=/sys/class/net/$iface
prev_rx=0 prev_tx=0 prev_time=0
rate() {
    awk -v n="$1" 'BEGIN { if(n>=1000000) printf "%.1f MB/s",n/1000000; else if(n>=1000) printf "%.1f KB/s",n/1000; else printf "%.0f B/s",n }'
}
state_dir=$(mktemp -d) || exit 1
state=$state_dir/status
probe_pid=
stop_probe() {
    if [[ -n $probe_pid ]]; then
        kill "$probe_pid" 2>/dev/null || :
        wait "$probe_pid" 2>/dev/null || :
        probe_pid=
    fi
    rm -f "$state" "$state.tmp"
}
trap 'stop_probe; rm -rf "$state_dir"' EXIT
trap 'exit 0' TERM INT HUP
probe_loop() {
    local a b sleeper ok start delay
    trap 'kill "$a" "$b" "$sleeper" 2>/dev/null || :; exit 0' TERM INT HUP
    while :; do
        start=$SECONDS
        curl -fsS --connect-timeout 2 --max-time 3 https://www.cloudflare.com/cdn-cgi/trace >/dev/null 2>&1 & a=$!
        curl -fsS --connect-timeout 2 --max-time 3 https://connectivitycheck.gstatic.com/generate_204 >/dev/null 2>&1 & b=$!
        ok=0
        wait "$a" && ok=1
        wait "$b" && ok=1
        printf '%s\n' "$ok" > "$state.tmp"
        mv -f "$state.tmp" "$state"
        delay=$((10 - (SECONDS - start)))
        if (( delay > 0 )); then sleep "$delay" & sleeper=$!; wait "$sleeper"; fi
    done
}
while :; do
    carrier=0
    if [[ -r $base/carrier ]]; then
        { read -r carrier < "$base/carrier"; } 2>/dev/null || carrier=0
    fi
    if [[ $carrier != 1 ]]; then
        printf '%s\n' '{"text":"⛓️‍💥","class":"disconnected","tooltip":"Network connection\nStatus: Disconnected\nNo active connection on the configured interface."}'
        if [[ -n $probe_pid ]]; then stop_probe; fi
        prev_time=0
    else
        if [[ -z $probe_pid ]]; then
            probe_loop &
            probe_pid=$!
        fi
        class=connected status=Connected icon=🔗
        if [[ -r $state ]]; then
            read -r result < "$state"
            if [[ $result == 0 ]]; then class=no-internet status='No Internet access' icon='🔗!'; fi
        fi
        ipaddr=$(ip -o -4 addr show dev "$iface" scope global | awk 'NR==1 {print $4}')
        read -r rx < "$base/statistics/rx_bytes" || rx=0
        read -r tx < "$base/statistics/tx_bytes" || tx=0
        read -r uptime _ < /proc/uptime
        now=${uptime/./}
        now=$((10#$now))
        down=0 up=0
        if (( prev_time > 0 && now > prev_time && rx >= prev_rx && tx >= prev_tx )); then
            down=$(( (rx-prev_rx)*100/(now-prev_time) ))
            up=$(( (tx-prev_tx)*100/(now-prev_time) ))
        fi
        prev_rx=$rx prev_tx=$tx prev_time=$now
        printf '{"text":"%s","class":"%s","tooltip":"Wired network\\nStatus: %s\\nInterface: %s\\nLocal IP address: %s\\nDownload: %s\\nUpload: %s"}\n' "$icon" "$class" "$status" "$iface" "${ipaddr:-Unavailable}" "$(rate "$down")" "$(rate "$up")"
    fi
    sleep 2
done
