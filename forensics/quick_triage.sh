#!/bin/bash
# Quick incident response triage
OUTPUT="triage_$(hostname)_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUTPUT"

echo "[*] Starting triage: $OUTPUT"

# System info
uname -a > "$OUTPUT/system_info.txt"
uptime >> "$OUTPUT/system_info.txt"
date >> "$OUTPUT/system_info.txt"

# Running processes
ps auxf > "$OUTPUT/processes.txt"

# Network connections
ss -tulnp > "$OUTPUT/network_connections.txt"
netstat -an 2>/dev/null >> "$OUTPUT/network_connections.txt"

# Active users
w > "$OUTPUT/users.txt"
last -n 50 >> "$OUTPUT/users.txt"

# Recent logins
lastlog > "$OUTPUT/lastlog.txt"

# Cron jobs
for user in $(cut -f1 -d: /etc/passwd); do
    crontab -u "$user" -l 2>/dev/null | grep -v "^#" | grep -v "^$" | \
    sed "s/^/$user: /" >> "$OUTPUT/cron_jobs.txt"
done

# SUID files
find / -perm -4000 -type f 2>/dev/null > "$OUTPUT/suid_files.txt"

# Recently modified files
find /etc /tmp /var/tmp -mtime -1 -type f 2>/dev/null > "$OUTPUT/recent_files.txt"

# Hash running binaries
ps aux | awk '{print $11}' | sort -u | while read bin; do
    [ -f "$bin" ] && sha256sum "$bin" 2>/dev/null
done > "$OUTPUT/binary_hashes.txt"

echo "[*] Triage complete: $OUTPUT/"
tar czf "${OUTPUT}.tar.gz" "$OUTPUT/"
echo "[*] Archive: ${OUTPUT}.tar.gz"
