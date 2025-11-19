# Edge Router + Firewall Configuration (gns3-ubuntu-1)
# Connected to all subnets via /30 networks

# Connection to NAT/Internet
auto eth0
iface eth0 inet dhcp

# Connection to RouterMahasiswa (10.20.17.0/30)
auto eth1
iface eth1 inet static
	address 10.20.17.1
	netmask 255.255.255.252

# Connection to RouterAkademik (10.20.17.4/30)
auto eth2
iface eth2 inet static
	address 10.20.17.5
	netmask 255.255.255.252

# Connection to RouterIoT (10.20.17.8/30)
auto eth3
iface eth3 inet static
	address 10.20.17.9
	netmask 255.255.255.252

# Connection to RouterAdmin (10.20.17.12/30)
auto eth4
iface eth4 inet static
	address 10.20.17.13
	netmask 255.255.255.252

# Connection to Guest (10.20.12.0/23) - Direct connection
auto eth5
iface eth5 inet static
	address 10.20.12.1
	netmask 255.255.254.0

# Static Routing to all subnets
# Routing via RouterMahasiswa
up route add -net 10.20.8.0 netmask 255.255.252.0 gw 10.20.17.2

# Routing via RouterAkademik
up route add -net 10.20.14.0 netmask 255.255.255.0 gw 10.20.17.6

# Routing via RouterIoT
up route add -net 10.20.15.0 netmask 255.255.255.0 gw 10.20.17.10

# Routing via RouterAdmin
up route add -net 10.20.16.0 netmask 255.255.255.0 gw 10.20.17.14

up sysctl -w net.ipv4.ip_forward=1
up echo nameserver 192.168.122.1 > /etc/resolv.conf
up apt update -y

# ===========================
# FIREWALL RULES - IPTABLES
# ===========================

# Flush existing rules
up iptables -F
up iptables -X
up iptables -t nat -F
up iptables -t nat -X

# Default policy - DROP semua, lalu izinkan yang spesifik
up iptables -P INPUT ACCEPT
up iptables -P FORWARD DROP
up iptables -P OUTPUT ACCEPT

# Allow established and related connections
up iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT

# Allow loopback
up iptables -A INPUT -i lo -j ACCEPT

# ===========================
# SUBNET ADMIN (10.20.16.0/24)
# Full access ke semua subnet
# ===========================
up iptables -A FORWARD -s 10.20.16.0/24 -j ACCEPT
up iptables -A FORWARD -d 10.20.16.0/24 -j ACCEPT

# ===========================
# SUBNET MAHASISWA (10.20.8.0/22)
# - Akses internet (HTTP/HTTPS)
# - Akses ke Akademik (port 80, 443, 8080)
# - TIDAK bisa akses Admin, IoT
# ===========================

# Mahasiswa -> Internet (HTTP/HTTPS only)
up iptables -A FORWARD -s 10.20.8.0/22 -o eth0 -p tcp --dport 80 -j ACCEPT
up iptables -A FORWARD -s 10.20.8.0/22 -o eth0 -p tcp --dport 443 -j ACCEPT
up iptables -A FORWARD -s 10.20.8.0/22 -o eth0 -p tcp --dport 53 -j ACCEPT
up iptables -A FORWARD -s 10.20.8.0/22 -o eth0 -p udp --dport 53 -j ACCEPT

# Mahasiswa -> Akademik (akses server aplikasi akademik - HTTP/HTTPS)
up iptables -A FORWARD -s 10.20.8.0/22 -d 10.20.14.0/24 -p tcp --dport 80 -j ACCEPT
up iptables -A FORWARD -s 10.20.8.0/22 -d 10.20.14.0/24 -p tcp --dport 443 -j ACCEPT
up iptables -A FORWARD -s 10.20.8.0/22 -d 10.20.14.0/24 -p tcp --dport 8080 -j ACCEPT

# BLOCK Mahasiswa -> Akademik SSH (only HTTP/HTTPS allowed)
up iptables -A FORWARD -s 10.20.8.0/22 -d 10.20.14.0/24 -p tcp --dport 22 -j DROP

# BLOCK Mahasiswa -> Admin
up iptables -A FORWARD -s 10.20.8.0/22 -d 10.20.16.0/24 -j DROP

# BLOCK Mahasiswa -> IoT
up iptables -A FORWARD -s 10.20.8.0/22 -d 10.20.15.0/24 -j DROP

# ===========================
# SUBNET AKADEMIK (10.20.14.0/24)
# - Akses penuh ke internet
# - Akses ke Mahasiswa (terbatas)
# - Akses ke IoT untuk riset
# - TIDAK bisa akses Admin (kecuali untuk administrasi tertentu)
# ===========================

# Akademik -> Internet (Full access)
up iptables -A FORWARD -s 10.20.14.0/24 -o eth0 -j ACCEPT

# Akademik -> Mahasiswa (akses terbatas untuk layanan akademik)
up iptables -A FORWARD -s 10.20.14.0/24 -d 10.20.8.0/22 -p tcp --dport 22 -j ACCEPT
up iptables -A FORWARD -s 10.20.14.0/24 -d 10.20.8.0/22 -p icmp -j ACCEPT

# Akademik -> IoT (untuk keperluan riset dan pengembangan)
up iptables -A FORWARD -s 10.20.14.0/24 -d 10.20.15.0/24 -j ACCEPT

# Akademik -> Admin SSH (ALLOW untuk administrasi)
up iptables -A FORWARD -s 10.20.14.0/24 -d 10.20.16.0/24 -p tcp --dport 22 -j ACCEPT
up iptables -A FORWARD -s 10.20.14.0/24 -d 10.20.16.0/24 -p icmp -j ACCEPT

# BLOCK Akademik -> Admin (selain SSH dan ICMP)
up iptables -A FORWARD -s 10.20.14.0/24 -d 10.20.16.0/24 -j DROP

# ===========================
# SUBNET RISET & IoT (10.20.15.0/24)
# - Akses internet
# - Akses terbatas ke Akademik (untuk reporting/monitoring)
# - TIDAK bisa akses Mahasiswa, Admin, Guest
# ===========================

# IoT -> Internet
up iptables -A FORWARD -s 10.20.15.0/24 -o eth0 -j ACCEPT

# IoT -> Akademik (untuk reporting data riset)
up iptables -A FORWARD -s 10.20.15.0/24 -d 10.20.14.0/24 -p tcp --dport 80 -j ACCEPT
up iptables -A FORWARD -s 10.20.15.0/24 -d 10.20.14.0/24 -p tcp --dport 443 -j ACCEPT
up iptables -A FORWARD -s 10.20.15.0/24 -d 10.20.14.0/24 -p tcp --dport 1883 -j ACCEPT
up iptables -A FORWARD -s 10.20.15.0/24 -d 10.20.14.0/24 -p tcp --dport 8883 -j ACCEPT

# BLOCK IoT -> Mahasiswa
up iptables -A FORWARD -s 10.20.15.0/24 -d 10.20.8.0/22 -j DROP

# BLOCK IoT -> Admin
up iptables -A FORWARD -s 10.20.15.0/24 -d 10.20.16.0/24 -j DROP

# BLOCK IoT -> Guest
up iptables -A FORWARD -s 10.20.15.0/24 -d 10.20.12.0/23 -j DROP

# ===========================
# SUBNET GUEST (10.20.12.0/23)
# - Akses internet terbatas (HTTP/HTTPS only)
# - TIDAK bisa akses semua subnet internal
# ===========================

# Guest -> Internet (HTTP/HTTPS only)
up iptables -A FORWARD -s 10.20.12.0/23 -o eth0 -p tcp --dport 80 -j ACCEPT
up iptables -A FORWARD -s 10.20.12.0/23 -o eth0 -p tcp --dport 443 -j ACCEPT
up iptables -A FORWARD -s 10.20.12.0/23 -o eth0 -p tcp --dport 53 -j ACCEPT
up iptables -A FORWARD -s 10.20.12.0/23 -o eth0 -p udp --dport 53 -j ACCEPT

# BLOCK Guest -> Semua subnet internal
up iptables -A FORWARD -s 10.20.12.0/23 -d 10.20.8.0/22 -j DROP
up iptables -A FORWARD -s 10.20.12.0/23 -d 10.20.14.0/24 -j DROP
up iptables -A FORWARD -s 10.20.12.0/23 -d 10.20.15.0/24 -j DROP
up iptables -A FORWARD -s 10.20.12.0/23 -d 10.20.16.0/24 -j DROP

# ===========================
# NAT for Internet Access
# ===========================
up iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE -s 10.20.0.0/16

# ===========================
# LOGGING (Optional - untuk monitoring)
# ===========================
# Log dropped packets
up iptables -A FORWARD -j LOG --log-prefix "IPTABLES-DROPPED: " --log-level 4
up iptables -A FORWARD -j DROP