#!/bin/bash
# Real-time log monitor with alerting
# Usage: ./log_monitor.sh [logfile]

LOG="${1:-/var/log/auth.log}"
ALERT_THRESHOLD=5
WINDOW=60  # seconds

declare -A fail_count
declare -A last_seen

echo "[*] Monitoring: $LOG"
echo "[*] Alert threshold: $ALERT_THRESHOLD failures in ${WINDOW}s"
echo ""

tail -Fn0 "$LOG" | while read line; do
    # Detect failed SSH logins
    if echo "$line" | grep -qE "Failed password|Invalid user"; then
        IP=$(echo "$line" | grep -oE '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}')
        [[ -z "$IP" ]] && continue
        NOW=$(date +%s)
        fail_count[$IP]=$(( ${fail_count[$IP]:-0} + 1 ))
        last_seen[$IP]=$NOW

        if (( ${fail_count[$IP]} >= ALERT_THRESHOLD )); then
            echo "[ALERT $(date +%H:%M:%S)] Brute force detected from $IP (${fail_count[$IP]} attempts)"
            echo "[ACTION] Consider: iptables -A INPUT -s $IP -j DROP"
            fail_count[$IP]=0
        fi
    fi
done
