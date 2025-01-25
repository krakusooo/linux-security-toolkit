#!/bin/bash
# Setup auditd rules for security monitoring

apt-get install -y auditd audispd-plugins 2>/dev/null || \
yum install -y audit audit-libs 2>/dev/null

cat > /etc/audit/rules.d/security.rules << 'RULES'
# Delete all existing rules
-D
# Buffer size
-b 8192
# Failure mode
-f 1

# Monitor authentication
-w /etc/passwd -p wa -k identity
-w /etc/group -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/sudoers -p wa -k sudoers

# Monitor SSH
-w /etc/ssh/sshd_config -p wa -k sshd_config

# Monitor login/logout
-w /var/log/faillog -p wa -k logins
-w /var/log/lastlog -p wa -k logins
-w /var/run/utmp -p wa -k session

# Monitor privilege escalation
-a always,exit -F arch=b64 -S setuid -k privilege_escalation
-a always,exit -F arch=b64 -S setgid -k privilege_escalation

# Monitor network config changes
-a always,exit -F arch=b64 -S sethostname -S setdomainname -k network_config
-w /etc/hosts -p wa -k network_config

# Monitor cron
-w /etc/cron.allow -p wa -k cron
-w /etc/cron.deny -p wa -k cron
-w /var/spool/cron -p wa -k cron
RULES

service auditd restart
echo "[*] Auditd configured and started"
