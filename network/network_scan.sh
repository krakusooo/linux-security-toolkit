#!/bin/bash
# Local network discovery
# Usage: ./network_scan.sh [interface]

IFACE="${1:-eth0}"
IP=$(ip -4 addr show "$IFACE" | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
SUBNET=$(ip -4 addr show "$IFACE" | grep -oP '(?<=inet\s)\d+(\.\d+){3}/\d+')

echo "[*] Interface: $IFACE | IP: $IP"
echo "[*] Scanning subnet: $SUBNET"
echo ""

if ! command -v nmap &>/dev/null; then
    echo "nmap not found. Install: sudo apt install nmap"
    exit 1
fi

nmap -sn "$SUBNET" -oG - | awk '/Up$/{print $2, $3}' | while read ip name; do
    echo "  [HOST] $ip $name"
done

echo ""
echo "[*] Detailed scan of discovered hosts:"
nmap -sV --open -T4 "$SUBNET" --top-ports 100 2>/dev/null | \
    grep -E "^Nmap scan|open|Host:"
