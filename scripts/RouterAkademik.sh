# Router Akademik - Subnet 10.20.14.0/24

# Connection to gns3-ubuntu-1 (10.20.17.4/30)
auto eth0
iface eth0 inet static
	address 10.20.17.6
	netmask 255.255.255.252
	gateway 10.20.17.5

# Connection to Subnet Akademik
auto eth1
iface eth1 inet static
	address 10.20.14.1
	netmask 255.255.255.0

up apt update -y
up echo nameserver 192.168.122.1 > /etc/resolv.conf

# Static Routing to other subnets via gns3-ubuntu-1
# Routing to Mahasiswa subnet
up route add -net 10.20.8.0 netmask 255.255.252.0 gw 10.20.17.5
up route add -net 10.20.17.0 netmask 255.255.255.252 gw 10.20.17.5

# Routing to IoT subnet
up route add -net 10.20.15.0 netmask 255.255.255.0 gw 10.20.17.5
up route add -net 10.20.17.8 netmask 255.255.255.252 gw 10.20.17.5

# Routing to Admin subnet
up route add -net 10.20.16.0 netmask 255.255.255.0 gw 10.20.17.5
up route add -net 10.20.17.12 netmask 255.255.255.252 gw 10.20.17.5

# Routing to Guest subnet
up route add -net 10.20.12.0 netmask 255.255.254.0 gw 10.20.17.5
