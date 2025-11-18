# Bapaknya Arkan - Subnet Guest

auto eth0
iface eth0 inet static
	address 10.20.12.3
	netmask 255.255.254.0
	gateway 10.20.12.1

up apt update -y
up echo nameserver 192.168.122.1 > /etc/resolv.conf
