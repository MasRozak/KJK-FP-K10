# Main Router / Firewall Configuration
# Connected to all subnets via /30 networks

# NAT Connection
auto nat0
iface nat0 inet dhcp

# Connection to RouterMahasiswa (10.20.17.0/30)
auto eth0
iface eth0 inet static
	address 10.20.17.1
	netmask 255.255.255.252

# Connection to Guest (10.20.12.0/23)
auto eth5
iface eth5 inet static
	address 10.20.12.1
	netmask 255.255.254.0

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

up apt update -y
up echo nameserver 192.168.122.1 > /etc/resolv.conf

# Static Routing to all subnets
# Routing via RouterMahasiswa
up route add -net 10.20.8.0 netmask 255.255.252.0 gw 10.20.17.1

# Routing via RouterAkademik
up route add -net 10.20.14.0 netmask 255.255.255.0 gw 10.20.17.5

# Routing via RouterIoT
up route add -net 10.20.15.0 netmask 255.255.255.0 gw 10.20.17.9

# Routing via RouterAdmin
up route add -net 10.20.16.0 netmask 255.255.255.0 gw 10.20.17.13

# Routing via Guest
up route add -net 10.20.12.0 netmask 255.255.254.0 gw 10.20.12.1