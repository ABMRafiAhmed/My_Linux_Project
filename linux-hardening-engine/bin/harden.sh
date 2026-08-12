#!/usr/bin/env bash
set -euo pipefail
#check the effective user is root or not
if [ "$EUID" -ne 0 ]; then 
   echo "[-] ERROR: This script must be executed with root previleges." >&2
   exit 1
fi
echo "[+] Root previlege is confirmed. Starting hardening engine ...."

echo "[*] Applying kernel security parameters..."

SYSCTL_TARGET="/etc/sysctl.d/99-security.conf"

cat << 'SYSCTL_EOF' > "$SYSCTL_TARGET"

# Three crtitical network kernel parameter to protect server
net.ipv4.ip_forward = 0
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
SYSCTL_EOF
#instructs kernel to read the configuration file and update live memory in proc  > discard stdout so that it wont be flooded with kernel output 
sysctl --system > /dev/null

echo "[+] Kernel parameter applied successfully."

echo "[*] Hardening SSH daemon configuration..."

SSHD_CONFIG="/etc/ssh/sshd_config"
BACKUP_CONFIG="/etc/ssh/sshd_config.bak.$(date +%F_%T)"

#create a backup config before modifying
cp "$SSHD_CONFIG" "$BACKUP_CONFIG"

# Three fundamental Vulnerabilities
# 1. disable root login
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/g' "$SSHD_CONFIG"

# 2. disable password authentication (force ssh key authentication)
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/g' "$SSHD_CONFIG"

# 3. Disable empty password
sed -i 's/^#\?PermitEmptyPasswords.*/PermitEmptyPasswords no/g' "$SSHD_CONFIG"

# Test the configuration before restarting service

if sshd -t; then
     echo "[+] SSH configuration syntax verified."
     systemctl restart ssh || systemctl restart sshd
     echo "[+] SSH daemon restarted successfully."
else
     echo "[-] ERROR: SSH syntax check failed! Restoring backup..." >&2
     cp "$BACKUP_CONFIG" "$SSHD_CONFIG"
     exit 1
fi



echo "[*] Configuring host firewall baseline......"

#install  ufw if missing 
if ! command -v ufw &> /dev/null; then 
     echo "[*] UFW not detected. Installing...."
     apt-get update -y && apt-get install ufw -y 
fi

# baseline policies
ufw default deny incoming
ufw default allow outgoing

# permit SSH explicitly
ufw allow 22/tcp comment 'OpenSSH Server'

#enable firewall bypassing
ufw --force enable

echo "[+] Firewall baseline applied and active."




echo "[*] Hardening sensitive system file permissions...."
# enfore strict ownership and file permission
chown root:root /etc/passwd /etc/shadow /etc/gshadow /etc/group
chmod 644 /etc/passwd
chmod 644 /etc/group
chmod 600 /etc/shadow
chmod 600 /etc/gshadow

echo "[+] Critical auth file permission locked down."

#scan and audit SUID/SGID binaries on the system.
echo  "[*] Auditing SUID binaries on the system..."
SUID_LOG="/var/log/suid_audit.log"

#search entire root filesystem for SUID files and write list to log
find / -xdev \( -perm -4000 -o -perm -2000 \) -type f 2>/dev/null > "$SUID_LOG"
echo "[*] SUID/SGID binary scan logged to $SUID_LOG."
