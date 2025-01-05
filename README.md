# Linux Security Toolkit

A collection of bash scripts and tools for Linux system hardening, network analysis, and security monitoring.

## Contents

### hardening/
- `system_hardening.sh` — Automated CIS Benchmark hardening for Ubuntu/Debian
- `ssh_hardening.sh` — SSH configuration security hardening
- `firewall_setup.sh` — iptables ruleset for server protection

### network/
- `network_scan.sh` — Local network discovery using nmap
- `traffic_monitor.sh` — Real-time traffic analysis with tcpdump
- `dns_recon.sh` — DNS enumeration and analysis

### monitoring/
- `log_monitor.sh` — Real-time log monitoring and alerting
- `process_monitor.sh` — Suspicious process detection
- `integrity_check.sh` — File integrity monitoring with SHA256

## Usage
```bash
chmod +x hardening/system_hardening.sh
sudo ./hardening/system_hardening.sh
```

## Warning
Always test in a VM before running on production systems.
