# Guest Switch - Subnet 10.20.12.0/23

# Connection to gns3-ubuntu-1 (10.20.17.16/30)
auto e0
iface e0 inet static
	address 10.20.17.17
	netmask 255.255.255.252
	gateway 10.20.17.16

# Connection to Subnet Guest
auto e1
iface e1 inet static
	address 10.20.12.1
	netmask 255.255.254.0

# Additional Guest ports
auto e3
iface e3 inet static
	address 10.20.12.254
	netmask 255.255.254.0

up apt update -y
up echo nameserver 192.168.122.1 > /etc/resolv.conf

# Static Routing to other subnets via gns3-ubuntu-1
# Routing to Mahasiswa subnet
up route add -net 10.20.8.0 netmask 255.255.252.0 gw 10.20.17.16
up route add -net 10.20.17.0 netmask 255.255.255.252 gw 10.20.17.16

# Routing to Akademik subnet
up route add -net 10.20.14.0 netmask 255.255.255.0 gw 10.20.17.16
up route add -net 10.20.17.4 netmask 255.255.255.252 gw 10.20.17.16

# Routing to IoT subnet
up route add -net 10.20.15.0 netmask 255.255.255.0 gw 10.20.17.16
up route add -net 10.20.17.8 netmask 255.255.255.252 gw 10.20.17.16

# Routing to Admin subnet
up route add -net 10.20.16.0 netmask 255.255.255.0 gw 10.20.17.16
up route add -net 10.20.17.12 netmask 255.255.255.252 gw 10.20.17.16
