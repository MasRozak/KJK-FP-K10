# Laptop Bu Harara - Connected to Switch3

auto eth0
iface eth0 inet static
	address 10.20.14.11
	netmask 255.255.255.0
	gateway 10.20.14.1

up apt update -y
up echo nameserver 192.168.122.1 > /etc/resolv.conf
