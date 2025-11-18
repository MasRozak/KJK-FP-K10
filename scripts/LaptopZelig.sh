# Laptop Zejra - Subnet Mahasiswa

auto eth0
iface eth0 inet static
	address 10.20.8.4
	netmask 255.255.252.0
	gateway 10.20.8.1

up apt update -y
up echo nameserver 192.168.122.1 > /etc/resolv.conf
