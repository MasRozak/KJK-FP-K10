#!/bin/bash

# ========================================
# SSH SERVER SETUP - ServerJarkom
# ========================================
# Script ini akan menginstall dan mengkonfigurasi SSH server
# di ServerJarkom (10.20.14.3)

echo "========================================"
echo "SSH Server Setup - ServerJarkom"
echo "IP: 10.20.14.3"
echo "========================================"
echo ""

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Error: Script ini harus dijalankan sebagai root${NC}"
    echo "Usage: sudo bash server_jarkom_ssh.sh"
    exit 1
fi

echo -e "${BLUE}[STEP 1] Update package list${NC}"
apt update -y

echo ""
echo -e "${BLUE}[STEP 2] Install OpenSSH Server${NC}"
apt install -y openssh-server

echo ""
echo -e "${BLUE}[STEP 3] Konfigurasi SSH Server${NC}"

# Backup konfigurasi original
if [ ! -f /etc/ssh/sshd_config.backup ]; then
    cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
    echo -e "${GREEN}✓ Backup konfigurasi SSH dibuat${NC}"
fi

# Konfigurasi SSH dengan keamanan yang lebih baik
cat > /etc/ssh/sshd_config << 'EOF'
# SSH Server Configuration - ServerJarkom
# Port dan Listen Address
Port 22
#AddressFamily any
ListenAddress 0.0.0.0

# Host Keys
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

# Logging
SyslogFacility AUTH
LogLevel INFO

# Authentication
LoginGraceTime 2m
PermitRootLogin yes
StrictModes yes
MaxAuthTries 6
MaxSessions 10

# Public key authentication
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys

# Password authentication
PasswordAuthentication yes
PermitEmptyPasswords no

# Challenge-response authentication
KbdInteractiveAuthentication no

# Kerberos options
KerberosAuthentication no

# GSSAPI options
GSSAPIAuthentication no

# PAM authentication
UsePAM yes

# Allow client to pass locale environment variables
AcceptEnv LANG LC_*

# Subsystem
Subsystem sftp /usr/lib/openssh/sftp-server

# Print MOTD
PrintMotd no
PrintLastLog yes

# TCP Keep Alive
TCPKeepAlive yes

# Banner
Banner /etc/ssh/banner.txt

# Access Control - Hanya untuk Admin dan Akademik
# Akan dikontrol oleh firewall di gns3-ubuntu-1
AllowUsers root admin jarkom

# X11 Forwarding
X11Forwarding yes
X11DisplayOffset 10
EOF

echo -e "${GREEN}✓ Konfigurasi SSH telah diupdate${NC}"

echo ""
echo -e "${BLUE}[STEP 4] Membuat SSH Banner${NC}"

cat > /etc/ssh/banner.txt << 'EOF'
#######################################################
#                                                     #
#     SERVER JARKOM - SUBNET AKADEMIK                 #
#     IP: 10.20.14.3                                  #
#                                                     #
#     AUTHORIZED ACCESS ONLY                          #
#     Akses hanya untuk:                              #
#     - Admin (10.20.16.0/24)                         #
#     - Akademik (10.20.14.0/24)                      #
#                                                     #
#     All connections are monitored and recorded      #
#     Disconnect IMMEDIATELY if you are not           #
#     an authorized user!                             #
#                                                     #
#######################################################
EOF

echo -e "${GREEN}✓ SSH Banner telah dibuat${NC}"

echo ""
echo -e "${BLUE}[STEP 5] Membuat user untuk testing${NC}"

# Membuat user admin jika belum ada
if ! id -u admin > /dev/null 2>&1; then
    useradd -m -s /bin/bash admin
    echo "admin:admin123" | chpasswd
    echo -e "${GREEN}✓ User 'admin' telah dibuat (password: admin123)${NC}"
else
    echo -e "${YELLOW}User 'admin' sudah ada${NC}"
fi

# Membuat user jarkom jika belum ada
if ! id -u jarkom > /dev/null 2>&1; then
    useradd -m -s /bin/bash jarkom
    echo "jarkom:jarkom123" | chpasswd
    echo -e "${GREEN}✓ User 'jarkom' telah dibuat (password: jarkom123)${NC}"
else
    echo -e "${YELLOW}User 'jarkom' sudah ada${NC}"
fi

echo ""
echo -e "${BLUE}[STEP 6] Enable dan Start SSH Service${NC}"

# Enable SSH service
systemctl enable ssh

# Restart SSH service
systemctl restart ssh

# Check status
if systemctl is-active --quiet ssh; then
    echo -e "${GREEN}✓ SSH Server berhasil dijalankan${NC}"
else
    echo -e "${RED}✗ SSH Server gagal dijalankan${NC}"
    systemctl status ssh
    exit 1
fi

echo ""
echo -e "${BLUE}[STEP 7] Verifikasi SSH Service${NC}"

# Check listening port
if ss -tulpn | grep -q ":22.*ssh"; then
    echo -e "${GREEN}✓ SSH Server listening pada port 22${NC}"
    ss -tulpn | grep ":22"
else
    echo -e "${RED}✗ SSH Server tidak listening pada port 22${NC}"
fi

echo ""
echo -e "${BLUE}[STEP 8] Setup Firewall Lokal (iptables)${NC}"

# Flush existing rules
iptables -F INPUT
iptables -F OUTPUT

# Default policy
iptables -P INPUT DROP
iptables -P OUTPUT ACCEPT

# Allow loopback
iptables -A INPUT -i lo -j ACCEPT

# Allow established connections
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Allow SSH dari subnet Admin (10.20.16.0/24)
iptables -A INPUT -p tcp -s 10.20.16.0/24 --dport 22 -j ACCEPT
echo -e "${GREEN}✓ Allow SSH dari Admin (10.20.16.0/24)${NC}"

# Allow SSH dari subnet Akademik (10.20.14.0/24)
iptables -A INPUT -p tcp -s 10.20.14.0/24 --dport 22 -j ACCEPT
echo -e "${GREEN}✓ Allow SSH dari Akademik (10.20.14.0/24)${NC}"

# Allow HTTP/HTTPS dari Mahasiswa
iptables -A INPUT -p tcp -s 10.20.8.0/22 --dport 80 -j ACCEPT
iptables -A INPUT -p tcp -s 10.20.8.0/22 --dport 443 -j ACCEPT
echo -e "${GREEN}✓ Allow HTTP/HTTPS dari Mahasiswa${NC}"

# Allow ICMP (ping)
iptables -A INPUT -p icmp -j ACCEPT

# Log dropped packets
iptables -A INPUT -j LOG --log-prefix "ServerJarkom-DROP: " --log-level 4

# Drop all other
iptables -A INPUT -j DROP

# Save iptables rules
iptables-save > /etc/iptables.rules

echo -e "${GREEN}✓ Firewall lokal telah dikonfigurasi${NC}"

echo ""
echo "========================================"
echo -e "${GREEN}SSH Server Setup SELESAI!${NC}"
echo "========================================"
echo ""
echo -e "${YELLOW}Informasi SSH Server:${NC}"
echo "  IP Address     : 10.20.14.3"
echo "  Port           : 22"
echo "  Protocol       : SSH"
echo ""
echo -e "${YELLOW}User Credentials:${NC}"
echo "  User: root     | Password: (sesuai root password)"
echo "  User: admin    | Password: admin123"
echo "  User: jarkom   | Password: jarkom123"
echo ""
echo -e "${YELLOW}Akses Diizinkan dari:${NC}"
echo "  ✓ Admin subnet (10.20.16.0/24)"
echo "  ✓ Akademik subnet (10.20.14.0/24)"
echo ""
echo -e "${YELLOW}Akses DIBLOKIR dari:${NC}"
echo "  ✗ Mahasiswa subnet (10.20.8.0/22) - SSH diblokir"
echo "  ✗ IoT subnet (10.20.15.0/24)"
echo "  ✗ Guest subnet (10.20.12.0/23)"
echo ""
echo -e "${YELLOW}Testing dari node lain:${NC}"
echo "  # Dari Admin (HARUS BERHASIL):"
echo "  ssh admin@10.20.14.3"
echo ""
echo "  # Dari Mahasiswa (HARUS GAGAL):"
echo "  ssh admin@10.20.14.3"
echo ""
echo "========================================"
