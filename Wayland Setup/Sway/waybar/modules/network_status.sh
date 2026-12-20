#!/usr/bin/env bash
export LC_ALL=C
iface=enp5s0
base=/sys/class/net/$iface
prev_rx=0 prev_tx=0 prev_time=0
rate() {
    awk -v n="$1" 'BEGIN { if(n>=1000000) printf "%.1f MB/s",n/1000000; else if(n>=1000) printf "%.1f KB/s",n/1000; else printf "%.0f B/s",n }'
}
while :; do
    carrier=0
    if [[ -r $base/carrier ]]; then
        { read -r carrier < "$base/carrier"; } 2>/dev/null || carrier=0
    fi
    if [[ $carrier != 1 ]]; then
        printf '%s\n' '{"text":"✖️","class":"disconnected","tooltip":"Network connection\nStatus: Disconnected\nNo active connection on the configured interface."}'
        prev_time=0
    else
        curl -fsS --connect-timeout 2 --max-time 3 https://www.cloudflare.com/cdn-cgi/trace >/dev/null 2>&1 & a=$!
        curl -fsS --connect-timeout 2 --max-time 3 https://connectivitycheck.gstatic.com/generate_204 >/dev/null 2>&1 & b=$!
        ok=0
        wait "$a" && ok=1
        wait "$b" && ok=1
        class=no-internet status='No Internet access'
        if (( ok )); then class=connected; status=Connected; fi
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
        printf '{"text":"🔗","class":"%s","tooltip":"Wired network\\nStatus: %s\\nInterface: %s\\nLocal IP address: %s\\nDownload: %s\\nUpload: %s"}\n' "$class" "$status" "$iface" "${ipaddr:-Unavailable}" "$(rate "$down")" "$(rate "$up")"
    fi
    sleep 2
done
