#!/bin/bash
# CIS Benchmark — Ubuntu/Debian System Hardening
# Usage: sudo ./system_hardening.sh

set -e
LOG="/var/log/hardening_$(date +%Y%m%d).log"

log() { echo "[$(date +%H:%M:%S)] $1" | tee -a "$LOG"; }

check_root() {
    [[ $EUID -ne 0 ]] && { echo "Run as root"; exit 1; }
}

disable_unused_filesystems() {
    log "Disabling unused filesystems..."
    for fs in cramfs freevxfs jffs2 hfs hfsplus squashfs udf; do
        echo "install $fs /bin/true" >> /etc/modprobe.d/disable-filesystems.conf
    done
}

secure_shared_memory() {
    log "Securing shared memory..."
    echo "tmpfs /run/shm tmpfs defaults,noexec,nosuid,nodev 0 0" >> /etc/fstab
}

harden_kernel_params() {
    log "Hardening kernel parameters..."
    cat >> /etc/sysctl.d/99-hardening.conf << 'SYSCTL'
# IP Spoofing protection
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
# Ignore ICMP redirects
net.ipv4.conf.all.accept_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
# Disable IP source routing
net.ipv4.conf.all.accept_source_route = 0
# Log suspicious packets
net.ipv4.conf.all.log_martians = 1
# Disable IPv6 if not needed
net.ipv6.conf.all.disable_ipv6 = 1
SYSCTL
    sysctl -p /etc/sysctl.d/99-hardening.conf >> "$LOG" 2>&1
}

check_root
log "=== Starting system hardening ==="
disable_unused_filesystems
secure_shared_memory
harden_kernel_params
log "=== Hardening complete. Review: $LOG ==="
