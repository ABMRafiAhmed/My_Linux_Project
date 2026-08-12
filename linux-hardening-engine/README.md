# Automated Linux Security Hardening Engine

A production-ready Bash automation engine designed to enforce baseline security controls, kernel parameter hardening, SSH lockdown, host firewall rules, and permission audits on Debian/Ubuntu Linux systems.

## Features & Threat Mitigation

| Module | Scope | Technical Action | Threat Mitigated |
| :--- | :--- | :--- | :--- |
| **0. Safety Guard** | Execution Safety | Enforces `set -euo pipefail` and `$EUID == 0` root check | Script failure propagation & unprivileged execution |
| **1. Kernel Hardening** | Runtime Memory (`/proc`) | Disables IP forwarding, ICMP redirects; enables `tcp_syncookies` via `/etc/sysctl.d/` | SYN Flood DoS, Man-in-the-Middle (MitM) route spoofing |
| **2. SSH Lockdown** | Remote Access (`sshd`) | Disables `PermitRootLogin`, `PasswordAuthentication`, enforces key-based auth | Remote brute-force attacks & password compromise |
| **3. Host Firewall** | Packet Filtering (`ufw`) | Enforces `default deny incoming`, `default allow outgoing`, opens port `22/tcp` | Unwanted port exposure & unauthorized inbound traffic |
| **4. Permission Audit** | Local Filesystem | Restricts `/etc/shadow` to `600`, audits SUID/SGID binaries to `/var/log/suid_audit.log` | Privilege escalation & offline credential hash cracking |

## Directory Structure

```text
linux-hardening-engine/
├── bin/
│   └── harden.sh      # Core hardening execution script
└── README.md          # Project documentation




