#!/bin/bash
# SSH Hardening Script
# Backup original: /etc/ssh/sshd_config.bak

SSHD_CONFIG="/etc/ssh/sshd_config"
cp "$SSHD_CONFIG" "${SSHD_CONFIG}.bak"

apply_setting() {
    local key="$1" val="$2"
    if grep -q "^$key" "$SSHD_CONFIG"; then
        sed -i "s/^$key.*/$key $val/" "$SSHD_CONFIG"
    else
        echo "$key $val" >> "$SSHD_CONFIG"
    fi
}

apply_setting "Protocol" "2"
apply_setting "PermitRootLogin" "no"
apply_setting "PasswordAuthentication" "no"
apply_setting "PermitEmptyPasswords" "no"
apply_setting "X11Forwarding" "no"
apply_setting "MaxAuthTries" "3"
apply_setting "LoginGraceTime" "30"
apply_setting "ClientAliveInterval" "300"
apply_setting "ClientAliveCountMax" "2"
apply_setting "AllowAgentForwarding" "no"

sshd -t && echo "SSH config OK — restart sshd to apply" || echo "Config error — check sshd_config"
